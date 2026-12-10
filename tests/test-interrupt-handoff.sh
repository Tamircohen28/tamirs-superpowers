#!/usr/bin/env bash
# Tests for hooks/interrupt-handoff.sh (Interrupt, Claude Code 2.1.335+) and the
# dedupe it shares with hooks/rate-limit-handoff.sh through hooks/lib/handoff-note.sh.
#
# WHAT THESE PIN, AND WHY EACH ONE IS A REAL FAILURE MODE
#   1. A SYSTEM interrupt mid-objective leaves the handoff record. That is the
#      whole point: nobody chose to stop, and the next session must find the work.
#   2. A PERSON's interrupt and ANOTHER SESSION's interrupt leave nothing. The
#      person is at the keyboard; the other session stopped this one on purpose.
#      A note there trains everyone to ignore the note.
#   3. A system interrupt with NO active objective leaves nothing: there is no
#      resumable unit to name.
#   4. ONE dead turn, ONE record: whichever of StopFailure and Interrupt writes
#      first, the other writes no second record for the same session + prompt_id,
#      while StopFailure still speaks to the person.
#   5. It never hangs, never exits non-zero, and always answers one JSON object.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
H="$ROOT/hooks/interrupt-handoff.sh"
RL="$ROOT/hooks/rate-limit-handoff.sh"

PASS=0
FAIL=0
FAILED_NAMES=()

[ -f "$H" ] || { echo "FATAL: hook not found at $H"; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "FATAL: jq is required"; exit 1; }

TMPROOT="$(mktemp -d)"
cleanup() { [ -n "${TMPROOT:-}" ] && rm -rf "$TMPROOT"; }
trap cleanup EXIT
export CLAUDE_PLUGIN_DATA="$TMPROOT/plugin-data"
unset SUPERPOWERS_OBJECTIVE_ID SUPERPOWERS_OBJECTIVE_STATE_DIRNAME CLAUDE_CODE_MESSAGING_SOCKET CLAUDE_CODE_MESSAGING_TOKEN

ok()  { PASS=$((PASS+1)); echo "  ok   $1"; }
bad() { FAIL=$((FAIL+1)); FAILED_NAMES+=("$1"); echo "  FAIL $1 — $2"; }

# A repo with an ACTIVE objective (objective.json status "active") and one dirty file.
mkrepo() {  # <dir> [objective-status]
  local d="$1" status="${2:-active}"
  mkdir -p "$d/.dev-files/objectives/auth-system" && git -C "$d" init -q
  git -C "$d" config user.email t@e.x && git -C "$d" config user.name t
  echo '.dev-files/' >> "$d/.git/info/exclude"   # as a real workspace is: local, not tracked
  printf '{"id":"auth-system","status":"%s"}\n' "$status" > "$d/.dev-files/objectives/auth-system/objective.json"
  echo hello > "$d/a.txt"
}
# Both handoff hooks' records: a dedupe case must see either name.
records() { find "$1/.dev-files/handoffs" \( -name 'rate-limit-*.json' -o -name 'interrupt-*.json' \) 2>/dev/null | sort; }
nrec() { records "$1" | grep -c . || true; }
reset() { rm -rf "$1/.dev-files/handoffs" "$CLAUDE_PLUGIN_DATA/handoff-notes"; }

interrupt() {  # <cwd> <source> [prompt_id] [reason]
  jq -cn --arg cwd "$1" --arg src "$2" --arg pid "${3:-p-1}" --arg reason "${4:-other}" \
    '{session_id:"sess-7", transcript_path:"/dev/null", cwd:$cwd, hook_event_name:"Interrupt",
      prompt_id:$pid, source:$src, reason:$reason, via:"client"}' | bash "$H" 2>/dev/null
}
stopfailure() {  # <cwd> [prompt_id]
  jq -cn --arg cwd "$1" --arg pid "${2:-p-1}" \
    '{session_id:"sess-7", transcript_path:"/dev/null", cwd:$cwd, hook_event_name:"StopFailure",
      prompt_id:$pid, error:"rate_limit"}' | bash "$RL" 2>/dev/null
}

REPO="$TMPROOT/repo"; mkrepo "$REPO"

