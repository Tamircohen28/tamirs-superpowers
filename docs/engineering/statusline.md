# Statusline

`scripts/statusline.sh` renders a 2–5 line status display in the Claude Code footer on every turn (two lines always; lines 3–5 only when the host sends their data). `.claude-plugin/plugin.json` declares it under `settings.statusLine`:

```json
"statusLine": {
  "type": "command",
  "command": "s=\"${CLAUDE_PLUGIN_ROOT:-}/scripts/statusline.sh\"; [ -f \"$s\" ] || s=$(ls $HOME/.claude/plugins/cache/tamirs-marketplace/tamirs-superpowers/*/scripts/statusline.sh 2>/dev/null | sort -rV | head -1); [ -n \"$s\" ] && [ -f \"$s\" ] && bash \"$s\""
}
```

**The host may not apply that key.** Here is the evidence, and what it does not settle:

- **Documented: dropped.** The [plugin manifest reference](https://code.claude.com/docs/en/plugins/manifest-reference#settings) says of plugin `settings`: "Only `agent` and `subagentStatusLine` take effect; other keys are dropped at load." Its standard-layout table describes a root `settings.json` the same way. `statusLine` is not on that list. Read 2026-11-04.
- **The validator does not flag it.** `claude plugin validate .claude-plugin/plugin.json` on Claude Code 2.1.318 reports one warning, the root `CLAUDE.md`, and nothing about `settings.statusLine`. So the validator neither confirms nor denies the documented drop.
- **Unverified live.** No session has checked whether an installed copy of the plugin renders this statusline when the user's own settings have no `statusLine`. A user-level `statusLine` in `~/.claude/settings.json` would hide the drop, and the maintainer's machine has one.

Until a live check says otherwise, assume the documentation is right. Point a user-level `statusLine` (`~/.claude/settings.json`, an object `{"type": "command", "command": "..."}`) at the same command to get the footer. The plugin's `settings.statusLine` alone may not be enough. Research: [`claude.md`](research/permissions/platforms/claude.md), "Repo drift" item 1.

The command tries `${CLAUDE_PLUGIN_ROOT}` first (set when the host exports it to the statusLine command, and under `--plugin-dir`) and falls back to a `$HOME`-based glob over the marketplace cache, which finds the latest installed version so the path survives plugin updates.

Claude Code invokes the script and passes a JSON blob on stdin containing session context. The script parses it and emits colored ANSI lines.

**The command must never redirect stdin.** From plugin 4.x until 4.10.0 the manifest command ended in `</dev/null`, which discarded the session JSON before the script could read it: every installed user saw `--` in every field, while `tests/test-statusline.sh` stayed green because its `</dev/null` case tests the *script's* robustness, not the *caller's* behaviour. The suite now also runs the manifest command verbatim with a piped payload and asserts a real value renders. The script's own bounded `read -t` is what protects against a hang; the redirect protected against nothing.

Since Claude Code **2.1.287**, the same figures are available in-process to a mod through `$.session.usage()` (context, `five_hour`/`seven_day`/`spend_limit` rate limits, cost); `mod/register.tsx` draws them in an `AbovePrompt` band on the Desktop Code tab, where this `statusLine` command does not run. The band and the script coexist: the script stays canonical on the CLI, the band covers Desktop. See [`mods.md`](architecture/mods.md).

## Output format

```
[Sonnet 4.6 (1M) ● High] 📁 my-repo ⎇ feat/add-auth ctx:12% v2.1.220
5h: ████████░░ 78% | resets in 1h 23m | 4m12s | $0.43
7d: ███░░░░░░░ 31% | resets in 3d 4h
spend: █████░░░░░ 55% | resets in 12h 0m
cache 91% warm, 2 misses
```

**Line 1:** Model name (color-coded by tier), effort level, repo name, git branch (hyperlinked to GitHub), context window usage, Claude Code version (dim). The version is omitted entirely when Claude Code does not supply it.

**Line 2:** 5-hour rate limit bar, percentage, reset time, session duration, session cost.

**Line 3:** 7-day rate limit bar (only shown when data is available).

**Line 4:** spend limit bar (only shown when `rate_limits.spend_limit` is present — since Claude Code **2.1.251**, sent only behind a Claude apps gateway that reports a spend limit whose reset time has not passed; everyone else never sees this line).

**Line 5:** prompt-cache state (only shown when the host reports a `prompt_cache` block). Reads
`cache 91% warm, 2 misses` when hot and `cache 12% cold, 1 miss, 45000 tok to rebuild` when not,
coloured green at ≥80% hit ratio, amber at ≥50%, red below. The rebuild cost is shown only while
the cache is cold — a warm cache is not about to be rebuilt, so the number would be noise. A host
that sends no `prompt_cache` block prints nothing here rather than a misleading `0%`.

## Input schema

Claude Code passes a JSON object on stdin with these fields (all optional — the script handles missing gracefully):

| Field | Type | Description |
|-------|------|-------------|
| `model.display_name` | string | Model name, e.g. `"Sonnet 4.6 (1M context)"` |
| `workspace.current_dir` | string | Absolute path of current working directory |
| `worktree.branch` | string | Current git branch |
| `effort.level` | string | `low` / `medium` / `high` / `xhigh` / `max` |
| `context_window.used_percentage` | number | 0–100. Since 2.1.336 counted against the **auto-compact window**, as `/context` is, so 100% means compaction is due, not that the model's whole window is full. For the full window: `total_input_tokens / context_window_size` |
| `rate_limits.five_hour.used_percentage` | number | 0–100 |
| `rate_limits.five_hour.resets_at` | number | Unix epoch when the limit resets |
| `rate_limits.seven_day.used_percentage` | number | 0–100 |
| `rate_limits.seven_day.resets_at` | number | Unix epoch |
| `rate_limits.spend_limit.used_percentage` | number | 0–100. Since 2.1.251; present only behind a Claude apps gateway with a spend limit configured |
| `rate_limits.spend_limit.resets_at` | number | Unix epoch. Since 2.1.251 |
| `prompt_cache.warm` | boolean | Whether the session's prompt cache is currently warm |
| `prompt_cache.hit_ratio` | number | 0–1 float, rendered as a percentage |
| `prompt_cache.misses` | number | Cache misses so far this session |
| `prompt_cache.recache_tokens_if_cold` | number | Tokens a cold rebuild would re-write. Rendered only while cold |
| `cost.total_duration_ms` | number | Session wall-clock time in ms |
| `cost.total_cost_usd` | number | Cumulative session cost in USD |
| `version` | string | Claude Code version, e.g. `"2.1.220"` |

## Color coding

| Element | Color |
|---------|-------|
| Model: Haiku | Yellow |
| Model: Sonnet | Green |
| Model: Opus | Blue |
| Rate limit bar: <70% | Green |
| Rate limit bar: 70–89% | Yellow |
| Rate limit bar: ≥90% | Red |
| Repo name | Bold green |
| Branch name | Yellow (hyperlinked) |
| Claude Code version | Dim |

## Helper functions

| Function | Purpose |
|----------|---------|
| `fmt_model` | Color-codes the model name by tier |
| `fmt_effort` | Renders effort level with icon and color |
| `fmt_pct` | Rounds a float to nearest integer |
| `fmt_resets` | Formats epoch to "resets in Xh Ym" |
| `fmt_duration` | Formats ms to "Xd Yh Zm" |
| `fmt_cost` | Formats USD as "$X.XX" |
| `fmt_version` | Renders the Claude Code version dim as "vX.Y.Z" |
| `build_bar` | Renders a 10-character block progress bar (█░) |
| `bar_color` | Returns ANSI color code based on percentage |
| `github_repo_url` | Resolves remote URL → GitHub HTTPS URL for hyperlinking |

## Branch hyperlinking

The branch name is rendered as a terminal hyperlink (`\e]8;;URL\aLabel\e]8;;\a`) pointing to `https://github.com/<owner>/<repo>/tree/<branch>`. This works in terminals that support OSC 8 (iTerm2, Warp, most modern terminals). Falls back to plain text in unsupported terminals.

The URL is resolved by reading the git remote for the current branch (falls back to `origin`), then converting SSH or HTTPS remote URLs to a GitHub HTTPS URL.

## Dependencies

- `bash` 4.0+ (uses `printf -v` and associative patterns)
- `jq` — for JSON parsing
- `git` — for branch detection and remote URL resolution
- ANSI escape code support in the terminal

## Modifying the statusline

1. Edit `scripts/statusline.sh`
2. Test locally: `echo '{}' | bash scripts/statusline.sh`
3. Test with real data: copy a sample JSON payload from Claude Code's debug output and pipe it in
4. Run `make lint` to confirm shellcheck passes
5. Reload the plugin: `/reload-plugins`

---

<p align="center"><a href="https://github.com/Tamircohen28">Have a Question?</a>&nbsp;·&nbsp;<a href="https://github.com/Tamircohen28/tamirs-superpowers/issues/new/choose">Open an Issue</a></p>
