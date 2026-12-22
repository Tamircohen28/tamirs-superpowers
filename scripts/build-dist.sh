#!/usr/bin/env bash
# build-dist.sh — one host's subset of this repository, as a directory.
#
# WHAT IT IS FOR
#   This repository ships to several hosts from one source and carries its tests,
#   engineering docs, evals, fixtures and every other host's adapter beside the plugin.
#   No host should receive the whole tree: Anthropic's plugin directory holds a listing
#   on files it cannot vouch for, Codex's hooks parser rejects the key that names the
#   mod, Cursor reads a different hooks bundle, and a marketplace tarball with five
#   hosts' manifests in it is five times the surface to review. So each host gets a
#   SUBSET, written by this script from a per-target table (roots, prunes, README),
#   then held to that target's rules by check-dist.sh (or, for Claude, by
#   check-claude-dist.sh, whose rules are the directory's).
#
#   build-claude-dist.sh is a thin wrapper around `--target claude`; the release
#   workflow tags that tree (the directory tracks a tag) and attaches the other targets
#   to the GitHub Release as tarballs. CI builds and checks every target on every pull
#   request, so master never merges a change that would break a host's subset.
#   Design: docs/engineering/build-and-release/directory-distribution.md (the Claude
#   tree) and docs/engineering/build-and-release/manifests.md (the one-source manifests).
#
# WHAT GOES IN
#   The target's roots, copied as regular files (symlinks are dereferenced), with the
#   development-only subtrees pruned; then every file a shipped Markdown file links to
#   relatively, pulled in transitively so no shipped doc points at a 404. A link whose
#   target exists nowhere in the repository is reported and left alone (it was already
#   broken on master); a link to a file outside the target's allowed set (another
#   host's docs, the changelog, docs/engineering/) is left out and listed.
#
# Usage: build-dist.sh <out-dir> --target <claude|codex|codex-directory|cursor|cursor-marketplace|gemini|antigravity|opencode|agent-plugins>
#                      [--source <repo-root>] [--force] [--quiet]
#   <out-dir> must not exist, or be empty, unless --force (then it is emptied).
#   --list-targets prints the target names and exits.
set -euo pipefail

OUT=""; SRC=""; FORCE=0; QUIET=0; TARGET=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --source) SRC="$2"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --quiet) QUIET=1; shift ;;
    --list-targets) echo "claude codex codex-directory cursor cursor-marketplace gemini antigravity opencode agent-plugins"; exit 0 ;;
    -h|--help) sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//; $d'; exit 0 ;;
    *) if [[ -z "$OUT" ]]; then OUT="$1"; shift; else echo "unexpected argument: $1" >&2; exit 2; fi ;;
  esac
done
usage() { echo "usage: build-dist.sh <out-dir> --target <claude|codex|codex-directory|cursor|cursor-marketplace|gemini|antigravity|opencode|agent-plugins> [--source <repo-root>] [--force] [--quiet]" >&2; exit 2; }
[[ -n "$OUT" && -n "$TARGET" ]] || usage

SRC="${SRC:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
SRC="$(cd "$SRC" && pwd)"
[[ -f "$SRC/.claude-plugin/plugin.json" ]] || { echo "build-dist: $SRC has no .claude-plugin/plugin.json" >&2; exit 1; }

log() { [[ "$QUIET" -eq 1 ]] || echo "$@"; }