echo "--- interrupt-handoff: source=system mid-objective => record ---"
reset "$REPO"
out="$(interrupt "$REPO" system p-1 permission_denied)"; rc=$?
[ "$rc" -eq 0 ] && ok "exits 0" || bad "exits 0" "rc=$rc"
printf '%s' "$out" | jq -e 'type == "object"' >/dev/null 2>&1 && ok "stdout is one JSON object" || bad "stdout is one JSON object" "got: $out"
[ "$(nrec "$REPO")" = 1 ] && ok "writes exactly one record" || bad "writes exactly one record" "found $(nrec "$REPO")"
rec="$(records "$REPO" | tail -1)"
if [ -n "$rec" ]; then
  case "${rec##*/}" in interrupt-*.json) ok "record: named interrupt-<ts>.json, not rate-limit-" ;;
    *) bad "record: named interrupt-<ts>.json, not rate-limit-" "got ${rec##*/}" ;; esac
  jq -e '.kind == "interrupt-handoff" and .schema_version == 1' "$rec" >/dev/null 2>&1 \
    && ok "record: kind interrupt-handoff, the StopFailure note's schema version" || bad "record: kind/schema" "$(cat "$rec")"
  jq -e '.objective == "auth-system" and .resume == "/switch-dev handoff objective=auth-system"' "$rec" >/dev/null 2>&1 \
    && ok "record: names the active objective and its resume command" || bad "record: objective/resume" "$(cat "$rec")"
  jq -e '.uncommitted == 1 and .session_id == "sess-7"' "$rec" >/dev/null 2>&1 \
    && ok "record: uncommitted count and session id" || bad "record: uncommitted/session" "$(cat "$rec")"
  jq -e '.trigger == {event:"Interrupt", source:"system", reason:"permission_denied", via:"client"}' "$rec" >/dev/null 2>&1 \
    && ok "record: trigger says Interrupt from the system, with reason and via" || bad "record: trigger" "$(jq -c .trigger "$rec")"
  jq -e '.message | test("system interrupted this turn") and test("switch-dev")' "$rec" >/dev/null 2>&1 \
    && ok "record: message names the interrupt and /switch-dev" || bad "record: message" "$(jq -r .message "$rec")"
  [ "$(jq -r .message "$rec")" = "$(printf '%s' "$out" | jq -r '.systemMessage // empty')" ] \
    && ok "stdout systemMessage equals the record's message" || bad "stdout systemMessage equals the record's message" "differs: $out"
fi

echo "--- interrupt-handoff: source=user => nothing ---"
reset "$REPO"
out="$(interrupt "$REPO" user)"; rc=$?
[ "$rc" -eq 0 ] && printf '%s' "$out" | jq -e '.suppressOutput == true' >/dev/null 2>&1 \
  && ok "a person's interrupt answers suppressOutput" || bad "a person's interrupt answers suppressOutput" "rc=$rc out=$out"
[ "$(nrec "$REPO")" = 0 ] && ok "a person's interrupt writes no record" || bad "a person's interrupt writes no record" "found $(nrec "$REPO")"

echo "--- interrupt-handoff: source=session => nothing ---"
reset "$REPO"
out="$(interrupt "$REPO" session)"; rc=$?
[ "$rc" -eq 0 ] && printf '%s' "$out" | jq -e '.suppressOutput == true' >/dev/null 2>&1 \
  && ok "another session's interrupt answers suppressOutput" || bad "another session's interrupt answers suppressOutput" "rc=$rc out=$out"
[ "$(nrec "$REPO")" = 0 ] && ok "another session's interrupt writes no record" || bad "another session's interrupt writes no record" "found $(nrec "$REPO")"

echo "--- interrupt-handoff: no source (Codex's Interrupt shape) => nothing ---"
reset "$REPO"
out="$(jq -cn --arg cwd "$REPO" '{session_id:"s", cwd:$cwd, hook_event_name:"Interrupt", turn_id:"t", model:"m", permission_mode:"default"}' | bash "$H" 2>/dev/null)"
printf '%s' "$out" | jq -e '.suppressOutput == true' >/dev/null 2>&1 && [ "$(nrec "$REPO")" = 0 ] \
  && ok "an Interrupt with no source does nothing" || bad "an Interrupt with no source does nothing" "out=$out records=$(nrec "$REPO")"

