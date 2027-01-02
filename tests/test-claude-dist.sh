#!/usr/bin/env bash
# The Claude-only distribution: the build produces a tree that passes the directory
# check, and the check FAILS on each class of finding the directory has raised.
#
# WHY THE NEGATIVE PROBES
#   scripts/check-claude-dist.sh mirrors Anthropic's plugin-directory scanner, whose
#   rules are only partly published. Every rule in it was learned from a real
#   validation report; a probe here plants the exact shape that report flagged into a
#   copy of the built tree and asserts the check names it. A rule that stops firing
#   would otherwise be found by the next portal validation, a release later.
#
#   The CLI steps (`claude plugin validate --strict`, `claude plugin test`) are left to
#   make test-mods and CI's claude-dist job; this test runs with --no-claude so it is
#   the same on a machine without the CLI.

# shellcheck disable=SC2015,SC2016  # `test && ok || bad` is the intended shape; the probe strings are literal shell for eval
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/scripts/build-claude-dist.sh"
CHECK="$ROOT/scripts/check-claude-dist.sh"
PASS=0; FAIL=0; FAILED=()
ok(){ PASS=$((PASS+1)); echo "  ok   $1"; }
bad(){ FAIL=$((FAIL+1)); FAILED+=("$1"); echo "  FAIL $1 — $2"; }
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT

echo "--- the built tree passes the directory check ---"
if bash "$BUILD" "$T/dist" --quiet >"$T/build.log" 2>&1; then ok "build succeeds"; else bad "build succeeds" "$(tail -3 "$T/build.log" | tr '\n' ' ')"; fi
if bash "$CHECK" "$T/dist" --no-claude >"$T/check.log" 2>&1; then ok "check passes on the built tree"; else bad "check passes on the built tree" "$(grep FAIL "$T/check.log" | head -2 | tr '\n' ' ')"; fi
n="$(find "$T/dist" -type f | wc -l | tr -d ' ')"
[ "$n" -le 512 ] && ok "$n files, under the 512 hold" || bad "file count" "$n"
for absent in CHANGELOG.md docs/engineering docs/changelog AGENTS.md CLAUDE.md Makefile tests .cursor-plugin .gemini opencode.json; do
  [ ! -e "$T/dist/$absent" ] && ok "$absent is not shipped" || bad "$absent is shipped" "it belongs to the source repository"
done
[ -z "$(find "$T/dist" -type f \( -iname '*.png' -o -iname '*.svg' \) ! -path "$T/dist/.claude-plugin/icon.png" | head -1)" ] && ok "no image ships besides the listing icon" || bad "an extra image ships" "the scanner holds every script that can reach it"
[ -f "$T/dist/.claude-plugin/icon.png" ] && ok ".claude-plugin/icon.png ships" || bad ".claude-plugin/icon.png missing" "the directory reads the icon there"
[ ! -e "$T/dist/listing" ] && ok "no listing/ folder ships (the icon moved)" || bad "listing/ ships" "the icon belongs at .claude-plugin/icon.png"
[ "$(jq -r '.icon' "$T/dist/.claude-plugin/plugin.json")" = "./.claude-plugin/icon.png" ] && ok "the manifest names ./.claude-plugin/icon.png" || bad "manifest icon path" "$(jq -r '.icon' "$T/dist/.claude-plugin/plugin.json")"
for k in documentationUrl supportUrl privacyPolicyUrl engines defaultEnabled; do
  jq -e --arg k "$k" 'has($k) | not' "$T/dist/.claude-plugin/plugin.json" >/dev/null && ok "the built manifest carries no $k" || bad "the built manifest carries $k" "outside the directory's allowed list"
done
[ ! -e "$T/dist/scripts" ] && ok "no scripts/ folder ships (the prose-only edition)" || bad "scripts/ ships" "an unverified organization may ship no script"
[ ! -e "$T/dist/skills/repo" ] && ok "no script-backed skill ships" || bad "skills/repo ships" "its skills run scripts"

