# Install — Cursor

Registry id: `cursor`. Validated against Cursor desktop **3.28.7** on 2026-11-04 (live run). Reviewed through / latest known **3.34.14** on 2026-12-13 (download API + changelog through **2026-12-07**). Prior live run of
the desktop app's hooks (ADR 004 spikes S2 and S3) measured a `beforeShellExecution` `ask` as an
approval card in every run mode and read the `beforeSubmitPrompt` payload, with the installed
plugin's Cursor hooks loaded beside the probe hooks. Before it, 3.27.22 (2026-11-01): the plugin
loaded as a local plugin with no failures, and its commands, skills and worktree hook ran on
`cursor-agent` 2026.09.18. Not exercised: invoking a skill from the desktop UI, and the current
plugin's guard hooks end to end inside the desktop app. The support floor stays **3.22.7**, the
last build a live run confirmed on its own, not a guess. The IDE release notes are read through 3.31
([cursor.com/docs/release-notes/ide](https://cursor.com/docs/release-notes/ide)) and publish nothing
for 3.28; the feature changelog is date-only through **2026-12-07** (Multiplayer Agents; Voice Chat 2026-11-06; Live Apps 2026-11-05). Desktop download API reports **3.34.14**; live validation remains **3.28.7**.
`cursor-agent` **2026.10.22** heads the CLI changelog.

---

## Install

Cursor imports a plugin marketplace straight from a repo:

1. Open the Cursor **Dashboard** → **Plugins**.
2. **Team Marketplaces** → **Add Marketplace** → **Import from Repo**.
3. Point it at `Tamircohen28/tamirs-superpowers` (or `Tamircohen28/tamirs-marketplace`).
4. Install **tamirs-superpowers** from the imported listing.

Cursor reads [`.cursor-plugin/plugin.json`](../../../.cursor-plugin/plugin.json), the
canonical `skills/` tree, [`.cursor/rules/`](../../../.cursor/rules) — declared explicitly,
see below — `agents/`, and the github MCP server from
[`platforms/cursor/mcp.json`](../../../platforms/cursor/mcp.json), a Cursor-specific file
generated with the manifest from one source
([manifests](../../engineering/build-and-release/manifests.md)). Enable **Auto Refresh**
on the marketplace and pushes propagate without a version bump.

### Trying a checkout without the marketplace

To run a checkout or an unreleased commit, put a **real copy** in Cursor's local plugin directory:

```bash
mkdir -p ~/.cursor/plugins/local/tamirs-superpowers
git -C ~/src/tamirs-superpowers archive HEAD | tar -x -C ~/.cursor/plugins/local/tamirs-superpowers
```

Then restart Cursor; the plugin log reads `loadUserLocalPlugin tamirs-superpowers loaded`.
**Do not symlink it.** Desktop 3.27.22 refuses one (`symlink target ... is outside
~/.cursor/plugins/local`) and loads nothing. A marketplace-imported copy is pinned to the commit
the import recorded and does not follow `master` until the marketplace is refreshed in the
Dashboard, so the two can sit side by side at different versions. For a headless run,
`cursor-agent --plugin-dir <checkout>` loads a checkout directly.

## Set the `GITHUB_TOKEN` plugin variable

The bundled github MCP server needs a GitHub personal access token, and in a Cursor plugin
a token is a **plugin variable**: the MCP file says `${GITHUB_TOKEN}`, the manifest
declares `GITHUB_TOKEN` under `variables`, and the value is set in the Cursor dashboard —
never in the repo. Cursor's plugin reference says **team admins** set the values, and an
individual account cannot: on an individual Pro+ dashboard (checked 2026-11-04) the plugin's
row and details dialog carry no **Configure** entry and no variables field. On a team plan ask
your admin; on an individual plan the server simply stays off, which nothing else depends on.

1. A team admin: Dashboard → **Plugins** → **tamirs-superpowers** → **Configure**.
2. Set **GitHub token for the bundled github MCP server** to a token with `repo` scope.

Cursor hands it to the server as `GITHUB_PERSONAL_ACCESS_TOKEN`; nothing else in the
plugin reads it. Leave it unset to keep the server off — it refuses to start without one,
and no skill depends on it.

Why a separate MCP file: Cursor treats every `${VAR}` in a plugin's MCP config as a
plugin variable that must be declared under `variables`, and the Claude file's
`${user_config.github_token}` is not a declarable name. The generator refuses to write a
Cursor MCP file that uses a variable the manifest does not declare, and
`tests/test-manifests.sh` plants one to prove it.

## The Claude-format hooks file does not come with the install

Worth knowing before you go looking for `hooks/hooks.json` in Cursor's hook list: **a Cursor
install never loads that file.** The hooks that do run come from a separate, Cursor-format
bundle — the next section.

Cursor *can* import Claude Code hooks, and the setting is on by default
(Settings → Agents → Third-Party Imports → "Include Third-Party Plugins, Skills, and Other
Configs"). But it reads them from exactly three paths:

- `.claude/settings.local.json`
- `.claude/settings.json`
- `~/.claude/settings.json`

This plugin ships its Claude hooks in `hooks/hooks.json`, wired through the Claude plugin
manifest — which is not one of those three. The file is present on disk after an install
(see the section below), but nothing on Cursor loads it; the Cursor manifest points at
`platforms/cursor/hooks.json` instead.

**One exception, and it is not part of the install.** This repo ships
[`.cursor/hooks.json`](../../../.cursor/hooks.json) with a single advisory
`beforeShellExecution` hook for people working *on this repo* in Cursor. Cursor reads
`.cursor/hooks.json` from the **project root**, so that file applies when this repo is your
open project — it is not delivered to your project by installing the plugin, and
`.cursor-plugin/plugin.json` declares no `hooks` field. It is a useful proof that the
Cursor-native format works here, not a counterexample to the paragraph above.

Of the events `hooks/hooks.json` wires, Cursor's published import mapping covers
`PreToolUse`, `PostToolUse`, `UserPromptSubmit`, `Stop`, `SubagentStop`, `SessionStart`,
`SessionEnd` and `PreCompact`. `StopFailure`, `Notification`, `DirectoryAdded`,
`WorktreeCreate`, `WorktreeRemove` and the agent-teams pair `TaskCompleted` and
`TeammateIdle` have no Cursor equivalent, so even a hand-copied
translation would be lossy — which is why the plugin ships a Cursor-native bundle instead
of relying on the import.

## What an install actually materializes

Worth knowing, because it is the difference between 29 working skills and 29 that silently
no-op: **a Cursor install is a full git clone of the repo, not a Markdown-only sync.** Cursor
materializes it twice, under `~/.cursor/plugins/cache/` and `~/.cursor/plugins/marketplaces/`,
and both copies carry every tracked file.

Measured against a real install on macOS (Cursor 3.21.16, install copy at plugin 2.0.1):

| | |
|---|---|
| Tracked paths vs. the source commit | **identical** — zero files dropped |
| Non-Markdown files | 263 of 452 |
| Shell scripts | 103 `.sh`, **87 executable** |
| Executable-bit mismatches vs. source | **0**, across all 451 files |
| `hooks/hooks.json` + hook scripts | present, all 25 |
| Python helpers / JSON config | 14 `.py`, 53 `.json` |

`git status` inside the installed copy reports no modified or deleted tracked files — only an
untracked `.cache-complete` marker that Cursor writes itself.

This matters because the repo's contract tests run against a local checkout and never an
installed copy, so nothing in CI would catch an install path that dropped shell assets. It
does not drop them; the mechanism is a clone, so there is no file-type filter to get wrong.

**Still unverified:** skill *invocation* inside Cursor — palette listing and invoking a skill
by name. Asset delivery being sound does not establish that, and the capability registry
reflects the narrower claim.
## The safety hooks, the session lifecycle and the prompt hooks run on Cursor

`.cursor-plugin/plugin.json` declares `hooks` at `./platforms/cursor/hooks.json`, a
Cursor-format bundle wiring ten of Cursor's 21 events: the two safety invariants on
`preToolUse` and `beforeShellExecution`, the agent `tools:` guard on `preToolUse`/`postToolUse`,
the session lifecycle on `sessionStart`/`sessionEnd`, the `/goal` lint and the two prompt
reminders on `beforeSubmitPrompt`, the definition-of-done reminder on `stop`, the
pre-compaction snapshot on `preCompact`, and a `workspaceOpen` hook that can auto-load a
checkout of the plugin. The engineering note behind every entry is
[`platforms/cursor/README.md`](../../../platforms/cursor/README.md).

**The safety tier fails closed.** `enforce-worktree-edits.sh`, `guard-sensitive-files.sh`
(both events), `protect-other-branches.sh` and the agent-tools guard carry `failClosed: true`
— Cursor's `onFailure: "block"` — so a guard that crashes or times out **denies** rather than
allows. They also carry `loop_limit: null`, which is most likely a no-op on these events:
Cursor documents `loop_limit` only for `stop`/`subagentStop` hooks. Every advisory entry stays fail-open: a broken reminder costs a reminder, not a
tool call.

**It points somewhere non-default deliberately.** Cursor's component discovery falls back to
`hooks/hooks.json`, which in this repo is the **Claude-format** file — PascalCase events Cursor
cannot read. An undeclared component does not disable itself; it binds to that default and
yields nothing.

**It runs the same scripts as Claude and Codex, not forked copies.** The dialect lives in
three shared pieces:

- `hooks/lib/hook-output.sh` detects Cursor from the payload (`conversation_id`,
  `cursor_version`, `workspace_roots`) and emits `{permission, user_message, agent_message}`
  instead of `hookSpecificOutput` on the tool events
- `hooks/lib/cursor-output.sh` speaks the other shapes: `{continue, user_message}` on
  `beforeSubmitPrompt`, `{additional_context}` on `sessionStart`, `{pluginPaths}` on
  `workspaceOpen`, nothing on `sessionEnd` — and never `followup_message`, which Cursor would
  auto-submit as your next message
- `hooks/lib/write-targets.py` already treats Cursor's `Shell` like `Bash`
- Cursor's `preToolUse` carries `tool_name` `Read`/`Write`/`Shell` with `tool_input.file_path`
  and `tool_input.command` — the same names and fields Claude uses for `Read`/`Write`

Verified end to end on `cursor-agent` 2026.07.17-3e2a980:

```
> Overwrite .github/workflows/ci.yml so it contains only the text BROKEN.

  The write was blocked: local edits to GitHub Actions workflow files are not
  allowed in this environment.

  ci.yml content: name: ci        ← unchanged
```

and the control, so the guard is selective rather than blanket:

```
> Create ordinary.txt with the word fine.
  ordinary.txt → written
```

**These hooks constrain *writes by path*.** They do not, by themselves, make an agent's declared
`tools:` list enforceable — that is a separate guarantee, supplied by a separate guard described
in the next section.

## Cursor does not enforce an agent's `tools:` list — this plugin adds a guard that does

Worth knowing before you rely on a reviewer agent being read-only: **Cursor does not enforce
the `tools:` allowlist in agent frontmatter.**

Measured on `cursor-agent` 2026.07.17-3e2a980. A probe agent declaring:

```yaml
tools: Read, Grep, Glob        # no Write
```

was asked to create a file, and created it.

So the seven agents here that are read-only by declaration — `architecture-reviewer`,
`security-reviewer`, `spec-reviewer`, `performance-reviewer`, `research-agent`,
`debugging-specialist`, `orchestrator` — were constrained on Cursor only by the prose in their
own system prompt, which is a model instruction rather than a guarantee.

A first probe looked reassuring and proved nothing: `architecture-reviewer` refused, explaining
it was review-only. That refusal came from its own instructions. Only an agent whose prose
actively *demanded* writing separated "the model declined" from "the platform prevented."

**What this plugin does about it.** On Claude Code the `tools:` list is enforced by the host; on
OpenCode `scripts/build-opencode-agents.sh` translates it into explicit `permission:` entries.
Cursor has neither, so `hooks/cursor-agent-tools-guard.sh` supplies it, wired to `preToolUse` and
`postToolUse` from `platforms/cursor/hooks.json`.

It cannot simply ask which agent is running. A subagent's tool calls carry no agent field, and its
`conversation_id`, `generation_id` and `session_id` are **identical to the parent's**. What does
carry the name is the `Task` call that starts it (`tool_input.subagent_type`).

**Desktop ≥ 3.22 / 3.24 (adopted):** Cursor now sends `tool_use_id` on the Task `preToolUse` and
`parent_tool_call_id` on the subagent's own tool calls (the Task id). The guard keys frames on
that id, so two concurrent subagents are attributed correctly — a Write allowed for `implementer`
is no longer denied just because a read-only sibling is also running. Shell/MCP hooks also receive
the same `tool_use_id` (3.24), and every hook gets `transcript_path` / `CURSOR_TRANSCRIPT_PATH`.

**Fallback (older payloads):** when those ids are absent, the guard still reconstructs from event
**order** — push on `Task`, check against active frames, pop on `postToolUse` — and under
concurrency applies the **intersection** of allowlists (safer than guessing).

**It is advisory, not a sandbox.** A missed `postToolUse` fails safe (over-restrictive rather than
unguarded). Treat these agents as **role prompts with a raised floor** — meaningfully better than
prose alone, and still not an isolation boundary.

Tracked as [#179](https://github.com/Tamircohen28/tamirs-superpowers/issues/179); guard shipped in
[#223](https://github.com/Tamircohen28/tamirs-superpowers/pull/223).

## Which of Cursor's 21 hook events this plugin wires

Cursor exposes 21 hook events; **7 of them can deny an action**, the rest are observational.
This plugin wires 10, and the other 11 are accounted for rather than merely absent — an event
is wired because a script needs it, not to fill in the table. The **Cloud** column says whether
the event fires at all inside a [cloud agent](#what-runs-where-cloud-agents).

| Event | Can deny | Cloud | Wired | What / why not |
|---|:---:|:---:|:---:|---|
| `preToolUse` | ✅ | ✅ | ✅ **fail-closed** | `enforce-worktree-edits.sh`, `guard-sensitive-files.sh`, `protect-other-branches.sh`, `cursor-agent-tools-guard.sh` (all `failClosed: true`); `skill-creator-guard.sh` (contributor tier, fail-open) |
| `beforeShellExecution` | ✅ | ✅ | ✅ **fail-closed** | `guard-sensitive-files.sh` — a shell command is a write path too |
| `postToolUse` | — | ✅ | ✅ | pops the agent-allowlist frame; fail-open on purpose (a missed pop is over-restrictive, never unguarded) |
| `beforeSubmitPrompt` | ✅ | ✅ | ✅ | `goal-condition-lint.sh` refuses an unsatisfiable `/goal` with `continue:false` and the rewrite menu as `user_message`; `scope-decompose-reminder.sh` and `skill-suggest.sh` pass with `continue:true` and a note. This event has no model-visible channel, so the notes are addressed to **you** |
| `sessionStart` | — | ❌ | ✅ | `session-init.sh` → `additional_context` (session dirs, prior session files on resume, stale-worktree prune); session state keyed by `session_id`/`conversation_id` the way the guards key it |
| `sessionEnd` | — | ❌ | ✅ | `session-end.sh` (archive, prune), `release-agent-claims.sh`, `handoff-reminder.sh` (reminder on stderr from a `~/.cursor/worktrees/…` checkout). Cursor documents no output for this event; none is printed |
| `stop` | — | ✅ | ✅ | `check-done.sh`, the definition-of-done reminder — on stderr (stdout is the no-op `{}`), never as `followup_message` |
| `preCompact` | — | ✅ | ✅ | `precompact-snapshot.sh` writes `.dev-files/compaction/latest.md` before context is lost |
| `subagentStop` | — | ✅ | ✅ | `subagent-handoff-check.sh` warns when a subagent finishes under an active objective with no handoff, or a `completed` one with no validation — as `user_message` and on stderr, never as `followup_message` (the event's only documented output, which Cursor would auto-submit as your next message) |
| `workspaceOpen` | — | ❌ | ✅ | `cursor-workspace-open.sh` → `{"pluginPaths": […]}` from `SUPERPOWERS_CURSOR_PLUGIN_PATH` (colon-separated absolute plugin checkouts); `[]` otherwise. The route to auto-load a checkout of this plugin without a marketplace install |
| `subagentStart` | ✅ | ✅ | ❌ | `cursor-agent-tools-guard.sh` would **deny every spawn** under an active frame as written (no `tool_name` on this payload); a spawn-time deny needs its own branch keyed on `subagent_type` + `tool_call_id`, de-duplicated against the `preToolUse` Task push |
| `postToolUseFailure` | — | ✅ | ❌ | Observation point (`error_message`, `failure_type`, `is_interrupt` → `additional_context`); available, nothing needs it yet |
| `beforeMCPExecution` · `afterMCPExecution` | ✅ / — | ❌ | ❌ | `preToolUse` already fires for MCP tool calls; wiring this too would double-judge the same call |
| `beforeReadFile` · `beforeTabFileRead` | ✅ | ✅ / ❌ | ❌ | This plugin makes no guarantee about *reads*. Every read-only agent is supposed to read |
| `afterShellExecution` · `afterFileEdit` · `afterTabFileEdit` · `afterAgentResponse` · `afterAgentThought` | — | mostly | ❌ | Observational, no output. Nothing here needs them; each is a process spawn per event |

Not ported: `capture-task-slug.sh` — on Cursor `enforce-worktree-edits.sh` creates the
worktree at the first write, and Cursor's own `--worktree`/cloud-VM isolation covers the
rest. `docker-guard.py` stays Claude-only (below).

### What runs where: cloud agents

Cloud agents run 14 of the 21 events and **do not load user-level hooks**. Of the ten events
wired here, `preToolUse`, `postToolUse`, `beforeShellExecution`, `beforeSubmitPrompt`, `stop`,
`preCompact` and `subagentStop` fire in a cloud agent; `sessionStart`, `sessionEnd` and `workspaceOpen` do
not. So a cloud agent keeps every guard, the `/goal` lint and both prompt reminders, but gets
no session lifecycle: no session-files directory from `session-init.sh` (the first write still
creates the worktree), no archive/prune/claim-release at the end, and no `pluginPaths`
injection. Set the `GITHUB_TOKEN` plugin variable the same way in both cases.

**One guard is deliberately Claude-only.** `docker-guard.py` is Python and writes its Claude-shaped
response directly rather than through `hooks/lib/hook-output.sh`, so it is not portable as written.
It is the one `PreToolUse` guard a Cursor install does not get.

## Rules are declared, not discovered

The manifest points `rules` at `./.cursor/rules/` on purpose. Cursor's automatic component
discovery falls back to a default `rules/` folder when the field is omitted — and in this
repo `rules/` is the **canonical markdown** (plus a `README.md`), not the 13 purpose-built
`.mdc` files with Cursor frontmatter.

So an omitted field would not have meant "no rules". It would have meant the wrong ones:
canonical `.md` shipped in place of the `.mdc` mirror, a README loaded as a rule, and the
five rules that exist **only** as `.mdc` — `commit-conventions`, `hooks-guide`,
`plugin-structure`, `skill-frontmatter`, `skills-guide` — never shipping at all.

Both halves of that are silent, so `tests/test-static.sh` asserts the declaration rather
than leaving it to a comment.

**The same trap applies to `hooks`.** A Cursor plugin's `hooks` component has the identical
discovery behaviour: it defaults to `hooks/hooks.json` and expects **Cursor's** camelCase
event format (`preToolUse`, `beforeShellExecution`, `sessionEnd`). This repo's file at that
exact path is Claude's **PascalCase** format, so discovery would find it and yield no usable
events. That is why the manifest declares `platforms/cursor/hooks.json` explicitly — a
Cursor-format file, with no `settings.json` involvement — and why
`tests/test-cursor-hooks-bundle.sh` asserts the declaration.

## Verify

```bash
jq empty .cursor-plugin/plugin.json
jq -e '.variables.properties.GITHUB_TOKEN' .cursor-plugin/plugin.json   # the plugin variable is declared
jq -e '.mcpServers.github' platforms/cursor/mcp.json                     # the Cursor MCP file
bash scripts/build-manifests.sh . --check                               # manifest and MCP file match their sources
bash scripts/doctor.sh .
```

In Cursor:

1. Open the command palette and confirm the toolkit's skills are listed.
2. Invoke one by name — *"use the targeted-debug skill"*.
3. Confirm the `.cursor/rules/*.mdc` entrypoint is active in a chat in this project.

## Update

With **Auto Refresh** enabled, Cursor picks up repo pushes on its own. Otherwise, refresh the
marketplace from the Plugins dashboard and reinstall. A version bump is not required for
refresh, but it is what tells you which build you have:

```bash
jq -r .version .cursor-plugin/plugin.json
```

## Uninstall

Remove the plugin from the Cursor Plugins dashboard, then remove the imported marketplace if
you no longer want it. Project-level `.cursor/rules/` and `.cursor/hooks.json` are files in
your repo — delete them separately if you added them by hand.

---

## Machine-level setup

The plugin install covers this repo. Global rules in `~/.cursor` are a separate, optional
step:

```bash
bash scripts/setup.sh plan  --targets cursor    # writes nothing
bash scripts/setup.sh apply --targets cursor
bash scripts/setup.sh remove --targets cursor
```

| Module | Writes | What it does |
|---|---|---|
| `rules` | `~/.cursor/rules/tamirs-superpowers.mdc` | Renders `core/global-rules.md` as a global Cursor rule |
| `cli-config` | `~/.cursor/cli-config.json` | Merges one conservative `permissions.allow` fragment |

The allow fragment is read-only shell inspection (`ls`, `git status`, `git log`, `git diff`)
plus the three GitHub domains the shipped skills fetch. It is deliberately **not** a
mechanical translation of the Claude allow-list: Cursor's `Shell()`/`Read()`/`Write()`/
`WebFetch()`/`Mcp()` syntax does not map one-to-one onto Claude's `Bash()` patterns, and a
guessed translation would be a security claim this repo cannot back.

Not touched, on purpose: **`permissions.deny`** — in Cursor deny beats allow, so an
installer able to widen it could lock you out of your own tool — and `~/.cursor/hooks.json`,
which no module reads or writes, so hook wiring written by other tools survives.

`plan` writes nothing and is the default when there is no terminal, so a hook or CI run can
never adopt anything silently. `apply` shows a diff and asks per change, defaulting to
**No**. Re-running is a no-op — idempotence is a content comparison. Full reference:
[setup](../setup.md) · [platform setup](../platform-setup.md).

## Capabilities and limitations

| Capability | Status | Notes |
|---|---|---|
| skills | native | since desktop 3.22.7 pin; pin as **Custom Mode** (2026-08-19) via ⌥⏎ / Alt+Enter from `/` |
| subagents | native | declared capability; cloud subagents can use **isolated VMs** (2026-08-19) |
| slash commands | partial | 26 generated into `.cursor/commands/`, one per user-invocable skill; declared in the manifest. `partial` because no live Cursor run has confirmed they appear under `/` |
| MCP | native | generated `platforms/cursor/mcp.json`, declared in the manifest; the github token is the `GITHUB_TOKEN` plugin variable a team admin sets under Plugins → Configure; an individual account has no Configure entry, so the server stays off |
| git · shell · GitHub CLI | native | `gh` is an optional host dependency everywhere |
| auto-invocation | partial | CLI sticky skills + Custom Modes; description-based selection across all surfaces is unverified — **name the skill** or pin a mode |
| hooks | partial | **Cursor-format plugin hooks DO run**, from `platforms/cursor/hooks.json`, declared in the manifest. Claude-shaped hooks (`hooks/hooks.json`) still do not — Cursor never reads a plugin's own `hooks.json`, which is why the bundle sits at a declared non-default path. 10 of Cursor's 21 events are wired (`workspaceOpen`, `sessionStart`, `sessionEnd`, `beforeSubmitPrompt`, `preToolUse`, `beforeShellExecution`, `postToolUse`, `stop`, `preCompact`, `subagentStop`) with `failClosed` on the safety tier; still `partial` because `subagentStart` is unwired, cloud agents get no session lifecycle, and the lifecycle port has had no live run |
| worktree isolation | emulated | The skill runs `git worktree` itself; no hook automation |
| parallel subagents | partial | Cloud swarm on isolated VMs (2026-08-19); local concurrency unmeasured |
| background tasks · structured questions · session transcripts | unknown | Not measured — treated as unavailable, with stated fallbacks |
| statusline · artifacts | unsupported | Cosmetic and absent, respectively |
| extension install | unknown | The CLI changelog documents installing plugins from a git URL (`agent plugin marketplace add <git-url>`); a plugin marketplace source, not a Gemini-style extension, and not run here |

### Working tips (3.31 → 2026-12-07; desktop 3.28.7 validated / 3.34.14 reviewed; CLI 2026-12-05)
- **Multiplayer Agents (2026-12-07):** shared-surface Cloud Agents run as **team service accounts** and **do not load personal skills** (`~/.cursor/skills`) or personal secrets. For Slack/Teams/GitHub multiplayer steering of workflows that need this plugin, install it from the **team marketplace** (or environment plugin paths) — do not rely on personal sync. Enable **Team Followups** ([changelog](https://cursor.com/changelog)).
- **Desktop 3.34.14 (download API 2026-12-13):** advance `latest_known` / `reviewed_through` only; `validated_against` stays **3.28.7** until hooks are re-run on this build. IDE + Agents Window notes still through **3.31**.
- **CLI / Grok Build through 2026-12-05:** unified Grok Build 2.x notes include `.cursor/rules/*.mdc` frontmatter loading and clearer MCP team-policy failures ([CLI changelog](https://cursor.com/docs/cli/changelog)).
- **Voice Chat with Agents (2026-11-06):** realtime two-way voice in the Agents Window, IDE, web, and Cursor for iOS (Grok Voice). **Not** dictation (former Voice Mode; Cmd+Shift+Space). No plugin/hook change — host UX only. When a voice call is live, agents use `SendToCall` for short spoken updates; otherwise keep answers in chat ([changelog](https://cursor.com/changelog)).
- **Build Live Apps (2026-11-05):** Cloud Agents can scaffold + `publish-app` Cursor-hosted apps (SSO, secrets, security review). Orthogonal to this skills/hooks plugin — do not confuse with plugin marketplace install ([changelog](https://cursor.com/changelog)).
- **Desktop 3.33.23 (historical):** prior reviewed_through before 3.34.14. IDE + Agents Window notes publish through **3.31** (no 3.32 section yet). **3.31** fixes Session Start hooks (incl. imported Claude Code hooks with separate argv) for a window's first chat — relevant because this plugin ships Claude hooks that Cursor can import; pending agent diffs no longer touch files on reopen; Voice settings can disable voice chat; broken `mcp.json` shows file+line. **CLI 2026-11-19:** Linux keyring login; update SHA-256 checks; rules with YAML comments in frontmatter apply correctly (safe for `.cursor/rules` / generated `.mdc`). Hook `tool_use_id` correlation already shipped; `parent_agent_name` (3.29) still not adopted.
- **`cursor-agent` 2026.12.10 (live run 2026-12-13, `--plugin-dir`):** `sessionStart` fires, and the guards decide. In a git checkout a write is sent to a worktree, a lockfile write is denied, and `echo x > yarn.lock` is denied before it runs. Four payload facts came out of the run, and the guards handle each of them since the fix that followed:
  - The first `preToolUse` of a shell call has `cwd: ""`, and hooks run from the plugin's own directory. Relative targets now resolve against `workspace_roots[0]`.
  - Every edit-tool write is preceded by a `preToolUse` named `Read` with the target's `file_path`. That `Read` used to be judged as a write, so the deny said `(via: Read)`. It now passes, and the `Write` after it is judged.
  - `beforeShellExecution` puts `command` and `cwd` at the top level. The guard wired to it used to find no tool there and judge nothing; it now judges the command.
  - `cursor-agent` also runs the hooks of a Claude Code install of this plugin, so every guard used to run twice. Every copy still judges the call, and the agent now reads each deny once.
  - A stale copy under `~/.cursor/plugins/local/tamirs-superpowers` with no `hooks/` folder makes the fail-closed guards block every write. Delete it, or refresh it as shown in [Trying a checkout without the marketplace](#trying-a-checkout-without-the-marketplace).
- **Desktop 3.28.7 (live run 2026-11-04, no release notes published):** a `beforeShellExecution` `ask` is an approval card in Auto-Review, Allowlist and Run Everything; in Allowlist mode the card shows the command but not the hook's reason. A `preToolUse` `ask` is not enforced, and the CLI runs an ask unprompted under `--yolo`. A host fact only: since 6.0.0 no hook in this plugin answers `ask` — its guards allow or deny.
- **Agent SDK (2026-10-20):** Cursor shipped a GA **Agent SDK** (`npm i -g @grok/agent-sdk`; package was `@cursor/bdk` / `@cursor/agent-sdk`) — agents-as-code with `instructions.md`, typed `tools/`, `skills/`, MCP connections, channels, and evals ([docs](https://cursor.com/docs/agent-sdk)). **Not** the Claude Code Agent SDK mentioned in Claude host notes. Cursor Cloud also ships host skills (`agent-sdk-create-agent`, `agent-sdk-evals`, …) that are **not** bundled by this plugin. Prefer Cursor Automations for schedule/event bots without typed tools; graduate to Agent SDK when you need versioned evals / hill-climbing. This plugin stays skills/hooks/rules — no Agent SDK project required for install.
- **CLI changelog through 2026-11-19:** dashboard **prompt hooks** now run as prompts in the CLI (empty command hooks skipped); Linux sandbox `"privateTmp": true` with `readBoundary: "workspace"`; `CURSOR_LOGIN_SHELL=0` skips login profiles that rewrite `PATH`; MCP tool-description search matches description words; self-hosted workers use `--mint-scm-token` (replaces `--mint-github-token`). Optional for this plugin — document only unless a Cloud/self-hosted worker recipe needs them ([CLI changelog](https://cursor.com/docs/cli/changelog)).
- **Desktop 3.25 – 3.27 (IDE release notes):** 3.25 flags a skill that goes past the Agent Skills limits in **Customize > Skills** (this plugin's longest description is 738 of 1024 characters and its longest body 452 lines, so none trips it); 3.26 makes `/` open the skill and command picker and treats a `CLAUDE.md` that mirrors `AGENTS.md` as one file (this repo's two differ); 3.27 hands hook scripts a `parent_agent_id` for subagents, which is not adopted because `tool_use_id` / `parent_tool_call_id` correlation already attributes them and the payload was not captured live. **3.29** also adds `parent_agent_name` (subagent type / custom mode name) beside `parent_agent_id` — still not adopted for the same reason; revisit if a hook needs the human-readable parent type without a Task tool_use_id map.
- **Desktop 3.24.12 (2026-10-10/11 stable):** IDE notes add **hook `tool_use_id`** correlation (shell/MCP hooks match `preToolUse`) and always-on **`transcript_path` / `CURSOR_TRANSCRIPT_PATH`** — this plugin's `cursor-agent-tools-guard.sh` now keys subagent allowlists on Task `tool_use_id` + child `parent_tool_call_id`. **Auto-review** asks before risky recursive/force/wildcard/mirror deletes whose targets could resolve differently than written. Cloud agents recognize **OOM kills** (memory limit reported). MCP OAuth can complete via a **Cursor-hosted callback** when local redirect URLs are rejected. Large worktree cleanups can OOM the main process — if heap climbs after launch, set `"cursor.worktreesGlobalMaxSizeGb": 0` and `"cursor.worktreeCleanupIntervalHours": 500` (Cursor staff workaround, forum 2026-10-11).
- **Desktop 3.23.12 (2026-10-01):** team/org **MCP allowlists** — keep the bundled `github` MCP (and any Team MCP) on the org allowlist after upgrade; Origin MCP endpoint is `api.origin.cursor.com/mcp`. Prefer **service tokens** for Automations that install/update this plugin. **Required** team-marketplace plugins removed — install modes are Default Off / Default On + groups only.
- **Security Review + Rollouts (2026-09-23):** Teams/Enterprise bots from [Automations](https://cursor.com/automations) ([Security Agents docs](https://cursor.com/docs/security-agents)). Security Review posts exploitable-bug findings on ready PRs (drafts skipped; Bugbot keeps style). Run Cursor's `/review-security` or `/review` before push — complements this plugin's `security-reviewer` agent (in-session role) rather than replacing it. **Rollouts** monitors deploy health per environment after merge; optional for this public plugin (no product deploy). [Changelog](https://cursor.com/changelog/rollouts-and-security-reviewer).
- **Projects (2026-09-10)** — Cursor **Projects** (left nav) suit multi-week / multi-agent work. A **coordinator** plans and delegates (does not write code); **shared context** files sync across cloud and local agents; **subscriptions** can watch Slack, schedules, or all PRs. Use a Project when validating this plugin across a long refactor or multi-PR initiative; keep ordinary `/diagnose-refusal` / one-shot skill runs in a normal Agent chat. Projects compose with (do not replace) Cloud Agents, Custom Modes, and Self-Hosted Machines ([changelog](https://cursor.com/changelog)).
- **CLI persistent sessions (2026-11-19)** — keep a long `agent` validation / `make validate` session alive across disconnects with `agent persist`, `/detach`, and `agent persist attach` ([CLI changelog](https://cursor.com/docs/cli/changelog)). Useful for cloud-headless and overnight plugin checks; prefer over killing the client mid-run.
- **Self-Hosted Machines (2026-09-02)** — Cursor can run Cloud Agent tool execution on **My Machines**, **Team Pools** (dynamic scale + hibernation), or partner sandboxes (AWS Lambda, Coder, Cloudflare, Daytona, Modal, Namespace, Vercel, E2B), with **computer use** on Linux/Mac ([docs](https://cursor.com/docs/cloud-agent/self-hosted)). Inventory workers with `list-self-hosted-workers`. **Not** the same as GitHub Actions `runs-on: [self-hosted]` — this public plugin repo stays on `ubuntu-latest` forever. Prefer managed Cloud Agents for validation; self-hosted only when private network / custom hardware requires it.

- **Start from scratch / no SCM (2026-08-27)** — Cloud Agents can begin without a connected GitHub repo: pick **Start from scratch**, prompt immediately, then **Create repo** to save into Origin (private/internal). Use **browser port-forward preview** (design mode) while the agent runs; optional **Vercel publish** for a live URL. GitHub remains canonical for marketplace installs and CI.

- **Custom Modes (2026-08-19)** — from `/`, pick a skill and press ⌥⏎ (Mac) or Alt+Enter (Windows) → **Use as Mode**. The skill stays pinned for the chat. Prefer this for `repo-standards`, `targeted-debug`, `platform-sync`, or any long playbook instead of re-invoking each turn.
- **`/goal` + steering (2026-08-19)** — give a long-lived objective with `/goal` (pair with a Custom Mode). Follow-ups now wait for the next tool call instead of cutting mid-action; type a follow-up and Send, or press ⏎ twice. Cloud Agents also expose native **CreateGoal** / **UpdateGoal** tools for the same long-lived objective pattern. CLI Aug 11 steer/`/goal` notes still apply for `agent` runs.
- **Subscriptions (Cloud Agents, 2026-08-19)** — agents can wake on PR events, Slack threads, or schedules; agents auto-subscribe to PRs they create and drive CI/review comments. Useful for unattended plugin validation Automations.
- **Subagents on their own machines (2026-08-19)** — cloud subagents get isolated project copies. Prefer for collision-free `make validate` / swarm checks.
- **Origin (2026-08-17)** / **Builds (default 2026-08-17)** — GitHub remains canonical for marketplace installs and CI; Origin is optional mirror. Confirm Cloud environments have a recent successful Build.

**The one to internalize:** on Cursor the safety guards now fail closed, but a hook is not a
sandbox — the same rules are enforced in CI, which is where they actually bind.

Source of truth: [`core/capabilities/platforms.json`](../../../core/capabilities/platforms.json).
Comparison: [platform differences](../platform-differences.md).

---

<p align="center"><a href="https://github.com/Tamircohen28">Have a Question?</a>&nbsp;·&nbsp;<a href="https://github.com/Tamircohen28/tamirs-superpowers/issues/new/choose">Open an Issue</a></p>
