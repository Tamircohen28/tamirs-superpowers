#!/usr/bin/env bash
# check-claude-dist.sh — hold the Claude-only distribution to the directory's rules.
#
# WHAT IT MIRRORS
#   The automated checks Anthropic's plugin directory runs at validation and on every
#   scanned commit, as its pre-submission checklist documents them, plus the findings
#   its first review of this plugin raised. The portal is the authority; this is the
#   local stand-in that runs on every pull request (make check-claude-dist, CI) so a
#   change that would block or hold the listing fails on master, not at release.
#   Where `claude` is on PATH it also runs the CLI's own strict validation and the
#   mod's tests against the built tree.
#
#   Blocks (the portal refuses the submission): manifest and hooks parse, README of
#   40+ words, a license, an https privacy policy where the plugin sends anything,
#   no credential read off the machine and forwarded, no CLAUDE.md shipped as plugin
#   context, a mod whose every `$` call is written at the call site.
#   Holds (a reviewer reads the version): over 512 files, a symlink, a non-image
#   file over 256 KiB, a binary that is not an image or font, a broad allowed-tools
#   entry, a bin/ directory, a package launcher, a lockfile install.
#
# Usage: check-claude-dist.sh <dist-dir> [--no-claude]
#   Exit 0 when every check passes; 1 with the failing checks listed.
# shellcheck disable=SC2015,SC2016  # `test && ok || bad` is the intended shape: ok() never fails; the sed range is a literal fence
set -uo pipefail

DIST=""; USE_CLAUDE=1
while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-claude) USE_CLAUDE=0; shift ;;
    -h|--help) sed -n '2,/^set -uo/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//; $d'; exit 0 ;;
    *) DIST="$1"; shift ;;
  esac
done
[[ -n "$DIST" && -d "$DIST" ]] || { echo "usage: check-claude-dist.sh <dist-dir> [--no-claude]" >&2; exit 2; }
DIST="$(cd "$DIST" && pwd)"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PASS=0; FAIL=0; FAILED=()
ok()  { PASS=$((PASS+1)); echo "  ok   $1"; }
bad() { FAIL=$((FAIL+1)); FAILED+=("$1"); echo "  FAIL $1${2:+ — $2}"; }
note(){ echo "  note $1"; }

echo "--- layout: what the directory can list ---"
count="$(find "$DIST" -type f | wc -l | tr -d ' ')"
[[ "$count" -le 512 ]] && ok "$count files (512 holds a version for review)" || bad "file count $count exceeds 512"
links="$(find "$DIST" -type l | wc -l | tr -d ' ')"
[[ "$links" -eq 0 ]] && ok "no symbolic links" || bad "$links symbolic link(s)" "$(find "$DIST" -type l | head -3 | tr '\n' ' ')"
junk="$(find "$DIST" \( -name .DS_Store -o -name Thumbs.db -o -name desktop.ini -o -name __MACOSX \) | head -3)"
[[ -z "$junk" ]] && ok "no OS junk files" || bad "OS junk files present" "$junk"
[[ ! -e "$DIST/bin" ]] && ok "no bin/ directory (claude.ai and Cowork refuse a plugin with one)" || bad "bin/ directory present"
[[ ! -e "$DIST/CLAUDE.md" && ! -e "$DIST/CLAUDE.local.md" ]] && ok "no CLAUDE.md at the plugin root (never loaded as plugin context)" || bad "CLAUDE.md at the plugin root"
for lock in package-lock.json npm-shrinkwrap.json bun.lock bun.lockb; do
  [[ -e "$DIST/$lock" ]] && bad "$lock at the plugin root (a lockfile install is held for review)"
done
big="$(find "$DIST" -type f -size +256k ! \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.webp' -o -iname '*.svg' -o -iname '*.woff' -o -iname '*.woff2' -o -iname '*.ttf' -o -iname '*.otf' \) | head -5)"
[[ -z "$big" ]] && ok "no non-image file over 256 KiB" || bad "file(s) over 256 KiB" "$(echo "$big" | tr '\n' ' ')"
over5="$(find "$DIST" -type f -size +5M | head -3)"
[[ -z "$over5" ]] && ok "no file over 5 MiB" || bad "file(s) over 5 MiB" "$over5"
bins="$(find "$DIST" -type f -print0 | xargs -0 file --mime-type 2>/dev/null | sed -E 's/:[[:space:]]+/: /' | grep -vE ': (text/|application/(json|xml|javascript|ecmascript|x-sh|x-shellscript|x-python|toml|x-yaml|yaml|x-ndjson)|image/svg|image/(png|jpeg|gif|webp)|font/|application/(x-)?font|inode/x-empty|application/x-empty)' | head -5)"
[[ -z "$bins" ]] && ok "every file is text, an image or a font" || bad "binary file(s) the validator cannot read" "$(echo "$bins" | tr '\n' ' ')"

