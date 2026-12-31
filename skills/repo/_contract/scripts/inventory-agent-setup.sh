#!/usr/bin/env bash
# inventory-agent-setup.sh — JSON snapshot of multi-agent file layout in a repo.
#
# Usage:
#   inventory-agent-setup.sh <repo-root>
#   inventory-agent-setup.sh -h | --help
#
# Exit 0 always; output is JSON on stdout.
set -euo pipefail

usage() { sed -n '2,9p' "$0" | sed 's/^# \?//'; exit "${1:-0}"; }
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then usage 0; fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${1:-.}"
ROOT="$(cd "$ROOT" 2>/dev/null && pwd || { echo "{\"error\":\"not a directory: $1\"}"; exit 0; })"

# --- helpers ---
file_bytes() {
  if [[ -f "$1" ]]; then wc -c <"$1" | tr -d ' '; else echo 0; fi
}

file_exists() { [[ -f "$1" ]] && echo true || echo false; }

imports_agents() {
  local f="$1"
  [[ -f "$f" ]] || { echo false; return; }
  if grep -qE '@AGENTS\.md|AGENTS\.md' "$f" 2>/dev/null; then echo true; else echo false; fi
}

count_skills() {
  local n=0
  if [[ -d "$1" ]]; then
    n=$(find "$1" -name 'SKILL.md' 2>/dev/null | wc -l | tr -d ' ')
  fi
  echo "$n"
}

# --- repo type ---
repo_type="app"
if [[ -d "$ROOT/canonical/rules" ]]; then
  repo_type="agent-kit"
elif [[ -f "$ROOT/.claude-plugin/plugin.json" ]]; then
  if [[ -f "$ROOT/package.json" || -f "$ROOT/pyproject.toml" || -f "$ROOT/Cargo.toml" || -f "$ROOT/go.mod" ]]; then
    repo_type="hybrid"
  else
    repo_type="claude-plugin"
  fi
elif [[ -f "$ROOT/.claude-plugin/marketplace.json" ]]; then
  # A catalog of plugins, not a plugin: its skills live inside the plugins it lists, so
  # neither the app skill bridge (E1/L4) nor the plugin-manifest parity (E2) applies. A
  # product that also ships plugins has the same file and stays an app; the profile
  # detector decides which one this is, so that the two answers cannot differ.
  if [[ "$(bash "$SCRIPT_DIR/detect-contract-profile.sh" "$ROOT")" == "marketplace-gold" ]]; then
    repo_type="marketplace"
  fi
elif [[ -d "$ROOT/skills" ]] && [[ "$(count_skills "$ROOT/skills")" -gt 0 ]]; then
  if [[ -f "$ROOT/hooks/hooks.json" || -d "$ROOT/.claude-plugin" ]]; then
    repo_type="claude-plugin"
  fi
fi

# --- AGENTS.md ---
agents_exists=$(file_exists "$ROOT/AGENTS.md")
agents_bytes=0
if [[ "$agents_exists" == true ]]; then
  agents_bytes=$(file_bytes "$ROOT/AGENTS.md")
fi
agents_over_limit=false
if (( agents_bytes > 32768 )); then agents_over_limit=true; fi

# --- CLAUDE.md ---
claude_exists=$(file_exists "$ROOT/CLAUDE.md")
claude_imports=$(imports_agents "$ROOT/CLAUDE.md")

