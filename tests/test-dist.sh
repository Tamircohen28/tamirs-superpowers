#!/usr/bin/env bash
# The per-host distributions: build-dist.sh writes one subset per target, check-dist.sh
# holds each to its host's rules, and the check FAILS on each class of finding a host's
# parser is known to reject.
#
# WHY THE NEGATIVE PROBES
#   A rule that stops firing is found by the next host failure, a release later. Every
#   rule in check-dist.sh came from a documented or source-read host edge (Codex's
#   strict hooks file, Cursor's declared variables, the Agent Plugins manifest's
#   $schema); a probe here plants the exact shape into a copy of the built tree and
#   asserts the check names it. The Claude target has its own test,
#   tests/test-claude-dist.sh, against the directory's rules.

# shellcheck disable=SC2015,SC2016  # `test && ok || bad` is the intended shape; probe strings are literal shell for eval
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/scripts/build-dist.sh"
CHECK="$ROOT/scripts/check-dist.sh"
PASS=0; FAIL=0; FAILED=()
ok(){ PASS=$((PASS+1)); echo "  ok   $1"; }
bad(){ FAIL=$((FAIL+1)); FAILED+=("$1"); echo "  FAIL $1 — $2"; }
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT

echo "--- every target builds and passes its check ---"
for t in claude-full codex codex-directory cursor cursor-marketplace gemini antigravity opencode agent-plugins; do
  if bash "$BUILD" "$T/$t" --target "$t" --quiet >"$T/$t.build.log" 2>&1; then ok "$t builds"; else bad "$t builds" "$(tail -2 "$T/$t.build.log" | tr '\n' ' ')"; continue; fi
  if bash "$CHECK" "$T/$t" --target "$t" >"$T/$t.check.log" 2>&1; then ok "$t passes its check"; else bad "$t passes its check" "$(grep FAIL "$T/$t.check.log" | head -2 | tr '\n' ' ')"; fi
done
# Every dist carries what its shipped code runs. OpenCode's guard.ts runs
# hooks/lib/write-targets.py, found from its own location (three levels up), and a plain
# command must pass through it; the hook dists ship every lib a shipped hook loads.
echo "--- every dist carries its runtime dependencies ---"
OC="$T/opencode"
OC_PARSER="$OC/platforms/opencode/plugin/../../../hooks/lib/write-targets.py"
[[ -f "$OC_PARSER" ]] && ok "opencode: the parser guard.ts resolves is in the dist" || bad "opencode: guard.ts's parser is missing" "$OC_PARSER"
if command -v python3 >/dev/null 2>&1 && [[ -f "$OC_PARSER" ]]; then
  plain="$(printf '{"tool_name":"Bash","tool_input":{"command":"git status --short"},"cwd":"%s"}' "$T" | python3 "$OC_PARSER" --protected 2>/dev/null)"; rc=$?
  [[ "$rc" = 0 && "$plain" != *PROTECTED* ]] && ok "opencode: a plain command is not denied by the shipped parser" || bad "opencode: a plain command is denied" "rc=$rc $plain"
  prot="$(printf '{"tool_name":"Bash","tool_input":{"command":"echo x > %s/.gitconfig"},"cwd":"%s"}' "$HOME" "$T" | python3 "$OC_PARSER" --protected 2>/dev/null)"
  [[ "$prot" == *$'PROTECTED\tdeny'* ]] && ok "opencode: a host settings write is still denied by the shipped parser" || bad "opencode: the shipped parser lets a host settings write through" "$prot"