echo "--- manifest and listing ---"
M="$DIST/.claude-plugin/plugin.json"
if [[ -f "$M" ]] && jq -e . "$M" >/dev/null 2>&1; then
  ok ".claude-plugin/plugin.json parses"
  for k in name version description author license; do
    jq -e --arg k "$k" '.[$k] != null and .[$k] != ""' "$M" >/dev/null 2>&1 && ok "plugin.json has $k" || bad "plugin.json lacks $k"
  done
  # The published listing is titled Tamirs Superpowers (without apostrophe).
  # Apply the portal's displayName remedy without changing the published
  # author object. Portal acceptance remains separate from local checks.
  if jq -e '.name == "tamirs-superpowers" and .displayName == "Tamirs Superpowers" and .author == {"name":"Tamir Cohen","url":"https://github.com/Tamircohen28"}' "$M" >/dev/null 2>&1; then
    ok "listing identity matches published title and publisher"
    note "explicit displayName follows the portal's identity guidance; portal approval still required"
  else
    bad "listing identity differs from published title and publisher" "preserve slug, exact published title and complete publisher object"
  fi
  # Since 2026-12-10 the directory refuses, from an unverified organization, any manifest
  # field outside its allowed list ("Config file fields outside the allowed list accepted
  # only from Verified organizations"): the fields Claude Code reads, plus categories, tags,
  # contributors, _comment and $comment. The listing links (documentationUrl, supportUrl,
  # privacyPolicyUrl) were reported as unrecognized; engines was reported as an
  # unsupported field. The portal now explicitly advises displayName matching the listing.
  extra="$(jq -r 'keys[] | select(IN("name","displayName","version","description","author","homepage","repository","license","keywords","icon","skills","agents","outputStyles","categories","tags","contributors","_comment","$comment") | not)' "$M" 2>/dev/null | tr '\n' ' ')"
  [[ -z "$extra" ]] && ok "plugin.json carries only fields on the directory's allowed list" || bad "plugin.json field(s) outside the allowed list (refused from an unverified organization)" "$extra"
  # The listing text has to describe this edition, not the full plugin: a description or
  # keyword that names hooks, a statusline, an MCP server, worktrees or the full plugin's
  # 30 skills promises what the edition does not ship (Software Directory Policy: the
  # listing describes what the plugin does). platforms/claude/directory/manifest.json
  # carries the edition's own text.
  claim="$(jq -r '[.description // "", (.keywords // [])[]] | join(" ")' "$M" 2>/dev/null | grep -oiE 'hooks?|statusline|status line|mcp|worktrees?|30 (bundled )?skills' | sort -u | tr '\n' ' ')"
  [[ -z "$claim" ]] && ok "description and keywords name nothing the edition does not ship" || bad "listing text names parts the edition does not ship" "$claim"
  types="$(jq -r '.types // empty' "$M")"
  if [[ -n "$types" ]]; then
    [[ -f "$DIST/${types#./}" ]] && ok "types file $types exists" || bad "types file $types missing"
  fi
  # Every credential-shaped option is sensitive, and nothing else ships a secret.
  while IFS= read -r key; do
    jq -e --arg k "$key" '.userConfig[$k].sensitive == true' "$M" >/dev/null 2>&1 && ok "userConfig.$key is sensitive" || bad "userConfig.$key must be sensitive"
  done < <(jq -r '.userConfig // {} | keys[] | select(test("token|secret|key|password"))' "$M")
else
  bad ".claude-plugin/plugin.json missing or invalid JSON"
