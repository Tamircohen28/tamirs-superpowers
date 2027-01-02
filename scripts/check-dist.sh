#!/usr/bin/env bash
# check-dist.sh — hold one host's distribution (built by build-dist.sh) to that host's
# rules.
#
# WHY A SECOND CHECKER
#   check-claude-dist.sh encodes Anthropic's plugin directory: forty-odd readings of a
#   scanner whose rules were learned one validation at a time. The other hosts have no
#   such scanner, but each has a parser with hard edges — Codex rejects an unknown key
#   in a hooks file and knows twelve events, Cursor requires `"version": 1` on its
#   bundle and a declared variable behind every `${VAR}` in its mcp.json, the Agent
#   Plugins manifest needs its `$schema` — and every host shares the structural rules a
#   tarball must meet (no symlinks, no binary the host cannot read, one version
#   everywhere). This script is the per-target table of those rules. A rule learned
#   from a real host failure goes here with the failure quoted, the way the Claude
#   checker does, and tests/test-dist.sh plants the shape to prove the rule fires.
#
# Usage: check-dist.sh <dist-dir> --target <claude-full|codex|codex-directory|cursor|cursor-marketplace|gemini|antigravity|opencode|agent-plugins> [--source <repo-root>]
#   For --target claude use check-claude-dist.sh.
# shellcheck disable=SC2015,SC2016  # `test && ok || bad` is the intended shape: ok() never fails; the single-quoted xargs bodies are literal shell
set -uo pipefail

DIST=""; TARGET=""; SRC=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --source) SRC="$2"; shift 2 ;;
    -h|--help) sed -n '2,/^set -uo/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//; $d'; exit 0 ;;
    *) DIST="$1"; shift ;;
  esac
done
[[ -n "$DIST" && -d "$DIST" && -n "$TARGET" ]] || { echo "usage: check-dist.sh <dist-dir> --target <claude-full|codex|codex-directory|cursor|cursor-marketplace|gemini|antigravity|opencode|agent-plugins> [--source <repo-root>]" >&2; exit 2; }
[[ "$TARGET" != "claude" ]] || { echo "check-dist: use check-claude-dist.sh for the Claude tree" >&2; exit 2; }
DIST="$(cd "$DIST" && pwd)"
SRC="${SRC:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

PASS=0; FAIL=0; FAILED=()
ok()  { PASS=$((PASS+1)); echo "  ok   $1"; }
bad() { FAIL=$((FAIL+1)); FAILED+=("$1"); echo "  FAIL $1${2:+ — $2}"; }
has() { [[ -e "$DIST/$1" ]]; }

echo "--- structure [$TARGET] ---"
n="$(find "$DIST" -type f | wc -l | tr -d ' ')"
[[ "$n" -gt 0 && "$n" -le 2000 ]] && ok "$n files" || bad "file count out of range" "$n"
links="$(find "$DIST" -type l | head -3)"
[[ -z "$links" ]] && ok "no symbolic links" || bad "symbolic link(s) in the tree" "$(echo "$links" | tr '\n' ' ')"
bins="$(find "$DIST" -type f -print0 | xargs -0 file --mime-type 2>/dev/null | sed -E 's/:[[:space:]]+/: /' | grep -vE ': (text/|application/(json|xml|javascript|ecmascript|x-sh|x-shellscript|x-python|toml|x-yaml|yaml|x-ndjson)|image/svg|image/(png|jpeg|gif|webp)|font/|application/(x-)?font|inode/x-empty|application/x-empty)' | head -3)"
[[ -z "$bins" ]] && ok "every file is text, an image or a font" || bad "binary file(s) a host cannot read" "$(echo "$bins" | tr '\n' ' ')"
badjson="$(find "$DIST" -type f -name '*.json' -print0 | xargs -0 -n1 sh -c 'python3 -m json.tool "$0" >/dev/null 2>&1 || echo "$0"' | head -3)"
[[ -z "$badjson" ]] && ok "every .json file parses" || bad "unparseable JSON" "$(echo "$badjson" | tr '\n' ' ')"
for f in README.md LICENSE PRIVACY.md SECURITY.md plugin-version.json; do
  has "$f" && ok "$f present" || bad "$f missing"
done
for absent in CHANGELOG.md docs/engineering docs/changelog tests evals Makefile .github mod/mods.test.tsx; do
  has "$absent" && bad "$absent is shipped" "it belongs to the source repository" || ok "$absent is not shipped"
done
# Secrets never ship, whatever the host.
leak="$(grep -rnE '(ghp|gho|ghu|ghs|github_pat)_[A-Za-z0-9_]{20,}|sk-ant-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}' "$DIST" 2>/dev/null | head -2)"
[[ -z "$leak" ]] && ok "no credential-shaped literal" || bad "credential-shaped literal in the tree" "$leak"

echo "--- version [$TARGET] ---"
ver="$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['version'])" "$DIST/plugin-version.json" 2>/dev/null)"
[[ -n "$ver" ]] && ok "plugin-version.json says $ver" || bad "plugin-version.json unreadable"
for m in plugin.json .claude-plugin/plugin.json .codex-plugin/plugin.json .cursor-plugin/plugin.json gemini-extension.json; do
  has "$m" || continue
  # Antigravity's plugin.json is a closed {name, description} schema with no version field.
  [[ "$TARGET" == "antigravity" && "$m" == "plugin.json" ]] && continue
  mv_="$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('version',''))" "$DIST/$m")"
  [[ "$mv_" == "$ver" ]] && ok "$m is $ver" || bad "$m version differs" "$mv_"
done

