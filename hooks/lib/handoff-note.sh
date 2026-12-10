#!/usr/bin/env bash
# handoff-note.sh — the handoff note a dying turn leaves behind, shared by two hooks:
#
#   rate-limit-handoff.sh   StopFailure, matcher `rate_limit`  (a rate limit ended the turn)
#   interrupt-handoff.sh    Interrupt, source `system`, mid-objective (Claude Code 2.1.335+)
#
# Both hooks fire at the same kind of moment: the turn is over, nobody asked for it to
# end, and work may be in flight. Both leave the same two things: a sentence for the
# person (systemMessage) and a record for the next session, shape and readers in
# docs/engineering/architecture/handoff-protocol.md §5. The record is named for the event
# that wrote it: .dev-files/handoffs/rate-limit-<ts>.json (`kind: "rate-limit-handoff"`)
# for a rate limit, .dev-files/handoffs/interrupt-<ts>.json (`kind: "interrupt-handoff"`)
# for a system interrupt. The shape is otherwise identical, and the `trigger` field still
# carries the event. Readers list both names (handoff-protocol.md §5); a record written
# before 6.3.1 is always `rate-limit-`, whichever event wrote it, and `trigger.event`
# tells the two apart.
#
# DEDUPE
#   One dead turn must leave one record. If a host fires both events for the same turn,
#   whichever hook writes first drops a marker under plugin state (lib/plugin-state.sh,
#   which falls back when CLAUDE_PLUGIN_DATA is unset, as on the Codex CLI), and the
#   second sees it and writes no record. The key is session_id + prompt_id: prompt_id
#   is the host's per-turn UUID, carried by every hook input once the first prompt has
#   been sent. Without a prompt_id the key is the session alone, and a marker counts
#   only while it is younger than HANDOFF_DEDUPE_WINDOW seconds. Dedupe never touches
#   stdout: rate-limit-handoff.sh's systemMessage is emitted either way, because the
#   Interrupt hook's output is ignored by the host and the person may have seen nothing.
#
# CONTRACT
#   Every function here returns quietly on failure. Nothing here may change a calling
#   hook's stdout or exit status.

# shellcheck source=plugin-state.sh
source "$(dirname "${BASH_SOURCE[0]}")/plugin-state.sh"

HANDOFF_DEDUPE_WINDOW="${HANDOFF_DEDUPE_WINDOW:-600}"

# handoff_tree_state <cwd> — sets HANDOFF_UNCOMMITTED and HANDOFF_BRANCH.
# shellcheck disable=SC2034  # HANDOFF_BRANCH is read by the hooks that source this
handoff_tree_state() {
  local cwd="$1"
  HANDOFF_UNCOMMITTED=0
  HANDOFF_BRANCH=""
  if git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
    HANDOFF_UNCOMMITTED="$(git -C "$cwd" status --porcelain 2>/dev/null | grep -c . || true)"
    HANDOFF_BRANCH="$(git -C "$cwd" rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
  fi
  HANDOFF_UNCOMMITTED="$((HANDOFF_UNCOMMITTED + 0))"
}

# handoff_message <lead> <uncommitted> <objective> <branch>
# Prints the sentence the person reads. <lead> names what ended the turn.
handoff_message() {
  local lead="$1" uncommitted="$2" objective="$3" branch="$4" detail=""
  [ "$uncommitted" -gt 0 ] && detail="${uncommitted} uncommitted file(s)"
  if [ -n "$objective" ]; then
    [ -n "$detail" ] && detail="${detail}, "
    detail="${detail}open objective '${objective}'"
  fi
  [ -n "$branch" ] && detail="${detail} on ${branch}"
  printf '%s' "${lead} — ${detail}. /switch-dev handoff writes the objective, task and handoff state to disk so this work resumes on Cursor, Codex, Gemini CLI or OpenCode without re-deriving context. Run it before the window closes; it does not need a model turn to be useful later."
}

# handoff_dedupe_key <hook-input-json> — prints the marker name, or nothing when the
# input carries no session_id (then there is nothing to correlate, and no dedupe).
handoff_dedupe_key() {
  local session prompt
  session="$(printf '%s' "$1" | jq -r '.session_id // empty' 2>/dev/null || true)"
  prompt="$(printf '%s' "$1" | jq -r '.prompt_id // empty' 2>/dev/null || true)"
  [ -n "$session" ] || return 0
  session="$(printf '%s' "$session" | tr -c 'A-Za-z0-9._-' '_')"
  if [ -n "$prompt" ]; then
    prompt="$(printf '%s' "$prompt" | tr -c 'A-Za-z0-9._-' '_')"
    printf '%s' "${session}--${prompt}"
  else
    printf '%s' "${session}--noprompt"
  fi
}

_handoff_marker_dir() { plugin_state_dir handoff-notes; }