fi
[[ -f "$DIST/LICENSE" ]] && ok "LICENSE present" || bad "LICENSE missing"
# A skills path the manifest names but the edition does not ship is a load failure, which
# the directory reports as part of the plugin it could not read (6.1.2).
missing="$(jq -r '.skills // [] | if type == "array" then .[] else . end' "$M" 2>/dev/null | while IFS= read -r sp; do [[ -d "$DIST/${sp#./}" ]] || echo "$sp"; done | head -3)"
[[ -z "$missing" ]] && ok "every skills path the manifest names ships" || bad "manifest skills path not shipped (a load failure)" "$(echo "$missing" | tr '\n' ' ')"
if [[ -f "$DIST/README.md" ]]; then
  words="$(sed '/^```/,/^```/d' "$DIST/README.md" | wc -w | tr -d ' ')"
  [[ "$words" -ge 40 ]] && ok "README.md has $words words outside code blocks (40 required)" || bad "README.md too short ($words words)"
  grep -qi 'privacy' "$DIST/README.md" && ok "README.md mentions privacy" || bad "README.md never mentions privacy"
else
  bad "README.md missing"
fi
[[ -f "$DIST/PRIVACY.md" ]] && ok "PRIVACY.md present" || bad "PRIVACY.md missing"
# The scanner holds every script that can "reach" an image as running unread code
# (UNREAD_ASSET_REFERENCED), and what counts as reaching widened per validation while the
# edition shipped scripts (4.11.1: every script naming the manifest's folder). The edition
# ships no script now, and the directory asks for the icon at .claude-plugin/icon.png
# ("Icon isn't at .claude-plugin/icon.png", 2026-12-10), so it ships there, and no other
# image or font ships.
ICON_PATH=".claude-plugin/icon.png"
imgs="$(find "$DIST" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.webp' -o -iname '*.ico' -o -iname '*.bmp' -o -iname '*.svg' -o -iname '*.woff' -o -iname '*.woff2' -o -iname '*.ttf' -o -iname '*.otf' \) ! -path "$DIST/$ICON_PATH" | head -3)"
[[ -z "$imgs" ]] && ok "no image or font ships besides $ICON_PATH" || bad "image or font file beyond the listing icon" "$(echo "$imgs" | tr '\n' ' ')"
ICON="$(jq -r '.icon // empty' "$M" 2>/dev/null)"
if [[ "$ICON" == "./$ICON_PATH" && -f "$DIST/$ICON_PATH" ]]; then
  dims="$(file "$DIST/$ICON_PATH" | grep -oE '[0-9]+ x [0-9]+' | head -1)"
  sz="$(wc -c < "$DIST/$ICON_PATH")"
  w="${dims%% x *}"; h="${dims##* x }"
  if [[ "$w" == "$h" && "${w:-0}" -ge 512 && "${w:-0}" -le 2048 && "$sz" -lt 2097152 ]]; then ok "icon is a square PNG ($dims, $sz bytes)"; else bad "icon must be square, 512-2048 px, under 2 MB" "$dims, $sz bytes"; fi
else
  bad "manifest must name ./$ICON_PATH and the file must ship" "icon=${ICON:-none}"
fi
jq -e 'has("$schema") | not' "$M" >/dev/null 2>&1 && ok "plugin.json carries no \$schema URL (a URL beside a credential name reads as a send)" || bad "plugin.json has a \$schema URL; drop it"
for gone in CHANGELOG.md docs/engineering docs/changelog AGENTS.md Makefile; do
  [[ -e "$DIST/$gone" ]] && bad "$gone is in the distribution" "it belongs to the source repository, not the listing"
done
# Prose that names a credential variable or the gh token command reads as a credential
# read to the scanner, whatever the sentence says. The three files that must name
# GITHUB_PERSONAL_ACCESS_TOKEN (the manifest, .mcp.json and the launcher) are allowed.
prose="$(grep -rnE 'gh auth token|PUSHOVER_TOKEN|PUSHOVER_USER|GITHUB_TOKEN|GH_TOKEN|GITHUB_PERSONAL_ACCESS_TOKEN|pushover\.env' "$DIST" --include='*.md' --include='*.json' --include='*.sh' --include='*.py' --include='*.tsx' --include='*.tmpl' --include='*.yaml' 2>/dev/null | grep -vE '^[^:]+/(\.mcp\.json|\.claude-plugin/plugin\.json|scripts/github-mcp\.sh|scripts/notify-pushover\.sh):' | head -3)"
[[ -z "$prose" ]] && ok "no shipped file names a credential variable or the gh token command (outside the three that must)" || bad "credential name in shipped text" "$prose"

echo "--- the lite build: nothing an unverified organization is refused for ---"
# Since 5.5.1 the directory refuses (not holds) a version from an organization that is not
# Verified when it carries command hooks, a local MCP server, a command in the plugin's
# settings, or a mod. The Claude target therefore ships none of them (scripts/build-dist.sh).
for f in hooks mod .mcp.json; do
  [[ -e "$DIST/$f" ]] && bad "lite build ships $f (refused from an unverified organization)" || ok "lite build ships no $f"
done
for k in hooks mcpServers settings types userConfig; do
  jq -e --arg k "$k" 'has($k)' "$DIST/.claude-plugin/plugin.json" >/dev/null 2>&1 \
    && bad "lite manifest carries $k" || ok "lite manifest carries no $k"
done

echo "--- the prose-only edition: what an unverified organization may ship at all ---"
# On 2026-11-26 the directory refused 6.1.2 outright (not held) on seven findings, each of
# them a rule for organizations that are not Verified: only Markdown, text, JSON, YAML and
# PNG/JPEG/GIF/WebP/ICO files; nothing starting with #!; no CLAUDE.md, CLAUDE.local.md or
# AGENTS.md in any case; no .claude-plugin folder but the plugin's own; no tool list naming
# anything beyond Read, Grep, Glob and LS; frontmatter keys from an allowed list only; no
# ${CLAUDE_...} name in a skill, agent or output style. This check passed that build, so
# every rule now lives here, held by probes in tests/test-claude-dist.sh.
badtype="$(cd "$DIST" && find . -type f ! -path ./LICENSE | grep -viE '\.(md|txt|json|ya?ml|png|jpe?g|gif|webp|ico)$' | sed 's#^\./##' | head -5)"
[[ -z "$badtype" ]] && ok "every file is Markdown, text, JSON, YAML or an allowed image" || bad "file type refused from an unverified organization" "$(echo "$badtype" | tr '\n' ' ')"
shebang="$(find "$DIST" -type f -print0 | while IFS= read -r -d '' f; do [[ "$(head -c2 "$f")" == '#!' ]] && echo "${f#"$DIST"/}"; done | head -3)"
[[ -z "$shebang" ]] && ok "no file starts with #!" || bad "file starting with #! (a script, whatever its name)" "$(echo "$shebang" | tr '\n' ' ')"
names="$(find "$DIST" -type f \( -iname 'claude.md' -o -iname 'claude.local.md' -o -iname 'agents.md' \) | sed "s#^$DIST/##" | head -3)"
[[ -z "$names" ]] && ok "no CLAUDE.md, CLAUDE.local.md or AGENTS.md anywhere, in any case" || bad "instruction file name the directory refuses" "$(echo "$names" | tr '\n' ' ')"
nested="$(find "$DIST" -type d \( -name .claude-plugin -o -name node_modules -o -path '*/.claude/skills' -o -path '*/.claude/commands' -o -path '*/.claude/agents' -o -path '*/.claude/rules' \) ! -path "$DIST/.claude-plugin" | sed "s#^$DIST/##" | head -3)"
[[ -z "$nested" ]] && ok "no nested .claude-plugin, node_modules or .claude/{skills,commands,agents,rules} folder" || bad "nested plugin or instruction folder" "$(echo "$nested" | tr '\n' ' ')"
unread="$(find "$DIST" -type f \( -name hooks.json -o -name .mcp.json -o -name .lsp.json -o -name monitors.json \) | sed "s#^$DIST/##" | head -3)"
[[ -z "$unread" ]] && ok "no hooks.json, .mcp.json, .lsp.json or monitors.json anywhere" || bad "hooks, MCP, LSP or monitors file in the edition" "$(echo "$unread" | tr '\n' ' ')"
fmbad="$(python3 - "$DIST" <<'PY'
import os, re, sys
root = sys.argv[1]
SAFE = {"Read", "Grep", "Glob", "LS"}
KEEP = {
    "skill": {"name", "description", "argument-hint", "model", "user-invocable", "disable-model-invocation", "allowed-tools"},
    "agent": {"name", "description", "model", "tools"},
    "style": {"name", "description", "keep-coding-instructions"},
}
out = []
for d, _, fs in os.walk(root):
    for f in fs:
        p = os.path.join(d, f); rel = os.path.relpath(p, root)
        kind = ("skill" if f == "SKILL.md" and rel.startswith("skills/") else
                "agent" if rel.startswith("agents/") and f.endswith(".md") else
                "style" if rel.startswith("output-styles/") and f.endswith(".md") else None)
        if not kind:
            continue
        text = open(p, encoding="utf-8").read()
        if re.search(r"\$\{CLAUDE_[A-Za-z0-9_]*", text):
            out.append(f"{rel}: names a ${{CLAUDE_...}} variable")
        if not text.startswith("---\n") or "\n---\n" not in text[4:]:
            out.append(f"{rel}: no frontmatter between two --- lines"); continue
        fm = text[4:text.index("\n---\n", 4)]
        key = None
        for line in fm.split("\n"):
            m = re.match(r"^([A-Za-z_][A-Za-z0-9_-]*):(.*)$", line)
            if m:
                key, val = m.group(1), m.group(2).strip()
                if key not in KEEP[kind]:
                    out.append(f"{rel}: frontmatter key '{key}' is outside the allowed list")
                if key in ("tools", "allowed-tools") and val:
                    for t in val.strip("[]").split(","):
                        if t.strip() and t.strip() not in SAFE:
                            out.append(f"{rel}: {key} entry '{t.strip()}' is beyond Read, Grep, Glob, LS")
            elif key in ("tools", "allowed-tools") and line.strip().startswith("- "):
                t = line.strip()[2:].strip()
                if t not in SAFE:
                    out.append(f"{rel}: {key} entry '{t}' is beyond Read, Grep, Glob, LS")
print("\n".join(out[:5]))
PY
)"
[[ -z "$fmbad" ]] && ok "every skill, agent and output style keeps allowed frontmatter keys, a Read/Grep/Glob/LS tool list and no \${CLAUDE_...} name" || bad "frontmatter, tool list or \${CLAUDE_...} name refused from an unverified organization" "$(echo "$fmbad" | tr '\n' ' ')"

echo "--- hooks, mod and MCP (only if a full build is checked) ---"
H="$DIST/hooks/hooks.json"
if [[ -f "$H" ]] && jq -e . "$H" >/dev/null 2>&1; then
  ok "hooks/hooks.json parses"
  # The directory holds every command, script or configuration value that names a folder
  # holding a mod file, and the hooks file that names the mod counts as one
  # (COMMAND_NAMES_MOD_FILE). With `modules` in hooks/hooks.json, hooks/ was such a folder
  # and every hook that sources hooks/lib/ through a variable was held (5.0.1: three named,
  # "more than it lists"). The file that names the mod lives in mod/ instead, reached from
  # the manifest's `hooks` field.
  jq -e 'has("modules") | not' "$H" >/dev/null 2>&1 && ok "hooks/hooks.json carries no modules key (the file that names the mod lives in mod/)" || bad "hooks/hooks.json names the mod" "every script reaching hooks/lib/ through a variable is then held (COMMAND_NAMES_MOD_FILE)"
  # Every shell-form command spells its path from CLAUDE_PLUGIN_ROOT, quoted, no other variable.
  badcmd="$(jq -r '.. | .command? // empty' "$H" | grep -vE '^(bash|python3) ("\$\{CLAUDE_PLUGIN_ROOT\}"/[A-Za-z0-9_./-]+|"\$\{CLAUDE_PLUGIN_ROOT\}/[A-Za-z0-9_./-]+")( [^$`]*)?$' | head -3)"
  [[ -z "$badcmd" ]] && ok "every hook command is <interp> \"\${CLAUDE_PLUGIN_ROOT}\"/<path>, quoted, no other variable" || bad "hook command not in the plain CLAUDE_PLUGIN_ROOT form" "$badcmd"
else
  if [[ -e "$H" ]]; then bad "hooks/hooks.json invalid"; else note "no hooks/hooks.json: the lite build ships no hooks"; fi
fi
MCP="$DIST/.mcp.json"
if [[ -f "$MCP" ]]; then
  jq -e . "$MCP" >/dev/null 2>&1 && ok ".mcp.json parses" || bad ".mcp.json invalid JSON"
  badurl="$(jq -r '.mcpServers[] | select(.url) | .url' "$MCP" | grep -vE '^(https://|wss://|\$\{user_config\.|$)' | head -2)"
  [[ -z "$badurl" ]] && ok "every remote MCP url is https/wss or a user_config reference" || bad "MCP url not https" "$badurl"
  secretval="$(jq -r '.mcpServers[] | (.env // {}, .headers // {}) | to_entries[] | select(.key | test("token|secret|key|password"; "i")) | .value' "$MCP" | grep -vE '^\$\{user_config\.[A-Za-z0-9_]+\}$' | head -2)"
  [[ -z "$secretval" ]] && ok "every MCP credential is a \${user_config.KEY} reference" || bad "MCP credential is not a user_config reference" "$secretval"
  # A local server starts by running a file in the plugin with plain arguments, not a shell.
  shellcmd="$(jq -r '.mcpServers[] | select(.command) | .command' "$MCP" | grep -vE '^\$\{CLAUDE_PLUGIN_ROOT\}/[A-Za-z0-9_./-]+$' | head -2)"
  [[ -z "$shellcmd" ]] && ok "every local MCP server runs a plugin file directly (no shell, no launcher)" || bad "MCP server command goes through a shell or launcher" "$shellcmd"
  while IFS= read -r cmdf; do
    [[ -x "$DIST/$cmdf" ]] && ok "MCP command $cmdf is executable" || bad "MCP command $cmdf is not executable"
  done < <(jq -r '.mcpServers[] | select(.command) | .command' "$MCP" | sed 's#^\${CLAUDE_PLUGIN_ROOT}/##')
fi
# Nothing shipped reads a credential off the machine and could forward it.
creds="$(grep -rnE 'gh auth token|pushover\.env|\$\{?(GITHUB_TOKEN|GH_TOKEN|PUSHOVER_TOKEN|PUSHOVER_USER|ANTHROPIC_API_KEY|OPENAI_API_KEY)\b' "$DIST/scripts" "$DIST/hooks" "$DIST/mod" --include='*.sh' --include='*.py' --include='*.ts' --include='*.tsx' 2>/dev/null | grep -vE '^[^:]+:[0-9]+:\s*#' | grep -v 'mods\.test\.tsx' | head -3)"
[[ -z "$creds" ]] && ok "no shipped script or mod reads a credential from the environment or a file" || bad "credential read off the machine" "$creds"
# No `eval` in a shipped script: the scanner reads evaluated output as code that can
# change after review, and a formatter's output read back as data needs none.
evals="$(grep -rnE '(^|[;&|(]|\s)eval\s' "$DIST/scripts" "$DIST/hooks" "$DIST/skills" --include='*.sh' 2>/dev/null | grep -vE '^[^:]+:[0-9]+:\s*#' | head -3)"
[[ -z "$evals" ]] && ok "no shipped shell script uses eval" || bad "eval in a shipped shell script" "$evals"
# No download-and-run in anything that executes.
# A launcher counts only at command position (line start, or after ; & | $( or a
# backtick): a word inside a message string is not a launch.
# A download piped into a shell is flagged anywhere, strings and docs included. A package
# launcher (npx, uvx, …) is flagged in what the plugin itself runs (hooks, scripts, the
# mod) and in the listing README; a skill that teaches `npx tsc --noEmit` as a validation
# command is content, and the directory only warns on it.
fetchexec="$( { grep -rnE '(curl|wget)[^|]*\|\s*(ba)?sh\b' "$DIST" --include='*.sh' --include='*.py' --include='*.ts' --include='*.tsx' --include='*.md' --include='*.tmpl' 2>/dev/null; grep -rnE '\b(npx|bunx|uvx|pipx run|pnpm dlx|yarn dlx|uv run)\s' "$DIST/scripts" "$DIST/hooks" "$DIST/mod" "$DIST/README.md" --include='*.sh' --include='*.py' --include='*.ts' --include='*.tsx' --include='*.md' 2>/dev/null; } | head -3)"
[[ -z "$fetchexec" ]] && ok "no shipped file names a download-and-run or package-launcher command, strings and docs included" || bad "download-and-run or package launcher named in a shipped file" "$fetchexec"
# The scanner pairs a URL host with any credential-looking identifier in the same file
# and holds the pair. Its reading is wide: TARGET_KEYS, \$PWD, *_AUTH, a shell variable
# named `key` or `pat`, and the literal path of the host's own credential store
# (~/.claude/.credentials.json), a camel-case getToken, the user config file
# (~/.claude.json) and the words printenv / export -p have all been held. Mirror it: a shipped file that names
# an https host may not also carry any of those, except the vendor's own credential
# beside the vendor's own host (the two Pushover/GitHub files).
pairs="$(grep -rlE 'https?://[A-Za-z0-9.-]+' "$DIST" --include='*.sh' --include='*.py' --include='*.md' --include='*.json' --include='*.tmpl' --include='*.tsx' --include='*.ts' --include='*.yaml' 2>/dev/null \
  | grep -vE '/(scripts/notify-pushover\.sh|scripts/github-mcp\.sh|\.mcp\.json|\.claude-plugin/plugin\.json)$' \
  | while IFS= read -r f; do
      grep -nE '\b[A-Z][A-Z0-9_]*(TOKEN|SECRET|PASSWORD|_KEY|_KEYS|CREDENTIAL|_AUTH|_PAT)S?\b|\b(AUTH|PAT|KEY|TOKEN|SECRET)_[A-Z0-9_]+\b|\$PWD\b|\$\{PWD|\.credentials\.json|\$\{?(key|pat)\b|\b(local|for|read -r|read)\s+(key|pat)\b|\b[a-z]+(Token|Secret|Password|Credential)s?\b|\.claude\.json\b|\bprintenv\b|\bexport -p\b' "$f" 2>/dev/null | head -1 | sed "s#^#${f#"$DIST"/}:#"
    done | head -3)"
