# Install — Codex CLI

**Platform:** Codex. **Surface:** Codex CLI — registry id `codex`. Everything on this page,
install commands and capability table alike, was measured on the CLI. Codex's other surface,
the **Codex IDE extension**, is **unverified**: this repo has never installed the plugin or
invoked a skill there, so it has no install guide and no capability claims in either
direction. See [platform differences](../platform-differences.md#unverified-surfaces).

Skills require Codex **0.40+**; the manifest `hooks` field requires **0.147.0+**. An earlier direct CLI
validation on **0.172.0** — a live `codex` run on 2026-11-24 — installed this plugin through a local
marketplace and a recording probe received `SessionStart` and `UserPromptSubmit` with the fixtures'
payload keys (see [Measurement status](#measurement-status)), as the 0.166.0 run of 2026-11-01 did; the 0.163.0 run of 2026-10-17 installed this plugin through a
local marketplace, fired every hook in the generated `platforms/codex/hooks.json` on its event
and captured the payloads into `tests/fixtures/codex/` (see [Hooks on Codex](#hooks-on-codex)).
An earlier live run on 0.156.0 (2026-09-23) confirmed the install preserves the plugin's
executable `.sh` files, hooks file, agent definitions and every `SKILL.md`. The official
release delta is reviewed through **0.180.0**, which is the version tracked by `.codex-version`,
and 0.177.4 got a live run on 2026-12-13: the plugin installs from a local marketplace, its hooks
file loads, `SessionStart` fires, and `tests/hooks/test-codex-contract.sh` passes 98/0.

**Codex 0.180.0** (2026-12-31): the plugin installs from a local marketplace as 6.7.4, enabled, with all 30 skills and identical hooks; the 98 hook-contract tests pass. This run did not exercise a real model turn or hook firing. From 0.180.0 eligible `workspace-write` sessions use automatic approval review unless you chose a reviewer or a managed policy sets one. No adapter change is needed.

**Codex 0.179.0** (2026-12-22): local marketplace installation and listing confirmed version 6.6.1, enabled, with all 30 skills and byte-identical generated hooks; the 98 hook-contract tests pass. This run did not exercise a real model turn or hook firing. In 0.178.0 the JSON event stream includes additional tool and subagent events, and 0.179.0 restores tools after temporary MCP startup failures and requires a separate approval to retry outside the sandbox. No adapter change is needed.

**Codex 0.176.0+ notes.**

- **Skill descriptions are no longer shown to the model by default** ([openai/codex#65812](https://github.com/openai/codex/pull/65812)).
  The skill catalog keeps each skill's name and path only, so Codex picks this plugin's skills from
  their names and from the trigger table in `AGENTS.md`. To give the model the descriptions again, set
  this in your Codex config file (`config.toml` under `CODEX_HOME`):

  ```toml
  [features]
  omit_skill_descriptions = false
  ```

- **Approval requests go to you by default** ([openai/codex#66480](https://github.com/openai/codex/pull/66480)).
  A headless `codex exec` run therefore rejects every approval request it receives. Set
  `approvals_reviewer="auto_review"` or `approval_policy="never"` for an unattended run.

---

## Install

```bash
codex plugin marketplace add Tamircohen28/tamirs-superpowers
codex plugin add tamirs-superpowers@tamirs-superpowers
```

Codex resolves [`.agents/plugins/marketplace.json`](../../../.agents/plugins/marketplace.json)
and then the Codex manifest
[`.codex-plugin/plugin.json`](../../../.codex-plugin/plugin.json), generated from one
source by `scripts/build-manifests.sh` ([manifests](../../engineering/build-and-release/manifests.md)).
Codex **0.147+** would also read an Agent Plugins `plugin.json` at the repository root —
but, measured on 0.163.0, a plugin that carries one has every hook source emptied before
any hooks path is read (see [Measurement status](#measurement-status)), so this repository
deliberately has **no root `plugin.json`**: the Agent Plugins manifest lives under
`platforms/agent-plugins/` and ships only at the root of the `agent-plugins` release
tarball. Skills come from the canonical `skills/` tree, listed as seven roots in the
manifest. Hooks come from the **generated**
[`platforms/codex/hooks.json`](../../../platforms/codex/hooks.json), not from
`hooks/hooks.json` — see [Hooks on Codex](#hooks-on-codex). MCP servers are declared by
the manifest's `mcpServers` pointing at [`.mcp.json`](../../../.mcp.json) — never
[`.codex/config.toml`](../../../.codex/config.toml), which holds Codex runtime settings
only and says so itself at its line 11.

**This is the only install route.** The public OpenAI plugin directory refuses packages
with lifecycle hooks and limits local stdio MCP to approved partners; this plugin ships
both, so it is distributed through this self-hosted marketplace and nothing else.

### The github MCP server on Codex

Neither Codex manifest can carry a credential. The root `mcp.json` follows Agent Plugins
1.0, which expands only `${PLUGIN_ROOT}`/`${PLUGIN_DATA}` and defines no credential
mechanism, so it passes no `env` at all; the overlay's `.mcp.json` uses Claude's
`${user_config.github_token}`, which Codex is not documented to expand. Either way the
server starts only if `GITHUB_PERSONAL_ACCESS_TOKEN` reaches `scripts/github-mcp.sh`
from the host's environment, and it refuses to start, with a clear message, when it does
not. How to hand a plugin server an environment variable on Codex is not documented and
has not been verified here; the rest of the plugin does not need the server.

Codex also reads the repo's root [`AGENTS.md`](../../../AGENTS.md) as project instructions.
That file is a **thin entrypoint** into the canonical rules under
[`rules/`](../../../rules/README.md) — it is deliberately not the whole policy source.

### Codex 0.148–0.152 notes

Codex 0.148 added asynchronous command hooks and MCP-tool hook actions. This repo does not
copy those fields into the shared cross-target hook bundle: doing so without a host-specific
split could change Claude/Cursor behavior. Adopt them only in a Codex-specific hook surface
once there is a concrete workflow to replace.

Codex 0.149 adds the interactive `codex agents` dashboard and `codex queue`. For local
multi-agent work, prefer those native controls to ad-hoc terminal/session bookkeeping when
they fit the workflow: `codex agents` is the host-native overview, while `codex queue` can
send follow-up guidance to an existing local or remote session. `/cd`, `/pwd`, and `/cwd`
are also available for TUI workspace navigation, and `codex doctor` now diagnoses endpoint
protection, network/proxy, desktop-app, and update-connectivity problems. These are host
capabilities; no plugin-manifest migration is required.

Codex 0.149.1 adds `codex exec --thread-source <SOURCE>` so automation callers can classify
new and forked threads, plus no-follow filesystem/sandbox correctness fixes. This toolkit
does not wrap `codex exec`, so it does not invent a source label on behalf of callers; use
the native flag in Codex-specific automation when provenance is useful.

Codex 0.150 adds native `@` task references, better task naming/copy ergonomics, and an
`Interrupt` hook that can invoke a command or MCP handler when a top-level turn is
interrupted. The `Interrupt` hook is valuable, but it should land only in a Codex-specific
hook declaration so it cannot change Claude/Cursor lifecycle behavior. Codex 0.150 also
hardens untrusted-project instructions, permissions, remote MCP startup/auth, credential
redaction, and sandbox behavior; those fixes are host-side.

Codex 0.151 adds a configurable grace period for optional MCP tool discovery and lets
extensions inspect or replace MCP tool results before those results reach the model. It also
improves per-repository plugin catalog configuration and reports invalid project marketplaces
without hiding valid plugins. Use the new MCP-result interception only if a future
Codex-specific extension actually needs result transformation; do not add a wrapper merely
to consume the capability. Likewise, tune optional-MCP discovery grace only from measured
startup behavior.

Codex 0.152 allows package-style MCP server names containing `:`, `@`, `/`, and `.`, adds a
per-tool `output_token_limit` setting, and lets app-server clients configure long
`thread/shellCommand` timeouts. Prefer these native MCP controls over custom name-normalizing
or output-truncation wrappers when a Codex-specific MCP setup needs them. The planning tool
is now opt-in (`tools.update_plan.enabled = true`); this repo does not depend on it, so no
config change is needed. Codex 0.152.1 is a Guardian policy-correctness fix with no plugin
migration.

### Codex 0.153–0.155 notes

Codex 0.153 gives the plugin CLI remote-marketplace `list`, `install`, and `remove` — the same
install path the commands above use. It also adds `tui.auto_recap`, Vim undo/redo, TUI
reconnection after an app-server drop, and a disabled-by-default
`features.context_management.experimental_mode`. All host-side; no manifest migration.

Codex 0.154 matters most here for one line: **existing sessions now pick up newly installed
plugin tools and refresh skills *and hooks* after an out-of-process plugin upgrade or
rollback.** Because Codex records hook trust against a content hash, a refresh that changes a
hook's content resets that hook to needing review — so the untrusted-by-default gate described
under [Verify](#verify) applies *after* an update, not only at first install. Re-check hook
trust after `codex plugin add` picks up a new version. Codex 0.154 also removes the deprecated
`codex mcp-server` entry point, which this repo never referenced (MCP is declared through the
plugin manifest's `mcpServers` field), and adds experimental worktree support via `--worktree`
and `/worktree`.

Codex 0.155 extends that with worktree ownership detail and confirmed deletion of clean managed
worktrees, plus task hiding/archiving/deletion in the agents overview. **This repo's
`worktree isolation` row stays `emulated` regardless**: the skill runs `git worktree` itself,
and the native feature is experimental and lives outside the plugin manifest — adopting it
would be a Codex-specific surface, not a change to the shared hook bundle. Codex 0.155 also
adds Touch ID user verification for MCP requests in local TUI sessions on supported Macs, and
makes MCP servers report expired OAuth credentials accurately with reconnect guidance; both are
host capabilities needing no config here. Its daemon work — configurable update schedules,
`codex app-server daemon update`, and saved-thread/active-goal recovery across daemon restarts
— is likewise host-side.

Approval and sandbox hardening across 0.154–0.155: startup no longer runs workspace-controlled
`PATH` helpers before trust is established, the macOS sandbox blocks terminal input injection,
Windows process escapes from restricted WSL sandboxes are blocked, and brokered shell snapshots
are hardened against credential exposure.

Codex 0.155.1 is a single bug fix: new local TUI sessions leave reasoning summaries disabled by
default again, fixing request rejection by providers that do not support them. Explicit
reasoning-summary settings are still respected. If you point Codex at such a provider, this is
the release you want.

These notes are derived from the official OpenAI release notes for `rust-v0.153.0`,
`rust-v0.154.0`, `rust-v0.155.0`, and `rust-v0.155.1`. Those four were reviewed from release
notes only. A live `codex` **0.156.0** run has since been performed — see the validation note
at the top of this page — so direct CLI validation is no longer 0.146.0.

## Verify

```bash
jq -e '.hooks' .codex-plugin/plugin.json               # fallback overlay: same pointer
jq -e 'has("modules") | not' platforms/codex/hooks.json  # the generated file has no modules key
jq empty .agents/plugins/marketplace.json
jq -e '.mcpServers.github' mcp.json                     # MCP on the Agent Plugins route
bash scripts/build-manifests.sh . --check               # every manifest matches its sources
bash scripts/build-codex-hooks.sh . --check             # the Codex hooks file matches hooks/hooks.json
bash scripts/doctor.sh .
```

In a Codex session, invoke a skill by name — *"use the repo-standards skill"* — and confirm
it loads. Codex's slash-command surface has not been verified against these skills, so
naming is the reliable form.

**Hooks ship untrusted by default — a clean install does not mean hooks are live.** A
non-managed hook (which includes every hook a plugin bundles) is skipped until a human
reviews and trusts its exact current definition; installing or enabling this plugin does not
trust its hooks automatically. When any hook needs review, Codex shows a startup consent
prompt with the choice to review the hooks, trust all and continue, or continue without
trusting — so this isn't something you have to know to go look for. Trust is recorded per
hook against its content hash (see `trusted_hash` under Machine-level setup, below); editing
a hook resets it to needing review. Confirm current state through that same hooks review
surface, which lists each hook with its trust/enabled state — note trusted and enabled are
separate: a hook can be trusted and still disabled. Codex's own docs also describe a `/hooks`
command for this; take that spelling from the docs rather than as independently verified here.
Do not treat a clean `bash scripts/doctor.sh .` run above as proof hooks are live — it
validates the manifest, not hook trust state. (Not verified against a live `codex` run —
based on Codex's docs and source.)

## Hooks on Codex

**Codex loads hooks from the generated `platforms/codex/hooks.json`, not from
`hooks/hooks.json`.** Codex's hooks-file parser accepts exactly two top-level keys,
`description` and `hooks`, and rejects a file with any other — and the Claude file has
carried a top-level `modules` key (the mod loader) since plugin 4.10.0. That is a
source-read finding, not a live run, but either way a Codex manifest pointing at the
Claude file loads **no** hooks. So both Codex manifests point `hooks` at a copy that
`scripts/build-codex-hooks.sh` generates from the Claude file, which **replaces** Codex's
default discovery rather than adding to it. Three things are removed on the way:

| Removed | Why |
|---|---|
| the `modules` key | Codex rejects it and runs no mod |
| `Notification`, `DirectoryAdded`, `WorktreeCreate`, `WorktreeRemove`, `StopFailure` | no Codex equivalent — the file declares only hooks that can fire, so a `/hooks` review shows only real ones |
| `onFailure` on `SessionEnd` and async hooks, or with a value other than `continue`/`block` | Codex 0.173.0+ skips a `SessionEnd`/async hook that carries `block` and fails to parse the whole file on any other value; no hook here is in either case today, so nothing is removed in practice |

**The guards fail closed on Codex 0.173.0 and later.** On Claude Code, `onFailure: "block"`
makes `enforce-worktree-edits.sh`, `guard-sensitive-files.sh`, `protect-other-branches.sh`
and `docker-guard.py` deny the action when the guard itself crashes or times out. Codex
0.173.0 added the same field ([openai/codex#62831](https://github.com/openai/codex/pull/62831)),
so the generated file keeps it on those guards: a guard that cannot start, times out, exits
with anything but 0 or 2, or prints an answer Codex's parser rejects **blocks the tool call**
("PreToolUse hook failed. This hook is configured to block continuation on failure.").
**On Codex 0.172.0 and older the guards are fail-open:** those versions ignore the key (the
hook-handler struct never rejected unknown fields), so the file loads and a guard that fails
lets the action through. A guard that *runs* blocks with a deny on every version. The same
rules are enforced again in CI.

**Re-trust after every update.** Codex records hook trust against each hook's content
hash and skips any hook whose definition changed until a human trusts it again. Every
plugin update that touches a hook — or the generated file — therefore silently disables
that hook on Codex until you open `/hooks` and trust it. Make `/hooks` part of the update
step below, not something you remember after a guard fails to fire.

## Hook contract on Codex

What Codex demands of a hook that Claude Code does not, how each hook this plugin wires
meets it, and what has been measured. The checkable half lives in
[`tests/hooks/test-codex-contract.sh`](../../../tests/hooks/test-codex-contract.sh), which runs
every command in the generated file against Codex-shaped payloads
([`tests/fixtures/codex/`](../../../tests/fixtures/codex/README.md)) with `PLUGIN_ROOT` and
`PLUGIN_DATA` exported the way Codex exports them — no Codex binary needed, so it runs in
`make test-hooks` and CI.

**The generated file.** Codex loads [`platforms/codex/hooks.json`](../../../platforms/codex/hooks.json),
which `scripts/build-codex-hooks.sh` derives from `hooks/hooks.json`, and only that: Codex's
parser accepts exactly `description` and `hooks` at the top level. **Measured on codex-cli
0.163.0 (2026-10-17):** a plugin whose hooks file carries a `modules` key gets the error item
`failed to parse plugin hooks config …/hooks/hooks.json: unknown field `modules`, expected
`description` or `hooks`` and **none of that file's hooks run**; the session itself continues.
The generated file wires `PreToolUse`, `PostToolUse`, `SessionStart`, `SessionEnd`,
`UserPromptSubmit`, `Stop`, `SubagentStop` and `PreCompact`. `Notification`, `DirectoryAdded`,
`WorktreeCreate`, `WorktreeRemove` and `StopFailure` have no Codex event; `SubagentStart`,
`PermissionRequest`, `PostCompact` and `Interrupt` exist on Codex but this plugin has no hook
for them, so the generator adds nothing there.

**Guards fail closed on 0.173.0+, open before.** The guards carry `onFailure: "block"`, which
Codex 0.173.0+ honours: a guard that crashes, times out, exits with an unexpected code or answers
in a shape Codex rejects blocks the tool call. Older Codex ignores the key and lets the call
through. **Measured on codex-cli 0.175.0 (2026-12-10)** against a local mock model endpoint (no
credential): with this plugin installed, an ordinary `exec_command` ran and a `docker run` call
came back `Command blocked by PreToolUse hook: BLOCKED by docker-guard: …`; a probe `PreToolUse`
hook naming a missing binary blocked the call with `onFailure: "block"` and let it run without.
A guard that *runs* still blocks: Codex honours
`hookSpecificOutput.permissionDecision: "deny"` with a non-empty `permissionDecisionReason`,
which is what `enforce-worktree-edits.sh`, `guard-sensitive-files.sh`,
`protect-other-branches.sh` and `docker-guard.py` emit, and `exit 2` with the reason on stderr.
Codex *rejects* a `PreToolUse` answer of `permissionDecision: "ask"`, legacy
`decision: "approve"`, `continue: false`, `stopReason`, `suppressOutput`, or `allow` without
`updatedInput`, or any key its output struct does not declare — a rejected answer is reported as
a hook failure. Without `onFailure` **the tool call proceeds**, so a guard answering in one of
those shapes would look installed and guard nothing; with the guards' `onFailure: "block"` on
0.173.0+ it blocks every call the guard matches, ordinary ones included. The test
asserts that no wired guard answers in any of them, and that the guards still deny an
`apply_patch` write to a lockfile while allowing an ordinary one. `apply_patch` is Codex's edit
tool; it matches the `Edit|Write|…` groups by Codex's own alias rule and its payload is
`tool_input.command` holding the patch envelope, which
[`hooks/lib/write-targets.py`](../../../hooks/lib/write-targets.py) parses. One gap: the
`PostToolUse` hooks keyed on `tool_input.file_path` (`plugin-reload-reminder.sh`,
`validate-report-links.sh`) never see an `apply_patch` target and are silent on Codex.

**Stop hooks print JSON.** A `Stop` or `SubagentStop` hook that exits 0 "must print JSON;
plain text is invalid". `check-done.sh` and `subagent-handoff-check.sh` therefore answer
`{}` through `hook_stop_ok` on every exit-0 path (the reminder stays on stderr); on Claude Code
`{}` means "no decision", exactly what the old bare exit meant. The test pins both the busy and
the silent paths.

**Dialect detection.** `hooks/lib/hook-output.sh`'s `hook_detect_platform` sets
`HOOK_PLATFORM=codex` when `PLUGIN_ROOT` or `PLUGIN_DATA` is exported — Codex's documented,
Codex-specific extension, beside the `CLAUDE_PLUGIN_ROOT`/`CLAUDE_PLUGIN_DATA` it also sets for
compatibility; Claude Code exports only the latter pair and Cursor expands neither — falling back
to a `turn_id` key in the payload. Measured on 0.163.0: a plugin hook's environment carried
`PLUGIN_ROOT`, `PLUGIN_DATA`, `CLAUDE_PLUGIN_ROOT`, `CLAUDE_PLUGIN_DATA` and `CODEX_HOME`, and
its working directory was the session `cwd`.

**Trust is bound to a hash.** Codex records trust per hook against its content hash; every
plugin update that changes a hook, or the generated file, silently disables that hook until
`/hooks` re-trusts it. Enabling the plugin does not trust its hooks. `codex exec
--dangerously-bypass-hook-trust` runs them without trust for one invocation (the flag exists on
0.163.0 — see below). Codex also clamps `SessionEnd` and `Interrupt` timeouts to 3 s and reports
the clamp as an error item; the three `SessionEnd` hooks here declare 10–30 s, so on Codex they
get 3 s (the test warns about it; the generator is deliberately left as is until that trade-off
is decided).

### Measurement status

**Re-measured on codex-cli 0.172.0, 2026-11-24** (npm `@openai/codex@0.172.0` into a throwaway prefix, scratch `CODEX_HOME` and `HOME`, no credential, no login), against master 872969a (plugin 6.1.2). `codex plugin marketplace add ./`, `codex plugin list --available --json` and `codex plugin add tamirs-superpowers@tamirs-superpowers` work offline; a recording probe plugin fired `SessionStart` and `UserPromptSubmit` under `codex exec --skip-git-repo-check --ephemeral --dangerously-bypass-hook-trust --json` against a dead local provider, with the fixtures' key sets and the same five plugin environment variables; `tests/hooks/test-codex-contract.sh` 94/0. If you repeat this: `codex plugin add` records `[plugins."<id>"] enabled = true` in `config.toml`, so keep that table when you add a provider, and put top-level keys above every table — otherwise the plugin stays disabled and nothing fires.

**Re-measured on codex-cli 0.166.0, 2026-11-01** (npm `@openai/codex` into a throwaway prefix, scratch `CODEX_HOME`, no credential, no login), against master 7834b92 (plugin 5.1.0). `codex plugin marketplace add ./`, `codex plugin list --available --json` and `codex plugin add tamirs-superpowers@tamirs-superpowers` work offline. A probe plugin with a recording hook, installed from a local marketplace, received `SessionStart` and `UserPromptSubmit` under `codex exec --skip-git-repo-check --ephemeral --dangerously-bypass-hook-trust --json` against a dead local provider; **stdin must be closed (`< /dev/null`) or `exec` waits on it**. The payload key sets equal `tests/fixtures/codex/session-start.json` and `user-prompt-submit.json`, and the hook environment is unchanged. Still not measurable offline: tool-call and `Stop` hooks, which need a completed model turn. Release notes 0.164.0–0.166.0 change nothing this plugin ships: hook approval is bound to plugin contents (it was already hash-bound), and `PreToolUse` hooks now report the local command cwd. The measurements below are the 0.163.0 record.

**Measured on codex-cli 0.163.0, 2026-10-17**, from `npm install -g @openai/codex` into a
throwaway prefix, `CODEX_HOME` pointed at a scratch directory, no credential stored and no login:

- `codex --version` → `codex-cli 0.163.0`. `codex plugin marketplace add ./` on this checkout
  (`{"marketplaceName":"tamirs-superpowers","alreadyAdded":false}`), `codex plugin list
  --available --json` listing `tamirs-superpowers@tamirs-superpowers` at the manifest version,
  and `codex plugin add tamirs-superpowers@tamirs-superpowers` all work offline; the install is a
  full copy of the tree under `$CODEX_HOME/plugins/cache/<marketplace>/<plugin>/<version>/`,
  `platforms/codex/hooks.json` included. There is no `codex plugin validate` or `codex hooks`
  subcommand; `codex features list` reports `hooks … stable true`.
- `codex exec --skip-git-repo-check --ephemeral --dangerously-bypass-hook-trust --json` against
  a dead local provider (`model_providers.<x>.base_url = http://127.0.0.1:9/v1`) starts the
  session and fires `SessionStart` and `UserPromptSubmit` before the model call fails. That is how
  the payloads, the environment and the `modules` rejection above were recorded, with a probe
  plugin carrying one recording hook.
- **The root `plugin.json` disables every hook.** With a probe plugin that is this repo's tree
  renamed, the hooks fired only after the root Agent Plugins `plugin.json` was removed; a root
  manifest without `extensions`, one with `extensions.com.openai.hooks`, and one with both that
  and the overlay's `hooks` all loaded **no hook**. The reason is in `openai/codex`
  `core-plugins/src/loader.rs` at `rust-v0.163.0` (and still on `main`): when the manifest format
  is `AgentPlugin`, hook sources are set to an empty list before `load_plugin_hooks` is ever
  called. Hooks load only for a legacy-format plugin, i.e. one with no root `plugin.json`. So as
  shipped, with the root manifest present, **Codex 0.163.0 runs none of this plugin's hooks**,
  whatever the two Codex manifests point at. **Resolved in 5.0.0:** the repository ships no
  root `plugin.json` (the Agent Plugins manifest is generated under `platforms/agent-plugins/`
  and placed at the root of the `agent-plugins` tarball only), `scripts/check-dist.sh --target
  codex` refuses one, and the Codex route is `.codex-plugin/plugin.json` alone.

**Not measurable offline** (needs a session that completes a turn): `PreToolUse`/`PostToolUse`
firing on a real `apply_patch` call, `Stop`/`SubagentStop` output handling, the `/hooks` review
surface and its hash-bound re-trust, and whether the ten generated `.codex/agents/*.toml` load.

## Update

```bash
codex plugin marketplace update tamirs-superpowers
codex plugin add tamirs-superpowers@tamirs-superpowers
```

Then, in a Codex session, run `/hooks` and re-trust any hook the update changed — see
[Hooks on Codex](#hooks-on-codex). Until you do, that hook does not run.

Check what you have:

```bash
jq -r .version .codex-plugin/plugin.json
```

## Uninstall

```bash
codex plugin remove tamirs-superpowers
codex plugin marketplace remove tamirs-superpowers
```

`.codex/config.toml` is a file in your repo holding Codex runtime settings — it declares no
MCP servers, so there is nothing to remove there. MCP comes from the plugin manifest's
`mcpServers` field pointing at [`.mcp.json`](../../../.mcp.json), which leaves with the plugin.

---

## Machine-level setup

Installing the plugin makes *this repository* usable from Codex. Carrying your global rules
into `~/.codex` is a separate, optional step:

```bash
bash scripts/setup.sh plan  --targets codex     # writes nothing
bash scripts/setup.sh apply --targets codex
bash scripts/setup.sh remove --targets codex
```

| Module | Writes | What it does |
|---|---|---|
| `agents-md` | `~/.codex/AGENTS.md` | Renders `core/global-rules.md` inside `>>> tamirs-superpowers >>>` markers; everything outside them is yours |
| `config` | `~/.codex/config.toml` | Appends a **comments-only** marker block |

Codex loads `~/.codex/AGENTS.md` on its own, so no config key is needed to enable the rules.
Two reasons the block is comments only: under TOML v1.0.0 a bare `key = value` appended at
the end of a file binds to the last `[table]` header rather than the document root, and —
the important one — **the Codex renderer never reads or writes hook entries.**
`config.toml` stores a per-hook `trusted_hash` under `[hooks.state."..."]` that Codex
invalidates whenever a hook's content or path changes; rewriting, reordering, or even
reindenting that table would silently break wiring this installer does not own. Your model,
approval policy, and sandbox settings stay yours.

`plan` writes nothing and is the default when there is no terminal, so a hook or CI run can
never adopt anything silently. `apply` shows a diff and asks per change, defaulting to
**No**. Re-running is a no-op — idempotence is a content comparison. Full reference:
[setup](../setup.md) · [platform setup](../platform-setup.md).

## Capabilities and limitations

| Capability | Status | Notes |
|---|---|---|
| skills | native | since 0.40.0 |
| subagents | partial | Measured on 0.177.4: the ten generated `.codex/agents/*.toml` load as `spawn_agent` roles (`agent_type`), and a spawned role runs with its own instructions and tool limits. Only in a project that commits `.codex/agents/` (`scripts/build-codex-agents.sh`): the plugin install does not deliver them, because the Codex manifest has no agents field |
| hooks | native | via the **manifest `hooks` field** — `.codex-plugin/plugin.json` `hooks` points at the generated `platforms/codex/hooks.json`: the Claude file minus its `modules` key and five events (see note below). Guards keep `onFailure: "block"`: fail-closed on Codex 0.173.0+, fail-open on older Codex; re-trust in `/hooks` after every update |
| MCP | native | via the manifest: `.codex-plugin/plugin.json` `mcpServers` → `./.mcp.json` — not `.codex/config.toml`, which is Codex runtime settings only. Neither file can carry the github token; see [the github MCP server on Codex](#the-github-mcp-server-on-codex) |
| plugin marketplace | native | |
| shell · git · GitHub CLI | native | |
| worktree isolation | emulated | The skill runs `git worktree` itself |
| auto-invocation · slash commands | unknown | Not measured — **name the skill explicitly** |
| parallel subagents | partial | Measured on 0.177.4: two `spawn_agent` calls in one turn run at once, and `wait_agent` collects them. The route is the same project-level `.codex/agents/` as subagents |
| session transcripts | partial | Every thread, subagents included, writes a JSONL rollout under `$CODEX_HOME/sessions/YYYY/MM/DD/` (none with `--ephemeral`). The format is undocumented upstream, and `session-report` does not read it |
| agent teams · background tasks · structured questions | unknown | Treated as unavailable; stated fallbacks apply |
| statusline · artifacts · extension install | unsupported | |

Orchestration fans out in parallel only in a project that commits `.codex/agents/`, because that is where the roles come from. Anywhere else it runs **serialized or sequential**, with the same task graph and the same single PR.

**Hooks do port, through a generated copy, with partial coverage.** Codex consumes a
hooks file of the same shape as Claude's (its engine sets `CLAUDE_PLUGIN_ROOT` and ships
Claude tool-name matcher aliases on purpose, and exit-2 blocking semantics match), but its
top-level parser is strict and the Claude file's `modules` key fails it. So both Codex
manifests point `hooks` at `platforms/codex/hooks.json`, generated by
`scripts/build-codex-hooks.sh` with that key removed. Coverage is partial: `WorktreeCreate`,
`WorktreeRemove`, `DirectoryAdded`, `Notification` and `StopFailure` — five of this repo's
wired events — have no Codex equivalent and are left out of the generated file. The guards
keep `onFailure: "block"`, honoured from Codex 0.173.0 (measured on 0.175.0, see the hook
contract above) and ignored by older versions, where the guards are fail-open.

Source of truth: [`core/capabilities/platforms.json`](../../../core/capabilities/platforms.json).
Comparison: [platform differences](../platform-differences.md).

---

<p align="center"><a href="https://github.com/Tamircohen28">Have a Question?</a>&nbsp;·&nbsp;<a href="https://github.com/Tamircohen28/tamirs-superpowers/issues/new/choose">Open an Issue</a></p>