# --- Cursor rules ---
cursor_rules_dir="$ROOT/.cursor/rules"
cursor_count=0
cursor_always=0
cursor_non_mdc=0
if [[ -d "$cursor_rules_dir" ]]; then
  cursor_count=$(find "$cursor_rules_dir" -maxdepth 1 -name '*.mdc' 2>/dev/null | wc -l | tr -d ' ')
  cursor_non_mdc=$(find "$cursor_rules_dir" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
  while IFS= read -r f; do
    if grep -qE '^alwaysApply:\s*true' "$f" 2>/dev/null; then
      cursor_always=$((cursor_always + 1))
    fi
  done < <(find "$cursor_rules_dir" -maxdepth 1 -name '*.mdc' 2>/dev/null)
fi
cursor_legacy_rules=$(file_exists "$ROOT/.cursorrules")

# --- Skills paths ---
agents_skills_dir=false
agents_skill_count=0
if [[ -d "$ROOT/.agents/skills" ]]; then
  agents_skills_dir=true
  agents_skill_count=$(count_skills "$ROOT/.agents/skills")
fi
plugin_skills=false
plugin_skill_count=0
if [[ -d "$ROOT/skills" ]]; then
  plugin_skills=true
  plugin_skill_count=$(count_skills "$ROOT/skills")
fi
claude_project_skills=false
claude_project_skill_count=0
if [[ -d "$ROOT/.claude/skills" ]]; then
  claude_project_skills=true
  claude_project_skill_count=$(count_skills "$ROOT/.claude/skills")
fi

# --- Plugin manifests ---
claude_plugin_manifest=$(file_exists "$ROOT/.claude-plugin/plugin.json")
cursor_plugin_manifest=$(file_exists "$ROOT/.cursor-plugin/plugin.json")
codex_plugin_manifest=$(file_exists "$ROOT/.codex-plugin/plugin.json")

# --- docs/agent-guidelines ---
agent_guidelines_dir=false
agent_guidelines_count=0
if [[ -d "$ROOT/docs/agent-guidelines" ]]; then
  agent_guidelines_dir=true
  agent_guidelines_count=$(find "$ROOT/docs/agent-guidelines" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
fi

# --- drift script ---
drift_script=false
for candidate in \
  "$ROOT/scripts/check-agent-drift.sh" \
  "$ROOT/scripts/check-no-agent-drift.mjs" \
  "$ROOT/scripts/verify-agent-rules.sh"; do
  if [[ -f "$candidate" ]]; then drift_script=true; break; fi
done

# --- CI / agent:check ---
has_agent_check=false
if [[ -f "$ROOT/Makefile" ]] && grep -qE 'agent\\:check|agent:check|agent-polish-gate|agent:rules|validate-skill-frontmatter' "$ROOT/Makefile" 2>/dev/null; then
  has_agent_check=true
fi
if [[ -f "$ROOT/package.json" ]] && grep -qE '"agent:check"|"agent:rules"' "$ROOT/package.json" 2>/dev/null; then
  has_agent_check=true
fi
has_ci=false
if [[ -d "$ROOT/.github/workflows" ]] && grep -q . < <(find "$ROOT/.github/workflows" -name '*.yml' -print -quit); then
  has_ci=true
fi

# --- git ---
is_git_repo=false
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  is_git_repo=true
fi

# --- skill bridge ---
skill_dir_names() {
  local base="$1"
  [[ -d "$base" ]] || return 0
  find "$base" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; 2>/dev/null | sort | tr '\n' '|'
}

bridge_ok=true
bridge_documented=false
if [[ -f "$ROOT/AGENTS.md" ]] && grep -qE '\.agents/skills|skill bridge|skills bridge' "$ROOT/AGENTS.md" 2>/dev/null; then
  bridge_documented=true
fi
if [[ -f "$ROOT/docs/agent-guidelines/platform-equivalence.md" ]]; then
  bridge_documented=true
fi
if [[ "$agents_skills_dir" == true && "$claude_project_skills" == true ]]; then
  a_names=$(skill_dir_names "$ROOT/.agents/skills")
  c_names=$(skill_dir_names "$ROOT/.claude/skills")
  [[ "$a_names" == "$c_names" ]] || bridge_ok=false
elif [[ "$agents_skills_dir" != true && "$claude_project_skills" == true && "$bridge_documented" != true ]]; then
  bridge_ok=false
fi

# --- manifest skills paths ---
manifest_skills_match=true
if [[ "$claude_plugin_manifest" == true && "$cursor_plugin_manifest" == true && "$codex_plugin_manifest" == true ]] \
  && command -v jq >/dev/null 2>&1; then
  c_skills=$(jq -c '.skills // [] | if type == "string" then [.] else . end | map(tostring) | sort' "$ROOT/.claude-plugin/plugin.json" 2>/dev/null || echo "[]")
  u_skills=$(jq -c '.skills // [] | if type == "string" then [.] else . end | map(tostring) | sort' "$ROOT/.cursor-plugin/plugin.json" 2>/dev/null || echo "[]")
  x_skills=$(jq -c '.skills // [] | if type == "string" then [.] else . end | map(tostring) | sort' "$ROOT/.codex-plugin/plugin.json" 2>/dev/null || echo "[]")
  [[ "$c_skills" == "$u_skills" && "$c_skills" == "$x_skills" ]] || manifest_skills_match=false
fi

# --- MCP ---
mcp_stub=false
mcp_refs_match=true
mcp_documented=false
[[ -f "$ROOT/.mcp.json" ]] && mcp_stub=true
if [[ "$mcp_stub" == true ]]; then
  for m in .claude-plugin/plugin.json .cursor-plugin/plugin.json .codex-plugin/plugin.json; do
    [[ -f "$ROOT/$m" ]] || continue
    ref=$(jq -r '.mcpServers // empty' "$ROOT/$m" 2>/dev/null || true)
    [[ -n "$ref" ]] || mcp_refs_match=false
  done
fi
for f in "$ROOT/README.md" "$ROOT/AGENTS.md"; do
  [[ -f "$f" ]] && grep -qiE '\bmcp\b' "$f" 2>/dev/null && mcp_documented=true && break
done

# --- hooks ---
hooks_claude=false
hooks_codex=false
hooks_cursor_doc=false
[[ -f "$ROOT/hooks/hooks.json" ]] && hooks_claude=true
if [[ -f "$ROOT/.codex-plugin/plugin.json" ]]; then
  h=$(jq -r '.hooks // empty' "$ROOT/.codex-plugin/plugin.json" 2>/dev/null || true)
  [[ -n "$h" ]] && hooks_codex=true
fi
if [[ -f "$ROOT/docs/agent-guidelines/platform-equivalence.md" ]] \
  && grep -qiE 'cursor|hook' "$ROOT/docs/agent-guidelines/platform-equivalence.md" 2>/dev/null; then
  hooks_cursor_doc=true
fi

# --- codex config ---
codex_config=false
[[ -f "$ROOT/.codex/config.toml" ]] && codex_config=true

# --- platform equivalence doc ---
platform_equiv_doc=false
[[ -f "$ROOT/docs/agent-guidelines/platform-equivalence.md" ]] && platform_equiv_doc=true

# --- platform targets ---
pt_multi=false
pt_file=false
pt_md=false
pt_badges_match=true
pt_stale=false
pt_review_stale=false
ai_platform_count=0
[[ -f "$ROOT/AGENTS.md" ]] && ai_platform_count=$((ai_platform_count + 1))
[[ -f "$ROOT/CLAUDE.md" ]] && ai_platform_count=$((ai_platform_count + 1))
[[ -d "$cursor_rules_dir" && "$cursor_count" -gt 0 ]] && ai_platform_count=$((ai_platform_count + 1))
(( ai_platform_count >= 2 )) && pt_multi=true

# The capability registry is the single source of truth for what each target can do.
# Its absence in a multi-platform repo means every capability claim in the docs is
# unbacked; its disagreement with platform-targets.json means there are two.
cap_registry=false
cap_registry_agrees=true
[[ -f "$ROOT/core/capabilities/platforms.json" ]] && cap_registry=true

PT_JSON="$ROOT/docs/engineering/build-and-release/platform-targets.json"
PT_MD="$ROOT/docs/engineering/build-and-release/platform-targets.md"
[[ -f "$PT_JSON" ]] && pt_file=true
[[ -f "$PT_MD" ]] && pt_md=true

if [[ "$pt_file" == true && -f "$ROOT/README.md" ]] && command -v jq >/dev/null 2>&1; then
  # Enforce the JSON's own supported_targets; fall back to the legacy three so
  # schema_version 1 files keep behaving exactly as before.
  pt_keys=$(jq -r '(.supported_targets // ["claude_code","cursor","codex"]) | join(" ")' "$PT_JSON" 2>/dev/null || echo "claude_code cursor codex")
  # shellcheck disable=SC2086
  for key in $pt_keys; do
    validated=$(jq -r ".targets.$key.validated_against // empty" "$PT_JSON" 2>/dev/null || true)
    [[ -n "$validated" && "$validated" != "unknown" ]] || continue
    case "$key" in
      claude_code) prefix="Claude%20Code" ;;
      cursor) prefix="Cursor" ;;
      codex) prefix="Codex" ;;
      opencode) prefix="OpenCode" ;;
      gemini_cli) prefix="Gemini%20CLI" ;;
      *) continue ;;
    esac
    grep -qF "${prefix}-${validated}" "$ROOT/README.md" 2>/dev/null || pt_badges_match=false
  done
  # shellcheck disable=SC2086
  # Staleness is "nobody has read what shipped", not "no live run on the newest build".
  # `validated_against` is a live maintainer-machine run and lags on purpose; `reviewed_through`
  # is the newest release whose notes were actually read for adapter impact, and that is the gap
  # a contributor can close from a keyboard. Falls back to validated_against when a repo has not
  # adopted reviewed_through, so consumer repos and the gold fixtures score exactly as before.
  # The validated_against lag stays bounded by last_reviewed and V1-05's 90-day budget.
  for key in $pt_keys; do
    v=$(jq -r ".targets.$key.reviewed_through // .targets.$key.validated_against // empty" "$PT_JSON" 2>/dev/null || true)
    l=$(jq -r ".targets.$key.latest_known // empty" "$PT_JSON" 2>/dev/null || true)
    [[ "$v" == "unknown" || "$l" == "unknown" ]] && continue
    if [[ -n "$v" && -n "$l" && "$v" != "$l" ]]; then pt_stale=true; fi
  done
  if [[ "$cap_registry" == true ]]; then
    # platform-targets.json supported_targets is keyed by SURFACE (claude_code, cursor,
    # ...), which the registry nests one level below its platform. Compare like with like:
    # unwrap the surfaces, drop the ones nobody has verified (they are not shipped targets),
    # and keep excluding runtime surfaces of another adapter. `{"": .value}` is the
    # schema_version 1 shape, where the platform entry *was* the surface.
    reg_ids=$(jq -r '
      [ .platforms | to_entries[]
        | .key as $p
        | (.value.surfaces // {"": .value}) | to_entries[]
        | select((.value.support // "supported") == "supported")
        | select(.value.runtime_surface_of == null)
        | (if .key == "" then $p else .key end) ] | .[]' \
      "$ROOT/core/capabilities/platforms.json" 2>/dev/null | sort | tr '\n' ' ')
    tgt_ids=$(jq -r '(.supported_targets // []) | .[]' "$PT_JSON" 2>/dev/null | sort | tr '\n' ' ')
    [[ "$reg_ids" == "$tgt_ids" ]] || cap_registry_agrees=false
  fi

  last_rev=$(jq -r '.last_reviewed // empty' "$PT_JSON" 2>/dev/null || true)
  if [[ -n "$last_rev" ]]; then
    if date -v-90d +%Y-%m-%d >/dev/null 2>&1; then
      cutoff=$(date -v-90d +%Y-%m-%d)
    else
      cutoff=$(date -d '90 days ago' +%Y-%m-%d 2>/dev/null || echo "")
    fi
    [[ -n "$cutoff" && "$last_rev" < "$cutoff" ]] && pt_review_stale=true
  fi
fi

jq -nc \
  --arg root "$ROOT" \
  --arg repo_type "$repo_type" \
  --argjson agents_exists "$agents_exists" \
  --argjson agents_bytes "$agents_bytes" \
  --argjson agents_over_limit "$agents_over_limit" \
  --argjson claude_exists "$claude_exists" \
  --argjson claude_imports "$claude_imports" \
  --argjson cursor_count "$cursor_count" \
  --argjson cursor_always "$cursor_always" \
  --argjson cursor_non_mdc "$cursor_non_mdc" \
  --argjson cursor_legacy_rules "$cursor_legacy_rules" \
  --argjson agents_skills_dir "$agents_skills_dir" \
  --argjson agents_skill_count "$agents_skill_count" \
  --argjson plugin_skills "$plugin_skills" \
  --argjson plugin_skill_count "$plugin_skill_count" \
  --argjson claude_project_skills "$claude_project_skills" \
  --argjson claude_project_skill_count "$claude_project_skill_count" \
  --argjson claude_plugin_manifest "$claude_plugin_manifest" \
  --argjson cursor_plugin_manifest "$cursor_plugin_manifest" \
  --argjson codex_plugin_manifest "$codex_plugin_manifest" \
  --argjson agent_guidelines_dir "$agent_guidelines_dir" \
  --argjson agent_guidelines_count "$agent_guidelines_count" \
  --argjson drift_script "$drift_script" \
  --argjson has_agent_check "$has_agent_check" \
  --argjson has_ci "$has_ci" \
  --argjson is_git_repo "$is_git_repo" \
  --argjson bridge_ok "$bridge_ok" \
  --argjson bridge_documented "$bridge_documented" \
  --argjson manifest_skills_match "$manifest_skills_match" \
  --argjson mcp_stub "$mcp_stub" \
  --argjson mcp_refs_match "$mcp_refs_match" \
  --argjson mcp_documented "$mcp_documented" \
  --argjson hooks_claude "$hooks_claude" \
  --argjson hooks_codex "$hooks_codex" \
  --argjson hooks_cursor_doc "$hooks_cursor_doc" \
  --argjson codex_config "$codex_config" \
  --argjson platform_equiv_doc "$platform_equiv_doc" \
  --argjson cap_registry "$cap_registry" \
  --argjson cap_registry_agrees "$cap_registry_agrees" \
  --argjson pt_multi "$pt_multi" \
  --argjson pt_file "$pt_file" \
  --argjson pt_md "$pt_md" \
  --argjson pt_badges_match "$pt_badges_match" \
  --argjson pt_stale "$pt_stale" \
  --argjson pt_review_stale "$pt_review_stale" \
  '{
    root: $root,
    repo_type: $repo_type,
    agents_md: { exists: $agents_exists, bytes: $agents_bytes, over_codex_limit: $agents_over_limit },
    claude_md: { exists: $claude_exists, imports_agents: $claude_imports },
    cursor_rules: {
      count: $cursor_count,
      always_apply_count: $cursor_always,
      non_mdc_count: $cursor_non_mdc,
      legacy_cursorrules: $cursor_legacy_rules
    },
    skills: {
      agents_dir: $agents_skills_dir,
      agents_skill_count: $agents_skill_count,
      plugin_skills_dir: $plugin_skills,
      plugin_skill_count: $plugin_skill_count,
      claude_project_skills: $claude_project_skills,
      claude_project_skill_count: $claude_project_skill_count,
      bridge_ok: $bridge_ok,
      bridge_documented: $bridge_documented
    },
    manifests: {
      claude_plugin: $claude_plugin_manifest,
      cursor_plugin: $cursor_plugin_manifest,
      codex_plugin: $codex_plugin_manifest,
      skills_paths_match: $manifest_skills_match
    },
    mcp: { stub_exists: $mcp_stub, manifest_refs_match: $mcp_refs_match, documented: $mcp_documented },
    hooks: { claude_exists: $hooks_claude, codex_declared: $hooks_codex, cursor_substitute_doc: $hooks_cursor_doc },
    codex: { config_exists: $codex_config },
    docs: {
      agent_guidelines_dir: $agent_guidelines_dir,
      markdown_count: $agent_guidelines_count,
      platform_equivalence: $platform_equiv_doc
    },
    capability_registry: {
      exists: $cap_registry,
      agrees_with_platform_targets: $cap_registry_agrees
    },
    platform_targets: {
      multi_platform: $pt_multi,
      file_exists: $pt_file,
      md_exists: $pt_md,
      readme_badges_match: $pt_badges_match,
      stale: $pt_stale,
      review_stale: $pt_review_stale
    },
    enforcement: { drift_script: $drift_script, has_agent_check: $has_agent_check, has_ci: $has_ci },
    git: { is_repo: $is_git_repo }
  }'
