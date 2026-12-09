#!/usr/bin/env bash
# rate-limit-handoff.sh — StopFailure hook, matcher `rate_limit` (ADVISORY, never blocks).
#
# WHY THIS EXISTS
#   switch-dev is the skill that writes objective/task/handoff state so work can
#   resume on another platform. It is precisely what you want when a session dies
#   on a rate limit — and it was invoked zero times across 953 sessions. The
#   reason was never that nobody needed it: it is that the moment you need it is
#   the moment you cannot ask for it. The turn has already ended. There is no
#   next model turn to inject context into, and the user is looking at an error,
#   not a prompt they can type a slash command into.
#
#   `StopFailure` with `"matcher": "rate_limit"` is the one signal that fires at
#   exactly that moment. The matcher is a documented error-type value alongside
#   `overloaded`, `authentication_failed`, `billing_error`, `server_error` and
#   others, so this fires on rate-limit exhaustion specifically and stays silent
#   for every other API failure — an auth error is not a handoff situation.
#
# WHY systemMessage AND NOT additionalContext
#   Same reasoning as handoff-reminder.sh: `additionalContext` is a model-visible
#   channel, and on a failed turn there is no model turn left to read it. The
#   person who needs this message is the user. `systemMessage` is what renders in
#   their UI. Getting this backwards would make the hook fire correctly and be
#   seen by nobody — the exact anti-pattern the CHANGELOG records for
#   plugin-version-watch.sh, in the opposite direction.
#
# CONTRACT
#   - Never blocks. Always exits 0. Silent when it has nothing useful to add.
#   - Names the resumable work when it can find it, because "run /switch-dev" is
#     advice and "run /switch-dev handoff #182, you have 3 uncommitted files" is
#     a decision.
#   - Also drops the same facts as data, for the next session rather than the
#     user: .dev-files/handoffs/rate-limit-<ts>.json, shape and readers in
#     docs/engineering/architecture/handoff-protocol.md. Only when a .dev-files/
#     workspace already exists, and never on stdout — see the block at the end.
#   - Shares the note with interrupt-handoff.sh through lib/handoff-note.sh, and
#     writes no second record when that hook already wrote one for this turn.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/hook-output.sh
source "${SCRIPT_DIR}/lib/hook-output.sh"
# shellcheck source=lib/handoff-note.sh
source "${SCRIPT_DIR}/lib/handoff-note.sh"

input="$(hook_read_stdin)"
cwd="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null || true)"
[ -n "$cwd" ] || cwd="$PWD"

# Is there anything worth handing off? A rate limit that interrupts a read-only
# session costs nothing, and a reminder there is just noise at a bad moment.
handoff_tree_state "$cwd"
uncommitted="$HANDOFF_UNCOMMITTED"
branch="$HANDOFF_BRANCH"

repo_root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$cwd")"
open_objective=""
if [ -d "${repo_root}/.dev-files/objectives" ]; then
  open_objective="$(
    find "${repo_root}/.dev-files/objectives" -mindepth 1 -maxdepth 1 -type d -print 2>/dev/null \
      | head -1 | xargs -I{} basename {} 2>/dev/null || true
  )"
fi

# Nothing in flight: stay quiet rather than train the user to ignore this hook.
if [ "$uncommitted" -eq 0 ] && [ -z "$open_objective" ]; then
  echo '{"suppressOutput": true}'
  exit 0
fi

msg="$(handoff_message "Rate limit ended this turn" "$uncommitted" "$open_objective" "$branch")"

# ---------------------------------------------------------------------------
# THE STRUCTURED RECORD (docs/engineering/architecture/handoff-protocol.md)
#
#   The systemMessage above reaches the user and nobody else. The next session,
#   a sibling session, an orchestrator, or diagnose-objective needs the same
#   facts as data, so the hook also drops a rate-limit handoff record at
#   .dev-files/handoffs/rate-limit-<ts>.json — but only when the repository
#   already keeps a .dev-files/ workspace. Creating one in a repository that
#   never opted in, at the exact moment a session dies, is a side effect nobody
#   asked for; a repository without the workspace gets the message only. Why no
#   message is posted to the messaging socket: lib/handoff-note.sh.
#
#   Nothing in this block may change the stdout above or the exit status: every
#   failure path returns quietly and the systemMessage is emitted regardless,
#   including when interrupt-handoff.sh already wrote this turn's record.
# ---------------------------------------------------------------------------
write_handoff_record() {
  local key error trigger
  key="$(handoff_dedupe_key "$input")"
  handoff_already_noted "$key" && return 0
  error="$(printf '%s' "$input" | jq -r '.error // empty' 2>/dev/null || true)"
  trigger="$(jq -cn --arg error "${error:-rate_limit}" '{event: "StopFailure", error: $error}')"
  handoff_write_record "$repo_root" "$input" "$cwd" "$branch" "$open_objective" "$uncommitted" "$msg" "$trigger" \
    && handoff_mark_noted "$key" StopFailure
}
write_handoff_record 2>/dev/null || true

jq -n --arg msg "$msg" '{systemMessage: $msg}'