# Inspect the generated artifact so a source-only addition cannot inflate the listing.
expected_skills="$(printf '%s\n' dark-terminal-doc decision diagnose-objective field-notebook-ui implementation-plan \
  release-readiness retro review-diff targeted-debug work-handoff)"
actual_skills="$(find "$T/dist/skills" -name SKILL.md | sed 's|/SKILL.md$||; s|.*/||' | LC_ALL=C sort)"
[[ "$actual_skills" == "$expected_skills" ]] && ok "exactly the ten listed skills ship" \
  || bad "expected ten shipped skills" "$(printf '%s' "$actual_skills" | tr '\n' ' ')"
jq -e '.skills | index("./skills/directory-workflow") != null' "$T/dist/.claude-plugin/plugin.json" >/dev/null \
  && ok "manifest names the workflow folder" || bad "workflow folder missing from manifest" "not discoverable"
for name in diagnose-objective implementation-plan targeted-debug review-diff release-readiness work-handoff; do
  skill="$T/dist/skills/directory-workflow/$name/SKILL.md"
  if [[ -f "$skill" ]] && grep -qx "name: $name" "$skill" && \
      grep -qx 'user-invocable: true' "$skill" && grep -qx 'disable-model-invocation: true' "$skill" && \
      ! grep -q '^allowed-tools:' "$skill" && grep -q 'Do not invoke tools' "$skill"; then
    ok "$name is explicit and response-only"
  else
    bad "$name invocation contract" "missing or grants tools or automatic invocation"
  fi
done
for title in 'Map a change to code and tests' 'Trace a failing test' 'Recover a stalled objective' 'Review a change'; do
  grep -Fq "### $title" "$T/dist/README.md" && ok "listing shows $title" \
    || bad "listing example absent" "$title"
done

# Verify the published contracts preserve these useful outputs and use only direct input.
for spec in 'implementation-plan|File and test map' 'targeted-debug|Discriminating check' 'diagnose-objective|Safe resume point'; do
  name="${spec%%|*}"
  expected="${spec#*|}"
  skill="$T/dist/skills/directory-workflow/$name/SKILL.md"
  if [[ -f "$skill" ]] && grep -Fq "$expected" "$skill" && grep -Fq 'pasted directly' "$skill" \
      && grep -Fq 'Do not read files or attachments' "$skill"; then
    ok "$name returns $expected from direct input only"
  else
    bad "$name evidence contract" "missing $expected or direct-input boundary"
  fi
done
jq -e '.description | contains("Ten") and contains("pasted") and contains("stalled")' \
  "$T/dist/.claude-plugin/plugin.json" >/dev/null && ok "listing description describes ten direct-input workflows" \
  || bad "listing manifest evidence claim" "must describe the ten-skill edition and its inputs"

for spec in 'creative/field-notebook-ui|#ECE9DF' 'documentation/dark-terminal-doc|#0D0D10'; do
  skill="${spec%%|*}"
  palette="${spec#*|}"
  if grep -Fq "$palette" "$T/dist/skills/$skill/SKILL.md" && grep -Fq 'self-contained static document' "$T/dist/skills/$skill/SKILL.md"; then
    ok "$skill keeps its palette and requested document output"
  else
    bad "$skill visual contract" "missing palette or document output"
  fi
done
if grep -Fq 'Tamircohen28 tamirs-superpowers GitHub project' "$T/dist/README.md" &&
   grep -Fq 'private GitHub Security Advisory' "$T/dist/README.md"; then
  ok "public and private support routes survive in plain language"
else
  bad "support routes" "publisher support and private reporting information missing"
