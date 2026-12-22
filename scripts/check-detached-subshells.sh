#!/usr/bin/env bash
# check-detached-subshells.sh — fail when a hook starts background work without
# run_detached.
#
# WHY THIS EXISTS
#   A hook's host reads its stdout and stderr to end-of-stream. Claude Code waits
#   500 ms after the hook exits for both to close, then discards any document that
#   injects context or sets a title. A background job that still holds either
#   stream keeps them open for as long as it runs.
#
#   Redirecting the job's own 0/1/2 is not enough. When bash runs a function call
#   or builtin with a redirection, it parks the real stdout/stderr on fds >= 10;
#   those are close-on-exec, but a `( ... ) &` subshell never execs and keeps them.
#   That is how session-init.sh lost its context in ~3% of sessions for seven weeks
#   (6.1.5, #456), and nothing failed: the hook exited 0 with valid JSON.
#
#   run_detached (hooks/lib/worktree-common.sh) closes every fd above 2 inside the
#   subshell and disowns it. This check makes it the only way to background work
#   under hooks/, so a new `&` cannot quietly reintroduce the leak.
#
# WHAT IT FLAGS
#   A non-comment line in a hooks/**/*.sh file that ends a command with a single
#   `&` (a background job), optionally followed by `)` or a comment. `&&`, `>&2`,
#   `2>&1` and `&>` are not background jobs and are not flagged.
#
# WAIVERS — explicit, never pattern-shaped:
#   a line carrying the marker  detached-ok: <reason>
#   (run_detached's own `) &` carries one). Keep the reason readable in review.
#
# Usage: check-detached-subshells.sh [<repo_root>] [--self-test]
# Exit:  0 clean · 1 background jobs found · 2 usage/environment
set -uo pipefail

ROOT="."
SELF_TEST=0
for arg in "$@"; do
  case "$arg" in
    --self-test) SELF_TEST=1 ;;
    -h|--help) sed -n '2,30p' "$0"; exit 0 ;;
    -*) echo "check-detached-subshells: unknown flag $arg" >&2; exit 2 ;;
    *) ROOT="$arg" ;;
  esac
done

# scan_file <file> — print "<file>:<line>: <text>" for each unwaived background job.
scan_file() {
  awk -v f="$1" '
    /^[[:space:]]*#/ { next }
    /detached-ok:/   { next }
    {
      line = $0
      sub(/[[:space:]]+#.*$/, "", line)          # trailing comment
      sub(/[[:space:]]*\)?[[:space:]]*$/, "", line)  # trailing ")" of `( cmd & )`
      if (line ~ /&$/ && line !~ /&&$/ && line !~ /[<>]&$/) {
        printf "%s:%d: %s\n", f, NR, $0
      }
    }' "$1"
}

if (( SELF_TEST )); then
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
  cat >"$tmp/bad.sh" <<'EOF'
( sleep 1 ) >/dev/null 2>&1 &
( run_worktree_post_setup "$p" >/dev/null 2>&1 & )
long_job &   # trailing comment
EOF
  cat >"$tmp/good.sh" <<'EOF'
# ( commented ) &
a && b
echo hi >&2
cmd 2>&1
run_detached slow_job
  ) &   # detached-ok: run_detached itself
EOF
  bad="$(scan_file "$tmp/bad.sh" | wc -l | tr -d ' ')"
  good="$(scan_file "$tmp/good.sh" | wc -l | tr -d ' ')"
  if [[ "$bad" != 3 || "$good" != 0 ]]; then
    echo "check-detached-subshells: self-test FAILED (flagged $bad/3 bad, $good/0 good)" >&2
    exit 2
  fi
  echo "  self-test ok (3/3 background jobs flagged, 0 false positives)"
fi

[[ -d "$ROOT/hooks" ]] || { echo "check-detached-subshells: no hooks/ under $ROOT" >&2; exit 2; }

found=""
while IFS= read -r -d '' f; do
  hits="$(scan_file "$f")"
  [[ -n "$hits" ]] && found="${found}${hits}"$'\n'
done < <(find "$ROOT/hooks" -name '*.sh' -type f -print0 | LC_ALL=C sort -z)

if [[ -n "$found" ]]; then
  echo "check-detached-subshells: background work outside run_detached:" >&2
  printf '%s' "$found" | sed 's/^/  /' >&2
  echo "  Use run_detached <function> [args] (hooks/lib/worktree-common.sh), or mark the line" >&2
  echo "  'detached-ok: <reason>' if it provably holds none of the hook's descriptors." >&2
  exit 1
fi
echo "  no background work outside run_detached under hooks/"
