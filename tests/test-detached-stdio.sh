#!/usr/bin/env bash
# Background work started by a hook must not hold the hook's stdout/stderr.
#
# WHAT THIS PINS
#   Claude Code gives a hook 500 ms after it exits for stdout and stderr to reach
#   end-of-stream. When they do not, it discards any document that injects context
#   or sets a title: "hook output parsed as a document that grants, rewrites or
#   injects, but its stdio went quiet before end-of-stream ... refusing to honor
#   the suspect capture". session-init.sh lost its context that way in ~3% of
#   sessions, whenever the detached worktree cleanup outlived the window.
#
#   The cause: `cleanup_stale_worktrees >/dev/null 2>&1` makes bash park the real
#   stdout/stderr on fds >= 10 for the length of the call. They are close-on-exec,
#   but the `( ... ) &` subshell inside never execs, so it kept them until the
#   cleanup finished. run_detached closes every fd above 2 in the subshell.
#
#     1. run_detached called the way session-init calls the cleanup: the streams
#        end when the script exits, not when the background work does;
#     2. positive control: the shape shipped before the fix, under the same check,
#        holds the streams (so check 1 can fail);
#     3. session-init.sh end to end, with the retention pass enabled and made slow:
#        its output ends promptly, and sessionTitle carries no trailing newline.
#
#   The Makefile runs every suite with SUPERPOWERS_WORKTREE_CLEANUP=0, which is why
#   no suite saw this; case 3 turns the pass back on for its own run.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

PASS=0
FAIL=0
FAILED_NAMES=()

command -v jq >/dev/null 2>&1 || { echo "FATAL: jq is required"; exit 1; }

TMPROOT="$(mktemp -d)"
trap 'rm -rf "$TMPROOT"' EXIT
export HOME="$TMPROOT/home"
mkdir -p "$HOME"

judge() {
  local name="$1" expected="$2" actual="$3"
  if [[ "$expected" == "$actual" ]]; then
    PASS=$((PASS + 1)); echo "  PASS  $name"
  else
    FAIL=$((FAIL + 1)); FAILED_NAMES+=("$name")
    echo "  FAIL  $name"; echo "        expected: $expected"; echo "        actual:   $actual"
  fi
}

# "<seconds> <exit-status>": seconds until a command's stdout AND stderr both
# reach EOF (the pipe merges them; `cat` returns only when every writer has
# closed it), and the command's own exit status, so a run that failed fast
# cannot pass as a run that closed its streams fast.
stream_seconds() {
  local start=$SECONDS st
  "$@" 2>&1 | cat >/dev/null
  st=${PIPESTATUS[0]}
  echo "$((SECONDS - start)) $st"
}

# --- 1 and 2: the helper, against the shape it replaces ----------------------
cat >"$TMPROOT/model.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
source "$1/hooks/lib/worktree-common.sh"
slow() { sleep 3; :; }          # `:` keeps the subshell from exec'ing sleep
fixed() { run_detached slow; }
old() { ( slow ) >/dev/null 2>/dev/null & disown 2>/dev/null || true; }
"$2" >/dev/null 2>&1               # the redirection that makes bash park fds 1/2
echo '{"ok":true}'
EOF

echo "--- run_detached ---"
s="$(stream_seconds bash "$TMPROOT/model.sh" "$ROOT" fixed)"
judge "run_detached: streams end with the script, not the 3 s background job" "yes" \
  "$( [[ "$s" =~ ^[01]\ 0$ ]] && echo yes || echo "no ($s = seconds status)")"
s="$(stream_seconds bash "$TMPROOT/model.sh" "$ROOT" old)"
judge "positive control: the pre-fix subshell holds the streams" "yes" \
  "$( [[ "$s" =~ ^[2-9][0-9]*\ 0$ ]] && echo yes || echo "no ($s = seconds status)")"

# --- 3: session-init.sh end to end -------------------------------------------
echo "--- session-init.sh with a slow retention pass ---"
REAL_FIND="$(command -v find)"
mkdir -p "$TMPROOT/bin"
# The retention pass is the only `find -mindepth 2` session-init starts; make it
# take 3 s and leave every other find alone.
cat >"$TMPROOT/bin/find" <<EOF
#!/usr/bin/env bash
case " \$* " in *" -mindepth 2 "*) sleep 3 ;; esac
exec "$REAL_FIND" "\$@"
EOF
chmod +x "$TMPROOT/bin/find"

repo="$TMPROOT/repo"
git init -q "$repo"
git -C "$repo" -c user.email=t@example.com -c user.name=t commit -q --allow-empty -m init
mkdir -p "$HOME/.session-worktrees/some-repo/stale"   # gives the pass something to walk

payload="$(jq -nc --arg cwd "$repo" '{session_id:"detached-stdio-1", cwd:$cwd, source:"startup", hook_event_name:"SessionStart"}')"
run_session_init() {
  printf '%s\n' "$payload" | PATH="$TMPROOT/bin:$PATH" SUPERPOWERS_WORKTREE_CLEANUP=1 \
    CLAUDE_PLUGIN_ROOT="$ROOT" bash "$ROOT/hooks/session-init.sh"
}
s="$(stream_seconds run_session_init)"
judge "session-init: output ends while the 3 s retention pass still runs" "yes" \
  "$( [[ "$s" =~ ^[01]\ 0$ ]] && echo yes || echo "no ($s = seconds status)")"

out="$(run_session_init 2>/dev/null)"
judge "session-init: output is one JSON document" "SessionStart" \
  "$(printf '%s' "$out" | jq -r '.hookSpecificOutput.hookEventName' 2>/dev/null)"
judge "session-init: sessionTitle has no trailing newline" "no" \
  "$(printf '%s' "$out" | jq -r '.hookSpecificOutput.sessionTitle | if endswith("\n") then "yes" else "no" end')"

echo
echo "detached-stdio: $PASS passed, $FAIL failed"
if (( FAIL > 0 )); then
  printf '  - %s\n' "${FAILED_NAMES[@]}"
  exit 1
fi