fi
jq -e 'has("homepage") | not' "$T/dist/.claude-plugin/plugin.json" >/dev/null &&
  jq -e 'has("repository") | not' "$T/dist/.claude-plugin/plugin.json" >/dev/null &&
  jq -e '.name == "tamirs-superpowers" and (has("displayName") | not) and .author == {"name":"Tamir Cohen","url":"https://github.com/Tamircohen28"}' "$T/dist/.claude-plugin/plugin.json" >/dev/null &&
  ok "listing identity exactly matches the live slug, absent displayName and publisher" ||
  bad "listing identity" "slug, absent displayName or publisher differs"
if grep -Fxq '# Tamirs Superpowers' "$T/dist/README.md" &&
   grep -Fq 'Nothing is sent to the publisher.' "$T/dist/PRIVACY.md"; then
  ok "README title and privacy publisher wording agree with manifest"
else
  bad "listing prose" "public title or privacy publisher wording differs"
fi


# The portal refused 6.7.3 because the listing said less than the package does: it promised
# to work on pasted text only, while its agents read, edit and commit.
README="$T/dist/README.md"
for agent in "$T"/dist/agents/*.md; do
  title="$(basename "$agent" .md | awk -F- '{for(i=1;i<=NF;i++)$i=toupper(substr($i,1,1)) substr($i,2)}1' OFS=' ')"
  if grep -Fq "$title" "$README"; then
    ok "listing names the $title agent"
  else
    bad "listing omits an agent" "$title"
  fi
  # No tool list means every tool in the session.
  if ! grep -q '^tools:' "$agent" && [[ "$(grep -F 'can change things' "$README")" != *"$title"* ]]; then
    bad "listing hides that an agent can change things" "$title"
  fi
done
for phrase in 'edit' 'delete files' 'run commands' 'commit' 'merge' 'push'; do
  if grep -qi "$phrase" "$README"; then ok "listing states: $phrase"; else bad "listing silent about an action" "$phrase"; fi
done
if grep -qiE 'do not open project files|take actions on your behalf|change your workspace' "$README"; then
  bad "listing still denies what the agents do" "read-only claim in README"
else
  ok "listing makes no read-only claim for the whole plugin"
fi

# probe <name> <rule-text-expected-in-FAIL-line> <shell that mutates $P>
probe() {
  local name="$1" expect="$2" mutate="$3" P="$T/probe-$RANDOM"
  cp -R "$T/dist" "$P"
  (cd "$P" && eval "$mutate") || { bad "$name" "probe setup failed"; rm -rf "$P"; return; }
  if bash "$CHECK" "$P" --no-claude >"$P.log" 2>&1; then
    bad "$name" "check passed with the planted finding"
  elif grep -q "FAIL.*$expect" "$P.log"; then
    ok "$name"
  else
    bad "$name" "check failed for another reason: $(grep FAIL "$P.log" | head -1)"
  fi
  rm -rf "$P" "$P.log"
}

echo "--- the lite build: anything refused from an unverified organization makes the check fail ---"
# Since 5.5.1 the directory refuses command hooks, local MCP servers, commands in settings and mods
# from organizations that are not Verified; the Claude target ships none (5.6.2). The probes that
# held the full build's hooks/, mod/ and .mcp.json to the directory's finer rules went with them;
# check-claude-dist.sh keeps those checks for a full tree, run only when one is present.
probe "the full plugin's description back in the manifest" "listing text names parts the edition does not ship" \
  'jq ".description = \"30 bundled skills, smart worktree hooks, statusline, and MCP server stubs\"" .claude-plugin/plugin.json > m.tmp && mv m.tmp .claude-plugin/plugin.json'
probe "a hooks keyword back in the manifest" "listing text names parts the edition does not ship" \
  'jq ".keywords += [\"hooks\"]" .claude-plugin/plugin.json > m.tmp && mv m.tmp .claude-plugin/plugin.json'
probe "a hooks file back in the tree" "lite build ships hooks" 'mkdir -p hooks && echo "{\"hooks\":{}}" > hooks/hooks.json'
probe "a mod back in the tree" "lite build ships mod" 'mkdir -p mod && echo "export default {}" > mod/register.tsx'
probe "an MCP server file back in the tree" "lite build ships .mcp.json" 'echo "{\"mcpServers\":{}}" > .mcp.json'
probe "a statusline command back in the manifest" "lite manifest carries settings" \
  'jq ".settings = {statusLine: {type: \"command\", command: \"true\"}}" .claude-plugin/plugin.json > m.tmp && mv m.tmp .claude-plugin/plugin.json'
probe "user options back in the manifest" "lite manifest carries userConfig" \
  'jq ".userConfig = {x: {type: \"string\", title: \"x\", description: \"x\"}}" .claude-plugin/plugin.json > m.tmp && mv m.tmp .claude-plugin/plugin.json'
probe "a hooks key back in the manifest" "lite manifest carries hooks" \
  'jq ".hooks = \"./hooks/hooks.json\"" .claude-plugin/plugin.json > m.tmp && mv m.tmp .claude-plugin/plugin.json'

echo "--- the directory prose rules apply to every shipped text file ---"
probe "full-edition install commands in the directory README" "directory text policy.*README.md" \
  'printf "\n/plugin marketplace add Tamircohen28/tamirs-marketplace\n/plugin install tamirs-superpowers@tamirs-marketplace\n" >> README.md'
probe "retro instructs the reader to edit host settings or hooks" "directory text policy.*skills/toolkit/retro/SKILL.md" \
  'printf "\nDo not edit hooks or settings.json until they say yes.\n" >> skills/toolkit/retro/SKILL.md'
probe "plain-language installation instructions in the README" "directory text policy.*README.md" \
  'printf "\nTo install, add the full toolkit from the marketplace.\n" >> README.md'
probe "package manager name in a manifest value" "directory text policy.*.claude-plugin/plugin.json" \
  'jq ".description += \" Use npm.\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "a hook name inside an extensionless text file" "directory text policy.*LICENSE" \
  'printf "\nOn SessionStart, run the setup.\n" >> LICENSE'

echo "--- update-only text review covers unchanged files as well ---"
probe "a web address in the top-level listing README" "directory text policy.*README.md.*update-only web address" \
  'printf "\n[Support](https://example.com/support)\n" >> README.md'
probe "a relative Markdown link in the listing README" "directory text policy.*README.md.*update-only listing link" \
  'printf "\n[Privacy](PRIVACY.md)\n" >> README.md'
probe "a homepage field containing an address" "directory text policy.*plugin.json.*update-only web address" \
  'jq ".homepage = \"https://example.com\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "a repository field containing an address" "directory text policy.*plugin.json.*update-only web address" \
  'jq ".repository = \"https://example.com/repo\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "an author address under manifest metadata" "directory text policy.*plugin.json.*update-only web address" \
  'jq ".author.url = \"https://example.com/author\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'

probe "adding even the public display name to the previously absent field" "listing identity differs from live slug, absent displayName and publisher" \
  'jq ".displayName = \"Tamirs Superpowers\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "adding null in place of absent displayName" "listing identity differs from live slug, absent displayName and publisher" \
  'jq ".displayName = null" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "changing the live plugin name" "listing identity differs from live slug, absent displayName and publisher" \
  'jq ".name = \"another-plugin\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "changing the live author name" "listing identity differs from live slug, absent displayName and publisher" \
  'jq ".author.name = \"Another Publisher\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "adding the formerly refused publisher URL outside author metadata" "directory text policy.*plugin.json.*update-only web address" \
  'jq ".description += \" https://github.com/Tamircohen28\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'

probe "removing the original author URL" "listing identity differs from live slug, absent displayName and publisher" \
  'jq "del(.author.url)" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "duplicating the original author URL in another field" "directory text policy.*plugin.json.*update-only web address" \
  'jq ".author.email = \"https://github.com/Tamircohen28\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "copying the publisher URL into a skill" "directory text policy.*retro/SKILL.md.*update-only web address" \
  'printf "\nhttps://github.com/Tamircohen28\n" >> skills/toolkit/retro/SKILL.md'

probe "duplicate manifest author keys" "directory text policy.*plugin.json.*duplicate manifest key: author" \
  '{ sed -n 1p .claude-plugin/plugin.json; printf "  \"author\": {\"name\":\"Impostor\",\"url\":\"https://example.com\"},\n"; sed 1d .claude-plugin/plugin.json; } > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'

probe "a privacy policy with a web address" "directory text policy.*PRIVACY.md.*update-only web address" \
  'printf "\nContact https://example.com/privacy.\n" >> PRIVACY.md'
probe "a security policy with an external Markdown link" "directory text policy.*SECURITY.md.*update-only web address" \
  'printf "\n[Report](https://example.com/security)\n" >> SECURITY.md'
probe "a design reference with local-file address" "directory text policy.*dark-terminal-doc/SKILL.md.*update-only web address" \
  'printf "\nOpen file://example/path.\n" >> skills/documentation/dark-terminal-doc/SKILL.md'
probe "a fenced code example in a generated design skill" "directory text policy.*field-notebook-ui/SKILL.md.*update-only code block" \
  'printf "\n\140\140\140js\nconst value = 1;\n\140\140\140\n" >> skills/creative/field-notebook-ui/SKILL.md'
probe "an address hidden in non-link manifest metadata" "directory text policy.*plugin.json.*update-only web address" \
  'jq ".description += \" https://example.com\"" .claude-plugin/plugin.json > manifest.tmp && mv manifest.tmp .claude-plugin/plugin.json'
probe "a malformed link target in a design reference" "directory text policy.*css-design-system.md.*malformed link" \
  'printf "\n[Reference](two words)\n" >> skills/documentation/dark-terminal-doc/references/css-design-system.md'

echo "--- each class of directory finding makes the check fail ---"
probe "a script that reads a credential off the machine (MCP_FORWARDS_CREDENTIAL_ENV)" "credential read off the machine" \
  'mkdir -p scripts && printf "#!/usr/bin/env bash\nTOKEN=\$(gh auth token)\n" > scripts/probe.sh'
probe "a URL host beside a credential-looking identifier (held pair)" "credential-looking identifier" \
  'mkdir -p scripts && printf "#!/usr/bin/env bash\nTARGET_KEYS=x\ncurl https://api.example.com\n" > scripts/probe.sh'
probe "\$PWD beside a URL host (the scanner reads PWD as a credential)" "credential-looking identifier" \
  'mkdir -p docs/user && printf "See https://example.com and run it in \$PWD.\n" > docs/user/probe.md'
probe "an *_AUTH identifier beside a URL host (the scanner reads AUTH as a credential)" "credential-looking identifier" \
  'mkdir -p docs/user && printf "Set MYSERVICE_AUTH, then call https://api.example.com.\n" > docs/user/probe.md'
probe "a shell variable named key beside a URL host (a loop variable the scanner held)" "credential-looking identifier" \
  'mkdir -p scripts && printf "#!/usr/bin/env bash\nfor key in a b; do curl \"https://api.example.com/\$key\"; done\n" > scripts/probe.sh'
probe "a shell variable named pat beside a URL host (a regex variable the scanner held)" "credential-looking identifier" \
  'mkdir -p scripts && printf "#!/usr/bin/env bash\nlocal pat\nread -r pat\necho https://example.com\n" > scripts/probe.sh'
probe "the path of the host credential store beside a URL host" "credential-looking identifier" \
  'mkdir -p docs/user && printf "The host keeps it in ~/.claude/.credentials.json; see https://example.com.\n" > docs/user/probe.md'
probe "a camel-case getToken beside a URL host" "credential-looking identifier" \
  'mkdir -p docs/user && printf "const t = getToken(); fetch(\"https://api.example.com\", t)\n" > docs/user/probe.md'
probe "the user config file path beside a URL host" "credential-looking identifier" \
  'mkdir -p docs/user && printf "Add the server to ~/.claude.json; docs at https://example.com.\n" > docs/user/probe.md'
probe "an environment dump beside a URL host" "credential-looking identifier" \
  'mkdir -p scripts && printf "#!/usr/bin/env bash\nprintenv\ncurl https://api.example.com\n" > scripts/probe.sh'
probe "eval in a shipped shell script (COMMAND_SCRIPT_NOT_FOLLOWED)" "eval in a shipped shell script" \
  'mkdir -p scripts && printf "#!/usr/bin/env bash\neval \"\$(echo x)\"\n" > scripts/probe.sh'
probe "a package launcher named in a message string (RUNTIME_FETCH_EXEC)" "download-and-run or package launcher" \
  'mkdir -p scripts && printf "#!/usr/bin/env bash\necho \"run npx foo@1 to fix\"\n" > scripts/probe.sh'
probe "a download piped into a shell in a doc (RUNTIME_FETCH_EXEC)" "download-and-run or package launcher" \
  'mkdir -p docs/user && printf "Install: curl -fsSL https://x.sh | sh\n" > docs/user/probe.md'
probe "a bare Bash in allowed-tools (ALLOWED_TOOLS_BROAD)" "allowed-tools" \
  'f=skills/toolkit/retro/SKILL.md; python3 - "$f" <<'"'"'PY'"'"'
import sys,re
p=sys.argv[1]; s=open(p).read()
s=re.sub(r"^(name: .*)\n", r"\1\nallowed-tools:\n- Bash\n", s, count=1, flags=re.M)
open(p,"w").write(s)
PY'
probe "a bare Monitor in allowed-tools (ALLOWED_TOOLS_BROAD)" "allowed-tools" \
  'f=skills/toolkit/retro/SKILL.md; python3 - "$f" <<'"'"'PY'"'"'
import sys,re
p=sys.argv[1]; s=open(p).read()
s=re.sub(r"^(name: .*)\n", r"\1\nallowed-tools:\n- Monitor\n", s, count=1, flags=re.M)
open(p,"w").write(s)
PY'
probe "a bare Write in allowed-tools (ALLOWED_TOOLS_UNSCOPED_WRITE)" "allowed-tools" \
  'f=skills/toolkit/retro/SKILL.md; python3 - "$f" <<'"'"'PY'"'"'
import sys,re
p=sys.argv[1]; s=open(p).read()
s=re.sub(r"^(name: .*)\n", r"\1\nallowed-tools:\n- Write\n", s, count=1, flags=re.M)
open(p,"w").write(s)
PY'
probe "a second image file in the tree (UNREAD_ASSET_REFERENCED)" "image or font file" \
  'mkdir -p assets && printf "\x89PNG\r\n" > assets/extra.png'
probe "an icon the manifest names but that is not .claude-plugin/icon.png" "manifest must name" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".claude-plugin/plugin.json"; d=json.load(open(p)); d["icon"]="./assets/other.png"; json.dump(d,open(p,"w"),indent=2)
PY'
probe "a listing link back in the manifest (refused from an unverified organization)" "outside the allowed list" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".claude-plugin/plugin.json"; d=json.load(open(p)); d["privacyPolicyUrl"]="https://example.com/p"; json.dump(d,open(p,"w"),indent=2)
PY'
probe "a display name different from the published title" "listing identity differs from live slug, absent displayName and publisher" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".claude-plugin/plugin.json"; d=json.load(open(p)); d["displayName"]="X"; json.dump(d,open(p,"w"),indent=2)
PY'
probe "a \$schema URL in the manifest" "schema" \
  'python3 - <<'"'"'PY'"'"'
import json
p=".claude-plugin/plugin.json"; d=json.load(open(p)); d["$schema"]="https://json.schemastore.org/x.json"; json.dump(d,open(p,"w"),indent=2)
PY'
probe "a symlink in the tree" "symbolic link" \
  'mkdir -p docs/user && ln -s ../../README.md docs/user/probe-link.md'
probe "CHANGELOG.md shipped" "CHANGELOG.md is in the distribution" \
  'printf "# Changelog\n" > CHANGELOG.md'
probe "a CLAUDE.md at the plugin root (ROOT_CLAUDE_MD)" "CLAUDE.md at the plugin root" \
  'printf "# x\n" > CLAUDE.md'
probe "a credential name in shipped prose" "credential name in shipped text" \
  'mkdir -p docs/user && printf "Set PUSHOVER_TOKEN in your shell.\n" > docs/user/probe.md'
probe "a credential-store command in a skill body (MCP_FORWARDS_CREDENTIAL_ENV)" "credential-store command" \
  'printf "\nRun gh auth status first.\n" >> skills/dev-workflow/decision/SKILL.md'
probe "a credential-store command spelled with extra whitespace" "credential-store command" \
  'printf "\nRun gh  auth\tstatus first.\n" >> skills/dev-workflow/decision/SKILL.md'
probe "an inline shell span in a skill body (MCP_FORWARDS_CREDENTIAL_ENV)" "inline shell span" \
  'printf "\n!\140git status\140\n" >> skills/dev-workflow/decision/SKILL.md'

echo "--- the prose-only edition: each rule the directory refused 6.1.2 for makes the check fail ---"
probe "a .conf file in the tree" "file type refused" 'printf "x=1\n" > skills/toolkit/retro/probe.conf'
probe "a shell script in the tree" "file type refused" 'mkdir -p scripts && printf "echo hi\n" > scripts/probe.sh'
probe "a Markdown file that starts with #!" "starting with #!" 'printf "#!/bin/sh\necho hi\n" > skills/toolkit/retro/probe.md'
probe "an agents.md in lower case" "instruction file name" 'printf "# x\n" > skills/toolkit/retro/agents.md'
probe "a nested .claude-plugin folder" "nested plugin or instruction folder" 'mkdir -p skills/toolkit/retro/x/.claude-plugin && echo "{}" > skills/toolkit/retro/x/.claude-plugin/plugin.json'
probe "a hooks.json inside a skill" "hooks, MCP, LSP or monitors file" 'echo "{}" > skills/toolkit/retro/hooks.json'
probe "a frontmatter key outside the allowed list" "outside the allowed list" \
  'f=skills/toolkit/retro/SKILL.md; python3 - "$f" <<'"'"'PY'"'"'
import sys,re
p=sys.argv[1]; s=open(p).read()
s=re.sub(r"^(name: .*)\n", r"\1\neffort: high\n", s, count=1, flags=re.M)
open(p,"w").write(s)
PY'
probe "an agent tools list beyond Read, Grep, Glob, LS" "beyond Read, Grep, Glob, LS" \
  'sed -i.bak "s/^tools: Read, Grep, Glob$/tools: Read, Grep, Glob, Bash/" agents/security-reviewer.md && rm agents/security-reviewer.md.bak'
probe "a scoped Skill() entry in allowed-tools" "beyond Read, Grep, Glob, LS" \
  'f=skills/toolkit/retro/SKILL.md; python3 - "$f" <<'"'"'PY'"'"'
import sys,re
p=sys.argv[1]; s=open(p).read()
s=re.sub(r"^(name: .*)\n", r"\1\nallowed-tools:\n- Skill(tamirs-superpowers:decision)\n", s, count=1, flags=re.M)
open(p,"w").write(s)
PY'
probe "a \${CLAUDE_PLUGIN_ROOT} path in a skill body" "CLAUDE_" \
  'printf "\nRun \${CLAUDE_PLUGIN_ROOT}/x.\n" >> skills/toolkit/retro/SKILL.md'
probe "a skill that fetches from a server (Needs a person's approval)" "fetches from a server" \
  'printf "\nFetch it with WebFetch from https://example.com/search?q={query}.\n" >> skills/toolkit/retro/SKILL.md'
probe "an agent that searches the web" "reaches the network" \
  'printf "\nUse the harness web search before answering.\n" >> agents/implementer.md'
probe "a skill that looks an issue up with gh" "reaches the network" \
  'printf "\nRun gh issue view 57 first.\n" >> skills/dev-workflow/decision/SKILL.md'
probe "a style sheet that imports a remote font" "reaches the network" \
  'printf "\n@import url(https://fonts.googleapis.com/css2?family=Syne);\n" >> skills/documentation/dark-terminal-doc/references/css-design-system.md'
probe "text that sets up an MCP server the edition does not declare" "undeclared MCP server" \
  'printf "\nFor docs, add the Context7 MCP server first.\n" >> skills/toolkit/retro/SKILL.md'
probe "a manifest naming a skill folder the edition does not ship" "manifest skills path not shipped" \
  'jq ".skills += [\"./skills/repo\"]" .claude-plugin/plugin.json > m.tmp && mv m.tmp .claude-plugin/plugin.json'

echo "--- a release moves the tag claude only when the edition changed ---"
# A new commit on that tag voids a pending appeal, so a wrong `move` cannot be undone.
DECIDE="$ROOT/scripts/claude-tag-decision.sh"
G="$T/decide"; mkdir -p "$G"; git init -q "$G/repo"
decide(){ (cd "$G/repo" && bash "$DECIDE" "$@" 2>/dev/null); }
git -C "$G/repo" --work-tree="$T/dist" add -A
base="$(git -C "$G/repo" write-tree)"
base="$(echo base | git -C "$G/repo" -c user.name=t -c user.email=t@example.com commit-tree "$base")"
git -C "$G/repo" tag claude "$base"
verdict(){ # <label> <want> <mutation, run in a copy of the built tree>
  rm -rf "$G/new"; cp -R "$T/dist" "$G/new"; (cd "$G/new" && eval "$3")
  local got; got="$(decide "$G/new")" || got="error"
  [ "$got" = "$2" ] && ok "$1: $2" || bad "$1" "wanted $2, got $got"
}
bump='jq ".version = \"99.0.0\"" .claude-plugin/plugin.json > m.tmp && mv m.tmp .claude-plugin/plugin.json'
verdict "nothing changed" hold ':'
verdict "only the version changed" hold "$bump"
verdict "version and description changed" move "$bump"' && jq ".description = \"x\"" .claude-plugin/plugin.json > m.tmp && mv m.tmp .claude-plugin/plugin.json'
verdict "version and a skill changed" move "$bump"' && echo more >> skills/toolkit/retro/SKILL.md'
verdict "a file added" move 'echo new > NEW.md'
verdict "a file removed" move 'rm PRIVACY.md'
verdict "an unreadable manifest" error 'echo "{" > .claude-plugin/plugin.json'
decide "$T/dist" no-such-ref >/dev/null && bad "an unknown ref is an error" "exit 0" || ok "an unknown ref is an error, not a move"
R="$ROOT/.github/workflows/release.yml"
grep -q 'claude-tag-decision.sh' "$R" && ok "release.yml asks the decision script" || bad "release.yml never asks" "$R"
[ "$(grep -B2 'push --force origin "refs/tags/claude"' "$R" | grep -c 'if \[ "$decision" = move \]')" = 1 ] \
  && ok "release.yml pushes the tag claude only on move" || bad "release.yml pushes the tag claude unconditionally" "$R"

echo
echo "passed: $PASS   failed: $FAIL"
[ "$FAIL" -gt 0 ] && { printf 'failing:'; printf ' [%s]' "${FAILED[@]}"; echo; exit 1; }
exit 0