# --- the per-target table --------------------------------------------------------------
# Every target shares the canonical content (skills, agents where the host reads them,
# core, rules, templates, config, the scripts skills run) and the three policy files.
# What differs is the manifest set, the hooks file, and which docs come along.
COMMON_ROOTS=(LICENSE SECURITY.md PRIVACY.md plugin-version.json skills core rules templates config scripts)
# Development-only subtrees, pruned at any depth for every target.
PRUNE_DIRS=(evals fixtures eval-viewer __pycache__ .pytest_cache node_modules)
# Development-only paths, pruned for every target. Build and check scripts are not
# part of any distribution; other hosts' setup libraries are added per target below.
COMMON_PRUNE=(
  scripts/check-branch-literals.sh scripts/check-capability-registry.sh scripts/check-feature-equivalence.sh
  scripts/check-manifest-declares.sh scripts/check-platform-targets.sh scripts/check-action-pinning.sh
  docs/engineering docs/changelog
  skills/repo/_contract/templates/legacy-scaffold-templates.md
  scripts/build-dist.sh scripts/check-dist.sh scripts/build-claude-dist.sh scripts/check-claude-dist.sh
  scripts/build-cursor-commands.sh scripts/build-gemini-extension.sh scripts/build-opencode-agents.sh
  scripts/build-opencode-commands.sh scripts/build-codex-hooks.sh scripts/build-codex-agents.sh
  scripts/build-cursor-rules.sh scripts/build-manifests.sh scripts/probe-platform-versions.sh
  scripts/typecheck-mods.sh scripts/check-platform-version-pins.sh scripts/check-gemini-adapter.sh
  scripts/check-opencode-permission-keys.sh scripts/build-gemini-hooks.sh scripts/build-antigravity-plugin.sh
  scripts/build-agents-skills.sh scripts/check-skills-ref.sh scripts/check-token-budget.sh
  scripts/check-repo-description.sh
)
ROOTS=(); PRUNE_PATHS=("${COMMON_PRUNE[@]}"); README_SRC="README.md"; CLOSURE_EXTRA="docs/user"
case "$TARGET" in
  claude)
    # Anthropic's plugin directory, the lite build (5.6.2): the directory accepts command
    # hooks, local MCP servers, commands in the plugin's settings and mods only from Verified
    # organizations, and refused 5.5.1 and 5.6.0 for carrying them. So this target ships
    # skills, agents and output styles only — no hooks/, no mod/, no .mcp.json, and the
    # manifest copy is stripped of hooks, mcpServers, settings, types and userConfig below.
    # The full plugin keeps shipping from the marketplace. No other host's manifest or docs,
    # and the directory-specific README.
    #
    # The prose-only edition (6.1.3): on 2026-11-26 the directory refused 6.1.2 outright
    # because an unverified organization may ship only Markdown, text, JSON, YAML and
    # images — no script, no .conf/.html/.mjs/.py, no AGENTS.md or nested .claude-plugin —
    # with allowed-tools limited to Read, Grep, Glob and LS and frontmatter limited to an
    # allowed key list. Most skills run scripts, so this edition ships only the skills
    # that work as plain instructions (DIRECTORY_SKILLS), the agents and the output style,
    # with their frontmatter rewritten below; core/, rules/, templates/, config/, scripts/
    # and docs/user/ stay with the full plugin. check-claude-dist.sh holds every rule.
    # 6.4.0: find-skill and platform-sync left the edition. Both tell Claude to fetch pages
    # and READMEs from third-party servers, and on 2026-12-13 the directory refused 6.3.4 with
    # "Needs a person's approval" (AUTO_REFUSED): "sending data elsewhere, fetching its
    # instructions from a server". check-claude-dist.sh now fails a shipped file that does.
    DIRECTORY_SKILLS=(skills/dev-workflow/decision skills/toolkit/retro
      skills/creative/field-notebook-ui skills/documentation/dark-terminal-doc)
    ROOTS=(.claude-plugin/plugin.json listing/icon.png agents output-styles "${DIRECTORY_SKILLS[@]}"
      LICENSE SECURITY.md PRIVACY.md)
    README_SRC="platforms/claude/directory/README.md"
    # A link pulls in only the agents' role contracts and the policies they cite (plain
    # Markdown). docs/user/ stays out: it holds agents.md, a name the directory refuses in
    # any case.
    CLOSURE_EXTRA="core/roles core/policies"
    # 6.5.2: research-agent tells Claude to search and fetch from the web, which the
    # directory holds for a person's review (see the rewrites after the frontmatter step).
    PRUNE_PATHS+=(agents/research-agent.md core/roles/research-agent.md)
    ;;
  codex-directory)
    # OpenAI's plugin directory (ChatGPT and Codex): four skills plus the hosted MCP server
    # (platforms/codex/mcp-server, declared by platforms/codex/directory/mcp.json), because the
    # directory stopped taking skills-only plugins in December 2026. The directory
    # refuses lifecycle hooks, agents and commands, userConfig, and a local stdio MCP server
    # from anyone not on its partner allowlist; it wants every skill as an immediate child of
    # skills/ and a manifest whose skills field names that folder
    # (developers.openai.com/plugins/guides/submit-claude-plugin,
    # developers.openai.com/plugins/deploy/submission-errors). Most skills here run scripts
    # that find their helpers through the two-level skills/<category>/<skill> layout and
    # Claude's plugin variables, so, like the Claude directory edition, this one ships only
    # the skills that work as plain instructions, flattened to skills/<skill> below, with
    # the listing text from platforms/codex/directory/manifest.json.
    # check-dist.sh --target codex-directory holds every rule; release.yml packs it as a ZIP.
    OPENAI_SKILLS=(skills/dev-workflow/decision skills/toolkit/retro
      skills/creative/field-notebook-ui skills/documentation/dark-terminal-doc)
    ROOTS=(.codex-plugin/plugin.json listing/icon.png "${OPENAI_SKILLS[@]}" LICENSE SECURITY.md PRIVACY.md TERMS.md plugin-version.json)
    README_SRC="platforms/codex/directory/README.md"
    CLOSURE_EXTRA=""
    ;;
  cursor-marketplace)
    # The Cursor Marketplace edition: the cursor subset below, plus what Cursor's own
    # submission review asks for (cursor/plugins: create-plugin/skills/review-plugin-submission):
    # a README that states purpose, install and what ships, a repository-hosted logo, and
    # listing text that matches the tree. Every listing and every update is reviewed by hand.
    ROOTS=(.cursor-plugin/plugin.json platforms/cursor .cursor agents hooks assets/logo.png "${COMMON_ROOTS[@]}")
    PRUNE_PATHS+=(hooks/hooks.json platforms/cursor/marketplace
      docs/user/install/claude-code.md docs/user/install/claude-desktop.md docs/user/install/codex.md docs/user/install/gemini.md docs/user/install/opencode.md
      scripts/lib/setup-claude.sh scripts/lib/setup-codex.sh scripts/lib/setup-gemini.sh scripts/lib/setup-opencode.sh
      scripts/statusline.sh)
    README_SRC="platforms/cursor/marketplace/README.md"
    ;;
  codex)
    # Codex loads the root Agent Plugins manifest (extensions.com.openai) or, before
    # 0.147, .codex-plugin/plugin.json; both point hooks at the generated Codex file,
    # which has no `modules` key. The mod, output styles and the Claude hooks file stay
    # out: Codex runs none of them.
    # No Agent Plugins root manifest here: measured on codex-cli 0.163.0, a plugin that
    # carries one has its hook sources emptied before any hooks path is read, so the
    # Codex subset ships the overlay route only.
    ROOTS=(.codex-plugin/plugin.json .agents/plugins/marketplace.json platforms/codex .codex hooks "${COMMON_ROOTS[@]}")
    PRUNE_PATHS+=(hooks/hooks.json
      docs/user/install/claude-code.md docs/user/install/claude-desktop.md docs/user/install/cursor.md docs/user/install/gemini.md docs/user/install/opencode.md
      scripts/lib/setup-claude.sh scripts/lib/setup-cursor.sh scripts/lib/setup-gemini.sh scripts/lib/setup-opencode.sh
      scripts/statusline.sh)
    ;;
  cursor)
    # Cursor prefers .cursor-plugin/plugin.json; its hooks bundle and mcp.json (with the
    # declared plugin variable) live under platforms/cursor. Rules and commands are the
    # generated .cursor/ adapters; agents are read from agents/ directly.
    ROOTS=(.cursor-plugin/plugin.json platforms/cursor .cursor agents hooks "${COMMON_ROOTS[@]}")
    PRUNE_PATHS+=(hooks/hooks.json
      docs/user/install/claude-code.md docs/user/install/claude-desktop.md docs/user/install/codex.md docs/user/install/gemini.md docs/user/install/opencode.md
      scripts/lib/setup-claude.sh scripts/lib/setup-codex.sh scripts/lib/setup-gemini.sh scripts/lib/setup-opencode.sh
      scripts/statusline.sh)
    ;;
  gemini)
    # Gemini CLI reads gemini-extension.json and the .gemini/ adapter (flat skill mirror,
    # translated agents). The mirror's symlinks are dereferenced into copies here, so the
    # tarball is self-contained. Gemini runs hooks from <extension>/hooks/hooks.json and
    # nowhere else (the manifest cannot point elsewhere; measured on 0.64.0), so the
    # Claude file is pruned and the GENERATED platforms/gemini/hooks.json takes its
    # place below, with the deny policies beside it under policies/.
    ROOTS=(gemini-extension.json .gemini platforms/gemini hooks "${COMMON_ROOTS[@]}")
    PRUNE_PATHS+=(hooks/hooks.json platforms/gemini/hooks.json platforms/gemini/policies platforms/gemini/policies.source.json
      docs/user/install/claude-code.md docs/user/install/claude-desktop.md docs/user/install/codex.md docs/user/install/cursor.md docs/user/install/opencode.md
      scripts/lib/setup-claude.sh scripts/lib/setup-codex.sh scripts/lib/setup-cursor.sh scripts/lib/setup-opencode.sh
      scripts/statusline.sh)
    ;;
  opencode)
    # OpenCode reads opencode.json, AGENTS.md and the .opencode/ adapter (agents, commands,
    # the V2 plugin). It executes no shell hook. The plugin's guard.ts runs one parser,
    # hooks/lib/write-targets.py (stdlib-only Python, nothing else imported), so that one
    # file ships; check-dist.sh allows exactly it under hooks/.
    ROOTS=(opencode.json AGENTS.md .opencode platforms/opencode hooks/lib/write-targets.py "${COMMON_ROOTS[@]}")
    PRUNE_PATHS+=(
      docs/user/install/claude-code.md docs/user/install/claude-desktop.md docs/user/install/codex.md docs/user/install/cursor.md docs/user/install/gemini.md
      scripts/lib/setup-claude.sh scripts/lib/setup-codex.sh scripts/lib/setup-cursor.sh scripts/lib/setup-gemini.sh
      scripts/statusline.sh)
    ;;
  antigravity)
    # Antigravity's plugin is a closed schema: plugin.json {name, description},
    # mcp_config.json {mcpServers}, skills/<name>/SKILL.md one level deep, agents/*.md,
    # and no hooks file (it runs none). The flat skill set is the .agents/skills mirror
    # dereferenced into copies and moved to skills/ below; the agents are the Gemini
    # translations. Nothing here is measured against a live binary
    # (core/capabilities/platforms.json lists the surface as unverified).
    ROOTS=(platforms/antigravity .agents/skills .gemini/agents core rules templates config scripts/github-mcp.sh LICENSE SECURITY.md PRIVACY.md plugin-version.json)
    PRUNE_PATHS+=(platforms/antigravity/adapter.yaml platforms/antigravity/README.md docs/user/install scripts/lib scripts/statusline.sh)
    README_SRC="platforms/antigravity/README.md"
    ;;
  agent-plugins)
    # The portable package: the Agent Plugins 1.0 root manifest, mcp.json, skills, and
    # what the skills link to. No hooks, no agents, no host manifest — a client that
    # wants more reads its own namespace from plugin.json's extensions.
    # The manifest and mcp.json are generated under platforms/agent-plugins/ (a root
    # plugin.json in the repository makes Codex drop every hook) and moved to the root of
    # this subset below.
    ROOTS=(platforms/agent-plugins skills core rules templates config scripts/github-mcp.sh LICENSE SECURITY.md PRIVACY.md plugin-version.json)
    PRUNE_PATHS+=(docs/user/install scripts/lib scripts/statusline.sh)
    ;;
  *) echo "build-dist: unknown target '$TARGET' (try --list-targets)" >&2; exit 2 ;;