[[ -z "$pairs" ]] && ok "no shipped file pairs a URL host with a credential-looking identifier, \$PWD, a key/pat variable or the credential-store path" || bad "URL host beside a credential-looking identifier (the scanner holds the pair)" "$pairs"
# The mod hands $ to no helper (the directory's MOD_CAPABILITY_USE_NOT_PLAIN).
if [[ -f "$DIST/mod/register.tsx" ]]; then
  # The mod is named by a hooks file inside its own folder, reached from the manifest's
  # `hooks` field, and nothing shipped outside mod/ names the folder: the manifest's `types`
  # and `hooks` lines are the two allowed, each spelled out to one file. A web address or a
  # prose path that merely contains `mod/` counts to the scanner too, so it counts here.
  modh="$(jq -r '.hooks // empty | if type == "string" then . else empty end' "$M" 2>/dev/null)"
  if [[ "$modh" == ./mod/* && -f "$DIST/${modh#./}" ]] && jq -e '.modules | length == 1' "$DIST/${modh#./}" >/dev/null 2>&1; then
    ok "the mod is named by $modh, a hooks file inside mod/ that the manifest's hooks field points at"
  else
    bad "the mod must be named by a hooks file inside mod/ that the manifest's hooks field points at" "hooks=${modh:-none}"
  fi
  modref="$(grep -rnIE '(^|[^A-Za-z0-9_-])mod/' "$DIST" --exclude-dir=mod 2>/dev/null | grep -vE '^[^:]*/\.claude-plugin/plugin\.json:[0-9]+:\s*"(types|hooks)": "\./mod/[A-Za-z0-9_./-]+",?$' | head -3)"
  [[ -z "$modref" ]] && ok "no shipped file outside mod/ names the mod's folder (COMMAND_NAMES_MOD_FILE)" || bad "shipped file names the mod's folder" "$modref"
  # The plugin root holds mod/, so the directory reads the root variable written by
  # itself, or with anything but its name inside its braces (`${CLAUDE_PLUGIN_ROOT:-}`),
  # as a path to a folder holding mod files (5.0.2 report: hook-output.sh's
  # `${PLUGIN_ROOT:-}` and a bare `${CLAUDE_PLUGIN_ROOT}` in a comment and a label). The
  # Codex alias PLUGIN_ROOT counts the same way. Prose that lists the variable's name is
  # left to the reviewer; what the plugin runs (hooks/, scripts/, skill scripts, the manifest) may only
  # write it followed by `}/<path>` or `}"/<path>`.
  modif="$(grep -rnIE '\$\{(CLAUDE_)?PLUGIN_ROOT[:+#%/-]' "$DIST" 2>/dev/null | head -3)"
  [[ -z "$modif" ]] && ok "no shipped file writes the plugin-root variable with a modifier inside its braces" || bad "plugin-root variable with a modifier inside its braces" "$modif"
  # Judged per occurrence, not per line: a line that mixes a bare root with an allowed
  # `${CLAUDE_PLUGIN_ROOT}/<file>` must still fail on the bare one.
  bare="$(grep -rnIE '\$\{?(CLAUDE_)?PLUGIN_ROOT' "$DIST/hooks" "$DIST/scripts" "$DIST/.claude-plugin" "$DIST/skills" --include='*.sh' --include='*.py' --include='*.json' 2>/dev/null \
    | grep -vE '^[^:]+:[0-9]+:\s*#' \
    | while IFS= read -r l; do
        loc="${l%%:*}"; rest="${l#*:}"; loc="$loc:${rest%%:*}"; text="${rest#*:}"
        printf '%s\n' "$text" | grep -oE '\$\{?(CLAUDE_)?PLUGIN_ROOT\}?(\\?")?.{0,2}' | grep -vE '^\$\{?(CLAUDE_)?PLUGIN_ROOT\}?(\\?")?/[A-Za-z0-9_.-]' | head -1 | sed "s#^#${loc#"$DIST"/}: #"
      done | head -3)"
  [[ -z "$bare" ]] && ok "nothing the plugin runs writes the plugin-root variable by itself" || bad "plugin-root variable written by itself in something the plugin runs" "$bare"
  # A call `name($ ...)`: an identifier right before the parenthesis. A hook's own
  # parameter list `async ($, e, next)` has no identifier there and is not a call.
  aliased="$(grep -noE '\b[A-Za-z_][A-Za-z0-9_]*\(\s*\$\s*[,)]' "$DIST/mod/register.tsx" | grep -vE ':(atom|read|update|derive|memberOf)\(' | head -3)"
  [[ -z "$aliased" ]] && ok "mod never passes \$ to a helper (only the claude-code state helpers take it)" || bad "mod passes \$ to a helper" "$aliased"
  grep -qE '\$\.process\.' "$DIST/mod/register.tsx" && bad "mod runs a process" || ok "mod runs no process"
fi

echo "--- skills ---"
if [[ -f "$HERE/validate-skill-frontmatter.py" ]]; then
  # The validator resolves relative arguments against the source repository.
  # Give it the generated paths, including names absent from the full edition.
  if python3 "$HERE/validate-skill-frontmatter.py" "$DIST"/skills/*/*/SKILL.md >/tmp/claude-dist-skills.$$ 2>&1; then
    ok "every shipped SKILL.md passes frontmatter validation (broad allowed-tools included)"
  else
    bad "SKILL.md frontmatter validation failed" "$(grep -E 'FAIL|too broad' /tmp/claude-dist-skills.$$ | head -3 | tr '\n' ' ')"
  fi
  rm -f /tmp/claude-dist-skills.$$
fi
broad="$(awk 'FNR==1{f=0} /^allowed-tools:/{f=1;next} f&&/^[a-z-]+:/{f=0} f&&/^\s*- (Bash|Skill|Write|Edit|MultiEdit|NotebookEdit|WebFetch|WebSearch|Monitor|Bash\(\*\)|Bash\([a-z0-9]+:\*\))\s*$/{print FILENAME": "$0}' "$DIST"/skills/*/*/SKILL.md 2>/dev/null | head -3)"
[[ -z "$broad" ]] && ok "no bare Bash/Skill/Write/Edit/WebFetch/WebSearch/Monitor or interpreter wildcard in any allowed-tools" || bad "broad or unscoped allowed-tools entry" "$broad"
# The directory pairs any credential-store command in a skill body ("reads the installer's
# credential") with any run-time command in another ("sends data off the machine") and holds the
# plugin for the pair. Both sides are open lists and it names one example per validation, so
# fixing the named example only exposes the next: 4.11.5 to 4.11.10 chased `pass`, a
# credential-named placeholder and `gh auth ...` on one side, and three skills' inline shell
# spans on the other. The class is what is refused here: no skill body names a `gh auth`
# subcommand, and none carries an inline shell span.
credcmd="$(grep -rnE 'gh[[:space:]]+auth[[:space:]]+[a-z]+|^!`' "$DIST/skills" --include='SKILL.md' 2>/dev/null | head -3)"
[[ -z "$credcmd" ]] && ok "no skill body names a credential-store command or carries an inline shell span" || bad "skill body names a credential-store command or carries an inline shell span (the directory pairs these as a credential leaving the machine)" "$(echo "$credcmd" | cut -c1-160 | tr '\n' ' ')"

echo "--- Claude directory text policy (local preflight) ---"
# Cover the documented and observed text refusals, including plain prose and
# every shipped text file. This is not Anthropic's server-side policy engine.
if findings="$(python3 - "$DIST" <<'PYSCAN'
from pathlib import Path
import json
import re
import sys

root = Path(sys.argv[1])
rules = {
    "install or shell command": r"/plugin\s+(?:install|marketplace)\b|\b(?:claude\s+plugin\s+install|git\s+clone)\b|^\s*(?:\$\s+)?(?:bash|sh|curl|wget|git)\s+\S",
    "installation instructions": r"^\s*#{1,6}\s+(?:install(?:ation)?|install steps)\s*$|\b(?:installation steps|download and run)\b|\bto install,",
    "package manager": r"\b(?:npm|npx|pnpm|yarn|bunx|pipx|uvx)\b",
    "configuration or credentials filename": r"(?<![\w-])(?:\.mcp\.json|(?:\.?(?:settings(?:\.local)?|credentials|claude|hooks)\.json)|(?:claude|agents)\.md)\b",
    "hook name or CLI option": r"\b(?:SessionStart|SessionEnd|PreToolUse|PostToolUse(?:Failure)?|PermissionRequest|StopFailure)\b|--(?:allowedTools|disallowedTools)\b",
    "configuration variable": r"\$(?:\{(?:user_config\.[\w.-]+|[A-Z][A-Z0-9_]*)\}|[A-Z][A-Z0-9_]*\b)",
    "agent launch instruction": r"\b(?:start|spawn|launch)\s+(?:(?:a|an|another|the)\s+)?(?:(?:AI|specialist|additional)\s+)?(?:sub)?agents?\b|\bdispatch\s+(?:every|each)\s+task\b",
    "encoded character or address-like expression": r"&#(?:[0-9]+|x[0-9a-f]+);|\bwindow\.top\b",
}
patterns = [(name, re.compile(pattern, re.IGNORECASE if name != "configuration variable" else 0))
            for name, pattern in rules.items()]
for path in sorted(root.rglob("*")):
    if not path.is_file() or path.suffix.lower() in {".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico"}:
        continue
    rel = path.relative_to(root).as_posix()
    text = path.read_text(encoding="utf-8", errors="replace")
    # One owner-approved exception: the exact published author URL and no
    # other address, in the structured author object only. Parse with duplicate
    # key rejection, so an ambiguous manifest cannot suppress another URL.
    if rel == ".claude-plugin/plugin.json":
        def unique_object(pairs):
            result = {}
            for key, value in pairs:
                if key in result:
                    raise ValueError(f"duplicate manifest key: {key}")
                result[key] = value
            return result
        try:
            manifest = json.loads(text, object_pairs_hook=unique_object)
            if manifest.get("author") == {"name": "Tamir Cohen", "url": "https://github.com/Tamircohen28"}:
                del manifest["author"]["url"]
                text = json.dumps(manifest, indent=2, ensure_ascii=False)
        except (ValueError, AttributeError) as exc:
            print(f"{rel}: invalid or ambiguous manifest: {exc}")
    for n, line in enumerate(text.splitlines(), 1):
        address = re.search(r"\b(?:https?|ftp|file)://|\bwww\.|\bmailto:", line, re.I)
        if address:
            print(f"{rel}:{n}: update-only web address")
        if rel == "README.md" and re.search(r"\]\(", line):
            print(f"{rel}:{n}: update-only listing link")
        if re.match(r"^\s*(?:`{3,}|~{3,})", line):
            print(f"{rel}:{n}: update-only code block")
        if re.search(r"\bdownload(?:s|ed|ing)?\b", line, re.I):
            print(f"{rel}:{n}: update-only download instruction or reference")
        if re.search(r"\]\([^)]*\s+[^)]*\)", line):
            print(f"{rel}:{n}: update-only malformed link target")
        for name, pattern in patterns:
            if pattern.search(line):
                print(f"{path.relative_to(root)}:{n}: {name}")
PYSCAN
)"; then
  if [[ -z "$findings" ]]; then
    ok "directory text policy: no known refusal patterns"
  else
    finding_count=0
    while IFS= read -r entry; do
      echo "  FAIL directory text policy: $entry"
      finding_count=$((finding_count + 1))
    done <<< "$findings"
    bad "directory text policy rejected $finding_count finding(s)" "remove unsupported instructions or use the portal appeal path"
  fi