echo "--- skills [$TARGET] ---"
if [[ -d "$DIST/skills" ]]; then
  shipped="$(find "$DIST/skills" -name SKILL.md -not -path '*/fixtures/*' -not -path '*/_contract/*' | wc -l | tr -d ' ')"
  if [[ "$TARGET" == "codex-directory" ]]; then
    [[ "$shipped" -gt 0 ]] && ok "$shipped instruction-only skills (a chosen subset, like the Claude directory edition)" || bad "no skills"
  elif [[ -d "$SRC/skills" ]]; then
    canon="$(find "$SRC/skills" -name SKILL.md -not -path '*/fixtures/*' -not -path '*/_contract/*' | wc -l | tr -d ' ')"
    [[ "$shipped" == "$canon" ]] && ok "$shipped skills, the same as the source" || bad "skill count differs from the source" "$shipped vs $canon"
  else
    [[ "$shipped" -gt 0 ]] && ok "$shipped skills" || bad "no skills"
  fi
  badname="$(find "$DIST/skills" -name SKILL.md -not -path '*/fixtures/*' -not -path '*/_contract/*' -print0 | xargs -0 -n1 sh -c 'd="$(basename "$(dirname "$0")")"; n="$(sed -n "s/^name: *//p" "$0" | head -1 | tr -d "\"'"'"'")"; [ "$n" = "$d" ] || echo "$0 ($n)"' | head -3)"
  [[ -z "$badname" ]] && ok "every skill's name matches its folder (Agent Skills rule)" || bad "skill name differs from its folder" "$(echo "$badname" | tr '\n' ' ')"
fi

# The Cursor runtime contract, shared by the cursor subset and its marketplace edition.
cursor_runtime_checks() {
  if has platforms/cursor/hooks.json; then
    v="$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('version',''))" "$DIST/platforms/cursor/hooks.json")"
    [[ "$v" == "1" ]] && ok "Cursor hooks bundle declares version 1" || bad "Cursor hooks bundle version is not 1" "$v"
  fi
  if has platforms/cursor/mcp.json && has .cursor-plugin/plugin.json; then
    python3 - "$DIST/platforms/cursor/mcp.json" "$DIST/.cursor-plugin/plugin.json" <<'PY' && ok "every \${VAR} in the Cursor mcp.json is a declared plugin variable" || bad "an undeclared \${VAR} in the Cursor mcp.json" "see above"
import json, re, sys
mcp = open(sys.argv[1]).read(); man = json.load(open(sys.argv[2]))
declared = set((man.get("variables") or {}).get("properties", {}).keys())
used = set(re.findall(r'\$\{([A-Z][A-Z0-9_]*)\}', mcp)) - {"CURSOR_PLUGIN_ROOT", "CLAUDE_PLUGIN_ROOT"}
missing = used - declared
for m in sorted(missing): print("    undeclared: " + m)
sys.exit(1 if missing else 0)
PY
  fi
}

case "$TARGET" in
  claude-full)
    echo "--- claude-full (what the Claude app and the CLI install from the marketplace) ---"
    has .claude-plugin/plugin.json && ok ".claude-plugin/plugin.json present" || bad ".claude-plugin/plugin.json missing" "the app reads the manifest from there only"
    # claude.ai skipped a plugin whose valid root manifest had a second one below it:
    # "plugin.json must be at .claude-plugin/plugin.json at the plugin root; found nested:
    # claude-directory/.claude-plugin/plugin.json" (career-ops-hq/career-ops#6387).
    nested="$(cd "$DIST" && find . -path '*/.claude-plugin/*' \( -name plugin.json -o -name marketplace.json \) ! -path './.claude-plugin/plugin.json' | head -3)"
    [[ -z "$nested" ]] && ok "one plugin manifest in the tree, and no marketplace manifest" || bad "a second Claude manifest is shipped" "the Claude app skips the plugin: $(echo "$nested" | tr '\n' ' ')"
    # claude.com/docs/plugins/build: "A top-level bin/ directory stops claude.ai and Cowork
    # from installing the plugin at all."
    has bin && bad "a top-level bin/ is shipped" "claude.ai and Cowork refuse the whole plugin" || ok "no top-level bin/"
    for absent in plugins .codex-plugin .cursor-plugin .cursor .gemini .opencode .agents gemini-extension.json opencode.json; do
      has "$absent" && bad "$absent is shipped" "it belongs to another host or another plugin" || ok "$absent is not shipped"
    done
    if has .claude-plugin/plugin.json; then
      full_err="$(python3 - "$DIST" "$SRC" <<'PY'
import json, os, re, sys
dist, src = sys.argv[1], sys.argv[2]
load = lambda r, p: json.load(open(os.path.join(r, p), encoding="utf-8"))
m = load(dist, ".claude-plugin/plugin.json"); bad = []
# The full edition is the full plugin: the manifest is the source's, unedited.
if m != load(src, ".claude-plugin/plugin.json"): bad.append("the manifest differs from the source manifest")
for key in ("icon", "types", "mcpServers", "hooks", "skills", "agents", "outputStyles"):
    v = m.get(key)
    for path in ([v] if isinstance(v, str) else v if isinstance(v, list) else []):
        if not os.path.exists(os.path.join(dist, path)): bad.append("%s names %s, which is not shipped" % (key, path))
hooks_file = os.path.join(dist, "hooks", "hooks.json")
if not os.path.isfile(hooks_file): bad.append("hooks/hooks.json is not shipped")
else:
    # Same hooks as the source, with only the fields the Claude app's import is known to
    # accept, and every guard the source marks onFailure: "block" failing closed by itself.
    FIELDS = {"type", "command", "timeout", "statusMessage"}
    flat = lambda r: [(ev, g.get("matcher"), h) for ev, gs in load(r, "hooks/hooks.json")["hooks"].items() for g in gs for h in g["hooks"]]
    ours, theirs = flat(dist), flat(src)
    if len(ours) != len(theirs): bad.append("hooks/hooks.json has %d hooks, the source %d" % (len(ours), len(theirs)))
    for (ev, m1, h), (ev2, m2, s) in zip(ours, theirs):
        if set(h) - FIELDS: bad.append("hook field(s) the Claude app may refuse: %s in %s" % (", ".join(sorted(set(h) - FIELDS)), ev))
        if (ev, m1) != (ev2, m2) or not h["command"].startswith(s["command"]) or any(h.get(k) != s.get(k) for k in ("type", "timeout", "statusMessage")):
            bad.append("a %s hook differs from the source" % ev)
        closed = h["command"].endswith("rc=2; }; exit $rc")
        if closed != (s.get("onFailure") == "block"): bad.append("a %s guard does not fail closed" % ev)
        if not closed and h["command"] != s["command"]: bad.append("a %s hook command differs from the source" % ev)