esac

if [[ -e "$OUT" ]]; then
  if [[ -n "$(ls -A "$OUT" 2>/dev/null)" ]]; then
    if [[ "$FORCE" -eq 1 ]]; then rm -rf "${OUT:?}"/* "${OUT:?}"/.[!.]* 2>/dev/null || true
    else echo "build-dist: $OUT is not empty (pass --force to empty it)" >&2; exit 1; fi
  fi
fi
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"

prune_dir_args=()
for d in "${PRUNE_DIRS[@]}"; do prune_dir_args+=(-not -path "*/$d/*" -not -name "$d"); done

copy_one() {
  # $1: path relative to SRC. Regular files only; a symlink is followed to its target.
  local rel="$1" src="$SRC/$1" dst="$OUT/$1"
  [[ -e "$src" ]] || return 0
  for p in "${PRUNE_PATHS[@]}"; do [[ "$rel" == "$p" || "$rel" == "$p"/* ]] && return 0; done
  mkdir -p "$(dirname "$dst")"
  cp -L "$src" "$dst"
}

for root in "${ROOTS[@]}"; do
  if [[ -d "$SRC/$root" ]]; then
    while IFS= read -r f; do copy_one "${f#"$SRC"/}"; done < <(find -L "$SRC/$root" -type f "${prune_dir_args[@]}" | sort)
  elif [[ -f "$SRC/$root" ]]; then
    copy_one "$root"
  else
    log "build-dist: note: $root is absent on this source, skipped"
  fi
done

# The README: the directory-specific one for Claude, the repository's for everyone else.
cp -L "$SRC/$README_SRC" "$OUT/README.md"
# The directory editions carry their own privacy and security policies. The repository's
# describe the full plugin's GitHub MCP server, Pushover hook and mod, and on 2026-12-13
# Anthropic's directory refused 6.4.0 because shipped text told the reader to set up an MCP
# server the edition does not declare ("Plugin text adds a server the plugin does not declare").
case "$TARGET" in
  claude) EDITION_DIR="platforms/claude/directory" ;;
  codex-directory) EDITION_DIR="platforms/codex/directory" ;;
  *) EDITION_DIR="" ;;
esac
if [[ -n "$EDITION_DIR" ]]; then
  for f in PRIVACY.md SECURITY.md; do cp -L "$SRC/$EDITION_DIR/$f" "$OUT/$f"; done
fi

# The Claude directory edition uses report-only variants where the full
# toolkit can modify configuration or execute a multi-agent workflow.
if [[ "$TARGET" == "claude" ]]; then
  # Stage the Claude directory workflows separately; no other target sees them.
  for workflow in implementation-plan targeted-debug diagnose-objective review-diff release-readiness work-handoff; do
    skill="$OUT/skills/directory-workflow/$workflow"
    mkdir -p "$skill"
    cp -L "$SRC/$EDITION_DIR/workflows/$workflow/SKILL.md" "$skill/SKILL.md"
  done
  cp -L "$SRC/$EDITION_DIR/retro.md" "$OUT/skills/toolkit/retro/SKILL.md"
  cp -L "$SRC/$EDITION_DIR/orchestrator.md" "$OUT/agents/orchestrator.md"
  mkdir -p "$OUT/core/roles"
  cp -L "$SRC/$EDITION_DIR/orchestrator-role.md" "$OUT/core/roles/orchestrator.md"
  mkdir -p "$OUT/core/policies"
  cp -L "$SRC/$EDITION_DIR/safety.md" "$OUT/core/policies/safety.md"
fi

# The directory's lite build: a manifest with no hooks, MCP server, settings command, mod
# types or user options (each is refused from an unverified organization). Since 2026-12-10
# the directory also refuses, from an unverified organization, every manifest field outside
# its allowed list: so the copy keeps only MANIFEST_KEEP, in the source's order. That drops
# the listing links (documentationUrl, supportUrl, privacyPolicyUrl, which Claude Code does
# not read), displayName and engines (reported as fields from another tool's manifest), and
# defaultEnabled (true is the default). The icon is the one listing field kept, at the place
# the directory asks for: .claude-plugin/icon.png. Written with ensure_ascii=False so the
# description's em dashes stay readable.
if [[ "$TARGET" == "claude" && -f "$OUT/.claude-plugin/plugin.json" ]]; then
  python3 - "$OUT/.claude-plugin/plugin.json" "$SRC/platforms/claude/directory/manifest.json" <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p, encoding="utf-8"))
MANIFEST_KEEP = ("name", "version", "description", "author", "homepage", "repository",
                 "license", "keywords", "icon", "skills", "agents", "outputStyles")
d = {k: v for k, v in d.items() if k in MANIFEST_KEEP}
# The listing text: the source description and keywords name 30 skills, hooks, a
# statusline and MCP stubs, none of which this edition ships, so the directory copy takes
# them from platforms/claude/directory/manifest.json (passed as argv[2]).
if len(sys.argv) > 2 and sys.argv[2]:
    over = json.load(open(sys.argv[2], encoding="utf-8"))
    for k in ("description", "keywords"):
        if k in over:
            d[k] = over[k]
# Only the skill folders this edition ships: a named folder that is absent is a load
# failure, which the directory reports as part of the plugin it could not read.
import os
root = os.path.dirname(os.path.dirname(p))
if isinstance(d.get("skills"), list):
    d["skills"] = [s for s in d["skills"] if os.path.isdir(os.path.join(root, s))]
    d["skills"].append("./skills/directory-workflow")
# The source keeps its icon in listing/ (the marketplace copy names it there); the
# directory reads it from .claude-plugin/icon.png.
src_icon = os.path.join(root, "listing", "icon.png")
if os.path.isfile(src_icon):
    os.replace(src_icon, os.path.join(root, ".claude-plugin", "icon.png"))
    try:
        os.rmdir(os.path.join(root, "listing"))
    except OSError:
        pass
    d["icon"] = "./.claude-plugin/icon.png"
open(p, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
PY
  # Frontmatter, cut to what the directory accepts from an unverified organization: an
  # allowed key list per kind, and no tool list naming anything beyond Read, Grep, Glob
  # and LS. A skill's allowed-tools keeps only those four (the key goes when none is
  # left). An agent that writes (Edit or Write in its tools) drops its list and inherits
  # the session's tools under the person's normal prompts; any other agent is cut to a
  # read-only Read, Grep, Glob, so no reviewer gains write access. Line-based on purpose:
  # top-level keys sit at column 0 and their values continue on indented or "- " lines.
  python3 - "$OUT" <<'PY'
import os, re, sys
out = sys.argv[1]
SAFE = ["Read", "Grep", "Glob", "LS"]
KEEP = {
    "skill": ["name", "description", "argument-hint", "model", "user-invocable", "disable-model-invocation", "allowed-tools"],
    "agent": ["name", "description", "model", "tools"],
    "style": ["name", "description", "keep-coding-instructions"],
}

def split(text):
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---\n", 4)
    if end < 0:
        return None
    return text[4:end], text[end + 5:]

def blocks(fm):
    cur = None
    for line in fm.split("\n"):
        m = re.match(r"^([A-Za-z_][A-Za-z0-9_-]*):(.*)$", line)
        if m:
            if cur is not None:
                yield cur
            cur = [m.group(1), m.group(2), []]
        elif cur is not None:
            cur[2].append(line)
    if cur is not None:
        yield cur

def tool_list(head, rest):
    items = [l.strip()[2:].strip() for l in rest if l.strip().startswith("- ")]
    head = head.strip()
    if head.startswith("[") and head.endswith("]"):
        head = head[1:-1]
    items += [t.strip() for t in head.split(",") if t.strip()]
    return items

def rewrite(path, kind):
    text = open(path, encoding="utf-8").read()
    parts = split(text)
    if not parts:
        return
    fm, body = parts
    lines = []
    for key, head, rest in blocks(fm):
        if key not in KEEP[kind]:
            continue
        if key == "allowed-tools":
            tools = [t for t in tool_list(head, rest) if t in SAFE]
            if tools:
                lines.append("allowed-tools:")
                lines += [f"- {t}" for t in tools]
            continue
        if key == "tools":
            tools = tool_list(head, rest)
            if "Edit" in tools or "Write" in tools:
                continue
            lines.append("tools: Read, Grep, Glob")
            continue
        lines.append(f"{key}:{head}")
        lines += rest
    open(path, "w", encoding="utf-8").write("---\n" + "\n".join(lines) + "\n---\n" + body)

for d, _, fs in os.walk(out):
    for f in fs:
        p = os.path.join(d, f)
        rel = os.path.relpath(p, out)
        if f == "SKILL.md" and rel.startswith("skills/"):
            rewrite(p, "skill")
        elif rel.startswith("agents/") and f.endswith(".md"):
            rewrite(p, "agent")
        elif rel.startswith("output-styles/") and f.endswith(".md"):
            rewrite(p, "style")
PY
  # 6.5.2: no shipped instruction reaches a server. On 2026-12-13 the directory refused 6.5.1
  # again with "Needs a person's approval" (AUTO_REFUSED), naming no file. What was left that
  # reaches the network: decision looked an issue up with `gh issue view`, field-notebook-ui
  # and dark-terminal-doc load their faces from Google Fonts, and research-agent (pruned
  # above) tells Claude to search the web. So this edition asks the person to paste the issue
  # and names the faces with a system fallback instead of loading them. Each rewrite asserts
  # its source text, so an edit to the skill fails the build instead of shipping the fetch.
  python3 - "$OUT" <<'PY'
import os, sys
out = sys.argv[1]

def sub(rel, old, new):
    p = os.path.join(out, rel)
    text = open(p, encoding="utf-8").read()
    n = text.count(old)
    if n != 1:
        sys.exit(f"build-dist: {rel}: expected the passage once, found {n}: {old[:60]!r}")
    open(p, "w", encoding="utf-8").write(text.replace(old, new))

dec = "skills/dev-workflow/decision/SKILL.md"
sub(dec, """1. **Argument looks like a GitHub issue/PR** — a bare number (`57`, `#57`) or a GitHub URL containing `/issues/` or `/pull/`:
   ```bash
   # Infer owner/repo from the URL, or from the current repo if none is given
   gh issue view <number> --json title,body,comments,url -R <owner/repo>
   ```
   If that 404s, or the URL/context says `/pull/`, retry with `gh pr view` instead. If no repo can be inferred (not inside a git checkout, ambiguous), ask the user which repo before fetching.

   `gh` is an **optional** capability. If `github_cli` is unavailable on this platform, say so plainly and ask the user to paste the issue text — never silently skip the decision.
""", """1. **Argument looks like a GitHub issue/PR** — a bare number (`57`, `#57`) or a GitHub URL containing `/issues/` or `/pull/`: ask the user to paste its text (title, description and the comments that matter), then build the summary and the options from what they paste. Never guess an issue's contents from its number.
""")
sub(dec, "- **`gh` fetch fails or `gh` is absent**: report it plainly (don't retry silently) and fall back to asking the user to paste the decision directly.\n",
    "- **Issue or PR named but not pasted**: ask for its text once more, or offer to work from what the conversation already says about it.\n")
sub(dec, "- Never swallow a `gh` fetch error — surface it and fall back to asking the user directly.\n",
    "- Never present an issue or PR the user has not pasted as if you had read it.\n")
sub(dec, "| `gh issue view 57`, summarize plainly, build options from the issue body/discussion. |",
    "| Ask the user to paste issue #57, summarize it plainly, build options from its body and discussion. |")

fn = "skills/creative/field-notebook-ui/SKILL.md"
sub(fn, """Always load via Google Fonts in a `useEffect`:

```js
useEffect(() => {
  const link = document.createElement("link");
  link.rel = "stylesheet";
  link.href = "https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Inter:wght@400;500;600&family=JetBrains+Mono:wght@400;500;700&display=swap";
  document.head.appendChild(link);
}, []);
```
""", """Name each face in a stack that ends in a system font, and load nothing from the network: the
page uses the face where the viewer has it installed and the system face everywhere else.

```js
const FONT = {
  display: "'Space Grotesk', system-ui, sans-serif",
  body: "'Inter', system-ui, sans-serif",
  mono: "'JetBrains Mono', ui-monospace, monospace",
};
```
""")
sub(fn, "6. Inject fonts and global CSS at mount", "6. Inject the global CSS at mount")
sub(fn, "    // Inject fonts + global CSS (focus ring, reduced-motion)", "    // Inject global CSS (focus ring, reduced-motion)")
sub(fn, """The template injects Google Fonts. That is a **view-time network dependency**, and it fails
offline and under a strict Content-Security-Policy. Always declare a real fallback stack —
`'Space Grotesk', system-ui, sans-serif` and `'Inter', system-ui, sans-serif` — so the page
degrades to system faces rather than to a broken layout. Fonts are the only permitted remote
asset; everything else is inline.""", """The output loads nothing from the network: no font, script or stylesheet. Always declare a
real fallback stack — `'Space Grotesk', system-ui, sans-serif` and
`'Inter', system-ui, sans-serif` — so the page renders in system faces wherever the named
ones are not installed. Everything is inline.""")

dt = "skills/documentation/dark-terminal-doc/SKILL.md"
sub(dt, "no CDN scripts (Google Fonts import is the only external call — degrades gracefully offline).",
    "no CDN scripts, no font import: the file makes no external call.")
sub(dt, "no CDN scripts beyond the Google Fonts import.", "no CDN scripts, no font import.")
sub(dt, "keep the page readable when the Google Fonts import is blocked — offline, behind a proxy, or under a strict Content-Security-Policy. The import is the one permitted external call precisely because it degrades; a bare `font-family: 'Syne'` does not.",
    "keep the page readable on every machine that does not have those faces installed; a bare `font-family: 'Syne'` does not.")
sub(dt, "no external dependencies except Google Fonts import", "no external dependencies")
css = "skills/documentation/dark-terminal-doc/references/css-design-system.md"
sub(css, """## Google Fonts Import

```css
@import url('https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@400;600&family=Syne:wght@400;600;700;800&display=swap');
```

---

""", "")
PY
fi

# The OpenAI directory edition: skills flattened to skills/<skill> (the portal reads only
# immediate children), the icon at assets/icon.png, and a manifest cut to the fields the
# portal reads, with the listing text from platforms/codex/directory/manifest.json. The
# shipped skills hold no relative link, so flattening moves no link target
# (check-dist.sh fails one that does). Skill frontmatter keeps name and description: the
# portal reads nothing else, and Claude-only keys (allowed-tools, model, effort) mean
# nothing on ChatGPT.
if [[ "$TARGET" == "codex-directory" ]]; then
  python3 - "$OUT" "$SRC/platforms/codex/directory/manifest.json" <<'PY'
import json, os, re, shutil, sys
out, over_p = sys.argv[1], sys.argv[2]
skills = os.path.join(out, "skills")
for cat in sorted(os.listdir(skills)):
    cdir = os.path.join(skills, cat)
    if os.path.isfile(os.path.join(cdir, "SKILL.md")):
        continue
    for name in sorted(os.listdir(cdir)):
        shutil.move(os.path.join(cdir, name), os.path.join(skills, name))
    os.rmdir(cdir)
for name in os.listdir(skills):
    p = os.path.join(skills, name, "SKILL.md")
    text = open(p, encoding="utf-8").read()
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m:
        continue
    keep, cur = [], None
    for line in m.group(1).split("\n"):
        k = re.match(r"^([A-Za-z_][A-Za-z0-9_-]*):", line)
        if k:
            cur = k.group(1)
        if cur in ("name", "description"):
            keep.append(line)
    open(p, "w", encoding="utf-8").write("---\n" + "\n".join(keep) + "\n---\n" + text[m.end():])
icon = os.path.join(out, "listing", "icon.png")
if os.path.isfile(icon):
    os.makedirs(os.path.join(out, "assets"), exist_ok=True)
    os.replace(icon, os.path.join(out, "assets", "icon.png"))
    os.rmdir(os.path.join(out, "listing"))
mp = os.path.join(out, ".codex-plugin", "plugin.json")
d = json.load(open(mp, encoding="utf-8"))
KEEP = ("name", "version", "description", "author", "homepage", "repository", "license", "keywords", "interface")
d = {k: v for k, v in d.items() if k in KEEP}
over = json.load(open(over_p, encoding="utf-8"))
for k in ("description", "keywords", "interface", "mcpServers", "extensions"):
    if k in over:
        d[k] = over[k]
d["skills"] = "./skills/"
open(mp, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
PY
  # The hosted server's declaration: one remote URL, no credential (check-dist.sh holds it).
  cp -L "$SRC/platforms/codex/directory/mcp.json" "$OUT/.mcp.json"
fi

# The Cursor Marketplace edition: the repository-hosted logo its listing shows.
if [[ "$TARGET" == "cursor-marketplace" ]]; then
  python3 - "$OUT/.cursor-plugin/plugin.json" "$SRC/platforms/cursor/marketplace/manifest.json" <<'PY'
import json, sys
p, over_p = sys.argv[1], sys.argv[2]
d = json.load(open(p, encoding="utf-8"))
over = json.load(open(over_p, encoding="utf-8"))
for k, v in over.items():
    if not k.startswith("_"):
        d[k] = v
open(p, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
PY
fi

# The Agent Plugins package reads its manifest and mcp.json at the package root.
if [[ "$TARGET" == "agent-plugins" && -d "$OUT/platforms/agent-plugins" ]]; then
  mv "$OUT/platforms/agent-plugins/plugin.json" "$OUT/plugin.json"
  mv "$OUT/platforms/agent-plugins/mcp.json" "$OUT/mcp.json"
fi

# Gemini reads only <extension>/hooks/hooks.json: the generated file and the policies.
if [[ "$TARGET" == "gemini" ]]; then
  cp -L "$SRC/platforms/gemini/hooks.json" "$OUT/hooks/hooks.json"
  mkdir -p "$OUT/policies" && cp -L "$SRC"/platforms/gemini/policies/*.toml "$OUT/policies/"
fi

# --- markdown-link closure ---------------------------------------------------------------
# Every shipped .md may link to a file not shipped yet. Pull such targets in from the
# source, transitively, so the shipped tree is self-contained. Only a target inside the
# shipped roots or under docs/user/ is pulled; a link to a contributor, engineering or
# other-host file is left out and listed. The changelog and the engineering docs are
# left out on purpose: they are where this repository talks about what it used to do,
# and a scanner reads a sentence such as "no longer reads the token from the
# environment" as a credential read.
CLOSURE_ALLOW="$CLOSURE_EXTRA ${ROOTS[*]}"
CLOSURE_PRUNE_DIRS="${PRUNE_DIRS[*]}"
CLOSURE_PRUNE_PATHS="${PRUNE_PATHS[*]}"
export CLOSURE_ALLOW CLOSURE_PRUNE_DIRS CLOSURE_PRUNE_PATHS
python3 - "$SRC" "$OUT" "$QUIET" <<'PY'
import os, re, shutil, sys
src, out, quiet = sys.argv[1], sys.argv[2], sys.argv[3] == "1"
allow = os.environ["CLOSURE_ALLOW"].split()
prune_dirs = set(os.environ["CLOSURE_PRUNE_DIRS"].split())
prune_paths = os.environ["CLOSURE_PRUNE_PATHS"].split()
left_out = set()

def shippable(rel):
    parts = rel.split("/")
    if any(p in prune_dirs for p in parts[:-1]):
        return False
    if any(rel == p or rel.startswith(p + "/") for p in prune_paths):
        return False
    return any(rel == a or rel.startswith(a + "/") for a in allow)
link = re.compile(r'(?<!\!)\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)')
img = re.compile(r'!\[[^\]]*\]\(([^)\s]+)')
skip_prefix = ("http://", "https://", "mailto:", "#", "//")
broken, pulled, seen = set(), [], set()

def targets(md_path):
    text = open(md_path, encoding="utf-8", errors="replace").read()
    text = re.sub(r"```.*?```", "", text, flags=re.S)
    for m in list(link.finditer(text)) + list(img.finditer(text)):
        t = m.group(1).strip("<>")
        if t.startswith(skip_prefix) or ":" in t.split("/")[0]:
            continue
        t = t.split("#", 1)[0]
        if not t:
            continue
        yield os.path.normpath(os.path.join(os.path.dirname(md_path), t))

def md_files():
    for d, _, fs in os.walk(out):
        for f in fs:
            if f.endswith(".md"):
                yield os.path.join(d, f)

queue = list(md_files())
while queue:
    md = queue.pop()
    if md in seen:
        continue
    seen.add(md)
    for tgt in targets(md):
        rel = os.path.relpath(tgt, out)
        if rel.startswith(".."):
            broken.add((os.path.relpath(md, out), rel))
            continue
        if os.path.exists(tgt):
            continue
        if not shippable(rel):
            left_out.add((os.path.relpath(md, out), rel))
            continue
        cand = os.path.join(src, rel)
        if os.path.isfile(cand):
            os.makedirs(os.path.dirname(tgt), exist_ok=True)
            shutil.copy(os.path.realpath(cand), tgt)
            pulled.append(rel)
            if tgt.endswith(".md"):
                queue.append(tgt)
        elif os.path.isdir(cand):
            for name in ("README.md", "index.md"):
                c = os.path.join(cand, name)
                if os.path.isfile(c):
                    os.makedirs(tgt, exist_ok=True)
                    shutil.copy(os.path.realpath(c), os.path.join(tgt, name))
                    pulled.append(os.path.join(rel, name))
                    queue.append(os.path.join(tgt, name))
                    break
            else:
                broken.add((os.path.relpath(md, out), rel))
        else:
            broken.add((os.path.relpath(md, out), rel))

if not quiet:
    if pulled:
        print(f"build-dist: pulled {len(pulled)} linked file(s) in:")
        for p in sorted(pulled):
            print(f"  + {p}")
    if left_out:
        print(f"build-dist: {len(left_out)} link(s) point at files outside this distribution (left out):")
        for f, t in sorted(left_out):
            print(f"  - {f} -> {t}")
    if broken:
        print(f"build-dist: {len(broken)} link(s) resolve nowhere (already broken on master):")
        for f, t in sorted(broken):
            print(f"  ! {f} -> {t}")
PY

# --- tidy ----------------------------------------------------------------------------------
find "$OUT" -type d -empty -delete
count="$(find "$OUT" -type f | wc -l | tr -d ' ')"
links="$(find "$OUT" -type l | wc -l | tr -d ' ')"
# Antigravity's layout, applied after the link closure so every relative link was
# resolved against the source layout: manifest and MCP config at the root, the flat
# skill mirror at skills/, the translated agents at agents/. The flat layout sits one
# directory shallower than the source tree, so a skill's relative link into core/ or
# rules/ resolves one level short there; Antigravity reads SKILL.md for the model, which
# the host resolves by name, not by path, so the prose link is informational.
if [[ "$TARGET" == "antigravity" ]]; then
  mv "$OUT/platforms/antigravity/plugin.json" "$OUT/plugin.json"
  mv "$OUT/platforms/antigravity/mcp_config.json" "$OUT/mcp_config.json"
  rmdir "$OUT/platforms/antigravity" "$OUT/platforms" 2>/dev/null || true
  if [[ -d "$OUT/.agents/skills" ]]; then
    mv "$OUT/.agents/skills" "$OUT/skills"; rmdir "$OUT/.agents" 2>/dev/null || true
  fi
  if [[ -d "$OUT/.gemini/agents" ]]; then
    mv "$OUT/.gemini/agents" "$OUT/agents"; rmdir "$OUT/.gemini" 2>/dev/null || true
  fi
fi

log "build-dist[$TARGET]: $count files, $links symlinks -> $OUT"
[[ "$links" -eq 0 ]] || { echo "build-dist: symlinks in the output" >&2; exit 1; }
