# Install — Claude Code

Claude Code is the reference target. Everything in the toolkit runs here as shipped.

**Platform:** Claude. **Surface:** Claude Code, the CLI — registry id `claude_code`.
Claude's other supported surface is [Claude Desktop](claude-desktop.md) (desktop app), which
installs the same plugin from the same marketplace listing and has its own guide. What is
measured below was measured on the CLI; see
[platform differences](../platform-differences.md) for how the two surfaces compare.

---

## Install

Two sources, same plugin. Pick one. Since Claude Code 2.1.275, `/plugin install <plugin>
--marketplace <source>` installs from either source in one step — shown first below, with
the older two-step `/plugin marketplace add` + `/plugin install` form kept underneath since
it still works and is what you will see if you add the marketplace first from `/plugin`'s
menu instead of typing the command.

**From this repo (standalone):**

```text
/plugin install tamirs-superpowers --marketplace Tamircohen28/tamirs-superpowers
```

<details>
<summary>Two-step form</summary>

```text
/plugin marketplace add Tamircohen28/tamirs-superpowers
/plugin install tamirs-superpowers@tamirs-superpowers
```

</details>

**From the catalog:**

```text
/plugin install tamirs-superpowers --marketplace Tamircohen28/tamirs-marketplace
```

<details>
<summary>Two-step form</summary>

```text
/plugin marketplace add Tamircohen28/tamirs-marketplace
/plugin install tamirs-superpowers@tamirs-marketplace
```

</details>

**Straight from the repository** (Claude Code 2.1.337+, terminal): paste the address and the
plugin installs and loads at once, with no marketplace step:

```text
/plugin install Tamircohen28/tamirs-superpowers
```

A `git@github.com:…` or `https://github.com/…` address works the same way. The marketplace
forms above stay the ones to use when you want `/plugin update` to follow releases.

Every form refuses a host older than **2.1.287**: the manifest declares that floor in
`engines["claude-code"]` (honoured since 2.1.323).