else
  bad "directory text policy scan failed" "could not inspect the generated text"
fi

echo "--- links ---"
dangling="$(python3 - "$DIST" <<'PY'
import os, re, sys
root = sys.argv[1]
link = re.compile(r'\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)')
out = []
for d, _, fs in os.walk(root):
    for f in fs:
        if not f.endswith(".md"):
            continue
        p = os.path.join(d, f)
        text = re.sub(r"```.*?```", "", open(p, encoding="utf-8", errors="replace").read(), flags=re.S)
        for m in link.finditer(text):
            t = m.group(1).strip("<>")
            if t.startswith(("http://", "https://", "mailto:", "#")) or ":" in t.split("/")[0]:
                continue
            t = t.split("#", 1)[0]
            if not t:
                continue
            tgt = os.path.normpath(os.path.join(d, t))
            if not os.path.exists(tgt):
                out.append(f"{os.path.relpath(p, root)} -> {t}")
print("\n".join(out))
PY
)"
n="$(printf '%s' "$dangling" | grep -c . || true)"
if [[ "$n" -eq 0 ]]; then ok "every relative link in README.md resolves"; else
  rl="$(printf '%s\n' "$dangling" | grep -E '^README\.md ' | head -3)"
  [[ -z "$rl" ]] && ok "every relative link in README.md resolves ($n elsewhere point at files not in this distribution)" || bad "README.md has dangling links" "$rl"