for f in ("hooks/hooks.json", ".mcp.json", ".claude-plugin/plugin.json"):
    p = os.path.join(dist, f)
    if not os.path.isfile(p): bad.append(f + " is not shipped"); continue
    for ref in re.findall(r'\$\{CLAUDE_PLUGIN_ROOT\}(?:\\")?/([A-Za-z0-9_./-]+)', open(p, encoding="utf-8").read()):
        if not os.path.exists(os.path.join(dist, ref)): bad.append("%s runs %s, which is not shipped" % (f, ref))
for d in ("agents", "output-styles", "mod"):
    want = {f for f in os.listdir(os.path.join(src, d)) if ".test." not in f}
    have = set(os.listdir(os.path.join(dist, d))) if os.path.isdir(os.path.join(dist, d)) else set()
    if want - have: bad.append("%s/ is missing %s" % (d, ", ".join(sorted(want - have))))
# Rules of the app's upload check that the CLI does not have (the refusal of 6.7.4, 2027-01-02):
# it reads every SKILL.md at any depth, wants each name once, and allows no tag such as <id>
# in a description. when_to_use is shown with the description, so it follows the same rule.
names = {}
for folder, _, files in os.walk(os.path.join(dist, "skills")):
    if "SKILL.md" not in files: continue
    rel = os.path.relpath(folder, dist)
    fm = re.match(r"---\n(.*?)\n---\n", open(os.path.join(folder, "SKILL.md"), encoding="utf-8").read(), re.S)
    fields = dict(re.findall(r"^([A-Za-z_-]+):[ ]*(.*(?:\n[ ].*)*)", fm.group(1), re.M)) if fm else {}
    if not fields.get("name") or not fields.get("description"): bad.append("%s has no name or description" % rel)
    names.setdefault(fields.get("name", "").strip("'\""), []).append(rel)
    for key in ("description", "when_to_use"):
        tag = re.search(r"<[^<>]+>", fields.get(key, ""))
        if tag: bad.append("the Claude app refuses a tag in a %s: %s in %s" % (key, tag.group(0), rel))
for name, where in names.items():
    if len(where) > 1: bad.append("duplicate skill name %s: %s" % (name, ", ".join(sorted(where))))
print("; ".join(bad[:4]))
PY
)" || full_err="${full_err:-the manifest could not be read}"
      [[ -z "$full_err" ]] && ok "the source's own manifest and hooks, and every file they name is shipped" || bad "the full edition is not the full plugin" "$full_err"
    fi
    ;;
  codex)
    echo "--- codex ---"
    # Measured on codex-cli 0.163.0 (tests/hooks/test-codex-contract.sh provenance): a plugin
    # with a root Agent Plugins plugin.json has its hook sources emptied before any hooks
    # path is read, whichever manifest names them. The Codex subset ships the overlay route.
    has plugin.json && bad "root plugin.json is shipped" "Codex 0.163.0 empties a plugin's hook sources when a root Agent Plugins manifest is present" || ok "no root Agent Plugins manifest (Codex would drop every hook)"
    has .codex-plugin/plugin.json && ok ".codex-plugin/plugin.json present (the Codex route)" || bad ".codex-plugin/plugin.json missing"
    has platforms/codex/hooks.json && ok "platforms/codex/hooks.json present" || bad "platforms/codex/hooks.json missing"
    has hooks/hooks.json && bad "hooks/hooks.json is shipped" "Codex's HooksFile rejects its modules key; only the generated file ships" || ok "the Claude hooks file is not shipped"
    has mod && bad "mod/ is shipped" "Codex runs no mod" || ok "no mod"
    if has platforms/codex/hooks.json; then
      python3 - "$DIST/platforms/codex/hooks.json" "$DIST" <<'PY' && ok "Codex hooks file: no modules, onFailure only where Codex honours it, Codex events only, every script present" || bad "Codex hooks file breaks a Codex rule" "see above"
import json, os, re, sys
d = json.load(open(sys.argv[1])); dist = sys.argv[2]
allowed = {"SessionStart","SessionEnd","SubagentStart","UserPromptSubmit","PreToolUse","PermissionRequest","PostToolUse","PreCompact","PostCompact","SubagentStop","Stop","Interrupt"}
bad = []
if set(d) - {"description", "hooks"}: bad.append("unknown top-level key: %s" % (set(d) - {"description","hooks"}))
for ev, groups in d.get("hooks", {}).items():
    if ev not in allowed: bad.append("event Codex lacks: " + ev)
    for g in groups:
        for h in g.get("hooks", []):
            # Codex 0.173.0+ (openai/codex#62831): any onFailure value but continue|block fails to
            # deserialize and drops the whole file; block on SessionEnd or an async command makes
            # discovery skip that hook.
            if "onFailure" in h:
                of = h["onFailure"]
                if of not in ("continue", "block"): bad.append("onFailure %r (Codex accepts continue|block) on %s" % (of, h.get("command","")))
                elif of == "block" and (ev == "SessionEnd" or h.get("async") is True): bad.append("onFailure: block on %s %s, where Codex skips the hook" % (ev, h.get("command","")))
            m = re.search(r'\$\{CLAUDE_PLUGIN_ROOT\}"?/([^ "]+)', h.get("command",""))
            if m and not os.path.exists(os.path.join(dist, m.group(1))): bad.append("missing script " + m.group(1))