fi
for t in codex cursor gemini; do
  missing=""
  for f in "$T/$t"/hooks/*.sh "$T/$t"/hooks/*.py; do
    [[ -f "$f" ]] || continue
    for lib in $(grep -oE 'lib/[A-Za-z0-9_-]+\.(sh|py)' "$f" | sort -u); do
      [[ -f "$T/$t/hooks/$lib" ]] || missing="$missing $(basename "$f")->$lib"
    done
  done
  [[ -z "$missing" ]] && ok "$t: every hooks/lib file a shipped hook loads is in the dist" || bad "$t: a shipped hook loads a missing lib" "$missing"
done

# The Claude target through the generic builder is the same tree the Claude-specific
# wrapper produces (the wrapper is what the release workflow calls).
bash "$BUILD" "$T/claude-a" --target claude --quiet >/dev/null 2>&1
bash "$ROOT/scripts/build-claude-dist.sh" "$T/claude-b" --quiet >/dev/null 2>&1
diff -rq "$T/claude-a" "$T/claude-b" >/dev/null 2>&1 && ok "build-claude-dist.sh and build-dist.sh --target claude agree" || bad "the Claude wrapper and the generic builder differ" "$(diff -rq "$T/claude-a" "$T/claude-b" | head -2 | tr '\n' ' ')"
bash "$BUILD" "$T/x" --target nonsense --quiet >/dev/null 2>&1 && bad "an unknown target is accepted" "" || ok "an unknown target is refused"

# probe <target> <name> <rule-text-expected-in-FAIL-line> <shell that mutates $P>
probe() {
  local t="$1" name="$2" expect="$3" mutate="$4" P="$T/probe-$RANDOM"
  cp -R "$T/$t" "$P"
  (cd "$P" && eval "$mutate") || { bad "$name" "probe setup failed"; rm -rf "$P"; return; }
  if bash "$CHECK" "$P" --target "$t" >"$P.log" 2>&1; then
    bad "$name" "check passed with the planted finding"
  elif grep -q "FAIL.*$expect" "$P.log" || { grep -q "FAIL" "$P.log" && grep -qF -- "$expect" "$P.log"; }; then
    # A table check (python) names the finding on its own line under the FAIL.
    ok "$name"
  else
    bad "$name" "check failed for another reason: $(grep FAIL "$P.log" | head -1)"
  fi
  rm -rf "$P" "$P.log"
}

echo "--- each class of host finding makes the check fail ---"
probe claude-full "a second plugin manifest below the root (the Claude app then skips the plugin)" "a second Claude manifest is shipped" \
  'mkdir -p plugins-x/guard/.claude-plugin && cp .claude-plugin/plugin.json plugins-x/guard/.claude-plugin/plugin.json'
probe claude-full "a marketplace manifest inside the plugin" "a second Claude manifest is shipped" \
  'printf "{}\n" > .claude-plugin/marketplace.json'
probe claude-full "a top-level bin/ (claude.ai and Cowork refuse the plugin)" "a top-level bin/ is shipped" \
  'mkdir bin && printf "x\n" > bin/x.sh'
probe claude-full "a symbolic link in the tree" "symbolic link" 'ln -s README.md LINK.md'
probe claude-full "a hook script missing from the full edition" "is not the full plugin" 'rm hooks/session-init.sh'
probe claude-full "an agent missing from the full edition" "is not the full plugin" 'rm agents/implementer.md'
probe claude-full "a manifest stripped of its hooks" "is not the full plugin" \
  'python3 -c "import json;p=\".claude-plugin/plugin.json\";d=json.load(open(p));d.pop(\"hooks\");json.dump(d,open(p,\"w\"))"'
probe claude-full "a hook field the Claude app may refuse (onFailure)" "may refuse" \
  'python3 -c "import json;p=\"hooks/hooks.json\";d=json.load(open(p));d[\"hooks\"][\"PreToolUse\"][0][\"hooks\"][0][\"onFailure\"]=\"block\";json.dump(d,open(p,\"w\"))"'
probe claude-full "a guard that no longer fails closed" "does not fail closed" \
  'python3 -c "import json;p=\"hooks/hooks.json\";d=json.load(open(p))
for g in d[\"hooks\"][\"PreToolUse\"]:
  for h in g[\"hooks\"]: h[\"command\"]=h[\"command\"].split(\"; rc=\")[0]
json.dump(d,open(p,\"w\"))"'
probe claude-full "a tag in a skill description (the Claude app refuses the upload)" "refuses a tag in a description" \
  'python3 -c "p=\"skills/dev-workflow/diagnose-objective/SKILL.md\";s=open(p).read();open(p,\"w\").write(s.replace(\"description: \",\"description: Reads <id>. \",1))"'
probe claude-full "one skill name twice, in a nested folder" "duplicate skill name" \
  'mkdir -p skills/repo/_contract/x/.claude/skills/retro && cp skills/toolkit/retro/SKILL.md skills/repo/_contract/x/.claude/skills/retro/'
# Run the shipped guard commands: exit 0 passes, 2 blocks, and a missing or crashing guard blocks.
guards="$(python3 - "$T/claude-full/hooks/hooks.json" <<'PY'
import json, subprocess, sys, tempfile, os
cmds = {h["command"] for g in json.load(open(sys.argv[1]))["hooks"]["PreToolUse"] for h in g["hooks"] if "rc=$?" in h["command"]}
bad = [] if len(cmds) >= 4 else ["only %d fail-closed guards" % len(cmds)]
for c in cmds:
    rel = "hooks/" + c.split("/hooks/")[1].split("; ")[0].strip('"')
    for code, want in ((0, 0), (2, 2), (1, 2), (None, 2)):
        with tempfile.TemporaryDirectory(prefix="a b") as root:
            os.mkdir(root + "/hooks")
            if code is not None:
                open(os.path.join(root, rel), "w").write("import sys; sys.exit(%d)" % code if rel.endswith(".py") else "exit %d" % code)
            got = subprocess.run(["sh", "-c", c], env=dict(os.environ, CLAUDE_PLUGIN_ROOT=root), stdin=subprocess.DEVNULL, capture_output=True).returncode
        if got != want: bad.append("%s: guard exit %s gives %s, want %s" % (rel, code, got, want))
print("; ".join(bad))
PY
)"
[[ -z "$guards" ]] && ok "claude-full: each guard command passes 0, blocks on 2, and blocks when the guard crashes or is missing" || bad "claude-full: a guard command does not fail closed" "$guards"
# The marketplace must install that edition, never the repository root: the root holds
# plugins/guard's manifest below its own, which is the shape the Claude app skips.
src_ref="$(jq -r '.plugins[] | select(.name=="tamirs-superpowers") | .source | if type=="object" then .ref else . end' "$ROOT/.claude-plugin/marketplace.json")"
[[ "$src_ref" == "claude-full" ]] && ok "the marketplace installs the claude-full tag" || bad "the marketplace does not install the full Claude edition" "$src_ref"
grep -q 'refs/tags/claude-full' "$ROOT/.github/workflows/release.yml" && ok "release.yml moves the claude-full tag" || bad "nothing moves the claude-full tag" "release.yml"

probe codex "the Claude hooks file shipped to Codex (its modules key fails Codex's parser)" "hooks/hooks.json is shipped" \
  'cp platforms/codex/hooks.json hooks/hooks.json'
probe codex "a root Agent Plugins manifest shipped to Codex (its loader then empties every hook source)" "root plugin.json is shipped" \
  'printf "{\"\$schema\":\"https://agent-plugins.org/schemas/1.0.0/plugin.schema.json\",\"name\":\"tamirs-superpowers\"}\n" > plugin.json'
probe codex "a modules key in the Codex hooks file" "breaks a Codex rule" \
  'python3 - <<'"'"'PY'"'"'
import json
p="platforms/codex/hooks.json"; d=json.load(open(p)); d["modules"]=["../mod/register.tsx"]; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex "an event Codex lacks in the Codex hooks file" "breaks a Codex rule" \
  'python3 - <<'"'"'PY'"'"'
import json
p="platforms/codex/hooks.json"; d=json.load(open(p)); d["hooks"]["Notification"]=[{"hooks":[{"type":"command","command":"bash \"${CLAUDE_PLUGIN_ROOT}\"/hooks/notify.sh"}]}]; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex "onFailure: block on SessionEnd in the Codex hooks file (Codex skips that hook)" "breaks a Codex rule" \
  'python3 - <<'"'"'PY'"'"'
import json
p="platforms/codex/hooks.json"; d=json.load(open(p)); d["hooks"]["SessionEnd"][0]["hooks"][0]["onFailure"]="block"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex "an onFailure value Codex cannot deserialize in the Codex hooks file" "breaks a Codex rule" \
  'python3 - <<'"'"'PY'"'"'
import json
p="platforms/codex/hooks.json"; d=json.load(open(p)); d["hooks"]["Stop"][0]["hooks"][0]["onFailure"]="fail"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex "a hook naming a script the tree does not ship" "breaks a Codex rule" \
  'python3 - <<'"'"'PY'"'"'
import json
p="platforms/codex/hooks.json"; d=json.load(open(p)); d["hooks"]["Stop"][0]["hooks"][0]["command"]="bash \"${CLAUDE_PLUGIN_ROOT}\"/hooks/missing.sh"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex "the mod shipped to Codex" "mod/ is shipped" \
  'mkdir -p mod && printf "export const register = () => {}\n" > mod/register.tsx'
probe cursor "an undeclared \${VAR} in the Cursor mcp.json" "undeclared" \
  'python3 - <<'"'"'PY'"'"'
import json
p="platforms/cursor/mcp.json"; d=json.load(open(p)); s=d["mcpServers"]["github"]; s.setdefault("env",{})["EXTRA"]="${UNDECLARED_THING}"; json.dump(d,open(p,"w"),indent=2)
PY'
probe cursor "a Cursor hooks bundle without version 1" "version is not 1" \
  'python3 - <<'"'"'PY'"'"'
import json
p="platforms/cursor/hooks.json"; d=json.load(open(p)); d.pop("version",None); json.dump(d,open(p,"w"),indent=2)
PY'
probe cursor "the Claude hooks file shipped to Cursor" "hooks/hooks.json is shipped" \
  'mkdir -p hooks && printf "{\"hooks\":{}}\n" > hooks/hooks.json'
probe codex-directory "hooks shipped to the OpenAI directory (it takes skills only)" "hooks is shipped" \
  'mkdir -p hooks && printf "{}\n" > hooks/hooks.json'
probe codex-directory "agents shipped to the OpenAI directory (convert them to skills)" "agents is shipped" \
  'mkdir -p agents && printf -- "---\nname: x\ndescription: x\n---\n" > agents/x.md'
probe codex-directory "a short description over the portal's 30 characters" "shortDescription is" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".codex-plugin/plugin.json"; d=json.load(open(p)); d["interface"]["shortDescription"]="Plan, implement, review and ship code across five agent platforms"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex-directory "a hooks field in the OpenAI manifest" "field the directory refuses: hooks" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".codex-plugin/plugin.json"; d=json.load(open(p)); d["hooks"]="./hooks.json"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex-directory "an unknown listing category" "plugin_category_unknown" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".codex-plugin/plugin.json"; d=json.load(open(p)); d["interface"]["category"]="Tools"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex-directory "a skill nested two levels under skills/" "skill_manifest_nested" \
  'mkdir -p skills/cat/deep && printf -- "---\nname: deep\ndescription: d\n---\nbody\n" > skills/cat/deep/SKILL.md'
probe codex-directory "a skill whose body links outside its folder" "relative link out of the skill" \
  'printf "\nSee [policy](../../core/policies/git.md).\n" >> skills/decision/SKILL.md'
probe codex-directory "a Claude plugin variable in a skill" "Claude-only variable" \
  'printf "\nRun \"\$CLAUDE_SKILL_DIR/x.sh\".\n" >> skills/retro/SKILL.md'
probe codex-directory "text that sets up an MCP server the edition does not declare" "undeclared MCP server" \
  'printf "\nInstall the GitHub MCP server with claude mcp add.\n" >> skills/retro/SKILL.md'
probe codex-directory "a skill that fetches from a server" "fetches from a server" \
  'printf "\nFetch https://raw.githubusercontent.com/x/y/main/README.md with WebFetch.\n" >> skills/retro/SKILL.md'
probe codex-directory "a header (a fixed credential) on the hosted MCP server" "nonempty headers" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".mcp.json"; d=json.load(open(p)); d["mcpServers"]["superpowers"]["headers"]={"Authorization":"Bearer x"}; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex-directory "a local stdio MCP server in the OpenAI edition" "means a local server" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".mcp.json"; d=json.load(open(p)); d["mcpServers"]["superpowers"]["command"]="node"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex-directory "a plain-HTTP MCP server URL" "url must be HTTPS" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".mcp.json"; d=json.load(open(p)); d["mcpServers"]["superpowers"]["url"]="http://example.com/mcp"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex-directory "an MCP auth type the portal does not know" "auth.type must be" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".mcp.json"; d=json.load(open(p)); d["mcpServers"]["superpowers"]["extensions"]["com.openai"]["auth"]["type"]="apikey"; json.dump(d,open(p,"w"),indent=2)
PY'
probe codex-directory "four positive review cases instead of five" "positive has 4 cases" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".codex-plugin/plugin.json"; d=json.load(open(p)); d["extensions"]["com.openai"]["review"]["test_cases"]["positive"].pop(); json.dump(d,open(p,"w"),indent=2)
PY'
probe codex-directory "reviewer credentials inside the package" "must not carry test_credentials" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".codex-plugin/plugin.json"; d=json.load(open(p)); d["extensions"]["com.openai"]["review"]["test_credentials"]={"user":"a"}; json.dump(d,open(p,"w"),indent=2)
PY'
probe cursor-marketplace "a Cursor hooks bundle without version 1 in the marketplace edition" "version is not 1" \
  'python3 - <<'"'"'PY'"'"'
import json
p="platforms/cursor/hooks.json"; d=json.load(open(p)); d.pop("version",None); json.dump(d,open(p,"w"),indent=2)
PY'
probe cursor-marketplace "a description that names more skills than ship" "description says" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".cursor-plugin/plugin.json"; d=json.load(open(p)); d["description"]="99 bundled skills"; json.dump(d,open(p,"w"),indent=2)
PY'
probe cursor-marketplace "a logo that is not shipped" "logo names a file" \
  'rm assets/logo.png'
probe cursor-marketplace "a command without a description" "no description" \
  'f="$(ls .cursor/commands/*.md | head -1)"; sed -i.bak "/^description:/d" "$f" && rm -f "$f.bak"'
probe cursor-marketplace "a declared path that does not exist" "declared path is missing" \
  'rm -rf .cursor/rules'
probe agent-plugins "a root manifest without the Agent Plugins \$schema" "not a conformant Agent Plugins manifest" \
  'python3 - <<'"'"'PY'"'"'
import json
p="plugin.json"; d=json.load(open(p)); d.pop("$schema",None); json.dump(d,open(p,"w"),indent=2)
PY'
probe agent-plugins "a Claude-only transport name in mcp.json" "breaks the Agent Plugins shape" \
  'python3 - <<'"'"'PY'"'"'
import json
p="mcp.json"; d=json.load(open(p)); d["mcpServers"]["github"]["type"]="http"; json.dump(d,open(p,"w"),indent=2)
PY'
probe agent-plugins "hooks shipped in the portable package" "hooks is shipped" \
  'mkdir -p hooks && printf "{}\n" > hooks/hooks.json'
probe opencode "a shell hook shipped to OpenCode" "hooks/ is shipped beyond write-targets.py" \
  'mkdir -p hooks && printf "#!/usr/bin/env bash\n" > hooks/x.sh'
probe opencode "the parser guard.ts runs, missing" "hooks/lib/write-targets.py missing" \
  'rm -f hooks/lib/write-targets.py'
probe gemini "the generated Gemini hooks file missing (Gemini reads only hooks/hooks.json)" "hooks/hooks.json missing" \
  'rm hooks/hooks.json'
probe gemini "the Claude hooks file shipped to Gemini (its modules key, CLAUDE_PLUGIN_ROOT and event names)" "breaks a Gemini rule" \
  'python3 - <<'"'"'PY'"'"'
import json
d={"modules":["./mod/register.tsx"],"hooks":{"PreToolUse":[{"matcher":"Bash","hooks":[{"type":"command","command":"bash \"${CLAUDE_PLUGIN_ROOT}\"/hooks/protect-other-branches.sh"}]}]}}
json.dump(d,open("hooks/hooks.json","w"),indent=2)
PY'
probe gemini "an event Gemini lacks in the Gemini hooks file" "breaks a Gemini rule" \
  'python3 - <<'"'"'PY'"'"'
import json
p="hooks/hooks.json"; d=json.load(open(p)); d["hooks"]["SubagentStop"]=d["hooks"]["AfterAgent"]; json.dump(d,open(p,"w"),indent=2)
PY'
probe gemini "a Gemini hook naming a script the tree does not ship" "breaks a Gemini rule" \
  'python3 - <<'"'"'PY'"'"'
import json
p="hooks/hooks.json"; d=json.load(open(p)); d["hooks"]["AfterAgent"][0]["hooks"][0]["command"]="bash \"${extensionPath}/hooks/gemini-wrap.sh\" \"${extensionPath}/hooks/missing.sh\""; json.dump(d,open(p,"w"),indent=2)
PY'
probe gemini "a Gemini hook timeout in seconds (Gemini's unit is milliseconds)" "breaks a Gemini rule" \
  'python3 - <<'"'"'PY'"'"'
import json
p="hooks/hooks.json"; d=json.load(open(p)); d["hooks"]["AfterAgent"][0]["hooks"][0]["timeout"]=10; json.dump(d,open(p,"w"),indent=2)
PY'
probe gemini "the deny policies missing" "policies/tamirs-superpowers.toml missing" \
  'rm policies/tamirs-superpowers.toml'
probe antigravity "an extra key in the closed Antigravity plugin.json" "closed Antigravity schema" \
  'python3 - <<'"'"'PY'"'"'
import json
p="plugin.json"; d=json.load(open(p)); d["version"]="1.0.0"; json.dump(d,open(p,"w"),indent=2)
PY'
probe antigravity "a hooks file shipped to Antigravity" "hooks.json is shipped" \
  'printf "{}\n" > hooks.json'
probe antigravity "a two-level skill tree shipped to Antigravity" "not one level deep" \
  'mkdir -p skills/dev-workflow/deep && printf -- "---\nname: deep\n---\n" > skills/dev-workflow/deep/SKILL.md'
probe gemini "a symbolic link in the Gemini tree" "symbolic link" \
  'ln -s README.md probe-link.md'
probe gemini "a version that disagrees with plugin-version.json" "version differs" \
  'python3 - <<'"'"'PY'"'"'
import json
p="gemini-extension.json"; d=json.load(open(p)); d["version"]="0.0.0"; json.dump(d,open(p,"w"),indent=2)
PY'
probe opencode "a skill whose name differs from its folder" "name differs from its folder" \
  'f="$(find skills -name SKILL.md -not -path "*/_contract/*" | head -1)"; sed -i.bak "s/^name: .*/name: something-else/" "$f" && rm -f "$f.bak"'
probe opencode "CHANGELOG.md shipped" "CHANGELOG.md is shipped" \
  'printf "# Changelog\n" > CHANGELOG.md'
probe opencode "a credential-shaped literal" "credential-shaped literal" \
  'printf "token: ghp_%s\n" "$(printf "%040d" 0 | tr 0 a)" > docs/user/probe.md'

echo
echo "passed: $PASS   failed: $FAIL"
[[ "$FAIL" -gt 0 ]] && { printf 'failing:'; printf ' [%s]' "${FAILED[@]}"; echo; exit 1; }
exit 0
