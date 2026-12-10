# Cross-Platform Agent Workflow

Hand off long-running development work between **Claude Code**, **Cursor**, and **Codex** without losing task context. This plugin uses **GitHub Issues** as shared task memory and **platform-scoped git worktrees** for code isolation.

## When to use handoff vs staying on one platform

| Situation | Action |
|-----------|--------|
| Rate limit on current model | `/switch-dev handoff #N` → open another platform |
| Same platform, want parallel work | Cursor `/multitask`, Claude subagents, Codex side chats |
| Same platform, hours-long task | Codex `/goal`, Cursor cloud agents |
| Ending session mid-task | Handoff first (hook reminds you on SessionEnd) |

See [platform capabilities](../../skills/dev-workflow/switch-dev/references/platform-capabilities.md) for first-party features per tool.

> **Claude Code ↔ Claude Code:** since Claude Code 2.1.224, sessions can message
> each other directly — `SendMessage` to a session on any of your machines,
> `ListAgents` to discover them (macOS and Linux). Since 2.1.225, `SendMessage`
> can also *start* a conversation with a Remote Control session on another
> machine by name (previously it could only reply after that session messaged
> first), and messages parked for a headless session are no longer held
> silently without notice or expiry. Since 2.1.232, typing `@` in the prompt
> mentions another live session by name and Claude sends via `SendMessage`
> for you; a bare name that exactly matches one live session delivers
> immediately instead of asking you to confirm with a ref first; and sessions
> on the same machine keep unique names (a clash gets a `name-word-word`
> variant) so a mention or bare-name send can't land on the wrong one. `/config`
> now has rows for dialog expiry and inbound cross-session messages. Since
> 2.1.247, an inbound peer message collapses by default to a one-line preview
> (Ctrl+O expands it) instead of printing in full — expect to expand a
> `SendMessage` from another session explicitly rather than see its whole text
> inline in a busy multi-session run. Useful for
> coordinating parallel Claude Code sessions live; messages to a session
> running with bypassed permissions are held for your approval
> (`crossSessionInbound` setting). Since 2.1.271, a message held by the
> receiving session's permission-mode policy no longer vanishes without a
> trace: a headless sender now gets a delivery notice instead of silence,
> and a `SendMessage` result no longer implies the message was read — so a
> handoff between platform-sync automation runs (or between an
> `orchestrate-dev` session and a headless follow-up) now surfaces a stuck
> message instead of looking like a successful, acknowledged send. This
> complements — not replaces — the
> handoff flow below, which is the only path that carries task state **across
> platforms** (Cursor, Codex, OpenCode) and across time via GitHub Issues.

## Pipeline

```
plan-dev  →  orchestrate-dev  →  worker-dev ×N  →  deliver-dev  →  pr-dev
     ↓              ↓                  ↓
switch-dev handoff / resume (any time)
```

| Skill | Role |
|-------|------|
| `/tamirs-superpowers:plan-dev` | Phased GitHub issues with **Resume** + `agent:any` label |
| `/tamirs-superpowers:orchestrate-dev` | Own the objective: task graph, dispatch, integrate, one PR |
| `/tamirs-superpowers:worker-dev` | One task; ends at commit + handoff, never a PR |
| `/tamirs-superpowers:deliver-dev` | Integrated objective → the single PR |
| `/tamirs-superpowers:start-dev` | Compatibility front door; routes to the three above |
| `/tamirs-superpowers:switch-dev` | `handoff`, `resume`, `status` across platforms |
| `/tamirs-superpowers:pr-dev` | Drive that PR to merge |