for b in bad: print("    " + b)
sys.exit(1 if bad else 0)
PY
    fi
    if has .codex-plugin/plugin.json; then
      h="$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('hooks',''))" "$DIST/.codex-plugin/plugin.json")"
      [[ "$h" == "./platforms/codex/hooks.json" ]] && ok ".codex-plugin/plugin.json hooks -> ./platforms/codex/hooks.json" || bad ".codex-plugin/plugin.json hooks points elsewhere" "$h"
    fi
    ;;
  cursor)
    echo "--- cursor ---"
    has .cursor-plugin/plugin.json && ok ".cursor-plugin/plugin.json present" || bad ".cursor-plugin/plugin.json missing"
    has platforms/cursor/hooks.json && ok "platforms/cursor/hooks.json present" || bad "platforms/cursor/hooks.json missing"
    has hooks/hooks.json && bad "hooks/hooks.json is shipped" "Cursor cannot read the Claude-format file and would bind to it by default" || ok "the Claude hooks file is not shipped"
    has mod && bad "mod/ is shipped" "Cursor runs no mod" || ok "no mod"
    cursor_runtime_checks
    [[ -d "$DIST/.cursor/rules" ]] && ok ".cursor/rules present" || bad ".cursor/rules missing"
    [[ -d "$DIST/agents" ]] && ok "agents/ present" || bad "agents/ missing"
    ;;
  gemini)
    echo "--- gemini ---"
    has gemini-extension.json && ok "gemini-extension.json present" || bad "gemini-extension.json missing"
    [[ -d "$DIST/.gemini/skills" ]] && ok ".gemini/skills mirror present (dereferenced)" || bad ".gemini/skills missing"
    # Gemini CLI 0.64.0 runs hooks from <extension>/hooks/hooks.json only (loadExtensionHooks
    # reads the `hooks` object of that one path; the manifest cannot point elsewhere). The
    # shipped file must be the GENERATED one from scripts/build-gemini-hooks.sh: Gemini
    # event names, anchored Gemini tool matchers, millisecond timeouts, every command
    # through hooks/gemini-wrap.sh. The Claude file would run `/hooks/x.sh` (Gemini never
    # exports CLAUDE_PLUGIN_ROOT) and misname every event but three.
    if has hooks/hooks.json; then
      ok "hooks/hooks.json present (the generated Gemini file)"
      gem_err="$(python3 - "$DIST" <<'PYG'
import json, os, re, sys
dist = sys.argv[1]
d = json.load(open(os.path.join(dist, "hooks/hooks.json")))
events = {"SessionStart", "SessionEnd", "BeforeAgent", "AfterAgent", "BeforeModel", "AfterModel",
          "BeforeToolSelection", "BeforeTool", "AfterTool", "PreCompress", "Notification"}
errs = []
if "modules" in d:
    errs.append("modules key present (a Claude mods key; the Claude file was shipped)")
hooks = d.get("hooks")
if not isinstance(hooks, dict) or not hooks:
    errs.append("no hooks object")
    hooks = {}
for ev, groups in hooks.items():
    if ev not in events:
        errs.append("event %s is not a Gemini event" % ev)
    for g in groups:
        for h in g.get("hooks", []):
            if "onFailure" in h:
                errs.append("%s: onFailure is a Claude key" % ev)
            cmd = h.get("command", "")
            if "${CLAUDE_PLUGIN_ROOT}" in cmd:
                errs.append("%s: ${CLAUDE_PLUGIN_ROOT} (Gemini never exports it)" % ev)
            if "hooks/gemini-wrap.sh" not in cmd:
                errs.append("%s: command does not run through hooks/gemini-wrap.sh" % ev)
            for m in re.findall(r'\$\{extensionPath\}/([^"\s]+)', cmd):
                if not os.path.exists(os.path.join(dist, m)):
                    errs.append("%s: names %s, which the tree does not ship" % (ev, m))
            t = h.get("timeout")
            if t is not None and (not isinstance(t, int) or t < 1000):
                errs.append("%s: timeout %r is not milliseconds (Gemini's unit)" % (ev, t))