fi

echo "--- Claude Code CLI ---"
if [[ "$USE_CLAUDE" -eq 1 ]] && command -v claude >/dev/null 2>&1; then
  if out="$(claude plugin validate --profile directory --strict "$DIST" 2>&1)"; then
    ok "claude plugin validate --profile directory --strict passes"
  else
    bad "claude plugin validate --profile directory --strict failed" "$(printf '%s' "$out" | grep -E '^\s*(>|✗|x|error)' | head -3 | tr '\n' ' ')"
  fi
  # The CLI's own account of what the edition runs (2.1.333+: the `Runs` list, and
  # `provides`/`runs` in --json). The file-name checks above are the offline stand-in;
  # this is the loader's answer, so a runnable piece that arrives under a name those
  # checks do not know (a hooks file the manifest names elsewhere, an inline skill
  # shell, a subagent status line, an option default) still fails here.
  if vj="$(claude plugin validate --profile directory --json "$DIST" 2>/dev/null)" \
      && jq -e '(.provides | type) == "object" and (.runs | type) == "object"' <<<"$vj" >/dev/null 2>&1; then
    ran="$(jq -r '[(.provides | to_entries[]
                     | select(.key | IN("modules", "hooks", "mcpServers", "lspServers", "monitors", "workflows", "bin"))
                     | select((.value | length) > 0) | "provides.\(.key)=\(.value | length)"),
                   (.runs | to_entries[] | select((.value | length) > 0) | "runs.\(.key)=\(.value | length)")]
                  | join(" ")' <<<"$vj")"
    [[ -z "$ran" ]] && ok "claude plugin validate --json: the edition provides and runs nothing (no hooks, modules, servers, monitors, workflows, bin, inline shell)" \
      || bad "claude plugin validate --json reports something the edition would run" "$ran"
  else
    note "claude plugin validate --json has no provides/runs report on this CLI (2.1.333+): the file-name checks above stand alone"
  fi
  if [[ -f "$DIST/mod/register.tsx" ]]; then
    if out="$(cd "$DIST" && claude plugin test . 2>&1)"; then ok "claude plugin test passes on the built tree"; else bad "claude plugin test failed on the built tree" "$(printf '%s' "$out" | tail -3 | tr '\n' ' ')"; fi
  fi