> **Two handoff mechanisms, deliberately.** Objective state under `.dev-files/objectives/`
> is the in-repo, cross-session record ([orchestration](orchestration.md#resuming-an-interrupted-objective));
> the GitHub-issue Resume blocks below carry work across *platforms and machines*, where a
> local `.dev-files/` directory cannot follow. Neither requires the other.

## Handoff protocol

Everything above is one protocol, written down once: the status vocabulary
(`completed | partial | failed | blocked | cancelled`), the handoff file a task
writes and the integrator reads, where those files live, and the record the
`StopFailure` hook drops when a rate limit ends a Claude Code turn
(`.dev-files/handoffs/rate-limit-<ts>.json`, carrying the `/switch-dev` command
that resumes the work), and the `Interrupt` hook drops the same record as
`interrupt-<ts>.json` when the system stops a turn mid-objective. Agent-teams sessions (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`)
get the same checks on `TaskCompleted` and `TeammateIdle` that subagents get on
`SubagentStop`. The full contract, including a conformance checklist another
plugin can implement, is
[`docs/engineering/architecture/handoff-protocol.md`](../engineering/architecture/handoff-protocol.md).
On every platform other than Claude Code the hooks are absent and the files are
the protocol: write and read them with `switch-dev` and `handoff.sh`.

## Resume block

Every agent-task issue includes:

```markdown
## Resume
- **Done:** ...
- **Next:** ...
- **Decisions:** ...
- **Blocked:** none
- **Branch:** feat/...
- **Worktree:** .cursor/.worktrees/feat-...
- **Last agent:** cursor @ 2026-06-30T12:00:00Z

## Agent routing
- **Owner:** agent:any
- **Suggested platform:** any
```

Agents update this before handoff. Git commits are the code checkpoint.

## Labels

| Label | Meaning |
|-------|---------|
| `agent:claude` | Claude Code owns the issue |
| `agent:cursor` | Cursor owns the issue |
| `agent:codex` | Codex owns the issue |
| `agent:any` | Unassigned |

## Headless on Gemini CLI

A handoff does not have to land in an interactive session. Gemini CLI runs non-interactively,
which makes it usable as the receiving end of a handoff inside CI or a script rather than only
at a terminal. Verified on **0.60.0**:

```bash
gemini -p "read .dev-files/objectives/<id>/handoff.md and continue task-003" \
       -o json --approval-mode plan
```

| Flag | What it does | Why it matters for a handoff |
|---|---|---|
| `-p, --prompt` | non-interactive mode | the whole point — no terminal needed |
| `-o, --output-format` | `text` · `json` · `stream-json` | `json` makes the result parseable by the next step |
| `--approval-mode` | `default` · `auto_edit` · `yolo` · `plan` | **`plan` is read-only** — the safe default for an unattended resume |
| `-i, --prompt-interactive` | run the prompt, then stay interactive | useful when a human is going to take over mid-way |

`-p` also appends to anything on stdin, so a handoff file can be piped in rather than quoted
into the prompt.

**Pick `--approval-mode` deliberately.** `plan` is read-only and cannot damage a checkout;
`yolo` auto-approves every tool. An unattended resume that inherits the wrong mode is the
failure this table exists to prevent — the flag is the only thing standing between "read the
handoff and report" and "act on it unsupervised."

This is a capability note, not a recommendation to automate handoffs: nothing in this repo's
pipeline assumes a headless receiver, and [`core/policies/safety.md`](../../core/policies/safety.md)
still applies to whatever the resumed session does.

## Worktree paths

Each platform uses its own worktree root (same branch, different checkout path):

| Platform | Path |
|----------|------|
| Claude Code | `.claude/.worktrees/<slug>` |
| Cursor | `.cursor/.worktrees/<slug>` |
| Codex | `.codex/.worktrees/<slug>` |

`start-dev` and `switch-dev` use `skills/dev-workflow/_shared/scripts/resolve-worktree.sh`.

## Walkthrough

### 1. Plan

```
/tamirs-superpowers:plan-dev add auth middleware
```

Approve the plan. Issues are created with Resume scaffold and `agent:any`.

### 2. Start on Claude Code

```
/tamirs-superpowers:start-dev #42
```

Work happens in `.claude/.worktrees/feat-auth-middleware/`.

### 3. Rate limited — hand off

```
/tamirs-superpowers:switch-dev handoff #42 cursor
```

Push commits first. Issue Resume updates; label becomes `agent:cursor`.

### 4. Resume on Cursor

```
/tamirs-superpowers:switch-dev resume #42
```

Opens `.cursor/.worktrees/feat-auth-middleware/`. Continue **Next** from the issue.

### 5. Finish

```
/tamirs-superpowers:pr-dev <PR_NUMBER>
```

## Status dashboard

```
/tamirs-superpowers:switch-dev status
```

Lists open `agent:*` issues and active platform worktrees.

## GitHub Projects (optional)

Manual columns work well:

`Ready` → `In Progress (claude)` / `In Progress (cursor)` / `In Progress (codex)` → `Review` → `Done`

Drag issues when switching platforms. No automation required.

## Issue template

Use **Agent task** when creating issues manually (`.github/ISSUE_TEMPLATE/agent_task.yml`).

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Branch already checked out elsewhere | Only one worktree per branch; hand off on one platform at a time |
| Stale Resume | Run `/switch-dev handoff #N` with current session context |
| Missing `agent:*` label | `gh issue edit #N --add-label agent:any` |
| Wrong worktree path | Run `resolve-worktree.sh` from repo root; check `git worktree list` |

## Related docs

- [Concepts — worktree hooks](concepts.md)
- [Skill reference — switch-dev](reference.md)
- Contributor rule: `rules/dev/cross-platform-handoff.md`

---

<p align="center"><a href="https://github.com/Tamircohen28">Have a Question?</a>&nbsp;·&nbsp;<a href="https://github.com/Tamircohen28/tamirs-superpowers/issues/new/choose">Open an Issue</a></p>