print("; ".join(errs[:4]))
PYG
)"
      [[ -z "$gem_err" ]] && ok "hooks/hooks.json keeps Gemini's shape (events, wrapper, timeouts, shipped scripts)" || bad "hooks/hooks.json breaks a Gemini rule" "$gem_err"
    else
      bad "hooks/hooks.json missing" "Gemini runs hooks from this one path; the generated platforms/gemini/hooks.json must be placed here"
    fi
    has hooks/gemini-wrap.sh && ok "hooks/gemini-wrap.sh present" || bad "hooks/gemini-wrap.sh missing" "every Gemini hook command runs through it"
    has policies/tamirs-superpowers.toml && ok "policies/tamirs-superpowers.toml present (deny rules that hold with hooks disabled)" || bad "policies/tamirs-superpowers.toml missing"
    has platforms/gemini/hooks.json && bad "platforms/gemini/hooks.json is shipped" "the generated file belongs at hooks/hooks.json only" || ok "no second copy of the hooks file"
    has mod && bad "mod/ is shipped" || ok "no mod"
    ;;
  antigravity)
    echo "--- antigravity ---"
    # Antigravity's plugin schema is closed (https://antigravity.google/docs/plugins):
    # plugin.json carries exactly name and description, mcp_config.json exactly mcpServers,
    # skills sit one level under skills/, agents under agents/, and no hooks file exists
    # in the format. None of this is measured against a live binary; the registry lists the
    # surface as unverified and the rules here are the documented schema.
    if has plugin.json; then
      keys="$(python3 -c "import json,sys; print(' '.join(sorted(json.load(open(sys.argv[1])).keys())))" "$DIST/plugin.json")"
      [[ "$keys" == "description name" ]] && ok "plugin.json carries exactly name and description" || bad "plugin.json breaks the closed Antigravity schema" "keys: $keys"
    else
      bad "plugin.json missing"
    fi
    if has mcp_config.json; then
      keys="$(python3 -c "import json,sys; print(' '.join(sorted(json.load(open(sys.argv[1])).keys())))" "$DIST/mcp_config.json")"
      [[ "$keys" == "mcpServers" ]] && ok "mcp_config.json carries exactly mcpServers" || bad "mcp_config.json breaks the Antigravity shape" "keys: $keys"
    else
      bad "mcp_config.json missing"
    fi
    for absent in hooks hooks.json mod platforms .agents .gemini gemini-extension.json; do
      has "$absent" && bad "$absent is shipped" "Antigravity's format has no such thing" || ok "$absent is not shipped"
    done
    deep="$(find "$DIST/skills" -mindepth 3 -name SKILL.md 2>/dev/null | head -2)"
    [[ -d "$DIST/skills" && -z "$deep" ]] && ok "skills sit one level under skills/" || bad "skills are not one level deep" "$(echo "$deep" | tr '\n' ' ')"
    nagents="$(find "$DIST/agents" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l | tr -d ' ')"
    [[ "$nagents" -gt 0 ]] && ok "$nagents agents under agents/" || bad "agents/ missing or empty"
    ;;
  opencode)
    echo "--- opencode ---"
    has opencode.json && ok "opencode.json present" || bad "opencode.json missing"
    has AGENTS.md && ok "AGENTS.md present (OpenCode 2 reads only this file)" || bad "AGENTS.md missing"
    [[ -d "$DIST/.opencode" ]] && ok ".opencode adapter present" || bad ".opencode missing"
    # guard.ts runs hooks/lib/write-targets.py; nothing else under hooks/ may ship, and
    # never a manifest or a shell hook: OpenCode executes none.
    has hooks/lib/write-targets.py && ok "hooks/lib/write-targets.py shipped (run by guard.ts)" || bad "hooks/lib/write-targets.py missing" "guard.ts parses every write with it"
    extra_hooks="$(cd "$DIST" && find hooks -type f ! -path hooks/lib/write-targets.py 2>/dev/null | head -3)"
    [[ -z "$extra_hooks" ]] && ok "nothing else under hooks/" || bad "hooks/ is shipped beyond write-targets.py" "$extra_hooks"
    has mod && bad "mod/ is shipped" || ok "no mod"
    ;;
  agent-plugins)
    echo "--- agent-plugins ---"
    if has plugin.json; then
      python3 - "$DIST/plugin.json" <<'PY' && ok "root plugin.json has the 1.0.0 \$schema and a conformant name" || bad "root plugin.json is not a conformant Agent Plugins manifest" "see above"
import json, re, sys
d = json.load(open(sys.argv[1])); bad = []
if d.get("$schema") != "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json": bad.append("$schema: %r" % d.get("$schema"))
n = d.get("name", "")
if not re.fullmatch(r"[a-z0-9][a-z0-9.-]{0,62}[a-z0-9]", n) or "--" in n or ".." in n: bad.append("name: %r" % n)
for b in bad: print("    " + b)
sys.exit(1 if bad else 0)
PY
    else bad "root plugin.json missing"; fi
    if has mcp.json; then
      python3 - "$DIST/mcp.json" <<'PY' && ok "mcp.json: stdio server, single-token command rooted at \${PLUGIN_ROOT}, no Claude-only transport name" || bad "mcp.json breaks the Agent Plugins shape" "see above"
import json, sys
d = json.load(open(sys.argv[1])); bad = []
if "$schema" not in d: bad.append("no $schema")
for name, s in d.get("mcpServers", {}).items():
    if s.get("type") not in ("stdio", "streamable-http"): bad.append("%s: type %r (Agent Plugins knows stdio and streamable-http)" % (name, s.get("type")))
    if s.get("type") == "stdio":
        cmd = s.get("command", "")
        # Spec 1.0.0: `command` is one token (a bare name or ./-relative); placeholders
        # expand in args, env values and cwd only. A ./-relative command needs cwd set to
        # ${PLUGIN_ROOT} or it runs relative to wherever the client happens to be.
        if " " in cmd or "${" in cmd: bad.append("%s: command must be a single token without placeholders (%r)" % (name, cmd))
        elif cmd.startswith("./") and s.get("cwd") != "${PLUGIN_ROOT}": bad.append("%s: a ./-relative command needs cwd \"${PLUGIN_ROOT}\"" % name)
for b in bad: print("    " + b)
sys.exit(1 if bad else 0)
PY
    else bad "mcp.json missing"; fi
    for absent in hooks agents mod .claude-plugin .codex-plugin .cursor-plugin; do
      has "$absent" && bad "$absent is shipped" "the portable package carries skills and MCP only" || ok "$absent is not shipped"
    done
    ;;
  codex-directory)
    echo "--- codex-directory (OpenAI plugin directory) ---"
    # Every rule below quotes the portal's own error list:
    # developers.openai.com/plugins/deploy/submission-errors, and the Claude-to-OpenAI guide
    # developers.openai.com/plugins/guides/submit-claude-plugin.
    has .codex-plugin/plugin.json && ok ".codex-plugin/plugin.json present (plugin_manifest_missing)" || bad ".codex-plugin/plugin.json missing" "plugin_manifest_missing"
    for absent in plugin.json .claude-plugin hooks hooks.json platforms agents commands mcp.json mod output-styles .agents .codex .cursor; do
      has "$absent" && bad "$absent is shipped" "the directory takes skills and one remote MCP server: no hooks, agents, commands, local MCP or another host's files" || ok "$absent is not shipped"
    done
    if has .codex-plugin/plugin.json; then
      python3 - "$DIST/.codex-plugin/plugin.json" "$DIST" <<'PY' && ok "manifest meets the portal's final-submission limits" || bad "manifest breaks a portal rule" "see above"