echo "--- interrupt-handoff: no active objective => nothing ---"
NOOBJ="$TMPROOT/noobj"; mkrepo "$NOOBJ" completed
reset "$NOOBJ"
out="$(interrupt "$NOOBJ" system)"
printf '%s' "$out" | jq -e '.suppressOutput == true' >/dev/null 2>&1 && [ "$(nrec "$NOOBJ")" = 0 ] \
  && ok "a completed objective is not active: nothing written" || bad "a completed objective is not active" "out=$out records=$(nrec "$NOOBJ")"
PLAIN="$TMPROOT/plain"; mkdir -p "$PLAIN" && git -C "$PLAIN" init -q && echo x > "$PLAIN/a.txt"
out="$(interrupt "$PLAIN" system)"
printf '%s' "$out" | jq -e '.suppressOutput == true' >/dev/null 2>&1 && [ ! -e "$PLAIN/.dev-files" ] \
  && ok "a repo with no objective: nothing written, no workspace created" || bad "a repo with no objective" "out=$out"

echo "--- interrupt-handoff: SUPERPOWERS_OBJECTIVE_ID without a workspace => no record, no workspace ---"
out="$(jq -cn --arg cwd "$PLAIN" '{session_id:"s", cwd:$cwd, hook_event_name:"Interrupt", source:"system", reason:"other"}' \
  | SUPERPOWERS_OBJECTIVE_ID=env-obj bash "$H" 2>/dev/null)"; rc=$?
[ "$rc" -eq 0 ] && [ ! -e "$PLAIN/.dev-files" ] && ok "never creates .dev-files/ in a repo that never opted in" \
  || bad "never creates .dev-files/ in a repo that never opted in" "rc=$rc"

echo "--- interrupt-handoff: a worker worktree writes to the main checkout ---"
reset "$REPO"
git -C "$REPO" add a.txt >/dev/null && git -C "$REPO" commit -qm init
WT="$TMPROOT/wt"; git -C "$REPO" worktree add -q -b worker/auth-system/001 "$WT" 2>/dev/null
echo dirty > "$WT/b.txt"
interrupt "$WT" system p-wt >/dev/null
[ "$(nrec "$REPO")" = 1 ] && [ ! -e "$WT/.dev-files/handoffs" ] \
  && ok "the record lands in the main checkout's .dev-files/" || bad "the record lands in the main checkout" "main=$(nrec "$REPO") wt=$(ls "$WT/.dev-files" 2>/dev/null)"
rec="$(records "$REPO" | tail -1)"
[ -n "$rec" ] && jq -e '.branch == "worker/auth-system/001" and .uncommitted == 1' "$rec" >/dev/null 2>&1 \
  && ok "branch and dirty count come from the worktree the turn ran in" || bad "branch/dirty from the worktree" "$( [ -n "$rec" ] && jq -c '{branch,uncommitted}' "$rec")"
echo hello > "$REPO/a.txt"; echo more >> "$REPO/a.txt"   # keep the main checkout dirty for the cases below

echo "--- dedupe: StopFailure then Interrupt, same turn => one record ---"
reset "$REPO"
out="$(stopfailure "$REPO" p-9)"
printf '%s' "$out" | jq -e '.systemMessage' >/dev/null 2>&1 && ok "StopFailure speaks" || bad "StopFailure speaks" "got: $out"
interrupt "$REPO" system p-9 >/dev/null
[ "$(nrec "$REPO")" = 1 ] && ok "Interrupt after StopFailure writes no second record" || bad "Interrupt after StopFailure writes no second record" "found $(nrec "$REPO")"
jq -e '.trigger.event == "StopFailure" and .trigger.error == "rate_limit"' "$(records "$REPO" | tail -1)" >/dev/null 2>&1 \
  && ok "the surviving record is StopFailure's, and says so" || bad "surviving record is StopFailure's" "$(jq -c .trigger "$(records "$REPO" | tail -1)")"

echo "--- dedupe: Interrupt then StopFailure, same turn => one record, StopFailure still speaks ---"
reset "$REPO"
interrupt "$REPO" system p-10 >/dev/null
out="$(stopfailure "$REPO" p-10)"
printf '%s' "$out" | jq -e '.systemMessage | test("Rate limit")' >/dev/null 2>&1 \
  && ok "StopFailure still emits its systemMessage" || bad "StopFailure still emits its systemMessage" "got: $out"