**From the Claude app:** a marketplace added there reaches your Claude Code sessions through
account sync. Steps: [Claude Desktop](claude-desktop.md#install).

**From Anthropic's directory** (claude.ai → Directory → tamirs-superpowers): this is **not the
full plugin**. The directory refuses hooks, mods, local MCP servers and scripts from
unverified publishers, so the listing carries only the instruction-only skills, the agents
and the output style. Use one of the forms above for everything. If you installed the
directory listing first, remove it, so the two do not load the same agents twice.

Either form, the marketplace source differs between the two (`--marketplace` above, the `@`
suffix in the two-step forms) — using the wrong one is the most common install error.

### Options

Everything works with no configuration. Three optional features take a credential, entered
once in `/plugin` > **tamirs-superpowers** > **Configure** (or `claude plugin configure
tamirs-superpowers`) and held by the host's credential store, never read from your
environment or a file:

| Option | Turns on |
|---|---|
| `github_token` | The bundled `github` MCP server (the gh CLI can print its own token if you want to reuse it) |
| `pushover_token` + `pushover_user` | Phone notifications, see [phone-notifications.md](../phone-notifications.md) |
| `semantic_skill_suggest` | A small-model skill match on long prompts (no credential; off by default) |
| `notification_hooks` | Desktop and phone notifications, the VPN exit check and the usage-capture collector start (on by default) |
| `contributor_hooks` | The plugin-author hooks: reload reminder, report-link validation, the hand-written `SKILL.md` guard (off by default; see [configuration.md](../configuration.md)) |

What each sends, and where: [`PRIVACY.md`](../../../PRIVACY.md).

Since Claude Code 2.1.221 an installed plugin activates immediately when it is safe to do
so. On older versions, finish with `/reload-plugins`.

**Local development install** (working on the toolkit itself, not using it):

```bash
claude --plugin-dir /path/to/tamirs-superpowers
```

## Verify

```bash
bash scripts/doctor.sh .
claude plugin validate .
```

`doctor` reports the detected platform, version drift, and which optional features are
usable. `claude plugin validate` checks the manifest, skills, agents, and hook wiring.

In the session:

```text
/orchestrate-dev
```

The slash menu should list the toolkit's skills, and the statusline should show your branch
and worktree state in the footer.

Individual surfaces:

```bash
jq empty hooks/hooks.json          # hooks parse
jq empty .mcp.json                 # MCP stubs parse
echo '{}' | bash scripts/statusline.sh   # statusline renders and never blocks on stdin
```

## Update

```text
/plugin marketplace update tamirs-superpowers
/plugin update tamirs-superpowers@tamirs-superpowers
```

Claude Code caches by the manifest `version` field, so a push without a version bump does
**not** reach installed users. If an update appears to do nothing, check the version:

```bash
jq -r .version plugin-version.json
```

Since **2.1.239**, a copy of this plugin synced into a cloud session from claude.ai shows up
as `tamirs-superpowers@synced` — a distinct install alongside a marketplace install like the
one above — and never overrides it. Since **2.1.243**, `/mcp` and `/plugins` also show a
`managed` marker next to a connector whose auth is centrally controlled by an organization;
that marker is about auth management, not install source, and a plain
`/plugin marketplace add Tamircohen28/tamirs-superpowers` install never acquires it on that
basis alone.

## Uninstall

```text
/plugin uninstall tamirs-superpowers@tamirs-superpowers
/plugin marketplace remove tamirs-superpowers
```

Then restart the session. Anything you configured outside the plugin — a manual
`statusLine` entry in `~/.claude/settings.json`, a Pushover credentials dotfile an install
older than 4.11.0 wrote — is yours to remove separately. The plugin's own options
(Pushover and GitHub tokens) go with the plugin.

---

## Machine-level setup

Installing the plugin does not write any config. Rendering this repo's canonical
configuration into `~/.claude` is a separate, optional step:

```bash
git clone https://github.com/Tamircohen28/tamirs-superpowers.git
cd tamirs-superpowers
bash scripts/setup.sh plan  --targets claude    # writes nothing
bash scripts/setup.sh apply --targets claude    # diff → confirm → write
bash scripts/setup.sh remove --targets claude   # undo, from a fixed-name backup
```

Eight modules, each skippable and each shown as a diff first:

| Module | Writes | What it does |
|---|---|---|
| `settings` | `~/.claude/settings.json` | Deep-merges every fragment in `platforms/claude/settings.d/` — permissions `allow`/`ask`/`defaultMode`, model, effort level, theme, auto-mode policy, marketplaces, env |
| `plugins` | `~/.claude/settings.json` | `enabledPlugins`, per key, `false` included |
| `statusline` | `~/.claude/settings.json` | Wires `statusLine` to a version-agnostic command that survives updates |
| `agents` | `~/.claude/agents/` | Copies the specialist subagent definitions |
| `claude-md` | `~/.claude/CLAUDE.md` | Renders `core/global-rules.md`. Not mergeable, so it asks overwrite / backup-and-write / skip |
| `exit-guard` | `~/.claude/ensure-exit.sh` | Proxy exit-node guard; needs `CLAUDE_EXIT_PROXY` and `CLAUDE_EXIT_PUBLIC_IP` |

> **`apply` will disable plugins the canonical set records as off** — 15 of the 23 it
> tracks. That is intended, and the plan prints the exact count before writing. Read
> [setup](../setup.md#applying-will-switch-some-plugins-off) first.

`make install` is now a thin shim over `setup.sh apply --yes --targets claude`. Third-party
keys survive: objects merge key by key, and `~/.claude/settings.local.json` is never read or
written.

`plan` writes nothing and is the default when there is no terminal, so a hook or CI run can
never adopt anything silently. `apply` shows a diff and asks per change, defaulting to
**No**. Re-running is a no-op — idempotence is a content comparison. Full reference:
[setup](../setup.md) · [platform setup](../platform-setup.md).

## Optional local usage capture

Opt in with [`/usage-capture`](../usage-capture.md) (`bash scripts/usage-capture/enable.sh`).
Claude Code's native OpenTelemetry export is pointed at a loopback collector; logs stay
on this machine as one JSONL file per Israel calendar day. Restart Claude Code after enabling.

## The guard plugin

A second, optional plugin in the same repository: `tamirs-superpowers-guard`. It runs
in-process (Claude Code 2.1.287+, Claude Code and the Claude Desktop Code tab only) and does
two things the core plugin's bash hooks cannot:

- **Holds a destructive shell command until you answer.** A `Bash` call that force-pushes,
  deletes a branch with `-D`, removes a worktree with `--force`, resets `--hard`, cleans with
  `-f`, runs `rm -rf` outside a temp directory, or discards the working tree
  (`git checkout -- .`, `git restore .`) pauses in Claude Code's question dialog with
  **Proceed** and **Cancel**. Cancel refuses it with the guard's reason. Under `claude -p`
  or the SDK, where nothing draws the dialog, the call goes through unheld.
- **Refuses a main-checkout write while an objective is active.** The same rule as the core
  plugin's `enforce-worktree-edits.sh` (which keeps running), applied in-process: with an
  orchestration objective active and the session in the main checkout rather than a
  worktree, an `Edit`/`Write`/`MultiEdit`/`NotebookEdit` inside the repository is refused
  and the objective's worktrees are named.

It is separate because a hook that can refuse a tool call is one Anthropic's plugin directory
holds for review; the core plugin keeps its listing clean and the guard installs from this
repository's own marketplace instead. Install it with the core plugin already in place:

```text
/plugin install tamirs-superpowers-guard --marketplace Tamircohen28/tamirs-superpowers
```

Both behaviours are options, on by default, under `/config` or
`claude plugin configure tamirs-superpowers-guard`: `hold_destructive_commands` and
`deny_main_checkout_writes`. `/guard` shows their current values and what the guard has held
or refused this session. It is not in the catalog marketplace or Anthropic's directory. Design
and the full vocabulary: [guard plugin](../../engineering/architecture/guard-plugin.md); the
plugin's own README: [`plugins/guard/README.md`](../../../plugins/guard/README.md).

## Capabilities and limitations

| Capability | Status | Notes |
|---|---|---|
| skills · auto-invocation | native | Description-driven; suppressed per skill with `disable-model-invocation` |
| subagents · parallel subagents | native | **The only target where orchestration runs concurrently** |
| agent teams | native (experimental) | Documented as evolving — no skill requires it |
| hooks | native | The only target where the hook manifest runs as shipped |
| MCP · slash commands · statusline | native | |
| worktree isolation | native | Automated by the repo's worktree hooks |
| plugin marketplace | native | Install and update path |
| structured questions | native | Interactive sessions only; headless runs must not block on one |
| session transcripts | native | JSONL under `~/.claude/projects` — `/session-report` parses this format and no other |
| artifacts | partial | Present on some surfaces and account configurations; no shipped skill requires it |
| extension install | unsupported | Claude installs plugins, not git-URL extensions — use the marketplace or `--plugin-dir` |

Source of truth: [`core/capabilities/platforms.json`](../../../core/capabilities/platforms.json).
Cross-platform comparison: [platform differences](../platform-differences.md).

## Troubleshooting

Statusline missing, hooks not firing, skills not appearing after an update — see
[troubleshooting](../troubleshooting.md).

**A headless, background or scheduled run stalls on a file move.** Since Claude Code 2.1.340,
accept-edits mode asks before every `mv`, and a run nobody is watching has nobody to answer.
Add the allow rule `Bash(mv *)` (the machine-level setup above ships it in
`platforms/claude/settings.d/permissions-allow.json`). The rule skips the permission prompt only:
the plugin's `PreToolUse` guards still run on every `mv`. `guard-sensitive-files.sh` judges both
the source and the destination of a move and denies one that touches host settings or the
installed plugin's files. `protect-other-branches.sh` does not inspect a plain `mv`, because it
only gates PR, issue and branch operations. The moves that the plugin's own hooks and scripts make
run inside those processes and never reach the permission system.

---

<p align="center"><a href="https://github.com/Tamircohen28">Have a Question?</a>&nbsp;·&nbsp;<a href="https://github.com/Tamircohen28/tamirs-superpowers/issues/new/choose">Open an Issue</a></p>