import json, os, re, sys
d = json.load(open(sys.argv[1], encoding="utf-8")); dist = sys.argv[2]; bad = []
CATS = {"Productivity", "Creativity", "Developer Tools", "Business & Operations", "Data & Analytics",
        "Communication", "Education & Research", "Security", "Finance", "Healthcare", "Travel",
        "Entertainment", "Other"}
n = d.get("name", "")
if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]{0,63}", n): bad.append("plugin_name_format: %r" % n)
if not d.get("description") or len(d["description"]) > 1024: bad.append("plugin_description_too_long or missing")
if not (d.get("author") or {}).get("name"): bad.append("plugin_developer_missing: author.name")
for k in ("hooks", "apps", "agents", "commands", "userConfig", "settings"):
    if k in d: bad.append("field the directory refuses: " + k)
if "mcpServers" in d and d["mcpServers"] != "./.mcp.json": bad.append("mcpServers must be ./.mcp.json, got %r" % d["mcpServers"])
if "mcpServers" in d and not os.path.isfile(os.path.join(dist, ".mcp.json")): bad.append("mcpServers names ./.mcp.json, which is not shipped")
ext = d.get("extensions") or {}
if set(ext) - {"com.openai"}: bad.append("extensions holds keys other than com.openai: %s" % sorted(set(ext) - {"com.openai"}))
oa = ext.get("com.openai") or {}
if set(oa) - {"onboardingSkill", "review", "publication"}: bad.append("extensions.com.openai holds unknown keys: %s" % sorted(set(oa) - {"onboardingSkill", "review", "publication"}))
rv = oa.get("review") or {}
for k in ("test_credentials", "reviewer_instructions"):
    if k in rv or k in oa: bad.append("review metadata must not carry " + k)
tc = rv.get("test_cases")
if "mcpServers" in d:
    if not tc: bad.append("review.test_cases missing: an MCP review needs five positive and three negative cases")
    else:
        pos, neg = tc.get("positive") or [], tc.get("negative") or []
        if len(pos) != 5: bad.append("review.test_cases.positive has %d cases (exactly 5)" % len(pos))
        if len(neg) != 3: bad.append("review.test_cases.negative has %d cases (exactly 3)" % len(neg))
        for c in pos:
            for f in ("description", "prompt", "tools_triggered", "expected_behavior"):
                if not c.get(f): bad.append("positive case %r lacks %s" % (c.get("description", "?")[:30], f))
        for c in neg:
            for f in ("description", "prompt"):
                if not c.get(f): bad.append("negative case %r lacks %s" % (c.get("description", "?")[:30], f))
    dr = rv.get("demo_recording_url")
    if dr is not None and not dr.startswith("https://"): bad.append("review.demo_recording_url must be an HTTPS URL")
    for u in ("websiteURL", "privacyPolicyURL", "termsOfServiceURL", "supportURL"):
        if not (d.get("interface") or {}).get(u): bad.append("interface.%s is required for an MCP review" % u)
if d.get("skills") not in ("./skills/", "./skills", "skills", "skills/"): bad.append("plugin_skills_path_unsupported: %r" % d.get("skills"))
i = d.get("interface") or {}
def lim(key, n_, required=True):
    v = i.get(key)
    if v is None:
        if required: bad.append("interface.%s missing" % key)
        return
    if "\n" in v and key != "longDescription": bad.append("interface.%s must be one line" % key)
    if len(v) > n_: bad.append("interface.%s is %d characters (limit %d)" % (key, len(v), n_))
lim("displayName", 30); lim("shortDescription", 30); lim("longDescription", 4000); lim("developerName", 80)
if i.get("category") not in CATS: bad.append("plugin_category_unknown: %r" % i.get("category"))
for u in ("websiteURL", "privacyPolicyURL", "termsOfServiceURL", "supportURL"):
    v = i.get(u)
    if v is not None and (not v.startswith("https://") or len(v) > 1024 or "@" in v.split("/")[2]): bad.append("interface.%s must be an HTTPS URL of at most 1,024 characters" % u)
dp = i.get("defaultPrompt") or []
if len(dp) > 3: bad.append("plugin_default_prompt_too_many")
for p_ in dp:
    if len(p_) > 128: bad.append("plugin_default_prompt_too_long: %r" % p_[:40])
