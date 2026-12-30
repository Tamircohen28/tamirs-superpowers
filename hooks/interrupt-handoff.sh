#!/usr/bin/env bash
# interrupt-handoff.sh — Interrupt hook, Claude Code 2.1.335+ (ADVISORY, never blocks).
#
# WHY THIS EXISTS
#   rate-limit-handoff.sh leaves a handoff note when a rate limit ends a turn: the
#   one moment /switch-dev handoff is needed and cannot be asked for. A turn the
#   SYSTEM stops mid-objective is the same moment by another road: nobody at the
#   keyboard chose to stop, the orchestration is half done, and the next session
#   has to find out from the files what was in flight. This hook leaves the same
#   note for that case, and only that case.
#
# THE INPUT (InterruptHookInput, @anthropic-ai/claude-agent-sdk 0.3.337 sdk.d.ts,
# which pins claudeCodeVersion 2.1.337; the hooks reference does not list the event yet)
#   source  "user"    a person, or a client request that does not say who sent it
#           "session" another session's Claude
#           "system"  a PermissionRequest hook, a plugin, a permission check, or an
#                     app or service that says it acted by itself
#   reason  "stop" | "permission_denied" | "rewind" | "other"
#   via     "terminal" | "client" (optional)
#   plus the common fields, prompt_id among them. It fires once when an interrupt
#   ends the main conversation's turn, and the host IGNORES its output.
#
# WHEN IT ACTS — both, or nothing
#   - source is "system". A person who pressed Esc knows the turn stopped and is
#     at the keyboard; another session that stopped this one is coordinating on
#     purpose. Neither is a handoff situation, and a note there is noise.
#   - an orchestration objective is active (lib/objective-common.sh's
#     active_objective_id: SUPERPOWERS_OBJECTIVE_ID, or an objective.json with
#     status "active"). Without one there is no resumable unit to name.
#
# WHAT IT LEAVES
#   The handoff record, .dev-files/handoffs/interrupt-<ts>.json (kind
#   "interrupt-handoff"), through lib/handoff-note.sh: the same shape, message and
#   dedupe rate-limit-handoff.sh uses, named for this event, with trigger
#   {event: "Interrupt", source, reason, via}. It lands in the
#   MAIN checkout's .dev-files/ (where the objective state lives) even when the
#   turn ran in a worker worktree, and only when that workspace already exists.
#   If StopFailure already wrote a record for this turn, none is written.
#   Stdout carries the same sentence as systemMessage for parity with the
#   StopFailure note, but the host ignores Interrupt output today: the record is
#   the note.
#
# OLDER HOSTS AND OTHER PLATFORMS
#   Claude Code 2.1.287-2.1.334 drops an unknown hooks.json event with a note
#   ("hooks.Interrupt: unknown hook event; entry ignored at runtime", measured with
#   `claude plugin validate` on 2.1.287) and loads every other hook, so the entry
#   needs no gate. The Codex CLI has its own Interrupt event with no source field;
#   scripts/build-codex-hooks.sh leaves this entry out of the Codex bundle. The
#   event check below is a second line: any payload that is not a Claude Interrupt
#   from the system does nothing.
#
# CONTRACT
#   Never blocks. Always exits 0. One JSON object on stdout.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/hook-output.sh
source "${SCRIPT_DIR}/lib/hook-output.sh"
# shellcheck source=lib/objective-common.sh
source "${SCRIPT_DIR}/lib/objective-common.sh"
# shellcheck source=lib/handoff-note.sh
source "${SCRIPT_DIR}/lib/handoff-note.sh"

quiet() { echo '{"suppressOutput": true}'; exit 0; }

input="$(hook_read_stdin)"
field() { printf '%s' "$input" | jq -r --arg k "$1" '.[$k] // empty | strings' 2>/dev/null || true; }

event="$(field hook_event_name)"
source_="$(field source)"
reason="$(field reason)"
via="$(field via)"

[ -z "$event" ] || [ "$event" = "Interrupt" ] || quiet
[ "$source_" = "system" ] || quiet

cwd="$(field cwd)"
[ -n "$cwd" ] || cwd="$PWD"

objective="$(active_objective_id "$cwd" 2>/dev/null)" || quiet
[ -n "$objective" ] || quiet

# The main checkout: objective state, and so .dev-files/, lives there even when
# this turn ran in a linked worker worktree.
repo_root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$cwd")"
common_dir="$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)"
if [ -n "$common_dir" ] && [ -d "$(dirname "$common_dir")" ]; then
  repo_root="$(dirname "$common_dir")"
fi

handoff_tree_state "$cwd"
lead="The system interrupted this turn"
[ -n "$reason" ] && lead="${lead} (${reason})"
msg="$(handoff_message "$lead" "$HANDOFF_UNCOMMITTED" "$objective" "$HANDOFF_BRANCH")"

write_note() {
  local key trigger
  key="$(handoff_dedupe_key "$input")"
  handoff_already_noted "$key" && return 0
  trigger="$(jq -cn --arg source "$source_" --arg reason "$reason" --arg via "$via" \
    '{event: "Interrupt", source: $source}
     + (if $reason == "" then {} else {reason: $reason} end)
     + (if $via == "" then {} else {via: $via} end)')"
  handoff_write_record "$repo_root" "$input" "$cwd" "$HANDOFF_BRANCH" "$objective" \
    "$HANDOFF_UNCOMMITTED" "$msg" "$trigger" \
    && handoff_mark_noted "$key" Interrupt
}
write_note 2>/dev/null || true

jq -n --arg msg "$msg" '{systemMessage: $msg}'