# handoff_already_noted <key> — 0 when a record was already written for this turn.
handoff_already_noted() {
  local key="$1" f now mtime
  [ -n "$key" ] || return 1
  f="$(_handoff_marker_dir)/${key}"
  [ -f "$f" ] || return 1
  case "$key" in
    *--noprompt)
      now="$(date +%s)"
      # GNU first: GNU `stat -f` reads a file system and would print it before failing.
      mtime="$(stat -c %Y "$f" 2>/dev/null || stat -f %m "$f" 2>/dev/null || echo 0)"
      [ $((now - mtime)) -lt "$HANDOFF_DEDUPE_WINDOW" ] || return 1 ;;
  esac
  return 0
}

# handoff_mark_noted <key> <trigger-event> — drops the marker and prunes markers older
# than a day, so the directory stays a handful of files.
handoff_mark_noted() {
  local key="$1" event="$2" dir
  [ -n "$key" ] || return 0
  dir="$(_handoff_marker_dir)"
  [ -d "$dir" ] || return 0
  printf '%s\n' "$event" > "${dir}/${key}" 2>/dev/null || true
  find "$dir" -type f -mtime +1 -delete 2>/dev/null || true
}

# handoff_write_record <repo_root> <hook-input-json> <cwd> <branch> <objective>
#                      <uncommitted> <message> <trigger-json>
# Writes .dev-files/handoffs/<name>-<ts>.json when <repo_root>/.dev-files exists, where
# <name> is `interrupt` when <trigger-json>'s event is Interrupt and `rate-limit` otherwise.
# Never creates the workspace: a repository that never opted in gets the message only.
# Returns 0 only when a record is on disk, so the caller marks the turn noted only then.
#
# The messaging socket. Claude Code exports CLAUDE_CODE_MESSAGING_SOCKET and
# CLAUDE_CODE_MESSAGING_TOKEN to hooks so "a script or hook can post into a session".
# What the docs specify (cross-session-messaging, env-vars; read 2026-10-17): a Unix
# domain socket, an optional first line {"type":"auth","token":"<token>"} (required on
# native Windows), a complete line within 30 seconds, and own-child verification by
# process evidence or that token. What they do not specify: the JSON shape of the
# message line itself. A guessed line is either dropped or delivered as noise, so
# nothing is written to the socket. The record names the socket path (not a secret) so
# a reader that knows the protocol can post; the token is never written anywhere. When
# the line format is published, posting belongs here, after the record is on disk, and
# the record's `messaging.posted` flips to true.
handoff_write_record() {
  local repo_root="$1" input="$2" cwd="$3" branch="$4" objective="$5" uncommitted="$6"
  local msg="$7" trigger="$8"
  local ws="${repo_root}/.dev-files" dir f ts session_id resume socket reason name kind
  [ -d "$ws" ] || return 1
  dir="${ws}/handoffs"
  mkdir -p "$dir" 2>/dev/null || return 1
  printf '%s' "$trigger" | jq -e 'type == "object"' >/dev/null 2>&1 || trigger='{}'
  name="rate-limit"; kind="rate-limit-handoff"
  if [ "$(printf '%s' "$trigger" | jq -r '.event // empty' 2>/dev/null)" = "Interrupt" ]; then
    name="interrupt"; kind="interrupt-handoff"
  fi
  ts="$(date -u +%Y%m%dT%H%M%SZ)"
  f="${dir}/${name}-${ts}.json"
  # Second record in the same second: a suffix that still sorts after the first.
  [ -e "$f" ] && f="${dir}/${name}-${ts}_$$.json"
  session_id="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null || true)"
  if [ -n "$objective" ]; then
    resume="/switch-dev handoff objective=${objective}"
  else
    resume="/switch-dev handoff"
  fi
  socket="${CLAUDE_CODE_MESSAGING_SOCKET:-}"
  if [ -n "$socket" ] && [ -n "${CLAUDE_CODE_MESSAGING_TOKEN:-}" ]; then
    if [ -S "$socket" ]; then
      reason="messaging socket exported, but the message line format is undocumented; nothing was posted"
    else
      reason="messaging socket path exported, but no socket exists at it; nothing was posted"
    fi
  else
    reason="no messaging socket exported to this hook"
  fi
  jq -n \
    --arg kind "$kind" \
    --arg written_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    --arg session_id "$session_id" \
    --arg cwd "$cwd" \
    --arg branch "$branch" \
    --arg objective "$objective" \
    --argjson uncommitted "$((uncommitted + 0))" \
    --arg resume "$resume" \
    --arg message "$msg" \
    --arg socket "$socket" \
    --arg reason "$reason" \
    --argjson trigger "$trigger" \
    '{
      kind: $kind,
      schema_version: 1,
      written_at: $written_at,
      session_id: (if $session_id == "" then null else $session_id end),
      cwd: $cwd,
      branch: (if $branch == "" then null else $branch end),
      objective: (if $objective == "" then null else $objective end),
      uncommitted: $uncommitted,
      resume: $resume,
      message: $message,
      trigger: $trigger,
      messaging: {
        socket: (if $socket == "" then null else $socket end),
        posted: false,
        reason: $reason
      }
    }' > "${f}.tmp" && mv "${f}.tmp" "$f"
}