caps = i.get("capabilities") or []
if len(caps) > 20 or any(len(c) > 120 for c in caps): bad.append("interface.capabilities over its limits")
def lum(h):
    c = [int(h[k:k+2], 16) / 255 for k in (1, 3, 5)]
    c = [x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
for key, bg in (("brandColor", "#FFFFFF"), ("brandColorDark", "#212121")):
    v = i.get(key)
    if v is None: continue
    if not re.fullmatch(r"#[0-9A-Fa-f]{6}", v): bad.append("interface.%s must be a six-digit hex color" % key); continue
    a, b = sorted((lum(v), lum(bg)), reverse=True)
    if (a + 0.05) / (b + 0.05) < 2: bad.append("interface.%s has under 2:1 contrast against %s" % (key, bg))
for key in ("logo", "composerIcon"):
    v = i.get(key)
    if v is not None and not os.path.isfile(os.path.join(dist, v)): bad.append("interface.%s names a file that is not shipped: %s" % (key, v))
for b in bad: print("    " + b)
sys.exit(1 if bad else 0)
PY
    fi
    # The hosted server: exactly one remote Streamable HTTP endpoint the portal can scan, no
    # credential in the package (public submissions refuse API keys, bearer tokens and headers).
    if has .mcp.json; then
      python3 - "$DIST/.mcp.json" <<'PY' && ok ".mcp.json declares one remote HTTPS server with no credential" || bad ".mcp.json breaks a portal rule" "see above"
import json, sys
from urllib.parse import urlparse
d = json.load(open(sys.argv[1], encoding="utf-8")); bad = []
servers = d.get("mcpServers") or {}
if len(servers) != 1: bad.append("exactly one MCP server per plugin, found %d" % len(servers))
for name, s in servers.items():
    u = urlparse(s.get("url") or "")
    if u.scheme != "https" or not u.hostname: bad.append("%s: url must be HTTPS" % name)
    if u.hostname in ("localhost", "127.0.0.1") or (u.hostname or "").endswith((".local", ".internal")): bad.append("%s: url is a local endpoint" % name)
    for k in ("command", "args", "env", "cwd"):
        if k in s: bad.append("%s: %s means a local server, which the directory refuses" % (name, k))
    if s.get("headers"): bad.append("%s: nonempty headers are refused" % name)
    auth = ((s.get("extensions") or {}).get("com.openai") or {}).get("auth") or {}
    t = auth.get("type")
    if t not in ("none", "oauth", "mixed"): bad.append("%s: extensions.com.openai.auth.type must be none, oauth or mixed, got %r" % (name, t))
    if t in ("oauth", "mixed"):
        for k in ("authorizationUrl", "tokenUrl", "client"):
            if not auth.get(k): bad.append("%s: %s auth needs %s" % (name, t, k))
    if "clientSecret" in json.dumps(s) or "secret" in (auth.get("client") or {}): bad.append("%s: a client secret is in the package" % name)
for b in bad: print("    " + b)
sys.exit(1 if bad else 0)
PY
    else
      ok "no .mcp.json (skills-only package)"
    fi
    if [[ -d "$DIST/skills" ]]; then
      python3 - "$DIST" <<'PY' && ok "skills: one level under skills/, named, described, unique, within the identity limit, no relative link out of the skill" || bad "a skill breaks a portal rule" "see above"
import json, os, re, sys
dist = sys.argv[1]; skills = os.path.join(dist, "skills"); bad = []; names = set()
plugin = json.load(open(os.path.join(dist, ".codex-plugin", "plugin.json"))).get("name", "")
for root, dirs, files in os.walk(skills):
    if "SKILL.md" in files and os.path.dirname(root) != skills:
        bad.append("skill_manifest_nested: " + os.path.relpath(root, dist))
for name in sorted(os.listdir(skills)):
    sd = os.path.join(skills, name)
    if name.startswith("."): bad.append("skill_directory_hidden: " + name)
    p = os.path.join(sd, "SKILL.md")
    if not os.path.isfile(p): bad.append("skill_manifest_missing: " + name); continue
    text = open(p, encoding="utf-8").read()
    m = re.match(r"^---\n(.*?)\n---\n(.*)$", text, re.S)
    if not m: bad.append("skill_frontmatter_missing: " + name); continue
    fm, body = m.group(1), m.group(2)
    n = re.search(r"^name:\s*['\"]?([^'\"\n]+)", fm, re.M)
    desc = re.search(r"^description:\s*(.+)$", fm, re.M)
    if not n: bad.append("skill_name_missing: " + name); continue
    n = n.group(1).strip()
    if n in names: bad.append("skill_identity_duplicate: " + n)
    names.add(n)
    if len(plugin) + 1 + len(n) > 64: bad.append("skill_identity_too_long: %s:%s" % (plugin, n))
    if not desc: bad.append("skill_description_missing: " + name)
    elif len(desc.group(1).strip().strip("'\"")) > 1024: bad.append("skill_description_too_long: " + name)
    if not body.strip(): bad.append("skill_body_empty: " + name)
    if "user_config" in text or "${CLAUDE_" in text or "$CLAUDE_" in text: bad.append("Claude-only variable or user_config in " + name)
    ag = os.path.join(sd, "agents")
    if os.path.isdir(ag) and not os.path.isfile(os.path.join(ag, "openai.yaml")):
        bad.append("skills/%s/agents/ without openai.yaml (the portal reads that folder as skill agent metadata)" % name)
    for r, _, fs in os.walk(sd):
        for f in fs:
            if not f.endswith(".md"): continue
            fp = os.path.join(r, f)
            for t in re.findall(r"\]\(([^)\s#]+)", open(fp, encoding="utf-8").read()):
                if re.match(r"^[a-z]+:", t): continue
                tgt = os.path.normpath(os.path.join(r, t))
                if not tgt.startswith(sd + os.sep) and tgt != sd: bad.append("relative link out of the skill: %s -> %s" % (os.path.relpath(fp, dist), t))
if not names: bad.append("plugin_runtime_surface_missing: no skill")
for b in bad: print("    " + b)
sys.exit(1 if bad else 0)
PY
    fi
    # A skill that fetches instructions from a server needs a person's review on Anthropic's
    # directory; the OpenAI edition ships the same instruction-only set and holds the same rule.
    fetchers="$(grep -rlE 'WebFetch|raw\.githubusercontent\.com|\{query\}|curl |wget ' "$DIST/skills" 2>/dev/null | sed "s|^$DIST/||" | head -3)"
    [[ -z "$fetchers" ]] && ok "no shipped skill fetches from a server" || bad "a shipped skill fetches from a server" "$(echo "$fetchers" | tr '\n' ' ')"
    mcptext="$(grep -rniE 'context7|mcp__|mcp add|github-mcp' "$DIST" 2>/dev/null | sed "s|^$DIST/||" | cut -c1-120 | head -3)"
    [[ -z "$mcptext" ]] && ok "no shipped text names an MCP server the edition does not declare" || bad "shipped text names an undeclared MCP server" "$(echo "$mcptext" | tr '\n' ' ')"
    # ZIP structure (archive_* errors): at most 5,000 entries and 20 path segments, no
    # backslash, no two paths that collide once case is folded.
    zipbad="$(cd "$DIST" && find . -mindepth 1 | sed 's|^\./||' | python3 -c '
import sys, unicodedata
paths = [l.rstrip("\n") for l in sys.stdin]
seen = {}
if len(paths) > 5000: print("archive_too_many_entries: %d" % len(paths))
for p in paths:
    if "\\" in p: print("archive_member_path_has_backslash: " + p)
    if len(p.split("/")) > 20: print("archive_member_path_too_deep: " + p)
    k = unicodedata.normalize("NFC", p).casefold()
    if k in seen: print("archive_member_path_normalization_collision: %s / %s" % (seen[k], p))
    seen[k] = p
' | head -3)"
    [[ -z "$zipbad" ]] && ok "ZIP-safe paths: entry count, depth, separators, no case collision" || bad "a path the portal's ZIP check refuses" "$zipbad"
    ;;
  cursor-marketplace)
    echo "--- cursor-marketplace ---"
    # Cursor's own submission review (cursor/plugins: create-plugin/skills/review-plugin-submission):
    # a valid manifest with a kebab-case name and coherent metadata, every declared path
    # relative and present, name and description on every skill, agent and command, valid
    # rule frontmatter, a README, and a repository-hosted logo. Every listing and every
    # update is reviewed by hand (cursor.com/help/security-and-privacy/marketplace-security).
    has hooks/hooks.json && bad "hooks/hooks.json is shipped" "Cursor cannot read the Claude-format file and would bind to it by default" || ok "the Claude hooks file is not shipped"
    has mod && bad "mod/ is shipped" "Cursor runs no mod" || ok "no mod"
    has platforms/cursor/hooks.json && ok "platforms/cursor/hooks.json present" || bad "platforms/cursor/hooks.json missing"
    cursor_runtime_checks
    if has .cursor-plugin/plugin.json; then
      python3 - "$DIST" <<'PY' && ok "manifest: kebab-case name, metadata, logo, every declared path present, counts in the description match the tree" || bad "manifest breaks a Cursor review rule" "see above"