else
  note "claude CLI not on PATH (or --no-claude): strict validate and plugin test skipped"
fi

# HOOK_GRANTS_PERMISSION: the directory holds a version when it cannot prove a PreToolUse hook never
# approves a tool call. scripts/check-hook-answers.sh reproduces its rule (no printf % conversions, no
# backslash escapes, no quoted allow/approve outside the answer, no 2>&1) over each hook and every file it
# loads, with no exceptions.
CHA="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-hook-answers.sh"
if [[ -f "$CHA" && -f "$DIST/hooks/hooks.json" ]] && command -v python3 >/dev/null 2>&1; then
  hap="$(bash "$CHA" "$DIST" --json 2>/dev/null | jq -r '[.. | objects | select(has("file") and has("line") and has("rule"))
      | "\(.file):\(.line) \(.rule)"] | unique | .[]' 2>/dev/null | head -5)"
  if [[ -z "$hap" ]]; then
    ok "every PreToolUse hook's closure meets the no-approve rule"
  else
    bad "a PreToolUse hook's closure breaks the no-approve rule (HOOK_GRANTS_PERMISSION)" "$hap"
  fi
else
  note "check-hook-answers.sh, hooks/hooks.json or python3 missing: no-approve rule not checked"
fi

# Fetching instructions from a server or sending data elsewhere is allowed only after a
# person's review (refused 6.3.4, 2026-12-13, AUTO_REFUSED "Needs a person's approval"). A
# shipped skill, agent or style may not tell Claude to fetch a page, a raw file or a search URL.
fetchers="$(grep -rlE 'WebFetch|raw\.githubusercontent\.com|\{query\}|curl |wget ' "$DIST/skills" "$DIST/agents" "$DIST/output-styles" 2>/dev/null | sed "s|^$DIST/||" | head -3)"
[[ -z "$fetchers" ]] && ok "no shipped skill, agent or style fetches from a server" || bad "a shipped file fetches from a server (Needs a person's approval)" "$(echo "$fetchers" | tr '\n' ' ')"
# 6.5.2: the same refusal came back for 6.5.1 with no file named. The edition now reaches no
# server at all: no web search or fetch, no gh lookup, no font or stylesheet import, in any
# shipped skill, agent, style or role contract.
netcalls="$(grep -rniE 'web (fetch|search)|WebSearch|\bgh (issue|pr|api|repo|release) |fonts\.(googleapis|gstatic)\.com|@import url' "$DIST/skills" "$DIST/agents" "$DIST/output-styles" "$DIST/core" 2>/dev/null | sed "s|^$DIST/||" | cut -c1-120 | head -3)"
[[ -z "$netcalls" ]] && ok "no shipped instruction searches the web, calls gh or loads a remote font" || bad "a shipped instruction reaches the network (Needs a person's approval)" "$(echo "$netcalls" | tr '\n' ' ')"

# Text that tells the reader to add an MCP server the edition does not declare is refused
# (6.4.0, 2026-12-13: "Plugin text adds a server the plugin does not declare"). The edition
# declares none, so no shipped file may name one, a server tool, or a .mcp.json.
mcptext="$(grep -rniE 'context7|mcp__|mcp add|github-mcp|\.mcp\.json|mcp server|via .mcp.' "$DIST" 2>/dev/null | grep -viE 'no mcp server|no hooks, no mod and no mcp' | sed "s|^$DIST/||" | cut -c1-120 | head -3)"
[[ -z "$mcptext" ]] && ok "no shipped text names an MCP server the edition does not declare" || bad "shipped text names an undeclared MCP server" "$(echo "$mcptext" | tr '\n' ' ')"

echo
echo "passed: $PASS   failed: $FAIL"
if [[ "$FAIL" -gt 0 ]]; then printf 'failing:'; printf ' [%s]' "${FAILED[@]}"; echo; exit 1; fi
exit 0