[ "$(nrec "$REPO")" = 1 ] && ok "StopFailure after Interrupt writes no second record" || bad "StopFailure after Interrupt writes no second record" "found $(nrec "$REPO")"

echo "--- dedupe: a different turn is a different note ---"
reset "$REPO"
stopfailure "$REPO" p-11 >/dev/null
sleep 1   # distinct record timestamps
interrupt "$REPO" system p-12 >/dev/null
[ "$(nrec "$REPO")" = 2 ] && ok "a new prompt_id gets its own record" || bad "a new prompt_id gets its own record" "found $(nrec "$REPO")"

echo "--- dedupe: no prompt_id => the session alone, inside the window ---"
reset "$REPO"
jq -cn --arg cwd "$REPO" '{session_id:"sess-np", cwd:$cwd, hook_event_name:"StopFailure", error:"rate_limit"}' | bash "$RL" >/dev/null 2>&1
jq -cn --arg cwd "$REPO" '{session_id:"sess-np", cwd:$cwd, hook_event_name:"Interrupt", source:"system", reason:"other"}' | bash "$H" >/dev/null 2>&1
[ "$(nrec "$REPO")" = 1 ] && ok "same session, no prompt_id, inside the window: one record" || bad "no prompt_id inside the window" "found $(nrec "$REPO")"
reset "$REPO"
jq -cn --arg cwd "$REPO" '{session_id:"sess-np", cwd:$cwd, hook_event_name:"StopFailure", error:"rate_limit"}' | bash "$RL" >/dev/null 2>&1
sleep 1
jq -cn --arg cwd "$REPO" '{session_id:"sess-np", cwd:$cwd, hook_event_name:"Interrupt", source:"system", reason:"other"}' \
  | HANDOFF_DEDUPE_WINDOW=0 bash "$H" >/dev/null 2>&1
[ "$(nrec "$REPO")" = 2 ] && ok "outside the window the marker no longer counts" || bad "outside the window" "found $(nrec "$REPO")"

echo "--- interrupt-handoff: degenerate payloads never hang or fail ---"
for label in empty malformed devnull; do
  start="$(date +%s)"
  case "$label" in
    empty)     out="$(printf ''                | bash "$H" 2>/dev/null)"; rc=$? ;;
    malformed) out="$(printf 'not json at all' | bash "$H" 2>/dev/null)"; rc=$? ;;
    devnull)   out="$(bash "$H" </dev/null      2>/dev/null)"; rc=$? ;;
  esac
  elapsed=$(( $(date +%s) - start ))
  if [ "$rc" -eq 0 ] && [ "$elapsed" -lt 5 ] && printf '%s' "$out" | jq -e 'type == "object"' >/dev/null 2>&1; then
    ok "$label stdin exits 0 promptly with one JSON object (${elapsed}s)"
  else
    bad "$label stdin exits 0 promptly with one JSON object" "rc=$rc elapsed=${elapsed}s out=$out"
  fi
done

echo "--- interrupt-handoff: wiring ---"
CMD="$(jq -r '.hooks.Interrupt[0].hooks[0].command // empty' "$ROOT/hooks/hooks.json" 2>/dev/null)"
case "$CMD" in
  *interrupt-handoff.sh) ok "hooks.json wires Interrupt to this hook" ;;
  *) bad "hooks.json wires Interrupt to this hook" "got: $CMD" ;;
esac
jq -e '[.hooks.Interrupt[].hooks[] | select(has("onFailure"))] | length == 0' "$ROOT/hooks/hooks.json" >/dev/null 2>&1 \
  && ok "advisory: no onFailure on the Interrupt entry (fail-open)" || bad "advisory: no onFailure" "found one"
jq -e '.hooks | has("Interrupt") | not' "$ROOT/platforms/codex/hooks.json" >/dev/null 2>&1 \
  && ok "the Codex bundle leaves Interrupt out" || bad "the Codex bundle leaves Interrupt out" "present"

echo
echo "passed: $PASS   failed: $FAIL"
if [ "$FAIL" -gt 0 ]; then
  printf 'failing:'; printf ' %s' "${FAILED_NAMES[@]}"; echo
  exit 1
fi
exit 0