import json, os, re, sys
dist = sys.argv[1]; d = json.load(open(os.path.join(dist, ".cursor-plugin", "plugin.json"), encoding="utf-8")); bad = []
if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", d.get("name", "")): bad.append("name is not lowercase kebab-case: %r" % d.get("name"))
for k in ("description", "version", "author", "license"):
    if not d.get(k): bad.append("missing " + k)
logo = d.get("logo")
if not logo: bad.append("no logo")
elif not re.match(r"^https://", logo) and not os.path.isfile(os.path.join(dist, logo)): bad.append("logo names a file that is not shipped: " + logo)
paths = []
for k in ("rules", "commands", "agents", "hooks", "mcpServers"):
    if isinstance(d.get(k), str): paths.append(d[k])
paths += d.get("skills", []) if isinstance(d.get("skills"), list) else ([d["skills"]] if isinstance(d.get("skills"), str) else [])
for p in paths:
    if p.startswith("/") or ".." in p.split("/"): bad.append("declared path is not relative: " + p)
    elif not os.path.exists(os.path.join(dist, p)): bad.append("declared path is missing: " + p)
desc = d.get("description", "")
def count(kind):
    if kind == "skills": return sum(1 for r, _, fs in os.walk(os.path.join(dist, "skills")) if "SKILL.md" in fs and "/_contract" not in r and "/fixtures" not in r)
    if kind == "agents": return len([f for f in os.listdir(os.path.join(dist, "agents")) if f.endswith(".md") and f != "README.md"])
    if kind == "commands": return len([f for f in os.listdir(os.path.join(dist, ".cursor", "commands")) if f.endswith(".md")])
for kind, pat in (("skills", r"(\d+)\s+(?:bundled\s+)?skills"), ("agents", r"(\d+)\s+(?:specialist\s+)?agents"), ("commands", r"(\d+)\s+(?:slash\s+)?commands")):
    m = re.search(pat, desc)
    if m and int(m.group(1)) != count(kind): bad.append("description says %s %s, the tree ships %d" % (m.group(1), kind, count(kind)))
for b in bad: print("    " + b)
sys.exit(1 if bad else 0)
PY
    else bad ".cursor-plugin/plugin.json missing"; fi
    python3 - "$DIST" <<'PY' && ok "every agent and command has name and description, every rule valid frontmatter" || bad "a component is missing its frontmatter" "see above"
import os, re, sys
dist = sys.argv[1]; bad = []
def fm(p):
    m = re.match(r"^---\n(.*?)\n---\n", open(p, encoding="utf-8").read(), re.S)
    return m.group(1) if m else None
for sub, need in (("agents", ("name", "description")), (".cursor/commands", ("name", "description"))):
    for f in sorted(os.listdir(os.path.join(dist, sub))):
        if not f.endswith(".md") or f == "README.md": continue
        x = fm(os.path.join(dist, sub, f))
        if x is None: bad.append("%s/%s: no frontmatter" % (sub, f)); continue
        for k in need:
            if not re.search(r"^%s:\s*\S" % k, x, re.M): bad.append("%s/%s: no %s" % (sub, f, k))
for f in sorted(os.listdir(os.path.join(dist, ".cursor", "rules"))):
    x = fm(os.path.join(dist, ".cursor", "rules", f))
    if x is None: bad.append(".cursor/rules/%s: no frontmatter" % f); continue
    if not re.search(r"^(description|globs|alwaysApply):", x, re.M): bad.append(".cursor/rules/%s: neither description, globs nor alwaysApply" % f)
for b in bad: print("    " + b)
sys.exit(1 if bad else 0)
PY
    has assets/logo.png && ok "assets/logo.png present" || bad "assets/logo.png missing"
    ;;
  *) bad "unknown target" "$TARGET" ;;
esac

echo
echo "passed: $PASS   failed: $FAIL"
[[ "$FAIL" -gt 0 ]] && { printf 'failing:'; printf ' [%s]' "${FAILED[@]}"; echo; exit 1; }
exit 0
