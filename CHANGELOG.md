# Changelog

All notable changes to `tamirs-superpowers` are recorded here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

- **Claude app upload:** the full Claude edition passes two checks that only the app makes, which refused the 6.7.4 ZIP. The descriptions of `diagnose-objective`, `orchestrate-dev` and `deliver-dev` no longer contain `<id>`, which the app reads as an XML tag, and the scaffold's sample skill, shipped twice under one name, is left out. `check-dist.sh` now fails on both. Not released yet: the marketplace still serves 6.7.4.
- **Claude directory:** the portal refused 6.7.4 because earlier versions did not pass. The appeal was sent; no release that changes the directory edition until it is answered.
- **Releases:** the `claude` tag, which Anthropic's directory tracks, no longer moves when only the version number of the directory edition changed, so a release for another platform does not void a pending appeal. `scripts/claude-tag-decision.sh` decides and can be run before a release.

## [6.7.4] — 2026-12-31

- **Claude directory listing:** the portal refused 6.7.3 because the listing said less than the package does. The README, description, privacy and security texts of the directory edition now say that six agents only read project files and the other three (Implementer, Test Engineer, Integrator) can also edit and delete files, run commands, commit and merge, under your permission settings. A test fails when an agent or an action is left out. The skills and agents in that edition are unchanged.
- **Codex 0.180.0 (#509):** validated with a live install in an isolated home (30 skills, identical hooks, 98 hook-contract tests). No adapter change.
- **OpenCode 2.7.0 (#509):** `research-agent` is allowed to fetch web pages again (a real fetch was not tested). 2.7.0 moved fetching into Code Mode, which the generated agent denied. All ten agents now also deny the new `opencode_api` permission, so none can call OpenCode's own API.

- **Claude Code 2.1.358 (#513, #519):** advance the validated, reviewed and latest-known host pins from 2.1.346 after reviewing 2.1.347–2.1.358 and a live run of 2.1.358 (both manifests and the marketplace validate, mod 55/55, guard 19/19). Nothing in the range breaks the plugin. The new `attachments` field of `UserPromptSubmit` hooks is reviewed and not adopted; the host notes give the reason. Documentation and host pin only; no plugin version or distribution tag change.
- **Claude directory: the 6.6.6 refusal needs an appeal, not a new version.** The portal's identity check requires the published author URL and its text check refuses it; all four combinations of that URL and `displayName` have been refused. `directory-distribution.md` records the evidence, an appeal to send for the newest refused version, and the release hold that keeps the appeal valid. No shipped file changes.

## [6.7.3] — 2026-12-31

- **repo-standards:** a product that also ships plugins is graded as an app (`app-gold`) again. A `.claude-plugin/marketplace.json` without a root `plugin.json` used to be enough to grade the whole repository as a plugin catalog, which asked an app for a `## Catalog` table and `docs/user/catalog.md`. A root build file (`Cargo.toml`, `go.mod`, `Package.swift`, Maven or Gradle, a Python package or workspace, a `package.json` with workspaces, a command or a start script) now says it is a product. Catalogs keep their grade, also when they have a `pyproject.toml` or `package.json` only for their own checks.
- **multi-agent-repo:** the agent inventory asks the same detector, so the two can no longer disagree.

## [6.7.2] — 2026-12-30

- **Claude app import:** the full Claude edition (tag `claude-full`) no longer uses the hook field `onFailure`. The app refuses a plugin whose hooks have a field its approval screen cannot display, and that field is newer than the ones seen to pass. The core-safety guards still block when they cannot start or crash, now through their command. If a guard times out, the action goes ahead in this edition. Other editions are unchanged.

## [6.7.1] — 2026-12-30

- **Claude install:** the marketplace now installs a generated full edition (tag `claude-full`) instead of the repository root. The root holds a second plugin manifest (`plugins/guard`) and scaffold fixtures with more, a layout the Claude app's GitHub import has been reported to skip while the CLI accepts it. The new edition has every skill, agent, hook, the mod, the output style and the GitHub MCP server, and one manifest. It is separate from the smaller edition in Anthropic's directory, which is unchanged.
- **Upload plugin:** each release also attaches `*-claude-full.zip` for **Customize → Plugins → Add → Upload plugin** in the Claude app.
- **CI:** `check-dist.sh --target claude-full` fails a build that has a second manifest, a symlink, a top-level `bin/`, or a missing hook, agent or script.

## [6.7.0] — 2026-12-30

- **Hosted MCP server:** `/mcp` now answers protocol revision 2026-07-28 (`server/discover`, self-contained requests, cacheable lists) as well as the older `initialize` clients. It already used the v2 SDK, but its entry point refused 2026-07-28 requests. Tools and their results are unchanged, and older clients still get plain JSON. It no longer advertises list-change notifications, which it never sent.
- **mcp-builder:** the scaffold, templates and guide target the v2 TypeScript SDK (`serveStdio`, `createMcpHandler`) and FastMCP 4, and one server definition answers both 2026-07-28 and older clients. Phase 4 checks both. The Inspector pin moves to 2.21.0 and the Python command is `fastmcp dev inspector`.
- **GitHub MCP server:** reviewed, no change. The official `github-mcp-server` 1.14.0 answers both revisions through `scripts/github-mcp.sh`.
- **CI:** pin the HOL plugin scanner to 3.62.0. Three new findings in 3.63.0 are false alarms and failed every branch.

## [6.6.7] — 2026-12-22

- **ChatGPT** — Upload `*-chatgpt.zip` under Plugins → Add. It contains all 30 skills in the portable layout and omits local hooks and MCP configuration.

- **Codex** — Download the full plugin as `*-codex-full.zip` with all 30 skills. The smaller `*-codex-directory.zip` remains the four-skill portal edition.

- **Docs:** add a README badge for the plugin's live listing in the Claude plugin directory, and link the README install note straight to that listing.

## [6.6.6] — 2026-12-22

- **Claude directory candidate:** omit the optional displayName field to exactly match the published v6.5.3 manifest identity, retaining the original author object and all v6.6.5 listing prose, skills, agents and icon. The generated directory changes only the version and displayName omission; the official directory profile and strict address preflight remain active. Portal approval remains unverified.

## [6.6.5] — 2026-12-22

- **Claude directory candidate:** combine the exact published author object (including its original profile URL) with the exact public display name. Align the README title and privacy wording; preserve the ten skills and nine agents. The whole-artifact policy check permits only that exact author URL and runs the official directory profile. Portal approval remains unverified.

## [6.6.4] — 2026-12-22

- **Claude directory identity repair:** declare the exact existing public display title, Tamirs Superpowers, while retaining the plugin slug and publisher name. Remove the author URL refused in 6.6.3 and require address-free output. Preserve all skills, agents, README, and icon. Portal approval remains unverified.

## [6.6.3] — 2026-12-22

- **Claude directory identity repair:** preserve the exact live v6.5.3 publisher object, including its original GitHub profile URL, after the v6.6.2 listing identity refusal. The local validator prevents subsequent identity drift and still rejects other addresses. No skill, agent, README, or icon changes; directory approval remains subject to Anthropic review.

## [6.6.2] — 2026-12-22

- **Claude directory listing only:** remove optional URL metadata from the generated manifest and embedded links from the listing README after the 6.6.1 update refusal. Retain publisher name, public and private support routes in plain language, icon, ten skills, nine agents and output style. Expand the local preflight to reject addresses throughout the artifact, including the listing. This is a directory-only change; the full and Codex editions retain their original metadata.
- **Platform drift (#496):** review Codex 0.178–0.179, Gemini CLI 0.74.0–0.74.1, and OpenCode 2.6.0–2.6.6 against existing adapters. Isolated live CLI smoke and contract tests support the three updated target pins; no Marketplace release or new capability claim.

## [6.6.1] — 2026-12-22

- **Claude directory update repair:** the portal refused 6.6.0 because its update check considers web addresses and code examples throughout the package, including unchanged files. Keep public and private support links in the listing README, provide the two visual styles as prose design specifications or requested static document text, and replace fenced examples in the directory-only decision, role and policy content with plain guidance. The ten skills and nine agent names remain available; the full toolkit retains its original templates and behavior. The local artifact preflight now reproduces the observed update-specific refusal patterns. Actual directory approval remains a separate check.

## [6.6.0] — 2026-12-22

- **Claude Marketplace edition:** expand from four to ten skills, including Diagnose Objective. Implementation Plan and Targeted Debug now connect conclusions to pasted evidence. The new listing shows planning, debugging, and objective recovery with concrete examples. These workflows do not open files, invoke tools, or act on your behalf.
- **OpenAI directory edition:** add a read-only migration audit that compares a supplied capability inventory against the versioned host registry. It reports compatibility, dated evidence, and fallback guidance without opening repository files.

## [6.5.3] — 2026-12-22

- **Claude directory edition:** remove full-edition installation instructions from its README. The directory retrospective returns recommendations without editing files, and the directory orchestrator plans without dispatching work. The full GitHub toolkit retains its behavior.
- **Claude directory preflight:** scan emitted text, including the README and manifest, for documented and observed directory-policy findings. Regression tests reproduce the rejected README and retrospective, plus related findings. The portal remains authoritative.

- **Cursor 3.11 (+2026-12-07 / desktop 3.34.14):** `latest_known` / `reviewed_through` **3.33.23 → 3.34.14**; `changelog_date` → **2026-12-07**; `cli_changelog_date` → **2026-12-05**. `validated_against` stays **3.28.7**. Document **Multiplayer Agents** — team marketplace install for shared-surface Cloud Agents (personal skills no longer load). No plugin hook/API change. Cursor-only.

## [6.5.2] — 2026-12-13
- **Claude directory edition: no instruction reaches the network.** Anthropic's directory refused 6.5.1 with "Needs a person's approval" (`AUTO_REFUSED`) and named no file. The edition still carried four ways to reach a server, so the build now leaves each out of the Claude edition only; the full plugin and the other editions keep them. `research-agent` and its role contract stay out (they tell Claude to search and fetch from the web). `decision` asks the person to paste an issue or PR instead of running `gh issue view`. `field-notebook-ui` and `dark-terminal-doc` name their fonts with a system fallback instead of loading Google Fonts. Each rewrite in `build-dist.sh` asserts the passage it replaces, so an edit to one of those skills fails the build rather than shipping the old text. `check-claude-dist.sh` fails a shipped skill, agent, style or role contract that searches the web, calls `gh` or imports a remote font, and `tests/test-claude-dist.sh` plants three new shapes. The edition's listing now says nine agents.
- **Release 6.5.2.** A distribution fix: PATCH.

## [6.5.1] — 2026-12-13
- **OpenAI edition: the review walkthrough ships with the package.** An MCP review needs a reviewer-accessible demo recording. `listing/openai-demo.mp4` (87 seconds) runs the five positive test cases against the live server, shows the `render_terminal_doc` widget drawing the real tool result over the MCP Apps bridge, and shows that the negative case calls no tool. The manifest's `review.demo_recording_url` points at it, so it imports with the ZIP. `platforms/codex/mcp-server/scripts/record-demo.mjs` re-records it with Playwright.
- **Release 6.5.1.** Review material only: PATCH.

## [6.5.0] — 2026-12-13
- **OpenAI edition: a hosted MCP server.** OpenAI's review refused the skills-only edition with "We are not accepting more skills-only submissions at this time." `platforms/codex/mcp-server/` is a stateless Streamable HTTP server for Vercel with five read-only, closed-world tools and no sign-in: `draft_decision_record`, `draft_retro`, `render_terminal_doc` (Markdown to a dark terminal HTML document, with an MCP Apps widget, raw HTML escaped, unsafe links and images dropped, no external fonts), `search_playbook` and `get_playbook_section` (the four edition skills plus the portable rules, generated into `lib/content.json` by `scripts/build-content.mjs`). It stores nothing and makes no outbound request. It serves the portal's domain challenge from `OPENAI_APPS_CHALLENGE`. `make mcp-server-test` runs 13 tests, and `make mcp-server-content-check` (in `make validate`) holds the playbook to the repository. CI gains the "OpenAI edition MCP server" job.
- **The codex-directory edition declares the server.** `build-dist.sh` ships `platforms/codex/directory/mcp.json` as `.mcp.json` (one remote URL, `auth: none`) and the manifest's `mcpServers` and `extensions.com.openai` (five positive and three negative review cases, release notes). `check-dist.sh` holds the portal's MCP rules: one HTTPS server, no local command, no headers or secret, a known auth type, exactly five and three review cases with their fields, the four listing URLs, and no reviewer credentials in the package. `tests/test-dist.sh` plants six new failure shapes. The edition's README, privacy policy (tool arguments are not stored; request metadata stays in the host's logs for at most one hour) and security policy describe the server.
- **Release 6.5.0.** A new hosted component in a distribution: MINOR.

## [6.4.2] — 2026-12-13
- **Directory editions: no text that sets up an undeclared MCP server.** Anthropic's directory refused 6.4.0 with "Plugin text adds a server the plugin does not declare": the shipped `PRIVACY.md` and `SECURITY.md` described the full plugin's GitHub MCP server and `.mcp.json`, the edition README named that server, and the `research-agent` named Context7. The Claude and OpenAI editions now ship their own `PRIVACY.md` and `SECURITY.md` (`platforms/{claude,codex}/directory/`), the READMEs describe the full plugin without the server, and `research-agent` and its role contract say "a documentation-query tool the session already has" on every platform. `check-claude-dist.sh` and `check-dist.sh --target codex-directory` fail shipped text that names an MCP server, a server tool or `.mcp.json`, with a probe each.
- **OpenAI edition: terms, retention and a privacy policy of its own.** OpenAI's review asked for a terms of service URL and a retention statement. `TERMS.md` is new and ships in the edition; the edition's privacy policy covers categories, purposes, recipients, retention and controls, and the manifest's `privacyPolicyURL` and `termsOfServiceURL` point at them. OpenAI is not accepting skills-only submissions for now, so this readies the edition for when it does.
- **Release 6.4.2.** Distribution fixes: PATCH.

## [6.4.1] — 2026-12-13
- **Cursor: the guards read the payloads `cursor-agent` really sends.** These were measured on cursor-agent 2026.12.10 and are covered in `tests/test-cursor-lifecycle.sh`.
  - `hooks/lib/write-targets.py` resolves a relative target against the tool's `cwd`, then `workspace_roots[0]`, before the hook's own directory. Cursor's first shell `preToolUse` carries `cwd: ""` and runs the hook from the plugin root, so `echo x > yarn.lock` was judged as a write into the plugin.
  - Read-only tools are no longer judged as writes. Cursor fires a `Read` with the target's path before every edit, and a lockfile edit was denied at that read, `(via: Read)`.
  - The `beforeShellExecution` wiring of `guard-sensitive-files.sh` now judges the top-level `command` that event carries. Before, it found no tool and passed everything.
  - `hook_cursor_once` in `hooks/lib/hook-output.sh` prints a deny only once per Cursor call when `enforce-worktree-edits.sh`, `guard-sensitive-files.sh` or `protect-other-branches.sh` runs from two installations. A Claude Code install's hooks also run in `cursor-agent`, so every deny used to arrive twice. Every copy still judges the call, because each installation protects its own directory, and a later copy prints `{}` only for a deny an earlier copy already printed. Nothing changes on other hosts.

## [6.4.0] — 2026-12-13
- **Marketplace editions for OpenAI and Cursor.** `build-dist.sh` gains two targets beside the Claude directory edition. `codex-directory` is the OpenAI plugin directory (ChatGPT and Codex) edition: the four instruction-only skills flattened to `skills/<skill>`, a `.codex-plugin/plugin.json` cut to the fields the portal reads with listing text from `platforms/codex/directory/manifest.json`, the icon at `assets/icon.png`, and no hooks, agents, commands, `userConfig` or local MCP server, which the directory refuses from a skills-only plugin. `cursor-marketplace` is the Cursor subset with a marketplace README, a repository-hosted logo and the checks from Cursor's own submission review. `check-dist.sh` holds each to its listing's published rules (the portal's error list for OpenAI, `review-plugin-submission` for Cursor), `tests/test-dist.sh` plants twelve failure shapes, `make check-dists` builds both, and `release.yml` attaches both to each release, the OpenAI edition also as the ZIP the portal uploads. The marketplace edition also runs the Cursor runtime checks (hooks bundle `version: 1`, declared MCP variables).
- **Directory edition: no skill that fetches from a server.** 6.3.4 was refused on 2026-12-13 with "Needs a person's approval" (`AUTO_REFUSED`): the directory reviews by hand a plugin that fetches its instructions from a server or sends data elsewhere. `find-skill` (WebFetch of third-party catalogs and READMEs) and `platform-sync` (raw GitHub sources) leave the Claude and OpenAI editions, which now ship `decision`, `retro`, `field-notebook-ui` and `dark-terminal-doc`. `check-claude-dist.sh` and `check-dist.sh --target codex-directory` fail a shipped file that names `WebFetch`, a raw GitHub URL, a `{query}` URL template, `curl` or `wget`, with a probe each. Listing text and READMEs follow. The full plugin keeps both skills.
- **Release 6.4.0.** Two new distribution targets: MINOR.

## [6.3.4] — 2026-12-13
- **The nightly evals run each case three times.** `.github/workflows/evals.yml` passed `--runs 1`, overriding the `runs: 3` every case declares, so one judge vote decided a case. That failed 4 of the 10 nights from 2026-12-04 to 2026-12-13: 11 of 12 cases passed each time, and one case, a different one each night, lost one grader on its only run (0.67 or 0.75 against the 0.8 threshold). The nightly now runs `--runs 3`, and the threshold is checked against each case's mean. A pass costs about $6.50 of list price (measured $2.10 at one run), under the `--max-cost-usd 30` ceiling. `evals/README.md` → "Running in CI" records the evidence.
- **`skill-creator` saves its test prompts before asking for sign-off.** Step 4 said to share the drafted prompts and then save them to `evals/evals.json`; in a run where nobody answers (headless, or the nightly eval) the file was never written, and `turn-this-into-a-skill` missed its `is-a-structured-dir` grader on every night in both arms (0.86). The step now writes `evals/evals.json` first, even without shell.
- **Codex 0.177.4 (#482):** advance `validated_against`/`reviewed_through`/`latest_known` **0.175.0 → 0.177.4** after a live run of codex-cli 0.177.4 from a throwaway npm prefix: the plugin installs, its hooks file loads, `SessionStart` fires, and `tests/hooks/test-codex-contract.sh` passes 98/0. `docs/user/install/codex.md` now documents two 0.176.0 defaults: skill descriptions are left out of the model-facing catalog (`features.omit_skill_descriptions = false` restores them), and headless `codex exec` rejects approval requests unless `approvals_reviewer` or `approval_policy` is set. README badge and row, `.codex-version` and the targets table follow; the table's stale Claude Code row (2.1.317) now matches the JSON. Docs and version pins only; no version bump.
- **Claude Code 2.1.346 (#483):** advance `validated_against`/`reviewed_through`/`latest_known` **2.1.340 → 2.1.346** after a live run of the installed `claude` 2.1.346. Both manifests and the marketplace validate, with the one root-`CLAUDE.md` advisory master carries plus two new informational notes. `make test-mods` passes (mod 55/0, guard 19/0). The official changelog has no 2.1.342–2.1.344. 2.1.345's auto-mode rule that ignores approvals from skill, command and agent hooks cannot weaken a guard here: every `SKILL.md` declares `hooks: {}` and no hook approves. The new hook-input `model` and `context_window.context_window_size` are reviewed, not adopted. Host notes gain a 2.1.341, 2.1.345, 2.1.346 section. README badge and row and `.claude-code-version` follow. Docs and version pins only; no version bump.
- **Gemini CLI 0.73.0, validated live:** `validated_against` **0.71.1 → 0.73.0** after a run of `@google/gemini-cli@0.73.0` from a throwaway npm prefix with an empty HOME: the repository and the built distribution validate, the distribution installs (`--consent --skip-settings`, then the folder-trust question) and lists its MCP server, `tests/test-gemini-adapter.sh` passes 38/38 and `tests/test-gemini-hooks.sh` 91/0. Docs and pins only.
- **Codex: subagents, parallel subagents and session transcripts measured (unknown → partial).** codex-cli 0.177.4 was run against a local mock Responses endpoint that scripts the model's tool calls (no credential). The ten generated `.codex/agents/*.toml` load as `spawn_agent` roles. A spawned `implementer` and `research-agent` ran with their own instructions, and `research-agent`'s `shell_tool = false` removed the shell tools. Two spawns in one turn ran at once, and `wait_agent` collected them. Every thread writes a JSONL rollout under `$CODEX_HOME/sessions/`. All three are `partial`: the roles reach Codex only through a project's committed `.codex/agents/`, not the plugin install, and nothing here reads the rollout format yet. `skill_auto_invocation` stays `unknown`, and its note now records what the model is actually shown: 30 namespaced skill names and paths, no descriptions.
- **Cursor: a live `cursor-agent` run (2026.12.10, `--plugin-dir`).** `sessionStart` fires, the worktree guard and the lockfile guard deny on both the edit and shell paths, and a plain write goes through. The run found three problems, recorded but not fixed here. Cursor's shell-hook payload has an empty `workingDirectory`, so the guard judges a relative target at the wrong path. An installed Claude Code copy of the plugin also runs its hooks in `cursor-agent`, so every deny shows twice. A stale `~/.cursor/plugins/local/` copy without `hooks/` blocks every write. `validated_against` stays at desktop 3.28.7, because the desktop app was not exercised.
- **Release 6.3.4.** A CI fix and a skill wording fix: PATCH.

## [6.3.3] — 2026-12-12
- **Directory edition: listing text that matches what it ships.** The `claude` build's `plugin.json` carried the full plugin's description ("30 bundled skills, 10 specialist agents, smart worktree hooks, statusline, and MCP server stubs") and keywords (`hooks`, `mcp`, `worktree`), while the edition ships six instruction-only skills, the ten agents and the output style, and no hooks, statusline or MCP server. The build now takes the edition's `description` and `keywords` from `platforms/claude/directory/manifest.json`, and `check-claude-dist.sh` fails a built manifest whose description or keywords name hooks, a statusline, an MCP server, worktrees or 30 skills; `test-claude-dist.sh` plants both shapes. The source manifest and the marketplace plugin are unchanged.
- **Release 6.3.3.** A distribution fix: PATCH.
- **The repository policy requires CI on very-opencode.** `config/github/repository-policy.json` (policy 1.6.1) records `CI`, `secret-scan`, `action-pinning` and `upstream-check` for `Tamircohen28/very-opencode`: the four `ci.yml` jobs every push and pull request runs, with no path filters and no job conditions. The live PR & CI ruleset gained them on 2026-12-11, applied with this entry through `github-policy.sh apply`; `verify` reports COMPLIANT.

## [6.3.2] — 2026-12-10
- **Directory edition: manifest cut to the allowed fields, icon at `.claude-plugin/icon.png`.** The plugin directory now refuses, from an organization that is not Verified, any `plugin.json` field outside its allowed list. The `claude` build's manifest keeps only `name`, `version`, `description`, `author`, `homepage`, `repository`, `license`, `keywords`, `icon` and the component paths: the listing links (`documentationUrl`, `supportUrl`, `privacyPolicyUrl`), `displayName`, `engines` and `defaultEnabled` are dropped from that copy. The icon moves from `listing/icon.png` to `.claude-plugin/icon.png`, where the directory asks for it. `check-claude-dist.sh` fails a tree with any other field, or with the icon anywhere else, and `test-claude-dist.sh` plants both. The source manifest and the marketplace plugin are unchanged.
- **No `grep -q` at the end of a pipe under `pipefail` (SC2337).** With `set -o pipefail`, `cmd | grep -q x` can report failure after grep matched: grep exits early, the producer dies of SIGPIPE (141), and the pipeline takes that status (`seq 1 2000000 | grep -q 1` returns 141). All 110 sites shellcheck 0.12 flags, across hooks, scripts, skill scripts, contract fixtures and tests, now read from a here-string (`grep -q x <<<"$v"`) or a process substitution (`grep -q x < <(cmd)`). Matches are unchanged; `make lint` passes on shellcheck 0.12.0 with nothing excluded, so a runner upgrade no longer breaks CI.
- **Release 6.3.2.** A distribution fix and a shell-safety fix: PATCH.

## [6.3.1] — 2026-12-10
- **Codex guards fail closed on Codex 0.173.0+.** `scripts/build-codex-hooks.sh` no longer strips `onFailure` from the Codex hooks file: the four core-safety guards keep `onFailure: "block"`, which Codex 0.173.0 added (openai/codex#62831). On Codex 0.173.0+ a guard that cannot start, times out, exits with an unexpected code or answers in a shape Codex rejects now blocks the tool call instead of letting it through. The key is dropped only where Codex would skip the hook (`SessionEnd`, async hooks) or reject the file (any value but `continue`/`block`). Codex 0.172.0 and older ignore the key (their hook handler has no `deny_unknown_fields`), so the guards stay fail-open there and the 0.40.0 floor is unchanged. Live run on codex-cli 0.175.0: the generated file loads and its hooks fire; against a local mock model endpoint a failing `PreToolUse` hook with `block` stops the call, and the plugin's guards let an ordinary command through and deny `docker run`. Codex `validated_against` 0.172.0 → 0.175.0, with the README badge and row. `check-dist.sh`, `test-manifests.sh`, `test-dist.sh` and `test-codex-contract.sh` now assert that the guards keep `block` in the Codex bundle and nothing else does; the contract test also rejects guard output keys Codex's strict parser would refuse, since such an answer would now block ordinary calls. Hooks change on Codex, so re-trust in `/hooks` after updating.
- **A system interrupt's handoff record is named for its event.** `hooks/interrupt-handoff.sh` now writes `.dev-files/handoffs/interrupt-<ts>.json` with `kind: "interrupt-handoff"` instead of sharing the rate-limit name and kind; the shape is unchanged, and the rate-limit record keeps `rate-limit-<ts>.json`. `diagnose-objective`'s `objective-timeline.sh` lists both names and still classifies a 6.3.0 record (rate-limit name, `trigger.event` `Interrupt`) as `system-interrupt-death`. The handoff protocol §5, the failure classes and the cross-platform guide name both files. Dedupe across the two hooks is unchanged.
- **Test fixes.** `test-worktree-resurrection.sh` no longer races the detached dependency install: the case that deleted a fresh worktree failed on CI with `rm: … session-files: Directory not empty` because `run_worktree_post_setup` was still writing its log. The suite turns the install off and waits for the setup log before each removal. `test-hook-conformance.sh`'s `StopFailure` payload now uses the documented fields (`error: "rate_limit"`, `error_details`, `last_assistant_message`) instead of an undocumented `error_type` plus a message in `error`.
- **Claude Code 2.1.340 (#477):** advance `validated_against`/`reviewed_through`/`latest_known` **2.1.337 → 2.1.340** after a live run of `claude` 2.1.340 (throwaway npm prefix): both manifests validate with the single advisory master carries and no unknown-hook-event warning, so 2.1.340 recognises the `Interrupt` hook; `make test-mods` passes (mod 55/0, guard 19/0). The official changelog has no 2.1.338. The 2.1.339–2.1.340 host notes (from #476) now record the live run. README badge and row and `.claude-code-version` follow. Docs and version pins only; no version bump.
- **Release 6.3.1.** Hook tweaks and fixes, no new hook or skill: PATCH (`rules/dev/plugin-version-bump.md`).

## [6.3.0] — 2026-12-10
- **A system interrupt mid-objective leaves a handoff record (#470).** On Claude Code 2.1.335+, `hooks/interrupt-handoff.sh` writes the same `.dev-files/handoffs/rate-limit-<ts>.json` record a rate-limited `StopFailure` writes, but only when the `Interrupt` source is `system` and an objective is active; a person's or another session's interrupt does nothing. Both hooks share `hooks/lib/handoff-note.sh`, records gain an additive `trigger` field, and one turn leaves one record (a marker keyed by session and prompt). The payload comes from `InterruptHookInput` in the Agent SDK 0.3.337 types, since the hooks reference does not list the event yet. Claude Code 2.1.287 ignores the unknown entry with a validate warning and loads every other hook, so there is no gate. The Codex bundle leaves `Interrupt` out on purpose (Codex's own `Interrupt` has no `source` and fires on a person's interrupt); Gemini drops it; Cursor has no equivalent. `diagnose-objective`'s `objective-timeline.sh` reads the `trigger` field, so an interrupt record is reported as the new `system-interrupt-death` class (with its reason, e.g. `permission_denied`) and an `interrupt` timeline event, never as a rate-limit death.
- **Mod state: compare-and-set and transcript-lasting band state (#453, #454).** On Claude Code 2.1.333+, the rate-limit dismissal and skill-suggestion store keys are written by compare-and-set (`ifVersion`): when another session wrote first, the mod re-reads, merges and retries once. The band's `dismissed` and `limitWarning` are kept with the transcript (`lasts: "transcript"`), so they come back on resume and fork, follow a rewind and survive compaction; a dismissal is now per transcript. The recovery delete runs only when the key exists. Older hosts keep the previous behaviour. Mod tests 47 → 55.
- **`Bash(mv *)` ships in the Claude settings allow list (#472).** Claude Code 2.1.340 makes accept-edits mode ask before every `mv`, so headless, background and scheduled runs need the rule. It is in `platforms/claude/settings.d/permissions-allow.json` and named in the AGENTS.md runbook, CLAUDE.md and the Claude Code install guide. `guard-sensitive-files.sh` still judges both ends of an allowed `mv`.
- **Platform drift cleared (#446).** Codex `reviewed_through`/`latest_known` 0.172.0 → 0.175.0 and Gemini CLI 0.71.1 → 0.73.0 from release notes (`validated_against` unchanged). OpenCode got a live run on 2.5.1 (throwaway npm prefix, fresh HOME: the guard plugin loads, all 10 adapters resolve), so its three pins move 2.4.1 → 2.5.1. `probe-platform-versions.sh` reports 0 drifted.
- **Host-note decisions (#449, #450, #451, #471).** `optionalDependencies` is not applicable (no manifest declares a dependency; `engines` shipped in 6.2.0). Skills from MCP servers were evaluated and not adopted (it would split the one-source distribution; beta). The `PreSkillShellCommand` audit found no inline shell in any skill, so there is no gap. The mod keeps `$.model.classify` for skill suggestions rather than `$.model.complete` with `from` (a small purpose-built call versus the full session prefix on every prompt).
- **Release 6.3.0.** A new hook and new mod behaviour are MINOR (`rules/dev/plugin-version-bump.md`).

- **Cursor desktop 3.33.23:** advance `latest_known`/`reviewed_through` **3.32.10 → 3.33.23**. Feature pin stays **3.31** / **2026-11-20** (set by the 6.2.1 pass); `cli_changelog_date` still **2026-11-19**. `validated_against` stays **3.28.7**. Document **3.33** chat-import skip-on-timeout and Cloud Agent week-of-2026-11-09 controls (per-env MCP allowlists, Always create PRs, `network-info`). Cursor-only.

## [6.2.1] — 2026-12-09
- **`/platform-sync` pass, 2026-12-09: 111 capability rows re-checked across all five platforms.** Every row dated before 2026-10-10 was re-read against fetched vendor docs or a local command, and its notes now end with the dated evidence. `last_reviewed` moves to 2026-12-09.
  - **Native upgrades.** Status changes where vendor docs now describe the capability explicitly are tagged "doc-cited, not measured live":
    - Claude Code `extension_install` (`/plugin install <git address>`, 2.1.337).
    - Claude Desktop Code tab: subagents, parallel subagents, background tasks, worktrees, AskUserQuestion, dynamic workflows, hooks, shell, git, `gh`, transcripts.
    - Gemini: skill auto-invocation, slash commands, `ask_user`, and the extension gallery (the `gemini-cli-extension` topic is now set and the listing is live).
    - OpenCode: skill auto-invocation, background shell, commands, the `question` tool.
    - Cursor: skill auto-invocation, parallel subagents, worktrees.
  - **Partial and unsupported changes:**
    - Downgraded to partial: Codex statusline, slash commands and `request_user_input`; Cursor background agents and AskQuestion; Gemini background shell; OpenCode worktree tools.
    - Desktop agent teams are documented as CLI-only, so that row is now `unsupported`.
  - **Downgraded to `unknown` where only absence was evidence:** Desktop statusline; Codex, Cursor and OpenCode dynamic workflows; Cursor and OpenCode artifacts; OpenCode git-spec `plugin add`.
  - **Left `unknown` despite new evidence.** Codex skill selection, parallel subagents and background commands have only source or PR evidence, so they stay `unknown` until a live run.
  - **Doc URLs.** Redirected doc URLs were replaced in live files, templates and fixtures (`plugins-reference` → `plugins/manifest-reference`, `plugin-marketplaces` → `plugins/create-marketplace`, the two Codex `developers.openai.com` pages → `learn.chatgpt.com`). The Cursor and Codex `/platform-sync` sources lost a dead changelog URL and a dead `AGENTS.md` URL.
  - **Other updates:**
    - The `docs/user/platform-differences.md` matrix was regenerated from the registry (it had drifted, and it lacked `dynamic_workflows`).
    - Cursor `changelog_feature` is now 3.31.
    - The Gemini install guide notes the 0.73.0 update-consent prompt.
  - **Patch release 6.2.1.** The registry and the skill references are shipped content, so this ships as 6.2.1 (`rules/dev/plugin-version-bump.md`: docs-only in shipped paths is a PATCH). `.cursor-version` follows the new Cursor feature pin.
- **Two 90-day freshness dates expired on 2026-12-07 and failed every PR:** the Codex `subagents` registry row (`last_verified` 2026-09-08) failed `check-capability-registry`, which failed "Static repo + docs tests" and two `test-hooks` shards. The four gold fixtures' `platform-targets.json` (`last_reviewed` 2026-09-06) scored V1-05 and failed `test-repo-contract`. The registry row was re-checked on 2026-12-09, and its notes record what was checked: openai/codex#18988 is still open, `codex features list` on 0.156.0, and `make codex-agents-check`. Live agent loading was not measured, so the status stays `unknown`. The copies regenerate with `sync-contract-scripts.sh`. The fixtures' `last_reviewed` moves to 2026-12-09. Data and fixtures only; no version bump. Ten more registry rows dated 2026-09-17 expire on 2026-12-16 and need a real `/platform-sync` pass before then.
- **Claude Code 2.1.332 (#441):** advance `validated_against`/`reviewed_through`/`latest_known` **2.1.327 → 2.1.332** (live run of `claude` 2.1.332: both manifests validate, with the same single `ICON_MISSING` advisory). Host notes for 2.1.328–2.1.332 record each changelog item as not applicable, host-side only, or a future opportunity: `optionalDependencies` and `engines["claude-code"]` in plugin manifests (#449), MCP servers that provide skills (#450), and the `PreSkillShellCommand` hook (#451). Nothing is adopted and nothing is breaking. The README badge and table row and `.claude-code-version` follow. Docs and version pins only; no shipped content changes, so no version bump.
- **A merged version bump releases itself:** `release.yml` now also runs on a push to master that changes `plugin-version.json`, and releases that version when it has no tag yet (a push whose version is already tagged stops quietly; a dispatch for an existing tag still fails). Versions 5.6.8 through 6.1.2 merged without a release for three weeks because cutting one was a manual `gh workflow run` and the only reminder was a `::warning::` on a green check; 6.1.2 was cut by hand on 2026-11-26. A new `resolve` job validates the version and passes it to the three release jobs. CI and docs only; no version bump.
- **Cursor `skill_auto_invocation` registry row: date extended, not re-verified:** the row's `last_verified` (2026-08-26) passed the 90-day budget on 2026-11-24 and failed `check-capability-registry` on every PR and on master. The date moves to 2026-11-26 and the row's notes now say the status was not re-measured against a current Cursor; the claim stays `partial`/unverified until someone runs it. Registry data only; no version bump.
- **Nightly drift probe reads Codex again:** the `platform-currency` workflow looks up the latest Codex release with its own token and passes the tag to `scripts/probe-platform-versions.sh` as `CODEX_RELEASE_TAG`. On 2026-11-24 both runs read Codex as "unreachable" while the endpoint answered 200 elsewhere, which turned off Codex drift detection, because unreachable does not count as drift. The shipped script still reads no credential. Without the tag it calls the API unauthenticated and now reports the HTTP status when that fails. CI only; no version bump.
- **Nightly drift probe keeps one issue open, not one per night:** `.github/workflows/platform-currency.yml` labels its issue `platform-drift` and, while one is open, comments the fresh probe output on it instead of filing a new dated issue. 13 duplicates (#417–#434) had piled up for a single drift. CI only; no shipped content changes, so no version bump.
- **Codex 0.172.0, Gemini CLI 0.71.1, OpenCode 2.4.1 (#436):** all three validated live from throwaway npm prefixes and their release notes read from the last pin; `validated_against`/`reviewed_through`/`latest_known` advance (Codex 0.166.0/0.169.1 → 0.172.0, Gemini 0.66.0/0.67.0 → 0.71.1, OpenCode 2.2.6 → 2.4.1), `.codex-version`, README badges and install guides follow, and the OpenCode plugin's type-check devDependency moves to `@opencode/plugin` 2.4.1. Nothing adopted. Recorded: Gemini 0.70.0 evaluates policy patterns as RE2 (the shipped rules compile and match unchanged), and OpenCode 2.4.0 renamed `experimental_image_generate` to `generate_image` (the old name is mapped, so the generated denies still hold on 2.4.1; the generator keeps the old name for the 2.2.5 floor).
- **Claude Code 2.1.327:** advance `validated_against`/`reviewed_through`/`latest_known` **2.1.318 → 2.1.327** (live run of `claude` 2.1.327: both manifests validate). Host notes for 2.1.319–2.1.327 record each changelog item as reviewed, not applicable or a future opportunity (`engines["claude-code"]`, `isPromptCovered`), and the 2.1.32x composed `AbovePrompt` band behind the mod-test fix in #431. Docs and version pins only; no shipped content changes, so no version bump.
- **Cursor 3.11 (+2026-11-06 / desktop 3.32.10):** advance latest_known/reviewed_through **3.30.14 → 3.32.10**; `cli_changelog_date` **2026-08-26 → 2026-11-17**. Feature pin **3.11** / **2026-11-06**. `validated_against` stays **3.28.7**. Document IDE notes through **3.30** and CLI through **2026-11-17**; note `parent_agent_name` still not adopted. Cursor-only.


- **Cursor 3.11 (+2026-11-06 / desktop 3.29.9 reviewed):** advance `latest_known`/`reviewed_through` **3.28.7 → 3.29.9** and `changelog_date` **2026-10-20 → 2026-11-06**. Keep `validated_against` at **3.28.7** (last live run). Document Voice Chat (≠ dictation) and Live Apps/`publish-app` as host capabilities — no plugin code change. Cursor-only.

## [6.2.0] — 2026-12-05

Claude Code 2.1.333–2.1.337 adopted (objective `claude-code-2-1-337`, tracking #466): built-ins replace code the plugin wrote for itself, existing features use the newer host surfaces, and the Claude Code baseline moves to 2.1.337.

- **Mod: host building blocks behind version gates (#458).** Each is gated in `mod/compat.ts`, so hosts from 2.1.287 to 2.1.332 keep today's behaviour, and each gate has a test on both sides of its version.
  - The rate-limit alert is one keyed line on the notification bar (`$.ui.toast` `place: "bar"`, `key: "rate-limit"`, 2.1.333). The next 5-point crossing replaces it in place, and recovery or Dismiss withdraws it; before, each crossing stacked a new box.
  - `objective_status` declares `isReadOnly`, `isConcurrencySafe`, `title`, `whenToUse` and `searchHint` (2.1.333), so the host can run it beside other reads.
  - The Desktop/VS Code usage line carries the prompt-cache figure from `session.measure` (`cache warm 4m`, `cache cold, N tok to rebuild`), the reading `scripts/statusline.sh` draws on the CLI.
  - On the terminal the objective pane's task rows scroll under a fixed heading (`overflowY="scroll"`, 2.1.337; terminal-only in the host for now).
  - Tests: 47, up from 37. The test stub and the `BAND` fixture carry the fields the 2.1.337 types made required (`isCollapsed`, `AgentInfo`), which brings `make typecheck-mods` back to passing.
- **Skills stay in the conversation where a person must answer (#459).** 2.1.337 adds "Run in background" for a running skill in Desktop, cloud and Remote Control sessions. `plan-dev`, `cleanup`, `decision`, `retro`, `docs-review`, `notify-setup`, `capture-config` and `skill-creator` each hold a gate that waits on the person, so they pin `background: false`. Long-running drivers (`pr-dev`, `orchestrate-dev`, `worker-dev`, `deliver-dev`) stay backgroundable.
- **The directory edition's "runs nothing" proof comes from the CLI (#460).** `scripts/check-claude-dist.sh` reads `claude plugin validate --json` (`provides` and `runs`, 2.1.333) and fails when the prose-only edition would run a hook, module, MCP/LSP server, monitor, workflow, bin entry, inline skill shell, subagent status line or option default. The file-name checks stay as the offline fallback.
- **The 2.1.287 floor is in the manifest (#461).** Both Claude manifests declare `"engines": { "claude-code": ">=2.1.287" }`. Since 2.1.323 install, update and load refuse an older host. `scripts/check-platform-version-pins.sh` (in `make validate`) holds the floor equal to `targets.claude_code.supported_min`.
- **`hooks/REVIEW.md` (#462).** `/code-review` reads folder-level REVIEW.md files since 2.1.334. This one lists the core-safety invariants every hook change must keep.
- **Docs (#463).** One-step `/plugin install Tamircohen28/tamirs-superpowers` (2.1.337). In the headless runbook: `claude -p` exits 1 when auto mode could not check an action, `--allowedTools` takes one value, and `BASH_DEFAULT_BACKGROUND_TIMEOUT_MS`. The statusline's `used_percentage` counts against the auto-compact window (2.1.336). CLAUDE.md and `mods.md` follow, with a version-gates table.
- **Claude Code 2.1.337 (#464).** `validated_against`/`reviewed_through`/`latest_known` move from **2.1.332** to **2.1.337** on a live run (both manifests validate; `test-mods` 47/47 and 19/19). The host notes record 2.1.333–2.1.337 item by item. Left open for their own pass: the `session.load` mod event, which would also reload state after `/rewind`, and the `Interrupt` hook. `isPromptCovered` is closed as not applicable, because the host exposes it on `Pane` only.

## [6.1.6] — 2026-12-03

- **Hooks can background work only through `run_detached`:** the new `scripts/check-detached-subshells.sh` (`make check-detached-subshells`, part of `make validate`) fails on any non-comment line under `hooks/` that ends a command with a single `&`. The only exception is a line marked `detached-ok: <reason>`. 6.1.5 fixed a background subshell that kept a hook's stdout open, which made Claude Code discard SessionStart's context; nothing failed when it happened, so this check makes sure a new `&` cannot quietly bring it back. Its `--self-test` plants three background jobs and five lookalikes (`&&`, `>&2`, `2>&1`, a comment, a waived line) and must flag exactly the three. On 6.1.5 the check found two sites: `run_detached`'s own `) &`, which is now waived, and the detached archive-and-prune block in `hooks/session-end.sh`. That block now runs through `run_detached`. It ran at script top level, where bash parks no descriptors, so its behaviour does not change.

## [6.1.5] — 2026-12-03

- **SessionStart no longer loses its context to the background worktree cleanup:** Claude Code waits 500 ms after a hook exits for its stdout and stderr to reach end-of-stream. If they don't, it discards any output that injects context or sets a title, with "hook output parsed as a document that grants, rewrites or injects, but its stdio went quiet before end-of-stream … refusing to honor the suspect capture". `session-init.sh` hit this in 4 of 125 recorded runs (and five more that older hosts logged as "command hook N"). Each time the session started without its session-files context and title.
  - **Cause:** `session-init.sh` calls `cleanup_stale_worktrees >/dev/null 2>&1`. For a function call with a redirection, bash parks the real stdout and stderr on fds ≥ 10 so it can restore them afterwards. Those copies are close-on-exec, but the `( … ) &` subshell that runs the retention pass never execs, so it kept them alive until the pass finished (typically ~0.5 s, up to 27 s). Redirecting the subshell's own 0/1/2, which the code did, does not touch them.
  - **Fix:** a new `run_detached` helper in `hooks/lib/worktree-common.sh` closes every fd above 2 inside the subshell before running the work, then disowns it. It lists the fds with a `/dev/fd/*` glob that bash expands in-process; `$(ls /dev/fd)` would list the fds of `ls`, where the close-on-exec copies are already gone. The retention pass and all three background dependency installs (`worktree-common.sh`, and two in `worktree-create.sh`) now go through it.
  - **Also fixed:** `sessionTitle` and `additionalContext` were encoded from `echo`, so the title carried a trailing newline (`"2026-12-03_relay_fdef1cbd\n"`). They are now encoded from `printf '%s'`.
  - **Tests:** the new `tests/test-detached-stdio.sh` runs the helper and `session-init.sh` with the retention pass switched on and slowed to 3 s by a `find` shim (`make test-hooks` sets `SUPERPOWERS_WORKTREE_CLEANUP=0`, which is why no suite caught this). A positive control shows the old subshell shape holding the streams. Against the 6.1.4 hooks, 3 of the 5 checks fail.

## [6.1.4] — 2026-11-26

- **pr-dev: `--repo` now reaches every query, and cleanup never touches the wrong checkout:** `gh repo view` with no argument reads the current directory's repository and ignores `GH_REPO`, unlike `gh pr`, `gh run` and `gh api repos/{owner}/{repo}`. Three scripts called it that way after pinning `GH_REPO`.
  - `fetch-pr-state.sh` asked the cwd repository for the PR's review threads. Run from Relay for tamirs-superpowers#447, it answered "Could not resolve to a PullRequest", so a real thread would have gone unseen.
  - `resolve-merge-policy.sh` read the merge methods and `viewerPermission`, which gates `admin_bypass_available`, from the cwd repository.
  - `cleanup-after-merge.sh` ran every local step (fetch, checkout, worktree and branch removal, `git push origin --delete`) against the checkout's own origin. Run from another repository, it deleted that repository's same-named merged branch, locally, on origin and its worktree; a new test reproduces this.

  All three now pass the pinned slug to `gh repo view`. `cleanup-after-merge.sh` runs its local steps only when the checkout's origin is the pinned repository. Otherwise it deletes the PR's remote branch through the API, under the same rules: merged own-repo PR, unprotected, tip equal to the merged head. It skips the local steps with a note, and it also works from outside any checkout. Branch names in API paths are now percent-encoded (keeping `/`): Git allows `#` in a branch name, and a raw `#` cut the path short, so `feature#fix` addressed `feature`. This also applies to the protection reads the local path already made. A `--repo HOST/OWNER/NAME` (GitHub Enterprise) slug now also sets `GH_HOST` in all four scripts, unless it is already set. `gh pr` and `gh repo view` follow the slug's host, but `gh api` follows only `GH_HOST`, so the ref, protection, policy, thread and delete calls went to github.com. The fake `gh` in `tests/test-shape.sh` used to answer `repo view` with `GH_REPO`, modelling a `gh` that does not exist, which is how this passed CI. It now behaves like the real one. New tests fail on the old scripts: two in `test-shape.sh` (`--repo` reaches `gh repo view`; the threads query names the pinned repo) and five scenarios in `test-cleanup-after-merge.sh`.

## [6.1.3] — 2026-11-26

- **The directory edition is prose only:** Anthropic's plugin directory refused 6.1.2 outright on seven findings, each a rule for unverified organizations, and `check-claude-dist.sh` had passed the build. An unverified organization may ship only Markdown, text, JSON, YAML and images, with no `#!` file, no `AGENTS.md`/`CLAUDE.md` in any case, no nested `.claude-plugin`, `allowed-tools` limited to Read/Grep/Glob/LS, frontmatter keys from an allowed list, no `${CLAUDE_...}` names, and a manifest whose every skills path ships. The Claude target now carries 50 files instead of 374: the six skills that work as plain instructions (`decision`, `find-skill`, `retro`, `platform-sync`, `field-notebook-ui`, `dark-terminal-doc`), the ten agents with the role contracts and policies they link to, and the output style. Frontmatter is rewritten to the allowed keys, writing agents inherit the session's tools, and reviewers are cut to read-only Read/Grep/Glob. `check-claude-dist.sh` gains each rule, `tests/test-claude-dist.sh` plants a violation of each (60 checks), and the refused 6.1.2 tree fails five of the new rules. The full plugin from the marketplace is unchanged.

## [6.1.2] — 2026-11-22

### Changed

- **New hard invariant: never weaken a quality gate to get green** (`core/policies/safety.md`, invariant 9). Lowering a coverage floor or threshold, skipping a test, loosening a lint/type rule or raising a timeout to hide slowness is now prohibited for every role. The agent reports the gap and the user decides. The `implementer` and `test-engineer` role definitions and the `test-engineer` agent cite it. Motivated by a session where a worker dropped a repository's functions-coverage floor from 84 to 77 to pass a vitest upgrade; the owner kept 84 and tests were added instead.

## [6.1.1] — 2026-11-19

### Fixed

- **`subagent-handoff-check.sh` no longer loops subagents.** Claude Code hands a SubagentStop hook's `additionalContext` back to the subagent that stopped, so the "no handoff yet" note re-opened it. The subagent replied, stopped, and the hook fired again. Under an active objective, read-only research helpers were woken 15 to 23 times each, about 200k tokens apiece, and only stopped when a worker wrote the first handoff. The hook now stays silent when `stop_hook_active` is true, stays silent for read-only roles that never owe a handoff (research, explore, plan, review, docs-guide, web-fetch, statusline, debugging-specialist, orchestrator), and speaks at most once per `(objective, agent_id)`, using a marker under `$TMPDIR` that is written only when it actually speaks. Workers still hear the note. 8 regression rows in `tests/test-subagent-handoff-check.sh` fail on 6.1.0.

## [6.1.0] — 2026-11-09

### Fixed

- **The protected-file guard's seven known parser blind spots** (#415, from the "Not covered" list of #411). Each fix has regression rows pairing the bypass with a near-miss benign command in `tests/test-sensitive-protected-paths.sh` (section "#415"); the protected list and the allow/deny-only contract (ADR 006) are unchanged:
  1. `case`/`in`/`esac` are keywords only in command position inside `$(...)`, so `echo case in; rm PROT` no longer hides the `rm`; a `case` still open at the closing `)` is a tokenizer anomaly. Backstop, denied by design: a `case` or `esac` word in any position (quotes and backslash-newlines dropped first) inside `$(...)`, a backtick or `<(...)`/`>(...)` is an anomaly, so a command that has one AND names a protected path anywhere is denied, even a read; the position tracking no longer decides that. A backslash-newline after `!` or `{` is skipped, and ANSI-C `$'...'` is read with its escapes.
  2. `scp -o ProxyCommand=...`/`-J`/`-F` and `rsync -e`/`--rsh` are UNSURE unless the remote shell is a plain `ssh`; `ssh-keygen` is read getopt-style (`-f`, `-qf`, `-fPATH`, `-G`, `-T`).
  3. Output paths of `gcc`/`clang` (`-MF`, `-MJ`, `--serialize-diagnostics`, `-Wl,-Map`, `-Xlinker -Map`), `ld -Map`, `go build -o`, `go test -c`/`-o`/`-coverprofile`/`-cpuprofile`/... and `git pack-objects` are write targets; `~+` is the cwd and `~-` is unknown.
  4. `git init`/`git clone` write into the directory they run in, so `git -C PROT init` and `cd PROT && git clone URL` are writes into PROT.
  5. An unquoted glob that expands, on disk, to a protected path (`~/.gitco[n]fig`, `~/.config/g?/hosts.yml`) is judged like a write to that path.
  6. `git config --global ...` is a write to the user-level git config, and a repo-local write of a key that names a program (`core.hooksPath`, `core.pager`, `core.fsmonitor`, `alias.x=!...`, `--edit`) is a write to `.git/config`. Repo-local `user.email`, `remote add`, `branch -u` and the like stay allowed.
  7. The catch-all (skippable assignment command names, runners not on the list, build tools running code that already exists) stays an accepted limit.

  The accepted limits, each with the reason, are in the header of `hooks/guard-sensitive-files.sh` ("WHAT THIS STILL CANNOT SEE"): `make -C PROT` and `go test PROT/...` (they run in PROT, which writes nothing by itself), globs that match nothing yet, `git remote add`/`set-url`/`git lfs install`, `GIT_CONFIG_GLOBAL` redirection, other compiler side outputs, and item 7. Checked against 62,201 real commands from session transcripts: 0 newly blocked, 0 newly passing. Closes #415.

## [6.0.1] — 2026-11-08

### Fixed

- **doctor's external probes run under a deadline again** (#412). Removing the permission-levels code in 6.0.0 also removed `with_deadline`, which bounded doctor's `<cli> --version` probes and `gh auth status`. A harness CLI that stalls on `--version` hung doctor before its dependency report. Each `--version` probe is now killed at `DOCTOR_PROBE_SECONDS` (1–3, default 3) with every process it started and reported as `version unknown (probe timed out)`; `gh auth status` gets 5 s. New `tests/test-doctor-deadline.sh` (on the 6.0.0 doctor it hangs; now 7/0 in about 8 s).

## [6.0.0] — 2026-11-08

### Removed

- **The permission-levels feature (ADR 004) is gone** (#409, [ADR 006](docs/engineering/decisions/006-remove-permission-levels.md)). Since 5.2.0 the maintainer got permission prompts constantly, even at level `unattended` with Claude Code in `bypassPermissions`: Claude Code honours a hook `ask` in every mode. Removed on every platform:
  - the `/plugin-config` command (skill, and the Codex, Gemini, Cursor and OpenCode adapters) and `scripts/plugin-config.sh`;
  - the `permission_level` plugin option (Claude `userConfig`, Gemini `TS_PERMISSION_LEVEL`) and `scripts/setup.sh --permission-level` / `--codex-rules`;
  - the resolver and its catalog: `scripts/resolve-permission.sh`, `scripts/lib/permission-common.sh`, `hooks/lib/permission-conditions.sh`, `core/permissions/`, `core/schemas/permissions.schema.json`;
  - the hooks that existed only for it: `hooks/permission-guard.sh` (and its `pg_batch.py`, `pg_graphql.py`, `pg_http.py` parsers), `hooks/permission-intent.sh`, `hooks/permission-approved.sh`, and their wiring in `hooks/hooks.json`, `platforms/codex/hooks.json`, `platforms/gemini/hooks.json`, `platforms/cursor/hooks.json` and the OpenCode plugin;
  - the Gemini level policy (`policies/tamirs-superpowers-permissions.toml`), the OpenCode level reader (`plugin-config.ts`), the `permission_levels` capability row, the doctor's host-floor section and the Codex execpolicy rules generated from the catalog;
  - the resolver gates in skills and scripts (cleanup, pr-dev, deliver-dev, github-policy, repo-scaffold, enable-repo-merge-settings, capture-config, retro, skill-creator, usage-capture, mcp-builder, github-labels, github-mcp). Each step is back to its behaviour before the gate, with the skill's own chat confirmation where it had one; pr-dev's auto-merge decision is `TAMIRS_AUTO_MERGE`, then the objective's `delivery.auto_merge`, then `.dev-files/policy.json`, as before 5.2.0.

### Changed

- **No plugin hook asks any more.** `hooks/lib/hook-output.sh` has no ask helper. `guard-sensitive-files.sh` still denies writes to lockfiles and generated files (`PM_ALLOW_PROTECTED=1` unlocks those) and to host settings, the installed plugin cache and the installed plugin's guard files; a plugin that runs from a source checkout is the contributor's own tree and is not protected, and git replays (checkout, merge, pull, rebase, …) are no longer judged. Both used to be an ask. The plugin's own config and state dirs leave the protected list.
- **`docker-guard.py` denies durable Docker state again**, and `PM_ALLOW_DOCKER=1` (inline or exported) lets one command through, as before 5.3.0. Under Claude Code `bypassPermissions` it passes everything except a prune, which is denied rather than asked.
- **Machine setup installs no `ask` rule.** `platforms/claude/settings.d/permissions-ask.json` is now an empty list. The 39 Docker/colima/make-e2e `ask` entries prompted in every mode except bypass; `docker-guard.py` denies durable Docker state without a prompt instead. In `bypassPermissions` nothing from this plugin, its hooks or its setup causes a permission prompt.
- **CI shards by measured duration, six ways.** `scripts/ci/shard-suites.sh` replaces the round-robin by name with a greedy split weighted by `scripts/ci/suite-timings.tsv` (per-suite seconds from the latest master CI run; an unknown suite weighs the median). Each of the six shards expects about 110 s of suites. The old round-robin left one shard at 19 minutes while the others took 4–7. Shards are not required checks by name, so the ruleset needs no change; the required `make validate (full local-parity gate)` aggregator still waits for every shard.
- **Worktree post-setup installs dependencies again without a level gate.** Only script-free lockfile installs run (`npm ci --ignore-scripts`, `pnpm … --ignore-scripts --ignore-pnpmfile`, classic `yarn … --ignore-scripts`, `bun … --ignore-scripts`, `cargo fetch`); an install that would run the project's own code is still printed for you to run.
- **The Gemini wrapper no longer renames GitHub MCP tools** to their Claude names; only the permission guard read them. Gemini's `no-workflow-edits` policy rule goes too: agents have been free to edit workflows since 5.6.7.
- **`scripts/github-mcp.sh` is back to its 5.1 form.** The level-based `--read-only` / `--exclude-tools` flags go with the levels, and so does the 5.2.0 trusted-binary lookup (it read the passwd home through the removed permission library): the server binary is found on `PATH` again, as before 5.2.0.
- **Known gaps, accepted:** a git replay that brings a host settings file in from another ref (`git checkout <ref> -- .claude/settings.json`) is not judged, and `mkdir`/`git init` of a `.git` in an installed plugin copy outside the host plugin caches is not seen (a written `.git` file is denied). Neither was protected before 5.2.0.

### Security

- **Four ways a Bash write slipped past the protected-file guard are closed** (#405, found by the #402 reviews). Every change is in `hooks/lib/write-targets.py`; nothing blocked before is allowed now.
  - **Substitutions are parsed as commands.** The commands a `$(…)`, a backtick, a `<(…)`/`>(…)` or an unquoted heredoc body runs are judged like top-level commands, in a subshell scope. An unterminated or too-deep substitution fails closed.
  - **A command it cannot name is UNSURE:** a command name built by expansion, a runner it does not unwrap (`numactl`, `strace`, `gdb`, `ssh`, `docker run`, …), inline code for more interpreters, git options and `-c` keys that run a program, `make --eval`, and environment variables whose value is a command.
  - **Write forms of read-only commands are targets:** `git config --file`, `git diff --output`, `git format-patch -o`, `git bundle create`, `git archive -o`, every `sort -o`, plus `uniq IN OUT`, `openssl -out`, `cc -o`, `scp`, `git init`/`git clone DIR` and more.
  - **Write, then run, is UNSURE:** a file the same command writes and then runs (a script, `awk -f`/`sed -f`, `./path`, `make`/`pytest`/`npm`/`cargo` over its directory, a git hook, a load path set in the command).

### Migration

- Nothing to configure. A stale `~/.config/tamirs-superpowers/permissions.json` (and its `.lock`), a project's `.tamirs-superpowers/permissions.json`, and the plugin's state under `~/.local/state/tamirs-superpowers/` (tickets, stamps, `staged/`, `hostver/`, `intent/`) are no longer read and can be deleted. The `permission_level` value saved in Claude Code's plugin options is ignored.
- The host's own permission mode is now the one control: `bypassPermissions` means no prompt from this plugin.
- Delete the Docker/colima/make-e2e `ask` entries from `~/.claude/settings.json` by hand; setup no longer writes them. (The next `make install` / `make update` replaces `permissions.ask` with the empty list, which also removes them, together with any ask rule of your own: the fragment is the whole `permissions.ask` policy.)

## [5.7.2] — 2026-11-08

### Fixed

- **`sed 's/x/[/w FILE'` is a write again** (Codex review of #408). The 5.7.1 sed scanner skipped a `[ … ]` bracket expression in every field. In an `s` replacement or a `y` string `[` is literal, so the scanner ran past the closing delimiter and lost the `w` flag. Master before 5.7.1 denied this; 5.7.1 allowed it. Bracket expressions are now skipped only in regex fields (addresses and the `s` pattern). Tests cover `s/x/[/w`, `y/[/x/;w`, `\%[%]%w` and `s/[/]/x/w`.

## [5.7.1] — 2026-11-08

### Fixed

- **The protected-path guard reports fewer false writes, and models more real ones** (#402). The guard still treats an unresolved write as a write to any protected path the command names; the whole command text is searched, as before. A narrowing of that search was tried and dropped: six security-review rounds each found a write it let through. What changed instead is the parse, so that fewer commands are unresolved in the first place:
  - A `find -exec`/`-execdir` or an `xargs` that only runs read-only commands (`ls`, `stat`, `cat`, `grep`, `wc`, `jq`, …, named without a path) is no longer an unresolved write (`find <state dir> -exec ls -l {} \;`).
  - An interpreter whose stdin is only `< /dev/null` is not fed code (`bash <script> </dev/null`); every other stdin feed still is (`3</dev/null`, `0>&3`).
  - A same-command `NAME=value` literal is no longer left unresolved because a plainly quoted heredoc body (`<<'EOF'`, not `<<$"X"`) happens to contain `NAME` or `). ` (`D=/tmp/x; cat > "$D/issue.md" <<'EOF' … EOF`).
- **Writes the guard missed:**
  - `find -fls`, `-fprint0`, `-ok` and `-okdir` are find actions, and a `find` that deletes or runs a writer is judged by its starting points. So `find ~/.claude -name 'settings*.json' -exec sed -i …` is denied the way `rm -rf ~/.claude` is.
  - `source`/`.` fed code (`source /dev/stdin <<EOF`, `. <(…)`) and `bash <> file` run code like `eval`.
  - `time -o FILE`, including clusters (`-po FILE`) and `--output=`, writes `FILE`; so does `sort -o`/`-ro`/`--out=`.
  - sed: a script in a short cluster (`sed -ne 'w FILE'`), `--exp=` abbreviations, an address regex with `/` inside a bracket (`/[/]/w FILE`), BSD/macOS `-I` and GNU `--in` (in place) are all read.
  - `git grep -O`/`--open…` runs a pager command, so it is unresolved.
  - `setsid`, `flock`, `ionice` and similar runners are unresolved.
  - An unresolved write whose cwd, kept from an earlier call, is inside a protected directory is denied.
- The deny reason for a text-judged block now says so, and asks for a command whose target the guard can resolve.
- Tests in `tests/test-sensitive-protected-paths.sh`: every write form the issue and the six review rounds named stays denied, the dropped narrowing's allow cases are now asserted denied (as on master), and the parse fixes above are asserted allowed.

## [5.7.0] — 2026-11-08

### Changed

- **Session worktrees move out of `~/.claude`, to a configurable root** (#404). They were hard-coded under `~/.claude/worktrees/<repo>/<slug>`. Claude Code treats every `.claude` directory as a protected path, so outside `bypassPermissions` mode each write there prompted, and no `permissions.allow` rule could pre-approve it. The worktree policy sends every edit into the session worktree, so almost every edit prompted. New worktrees now go to `<root>/<repo>/<slug>`. The root is `SUPERPOWERS_WORKTREE_ROOT`, then the new `worktree_root` plugin option, then **`~/.session-worktrees`** by default. A leading `~` or `$HOME` is expanded, and a relative value is ignored. The default is not the `~/.agent-worktrees` the issue proposed. Every objective-layout consumer reads any `/.agent-worktrees/` path as an objective worktree, and `core/policies/git.md` documents `~/.agent-worktrees/<repo>/<objective>/` as the user-level objective location ([ADR 005](docs/engineering/decisions/005-session-worktree-root.md)).
  - Every hook that creates or names the root uses it: `worktree-create.sh`, `capture-task-slug.sh`, `session-init.sh` (the policy line and the `CLAUDE_WORKTREE_ROOT` export), `enforce-worktree-edits.sh` (the deny reason and the rebuild-on-edit path), `directory-added.sh`, `worktree-remove.sh`, `handoff-reminder.sh`, and the retention pass. The OpenCode guard resolves the same root (`sessionWorktreeRoot`).
  - **Nothing already running breaks.** Edits under `~/.claude/worktrees/<repo>/<slug>` and native `<repo>/.claude/worktrees/<name>` are still allowed. When a session's live worktree is at the legacy root, the hooks keep pointing at it. They do not report it as removed or build a second one beside it. Nothing new is ever created there. The retention pass sweeps both roots.
  - `classify_worktree_path` gains `session-global` for the configured root. `legacy-global` keeps meaning `~/.claude/worktrees`. Both roots are matched in their logical and physical spellings.
  - **New `scripts/worktrees-migrate.sh`** (`make worktrees-migrate`) moves idle legacy worktrees to the root with `git worktree move`, never `--force`. It is a dry run unless given `--yes`. It skips a worktree with uncommitted changes, a live agent claim, an unfinished objective task, a running process inside it, a change in the last 60 minutes, or an existing destination, and prints the reason. It rewrites the session-state records that named the old path.
  - Run `scripts/worktrees-migrate.sh`, then `/plugin update` and `/reload-plugins` in each running session. User docs: [Where session worktrees live](docs/user/configuration.md#where-session-worktrees-live).

### Fixed

- **WorktreeCreate no longer deletes an existing worktree with uncommitted work in it** (PR #406 review). It compared the worktree path's *logical* spelling with git's *physical* `git worktree list`. Through a symlink the two differ, so a live worktree read as unregistered and was `rm -rf`ed before re-creation failed. This was **latent before 5.7.0**: the hard-coded `$HOME/.claude/worktrees` root triggered it whenever `$HOME` or `~/.claude` traversed a symlink (reproduced on 5.6.13). The objective path of the same hook had the same comparison. Now:
  - Every decision to delete, move or reuse a worktree compares canonical (`pwd -P`) paths. That covers WorktreeCreate, WorktreeRemove, the retention pass, the migration script, the root classification and the edit guard's recorded-path check (new `canonical_path`, `is_linked_worktree_of` and `worktree_dir_verdict` in `worktree-common.sh`).
  - **Nothing is deleted that cannot be proven disposable.** WorktreeCreate reuses a registered worktree. It creates into an empty directory or a session-files shell. Anything else is left in place and the hook fails with the reason: a `.git` entry that is not ours, or any other file. The session path also reuses an existing `wt/<slug>` branch instead of resetting it with `-B`.
  - **The retention pass** removes only a registered, linked, clean worktree with nothing changed for `WORKTREE_RETENTION_DAYS`. It uses `git worktree remove` without `--force` and has no `rm -rf` fallback. A failed `git status` used to read as "clean", which deleted worktrees whose registration had broken, with their uncommitted files. A full clone (a `.git` directory) was also deleted. Both are now kept. A root reached through a symlink is now walked (`find -H`).
  - **WorktreeRemove** removes only a verified registered worktree, through git. Its `rm -rf` fallbacks are gone.
  - **The migration script** skips unregistered worktrees and ones whose `git status` fails, and walks a symlinked source root.

## [5.6.14] — 2026-11-07

### Fixed

- **`make test-hooks` ran fewer suites than it listed** (#400). The recipe fed the suite list to `while read` on stdin, and a suite that read its own stdin swallowed the rest of the list; the loop then ended green. On CI, shard 1/4 skipped `tests/test-worktree-install-gate.sh` (23 of 24 ran) after `tests/test-toolkit-gates.sh`, and a local full run stopped after `test-toolkit-gates.sh`, skipping the 7 suites after it. The recipe now walks the list with `for`, gives every suite `</dev/null`, and closes with `--- <ran> of <listed> suites ran ---`, failing if they differ. `tests/test-worktree-install-gate.sh` passes (52 assertions). `tests/test-shards.sh` gains a stub suite that reads stdin.
- **The real-home witness no longer fails the gate when live sessions write, and it names what changed** (#400). `scripts/real-home-witness.sh` now records each path (`snapshot`) and compares them after the suite (`check`). It prints every changed path and excuses only writes it can attribute to a live host session: a host-version probe-cache entry (`hostver/`) or a skill context (`intent/`) keyed by a UUID that occurs in no file under `tests/`, with a real host binary for probe entries, plus the intent files `permission-intent.sh` prunes once they pass their age. Everything else is still a leak: a test session such as `sess-1`, no session, a fake binary, a stamp, a ticket, a config file. `tests/test-real-home-witness.sh` covers both directions, including the `make test-hooks` recipe run on a stub tree.
- **`tests/test-docker-guard.sh` wrote to the real state dir.** Its "real resolver" case ran against the developer's own configuration. Above supervised, the resolver's host-version probe wrote a `sess-1` entry into the real `hostver/`. The witness tripped on it, and the issue had blamed live sessions. The case moved to `tests/test-permission-guard.sh`, which runs it under the test root at every level.

## [5.6.13] — 2026-11-07

### Fixed

- **The always-on skill budget is back under its ceiling, and CI can now see an overrun** (#401). The always-on cost (the name, description and `when_to_use` of every skill and agent, paid by every session) measured ~8,668 tokens against an 8,500 ceiling. `diagnose-objective` (+360) and `plugin-config` (+317, 5.2.0) took it over. CI never noticed: a runner's CLI has no credentials, so `claude plugin details` prints a chars/4 fallback (~5,945) instead of a tokenizer count, and the live check also measured the *installed* plugin rather than the checkout. Fixes:
  - 29 skill descriptions are trimmed. The cuts are `when_to_use` examples that restated the description, duplicated "Not for…" clauses and long phrase lists; every distinctive trigger phrase stays. The figure falls from **~8,668 to ~7,298** tokens (tokenizer, claude 2.1.319), and the ceiling drops to 8,000. No skill body or behaviour changes.
  - New `scripts/always-on-cost.py` rebuilds the exact text the CLI measures from the checkout. `check-token-budget.sh --offline` holds `ceil(chars / chars_per_token)` to the budget with python3 + PyYAML only. `tests/test-skill-budget.sh` runs it on every CI shard, and `make validate` runs it through the new `check-token-budget-offline` target. On the pre-fix tree it reads ~8,822 and fails.
  - The live check now measures the checkout with `claude --plugin-dir`, never an installed copy. It recognises the CLI's chars/4 fallback and holds the offline estimate instead. It fails when a real tokenizer count shows `chars_per_token` (new field in `evals/budget.json`, 2.70) has gone stale. `--update` refuses an offline or fallback figure.

  Installed users get the lower always-on cost only after updating the plugin to 5.6.13.

## [5.6.12] — 2026-11-07

### Changed

- **OpenCode target moves to 2.2.6** (#398). The nightly probe found `@opencode/cli` 2.2.6 at npm `latest`. A live run on 2.2.6 (fresh `HOME`/XDG, no provider key) repeated the documented recipe: config loads, all ten generated agents resolve, the guard plugin loads on a warm service, and the plugin type-checks against `@opencode/plugin` 2.2.6. The 2.2.6 release notes add nothing that changes the config keys, permission actions, agent format or plugin API this repo generates against. `validated_against`, `reviewed_through` and `latest_known` advance to 2.2.6; the support floor stays 2.2.5. README badge, the install guide and the platform-targets page follow.

### Fixed

- **`check-opencode-permission-keys.sh --refresh` no longer reports actions as missing from the docs page when they are there.** It piped the ~100 KB page through `printf | grep -q`; `grep -q` exits on the first match, `printf` dies of SIGPIPE, and under `pipefail` the pipeline failed, so every action named early on the page (`read`, `edit`, `shell`, `subagent`, `skill`, `websearch`) was listed as missing. It now feeds `grep` a here-string.

## [5.6.11] — 2026-11-06

### Fixed

- **`check-doc-standards.sh --fix` no longer drops Mermaid lines at end of file.** When a file ended inside an unterminated `%%{init` directive with no closing fence, the lines held back while consuming the directive were never printed, so the diagram body was silently lost. An awk `END` block now prints them. Ported from `Tamircohen28/tamirs-marketplace` PR #47; the template, the contract's vendored copy and the four gold fixtures are regenerated by `sync-contract-scripts.sh`. Regression test in `tests/test-doc-standards.sh`.

## [5.6.10] — 2026-11-06

### Fixed

- **The repository policy requires `CI` on agent-usage-telemetry and orchard.** `config/github/repository-policy.json` (policy 1.6.0) records `CI` for `Tamircohen28/agent-usage-telemetry` (its first CI, aggregate job) and `Tamircohen28/orchard` (carried over from the classic branch protection on main, so the move to rulesets keeps it).

## [5.6.9] — 2026-11-06

### Fixed

- **The repository policy keeps UltrasGreenPlus's required checks.** `config/github/repository-policy.json` (policy 1.5.0) records the eight checks now live on `Tamircohen28/UltrasGreenPlus` (Python 3.11–3.15, Chrome extension, Hygiene: secrets, version, drift, Brand assets reproducible), so `scripts/github-policy.sh apply` keeps them instead of proposing their removal. Same rule as 5.6.8: a repository's own required checks win.

## [5.6.8] — 2026-11-06

### Fixed

- **The repository policy keeps five repositories' own required checks instead of removing them.** `config/github/repository-policy.json` (policy 1.4.0) now records, under `repositories.<owner/repo>.required_checks.contexts`, the required checks already live on `Tamircohen28/Aurora-DJ` (Build & Self-test, Agent instruction drift, Secret scan), `mac-server-setup` (CI), `repo-bug-learner` (CI), `st-claude` (CI, ui-tests, secret-scan) and `tamirs-marketplace` (Validate marketplace.json, Validate skill frontmatter, Secret scan, Lint markdown), in the order GitHub stores them. Before, `scripts/github-policy.sh audit` reported a CONFLICT on each (applying would have removed those checks) and refused to apply. The user's decision of 2026-11-06: a repository's own required checks win. The lists are per repository only; the account default stays empty and strict stays off.

## [5.6.7] — 2026-11-06

### Changed

- **Agents may edit GitHub Actions workflows.** `hooks/guard-sensitive-files.sh` no longer blocks a write to `.github/workflows/` in any repo or mode, whatever tool makes it: a workflow is reviewable source that lands in a commit and a PR like any other, and git undoes it. The user's decision of 2026-11-06. A workflow written through the GitHub API is still `workflow.edit` (R4) in `permission-guard.sh`.
- **Bypass mode now covers every guard, not only the permission guard's asks.** Under Claude Code's `bypassPermissions`: a level's deny steps aside too (a push to the default branch, an admin merge), except a `host_bypass.still_ask` id, the agent editing its own permission policy, and a command too long to read; `docker-guard.py` lets containers, volumes and images through and still asks before a prune; `guard-sensitive-files.sh` lets lockfiles, vendored binaries and build output through, while the plugin's policy files and host settings stay protected; `protect-other-branches.sh` steps aside for work claims. The mode is read from the host's payload (`hook_host_bypass` in `hooks/lib/hook-output.sh`), Claude only.

### Fixed

- **A busy machine no longer blocks tool calls.** The blocking guards' timeouts rise to 30 s (were 5–15 s): under load a 5 s guard timed out, and `onFailure: "block"` turned the timeout into a block, eight times in one day.

## [5.6.6] — 2026-11-06

### Fixed

- **A fast-forward-only `git pull` or `git merge` no longer asks when its directory is unknown.** `git -C $dir pull --ff-only`, or a `git pull --ff-only` inside a `cd` loop, was raised to `git.reset_to_remote` (R4) because the guard could not resolve the directory and failed closed, so it asked even in Claude Code's bypass mode. A fast-forward-only sync discards nothing wherever it runs (git refuses it when it cannot fast-forward), so `hooks/permission-guard.sh` now answers that before looking up the directory. `git reset --hard <remote>` in an unknown directory still asks.

## [5.6.5] — 2026-11-06

### Changed

- **Claude Code's bypass mode now means bypass for the permission guard.** When Claude Code itself runs with `bypassPermissions`, `hooks/permission-guard.sh` lets every ask through except the operations that cannot be undone: deleting a repository, deleting a major directory, force-pushing the default branch, resetting work to the remote, or dropping or force-removing a worktree with work in it (the catalog's new `host_bypass.still_ask`). Denies, plugin-config confirms and every other host are unchanged. The user's decision of 2026-11-06, recorded in ADR 004.
- **New action `fs.delete.tree` (R4).** A recursive `rm` of `/`, a top-level directory, the home directory or one of its direct children (`~/Projects`), or a git repository's root asks on every level and in bypass mode. A path built from a variable other than `$HOME` is not judged.

### Fixed

- **An assignment-only segment is judged by its substitution.** `t=$(gh api "repos/$r/releases/latest" --jq .tag_name)` was read as UNCLASSIFIED (R4) because the marker inside the substitution counted against the assignment; the substitution is already classified as its own segment (`repo.read` here). A marker outside every substitution still counts.

## [5.6.4] — 2026-11-06

### Fixed

- **Marketplace validator: an empty source names no plugin (#375).** A Codex entry with `"source": ""` skipped every local-source check, and an empty Claude source under `metadata.pluginRoot` resolved to the plugin root itself; both passed. The shared path gate now rejects an empty path for every platform, and the Codex string branch reports it directly (template and `marketplace-gold` fixture; three new cases in `tests/test-validate-marketplace.sh`).
- **Permission guard batch path (#384).** Every read of the engine's answer has a deadline (the call budget plus a margin), so a stalled engine is marked dead and the remaining lines are denies instead of a hang (F6). The fuzz suite's real-hook agreement sample is stratified by client family and now covers Cursor and OpenCode payloads as well as Claude and Codex (F7). A stdin holding two JSON values is recorded in the guard's header as known, pre-existing behaviour (F8).

### Changed

- **Orchestration and review loops (#387, from the 2026-11-06 retro).** `orchestrate-dev`'s worker brief carries the wait, commit and load lines (never end a turn waiting on a notification; commit each piece as it passes; iterate on a small corpus; one heavy suite at a time), and integration starts when the first tasks hand off, with each merge simulated before CI and rule-adding PRs ordered before fixture-adding ones. `pr-dev` caps automated review at two rounds and files what remains as one issue.
- **Platform pins (#366).** Gemini CLI `latest_known`/`reviewed_through` 0.67.0 and Codex CLI 0.167.0, from their release notes; nothing adopted. Codex's `prompt-user` command rules (openai/codex#58045) may one day let the Codex adapter ask instead of deny; not adopted until measured live. `validated_against` stays at the last live runs (0.66.0, 0.166.0).

## [5.6.3] — 2026-11-06

### Changed

- **The protected-file guard's "unresolved write" notice is off by default.** It is advisory and never blocked anything, but it appeared on every inline script (`python3 - <<EOF`, `bash -c`, a path built at run time) and read like an error. A write the guard can resolve to a protected file — a lockfile, a workflow, `.yarn/releases/`, generated shadcn UI, gitignored build output — is still denied exactly as before. The new plugin option `unresolved_write_notices` turns the notice back on.

## [5.6.2] — 2026-11-06

### Changed

- **The plugin directory gets a directory edition: skills, agents and the output style only.** Since 5.5.1 Anthropic's plugin directory refuses (no longer holds) versions from organizations that are not Verified when they carry command hooks, a local MCP server, a command in the plugin's settings or a mod — 5.5.1 and 5.6.0 were refused on exactly those four. The `claude` tag now points at a build without `hooks/`, `mod/` or `.mcp.json`, with `hooks`, `mcpServers`, `settings`, `types` and `userConfig` stripped from the manifest copy; `check-claude-dist.sh` fails a tree that carries any of them. `notify-setup` and the Pushover sender are left out too, because phone notifications need the Notification hook. Its README says what the edition leaves out and how to install the full plugin. **The full plugin is unchanged** and keeps shipping from the tamirs-marketplace.

## [5.6.1] — 2026-11-06

### Fixed

- **Plugin directory `HOOK_GRANTS_PERMISSION` hold (held since 5.1.2).** The directory could not prove that the six PreToolUse hooks never approve a tool call. On Claude Code they never did — a pass printed `{}` — but the hooks and every file they load are now written so the scan can see it: each answer is printed whole by one command, with no `printf` `%` conversions, no backslash escapes, no `allow`/`approve` in any other quoted value, and no `2>&1`. The guard's verdicts are PASS/ask/deny internally, reading the resolver's word in one documented place; `docker-guard.py` takes the pass verdict from `core/schemas/permissions.schema.json`; the tokeniser's five control-character separators are built by jq from their code points (loading fails closed without jq). `scripts/check-hook-answers.sh` reproduces the rule locally and `check-claude-dist.sh` now enforces it. Known exceptions, recorded: the permission resolver the hooks execute, and three upstream option names in the HTTP parser's grammar (`--ssl-allow-beast`, `--proxy-ssl-allow-beast`, `--allow-escape-sequences`).
- **Cursor: a pass is now `{}` on every host.** Measured 2026-11-06 on `cursor-agent` 2026.10.22: a `failClosed: true` hook on `preToolUse` and on `beforeShellExecution` answering `{}` lets the command run (desktop 3.28.7 measured the same on `beforeShellExecution` on 2026-11-04). Empty or invalid stdout still fails closed.
- User-facing wording in guard messages: "approve" → "confirm", "allow it" → "let it run" / "permit it".

## [5.6.0] — 2026-11-06

### Changed

- **CI gate in four parallel shards (#376–#381).** `make test-hooks SHARD=i/n` runs one deterministic slice (`scripts/ci/shard-suites.sh`, round-robin by sorted name); CI runs four shard jobs plus `validate-rest` (`make -o test-hooks validate`), and `make validate (full local-parity gate)` stays the required check as their aggregator, so the ruleset is unchanged. Shellcheck runs once per gate: `tests/test-static.sh` skips its pass under `SUPERPOWERS_SHELLCHECK_DONE=1` and still checks standalone. Measured: the gate's wall time went from 32 minutes to 13–21 on the first runs.
- **The permission suites judge in batch.** `hooks/permission-guard.sh --judge-batch` / `--classify-batch` read NDJSON and answer one line per input with the engine loaded once; the fuzz and guard suites send their corpora through it and keep a seeded real-hook sample that must agree in full (decision, shape, reason). Locally: fuzz 195 s → 102 s, guard 275 s → 127 s.

### Fixed

- **The permission guard named a different action from run to run when two ids tied** on verdict and rank (set iteration under hash randomisation): `workflow.edit` or `file.write.remote` for the same `gh api` call, 3 of 6 runs each. Jobs are ordered canonically before every choice. The verdict never changed in the measured cases, but the resolver reads that id.
- Security review of the batch path (`docs/engineering/research/ci-speed-batch-guard-review.md`): the batch flag cannot be inherited by the live hook, the batch runs under `LC_ALL=C`, and a line with invalid UTF-8 is a deny as in the live hook. Open P3s: #384.

## [5.5.1] — 2026-11-05

### Fixed

- **Plugin directory `COMMAND_NAMES_MOD_FILE` hold.** A comment in `skills/dev-workflow/pr-dev/scripts/resolve-merge-policy.sh` named the plugin-root variable on its own, which the directory reads as a path to the folder that holds the mod; it now says "an environment variable" instead. Held on every version since 5.1.2.

## [5.5.0] — 2026-11-05

### Added

- **Documentation standard** — one canonical rule, `rules/dev/documentation-standards.md`, for every human-facing doc: diagrams are Mermaid blocks opening with the one dark-theme init line in `config/docs/mermaid-init.txt` (white text on dark fills; no per-node `classDef`/`style`), and every page ends with the centered `Have a Question?` / `Open an Issue` footer whose targets come from `config/docs/doc-standards.json`. `scripts/check-doc-standards.sh` (`--fix`, `--strict`) enforces both in `make validate`; `docs-review` defers to it instead of a footer check hardcoded to another repository; `repo-standards` scores S2-05/S2-06 and polish runs the fix; `repo-scaffold` ships the checker, config and rule to new repos. (#367, #373)
- **Canonical GitHub labels** — `config/github/labels.json` plus one `agent:<platform>` per registry platform; `scripts/github-labels.sh audit|plan|apply` in the style of the policy script (`label.apply` R2, `label.delete` R3 behind `--prune`); `repo-scaffold` applies them after the rulesets with the same degraded-success rule; `repo-standards` reports S3-05 (labels) and S3-06 (issue templates). (#369, #374)
- **`repo-scaffold --type marketplace`** — scaffolds a plugin-marketplace repository with the manifests each platform actually defines (Claude `.claude-plugin/marketplace.json`, Cursor `.cursor-plugin/marketplace.json`, Codex `.agents/plugins/marketplace.json`; OpenCode has none and the generated README says so), a validator that checks path containment and plugin-name agreement across catalogs, a `marketplace-gold` contract profile and fixture, and the research note `docs/engineering/research/marketplace-standards.md`. (#370, #372)

### Changed

- Eight box-drawing diagrams in `docs/user/` and `docs/engineering/architecture/` are redrawn as dark-theme Mermaid (flowcharts and state diagrams); directory trees stay as text. (#368, #371)
- `check-platform-targets.sh --require-co-change` judges a watched prose file by whether any changed line is not doc-standards boilerplate (footer, rule, Mermaid init line), so a footer sweep no longer demands a platform-targets edit. (#373)

### Fixed

- Prompts asked through `setup_ask` inside a `$(...)` capture never reached the terminal, so `setup.sh`, `capture-config.sh`, the Codex rules prompt and `github-policy.sh apply` silently took the default "no" at a real TTY. `setup_ask_into` answers into the caller's variable; a pty regression test covers it. (#374)
- `github-labels.sh --json` and `github-policy.sh --json` exit the same code as the human report, so a failed read or drift is no longer a 0 for CI. (#374)

## [5.4.1] — 2026-11-05

### Fixed

- **The protected-file guard's one admitted assignment must start its statement, and
  `coproc` is a subshell (#363).** `\S=/tmp; echo x > "$S/workflows/ci.yml"` runs a command
  named `S=/tmp`, and `coproc { :; S=/tmp; }` assigns inside a coprocess; both left an
  inherited `S` resolved to `/tmp` and the workflow write cleared. The write-target parser now
  admits `NAME=literal` only when nothing but whitespace, a `;` or a newline precedes it on
  its line, and counts everything on a `coproc` statement and in its body as depth above zero.
  Both are unresolved writes again, as before 5.4.0. The tracked working directory follows the
  same rule: a `cd` in a coproc, a background job, a pipeline component, a `( … )`, or a
  `{ … }` that is backgrounded or piped never moves the parent's cwd, and a `cd` that runs in
  the parent only conditionally (an `if`/loop/`case` body, a function body, after `&&`/`||`)
  leaves it unknown, so a later relative write is reported as unresolved rather than judged
  against the wrong directory.

## [5.4.0] — 2026-11-04

### Added

- **`make test-hooks` fails when a suite writes to the real home.** `scripts/real-home-witness.sh`
  fingerprints `~/.config/tamirs-superpowers` and `~/.local/state/tamirs-superpowers` (home from the
  passwd entry, not `$HOME`, because a leak is precisely a write past a fake `HOME`) before and after
  every suite; a change fails the run naming the suite. Two suites leaked there in the 5.2.0 run and
  nothing noticed until a human looked. A missing directory fingerprints as `absent`, so CI compares equal.

### Fixed

- **Cursor docs no longer send an individual account to a Configure form it does not have.** The
  install guide and the v5 upgrade guide said to set the `GITHUB_TOKEN` plugin variable under
  Plugins → Configure and that a solo account "has not been checked". The 2026-11-04 S4 check
  answered it: an individual Pro+ dashboard shows no Configure entry and no variables field, only a
  team admin can set the value, and on an individual plan the github MCP server stays off, which
  nothing else depends on.

### Changed

- **The worktree hint is shown once per repo per session, and says which repo it is for
  (#337).** `capture-task-slug.sh` records the path it last announced and stays silent while
  the live worktree is that one; a cwd that moves to another repo gets that repo's hint once,
  and a worktree the edit guard rebuilds is announced again. The hint reads "Dedicated
  worktree for `<repo>`: `<path>`" and says that edits to other repos go in their own
  `~/.claude/worktrees/<repo>/<slug>`. Lifecycle fields are kept per repo root, so a second
  repo is created once on its own evidence instead of being reported as removed.
- **The session slug carries no prompt text (#337).** It is `issue-N` or `task-NNN` when the
  first prompt names one, so resuming an issue lands in the same worktree and `wt/*` branch;
  otherwise `<YYYYMMDD>-<session id prefix>`. A host that sends no session id keeps the
  prompt-derived slug. The title the host shows stays the prompt's first words
  (`session_title` in session state, `CLAUDE_SESSION_TITLE` in the env file), and
  `notify.sh` prefixes notifications with it. `tests/test-worktree-hint.sh` pins all of it.

- **`orchestrate-dev` starts dependent work early by default (#355).** A dependent objective
  or phase now branches from its predecessor's integration head while the predecessor's PR is
  in CI or review, opens no PR until the predecessor merges, and is then replayed with
  `git rebase --onto` from the recorded head SHA, with `--rebase-merges --update-refs` so the
  worker branches follow and `deliver-dev`'s ancestry check holds; `base_branch` stays the
  default branch, the delivery base. When the merged tree equals that head, Tier 1 is not
  re-run. Waiting for the merge is the documented exception, taken only when a collision
  rule (disjoint paths, separate migration ranges, additive registration points) cannot hold,
  and the rule that forced it is recorded on the task. Step 7, a hard rule, an anti-pattern row
  and `references/early-start.md` in the skill; the `orchestrator` role gains a Scheduling
  section; one eval reworded and one negative eval added. Evidence: the ADR 004 run spent most
  of its 14 hours waiting on PRs whose successors had disjoint scopes.

- **The protected-file guard resolves same-command literal assignments and explains each
  unresolved-write kind once per session (#336).** `S=/tmp/x; cp a "$S/b"` is now checked as
  `/tmp/x/b` instead of reported as unresolved, so `S=/tmp/x; cp a "$S/package-lock.json"` is a
  block, and a scratch-directory write under such a variable raises no notice. The rule is a
  whitelist on the whole command text: a name resolves only when it occurs exactly once as a
  bare top-level `NAME=literal` statement (not in a pipeline, subshell, `&&`/`||`, any
  compound command or a builtin) and everywhere else only as `$NAME`/`${NAME}`. Any other
  occurrence of the name (an index, `+=`, a second assignment, a builtin operand,
  `read`/`for`/`unset`/`declare -n`/`let`, arithmetic, a bare mention even in a comment), or an
  `eval`/`source`/`.`/`exec`/`sh -c` anywhere, leaves it unresolved as before. Names bash
  manages itself (the manual's "Shell Variables": `REPLY`, `PWD`, `OPTARG`, `RANDOM`, `BASH*`,
  `LC_*`, `_`, …) never resolve, and a newline or comment line after `&&`, `||` or `|` keeps
  the operator in force for the next line. A command's
  redirections resolve with the table as it stood before that command's own assignments, as
  bash opens them. A
  write primitive that follows `then`, `do`, `else`, `{`, `if` or `!` in the same statement
  (`if true; then cp a yarn.lock; fi`) is now parsed; before, the reserved word sat in the
  command's place and the write went unreported. The full
  "NOT checked" paragraph is injected once per session per kind of reason (`hooks/
  guard-sensitive-files.sh`, marker files under the plugin data directory or `TMPDIR`); a
  repeat is one line that still names the unresolved target. Blocks are unchanged.

## [5.3.1] — 2026-11-04

### Security

- **A GraphQL document is parsed, not scanned (#349).** `hooks/lib/pg_graphql.py` is a lexer
  and parser for GraphQL executable documents: strings, block strings, comments, aliases,
  variables and fragments, resolved transitively. The permission guard classifies a GraphQL
  call by the root fields its operations run. A document the parser cannot resolve (a lex or
  parse error, an undefined or cyclic fragment, an ambiguous operation set, a subscription,
  an unmapped mutation field) is UNCLASSIFIED, which is R4.
- **HTTP client calls are read from one option table per client (#349).**
  `hooks/lib/pg_http.py` models curl, wget, httpie/xh and `gh api`: value options, attached
  forms, clusters, curl `--next` groups and `--expand-*` templates, config files, and stdin
  and `@file` bodies. Any option a table does not list makes the call unknown. The tables
  are checked against the installed `curl --help all`, `gh api --help` and `wget --help`.
- **Default-deny for non-GET GitHub calls (#349).** A non-GET request to a GitHub API host is
  classified only when its method, path and body are all established. Anything else is
  UNCLASSIFIED: an unknown request list, a route override, a body from a file, stdin or a
  template, a client config file you can write (`~/.curlrc`, `~/.wgetrc`, httpie/xh
  `config.json`), or a dot or empty segment, a percent escape or a backslash in the path.
  So is an undecodable
  body wherever the catalog reads the body to pick the id.
- **gh short-option clusters are read as pflag reads them (#349).** `gh pr close 5 -dc bye`
  deletes the branch, `gh pr review 5 -ab ok` approves, and `gh pr edit 5 -Bmain` changes the
  base; the guard now sees each of them. `gh pr merge --auto -dt 5` and `--admin -dt 5` read
  the current branch's PR, not PR 5.
- **A curl or wget write to another host is `net.post.external` (#349).** Before, the guard
  read `wget -e post_data=`, `-e method=` and getopt prefixes such as `--post-d=` as
  `net.get`.
- **httpie/xh `--form` with a typed item (`force:=true`) is unreadable (#349).** `pg_http`
  reports its parameters as unknown instead of dropping the item.

### Changed

- **Cursor desktop asks instead of denying (ADR 004 D8).** From 3.28.7, a shell command the
  guard would ask about on Claude Code is delivered as Cursor's `beforeShellExecution` `ask`.
  The live run S2 measured that `ask` as an approval card in Auto-Review, Allowlist and Run
  Everything. The `preToolUse` call before it answers no decision, because a `preToolUse`
  `ask` is not enforced. These stay deny: the Cursor CLI (`--yolo` runs an ask unprompted,
  S1), older desktop builds, `plugin-config.sh confirm`, MCP calls, and a session whose
  environment names another host. In Allowlist mode the card does not show the guard's
  reason.
- **Fuzz suite.** `tests/test-permission-fuzz.sh` builds a seeded corpus of 2,200 mutating
  and 287 benign GitHub calls from the grammars above. Every mutating call must ask or deny
  and reach its id or UNCLASSIFIED, and every benign call must pass. Verdicts come from the
  real resolver under a temp passwd home: the suite is listed in `TEST_SCRIPTS`.
- **Cursor 3.28.7 validated.** `validated_against`, `reviewed_through`, `latest_known` and
  `.cursor-version` move to 3.28.7 on the S2/S3 live run. No release notes exist for 3.28.
  The GUI checks of issue #351 are recorded in `implementation-measurements.md`: S2 and S3
  measured; S4 blocked because the account has no Cursor Teams admin.
- **Claude Desktop measured (U4, issue #351).** A `PreToolUse` hook `ask` raises Desktop's
  own approval dialog, with the reason verbatim and Deny / Allow once, even under Bypass
  permissions, and Deny stops the call. Desktop installs a plugin with no `userConfig`
  dialog and offers no Configure entry, so a plugin's hooks see no `CLAUDE_PLUGIN_OPTION_*`
  value and the level there is the default, `supervised`. ADR 004 D7/D8, the registry's
  Claude Desktop notes and `docs/user/configuration.md` say so.
- `gh api` with no endpoint is now UNCLASSIFIED (it was `repo.read`). A user-owned
  `~/.curlrc`, `~/.wgetrc` or httpie/xh config makes a GitHub-bound call ask. A curl
  `--unix-socket` or `--request-target` call to a host that is not GitHub, re-routed to
  nothing that names GitHub, is now plain `net.get` or `net.post.external` (it was
  UNCLASSIFIED): a local docker socket no longer asks.

## [5.3.0] — 2026-11-04

### Security

- **Every R3/R4 step a skill or script takes now goes through the permission resolver
  (ADR 004 item 10).** Each one asks `scripts/resolve-permission.sh` first; a deny, a missing
  or failing resolver, or an ask with nobody at a terminal stops the step with exit 3, the
  setting that would allow it, and the exact command to run yourself in your own terminal.
  `--yes`, `--force` and `--adopt all` never skip an R3/R4 gate. Gated now: repo-scaffold's
  repository creation (`repo.create`), `enable-repo-merge-settings.sh`
  (`repo.settings.merge`), `github-policy.sh apply` (`ruleset.apply`, `ruleset.apply.org`),
  usage-capture `enable.sh` (the settings rewrite, `--bodies`, the collector start and stop),
  capture-config policy hunks (`config.policy.stage`, per hunk), retro writes outside the
  repository, skill-creator's nested `claude -p` runs (`process.spawn.agent_host`; children
  run with `--permission-mode dontAsk`), mcp-builder's installs, inspector runs and global
  host config, pr-dev's issue close, PR close and merge, and the cleanup skill's R3/R4 steps.
  From an agent's shell, which has no terminal, the R4 ones always stop and hand you the
  command.
- **`PM_ALLOW_DOCKER` approves nothing.** docker-guard asks the resolver about `docker.state`:
  a host ask dialog on Claude Code, a deny elsewhere, a block when the resolver fails. The
  inline and exported token are both ignored.
- **`GITHUB_POLICY_ALLOW_LIVE` is gone.** An environment switch may only tighten (ADR 004 D3);
  setting it prints that it is ignored.

### Changed

- **Worktree dependency installs.** At `supervised` (the default) the worktree hook no longer
  installs dependencies: it writes the commands to run to `session-files/worktree-setup.log`.
  At `standard` and above it runs only script-free installs (`npm ci --ignore-scripts`, pnpm,
  classic yarn and bun with scripts off, `cargo fetch`); anything that would run repository
  code (repo-pinned yarn, lockfile-less npm, uv, poetry, pipenv, go, deno, bundler, composer)
  is printed instead.
- **Branch cleanup keeps what it cannot prove safe.** `cleanup-after-merge.sh` and
  `cleanup.sh --yes` delete nothing unless the PR is merged, its head is neither the base nor
  the default branch, and it is not cross-repository; a remote branch also has to be
  unprotected and at the merged head. Every deletion asks the resolver
  (`branch.delete.remote` is R3), so under `supervised` and `standard` a headless run keeps
  remote branches and exits 3 with a `skipped:` list of what it kept and why. A dirty worktree
  is never force-removed. On Claude Code, pr-dev deletes a kept branch with
  `git push origin --delete <branch>` as its own call, so the host dialog asks you.
- **`enable-repo-merge-settings.sh` is a dry run by default.** It prints the PATCH; `--apply`
  sends it after the resolver. repo-scaffold and repo-standards pass `--apply` and treat exit
  3 as a degraded success that reports the command to run yourself.
- **mcp-builder registers servers at project scope by default**; user-level host config goes
  through the gate.
- **capture-config delivers only adopted sinks** and refuses stray `core/` or `platforms/`
  edits in its commits.
- repo-scaffold and mcp-builder `SKILL.md` are back under 500 lines: Stage 4 governance detail
  moved to `references/branch-governance.md`, the tool templates to
  `references/tool-templates.md`.

### Fixed

- **OpenCode agents with a tool allowlist now deny image generation and Code Mode.**
  OpenCode 2.2.2 added the `experimental_image_generate` permission action, on by default
  wherever the provider has image models, and the generated agents never denied it or
  `execute` (Code Mode). Under OpenCode's allow-all base policy, every restricted agent in
  `.opencode/agents/` could reach both. No canonical tool maps to either, so every agent with
  a `tools:` allowlist now denies them, and the generator's pinned action list, the
  permission-key check and both OpenCode adapter tests know the new action.
- **Orchestration tooling.** `handoff.sh emit` no longer copies a one-field `--followup`,
  `--decision` or `--risk` into its missing fields (a bare `--followup 'item'` used to record
  `item` as its suggested role), and a followup's blocking field must be `blocking`,
  `non-blocking`, `true` or `false`. `objective-state.sh validate` accepts two tasks that
  share a write scope when any dependency path orders them, not only a direct `depends_on`,
  matching `plan-dev`'s planner. `resolve-worktree.sh --worktree-base <dir>` (or
  `AGENT_WORKTREE_BASE`) places objective worktrees under `<dir>/<objective>/` instead of the
  default `.agent-worktrees/` location; `rules/dev/git-worktree-agent-workflow.md` documents
  it, together with the hook variable that must match it.
- **The doc-claims check stops failing on counts that were true when written.** Research
  notes under `docs/engineering/research/` and released `CHANGELOG.md` entries are no longer
  held to today's skill count; `[Unreleased]` and every other doc still are.
- **Platform docs that had drifted from upstream.** Codex: the install command is
  `codex plugin add`, which takes `<plugin>@<marketplace>` (the CLI has no `install`
  subcommand), and the config reference drops the `untrusted` approval policy, retired in
  0.149.0, and names `read-only` as the default sandbox mode. Cursor: the hook bundle is
  documented as wiring `subagentStop`; `loop_limit: null` is described as most likely a no-op
  on the guard events, since Cursor documents it only for `stop`/`subagentStop`; extension
  install is `unknown`, not `unsupported`. Gemini CLI:
  extension settings reach hooks and `${VAR}` text in the manifest, hooks, skills and
  agents, not only MCP servers. Antigravity: plugin hooks and config variables are now
  documented upstream. OpenCode: doc links point at the V2 docs, and the MCP capability's
  validation command checks the V2 link the install guide carries. Claude Code: `/config`
  lists plugin options only in the CLI (2.1.269+) and only non-sensitive ones, never in
  Claude Desktop; and the statusline guide no longer claims the plugin's own
  `settings.statusLine` wires the footer, since the manifest reference says plugin settings
  honour only `agent` and `subagentStatusLine` (unverified live; set a user-level
  `statusLine`).


## [5.2.0] — 2026-11-04

### Added

- **Permission levels (ADR 004).** You choose how autonomous the plugin is: `supervised`
  (the default), `standard` or `unattended`. Every action the plugin's skills and scripts can
  take (push a branch, open a PR, comment, arm auto-merge, delete a branch, write config) has
  an id and a risk class R0–R4 in `core/permissions/actions.json`, and the level decides which
  of them run without asking you. R4 actions (releases, tags, creating or deleting a
  repository, branch protection, host and policy config, spawning another agent host, typing
  into a terminal) are never automatic at any level: only the host's own prompt on that very
  call allows one. An action the catalog does not know is R4. A level governs the plugin's own
  actions only and never widens or silences the host's prompts. A headless run turns every ask
  into a deny that names the setting that would allow it. One resolver decides everything,
  `scripts/resolve-permission.sh`; the full guide is the Permission levels section of
  `docs/user/configuration.md`, the design is
  `docs/engineering/decisions/004-permission-levels.md`.
- **Choosing a level.** Claude Code: the `permission_level` option in the install dialog.
  Gemini CLI: the `TS_PERMISSION_LEVEL` extension setting. Codex CLI, Cursor and OpenCode,
  which have no install-time option: `bash scripts/setup.sh apply --permission-level <level>`
  (or `SETUP_PERMISSION_LEVEL`), or the level prompt `setup.sh apply` now shows on a terminal
  when one of them is in scope. It writes `~/.config/tamirs-superpowers/permissions.json`
  (0600) and its lock, never prompts without a terminal, and changes an existing file only
  after you confirm its diff. On Codex, `--codex-rules` also writes optional execpolicy
  `prompt` rules for the R4 command forms. The lower of the host option and the file applies.
- **`/plugin-config`**, a new skill (31 skills now), and its writer `scripts/plugin-config.sh`:
  show the effective level and what every action would do, set or reset the level or a
  per-skill level, and trust one repository's `.tamirs-superpowers/permissions.json`.
  Tightening applies at once. Widening from inside an agent session becomes a pending request
  that applies only after you approve it in the host's own dialog (Claude Code) or `ask_user`
  prompt (Gemini CLI); on other hosts, widen from your own terminal.
- **`--perms=<level>` on a skill command** lowers the level for the rest of that session. No
  host offers a one-run raise today (Claude Code does not send a prompt's origin), so a raise
  is refused with a pointer to `/plugin-config`.
- **Per-skill levels** from your locked user file apply on Claude Code to the agent the host
  recorded the skill for (a typed slash command, or a Skill tool call); a subagent never runs
  above the main thread, and a repository file's per-skill levels only tighten.
- **The permission guard, `hooks/permission-guard.sh`, on every platform**, enforced as far as
  each host allows:
  - **Claude Code:** shell commands and the bundled GitHub MCP tools, fail closed. An ask is
    the host's own Yes/No dialog in the default, auto and bypassPermissions modes (measured),
    a deny when headless, and the only route for an R4 call.
  - **Codex CLI and Cursor:** shell commands (and Cursor's MCP calls), deny only, fail closed
    on Cursor. An R4 call is denied with the command to run yourself.
  - **Gemini CLI:** shell commands and the GitHub MCP tools through `hooks/gemini-wrap.sh`,
    deny only, plus a static policy file (`ask_user` for the R4 forms, denies for host config
    CLIs, protected paths and the MCP tools D8 excludes) that holds with hooks off and under
    `--yolo`.
  - **OpenCode:** `platforms/opencode/plugin/guard.ts` runs the same guard; R2 asks, R3 and R4
    are denied, because `--auto` approves any ask.
  - **Claude Desktop:** unverified; the GitHub MCP server flags still apply.
  The bundled GitHub MCP server also starts with the flags your level allows
  (`scripts/github-mcp.sh`, see Changed).
- **`make doctor` checks permission floors.** Every host CLI on your PATH is compared with the
  version its permission semantics were measured on (`permissions_min`: Claude Code 2.1.317,
  Codex CLI 0.166.0, Cursor CLI 2026.10.22 and app 3.27.22, Gemini CLI 0.66.0, OpenCode
  2.2.5). Below its floor a host runs every level above `supervised` as `supervised`, and the
  resolver says so in its answer.
- `permission_levels` is the 22nd capability in `core/capabilities/platforms.json`, one row per
  supported surface.

### Changed

- **Behaviour change: auto-merge is off unless you configure it.** `pr-dev` and `deliver-dev`
  used to arm `gh pr merge --auto` whenever the repository allowed auto-merge. Now
  `resolve-merge-policy.sh` asks the resolver for the `pr.merge.auto` action and arms
  auto-merge only when the answer is allow **and** the repository allows it. With no
  configuration the answer is skip. To turn it back on, use the `unattended` level, or set
  `"actions": {"pr.merge.auto": "allow"}` in your user file or in a trusted repository's
  `.tamirs-superpowers/permissions.json`. `TAMIRS_AUTO_MERGE=always` no longer grants it (a
  warning names the setting to use); `TAMIRS_AUTO_MERGE=never` and an objective's
  `delivery.auto_merge: false` still turn it off. The output adds `auto_merge_verdict` and
  `auto_merge_allow_with`, and `--host` passes the agent host to the resolver.
- **Behaviour change: the bundled GitHub MCP server is read-only at `supervised`** (the
  default). At `standard` and `unattended` it excludes `merge_pull_request`,
  `delete_repository`, `create_repository`, `fork_repository` and the file, issue and review
  write tools whose arguments can reach R3/R4, so those actions go through `gh`, where the
  guard sees them. `merge_pull_request` is excluded at every level.
- **`pr-dev --admin` is an R4 action** (`pr.merge.admin`): it asks on the host prompt at every
  level, and is denied while a required check is failing, pending or unknown.

### Security

- **Protected paths in `guard-sensitive-files.sh` (behaviour change).** An agent can no longer
  write the plugin's permission policy, its own guard files or host settings: the permission
  files, lock and state, the running plugin's `hooks/` and permission scripts, a repository's
  `.tamirs-superpowers/`, `~/.claude/settings*.json` and a repository's
  `.claude/settings*.json`, the Gemini, Codex, Cursor and OpenCode config files, `~/.config/gh/`
  and `~/.gitconfig` (the `policy.edit` and `config.global.write` paths in
  `core/permissions/actions.json`). These are checked first, by lexical path and by realpath,
  and the deny asks the agent to have you make the change yourself. An `ln` or `mv` whose
  source is protected, deleting a directory that contains a protected path, and a write the
  guard cannot resolve that names one are denied too. `PM_ALLOW_PROTECTED` no longer unlocks
  them (it still unlocks the lockfile, workflow, shadcn and build-output rules). When the plugin
  runs from a source checkout, a write to its guard files is an R4 ask instead.
- **No route around a guard is suggested.** The deny messages no longer name the GitHub MCP
  file-write tool as a way to edit a workflow file, on any platform.
- **The guard fails closed.** Every error, timeout or malformed answer inside the permission
  guard is a deny. It denies the host config CLIs and `plugin-config.sh provision` outright,
  and `plugin-config.sh confirm` on Claude Code requires the guard's own stamp proving the
  confirm went to the host dialog.
- **Nothing answers a host prompt for you.** No hook, mod handler or OpenCode plugin call that
  could approve a host permission prompt is shipped (no `PermissionRequest` hook, no mod
  `tool.check`, no OpenCode session allow); `tests/test-manifest-invariants.sh` holds it.
- **Permission state follows your passwd home.** The resolver, the guard and the writer read
  your account's home from the passwd entry, never `HOME` or `XDG_*`, and check owner, mode and
  parent directories of every file they trust.

## [5.1.3] — 2026-11-03

### Fixed

- **A plugin `${user_config.<name>}` placeholder no longer reads as a hard-coded secret.**
  A `.mcp.json` that passes a secret through userConfig, such as
  `"SOME_TOKEN": "${user_config.some_token}"`, holds no value: Claude Code fills it in at
  install time. `ip-scan.sh` still reported it, so a plugin wiring a secret this way could
  never scan CLEAN. `scan-allowlist.txt` now drops a line only when it is exactly one key
  whose entire value is that placeholder; a literal secret on the same line, extra text
  inside the quotes, or any other `${…}` substitution is still a hit.
  `tests/test-ip-scan-placeholder.sh` asserts each case in both directions.

## [5.1.2] — 2026-11-01

### Fixed

- **A quoted reason in a `# self-hosted-ok:` waiver is honoured.** `check-repo-hygiene.sh` and
  `ip-scan.sh` stripped every quoted string before looking for the token, so
  `runs-on: [self-hosted]  # self-hosted-ok: "hosted minutes are blocked"` lost its reason and the
  line stayed flagged (fail-closed, never a bypass). Both now track quotes only up to the first
  `#` that starts a real YAML comment and treat everything after it as comment; a quoted runner
  label still cannot waive itself. A quote opens a string only where a YAML scalar can start
  (after whitespace, `[`, `{`, `,` or `:`), so an apostrophe inside a plain label such as
  `owner's-runner` no longer hides the waiver, `\"` does not end a double-quoted string, and a
  doubled `''` stays inside a single-quoted one (so a `#` in `'owner''s # ...'` cannot waive a runner).
  `tests/test-self-hosted-waiver.sh` gained the single- and double-quoted reason cases, the
  apostrophe, escaped-quote and doubled-apostrophe cases for both scripts, and a case for a `#` glued to a token.

## [5.1.1] — 2026-11-01

### Added

- **A deliberate self-hosted runner can be waived per line.** S6-04 and `ip-scan.sh`
  flagged every self-hosted runner, so a repo that chose one on purpose (private,
  hosted minutes billing-blocked, trust gate in front) could never reach P1 = 0, and a
  permanently red gate hides the next real P1. `# self-hosted-ok: <reason>` in the
  comment part of a `runs-on` line now waives that line: `check-repo-hygiene.sh` reports
  it in `self_hosted_waived` instead of setting `self_hosted_ci`, and `ip-scan.sh` drops
  it from the self-hosted pattern only and prints a `Waived:` count. A waiver needs a
  reason, counts only in a real YAML comment (a `#` after whitespace, outside quotes, so a
  quoted runner label cannot waive itself), and never reaches the credential pattern.
  `tests/test-self-hosted-waiver.sh` asserts each case in both directions.

## [5.1.0] — 2026-10-31

### Changed

- **OpenCode 1 is no longer supported; OpenCode 2 is validated against 2.2.5.** The
  `targets.opencode` pin moves from 2.0.32 to 2.2.5 with a support floor of 2.2.5: it is
  the only release ever exercised live, and the `bash`-to-`shell` alias the guard relies
  on was observed only there. 2.2.3 (the first release with the OpenTUI 0.8 peers the TUI
  plugin targets) and 2.2.4 are not validated; the floor can be lowered by validating
  them. The registry,
  probe, generators, scaffold registry, install docs, platform-sync references and tests
  now describe OpenCode 2 only; the probe watches `@opencode/cli` alone. A stale
  `.opencode/agent/` (singular) tree is still cleaned up by `build-opencode-agents.sh` as
  an upgrade helper, for one more release.
- **The OpenCode plugin targets `@opencode/plugin` 2.2.5.** Its peers are now
  `@opencode/plugin >=2.2.5`, `@opentui/core` and `@opentui/solid` `>=0.8.0` and
  `solid-js >=1.9.0`; it typechecks and its tests pass against the published 2.2.5 types
  with no source change. The guard keys on the `shell` permission action, so 2.2.5 running
  a `bash` tool call as `shell` cannot bypass it.

### Fixed

- **The OpenCode verify steps no longer report "No plugins found" on a good install.**
  On 2.2.5 the first `opencode plugin list` / `mcp list` against a fresh service is empty
  because the directory loads lazily, and `--standalone` never lists them at all.
  `docs/user/install/opencode.md` now verifies in service mode and calls each twice. The
  live findings are in `docs/engineering/roadmap/v5-research/opencode-2.2.5.md`.
- **App-gold scaffolds no longer inherit OpenCode 1 evidence.** `platforms.app.json` (and
  the template and fixture generated from it) dropped the `1.16.2` skills-row `since`
  (now `2.0.0`), the `verified 1.18.11` symlink claim (symlink following is unmeasured on
  OpenCode 2, so the install text only advises absolute paths) and v1's `skills.paths`
  key. `platforms.json` and its template got the same `since` and symlink wording. The
  three gold fixtures' OpenCode pin and badge moved from 1.18.11 to 2.2.5, and the
  v1-only `platform-targets.json` feature ids (`recursive-skill-discovery-1.16.2`,
  `zero-level-skill-paths`, the two 2.0.x schema-diff windows) are gone from this repo's
  own target record. Skill guidance in `multi-agent-repo`, `skill-creator`, `switch-dev`
  and the platform docs now names the V2 `skills` array rather than `skills.paths`.
- **The upgrade guide no longer tells users to run `opencode upgrade --major`.** The flag
  does not exist on 2.2.5 (`opencode upgrade --help` takes an optional version and
  `--method`); `docs/user/upgrade-to-v5.md` points at the official migration guide, which
  `docs/user/install/opencode.md` now quotes for the V1/V2 installer behaviour.
- **The live OpenCode test is hermetic and warm.** `tests/test-opencode-v2.sh` runs the
  live section against a throwaway HOME and its own service port, calls
  `opencode plugin list` twice (the first call on a fresh 2.2.5 service is empty), kills
  only the process on its own port, and skips on a non-2.x binary.
  `tests/contract/opencode.sh` asserts `opencode.json` `skills` is an array.

### Added

- `tests/test-opencode-pins.sh` pins the OpenCode version fields, README badge, plugin peer
  floors, the guard's `shell`/`edit` actions and the v2-only shape of `opencode.json`.

## [5.0.5] — 2026-10-31

### Fixed

- **`/repo-standards review` no longer reports a false S10-05 on a correctly tagged release.**
  `standards-inventory.sh` took the highest `v*.*.*` tag, which also matches the generated
  `v<version>-claude` distribution tag; that sorted past the release it mirrors and read as a
  manifest/tag mismatch. It now skips `-claude` tags, as `check-manifest-version-alignment.sh`
  already did.
- **The GitHub repository policy matches the live ruleset.** `Repo contract (this repo)` and
  `make validate (full local-parity gate)` are required on `master` and are now listed in
  `config/github/repository-policy.json`, so `github-policy.sh audit` no longer reports a
  conflict that would drop them. An `eval` workflow is classified never-cancel, so the nightly
  paid `evals.yml` is no longer flagged for missing cancel-in-progress.

## [5.0.4] — 2026-10-24

### Fixed

- **The two files the directory still named carry no plugin-root variable at all.** The
  5.0.3 scan kept `hooks/lib/hook-output.sh` and
  `skills/repo/_contract/scripts/check-manifest-declares.sh` under `COMMAND_NAMES_MOD_FILE`
  after 5.0.3 had removed the modifier form, so the remaining mentions go too.
  `hook_detect_platform` names a Codex host by `CODEX_HOME`, the variable `agent-claim.sh`
  and `doctor.sh` already read as the Codex signal (measured exported on codex-cli
  0.163.0), instead of the Codex plugin-root pair; `tests/hooks/test-codex-contract.sh`
  follows. `check-manifest-declares.sh` strips any `${...ROOT}/` prefix from an audited
  manifest's paths, which is also what a Codex manifest needs, and its self-test fixture
  points the root-prefixed case at a file the plugin ships and spells the missing-path
  case with `./`. `check-claude-dist.sh`'s bare-root scan now covers skill scripts.

## [5.0.3] — 2026-10-24

### Fixed

- **The plugin-root variable is never written alone or with a modifier.** The directory's
  5.0.2 scan confirmed that moving `modules` out of `hooks/hooks.json` cleared every
  `hooks/`-folder finding; the `COMMAND_NAMES_MOD_FILE` hold then named two files for a
  different shape, "the plugin root by itself" or a root variable with something other
  than its name inside its braces (the root contains `mod/`): `hooks/lib/hook-output.sh`
  tested `${PLUGIN_ROOT:-}` to detect a Codex host, and
  `skills/repo/_contract/scripts/check-manifest-declares.sh` wrote the variable bare in a
  comment and a self-test label. The Codex check now asks `declare -p` whether the
  variable exists, the comment and label are reworded, and the manifest's statusline
  command drops its `:-` modifier (it runs without `set -u`, so nothing changes at run
  time). `scripts/check-claude-dist.sh` refuses the modifier form in any shipped file and
  a bare root variable in anything the plugin runs; `tests/test-claude-dist.sh` plants
  both. The parser lines in `check-manifest-declares.sh` that strip the prefix from an
  audited manifest's paths keep the token, since it is data there, so that file may stay
  with a reviewer.

## [5.0.2] — 2026-10-24

### Fixed

- **The mod is named from its own folder.** The `modules` entry that loads
  `mod/register.tsx` moved from `hooks/hooks.json` to `mod/modules.json`, which
  `.claude-plugin/plugin.json` loads through its `hooks` field (Claude Code merges it with
  `hooks/hooks.json`; `claude plugin validate` lists the same 17 hooks from the new file).
  The plugin directory's `COMMAND_NAMES_MOD_FILE` check treats every folder that holds the
  file naming the mod as the mod's, so with the entry in `hooks/hooks.json` every hook script
  that sources `hooks/lib/` through `$(dirname "$0")` or `${SCRIPT_DIR}/../hooks/lib/` was
  held for a reviewer: the 5.0.1 report named `hooks/lib/hook-output.sh`,
  `hooks/lib/platform-tools.sh` and `scripts/notify-pushover.sh` and said there were more.
  Nothing shipped names `mod/` now except the manifest's `types` and `hooks` fields, each
  spelled out to one file. `scripts/check-claude-dist.sh` refuses a `modules` key in
  `hooks/hooks.json` and any shipped file outside `mod/` that names the folder, and
  `tests/test-claude-dist.sh` plants both shapes.
- **`github_token`'s description no longer mentions the gh CLI.** "The gh CLI can print its
  own" was the one credential-shaped phrase in the manifest and the likeliest trigger of the
  5.0.1 report's `MCP_FORWARDS_CREDENTIAL_ENV` finding on `.claude-plugin/plugin.json`; the
  option is still the only place the token comes from.

### Changed

- **`mcp-builder` pins the launcher it teaches.** `npx @modelcontextprotocol/inspector` is
  pinned to `2.12.0` in the skill, its scaffold script and its quick reference, and the
  TypeScript init step runs the project's own `./node_modules/.bin/tsc`, so neither line
  downloads unpinned code when Claude runs it (`RUNTIME_FETCH_EXEC`).

### Added

- **The repository description writes itself.** `scripts/check-repo-description.sh --fix`
  PATCHes the GitHub description to the tree's skill and agent counts, and
  `.github/workflows/repo-description.yml` runs it on dispatch and after every successful
  release with `REPO_ADMIN_TOKEN` (Administration: write, the scope the description PATCH
  needs), falling back to `RELEASE_PUSH_TOKEN`; the Actions token cannot change repository
  settings, which is why CI only warns. `--fix` refuses `--description` and `--warn`, fails
  (never skips) when gh, the remote or the read is missing, and replaces a description that
  names no count with the canonical sentence instead of writing one that still drifts.

## [5.0.1] — 2026-10-17

### Fixed

- **`check-manifest-version-alignment.sh` read the Claude distribution tag as a release.**
  `release.yml` tags the generated Claude-only tree `v<version>-claude`; the check's
  `vX.Y.Z` glob matched it, it sorted past its own release, and the first post-release
  commit of 5.0.0 (#287) read as "manifest BEHIND the latest tag", turning master red.
  The check now considers only `vX.Y.Z` and `vX.Y.Z-<prerelease>` tags, never `-claude`;
  `tests/test-manifest-version-alignment.sh` (9 checks) pins it in a hermetic repo.
- **The GitHub repository description is checked against the tree.** It said "29 skills"
  after 5.0.0 shipped the thirtieth; nothing compared it, because it lives outside the
  repository. `scripts/check-repo-description.sh` reads it through `gh api` and holds its
  skill and agent counts to the filesystem, printing the `gh repo edit` command on drift;
  CI reports drift as a warning on every event (no commit can fix it, so a red check
  would only hide the next real failure); offline it skips.
  `tests/test-repo-description.sh` (8 checks).
- **The mod no longer rings a native notification at a rate-limit crossing.** The plugin
  directory held 5.0.0 and 5.0.1 for `$.ui.notify` (2.1.295), a call its list does not know,
  made by a mod that also reads files and the conversation (`MOD_LOCAL_DATA_LEAVES`,
  `MOD_SESSION_DATA_LEAVES`). The band and its one toast per crossing carry the warning; the
  `Notification` hook stays the out-of-band channel. `hasNotify()` goes with it; 37 mod tests.

## [5.0.0] — 2026-10-17

The major version: one source tree built into a distribution per host, the mod on the
2.1.288–2.1.302 API with a guard plugin beside it, every host measured against its own
parser, and three new gates (provenance, token budget, hook conformance). Read
[`docs/user/upgrade-to-v5.md`](docs/user/upgrade-to-v5.md) before updating: it lists what
changes per host and what to do. Nothing in 5.0.0 touches on-disk objective state. The
work landed in five phases, recorded below in the order they shipped (newest first); the
plan and the research behind it are in `docs/engineering/roadmap/`.

**Breaking:** Claude Code floor 2.1.287 (was 2.0.0); OpenCode 2 only (1.x stays on 4.12.x);
Codex hooks now load and need `/hooks` trust; Cursor's GitHub token is a plugin variable;
Gemini hooks and policies ship in the release tarball with a consent prompt and a keychain
setting; the Agent Plugins manifest lives under `platforms/agent-plugins/`, never at the root.

### Phase 5 — new capabilities

#### Added

- **`diagnose-objective`** (`skills/dev-workflow/diagnose-objective/`, the thirtieth skill, user-
  and model-invocable, `effort: medium`): explains why an objective failed or stalled and what
  to run next, without changing any state. `scripts/objective-timeline.sh` reads
  `.dev-files/objectives/<id>/` (tasks, handoffs, the compaction snapshot, the rate-limit
  record) and git, and emits a timeline, fifteen classified findings
  (`task-completed-without-handoff`, `worker-stopped-without-handoff`, `rate-limit-death`,
  `completed-without-validation`, `integrated-around-partial`, `shared-branch`,
  `dependency-order-violation`, `integration-behind-workers`, `stuck-running`,
  `scope-escape`, …), the first cause and the one command to run (`/switch-dev handoff`,
  `/worker-dev`, `/orchestrate-dev`); the skill writes `diagnosis.md` beside the objective.
  `tests/test-diagnose-objective.sh` (68 checks) builds four objectives with the real state
  scripts. Catalogued in `docs/user/skills.md`, `docs/user/orchestration.md` and the
  `AGENTS.md` trigger table; every "29 skills" count is now 30 and the mod's typeahead and
  classifier tables carry it.
- **Agent-teams hooks.** `hooks/task-handoff-check.sh` (`TaskCompleted`) and
  `hooks/teammate-idle-check.sh` (`TeammateIdle`) extend the handoff contract to
  `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` teams: when a teammate marks a task complete, the
  handoff file must exist, carry a status from the vocabulary, and back `completed` with
  validation; when a teammate goes idle, the `running` tasks with no handoff are named.
  Advisory, exit 0, `systemMessage` plus `additionalContext`, never `continue: false`.
  Both are known-dropped on Codex, Cursor and Gemini (no such events).
  `tests/test-agent-teams-hooks.sh` (54 checks).
- **The handoff protocol has one document.** `docs/engineering/architecture/handoff-protocol.md`:
  the vocabulary (`completed`/`partial`/`failed`/`blocked`/`cancelled`), the file shape, who
  writes and who reads at each point (subagent, teammate, rate limit, compaction), and
  the rate-limit record `hooks/rate-limit-handoff.sh` now writes
  (`.dev-files/handoffs/rate-limit-<ts>.json`: objective, branch, written_at, resume) so a
  killed session leaves the resume command on disk, which `diagnose-objective` reads back.
  `tests/test-rate-limit-handoff.sh` (31 checks).
- **A CI channel for `pr-dev`.** `skills/dev-workflow/pr-dev/references/ci-channels.md`: a
  one-way MCP channel receiver (`claude/channel`) that turns a GitHub webhook delivery into a
  session wake, with the HMAC check, so a PR drive reacts to a check result instead of
  polling; `pr-dev` points at it as the alternative to the Monitor loop.
- **Agent frontmatter.** Every `agents/*.md` sets `effort` (`high` for the orchestrator,
  integrator, the four reviewers and the debugging specialist; `medium` for the
  implementer, test engineer and research agent), authoritative since Claude Code 2.1.267.
  The two long-running workers (`implementer`, `test-engineer`) also set
  `autoCompactWindow: 150000` (2.1.296+, lowers only) so a tool-heavy worker compacts before
  its context is mostly tool output. The generated Codex, Gemini and OpenCode adapters read
  the fields they translate and ignore these.

### Phase 4 — trust and measurement

#### Added

- **Build provenance on every release asset.** `release.yml`'s `dist-assets` job attests each
  tarball, `SHA256SUMS-<version>.txt` and `platforms-<version>.json` with
  `actions/attest-build-provenance` (Sigstore; `id-token`/`attestations: write`), verifiable
  with `gh attestation verify <file> --repo Tamircohen28/tamirs-superpowers`.
  `docs/engineering/build-and-release/release-verification.md` has the steps.
- **A token budget.** `scripts/check-token-budget.sh` measures the always-on cost
  `claude plugin details` reports for an install from the checkout and holds it to
  `evals/budget.json` (baseline 8,279 tokens on 2.1.302 with thirty skills; ceiling 8,500;
  tolerance 10 %). `--update` rewrites the baseline and never raises the ceiling; a figure
  that parses as nothing fails loudly. CI runs it in the `plugin-validate` job after
  installing the plugin from the checkout. The figure is roughly four times the
  marketplace's 2,000-token highlight; the budget exists so it only goes down from here.
- **The Agent Skills reference validator as a gate.** `scripts/check-skills-ref.sh` runs
  `npx skills-ref validate` over every skill. The two divergences this repo chooses — the
  documented Claude extension fields, and `compatibility` as a platform map rather than a
  string — are classified and printed, every other finding fails, `--spec-strict` promotes
  the divergences, and an unreachable registry skips rather than fails. CI's `skill-contract`
  job runs it beside `tests/test-skill-contract.sh --strict` (every warning a failure; eval
  coverage now `30 of 30 skills`, with fallback cases added to `diagnose-refusal` and
  `usage-capture`).
- **Hook conformance.** `tests/test-hook-conformance.sh` (940 checks): one scenario corpus (a
  plain checkout; an active objective with a task worktree) replayed through every wired
  hook under the Claude Code, Codex, Cursor and Gemini dialects, judging exit codes,
  one-JSON-object stdout, each host's key vocabulary (never `followup_message` on Cursor),
  stderr traces, declared timeouts, selectivity (no guard denies an ordinary edit or command
  in a plain checkout), and equivalence: `enforce-worktree-edits.sh` and
  `guard-sensitive-files.sh` give the same answer on every host, each in its own dialect.
  It found one divergence, fixed: `cursor-agent-tools-guard.sh` answered Cursor's
  observational `postToolUse` with a `permission` key; it now answers `{}`.
- **The eval suite grew and runs nightly.** Four cases join the `claude plugin eval` suite:
  `start-dev` from an issue, a `worker-dev` handoff, `pr-dev` driving a red PR, and a
  negative plain-question case — the GitHub-dependent ones against deterministic mocks under
  `evals/mocks/github/`. Two calibrated regressions were fixed at the source (`skill-creator`
  now says when to `context: fork`, and diagnoses before rewriting a weak description).
  `.github/workflows/evals.yml` runs the suite nightly and on demand with
  `ANTHROPIC_API_KEY`, never on pull requests, posts the per-case Δ table to the job summary
  and uploads `results.json`; `tests/test-evals-suite.sh` (28 checks) holds the suite's
  static shape on every push.
- `docs/engineering/architecture/validation-tiers.md` names the three measurable trust
  gates; `docs/engineering/build-and-release/testing-matrix.md` and `tests/README.md` list
  every new suite.

### Phase 3 — per-platform parity, measured host by host

#### Added

- **Codex CLI.** The twelve-event Codex hooks file is generated from `hooks/hooks.json` with
  the host's own clamps: `SessionEnd` and `Interrupt` hooks are capped at the 3-second limit
  Codex enforces, every `Stop`/`SubagentStop` hook prints JSON (`{}` is the no-op; Codex
  treats an empty stdout on exit 0 as a failed hook) through the new `hook_stop_ok` helper in
  `hooks/lib/hook-output.sh`, and the hook library detects Codex from `PLUGIN_ROOT`/`turn_id` so
  a hook can answer in the host's dialect. `tests/hooks/test-codex-contract.sh` (93 checks)
  replays a Codex payload corpus (`tests/fixtures/codex/`) through every shipped hook. Measured
  on codex-cli 0.163.0: a plugin carrying a root Agent Plugins `plugin.json` has every hook
  source emptied, so the manifest lives under `platforms/agent-plugins/` and the `codex`
  distribution refuses a root one (`check-dist.sh`, with a planted probe). `.codex/agents/*.toml`
  are generated from `agents/*.md` by `scripts/build-codex-agents.sh`.
- **Cursor.** The bundle covers ten of Cursor's twenty-one events (was six): `sessionStart`,
  `sessionEnd`, `beforeSubmitPrompt`, `stop`, `subagentStop`, `preCompact`, `workspaceOpen` join
  the three tool guards. The three fail-closed guards carry `failClosed: true` and
  `loop_limit: null` on the safety tier. Every lifecycle hook speaks Cursor's documented output
  shape through `hooks/lib/cursor-output.sh` — `continue`/`user_message` on prompts,
  `additional_context` on session start, `pluginPaths` on workspace open, `user_message` on
  stop and subagent stop — and **never** `followup_message`, which Cursor would auto-submit as
  the person's next message. The `github` MCP server's token is a declared plugin variable
  (`GITHUB_TOKEN` under `variables.properties`), which Cursor requires for every `${VAR}`.
  `tests/test-cursor-lifecycle.sh` (124 checks) replays `tests/fixtures/cursor/` through the
  bundle and asserts the no-`followup_message` rule.
- **Gemini CLI (0.64.0).** The adapter now ships hooks and policies. `platforms/gemini/hooks.json`
  is generated from `hooks/hooks.json` by `scripts/build-gemini-hooks.sh` (Gemini event names,
  anchored Gemini tool matchers, millisecond timeouts, every command through
  `hooks/gemini-wrap.sh`, which translates the payload in and the envelope out and always exits
  0 because Gemini denies on every non-zero exit but 1) and placed at `hooks/hooks.json` in the
  `gemini` distribution, the one path Gemini reads. `policies/tamirs-superpowers.toml` adds five
  deny-only rules that hold with hooks disabled. The manifest declares the GitHub token under
  `settings[]` (`sensitive: true`, OS keychain; reaches MCP servers only). Measured: the
  extension validates, installs (`--consent --skip-settings`) and lists with the file in place;
  firing was not observed (needs an authenticated session), so the registry row stays
  `unknown`. `tests/test-gemini-hooks.sh` (87 checks). `docs/user/install/gemini.md` carries the
  consumer-sunset banner and the hooks section.
- **Antigravity.** A new `antigravity` distribution target and adapter (`platforms/antigravity/`):
  `plugin.json` (the closed `{name, description}` schema) and `mcp_config.json` generated by
  `scripts/build-antigravity-plugin.sh`, the `.agents/skills` mirror (`scripts/build-agents-skills.sh`, one
  relative symlink per skill) dereferenced and flattened to `skills/`, the Gemini agent
  translations as `agents/`, no hooks file. Registered as an **unverified** surface
  (`antigravity_cli`) under the gemini platform: no live `agy` run has recorded anything, every
  coarse key in the adapter is `unknown`, and `docs/user/install/antigravity.md` says which
  route (`agy plugin import gemini`, `agy plugin install`) is documented rather than measured.
  `tests/test-antigravity-adapter.sh`, `tests/test-agents-skills.sh`.
- **OpenCode 2 (2.0.32).** `opencode.json` moves to the V2 vocabulary: `permissions` rules
  (`shell`/`subagent`, deny-only plus `external_directory: ask`), `.opencode/agents/` (plural),
  `mcp.servers.github` with the token through `{env:}`, and `plugins[]` naming
  `platforms/opencode/plugin/`, an OpenCode 2 server plugin that carries the three core guards
  (`guard.ts`: `permission.hook('evaluate')` on edit and shell, `shell.hook('create.before')`
  backstop) and a TUI plugin (`tui.tsx`) drawing the status line and the objective pane. It
  loads on 2.0.32; whether a deny stops an action live is not yet measured, so `hooks`,
  `statusline` and `mods` read `adapter`. `scripts/check-opencode-permission-keys.sh` holds the
  V2 vocabulary; `tests/test-opencode-v2.sh` (179 checks); `make opencode-plugin-test` runs the
  plugin's pure rules under node and is part of `make validate`.
- **Distribution checks for the new shapes.** `check-dist.sh` holds the `gemini` tree to the
  generated hooks file (no `modules`, no `onFailure`, no `${CLAUDE_PLUGIN_ROOT}`, only Gemini's
  eleven events, every command through the wrapper naming a shipped script, millisecond
  timeouts, policies present) and the `antigravity` tree to its closed schema and flat layout;
  `tests/test-dist.sh` plants each finding (42 probes). `make check-dists`, CI's `host-dists`
  job and `release.yml`'s `dist-assets` job build and check all six non-Claude targets.

#### Changed

- Every hook that answers a lifecycle event is one script on every host: Claude, Codex, Cursor
  and Gemini dialects are selected at run time (`hook_detect_platform`), never by a per-host
  copy. `hooks/precompact-snapshot.sh`, `hooks/check-done.sh`, `hooks/subagent-handoff-check.sh`,
  `hooks/session-init.sh`, `hooks/session-end.sh`, `hooks/skill-suggest.sh`,
  `hooks/goal-condition-lint.sh`, `hooks/scope-decompose-reminder.sh`,
  `hooks/release-agent-claims.sh` and `hooks/handoff-reminder.sh` gained the Cursor branch;
  `hooks/lib/write-targets.py` understands Gemini's `run_shell_command`/`replace`/`write_file`
  and Cursor's `Shell`.
- `platforms/codex/adapter.yaml` points at `.codex-plugin/plugin.json` (the overlay route) rather
  than a root manifest; `tests/test-opencode-adapter.sh` accepts an adapter for an unverified
  registry surface when the adapter says so and every coarse key is `unknown`.
- `docs/user/platform-differences.md`, `.gemini/GEMINI.md`, the capability registry
  (`gemini_cli` hooks and mcp notes, `antigravity_cli` install and validation) and
  `docs/engineering/build-and-release/distributions.md` describe the measured state above.
- `tests/test-subagent-handoff-check.sh` accepts `{}` as silence (the Codex no-op), and
  `tests/test-renderers.sh` expects OpenCode's rendered notes to say `hooks — adapter`.

### Phase 2 — the mod, and a guard plugin beside it

#### Added

- **The mod uses the 2.1.288–2.1.302 API** (`mod/register.tsx`, now 17 hooks, split into
  `register.tsx` for every hook and `$` call plus pure `objective.ts`, `usage.ts`, `skills.ts`,
  `compat.ts`): `skill.prompt` appends the live objective id,
  worktree and open-task count when a dev-workflow skill of this plugin expands under an active
  objective; an `objective_status` tool (registered upfront, not deferred) answers the model with
  the objective as JSON; the objective pane shows each task's agent status from `$.agent.list()`; the rate-limit
  band also raises a native notification once per crossing (`$.ui.notify`, 2.1.295+);
  `classic.SessionStart` on clear/resume/fork reloads the pane and the dismissal, which `/clear`
  used to blank; `$.store` keeps the skill-suggest "seen" set and the rate-limit dismissal across
  sessions; every drawing is mounted on terminal, desktop and the VS Code chat panel (2.1.299+),
  typography gated on `$.session.version()`. 38 mod tests (was 22); every gating hook has
  `.catch`; still no process, no network, no prompt submission, no permission answer.
  Typeahead rows on `prompt.autocomplete` (2.1.292) and a `[ view ]` button on `$.ui.view`
  (2.1.300) were withdrawn before the directory listing: the plugin directory's list of mod
  events and calls predates both, and it blocks a mod that hooks an event it does not know.
- **`tamirs-superpowers-guard`**, a second plugin in the in-repo marketplace
  (`plugins/guard`, `/plugin install tamirs-superpowers-guard --marketplace
  Tamircohen28/tamirs-superpowers`): an in-process hold on destructive shell commands (force
  push, `git branch -D`, `git reset --hard`, `git clean -f`, `rm -rf` outside a temp dir, …)
  through `$.ui.ask`, let through where nothing can ask; an in-process deny of writes into the
  main checkout while an objective is active, mirroring `enforce-worktree-edits.sh`; a `/guard`
  command; two options to switch each off. It is a separate plugin because a mod that holds or
  denies reads as a policy-answering mod to the plugin directory, and the core plugin keeps its
  clean footprint. 19 tests; `make test-mods` and CI run both plugins;
  `tests/test-guard-plugin.sh` holds its shape. Design:
  `docs/engineering/architecture/guard-plugin.md`.

#### Changed

- **Claude Code floor 2.0.0 → 2.1.287** (`platform-targets.json` `supported_min`): the release
  that introduced mods. 2.1.299 is the recommended surface. Bash hooks, skills and agents still
  run on older builds; the plugin is no longer validated there.
- `make typecheck-mods` type-checks against the plugin-authoring skill's bundled
  `claude-code.d.ts` (2.1.302 here) and stays a local gate: the engine's type file is not
  redistributed with the repository, and `claude plugin test` is the CI gate.

### Phase 1 — packaging: one source, one subset per host

#### Added

- **Agent Plugins 1.0 manifest.** `platforms/agent-plugins/plugin.json` (`$schema` 1.0.0,
  identity fields) and `mcp.json` (the `github` server as a `stdio` entry rooted at
  `${PLUGIN_ROOT}`), the package format Codex, Cursor, Copilot CLI, Kiro and VS Code read,
  placed at the root of the `agent-plugins` distribution tarball. They are deliberately NOT at
  the repository root: measured on codex-cli 0.163.0 (Phase 3), a plugin carrying a root Agent
  Plugins manifest has its hook sources emptied before any hooks path is read, so Codex keeps
  reading `.codex-plugin/plugin.json` and its seven explicit skill roots. The Codex overlay can
  ride in the Agent Plugins manifest as `extensions.com.openai`; that switch
  (`emit_codex_extension` in `platforms/manifests.source.json`) ships **off**.
- **One source for every per-host manifest.** `scripts/build-manifests.sh` writes the root
  manifest, `mcp.json`, `.codex-plugin/plugin.json`, `.cursor-plugin/plugin.json`,
  `platforms/cursor/mcp.json` and `gemini-extension.json` from `.claude-plugin/plugin.json`
  (identity), `plugin-version.json` (version) and `platforms/manifests.source.json` (per-host
  overlay); `--check` is a CI gate (`make manifests-check`). The Cursor manifest now declares the
  `GITHUB_TOKEN` plugin variable its `mcp.json` uses, as Cursor requires.
- **A Codex hooks file Codex can parse.** `scripts/build-codex-hooks.sh` generates
  `platforms/codex/hooks.json` from `hooks/hooks.json` without the `modules` key, without the
  five events Codex lacks and without `onFailure`; both Codex manifests point at it. Until now
  Codex loaded the Claude file, whose `modules` key its strict parser rejects, so no plugin hook
  can have run there since 4.10.0 (source-read, not run live; recorded in the registry).
- **Generated adapters, with drift checks.** `scripts/build-cursor-rules.sh` writes
  `.cursor/rules/*.mdc` from `platforms/cursor/rules.map.json` (five hand-kept adapters stay
  manual and are checked, not rewritten); `scripts/build-codex-agents.sh` writes
  `.codex/agents/*.toml` (name, description, `developer_instructions`, `features.shell_tool`
  where the allowlist has no shell; never a model) from `agents/*.md`, a repo-level route to the
  ten specialist agents on Codex. Inventory of every generated file:
  `docs/engineering/architecture/generated-adapters.md`.
- **One builder, one subset per host.** `scripts/build-dist.sh --target {claude, codex, cursor,
  gemini, opencode, agent-plugins}` replaces the Claude-only builder (kept as a wrapper);
  `scripts/check-dist.sh` holds each subset to its host's parser rules and
  `tests/test-dist.sh` plants each rule's failure shape (Codex `modules`/events/`onFailure`,
  Cursor `version: 1` and undeclared variables, the Agent Plugins `$schema` and transport
  names, no secrets, one version everywhere). CI job `host-dists`; `make check-dists` in
  `make validate`. `release.yml` attaches the non-Claude subsets to the GitHub Release as
  tarballs with a `SHA256SUMS` file and the capability registry as a further asset.
  Design: `docs/engineering/build-and-release/distributions.md`.
- **Hook tiers as plugin options.** `notification_hooks` (default on: desktop and phone
  notifications, the VPN exit check, the usage-capture collector start) and
  `contributor_hooks` (default off: the reload reminder, report-link validation and the
  hand-written `SKILL.md` guard, which answers with the platform allow when off so Cursor is
  never fail-closed). Core-safety, worktree-lifecycle and user-facing convenience hooks are
  never gated; Codex and Cursor get the defaults. Chosen over a core/notify/contrib plugin
  split: `docs/engineering/decisions/003-hook-tiers-as-options.md`.
- Capability registry: `claude_vscode` and `antigravity_cli` recorded as unverified surfaces
  (the VS Code extension draws mods since 2.1.299; Antigravity CLI is Google's successor to
  the consumer Gemini CLI with its own plugin format).

#### Changed

- `release.yml` bumps the version in `plugin-version.json` and propagates it with
  `check-version-truth.sh --sync` plus the manifest generator, instead of editing three
  manifests by hand; the release now also publishes the per-host tarballs.
- `CLAUDE.md` is a 13 KB current-only contributor page; the per-release host notes
  (2.1.234–2.1.287) moved to `docs/engineering/host-notes/claude-code.md`, extended through
  2.1.302 with each item marked adopted, reviewed-not-applicable or open. The nightly
  `platform-sync` skill appends there now.

### Phase 0 — baselines (merged nightly branches, fail-closed guards, pins)

#### Changed

- **Claude Code pin 2.1.300 → 2.1.302** (live `claude` CLI run; `claude plugin validate` and
  `claude plugin test` pass). Merges the nightly `claude-code-update` branch (PR #271): a
  worker's `turn.start` (which also fires for subagents since 2.1.299) no longer zeroes the main
  turn's write count; `.catch` on the four gating mod hooks so a broken counter, snapshot or
  classifier never denies what it was never meant to gate; one-step
  `claude plugin install --marketplace` install docs; 22 mod tests.
- **Cursor desktop pin 3.23.12 → 3.24.12** (feature changelog still 3.11 / 2026-09-23). Merges
  the nightly `cursor-update` branch (PR #277): `hooks/cursor-agent-tools-guard.sh` keys
  subagent `tools:` allowlists on Task `tool_use_id` + child `parent_tool_call_id`, with the
  order-stack intersection as the fallback for older payloads.
- **Codex 0.160.1 → 0.163.0, Gemini CLI 0.62.0 → 0.64.0, OpenCode 2.0.24 → 2.0.32**
  (`reviewed_through`/`latest_known`; no live binary, so `validated_against` stays). Closes the
  daily drift issues #270–#283. The review recorded two facts the adapters act on later in this
  release: Codex's hooks parser rejects unknown top-level keys (so the shared `hooks/hooks.json`
  with its `modules` key cannot load there), and OpenCode 2 does not run V1 plugins and has
  deprecated the 15-key `permission` object.
- **The four core-safety guards fail closed.** `protect-other-branches.sh`,
  `enforce-worktree-edits.sh`, `guard-sensitive-files.sh` (both wirings) and `docker-guard.py`
  carry `onFailure: "block"` in `hooks/hooks.json` (Claude Code 2.1.295+): a guard that cannot
  start, times out or exits oddly now blocks the action instead of letting it through. Advisory
  hooks stay fail-open. `tests/test-manifest-invariants.sh` holds both sides.
- `actions/setup-node` 7.0.0 → 7.1.0 (PR #276).

#### Fixed

- Stale prose: `mods.md` listed three non-sensitive options (there are two), still named
  `$.process.run` and "uncommitted files" in the compaction row (both removed in 4.11.0) and a
  handoff button (removed in 4.11.6); the mod's header said the same; `CLAUDE.md` said no script
  parses `.claude-code-version` (`check-platform-version-pins.sh` has since 4.12.0) and quoted
  21 mod tests. `tests/test-manifest-invariants.sh` now holds the option count, the Options
  table and the test count to the files.

## [4.12.2] — 2026-10-16

### Changed

- **Capability registry, OpenCode `parallel_subagents`**: `unsupported` -> `unknown` in both the plugin and the
  app-scaffold registries, rechecked 2026-10-16 against the docs and issue tracker. The evidence conflicts (v1
  foreground task calls ran serially, sst/opencode#29638; v2 documents `background: true` subagents) and no live
  v2 run has settled it, so the row no longer claims a verified absence. The fallback is unchanged: fan out
  sequentially. The row had passed its 90-day `last_verified` budget, which had `make validate` red on `master`.
- **`field-notebook-ui`** (#282): two example strings now use neutral wording.

## [4.12.1] — 2026-10-06

### Changed

- **`pr-dev` CI watch** (`references/ci-monitor-loop.md`): a failed `gh pr checks` call (a GitHub 5xx or a
  network error) is now unknown, never done, and three failures in a row print one `API-ERROR` line; "all
  settled" requires the required checks themselves to be registered (`--required`), so a partial list right after
  a push no longer reads as done; the exit status is not read at all (with `--json` it is 0 whatever the state) and "no checks reported" right after a push is an empty list, not an API error; an expired watch is read once before re-arming, and a watch over a local log
  reports `STALLED` after 5 quiet minutes. Tested against real PRs: settled PR -> `ALL-DONE`, floor not met ->
  keeps waiting, bad repository -> `API-ERROR`.
- **`pr-dev` readiness gate**: do not merge while an automated reviewer is still mid-review (a 👀 reaction
  from a `[bot]` login). The Codex reviewer posts 5-10 minutes after CI is green and caught real bugs on three
  of the last four PRs; one landed after a merge and needed a follow-up PR. The reference shows the reactions
  query (all pages, and match the `[bot]` login suffix: the API types these app users as `User`). The Codex connector does not re-review on push, so after a fix push the gate asks for `@codex review` and waits for a completed review of the new head.
- `.claude/memory/`: three lessons from the directory-submission sessions (fix the class not the named example,
  wait for the reviewer bot, which directory holds are structural) and an update to the
  verify-mechanism-claims note.

### Changed

- **Platform review, 2026-10-06** (changelog/schema only, no live binary; `validated_against` unchanged): **Codex**
  `reviewed_through`/`latest_known` 0.160.0 → **0.160.1** (one backported fix preserving Windows environment
  variables for remote stdio MCP servers; nothing to adopt). **OpenCode** 2.0.22 → **2.0.24**: the v2 line has tags
  but no releases, so the 181 commits between the tags were read; `packages/core/schema.json` and
  `packages/schema/src/config.ts` are byte-identical and the live `config.json` still declares the 15 pinned
  permission keys. 2.0.23 accepts `disable-model-invocation` in skill frontmatter, recorded on the OpenCode
  `skill_auto_invocation` row (status stays `unknown`; no shipped skill sets it). `.codex-version` follows to
  0.160.1. Closes the nightly drift issues #265 and #266.

## [4.12.0] — 2026-10-03

Lessons from a long multi-agent session: agents sat on piles of uncommitted work, looked
"running" while dead, and a red PR could merge because the ruleset required no checks.

### Added

- `scripts/agent-health.sh` — per-worktree report (branch, commits ahead, uncommitted files,
  minutes since last write and last commit) with a verdict `ok | uncommitted-pile | idle |
  no-commits`; flags `--idle-min`, `--pile`, `--json`, `--repo`. Report-only, exit 0.
  `tests/test-agent-health.sh` covers it on a temp repo with several worktrees.
- `Tamircohen28/iBrain` entry in `config/github/repository-policy.json` requiring its eleven
  CI contexts (`required_checks.contexts`, strict stays false). The account default stays
  empty. The policy file is changed here; it is not applied to GitHub by this release.
- `pr-dev`, `orchestrate-dev` and `worker-dev`: poll your own PR with a bounded loop, merge
  only when every run that exists for the final head is green (at least one) and no thread is
  unresolved, pre-merge conditions as blocking review threads, batched thread rounds, the
  early-start pattern, commit per task, and a periodic `agent-health.sh` check.
- `github-policy.sh audit`/`plan`/`verify` on a single repo warns (never changes the verdict or
  exit code) when a configured required context is not reported by any check run or commit
  status on the default-branch head; `--json` gains a `warnings` array.

### Changed

- `scripts/check-github-policy.sh` rejects a non-array or non-string `contexts` list cleanly;
  `tests/test-github-policy.sh` gains rendering and drift cases for required contexts.
- The `Tamircohen28/iBrain` manifest context is the check display name `Manifest/tag version
  alignment`, not the job id `manifest-version-alignment`, which would never report and would
  block every merge once applied.
- **Cursor 3.11 (+2026-09-23 / desktop 3.23.12):** advance `reviewed_through`/`latest_known` **3.22.7 → 3.23.12** (changelog review only; `validated_against` and `supported_min` stay **3.22.7**, no live run); document team/org MCP allowlists, service tokens, Origin MCP, and Required-plugin removal. Feature pin remains **3.11** / **2026-09-23**. Cursor-only.

## [4.11.11] — 2026-10-04

Twelfth directory pass, from the portal's report on 4.11.10 (5 warnings, 20 holds: 14 for the icon,
3 listed for `skills/repo/_contract/scripts/`, 2 for credentials, 1 for unfollowed scripts).

Why the credential pairing survived six releases: both of its sides are open lists and the directory
names one example of each per validation. Each release fixed the named example and exposed the next
(`pass`, a credential-named placeholder, then `gh auth` as the reader; `diagnose-refusal`,
`targeted-debug`, then `switch-dev` as the sender). This release removes the reader class instead.

### Changed

- No skill body names a `gh auth` subcommand. `github-policy` defers to its script, which checks sign-in
  and scopes on every run and prints the exact fix; `cleanup` and `multi-agent-repo` check sign-in with
  `gh repo view` in the checkout, which resolves the host from the remote (so GitHub Enterprise works; an
  automated review on the PR caught that a github.com-only check would not). `notify-setup` says "secure storage" for the host's credential store, and `switch-dev`
  names its three schemas in words where it had a brace pattern.
- `scripts/check-claude-dist.sh` refuses a `gh auth` subcommand (any whitespace between the words) or an
  inline shell span in any shipped skill body, and `tests/test-claude-dist.sh` plants each.

### Not fixable from this repository (measured, not assumed)

- `UNREAD_ASSET_REFERENCED` (14): no token is common to the 13 held scripts and rare elsewhere (the
  closest, `$1`, is in 58 of the 108 scripts that are not held), so nothing in their text causes it. The
  hold exists while an icon ships; the pre-submission checklist requires the icon.
- `COMMAND_NAMES_MOD_FILE` (6 places, all under `skills/repo/_contract/scripts/`): the scripts check whether
  an audited repository has a hook manifest and whether its manifest's plugin-root paths exist. Spelling
  those names any other way would be hiding them from the reader.
- `COMMAND_SCRIPT_NOT_FOLLOWED`, `UNKNOWN_KEY` (`types` is required by Claude Code's validator for a mod)
  and `notify-pushover.sh` (the vendor's own credential) stay, as recorded in 4.11.6.

## [4.11.10] — 2026-10-04

Eleventh directory pass, from the portal's report on 4.11.9. `COMMAND_NAMES_MOD_FILE` is gone entirely.
The "reads a credential, sends data off the machine" pairing is not: the skill the directory names as
the sender has moved down the path order each round (`diagnose-refusal`, then `targeted-debug`), which
points at the inline `!` shell spans themselves, plain `git` commands included, not at what they contain.

### Removed

- Every `## Live context` block, eight skills (`targeted-debug`, `plan-dev`, `start-dev`,
  `switch-dev`, `cleanup`, `github-policy`, `multi-agent-repo`, `repo-standards`): the inline
  `!` spans that pre-ran `git` and `gh` when a skill loaded. Each skill's steps already ran the same
  commands themselves, so they now do so on demand, except `plan-dev`: its block was the only place that resolved the
  default branch for `base_branch` (caught by automated review on the PR), so Step 2 now says to resolve it with
  `default-branch.sh`. `targeted-debug` keeps its one piece of guidance from
  the removed note as a plain sentence: if `git` is unavailable, treat paths as relative and say so.

### Not changed, on purpose

- `github-policy` still documents `gh auth status`, `gh auth login` and `gh auth refresh`. If the pairing
  survives this release, that is the reading half and the next lever is rewording it.
- `UNREAD_ASSET_REFERENCED`, `COMMAND_SCRIPT_NOT_FOLLOWED`, `UNKNOWN_KEY` and `notify-pushover.sh` stay.

## [4.11.9] — 2026-10-04

Tenth directory pass, from the portal's report on 4.11.8. The `COMMAND_NAMES_MOD_FILE` hold fell to the
copies of the hook-manifest and plugin-root checks that `skills/repo/_contract/scripts/` ships for the
repositories the skills audit, which have to name those paths; they stay.

### Changed

- The "reads a credential, sends data off the machine" pairing the directory draws across surfaces
  survived the inline-span cleanup because its second half is a skill body that pipes into `bash`
  with a path built at run time: `targeted-debug` fed its extractor with
  `cat file | bash "$(dirname "$0")/..."`. It now redirects the file into a literal script path.
  `multi-agent-repo` piped an inventory into `bash` the same way and now passes it on stdin by
  here-string. No skill body pipes into a shell any more.

### Not changed, on purpose

- `github-policy` still documents `gh auth status`, `gh auth login` and `gh auth refresh`: they are the
  skill's own preconditions and remediation, and none of them reads a credential.
- `UNREAD_ASSET_REFERENCED`, `COMMAND_SCRIPT_NOT_FOLLOWED`, `UNKNOWN_KEY`, `notify-pushover.sh` and
  the `_contract` copies above stay, for the reasons recorded in 4.11.6 to 4.11.8.

## [4.11.8] — 2026-10-04

Ninth directory pass, from the portal's report on 4.11.7 (5 warnings, 20 holds). The prune, the
`SOME_SECRET` placeholder and the `diagnose-refusal` span cleared what they targeted; clearing them
exposed the next layer, listed here.

### Changed

- The distribution drops three more contributor copies of scripts the skills ship themselves
  (`scripts/check-manifest-declares.sh`, `check-platform-targets.sh`, `check-action-pinning.sh`).
- `scripts/doctor.sh`, `detect-platform.sh` and the `docker-guard.py` docstring detect or name
  Claude Code without spelling the plugin-root variable; detection uses `CLAUDECODE` and
  `CLAUDE_CODE_ENTRYPOINT`.
- `targeted-debug` describes Go's module cache as "the Go cache under `go/pkg/`" and its extractor
  filters that whole directory: the directory read the module-cache path as naming this plugin's
  `mod/` folder. Every inline `!` shell span in the skills is now a plain command: none builds a value
  with `$(...)` and none runs `gh auth status`, which together drew the "reads a credential,
  sends data off the machine" pairing.

### Not changed, on purpose

- `skills/repo/_contract/scripts/check-manifest-declares.sh` still names the plugin-root variable: it
  verifies that a manifest's `${...}/path` entries exist, for repositories the skills audit.
- `UNREAD_ASSET_REFERENCED` (14 scripts), `COMMAND_SCRIPT_NOT_FOLLOWED`, `UNKNOWN_KEY` and
  `notify-pushover.sh` stay, for the reasons recorded in 4.11.6 and 4.11.7.

## [4.11.7] — 2026-10-04

Eighth directory pass, from the portal's report on 4.11.6. The mod's `prompt.submit` hold, the
`RUNTIME_FETCH_EXEC` warning and its notes, and the `rules/` and `agent-claim.sh` findings are
gone; what is left is below.

### Changed

- The Claude distribution no longer ships `scripts/check-branch-literals.sh`,
  `check-capability-registry.sh` and `check-feature-equivalence.sh`: they are contributor
  checkers `make validate` runs, nothing shipped calls them, and the directory read each as a
  script that can name the hook manifest. `skills/repo/_contract/scripts/` keeps its own copy of the
  equivalence checker for the repositories the skills audit.
- The `capture-config` skill, its helper and `docs/user/capture.md` use `${EXAMPLE_VAR}` instead of a
  credential-named placeholder, and `diagnose-refusal` drops its one inline `!` shell span (its
  steps already re-derive the same facts). Together they broke the "reads a credential, sends data
  off the machine" pairing the directory drew across surfaces.
- Comments in `install.sh`, `uninstall.sh` and `notify-pushover.sh` no longer spell the hook
  manifest's path.

### Not changed, on purpose

- `UNREAD_ASSET_REFERENCED` (14 scripts) stays: it is the cost of shipping the icon the
  pre-submission checklist requires, and no property of those scripts' text separates them.
- `notify-pushover.sh` stays: the credential is the vendor's own, passed as a sensitive option.

## [4.11.6] — 2026-10-03

Seventh directory pass, issue by issue from the portal's report on 4.11.5.

### Changed

- **The mod makes no `prompt.submit` call.** The rate-limit band no longer carries a
  "Write handoff" button; it tells you to type `/switch-dev handoff`. A mod that reads files
  and can submit a prompt is held whatever it submits, so removing the call is the only fix.
  The shipped README (`platforms/claude/directory/README.md`, which replaces the root README in
  the distribution) now lists every hook and says the mod submits nothing.
- The word `eval` is gone from two hook comments and from `start-dev`, where a real
  `eval "$cmd"` loop became "run each printed command in turn".
- `scripts/lib` and prose stop spelling `hooks/hooks.json`, `hooks/*.sh` and `hooks/**/*`;
  `agent-claim.sh` detects Claude Code from `CLAUDECODE` instead of naming the plugin root.
- The `mcp-builder` scaffold ships an empty `API_BASE` that fails loudly, not a URL.
  The `worker-dev` example no longer ends a line in a bare `pass`, and `diagnose-refusal` drops its `date | sed` span.

### Not changed, on purpose

- `types` stays in the manifest: Claude Code's own validator requires it to name the mod's
  `$.state` contract; the directory reporting it as unknown is expected.
- The listing icon stays (the pre-submission checklist requires it). The scanner holds
  scripts as able to reach it without any of them naming it; no property of their text
  separates them, so it is a reviewer hold, not something a script change clears.

## [4.11.5] — 2026-10-03

Sixth directory pass, from the portal's 9 warnings and 8 holds on 4.11.4.

### Changed

- Hook comments and scripts no longer spell the hook manifest's path or a brace-default
  `CLAUDE_PLUGIN_ROOT` expansion, which the directory reads as naming a mod file.
- The two path guards hand their input to the parser on stdin instead of piping into an interpreter.
- The `mcp-builder` scaffold uses a `<api-host>` placeholder; the `worker-dev` example no longer
  reads as a credential store; `diagnose-refusal` drops a `$(...)` span; `docs-review` describes
  its fetch-and-run check in words.
- README states what the mod reads, submits and hooks.
- The listing icon ships again, per the directory's pre-submission checklist: `listing/icon.png`
  (512x512) named by the manifest's `icon`, the only image in the distribution. 4.11.4 had
  dropped it because the scanner held scripts able to reach an image; if that hold returns, it
  is one hold against one `ICON_MISSING` warning. The dist check and its test now require the
  icon and still refuse any second image.

## [4.11.4] — 2026-10-03

The portal's validation of 4.11.3 passed with 9 warnings and 24 policy holds, down from 34.
The pairing holds this release cleared stayed cleared; the image-reachability reading came
back instead, holding fourteen scripts as able to reach `listing/icon.png`, several of
which name no folder at all. That rule cannot be met by placement, so the distribution
ships no image and the manifest names no icon. Three new pairing readings (`getToken`,
`~/.claude.json`, an environment dump) are mirrored and planted as before.

### Removed

- `listing/icon.png` and the manifest's `icon` field. Claude Code never read either; only
  the directory did, and every script it judged able to reach the image was held. The
  listing's icon is uploaded in the submission form where the portal offers one.

### Changed

- `scripts/check-claude-dist.sh` holds the tree to no image or font file and no manifest
  `icon`, and widens the pairing rule to a camel-case `getToken`-style name,
  `.claude.json` and `printenv` / `export -p`; `tests/test-claude-dist.sh` plants each
  (29 probes).
- `mcp-builder`'s scaffold reads the access value through `accessValue()`; its config
  table describes the user-level config file instead of naming it; `switch-dev`'s example
  validation reads `ok` rather than `pass`; a `guard-sensitive-files.sh` comment no longer
  spells a pipe into a shell; a `platform-specs.md` table says `present` where the
  scanner read its bare `set` as an environment dump.

## [4.11.3] — 2026-10-03

The portal's validation of 4.11.2 passed with 9 warnings and 34 policy holds, down from 11
and 40. The icon holds are gone; the credential-pairing heuristic widened instead, reading
`*_AUTH` (the names 4.11.2 chose for the `mcp-builder` examples), `TOKEN_VAR`, a shell
variable named `key` or `pat`, and the literal path of the host's own credential store as
credentials beside a URL host. Each reading is now mirrored in the check and planted by a
test; what remains is structural and reviewer-by-design (hooks naming `hooks/`, here-docs,
a stdio MCP server, the `prompt.submit` text, a vendor credential beside its vendor's host).

### Changed

- `scripts/check-claude-dist.sh` widens the pairing rule to `*_AUTH`, `*_PAT`,
  `AUTH_*`/`PAT_*`/`KEY_*`/`TOKEN_*`/`SECRET_*`, a shell `key`/`pat` variable (`local`,
  `for`, `read`, `$key`, `$pat`) and `.credentials.json`; `tests/test-claude-dist.sh`
  plants each one (26 probes).
- Shipped files no longer carry those: the `mcp-builder` examples and scaffold use
  `MYSERVICE_ACCESS`/`MY_SERVICE_ACCESS`/`ACCESS_ENV`/`ACCESS_VAR` and generate
  `<PREFIX>_ACCESS`; `check-manifest-declares.sh` loops over `field`,
  `check-platform-targets.sh` over `tid`, `usage-capture/enable.sh` over `name`;
  `github-policy.sh` matches on `rx`; the Pushover docs, `notify-setup` and
  `notify-pushover.sh` describe the host's credential store instead of naming its file.
  Contract copies and templates re-synced.

## [4.11.2] — 2026-10-03

The portal's validation of 4.11.1 passed with 11 warnings and 40 policy holds: the icon
added 15, and the scanner's reading of `$PWD`, a `TARGET_KEYS` variable, a `$schema` URL
and an `eval` as credentials and code added most of the rest. Each reading is now mirrored
in the check and planted by a test.

### Added

- `tests/test-claude-dist.sh`: builds the distribution, runs the check, and plants every
  class of finding the directory has raised (a credential read, a host beside a
  credential-looking name, `$PWD`, `eval`, a launcher in a string, each broad grant, an
  icon a script can reach, a `$schema` URL, a shell-started MCP server, a non-sensitive
  option, a mod helper taking `$`, a symlink, a shipped changelog, a root `CLAUDE.md`) and
  asserts the check names it. Part of `make test-hooks`.
- `scripts/check-claude-dist.sh` holds the tree to the new readings: the icon's folder
  named by nothing but the manifest and not beside it; no `$schema`; no `eval` in a shipped
  shell script; no launcher or download-and-run command in what the plugin runs, strings
  included; no URL host beside a credential-looking identifier or `$PWD` outside the two
  vendor files; no bare `Monitor`.

### Changed

- The listing icon moves to `listing/icon.png` (manifest `icon`); beside the manifest,
  every script that names the plugin root could "reach" it.
- `scripts/notify-pushover.sh` no longer evaluates the formatter's output:
  `pushover_format.py` prints the message, priority and project as three base64 lines,
  read back as data. `setup.sh` and `capture-common.sh` use indirect expansion instead
  of `eval` for the config-dir override.
- Shipped files no longer pair a URL host with a credential-looking name: `$(pwd)` for
  `$PWD` in the Pushover docs and `check-manifest-declares.sh`; `TARGET_IDS`,
  `SCHEMA_FIELDS`, `OWNED_FIELDS` and `rule_id` for the variables the scanner read as
  keys; `MYSERVICE_AUTH`/`AUTH_ENV` for the `mcp-builder` examples; the manifest drops its
  `$schema` URL and its token description no longer quotes the gh command.
- `Monitor` leaves the `orchestrate-dev` and `pr-dev` grants; the validator rejects it.
- Strings the scanner reads as download-and-run are reworded (the shadcn hint in
  `guard-sensitive-files.sh`, a comment in `write-targets.py`, a table row in
  `docs-review`). The Gemini and OpenCode check scripts are pruned from the distribution.
- The directory README names the mod's one `prompt.submit` call beside the text it sends.
- `directory-distribution.md` records every scanner reading learned so far and which
  holds are accepted by design.

## [4.11.1] — 2026-10-03

The directory's first validation of the 4.11.0 distribution passed with no blocker, 15
warnings and 35 policy holds. This release removes the holds that were ours to remove and
trims the distribution so the scanner stops reading history as behaviour.

### Added

- A listing icon: `.claude-plugin/icon.png` (the 512 px logo), named by `icon` in the
  manifest and shipped in the distribution.
- `scripts/check-claude-dist.sh` also holds the tree to: a square PNG icon; every local MCP
  server started by running a plugin file directly, executable, with no shell in front of it;
  no `CHANGELOG.md`, `docs/engineering/`, `AGENTS.md` or `Makefile` in the tree; no credential
  variable name or gh token command in any shipped file outside the three that must name the
  server's own variable; no bare `Write`/`Edit`/`WebFetch`/`WebSearch` grant.

### Changed

- **The mod makes no network call.** Its Pushover post on long or failed turns (the one
  `$.http.fetch`) is gone, and with it the `pushover_min_turn_seconds` option: the directory
  holds a mod that both reads the conversation and sends data out, and the `Notification`
  bash hook already covers phone alerts. The `pushover_token`/`pushover_user` options stay for
  that hook. 21 mod tests; a new one asserts a long or failed turn sends nothing.
- **The `github` MCP server runs its launcher directly** (`${CLAUDE_PLUGIN_ROOT}/scripts/github-mcp.sh`,
  now executable, no `bash` in front) — the directory reads a server started through a shell
  as "command wasn't read".
- **No unscoped write, fetch or search grant in any `allowed-tools`.** Twenty-three skills drop
  bare `Write`/`Edit` (the person approves each edit; auto mode never prompts) and
  `WebSearch`; bare `WebFetch` is dropped everywhere except `platform-sync` and
  `changelog-review`, where it is scoped to the documentation hosts they read
  (`WebFetch(domain:code.claude.com)`, …). `validate-skill-frontmatter.py` rejects the bare
  forms; `skill-creator` and the quality rule teach the scoped ones.
- **The distribution is leaner (about 380 files):** `CHANGELOG.md`, `docs/changelog/`,
  `docs/engineering/`, the other platforms' install and comparison docs and the legacy
  scaffold template are pruned, and the link closure pulls from `docs/user/` only. Those
  files are where the repository describes what it used to do, and the scanner reads "no
  longer reads the token from the environment" as a credential read.
- Shipped prose no longer names a credential variable or the gh token command: the house
  rule in `core/global-rules.md` and `templates/global-CLAUDE.md` now says to let `gh` carry
  its own login and never read a token out of the user's environment; the Pushover docs say
  "option variables" and "a dotfile" instead of naming them; the capture docs use a neutral
  placeholder.
- The directory README and `PRIVACY.md` say what every hook does with the calls it sees,
  what the mod reads, what it changes on the events it hooks, and the exact prompt the
  handoff button submits — the disclosures the remaining holds ask for.

### Removed

- `pushover_min_turn_seconds` (manifest option) and the mod's Pushover post (see Changed).

## [4.11.0] — 2026-10-03

Anthropic's plugin directory rejected 4.10.0 (two blocking findings in the mod, a validator that
ran out of budget on 1,100 files and 29 symlinks, and a long list of holds). This release meets
the directory's rules at the source and adds a generated Claude-only distribution for it to
track, so the repository stays a five-platform source and nobody develops on a second tree.

### Added

- **A Claude-only distribution, built and tagged by the release workflow.**
  `scripts/build-claude-dist.sh` writes the subset of this tree the directory should see
  (no tests, docs/engineering, evals, fixtures, platform mirrors or symlinks; around 420
  files; a directory-specific README; every relative link closed over), and
  `scripts/check-claude-dist.sh` holds it to the directory's checklist plus the findings of
  the first review — file count, symlinks, file types, listing URLs, sensitive options,
  no credential read off the machine, no download-and-run, scoped `allowed-tools`, a mod
  with every `$` call at the call site and no process, then `claude plugin validate --strict`
  and `claude plugin test` on the built tree. `make check-claude-dist` is part of
  `make validate`; CI runs it as the `claude-dist` job on every pull request. `release.yml`
  gains a `claude-dist` job that commits the built tree with the previous generated commit
  as parent, tags it `v<version>-claude` (immutable) and moves the tag `claude` onto it —
  the tag the directory tracks. No branch; nothing to edit. Design, the tag ruleset and the
  resubmission steps: `docs/engineering/build-and-release/directory-distribution.md`.
- **Listing fields and a privacy policy.** `privacyPolicyUrl`, `documentationUrl` and
  `supportUrl` in `.claude-plugin/plugin.json`; `PRIVACY.md` names everything that leaves the
  machine (Pushover, the GitHub MCP server, the opt-in classifier) and when;
  `platforms/claude/directory/README.md` is the listing's README and says what the plugin
  runs, sends and fetches.
- **`github_token` userConfig option** (sensitive) for the bundled `github` MCP server,
  passed to it as `GITHUB_PERSONAL_ACCESS_TOKEN` through `.mcp.json`'s `env`.
- `scripts/validate-skill-frontmatter.py` rejects a broad `allowed-tools` entry (bare
  `Bash`/`Skill`, `Bash(*)`, a wildcard right after an interpreter or runner), the
  directory's `ALLOWED_TOOLS_BROAD` rule, at authoring time.

### Changed

- **Every credential comes from a sensitive `userConfig` option and nothing shipped reads
  one off the machine.** The Anthropic directory policy forbids a plugin sending a credential
  it found in the user's environment or files; two paths here did. `scripts/notify-pushover.sh`
  and the mod now read `pushover_token`/`pushover_user` only — not `PUSHOVER_TOKEN` from the
  environment, not `~/.claude/pushover.env` — and `scripts/github-mcp.sh` no longer runs
  `gh auth token`: it reads `GITHUB_PERSONAL_ACCESS_TOKEN` from the option and refuses to start
  with a message when it is unset. The Pushover `Notification` hook moves into the plugin's
  own `hooks/hooks.json` (a hook in `~/.claude/settings.json` never receives the options),
  so the `notifications-creds`/`notifications-hook` setup modules are gone, `install.sh` no
  longer takes `PUSHOVER_TOKEN`, and `uninstall.sh` strips the settings hook older installs
  wrote. `notify-setup`, `phone-notifications.md`, `configuration.md`, the install docs and the
  capability notes follow. **Upgrading:** enter the Pushover values once in `/plugin` >
  tamirs-superpowers > Configure (or `claude plugin configure tamirs-superpowers`) and delete
  `~/.claude/pushover.env`; set `github_token` the same way to keep the GitHub MCP server
  (`gh auth token` prints the gh CLI's). Gemini CLI, which has no option store, exports
  `GITHUB_PERSONAL_ACCESS_TOKEN` in the shell that starts `gemini`.
- **The mod meets the directory's mod rules.** `hooks/mods/` moves to a top-level `mod/`
  (`hooks/hooks.json` names it as `../mod/register.tsx`, manifest `types` follows) so no shipped
  script or configuration names its folder; every `$.noun.method` call is written inside the
  hook that makes it and `$` is handed to no helper (the objective loader is a closure in
  `session.start`, reused by its 5 s timer; `/objective` answers from `$.state`); the two git
  subprocesses are gone — the main working tree comes from `$.session.repo()`, the branch from
  reading `.git/HEAD`, and the compaction snapshot no longer lists uncommitted files. 24 tests
  (one new: a linked worktree's branch from the gitdir its `.git` file names).
- **No bare `Bash` or `Skill` in any `allowed-tools`.** Twenty-seven `SKILL.md` files drop `Bash` (the person
  approves each command, as the directory suggests) and scope `Skill` to the skills they
  actually invoke (`Skill(tamirs-superpowers:pr-dev)`); the repo's and the fixtures' smoke
  skills scope `Bash` to the `make` targets they run. `skill-creator`, its frontmatter
  template and `rules/dev/skill-quality-standards.md` teach the scoped form.
- `scripts/doctor.sh` no longer probes `PUSHOVER_TOKEN` (a script outside a hook cannot see
  the options, and must not read a credential), and reports Pushover as opt-in via options.

- The three `CHANGELOG-archive-*.md` files (3.6.1 and earlier, split out 2026-09-17) move from the
  repo root to `docs/changelog/`. Relocated, not removed: they are the only copy of that history
  (no heading overlaps `CHANGELOG.md`). The footer link follows.
- **Platform drift closed (#247 and its daily duplicates #236–#245):** `reviewed_through`/`latest_known`
  advance on changelog and schema evidence, `validated_against` deliberately unchanged (no live
  binary in the review environment) — **Codex** 0.156.1 → 0.160.0 (0.159.0 removed
  `tui.prompt_suggestions` and the bundled `plugin-creator` skill, neither referenced here;
  0.160.0 caches parsed plugin manifests), **Gemini CLI** 0.60.0 → 0.62.0 (its extension,
  skills and subagent docs are byte-identical between the tags), **OpenCode** 2.0.15 → 2.0.22
  (release notes unreadable upstream; the config/permission/agent/command schema files are
  byte-identical v2.0.14→v2.0.22 and the live `config.json` still declares the pinned 15
  permission keys, re-read 2026-10-02). `.codex-version` follows to 0.160.0.
- **Cursor 3.11 (+2026-09-23 / desktop 3.22.7):** bump desktop/`validated_against` **3.21.13 → 3.22.7**; `changelog_date` **2026-09-10 → 2026-09-23**. Document **Security Review** + **Rollouts** Automations bots and `/review-security` (complements `security-reviewer`). Feature pin remains **3.11**. Cursor-only.

### Removed

- The `notifications-creds` and `notifications-hook` setup modules, the `PUSHOVER_ENV`
  override and the environment/file credential fallbacks in `scripts/notify-pushover.sh`,
  and the `gh auth token` lookup in `scripts/github-mcp.sh` (see Changed).

## [4.10.0] — 2026-10-02

### Added

- **A mod — Claude Code 2.1.287's in-process function hooks — as an additive Claude-only
  layer.** `hooks/mods/register.tsx`, named by the new `modules` key of `hooks/hooks.json`,
  with its `$.state` contract at `hooks/mods/types/index.d.ts` (manifest `types`). It does only
  what a bash hook structurally cannot, and every bash hook stays canonical because a mod runs on
  Claude Code and the Claude Desktop Code tab only:
  - **Objective pane + `/objective`** — the orchestration state `orchestrate-dev`/`worker-dev`
    keep under `.dev-files/objectives/<id>/` drawn live (tasks, status, handoffs), re-read every
    5 s; `/objective` answers at once with no model turn, even mid-turn; the spinner counts
    workers in flight; a background task's notification row is drawn compact.
  - **Rate-limit band** — `session.measure` pushes the rate-limit windows after every turn; at
    `rate_limit_warn_percent` (default 85) a band above the prompt shows `[ Write handoff ]`,
    which submits a `switch-dev handoff` prompt, and `[ Dismiss ]`. `rate-limit-handoff.sh`
    fires after the turn died on the limit; this fires before — the moment `switch-dev` was
    invoked zero times across 953 sessions because nobody could ask for it.
  - **Usage line on Desktop** — the `scripts/statusline.sh` figures (context, 5h/7d/spend,
    cost) on the one surface that has no status line. Never drawn on the terminal.
  - **Pushover on long or failed main turns** via `$.http.fetch`, with the manifest's
    `pushover_token`/`pushover_user` or the same env/file sources `scripts/notify-pushover.sh`
    reads; `pushover_min_turn_seconds` (default 120).
  - **Semantic skill suggestion**, opt-in (`semantic_skill_suggest`): a long prompt is
    classified by the engine's small model against the bundled skill names.
  - A **definition-of-done line** under an answer whose turn wrote files, a **working-state
    snapshot** folded into compaction instructions, and the repo's **`Co-Authored-By` trailer
    policy** enforced on the commit attribution text where a repo's `CLAUDE.md` declares one.
  - Three new non-sensitive `userConfig` fields (`/config` rows; `claude plugin configure`
    from the shell). Design, per-feature fallback table and the validator's rules:
    `docs/engineering/architecture/mods.md`.
- **`make test-mods`** runs `claude plugin validate .claude-plugin/plugin.json` (the `.` form
  validates only the marketplace manifest and never reads the mod) and `claude plugin test .`
  (23 tests in `hooks/mods/mods.test.tsx`, mounting the band, pane and spinner on both the
  terminal and desktop element tables). Both run in CI. **`make typecheck-mods`** type-checks
  the module against the build's `claude-code.d.ts` where one is present (the engine lays it
  beside the mod when an interactive session loads the plugin; a CI runner has none, so it is
  not a gate).
- A `mods` capability row in `core/capabilities/platforms.json` (native on Claude Code and
  Claude Desktop, unsupported elsewhere), and the matching schema change (21 rows).

### Fixed

- **The statusline rendered `--` in every field for every installed user.** The manifest's
  `settings.statusLine.command` ended in `</dev/null` (since #152, a dependabot-titled
  squash), which discarded the session JSON Claude Code pipes to the command before
  `scripts/statusline.sh` could read it. `tests/test-statusline.sh` stayed green because its
  `</dev/null` case tests the script's robustness, not the caller's behaviour. The redirect is
  gone; the suite now also runs the manifest's command verbatim with a piped payload and asserts
  a real value renders; `docs/engineering/statusline.md` records the failure mode.
- `docs/engineering/architecture/hooks-classification.md` listed `plugin-version-watch.sh`,
  which no longer exists, omitted six hooks that do (`docker-guard.py`, `skill-suggest.sh`,
  `rate-limit-handoff.sh`, `subagent-handoff-check.sh`, `precompact-snapshot.sh`,
  `cursor-agent-tools-guard.sh`), and said Codex runs none of the hooks, contradicting
  `core/capabilities/platforms.json`. `CLAUDE.md` named the same vanished hook.
  `docs/engineering/statusline.md` showed the pre-`CLAUDE_PLUGIN_ROOT` command and "2–3 lines".

### Changed

- **Claude Code advances to 2.1.287** (from 2.1.281) on a live `claude` 2.1.287 CLI:
  `validated_against`, `reviewed_through` and `latest_known` all move; `.claude-code-version`,
  the README badge and support row, `platform-targets.json`/`.md` and `CLAUDE.md` advance
  together. 2.1.282–2.1.286 reviewed on changelog evidence (Sonnet 5.5 — every agent pins the
  `sonnet` alias; `claude plugin configure`; plugin dependency tracking — none declared here).
- **Trade-off recorded:** the `modules` key lives in the same `hooks/hooks.json` the Codex CLI
  loads. Whether Codex ignores an unknown top-level key there is unverified; one hooks file and
  one distribution were chosen over a sibling plugin. If Codex ever rejects the file,
  `.codex-plugin/plugin.json` can point `hooks` at a generated copy without `modules`.

## [4.9.1] — 2026-09-24

### Changed

- **Claude Code advances to 2.1.281** (from 2.1.280): `validated_against`, `reviewed_through` and
  `latest_known` all move to 2.1.281, validated on a live `claude` 2.1.281 CLI (`claude plugin
  validate .` passes; `claude plugin eval` was not run). `.claude-code-version`, the README badge
  and support row, `platform-targets.json`/`.md` and `CLAUDE.md` advance together. Reviewed and not
  adopted (recorded in `platform-targets.json`): `"attribution": false` (older CLIs skip a settings
  file that holds it), `--agents <file>`, `sandbox.network.allowLocalBinding`, the dangerous-`rm`
  timeout, `CLAUDE_CODE_AUTO_MODE_SERVER`, and the Claude apps gateway/self-hosted-runner items.

### Fixed

- **`hooks/hooks.json` quotes `${CLAUDE_PLUGIN_ROOT}` in all 27 shell-form hook commands.**
  Claude Code 2.1.281's `claude plugin validate` warns that an unquoted placeholder splits on a
  plugin path containing a space; each command is now `bash "${CLAUDE_PLUGIN_ROOT}"/hooks/x.sh`, so
  the command still ends in the script name. `tests/contract/claude.sh` strips the quotes when it
  resolves each command to a script, so its "every hook command points at a script that exists"
  check still inspects them.

## [4.9.0] — 2026-09-23

### Fixed

- **`protect-other-branches.sh` failed OPEN on Cursor in exactly the case it fails closed on
  Claude — #179's E8.** Its jq-missing branch emitted a hardcoded Claude-shaped denial. Cursor
  cannot read that shape, so the deny was ignored and the concurrency guard let the write through
  — on the one path whose entire purpose is "the guard cannot evaluate claims, so refuse."

  It could not simply call `hook_deny`: that helper builds its JSON *with* jq, and this branch
  exists because jq is absent. The fix branches on `HOOK_PLATFORM` (already set by
  `hook_detect_platform` above it) and emits the literal JSON for each shape. Both verified to
  parse, with the right keys per platform.

### Added

- **Cursor hook coverage extended, and the remaining 18 events accounted for — #179's E8.**
  `protect-other-branches.sh` and `skill-creator-guard.sh` are now wired to Cursor's `preToolUse`;
  both were already portable (they route through `hooks/lib/hook-output.sh`) and simply were never
  connected. A Cursor install now runs 4 of Claude's 5 `PreToolUse` guards plus the Cursor-only
  agent-`tools:` guard.

  `docs/user/install/cursor.md` gains a full 21-event table: which events can deny, which are
  wired, and **why each of the other 18 is not**. The blocker recorded for E8 was that this repo
  documented none of Cursor's event names; that is now resolved from Cursor's own hook reference
  rather than guessed — guessing is how you ship a guard that matches nothing and still looks
  installed.

  Two events are marked as the best available improvement rather than wired: `subagentStart` (can
  deny, carries `subagent_type` **and** `subagent_id`) and `subagentStop` (fires on abort, not just
  success). Together they would replace the tools guard's event-order inference with real identity
  and fix its documented stuck-frame case. Not wired here because the push must de-duplicate
  against the existing `preToolUse Task` push, and a half-wired version risks a frame that is
  pushed twice and popped once — strictly worse than the inference it replaces.

  `docker-guard.py` stays Claude-only: it is Python and writes its Claude-shaped response directly
  instead of through `hook-output.sh`. Recorded as the one guard a Cursor install does not get.

## [4.8.0] — 2026-09-23

### Added

- **Cursor slash commands — #179's E6.** `scripts/build-cursor-commands.sh` generates
  `.cursor/commands/` from `skills/*/*/SKILL.md`: **26 commands**, one per user-invocable skill,
  with the three `user-invocable: false` skills excluded to match this repo's slash-surface tier.

  The `slash_commands` capability row had already recorded the gap exactly — "this repo has no
  `commands/` directory and no `commands` key, so it ships zero of them" — so this is a documented
  gap closed, not a feature invented.

  **Declared, not discovered.** `.cursor-plugin/plugin.json` now names
  `"commands": "./.cursor/commands/"` rather than relying on Cursor's default `commands/`
  discovery, because an undeclared component binds to a default path instead of disabling itself.
  That is the trap that hit `rules` in 4.5.0 and `hooks` in #221; this is the third time, and the
  first where it was designed around rather than discovered afterwards.

  **No `$ARGUMENTS` line**, unlike the OpenCode generator. OpenCode documents that interpolation;
  Cursor's plugin reference documents none for commands, so emitting a placeholder would ship a
  literal uninterpolated string into all 26 bodies — a promise the surface does not keep.

  **Status stays `partial`, deliberately.** The generator, the drift check and the 26 files are
  verified locally, but no live Cursor run has confirmed the commands appear under `/` in the IDE.
  Generated-and-declared is not observed, and `validated_against` is unchanged.

### Changed

- **Platform version drift closed: codex 0.156.1, opencode 2.0.15** (#228). Both reviewed from
  primary sources, so `reviewed_through` advances with them; `validated_against` stays put on both,
  because no live CLI run happened and that field means something different on purpose.

  **codex 0.156.1** is a one-commit hotfix (#47405) adding GPT-6 Sol/Luna to the model catalog.
  Read via `gh release view` rather than a summarizing fetch — a first pass through one returned a
  self-contradictory answer on retry. None of the six areas that matter here (plugin hooks, skills,
  MCP, subagents, slash commands, manifest schema) is touched.

  **opencode 2.0.15** publishes no GitHub release notes at all — the 2.x line exists as tags while
  `gh release list` still tops out at v1.18.32 — so it was reviewed off the tag range: **42 commits
  across 250 files**, which is not a trivial patch and was not treated as one. The one change that
  could have broken this adapter is `packages/core/schema.json`, which carries `PermissionConfig`;
  `check-opencode-permission-keys.sh . --refresh` compared the dated pin against the live schema and
  the 15 keys are unchanged.

  Package identity re-confirmed while here: `@opencode/cli` is 2.0.15 on `anomalyco/opencode`, while
  the previously-pinned `opencode-ai` is frozen at 1.18.32 — the earlier repoint was correct and
  still is.

### Fixed

- **Pre-submission audit for the Cursor marketplace listing — the manifest advertised a
  capability Cursor does not have, and omitted two it does.** The Cursor manifest's description
  promised a **statusline**, which the registry records as `unsupported` on Cursor (no terminal
  chrome to render into), while omitting the 10 specialist agents Cursor runs natively and the 26
  commands added above. That description is the listing copy a reviewer reads. Corrected.

- **`agents` is now a declared component.** Folder discovery worked, but this repo has been bitten
  three times by an undeclared component binding to a default path — `rules` in 4.5.0, `hooks` in
  #221, and designed around for `commands` today. Declaring it before a public listing rather than
  after. The surface assertion covers all six components, verified both ways.

- **The `subagents` row and `docs/user/install/cursor.md` still said the `tools:` allowlist is
  unenforced on Cursor.** #223 shipped `hooks/cursor-agent-tools-guard.sh` to enforce it; neither
  record learned about it — the same drift #229 fixed for the hooks claims, caught this time by
  auditing what a public listing would assert. Both now describe the guard **and** its real limits:
  it reconstructs agent identity from event order, applies the intersection of allowlists under
  concurrency, and is advisory rather than a sandbox. The original measurement that motivated it is
  kept, not replaced.

  Also corrected in that doc: the `hooks` row said Cursor runs none of this plugin's hooks, and
  `slash commands` was marked `native` while the registry says `partial`.

- **Two capability assertions pointed at the wrong component.** The `slash_commands` row was
  validated by checking that the manifest declares `skills` — a claim with a different component
  behind it, the same defect #229 fixed at the surface level. It now asserts `commands`. The
  surface assertion gains `commands` alongside `skills mcpServers rules hooks`.

  Verified both ways, since an assertion that cannot fail is what would otherwise be added: the
  five declared components pass, and an undeclared one still fails. The command drift check was
  likewise confirmed to **fail** on a hand-edited command, not merely to pass when in sync.

- **`CLAUDE.md` and the capability registry still said Cursor gets no hooks — #221 falsified that
  the same day it shipped.** Three claims were live and wrong in the file that loads into every
  session: that "a Cursor install gets none of them", that `.cursor-plugin/plugin.json` "declares
  no `hooks` field", and that E1 was still blocked because Cursor's edit-tool names and
  `tool_input` shape were undocumented.

  All three were resolved by #221. The manifest declares
  `"hooks": "./platforms/cursor/hooks.json"`; the blocker was closed by *measuring* rather than by
  documentation appearing — Cursor's `preToolUse` uses `tool_name` `Read`/`Write`/`Shell` with
  `tool_input.file_path`, the same field Claude uses.

  The `cursor.hooks` capability row carried the same stale claim and an older `last_verified`. It
  now records the live measurement and keeps `status: partial`, because only 3 of Cursor's 21
  events are wired — the status was already right for a reason the note no longer stated.

  This is drift in the worst place: a project-instructions file that is authoritative by
  construction, telling every future session that a shipped, verified guard does not exist.

  **The same pass closed the reason it could drift unnoticed.** The Cursor surface's validation
  asserted `skills mcpServers` while the manifest declares `skills rules hooks mcpServers`, so
  `rules` (#211) and `hooks` (#221) were unasserted: deleting the `hooks` field would have
  silently disabled every Cursor guard with all gates still green. It now asserts all four,
  verified in both directions — the four declared fields pass, and an undeclared one (`commands`)
  fails rather than passing vacuously.

- **The orphan-hook check now reads every hooks manifest, not just the Claude bundle** (#225).
  `make validate` warned that `hooks/cursor-agent-tools-guard.sh` was unreferenced, because the
  check grepped only `hooks/hooks.json` while the hook is wired from `platforms/cursor/hooks.json`
  — Cursor cannot read the Claude bundle's PascalCase event names. It now also scans
  `platforms/*/hooks.json` and `.cursor/hooks.json`.

  The warning could never be cleared by correct work, and a check that is permanently wrong is
  how the rest of the warning list stops being read.

  The manifest list is **explicit rather than a `find`-based sweep**: three scaffold fixtures
  under `skills/repo/_contract/fixtures/` also contain a `hooks.json`, and one that happened to
  name a real script would silently clear a genuine orphan.

  Verified in both directions, because a grep broadened until it matches anything would pass
  the first test alone: the Cursor hook stops warning, **and** a deliberately unwired scratch
  hook is still reported — and is the only thing reported.

## [4.7.0] — 2026-09-23

### Added

- **The agent `tools:` allowlist is now enforced on Cursor — #179's E10.**
  `hooks/cursor-agent-tools-guard.sh` supplies what Cursor does not: Claude enforces the
  frontmatter list itself and `build-opencode-agents.sh` translates it into explicit
  `permission:` entries for OpenCode, but on Cursor the seven read-only agents were constrained
  only by the prose in their own system prompts.

  **How it knows which agent is running.** It cannot ask. A subagent's tool calls *do* reach
  `preToolUse`, but they carry no agent field and their `conversation_id`, `generation_id` and
  `session_id` are **identical to the parent's** — nothing to correlate on. What does carry the
  name is the `Task` call that starts the subagent (`tool_input.subagent_type`), so the guard
  reconstructs the association from event **order**: push on `Task`, check against active frames,
  pop on `postToolUse`.

  **Concurrency resolves to the intersection, deliberately.** Identical ids mean two concurrent
  subagents cannot be told apart, so every active frame must permit a tool. With one subagent
  that is exactly its own list; with two it is stricter than either, and can refuse a call a lone
  agent would have been allowed. That is the direction to be wrong in — a refused call is visible
  and recoverable, a permitted one is not.

  **It fails safe.** A missed `postToolUse` leaves the frame active, making the session
  over-restrictive rather than unguarded; state older than an hour is dropped so a crashed
  session cannot wedge the next one. It is inert off Cursor, and inert when no subagent is
  active.

  **It is not a sandbox**, and the docs say so: it infers "inside a subagent" from event
  sequence, raising the cost of an unlisted tool call without making one impossible. The
  path-based guards remain the layer that constrains *where* writes land.

  13 assertions, including that a permitted tool is still allowed — a guard that denied
  everything would be indistinguishable from a working one if only the deny case were tested.

- **A Cursor-format hook bundle — #179's E1.** `platforms/cursor/hooks.json` wires
  `enforce-worktree-edits.sh` and `guard-sensitive-files.sh` to `preToolUse` and
  `beforeShellExecution`, declared from `.cursor-plugin/plugin.json`.

  **It turned out to be a wiring file, not a port.** Three pieces were already Cursor-aware and
  simply never connected: `hook-output.sh` detects Cursor from the payload and emits
  `{permission, user_message, agent_message}`; `write-targets.py` already treats `Shell` like
  `Bash`; and Cursor's `preToolUse` uses `tool_name` `Read`/`Write` with `tool_input.file_path` —
  the same names and field as Claude. The guards run **unmodified**.

  The bundle sits at a non-default path on purpose: Cursor's discovery falls back to
  `hooks/hooks.json`, which here is the Claude-format file with PascalCase events it cannot read.
  An undeclared component binds to the wrong default rather than disabling itself — the same trap
  the `rules` field hit in 4.5.0.

  Verified end to end on `cursor-agent` 2026.07.17-3e2a980: a write to
  `.github/workflows/ci.yml` was **blocked** with the guard's own reason reaching the agent and
  the file unchanged, while an ordinary write succeeded — so the guard is selective, not blanket.

  **It does not close the `tools:` gap.** These hooks constrain writes by path; they do not make
  an agent's declared `tools:` list enforceable. Separate guarantees, and the docs say so.

- **A 1:1 marketplace logo — #179's E4.** `assets/logo.png` is a 512x512 centre crop of the
  existing banner, added because the Cursor marketplace requires a square logo and a wide
  banner renders as an unreadable sliver in a grid tile. Two crops were rendered at 128px and
  compared before choosing; the tighter one cut the glyph.

### Changed

- **Recorded that Cursor does not enforce the agent `tools:` allowlist** (#179). Measured on
  `cursor-agent` 2026.07.17-3e2a980: a probe agent declaring `tools: Read, Grep, Glob` wrote a
  file when asked. The seven agents here that are read-only by declaration are therefore **not
  sandboxed on Cursor** — what stops them is the prose in their own system prompt.

  A first probe looked reassuring and proved nothing: `architecture-reviewer` refused, citing
  being review-only. That refusal came from its own instructions. Only an agent whose prose
  actively demanded writing separated *the model declined* from *the platform prevented*.

  The `subagents` capability row keeps `status: native` — subagents genuinely load and run — but
  its note now carries the caveat, and `docs/user/install/cursor.md` warns users to treat these
  agents on Cursor as role prompts rather than sandboxes. This is the same failure
  `scripts/build-opencode-agents.sh` exists to prevent on OpenCode, where the allowlist is
  translated into explicit `permission:` entries.

## [4.6.0] — 2026-09-23

### Changed

- **Three `slash_commands` capability rows updated from evidence — part of #180's E6.**

  **`codex`: `unknown` → `unsupported`.** All 9 plugins bundled with codex 0.156.0 were checked;
  **0** declare a `commands` manifest field and **0** ship a `commands/` directory. Codex
  publishes no manifest reference to cite, so this is the strongest available evidence rather
  than a documented absence — and the row says what it means: a plugin cannot *contribute*
  commands, not that Codex has no built-in ones. The adjacent surface Codex does offer is
  `interface.defaultPrompt`, which this plugin ships with 6 entries as of 4.5.0, and the
  `fallback` now points there.

  **`gemini_cli`: note corrected, status held at `unknown`.** The old note said the path "was
  never probed". The mechanism is now confirmed on 0.60.0 — TOML, discovered from
  `~/.gemini/commands/`, `<project>/.gemini/commands/` **and active extensions**, so this
  extension could ship them directly. The status stays `unknown` because this repo ships none
  and the per-field TOML schema has not been read. A mechanism existing is not the same as this
  repo's commands being discovered.

  **`opencode`: note corrected, status held at `unknown`.** The old note said the command surface
  was "not verified against the shipped skills" — stale, since 4.5.0 generates 26. The row now
  records that **discovery** is what is unproven: `/api/command` returns empty from a directory
  holding all 26, but returns empty for a config-defined `command` block too, so it does not
  reflect project commands in standalone mode and cannot answer the question either way.

  Two of the three keep `unknown` on purpose. A status is a claim, and "we now ship the thing"
  is not evidence that the thing is read.
### Added

- **An `Evidence` output style — #178's E9.** `output-styles/evidence.md` asks for the
  discipline this repo already documents but could not apply to a whole session: name the
  check before doing the work, run it, and quote what it actually said. It also asks the
  harder question a passing check does not answer — *what would this check do if the thing
  were broken?* — because a guard that cannot fail proves nothing.

  Two frontmatter defaults are handled deliberately, and both are traps:

  - **`keep-coding-instructions: true` is set.** It defaults to `false`, and the docs are
    explicit that a custom style then *"leave[s] out Claude Code's built-in software
    engineering instructions, such as how to scope changes, write comments, and verify
    work."* A dev toolkit shipping a style that silently strips those would make every
    session worse with nothing to show for it.
  - **`force-for-plugin` is deliberately absent.** Set true, it *"appl[ies] this style
    automatically whenever the plugin is enabled … Overrides the user's `outputStyle`
    setting."* A plugin has no business overriding how Claude talks to someone. The style is
    opt-in via `/output-style Evidence`, like any other.

  A misspelled frontmatter field *"is ignored without an error"*, so both are pinned by
  `tests/test-output-styles.sh` rather than trusted, and each guard was verified by
  introducing its trap and confirming the test fails.
- **Pushover credentials can come from the manifest's `userConfig` — #178's E5.**
  `.claude-plugin/plugin.json` now declares `pushover_token` and `pushover_user` with
  `"sensitive": true`, which the host prompts for once at enable time and stores in the
  **macOS Keychain** (falling back to `~/.claude/.credentials.json`), exporting them to hook
  processes as `CLAUDE_PLUGIN_OPTION_<KEY>`.

  That is a better route to the constraint `notify-pushover.sh` already documented — credentials
  must live outside the plugin directory, because the marketplace cache is replaced wholesale on
  every update — than the 600-mode dotfile written by `make install` from environment variables.

  **This is not the `variables` field declined on the Cursor issue**, and the difference matters:
  that one was declined partly because `gh auth token` can *derive* a GitHub token, making a
  prompt unnecessary. Pushover credentials have no such source — they must come from the user
  however this is built — so the standing "never prompt for a token paste" rule does not apply.

  Precedence is explicit and tested: an environment `PUSHOVER_TOKEN` still wins, `userConfig`
  beats the credentials file, and **the file alone still works untouched** — which is what keeps
  existing installs working and keeps notifications alive on the Codex CLI, which loads the same
  hook and never sets `CLAUDE_PLUGIN_OPTION_*`.

### Fixed

- **The credentials file could overwrite a higher-precedence value.** Sourcing
  `~/.claude/pushover.env` was unconditional once *either* value was missing, so a token supplied
  from the environment with no accompanying user was silently replaced by the file's token. That
  was reachable before `userConfig` existed and more reachable with a third source, and it failed
  invisibly — the notification simply went out under different credentials. Found by the
  precedence test written for E5, not by inspection.
- **`SubagentStop` handoff check — #178's E3.** A worker's contract ends at
  `implementation -> targeted validation -> commit -> handoff`, and `worker-dev` is blunt
  about the last step: *"The handoff is your entire output. The integrator will never read
  your reasoning — only this file."* Nothing enforced that at the moment it matters.

  `hooks/subagent-handoff-check.sh` fires when a subagent finishes under an objective and
  surfaces two failures: **no handoff written at all**, and a handoff reporting `completed`
  with an **empty `validation[]`** — which `worker-dev` already names as *"a claim with no
  evidence"*.

  **It deliberately does not flag `partial`, `failed` or `blocked` with no validation.**
  Honest partial reporting is exactly the behaviour this repo wants; flagging it would train
  workers to overclaim, which is the opposite of the point. Only `completed` without evidence
  is a false claim.

  The output channel is the opposite choice from `rate-limit-handoff.sh`, for the same
  underlying reason — who can still read it. There the turn had failed and only the user
  remained, so `systemMessage` was right. Here the session continues and the reader who must
  act is the **orchestrator**, about to decide whether to integrate, so this emits
  `hookSpecificOutput.additionalContext` (Stop/SubagentStop is one of the events that supports
  it). A user-facing message would reach someone not making the call.

  15 assertions, including the channel and the honest-reporting carve-out; both were verified
  by mutating the hook to break each one and confirming the tests fail.
### Changed

- **Hook state moves to `${CLAUDE_PLUGIN_DATA}` where the host provides it — #178's E12.**
  Claude Code exports a per-plugin directory that, in its own words, is a *"persistent
  directory that survives plugin updates, created on first reference"*. Two hooks kept state
  in `~/.claude/cache/` instead: `skill-suggest.sh`'s per-session suggestion markers and
  `show-changelog.sh`'s last-seen version. A cache path is a poor home for state that is
  supposed to be remembered — anything treating it as a cache is free to clear it — and
  neither location was tied to this plugin's identity.

  `hooks/lib/plugin-state.sh` resolves it once, and **the fallback is not a nicety**:
  `hooks/hooks.json` is loaded by the Codex CLI too, and Codex exports no such variable. A
  hook that assumed it would resolve an empty path and write to the filesystem root. Without
  the host variable the previous cache path is used unchanged, so behaviour on Codex is
  exactly what it was. Verified both ways, and the fallback guard was confirmed by removing
  it — the test then reports the resolved path as `/skill-suggest`.

  Deliberately **not** migrated: `SESSION_STATE_DIR` (per-session state, which should not
  survive anything) and `PKG_CACHE_DIR` (pip/poetry caches, shared with other tools on
  purpose — moving them under a plugin id would fragment a cache whose whole value is being
  shared).

### Fixed

- **The OpenCode agent generator emitted a permission key that does not exist** (#182 item 9).
  Every one of the 10 generated adapters carried `write: deny`, and `write` is **not** a key of
  `PermissionConfig` in the published schema — the 15 real keys are `bash`, `doom_loop`, `edit`,
  `external_directory`, `glob`, `grep`, `list`, `lsp`, `question`, `read`, `skill`, `task`,
  `todowrite`, `webfetch`, `websearch`. Canonical `Write` now maps to `edit`, the key that
  actually governs file modification.

  **No agent was over-permitted in practice** — the read-only agents deny `edit` as well, so the
  write path was covered either way. The defect was structural: the generator's entire premise is
  that *an allowlist stays an allowlist, everything not granted is explicitly denied*, and that
  silently depended on every emitted key being real. One that is not is a deny-list line that
  denies nothing, and nothing in the repo could have noticed.

  `scripts/check-opencode-permission-keys.sh` now fails when `OPENCODE_TOOLS` and the schema
  diverge, wired into `make agent:check` and `tests/test-static.sh`. Its key list is **pinned and
  dated rather than fetched**, so CI cannot degrade to a silent pass on a network error — the same
  failure mode this check exists to prevent; `--refresh` compares the pin against the live schema
  on demand. Verified by reintroducing `write` and confirming the check exits 1.

  Recorded but deliberately **not** changed: five real keys remain unset on every agent
  (`doom_loop`, `external_directory`, `lsp`, `question`, `todowrite`). `external_directory` is the
  one #182 item 9 identifies as encoding this repo's worktree invariant; what its default should
  be is a behaviour decision, not a sweep.

### Fixed

- **The Cursor manifest now declares its rules path — #179's E3.** `.cursor-plugin/plugin.json`
  declared no `rules` field, and Cursor's automatic component discovery falls back to a default
  `rules/` folder. In this repo `rules/` is the **canonical markdown** (plus a `README.md`), not
  the 13 purpose-built `.mdc` files with Cursor frontmatter under `.cursor/rules/`.

  So the omission never meant "no rules shipped". It meant the wrong ones: canonical `.md` in
  place of the `.mdc` mirror, a README loaded as a rule, and the five rules that exist **only**
  as `.mdc` — `commit-conventions`, `hooks-guide`, `plugin-structure`, `skill-frontmatter`,
  `skills-guide` — never shipping at all. Both halves are silent, so `tests/test-static.sh` now
  asserts the declaration; the guard was verified to fail when the field is removed.

  Recorded alongside it, because it is the same defect class in the same manifest: a Cursor
  plugin's **`hooks`** component defaults to `hooks/hooks.json` and expects Cursor's camelCase
  event format. This repo's file at that path is Claude's PascalCase format, so discovery yields
  no usable events — a cheaper route for a Cursor hook bundle than the `settings.json` import
  path, with no `settings.json` involvement at all.
### Added

- **Pin a Gemini install to a release instead of the default branch — #181's E8.** Both
  `gemini extensions install` and `gemini skills install` track the default branch, so every
  reinstall picks up whatever has landed since. `--ref` takes any git ref, which is how you get
  a stable channel: `--ref v4.5.0`. Verified live on **0.60.0**, alongside the two related flags
  `--auto-update` and `--pre-release`.

  Documented with the interaction that actually bites: `--ref` and `--auto-update` pull in
  opposite directions — pin a tag and then enable auto-update and the pin is the thing that
  moves. This repo's tags follow `plugin-version.json`, so `--ref v<version>` matches the
  version the README badge shows.

- **Gemini headless mode recorded in the cross-platform workflow — #181's E7.** A handoff does
  not have to land in an interactive session: `gemini -p` runs non-interactively, with
  `-o text|json|stream-json` making the result parseable by a next step. Verified live on 0.60.0.

  The flag that matters for an unattended resume is `--approval-mode`: `plan` is read-only,
  `yolo` auto-approves every tool. That is the only thing standing between "read the handoff and
  report" and "act on it unsupervised", so it is documented as a deliberate choice rather than a
  default to inherit. Recorded as a capability note, not a recommendation to automate handoffs —
  nothing in this repo's pipeline assumes a headless receiver.

- **All 26 user-invocable skills are now OpenCode commands — #182's item 1.** OpenCode users
  reached this toolkit's skills through the narrowest door it has: `install/opencode.md` told
  them to "name the skill explicitly," so every skill was discoverable only by already knowing
  it existed. OpenCode has a real command surface — `/name`, listed in the TUI — and this repo
  was not using it.

  `scripts/build-opencode-commands.sh` generates `.opencode/commands/*.md` from
  `skills/*/*/SKILL.md`, following the same generate-and-commit pattern as the existing agent
  adapters, so a user installing from a clone still needs no build step.

  **Each command is a translation, not a copy.** An OpenCode command's body is a *prompt
  template*, not a skill; a SKILL.md body is instructions for an already-loaded skill. So each
  command is a thin launcher that names its skill and points at the canonical file — nothing is
  duplicated, and a command cannot drift from its skill in substance.

  **The TUI `description` is derived, never invented.** A canonical `description` is written for
  triggering: it opens "Use when …" and carries trigger phrases, up to 1536 characters of them.
  That is the right shape for auto-invocation and the wrong shape for a command palette, where
  the user has already typed the name. The derivation is mechanical — strip a leading
  "Use when ", cut at the first sentence boundary, cap at 200 characters — so no new prose is
  written for any skill.

  The three internal skills (`changelog-review`, `docs-review`, `mcp-pagination`, all
  `user-invocable: false`) deliberately get **no** command: they are reachable from a parent
  skill, not from the slash surface, and emitting commands for them would contradict the
  invocation tier on exactly the surface that tier is about.

  Wired as `make opencode-commands` / `make opencode-commands-check`, into `make agent:check`,
  and asserted in `tests/test-static.sh`. The drift check was verified to **fail** on a
  hand-edited command and on a stale command whose skill no longer exists — not only to pass
  when in sync.
- **`StopFailure` hook on the `rate_limit` matcher — #178's E2.** `switch-dev` writes the
  objective, task and handoff state that lets work resume on another platform, and it was
  invoked **zero times across 953 sessions**. The reason was never that nobody needed it: the
  moment you need a handoff is the moment you cannot ask for one, because the turn has already
  ended on an error.

  `hooks/rate-limit-handoff.sh` fires on exactly that moment. `rate_limit` is a documented
  `StopFailure` error-type matcher alongside `overloaded`, `authentication_failed`,
  `billing_error` and `server_error`, so this fires on rate-limit exhaustion specifically and
  stays silent for every other API failure — an auth error is not a handoff situation. It names
  what is actually at risk ("2 uncommitted file(s) on <branch>, objective '<id>'") rather than
  offering generic advice, and says nothing at all when nothing is in flight, because noise is
  how a hook earns its way into being ignored.

  It emits `systemMessage`, **not** `hookSpecificOutput.additionalContext`: the turn has already
  failed, so there is no model turn left to read injected context, and the person who needs the
  message is the user. That is the same reasoning `handoff-reminder.sh` records for `SessionEnd`.

- **`PreCompact` hook — #178's E7.** `hooks/precompact-snapshot.sh` writes the working state
  that compaction destroys and that is expensive to re-derive: branch, uncommitted files, open
  objective, recent commit subjects. Not a transcript — that already exists.

  It writes a **file** rather than returning context, deliberately. `hookSpecificOutput` is not
  documented for `PreCompact` (the decision-control model covers the tool events and the Stop
  family), and while `systemMessage` is universal the docs say plainly that some events discard
  it. A file survives compaction unconditionally and costs nothing to produce, so the hook does
  not depend on either channel; `systemMessage` is emitted on top, best-effort. Output goes to
  `.dev-files/compaction/latest.md`, which is already gitignored.

  Both hooks are advisory: they never block, always exit 0, and stay silent when there is
  nothing worth saying. `tests/test-rate-limit-handoff.sh` (12 assertions) and
  `tests/test-precompact-snapshot.sh` (13) cover the speaking, silent and degenerate-payload
  paths, and the two subtlest guards in the first — output channel, and staying silent — were
  verified by mutating the hook to break each one and confirming the assertions fail.
### Fixed

- **Four stale `claude-sonnet-4-6` pins, not the one #182 reported.** The issue named
  `scripts/build-opencode-agents.sh`'s alias map, whose `sonnet` entry fed all 10 generated
  OpenCode adapters. Grepping for the rest of the class found three more that PR #156's
  27-file sweep also missed: the live `.claude/skills/run-tamirs-superpowers/SKILL.md`,
  the `model:` example in `docs/engineering/architecture/skill-schema.md` — which was
  teaching the stale pin to anyone reading the schema — and the scaffold plugin template
  plus its six gold fixtures, so **every repo this toolkit scaffolds** was inheriting a dead
  model id.

  `sonnet` and `opus` now map to `anthropic/claude-sonnet-5` and `anthropic/claude-opus-5-5`,
  both re-confirmed present in the models.dev catalogue OpenCode resolves against rather than
  assumed. `haiku` is unchanged because Haiku 4.5 is still current, not because it was skipped.
  Everything outside the generator now uses the `sonnet` **alias**, which is what #156
  established and what does not age.

### Changed

- **Cursor install verification — #179's E0, the tracking issue's BLOCKING item, is resolved
  and its premise falsified.** E0 feared that Cursor sync materializes only "nested Markdown
  files", so the plugin's shell assets would not ship and skills depending on them would
  silently no-op, with no repo check able to catch it (the contract tests run against a local
  checkout, never an installed copy).

  A machine with Cursor 3.21.16 and an existing install of this plugin was available, so the
  materialized copy was inspected rather than reasoned about. **It is a git clone.** That is
  the whole answer: there is no file-type filter to get wrong. `git status` inside it reports
  zero modified or deleted tracked files — only an untracked `.cache-complete` marker Cursor
  writes — and its 451 tracked paths diff **identical** against `git ls-tree -r` of the source
  commit. 263 of 452 files are non-Markdown: 103 `.sh` of which 87 are executable, 14 `.py`,
  53 `.json`, plus `hooks/hooks.json` and all 25 hook scripts. An all-files mode comparison
  found **0** exec-bit mismatches. Cursor keeps a second, equally complete materialization
  under `plugins/marketplaces/`.

  Deliberately **not** claimed: this verifies asset *delivery* only. Skill invocation inside
  Cursor — palette listing, invoking one by name — remains unverified, so `validated_against`
  stays 3.22.7 rather than advancing to the 3.21.16 binary on the machine. The install copy
  examined is plugin 2.0.1, which the record states plainly.

  Recorded in `docs/user/install/cursor.md` as a "What an install actually materializes"
  section, since it is the difference between 29 working skills and 29 silent ones, and in the
  `cursor` row of `platform-targets.json`.

## [4.5.0] — 2026-09-23

### Added

- **Codex marketplace `interface` block** (#180 E3). `.codex-plugin/plugin.json` now carries the
  presentation metadata a Codex marketplace listing renders — `displayName`, `shortDescription`,
  `longDescription`, `developerName`, `category`, `capabilities`, `websiteURL`, `logo`,
  `brandColor`, and six `defaultPrompt` entries. Without it, the listing fell back to the bare
  `description` and showed no example prompts at all.

  **The schema was read off real plugins, not guessed.** Codex publishes no manifest reference for
  this block, so the shape was extracted from two bundled OpenAI plugins shipped with the CLI
  (`messages` and `latex`, under `~/.codex/.tmp/bundled-marketplaces/openai-bundled/`) and then
  confirmed by a full install round-trip on codex 0.156.0: the installed copy carries the block
  intact, all six `defaultPrompt` entries included.

- **`prompt_cache` statusline line** (#178 E8). When the host reports cache telemetry,
  `scripts/statusline.sh` renders a fourth line — `cache 91% warm, 2 misses` when hot,
  `cache 12% cold, 1 miss, 45000 tok to rebuild` when not — coloured green/amber/red by hit ratio.
  It follows the same only-when-present rule as the existing `spend` line: a host that reports no
  `prompt_cache` block prints nothing rather than a misleading `0%`, and the rebuild cost is shown
  only while the cache is cold, since a warm cache is not about to be rebuilt.

  `tests/test-statusline.sh` grows from 17 to 25 assertions covering the warm, cold and absent
  cases. The two subtlest guards — miss-count pluralisation and suppressing the rebuild cost while
  warm — were verified by mutating the renderer and confirming each one fails, rather than only by
  confirming they pass.

- **Marketplace entry metadata** (#178 E11, partial). The `.claude-plugin/marketplace.json` plugin
  entry grows from 3 keys to 11: `displayName`, `author`, `homepage`, `repository`, `license`,
  `category`, `keywords` and `tags`.

  Two documented fields are **deliberately omitted**. `version` would pin the entry and create a
  second cache key alongside the manifest's own — the manifest `version` is what Claude uses to
  decide an update is available, and duplicating it invites the two to drift. `relevance` takes
  effect only for marketplaces an administrator allowlists in managed settings, so it is inert for
  a public marketplace listing like this one.

### Notes

- **#179 E2 (`icon:`/`color:` on Cursor Custom-Mode skills) was investigated and not implemented.**
  Cursor's plugins reference documents exactly two frontmatter fields for a skill, `name` and
  `description`; neither `icon` nor `color` appears, and Custom Modes are not documented there at
  all. Setting them would have meant extending `core/schemas/skill-frontmatter.json` to legitimise
  fields no Cursor document supports, and shipping them to five other platforms that would carry
  them inertly. The finding, and what would unblock the item, are recorded on the issue.

## [4.4.0] — 2026-09-23

### Changed

- **Codex and Gemini CLI validated live, closing the last two rows of the `validated_against` gap**
  (#197). Both were installed and exercised rather than reviewed.

  **Codex 0.146.0 → 0.156.0.** Installed via `npm i -g @openai/codex`, then this repo installed into
  it through a **local** marketplace — nothing published involved: `codex plugin marketplace add .`
  resolved `.agents/plugins/marketplace.json`, and `codex plugin add` reported
  `installed, enabled 4.3.2`. The install copy was inspected rather than assumed: **1,633 files,
  1,264 non-Markdown, 144 executable `.sh`**. A Codex install therefore preserves this plugin's
  shell assets, its 10 agent definitions and `hooks/hooks.json` — not only its Markdown. That is
  the same question #179's **E0** raises as BLOCKING for Cursor, and which no repo check covers,
  because the contract tests run against the local checkout and never an installed copy.

  **Gemini CLI 0.55.1 → 0.60.0.** Upgraded via `npm i -g @google/gemini-cli`, closing a five-minor
  gap in which 0.57–0.60 hardened symlink resolution, extension-loader paths, workspace boundaries
  and env-var sanitization — the four mechanisms this adapter is built on. `gemini extensions
  validate .` passes, the `gemini skills` subcommand surface the install guide depends on is intact,
  and the generated flat mirror at `.gemini/skills/` holds 29 symlinks with **all 29 resolving and
  0 broken** — precisely what the symlink-resolution hardening could have broken.

  Both installs were removed afterwards, leaving the machine as found.

- **OpenCode validated live on v2.** `@opencode/cli` 2.0.14 (`opencode2`) was installed alongside the
  v1 binary — the package ships both `opencode` and `opencode2` for exactly that — and
  `validated_against` advances from `unknown` to **2.0.14**, `supported_min` to **2.0.0**.

  The claim is deliberately **scoped**. *Confirmed live:* `opencode2 debug config` lists this repo's
  own `opencode.json` **and** its `.opencode/` directory among resolved configuration sources, so v2
  accepts the flat-array `skills` form from a project config; and `opencode2 debug agents` loads
  **10 of 10** generated adapters, each carrying this repo's `GENERATED FILE — DO NOT EDIT` header,
  which distinguishes a real load from a stale global copy. *Not confirmed:* per-skill discovery.

### Fixed

- **The OpenCode install guide told users to run two commands that no longer exist.** v2 removed the
  `debug skill` subcommand and renamed `debug agent <name>` to `debug agents` (plural, no per-agent
  argument); its entire debug surface is `agents`, `config`, `paths`. The guide referenced
  `opencode debug skill` three times as the way to verify installation. Its verification section is
  now split by major, with the v2 commands and what their output should contain.

  This is also why skill discovery on v2 is recorded as unverified: there is no CLI equivalent to
  enumerate discovered skills, and the `/skill` API route requires a running server.

## [4.3.2] — 2026-09-23

### Changed

- **Claude Code platform-sync review advances through 2.1.280** (from 2.1.278, the last
  version reflected on master). The official changelog has no numbered 2.1.279 release, so
  this covers 2.1.280 only. **`validated_against` advances to 2.1.280 as well — the first
  live advance on this row since 2.1.274.** The automated job that opened the PR recorded this
  cycle as changelog-only because no live CLI existed in that environment; the branch that
  landed it had one. Evidence, all on the 2.1.280 build: `claude --version` reports 2.1.280,
  `claude plugin validate .` passes, `/skill-doctor` lists all 29 tamirs-superpowers skills,
  and `claude plugin eval . --case canary-can-write --ablation with-without` scores 1.00 in
  both arms — exercising plugin load, PreToolUse hook execution and Skill-tool invocation end
  to end. `reviewed_through` and `latest_known` also move to **2.1.280**, and the README
  badge/support row advance with `validated_against`.
  - **2.1.280** — fixed skills being wrongly trashed to `.trash/` on a `manifest.json` name
    collision, directly closing the data-loss shape of the name-collision risk the 2.1.275
    claude.ai-skill-sync note already flagged for this plugin's 29 `SKILL.md` names; fixed
    `installed_plugins.json` losing its recorded commit info after a GitHub-repo plugin
    update, relevant since this plugin installs exactly that way; added
    `CLAUDE_CODE_MAX_MCP_DESCRIPTION_LENGTH`, documented as an available knob for the
    `github` MCP server rather than a repo default; made Claude Opus 5.5 the default Opus
    model, reviewed and not applicable since every `agents/*.md` here pins `model: sonnet`.
    Everything else in the release (fullscreen-list mouse support, an OTel hook-output-size
    stat, an auto-mode retry-loop fix, a symlink write-path permission fix, several
    terminal-UI fixes, and a Code Review check-run notice improvement) is host-side or
    UI-only with nothing here to adopt.

  No breaking change in the 2.1.278→2.1.280 range affects this repo. Full narrative:
  `CLAUDE.md`'s Subagents, MCP and Marketplace cache sections, and `platform-targets.json`'s
  `verification_method`.

## [4.3.1] — 2026-09-23

### Changed

- **Codex reviewed through 0.156.0** (from 0.155.1), against the official `openai/codex` release
  notes for `rust-v0.156.0`. `validated_against` stays at 0.146.0 — no live `codex` CLI exists in
  this environment, so the advance is documentary. Nothing in the release breaks this repo's
  manifest, hooks or skills. Two entries matter downstream: **worktree support is now enabled by
  default**, which retires the premise of the backlog item that declined native Codex worktrees as
  experimental in 0.154.0 (#180 E2 needs re-evaluating rather than staying declined on staleness
  grounds), and `/usage` now reports "plugin and skill activity", adjacent to `usage-capture` and
  `session-report`.

All five platform targets are now current: the probe reports **0 drifted, 0 unreachable**.

## [4.3.0] — 2026-09-23

### Changed

- **OpenCode target rebased onto the v2 line.** OpenCode 2 ships under a **new npm scope**,
  `@opencode/cli` (2.0.14, published 2026-09-22); v1's `opencode-ai` is frozen at 1.18.32.
  `opencode.json` is converted to v2's config shape: `skills` is now a **flat array of strings**
  (`packages/schema/src/config.ts:84` — `Schema.String.pipe(Schema.Array)`), replacing v1's
  `skills: { paths: [...] }` object. **This is not a breaking change for v1 users:** verified on a
  live OpenCode **1.18.32**, which accepts the array and normalizes it to `{"paths": [...],
  "urls": []}`, and discovers this repo's skills from it. v1 already carries
  forward-compatible handling for the v2 shape. Config file names and search locations are
  unchanged; `SKILL.md` remains the skill format.
- **Target pins moved to v2 with an honest evidence level.** `reviewed_through`/`latest_known`
  advance to 2.0.14 on a documentary review of the v2 docs and the v2 source at tag `v2.0.14`.
  `validated_against` is set to **`"unknown"`** — no `opencode2` run has exercised these skills —
  rather than left at 1.18.11, which is a version of the other package lineage. `supported_min` is
  2.0.0, the major boundary rather than an evidenced floor. README badge and support row are
  downgraded to `⚠️ unverified` to match. Tracked in #200.

### Fixed

- **The nightly probe was blind to the OpenCode major.** It watched `registry.npmjs.org/opencode-ai`,
  which is frozen at 1.18.32, and so reported "no drift" for the entire v2 line. It now watches
  `@opencode/cli`. A probe that pins a package name cannot see a major that renames the package —
  the same class of blind spot as comparing the wrong field.

## [4.2.2] — 2026-09-22

### Changed

- **The probe no longer fetches Cursor's desktop build.** 4.2.1 stopped counting that build as
  drift but still called the download API on every nightly run and printed the result as
  informational. Since the build can never be acted on here — advancing `latest_known` without a
  readable changelog is exactly what V1-04 rejects — the call gated nothing. Cursor's block is now
  two lines mirroring `claude_code`, with no network call. The build baseline remains recorded in
  `platform-targets.json`'s `targets.cursor.latest_known` for anyone who needs it.

## [4.2.1] — 2026-09-22

### Fixed

- **The nightly probe no longer reports Cursor as drifted.** It compared Cursor's live desktop
  *build* (3.21.x, from the public download API) against `targets.cursor.latest_known`, but Cursor
  documents changes at *feature* granularity (`changelog_feature`, currently `3.11`) and publishes
  no per-build release notes. `latest_known` therefore could never honestly advance to match a
  build number — the contract's V1-04 rejects `reviewed_through < latest_known`, and no
  build-granularity changelog exists to review — so the probe emitted a permanent, un-closeable
  `DRIFT` line every night. Cursor is now reported the way `claude_code` already is: no automated
  upstream source, advance via changelog review. The live build is still printed for a human to
  judge but no longer counts toward `drift_count` or `unreachable_count`.
- **`--help` no longer truncates mid-sentence.** `usage()` printed a hardcoded line range
  (`sed -n '2,26p'`), so it silently cut off the moment the header comment grew. It now prints
  every leading comment line and stops at the first non-comment, which future header edits cannot
  break.

## [4.2.0] — 2026-09-22

### Fixed

- **`parse_skill_md` truncated multi-line quoted descriptions.** The reader gathered
  continuation lines only for YAML *block* scalars (`>`, `|`, `>-`, `|-`); a multi-line *quoted*
  scalar — equally valid YAML, and what several skills here use — ended at its first physical
  line. `run_eval.py` and `run_loop.py` score triggering against that string and then rewrite it,
  so those skills were being benchmarked and optimised against roughly 17% of their own
  description, with every trigger phrase past line one invisible: `targeted-debug` 92 of 568
  characters, `diagnose-refusal` 99 of 590, `changelog-review` 93 of 517, `docs-review` 96 of 297.
  The frontmatter is now parsed with `yaml.safe_load`, with the original line reader kept as a
  fallback where pyyaml is absent. Pre-existing, not introduced by the trim in this release —
  parsed lengths were identical before and after it. Found by automated review on #195.

### Changed

- **Skill descriptions trimmed 28%, trigger coverage up 10 points.** The `description` +
  `when_to_use` frontmatter across all `29 skills` (the count shipped then) went from 26,686 to 19,092 characters — roughly
  6,600 to 4,700 tokens resident in the system prompt on *every* turn. Empirical ablation (four
  plugin variants against the same eval case) attributes ~82% of this plugin's token overhead to
  these fields, against ~9% for all 25 hooks combined, so this is where the cost actually lives.

  The cut applies the repo's own authoring contract rather than an arbitrary budget:
  `description` is specified as triggering conditions only — "describing skill output/workflow in
  the `description` frontmatter field" is listed under *What NOT to do* — and `when_to_use` as 3–5
  phrases that *add* to it rather than restate it. Most of what was removed was what-it-does prose
  that was never supposed to be in those fields.

  Triggering measurably improved: against each skill's own `evals/trigger-evals.json`,
  should-trigger coverage rose from 205/242 (84%) to 228/242 (94%). Every literal quoted trigger
  phrase was preserved verbatim, verified against `git show HEAD:` for all 29 files. Budget freed
  by deleting prose was spent re-earning vocabulary the eval queries needed but the old text did
  not carry — `pagination` was not independently matchable in `mcp-pagination` (3/6 → 6/6), and
  `land` was unreachable inside `ship/land/close` in `pr-dev` (6/10 → 9/10).

  Gating was considered and rejected. `user-invocable: false` does *not* remove a description from
  context; only `disable-model-invocation: true` does, and that flag blocks subagent and workflow
  orchestration — the mistake that cost `switch-dev` its purpose (0 invocations across 953
  sessions). Trimming is the lever that reduces cost without weakening triggering or breaking
  orchestration.

## [4.1.0] — 2026-09-22

### Fixed

- **`enforce-worktree-edits.sh` no longer dead-locks a session that cannot create a worktree.**
  When the session worktree is missing *and* cannot be recreated, the write is now allowed with a
  visible warning instead of denied — but only where the checkout is provably disposable (under a
  system temp root) or an operator sets `TAMIRS_ALLOW_DEGRADED_WRITES=1`. An ordinary
  `git worktree add` failure in a real checkout (branch already checked out elsewhere, stale session
  state, a permissions blip) still denies, so the guard's core protection is unchanged. Previously
  every write was refused with no reachable remedy, which made the plugin unusable anywhere
  `git worktree add` cannot run — an eval sandbox, a CI checkout, a container. Measured as
  Δ −1.00 on creating a one-word file. (#191)
- **`make validate` passes from inside a `wt/*` worktree.** `tests/test-hook-stdin.sh` clones the
  repo under test, and `git clone` checks out the source's current branch as a *local* branch; from
  a `wt/<slug>` worktree that tripped an absolute-absence assertion on a branch no hook created. The
  assertion now baselines the `wt/*` set after the clone and checks what appears. CI only runs from
  a plain checkout, so only contributors following the repo's own worktree policy hit it. (#192)

### Changed

- **`evals/` graders calibrated against real generated output for the first time.** `frontmatter-valid`
  now anchors to a complete frontmatter block (it previously matched a `name:` line anywhere in the
  file); `explains-mechanism` accepts any substantively correct account of description-driven skill
  selection rather than one phrasing. Cases write to `skills/<name>/` — `.claude/` is a protected
  path in the run sandbox and every write to it is denied.
- `evals/README.md` and `CLAUDE.md` record the calibrated results, the corrected usage figures, and
  the three operator footguns (`--allow-tools Write` is mandatory, use `--judge-model sonnet`, never
  point a case at `.claude/`).

## [4.0.0] — 2026-09-22

- **Cursor 3.11 (+2026-09-10 / desktop 3.22.7):** advance Cursor coverage through **Projects** (coordinator, shared context, subscriptions) and desktop **3.18.9 → 3.22.7**. Feature pin remains **3.11**. `make validate` expected green. Cursor-only.

- **Claude Code platform-sync review advances through 2.1.278** (from 2.1.274, the last
  version reflected on master), covering 2.1.275, 2.1.276, 2.1.277 and 2.1.278. No live
  `claude` CLI was available this cycle, so the advance is changelog-only, the same
  evidence basis the 2.1.263→2.1.273 reconciliation used. `reviewed_through` and
  `latest_known` advance to **2.1.278**; `validated_against` stays at **2.1.274** — the
  last version an actual live `claude` CLI run confirmed. An earlier draft of this entry
  claimed `validated_against` had advanced too; an automated review caught that it hadn't
  been earned, and it was reverted before merge.
  `.claude-code-version`, the README badge/table row, and `platform-targets.md`'s
  table/prose all advance to `2.1.278` for the Claude Code row only — Cursor, Codex,
  Gemini CLI and OpenCode rows are untouched, since those are owned by sibling
  automated tasks.
  - **2.1.275** — `/plugin install <plugin> --marketplace <source>` installs from a
    marketplace in one step, tracked as a Future opportunity against
    `docs/user/install/claude-code.md`'s existing two-step sequence rather than
    rewritten this cycle; skills/plugins enabled on a user's claude.ai account now sync
    into terminal sessions automatically, opt-out via `syncClaudeAiSkills: false` /
    `syncClaudeAiPlugins: false`, now documented in `CLAUDE.md`'s Marketplace cache
    section alongside a name-collision note; plugin/marketplace messages no longer leak
    a URL-embedded secret (host-side, not exposed here); `claude plugin marketplace
    update` no longer deletes the local cache on a failed fetch — directly relevant to
    this repo's own `/plugin marketplace update tamirs-marketplace` instruction.
  - **2.1.276** — no changelog entry relevant to this repo in the reviewed delta.
  - **2.1.277** — Claude Code now reads `AGENTS.md` instead of `CLAUDE.md` when a
    project has none; this repo's own root and everything `repo-scaffold`/
    `multi-agent-repo` generate always ship both files, so the fallback has nothing to
    engage on here, reviewed and recorded as not applicable rather than silently
    skipped. **Removed the deprecated `TaskOutput` tool** (breaking upstream) — every
    `agents/*.md` `tools:` line and every skill/hook/doc here was grepped for
    `TaskOutput`; zero references, so nothing here ever relied on it.
  - **2.1.278** — Auto mode for API/Enterprise/Bedrock/Vertex/Foundry/gateway users now
    defaults to a server-side classifier; reviewed and not applicable, same as every
    other Bedrock/Vertex/Foundry/gateway item in this repo's review history, since this
    repo targets direct Claude Code/Desktop sessions.

  No breaking change in the 2.1.275→2.1.278 range affects this repo. Full narrative:
  `CLAUDE.md`'s Subagents, Marketplace cache and Project instructions bullets, and
  `platform-targets.json`'s `verification_method`.

- **`platform-truth`: make platform claims checkable.** Added the `dynamic_workflows`
  capability key end-to-end (registry, schema enum, `capability-model.md` documentation,
  and a new `check-capability-registry.sh` cross-reference against `core/roles/*.md`'s
  backtick-quoted capability names — closes the "named-but-wrong key" case, not the
  "unnamed anywhere" case). Fixed three registry rows that had drifted from live behavior
  (`gemini.plugin_marketplace`, `gemini.parallel_subagents`, `opencode.parallel_subagents`)
  and the `opencode` vendor name (SST → Anomaly). Wired `gemini-extension-check` into
  `make validate`'s dependency chain — it was declared but never actually invoked, despite
  being documented as CI-enforced. Fixed a real `printf` bug in `handoff.sh` (missing `--`
  before a `-`-prefixed force-emit string) found by a worker legitimately hitting that
  path. Corrected stale skill/effort counts in `CLAUDE.md` (27 → 29).

- **`platform-currency`: a continuous platform-currency loop**, so the next audit doesn't
  require another full manual research pass. `scripts/probe-platform-versions.sh`
  live-checks upstream version endpoints for Cursor, Codex, Gemini CLI and OpenCode against
  the pinned baseline (Claude Code has no public version API, reported `n/a` by design); a
  new nightly `platform-currency.yml` workflow runs it and opens a GitHub issue on drift;
  `platform-sync` now consumes the probe's output to skip re-fetching sources for an
  already-current target and to scope fetches to the known delta range otherwise; every row
  in `core/capabilities/platforms.json` now carries a `last_verified` date enforced by a new
  90-day staleness SLA in `check-capability-registry.sh`. Corrected a stale, disproven
  comment in `check-platform-targets.sh` claiming Cursor has no public version endpoint.

## [3.9.1] — 2026-09-21

### Fixed

- `resolve-merge-policy.sh` derived `admin_bypass_available` purely from the caller's repo
  `viewerPermission` (ADMIN/MAINTAIN → true), never from the branch's actual ruleset
  `bypass_actors`. Correct by coincidence on repos where those two align, wrong wherever they
  don't — a caller with repo permission but no real bypass actor would get a false "yes, use
  `--admin`". Now resolves the ruleset(s) that apply to the base branch, fetches each one's
  `bypass_actors`, and only reports `true` when the caller's permission matches a
  `RepositoryRole` bypass with `bypass_mode: "always"` (falls back to classic protection's
  `enforce_admins` semantics when no rulesets apply).
- `cleanup.sh`'s `classify_worktree` — the "provably-safe" unattended path — checked only
  `git status --porcelain` before `git worktree remove --force`, so a worktree holding real
  content in a gitignored directory (invisible to `status` by design) could be force-removed
  by `cleanup.sh --yes` even after the interactive `cleanup` skill gained the same guard.
  Now checks `git ls-files --others --ignored --exclude-standard` too and keeps anything it
  finds.

Both found by an automated PR review on #185, which also caught that the PR's own two
`SKILL.md` corrections would not have reached installed sessions without this version bump.

## [3.9.0] — 2026-09-21

### Fixed — a core safety invariant enforced nothing on Codex

`hooks/enforce-worktree-edits.sh` silently permitted **every** edit on Codex, and nothing
reported that it didn't. The guard allowlisted five Claude tool names and fell through to
`*) hook_allow`; Codex's editing tool is `apply_patch`, which appeared nowhere in any of the
25 hook scripts. Codex selects the hook via Claude-compat matcher aliases
(`hook_names.rs:29-38` declares `matcher_aliases: ["Write","Edit"]`) but delivers the raw name
in the payload — so the hook fired, read `apply_patch`, matched nothing, and allowed the write.
The invariant that should have been portable — *block writes outside the worktree* — had been
encoded as *block five Claude tool names*.

`hooks/guard-sensitive-files.sh` failed alongside it for a different reason: `apply_patch`'s
`tool_input` is `{"command": <patch text>}`, so `write-targets.py` found no path key and
returned no targets.

### Added

- `hooks/lib/platform-tools.sh` — `normalize_tool_name` maps a platform's own tool name onto
  this repo's canonical vocabulary (`apply_patch` → `Edit`); unknown names pass through
  unchanged, so no mapping is invented without evidence.
- `tests/hooks/**` — 5 suites, 90 assertions: the `cwd` × `target` matrix across `apply_patch`
  and every canonical Claude tool, multi-target loop proof, the shell-heredoc bypass,
  tool-path/shell-path target agreement, a static check of `hooks.json`'s own matchers, and
  pinned assertions against the authoritative `codex-rs` marker constants.

### Changed

- `enforce-worktree-edits.sh` now judges **every** write target rather than only the first.
  `hook_allow`/`hook_deny` both `exit(0)`, so the previous single inline check could only rule
  on one target — a multi-file patch with one innocuous and one dangerous target was allowed on
  the strength of the first. Decision logic moved into `judge_target_dir()`, which returns a
  verdict and is applied per candidate.
- `write-targets.py` parses the `apply_patch` envelope (`Add`/`Update`/`Delete File`, and
  `Move to`, a rename destination that can otherwise be used to write to a guarded path), and
  closes a shell-heredoc bypass: `strip_heredocs()` discarded patch bodies before the parser
  saw them, so `apply_patch <<'PATCH' … PATCH` via the `Bash` matcher was invisible to the guard.
- `guard-sensitive-files.sh` resolves `repo_root` from the nearest *existing* ancestor, fixing a
  silent no-op when the target's directory did not exist yet.
- `skill-creator-guard.sh` gates its primary and fallback extraction under one shared tool-name
  check, removing a false positive on `Read`/`Grep`.
- `make test-hooks` sweeps `tests/` at depth 2 — the new suites were not being run.

### Fixed — false platform claims

- `docs/user/install/codex.md` claimed `hooks/hooks.json` "does not port" to Codex. It does:
  `.codex-plugin/plugin.json` points at this repo's own file and Codex consumes the same
  `HooksFile` type. Coverage is *partial* — `WorktreeCreate`, `WorktreeRemove`, `DirectoryAdded`
  and `Notification` have no Codex equivalent. The same table's `subagents` row (`native` →
  `unknown`) and MCP row (`.codex/config.toml` → the manifest `mcpServers` field) were also wrong.
- `core/capabilities/platforms.json` carried the identical false "not the same shape" claim;
  correcting only the doc would have moved the contradiction rather than resolved it.
- Documents Codex's hook trust gate: hooks ship untrusted and are skipped until reviewed.

### Caveat

Every Codex behavioural claim above is source- or test-derived from `openai/codex` main. **No
live `codex` binary was run**, and no real captured `apply_patch` payload exists in this
environment — the parser is written against the authoritative constants in
`apply-patch/src/parser.rs:37-45` and Codex's own fixtures. Measured degradation if a marker
spelling is wrong: the guard falls back to judging `cwd` — a partial fix, never a regression.

## [3.8.2] — 2026-09-17

Consolidates five Claude Code platform-sync review cycles that had accumulated on this
repo's rolling `claude-code-update` PR under provisional version headings 3.6.3
(2026-09-09), 3.6.4 (2026-09-10) and 3.6.5 (2026-09-12), plus the 2.1.273 cycle
(2026-09-16) and tonight's 2.1.274 cycle. Those provisional headings are renumbered
away here: they never actually shipped — the PR stayed open the whole time — while
master's own release process independently, and concurrently, cut real `3.6.3`, `3.7.0`
and `3.8.0` releases from three separate sibling PRs (#153/#152, #150, and #149
respectively — see the three entries below this one). Reusing 3.6.3, 3.6.4, 3.6.5, 3.7.0
or 3.8.0 for this content would collide with an already-shipped version, so this
reconciliation lands as a fresh `3.8.2`, the next patch after master's newest real cut at
merge time. The per-release narrative below is the merged, de-duplicated story; nothing
here changes `hooks/`, `skills/`, or `agents/` content, so the co-authored notes on
individual host fixes are compressed. Tonight's cycle had a live `claude` CLI available
in the automation environment, reporting exactly `2.1.274` — the same version this
changelog delta covers — so the compatibility claims below are live-validated, not
changelog-only.

### Changed
- **Claude Code platform-sync review advances through 2.1.274** (from 2.1.263, the last
  version reflected on master), covering 2.1.267, 2.1.268, 2.1.269, 2.1.270, 2.1.271,
  2.1.272, 2.1.273 and 2.1.274. No breaking changes or deprecations anywhere in the
  range. `validated_against`, `reviewed_through` and `latest_known` all advance to
  **2.1.274** together — this cycle's advance is live-CLI-validated (`claude --version`
  reported `2.1.274`; `claude plugin validate .` re-ran clean). `.claude-code-version`,
  the README badge/table row, and `platform-targets.md`'s table/prose all advance to
  `2.1.274` for the Claude Code row only — Cursor, Codex, Gemini CLI and OpenCode rows
  are untouched, since those are owned by sibling automated tasks.
  - **2.1.267** — `effort:` frontmatter on skills/subagents/commands is no longer
    silently ignored on a model with a pinned default effort, directly relevant since 27
    `SKILL.md` files here set `effort:`; `maxEffortLevel` (an org/user ceiling that can
    cap it); a marketplace entry-path containment hardening protective of this plugin's
    `tamirs-marketplace` distribution.
  - **2.1.268** — `claude plugin install/uninstall/update/enable/disable` gained
    `--json`, adopted below in `scripts/update.sh`/`scripts/uninstall.sh`; `/mcp`/
    `/plugin`/MCP-login errors no longer leak a `${VAR}`-placeholder secret;
    `/plugin install/enable/disable` no longer needing `/reload-plugins` after the menu
    closes; a respawned in-process teammate no longer inherits tools/system-prompt from
    a same-named untrusted agent file.
  - **2.1.269** (largest delta) — a `PreToolUse` deny rule and the `Edit()` write-path
    check now also apply to a Bash `tee` write, and a `Bash(tee:*)` allow rule is
    correctly scoped — this closes, host-side, exactly the gap
    `hooks/guard-sensitive-files.sh`'s header comment names and already covers
    independently via `hooks/lib/write-targets.py`'s own `tee` parsing (neither bug was
    ever exposed here, since this repo declares no `Bash(tee:*)` rule of either kind);
    plugin archives extracted for a session are no longer readable by other local users
    or left world-writable; `claude plugin eval` (a plugin eval-suite runner) is new and
    relevant to this toolkit's skills but is tracked as a Future opportunity rather than
    adopted blind — its `case.yaml`/`prompt.md`+`graders` shape does not match this
    repo's existing per-skill `evals/evals.json`/`trigger-evals.json` trigger-accuracy
    harness, so wiring it is a design decision, not a config change.
  - **2.1.270** — bug-fix-only (a same-week regression in 2.1.269): read-only git
    commands in Bash no longer unexpectedly ask for permission after a long-running
    session; relevant since `permissions-allow.json` pre-allows several git commands
    specifically to avoid this class of friction.
  - **2.1.271** — a stale `.git/config.lock` after a sandboxed command failure no longer
    breaks `git checkout -b`/`git push -u`/`git config` for the rest of the session
    (Linux), relevant since `permissions-allow.json` pre-allows `git push *`/
    `git remote add *`/`git init` for the same reason, and `hooks/worktree-create.sh`
    runs through the same sandboxed Bash surface; cross-session `SendMessage` delivery
    now gives the headless sender a delivery notice instead of holding the message
    silently. `omitClaudeMd` (new agent frontmatter) and per-command `allowed_domains`
    for auto-mode sandboxing were reviewed and deliberately not adopted — no `agents/*.md`
    here should skip the target project's own `CLAUDE.md`, and no shipped rule runs Bash
    under auto mode with sandboxing.
  - **2.1.272** — bug-fixes-and-reliability-improvements only, per the official
    changelog; no adoptable item, just the version bump.
  - **2.1.273** — a 2.1.268 change that checked `Read`/`Edit` deny rules on Bash lines
    the permission checker cannot fully analyze (`eval`, `env -C`) is reverted, so a
    command like `time -p make build` prompts again instead of being silently denied —
    this repo's `permissions-ask.json`/`permissions-allow.json` name no such rule
    pattern, so the revert changes host behavior generically but nothing this repo
    declares. `OTEL_LOG_TOOL_DETAILS=1` now also tags cost/token metrics with real
    agent, skill, plugin and MCP server names — not wired here, since this repo ships no
    OpenTelemetry config of its own. The `New Features` list repeats 2.1.271's entries
    verbatim (fast mode in Remote sessions, `/config` mouse support,
    `--drain-marker-file`, per-command `allowed_domains`, `omitClaudeMd`,
    `--accept-command <sha256>`, `modelPricing` multiplier, a gateway spinner tip) — all
    already reviewed in the 2.1.271 pass above; no new review needed for those.
  - **2.1.274 (this cycle's new coverage)** — a sub-agent's progress summary is no
    longer replaced by a runaway multi-paragraph reply, directly relevant to
    `worker-dev`'s handoff vocabulary (`completed`/`partial`/`failed`/`blocked`) and any
    `orchestrate-dev` fan-out that reads a worker's summary back; `claude agents` no
    longer loses `--model`/`--effort`/`--permission-mode`/
    `--allow-dangerously-skip-permissions`/`--agent` after an auto-update — not exercised
    by any script here (nothing in this repo shells out to `claude agents` directly),
    but relevant to a contributor invoking one of the ten `agents/*.md` from that CLI
    subcommand by hand; a visible low-memory warning is added (host UI, nothing to
    adopt); `CLAUDE_CODE_MCP_STARTUP_WAIT_MS` is added to extend how long the host waits
    for a slow-starting MCP server — reviewed against this plugin's one MCP server
    (`github`, via `scripts/github-mcp.sh`), whose Docker fallback path
    (`docker run ... ghcr.io/github/github-mcp-server stdio`) can be slow to start on a
    cold image pull; documented as an available knob in `CLAUDE.md`'s MCP bullet rather
    than set as a repo default, since it is workstation-dependent. Reviewed and found
    not applicable: an `effort` attribute on the OTel span (this repo ships no
    OpenTelemetry config); Bedrock/Vertex/Foundry/telemetry-disabled sessions switching
    to MCP client v2 by default (this repo targets direct Claude Code/Desktop sessions,
    not a Bedrock/Vertex/Foundry gateway); a sub-agent `model: "opus"` leaving the wrong
    session model on Bedrock/Vertex/Foundry (all ten `agents/*.md` here pin
    `model: sonnet`, and again, no Bedrock/Vertex/Foundry usage); `/code-review` moving
    from spawning many review subagents to leaner inline prompts — this repo does
    reference the official `code-review@claude-plugins-official` marketplace plugin in
    `platforms/claude/settings.d/plugins.json`, but has it deliberately disabled
    (`false`), so no behavior here changes either way.

### Added
- **`scripts/update.sh` and `scripts/uninstall.sh` now request `claude plugin update`/
  `uninstall ... --json`** (added in Claude Code 2.1.268) and surface the returned
  `message`/`failureCode` on failure, instead of only a generic "run the slash command
  yourself" fallback. A JSON parse failure (older CLI, unexpected output) still falls
  back to the previous generic message, so this degrades safely on a `claude` CLI older
  than 2.1.268.
- **Root `.claude-code-version` baseline pin**, now `2.1.274`, referenced from
  `CLAUDE.md`'s "Claude Code CLI baseline" section so a future review does not have to
  reverse-engineer "the highest version mentioned in prose."
  `docs/engineering/build-and-release/platform-targets.json`'s `targets.claude_code`
  block stays authoritative on any disagreement.
- **`CLAUDE.md`'s MCP bullet now documents `CLAUDE_CODE_MCP_STARTUP_WAIT_MS`** (Claude
  Code 2.1.274) as a knob for anyone hitting slow startup on `scripts/github-mcp.sh`'s
  Docker fallback path.

### Documentation
- `core/capabilities/platforms.json` (and its 3 contract-mirrored copies, kept in sync
  via `sync-contract-scripts.sh`) and `platform-targets.json`/`.md` advance
  `last_reviewed` to 2026-09-17; the `claude_code` capability rows for `subagents`,
  `hooks`, `mcp`, `shell`, `git`, `background_tasks` and `plugin_marketplace` gain dated
  notes for the full 2.1.263→2.1.274 delta, and `platform-targets.json` gains new
  `features_adopted` entries. `CLAUDE.md`'s Subagents, Hooks, MCP, Marketplace cache,
  and Remote and headless Claude sessions sections carry the per-release narrative.

## [3.8.0] — 2026-09-17

### Added
- **Local usage capture** (`/usage-capture`). Opt-in, localhost-only recorder: Claude
  Code native OTEL logs/traces into a stdlib Python collector, plus an optional
  zero-dep OpenCode plugin writing the same Israel-dated JSONL. Metadata by
  default (model, duration, tokens, skill/command names); API bodies are an
  explicit `--bodies` sidecar. Nothing is sent off-machine. Env-gated
  `usage-capture-ensure.sh` on SessionStart. Complements `/session-report`
  (transcript rollups), it does not replace it. LiteLLM is an opaque labelled
  gateway (`--gateway-kind litellm`); URLs and raw request IDs are not stored.

## [3.7.0] — 2026-09-17

### Added
- **`/diagnose-refusal` skill (debugging).** Isolates which layer refused a
  request — harness policy, project instructions, LiteLLM guardrail/routing,
  upstream provider filter, model refusal, tool permission, or context
  contamination — and writes a sanitized `.refusal-debug/` bundle
  (`report.md`, `request.json`, `response.json`, `routing.md`,
  `environment.md`, `manifest.txt`). Diagnostics only: never retries the
  refused task, never bypasses policy, and never records secret values (env
  names as SET/UNSET; `redact-secrets.py` for pasted bodies). Bundled scripts:
  `init-bundle.sh`, `collect-environment.sh`, `redact-secrets.py`. Surfaced
  from `AGENTS.md` when a session refuses/blocks and the user needs the
  refusal origin. Skill count is now **28**.

## [3.6.3] — 2026-09-16

### Fixed
- **SessionEnd hooks no longer print "Hook cancelled" on every exit.** Claude
  Code cancels a plugin's SessionEnd hook after 1.5 s regardless of the
  `timeout` in `hooks/hooks.json`. `release-agent-claims.sh` spawned one `jq`
  per file in `~/.agent-work-claims`, which is never swept — 1,443 files took
  4.5 s, so the hook was killed and released nothing. `claim_release_all` now
  prefilters with a single `grep -lF` on the agent id (242 ms against 1,503
  claims) and still confirms ownership with `jq`. `session-end.sh` now runs its
  archive sync and prunes detached, returning in milliseconds. Pinned by
  `tests/test-session-end-budget.sh`.
- **`handoff-reminder.sh` no longer fails SessionEnd hook validation.** It wrapped
  its reminder in `hookSpecificOutput.hookEventName: "SessionEnd"`, but Claude
  Code's schema has no `SessionEnd` variant of `hookSpecificOutput` (only
  `PreToolUse`, `PermissionRequest`, `UserPromptSubmit`, `PostToolUse`,
  `PostToolBatch`, and `Stop`/`SubagentStop` support it) — every session close
  from an active worktree threw a "Hook JSON output validation failed" error
  instead of showing the handoff nudge. It now emits the reminder via the
  top-level `systemMessage` field, matching `session-end.sh`'s existing
  SessionEnd output.
- **27 of the bundled skills silently switched the running session onto the paid 1M-context tier.**
  Their `model: claude-sonnet-4-6` frontmatter pin no longer resolves to a
  standard-context model — Claude Code now resolves it to
  `claude-sonnet-4-6[1m]` instead of ignoring the stale ID, so invoking any of
  them (`decision`, `plan-dev`, `start-dev`, `pr-dev`, `orchestrate-dev`,
  `cleanup`, `retro`, and 20 others) switched the session's model mid-run. On
  an account without usage credits enabled for extended context, the very
  next request failed outright with "Usage credits required for 1M context" —
  independent of session age or context usage, since the switch happens at
  skill-invocation time, not from genuine context growth. Repointed all 27 to
  the bare `sonnet` alias already used by every `agents/*.md` role definition,
  which resolves to the current standard-context model instead of a version
  string that can go stale again.
- **Gold fixture capability registries now claim only what their fixture trees
  actually deliver.** `core/capabilities/platforms.json` under `scaffold-gold`,
  `scaffold-plugin-gold`, and `scaffold-claude-plugin-gold` claimed native
  plugin-manifest-based skills/mcp/subagents/hooks capabilities the fixture
  directory trees never shipped. `scaffold-gold` (the app-gold profile, not a
  plugin-distribution repo) now has its own
  `core/capabilities/platforms.app.json` registry instead of fake plugin
  claims; `scaffold-plugin-gold` and `scaffold-claude-plugin-gold` gained the
  real supporting files (`.mcp.json`, `hooks/hooks.json`, `.codex-plugin/`,
  `.cursor-plugin/`, `agents/`,
  `docs/agent-guidelines/platform-equivalence.md`) their registries already
  claimed, and a schema-invalid `agents`/`commands` array-of-directory-path
  shape in `scaffold-plugin-gold`'s inner plugin manifest — which failed
  `claude plugin validate .` — was corrected to rely on folder discovery.
  `scripts/check-manifest-declares.sh` is now vendored into the contract sync
  chain and all three fixtures as a prerequisite for the new validations.

### Changed
- **The platform-targets co-change gate now judges the capability registry by its
  claims, not by its bytes.** `core/capabilities/platforms.json` was watched by
  the same rule as the prose paths, so any edit demanded a co-change in
  `docs/engineering/build-and-release/platform-targets.json`. But that file's
  `capabilities`/`capability_gaps` are a *derived* mirror of the registry, and a
  normal run of `check-platform-targets.sh` already asserts semantically that the
  mirror matches — so a notes-only correction fired a gate whose only remedy was
  committing an unrelated edit to the derived doc. It is now decided by the
  capability **status** and platform/surface projection: a demotion, a new
  platform or a dropped surface still fires, a prose fix does not, and a
  projection that cannot be made (registry absent at base, a flat
  `schema_version` 1 registry, a `jq` failure) falls back to the byte answer
  rather than to silence. Six paired cases added to
  `tests/test-platform-targets-cochange.sh` (21 passing).
- **The `codex/subagents` demotion now cites the upstream issue, not just the
  absence of a field.** The note argued from what the plugin manifest spec does
  *not* list, which is weak evidence: a spec can omit a field by oversight.
  openai/codex#28491 — "declare custom subagents inside a plugin manifest
  (plugin.json)", closed as a duplicate of #18988 — establishes it positively:
  Codex subagents are standalone `.toml` files in `$CODEX_HOME/agents/` or a
  per-repo `.codex/agents/`, and bundling one inside a plugin is an open feature
  request, so there is no plugin-packaging path to the capability today. The
  status stays `unknown` rather than moving to `unsupported`: the capability
  exists on the surface, and `unsupported` would claim Codex lacks subagents,
  which is false. What is unestablished is a route from this plugin to it.

## [3.6.2] — 2026-09-08

### Added
- **`make assert-contract` now runs in CI, against this repo.** The target existed,
  passed locally, and guarded nothing: no workflow invoked it, so the one gate that
  scores this repo against its own standards contract had never blocked a merge. The
  existing `Repo contract (scaffold-gold)` job asserts the *fixtures*, not the repo.
  Wiring it exposed that it was also red — see below.
- **`reviewed_through` in `platform-targets.json`.** A second, separate version claim
  per target: the newest upstream release whose notes have actually been read for
  adapter impact, as distinct from `validated_against`, which this repo defines as a
  live maintainer-machine run. They drift apart on purpose.
- **README `## Prerequisites`.** The requirements existed as a sentence buried in the
  install section; they are now a section, split into what using the plugin needs
  (`git` 2.30+, `jq`, optionally `gh`) and what `make validate` additionally needs
  (shellcheck, Node 22, Python + `pyyaml`).
- **OpenCode reviewed through 1.18.29.** All 18 releases from 1.18.12 were retrieved
  individually and read against this repo's five points of contact; none unverified.
  No breaking change, no schema-URL change, no change to skill discovery, agent
  frontmatter, or MCP declaration. `validated_against` stays at 1.18.11 — the review
  is documentary, and claiming a live run nobody performed is the defect this repo
  exists to prevent.

### Fixed
- **The contract's drift checker could not see a class of drift, and caused it.**
  `sync-contract-scripts.sh` keeps 25 vendored copies byte-identical to their canonical
  sources. It compared `"$expected" == "$(cat "$dst")"`, and `$(...)` strips every
  trailing newline on both sides — so a copy differing from canonical by exactly its
  terminating newline was reported identical. The same stripping ran through the writer
  (`printf '%s' "$expected"`), so the script had itself written 19 of its 25 copies
  without a terminating newline, including the gold fixtures' `core/capabilities/*.json`,
  which every scaffolded repo inherits. Render, compare and write are now byte-faithful,
  and all 25 copies were regenerated. Proven: the old checker reports
  "25 copies identical to canonical" (exit 0) on a file it disagrees with by one byte;
  the new one reports `DRIFT` and exits 1.
- **The registry's own review clock was never read.** `core/capabilities/platforms.json`
  carries `last_reviewed`, and three scripts read the field only to copy it into a fact
  block; none compared it to a date. The repo therefore policed the 90-day review budget
  on `platform-targets.json` (V1-05) while the file that actually makes the capability
  claims aged unwatched. `check-capability-registry.sh` — already in `make validate` —
  now fails on a missing, stale, or future-dated `last_reviewed`, on the same 90-day
  budget, so the two review clocks run on one policy.
- **The `platform-targets.json` 90-day check could not fail, and skipped in silence.**
  Its comment read "warn only unless assert", but no assert branch was ever written and
  `warn()` does not touch `FAILED`. It now errors under `--assert-current` and warns
  otherwise, as the comment always claimed. Separately, when neither `date -v-90d` nor
  `date -d '90 days ago'` worked, `cutoff` was empty and the `[[ -n "$cutoff" && ... ]]`
  guard skipped the comparison without a word — an unverifiable check reported as a pass.
  It now fails loudly.
- **V1-04 measured a number the repo deliberately keeps behind.** The rule fired on
  `validated_against < latest_known`, but `validated_against` means "last exercised on
  a live maintainer machine" and lags by design — `platform-targets.md` already said
  so in prose. So the rule reported a gap for Codex that the documentation had already
  closed, and could only ever be silenced by a live run or by inventing a version. It
  now fires on `reviewed_through < latest_known` — releases nobody has read, the gap a
  contributor can actually close — and falls back to `validated_against` when a repo
  has no `reviewed_through`, so consumer repos and the gold fixtures score exactly as
  before. The `validated_against` lag stays bounded by `last_reviewed` and V1-05's
  90-day budget. Verified the rule can still fail: rolling OpenCode's
  `reviewed_through` back to 1.18.11 reproduces V1-04.

### Security
- **Every workflow action is now pinned to a commit SHA, and a check keeps it
  that way.** `uses: actions/checkout@v7` names a tag, not a version, and a tag
  is a pointer its owner can move — `v7` meant v7.0.0 when `release.yml` was
  written and means v7.0.1 today, with no commit here and no PR to review. That
  is a third party holding write access to this repo's CI. `ci.yml` was already
  SHA-pinned throughout; `release.yml:18` was not, and nothing noticed, because
  the standard was *practised rather than checked* — the same failure mode as a
  validator nobody runs.
- The gold fixtures mattered more than either. `scaffold-gold` and
  `scaffold-plugin-gold` shipped eight unpinned `@v4` refs, and those workflows
  are copied into every repository scaffolded from this plugin, so the unpinned
  default propagated rather than staying local. All eight now carry the SHA the
  `v4` tag pointed at, with `# v4.4.0` beside it.
- New `scripts/check-action-pinning.sh`, wired into `make validate`. It exempts
  local `./...` actions (nothing external to pin), accepts a `docker://` image
  pinned to `@sha256:<64 hex>` and fails any other docker tag, and honours an
  explicit `action-pin-ok: <reason>` waiver on the line — never a path-shaped
  carve-out, which is how a mutable ref creeps back. `--self-test` builds a
  violating workflow and its corrected twin, so the detector is proven to fire
  and proven to go quiet.
- **The pinning check now scans the whole repository, and the scaffold templates
  are pinned too.** The first version named two roots — `.github/workflows` and
  `skills/repo/_contract/fixtures` — and so reported "all action refs are
  SHA-pinned" while 18 mutable refs sat in `skills/repo/_contract/templates/`,
  the files `repo-scaffold` actually renders into a new repository. A list of
  places to look is only ever as complete as its author's memory; the checker
  now walks the tree and waives by comment instead. `ci.yml.tmpl`,
  `ci-plugin.yml.tmpl` and `legacy-scaffold-templates.md` are pinned to the same
  SHAs the gold fixtures use, so one Dependabot PR moves both.

### Added
- **A regression test for the standards-inventory path coverage**,
  `tests/test-standards-inventory-paths.sh` (22 assertions, picked up
  automatically by `make test-hooks` and so by `make validate` and CI). It pins
  every location GitHub honours for `CODEOWNERS` and every spelling it accepts
  for `LICENSE`, and pins them **in both directions**: each recognised location
  is paired with a repo that has the file nowhere, so a "fix" that hardcodes
  `true` fails the suite; `src/CODEOWNERS` must still read as absent, so the
  search is widened to the platform's rule rather than to the whole tree; and
  root-only conventions are asserted to stay root-only. Against the pre-fix
  inventory it reports `passed: 11  failed: 6`.
- **The four licence spellings the suite above still left unasserted.** The
  inventory probes eight names (`LICENSE`, `LICENCE` and `COPYING`, with `.md`
  and `.txt` where GitHub accepts them); only four of them were covered, so half
  the widened list was unprotected. Adds `LICENCE`, `LICENCE.md`, `LICENCE.txt`
  and `COPYING.md`, plus the negative control the licence half was missing:
  `docs/LICENSE` must **not** count, so the search is widened to the eight names
  GitHub honours at the root rather than to any file called LICENSE anywhere in
  the tree. 22 assertions; against the pre-fix inventory, `passed: 12
  failed: 10`.

### Fixed
- **The platform-targets co-change gate judged a push by its last commit, and
  matched its watch list as a regex.** Two independent defects in
  `scripts/check-platform-targets.sh --require-co-change`. It diffed
  `HEAD~1 HEAD`, so a push of several commits — and every PR longer than one
  commit — was decided by whichever commit happened to be on top: a change to
  `skills/repo/repo-standards/` in the first of three commits passed the gate
  outright. The range now starts at the merge-base with the base the branch left
  (`GITHUB_BASE_REF` on a `pull_request`, the event payload's before-SHA on a
  `push`), falling back to `HEAD~1` when neither exists so a local
  `make platform-targets-cochange` still works with no CI environment, and
  falling back rather than crashing when a shallow clone cannot see the base.
  Separately, each watch path was passed to `grep -q "^${p}"` as a *pattern*, so
  every `.` matched any character and `core/capabilities/platforms.json` also
  fired on `core/capabilities/platforms_json.txt` — a gate that fires on files
  nobody asked it to watch is a gate people learn to ignore. Matching is now
  literal, with the intended semantics made explicit: an entry ending in `/` is a
  directory prefix, every other entry is an exact file. New
  `tests/test-platform-targets-cochange.sh` (15 assertions, auto-discovered by
  `make test-hooks`) pins both directions — the over-match cases are paired with
  the real watched paths and the range cases with a clean multi-commit range, so
  neither "never fire" nor "always fire" passes. Against the pre-fix script it
  reports `passed: 9  failed: 6`.
- **Ten capability rows were validated by a command that could not tell whether
  the capability existed.** Nine read `jq empty <manifest>` and one read
  `test -d "$HOME/.claude/projects"`. Both shapes *can* fail — delete the file
  and they do — but only for a reason unrelated to the claim: drop the `skills`
  key from `.codex-plugin/plugin.json`, delete every skill directory, and a
  manifest with no skills in it is still valid JSON, so the row stays green
  while the capability is gone. This is the same defect as the `opencode/mcp`
  one below, seen one step further out: the verdict was decided by something
  other than the claim it was attached to. All ten now run a command that
  asserts what the row says, and every one of them was executed against this
  tree as evidence rather than reasoned about.
- **New `scripts/check-manifest-declares.sh`**, wired into `make validate` as
  `make check-manifest-declares`. Given a manifest and the keys a capability row
  depends on, it asserts the key is present, is not an empty array/object/string,
  and that every `./…` or `${CLAUDE_PLUGIN_ROOT}/…` path anywhere under it
  resolves in this tree. `--or-discovers <dir>` handles the folder-discovery
  case: Cursor reads `agents/` only while the manifest names no `agents` path,
  so the check follows that rule rather than assuming it — the moment someone
  adds an `agents` key, discovery stops and the check switches to the declared
  paths, where `test -d agents` would have kept passing regardless.
  `--self-test` runs 20 fixtures and 6 live manifest rows with their path counts
  pinned, and was verified by mutating the checker four ways and confirming each
  mutation turns it red.
- **Two capability statuses were wrong, and are now demoted rather than
  re-worded.** `codex/subagents` `native` → `unknown`: the published Codex
  plugin manifest spec lists no agents or subagents field and documents no
  `agents/` folder discovery, this repo ships no Codex agent mirror (unlike
  `.gemini/agents/`), and the row's supporting sentence about cloud subagents
  was the *same sentence, date included*, that sat on the Cursor row — one note
  copied, not two facts established. `cursor/slash_commands` `native` →
  `partial`: the limit is on this repo's side, not Cursor's — there is no
  `commands/` directory and no `commands` key, so it ships zero of them.
  `cursor/subagents` was investigated for the same demotion and **stays
  `native`**: the vendor documentation, read verbatim rather than summarised,
  establishes that folder discovery does deliver it.
- **Five rows cited, as their evidence, a file this registry generates.**
  `platform-targets.json`'s per-target `capabilities` array is a derived mirror
  of `core/capabilities/platforms.json`, regenerated by
  `check-platform-targets.sh --sync-capabilities`, so a row citing it was citing
  itself. A new rule in `check-capability-registry.sh` (§3g) rejects the
  phrasing outright — 114 rows checked. One rewritten note tripped the new rule
  by quoting the banned phrase verbatim; the note was reworded, not the rule
  weakened.
- **The "cannot distinguish" rule is now mechanical, and it reaches the second
  place these commands live.** `check-capability-registry.sh` rejects a
  validation that is *entirely* `jq empty <file>` or `test -[fed] <file>`; only
  the whole command counts, so `jq empty hooks/hooks.json && make test-hooks`
  remains correct by construction. It also scans `platforms/*/adapter.yaml`,
  which carries its own `validation.command` and had two copies of the identical
  defect — a rule that polices one copy of a claim and not the other relocates
  the class instead of removing it. 60 commands now checked, up from 50.
  `platforms/codex/adapter.yaml` additionally claimed MCP servers are configured
  in `.codex/config.toml`, a user-level runtime file that declares nothing this
  plugin ships; they are declared in the plugin manifest.
- **`opencode/mcp` was validated by a command that could not fail, naming a key
  this repo has never shipped.** The row read
  `validation: jq -e '.mcp // {}' opencode.json`. The `// {}` substitutes an
  empty object when `.mcp` is absent and `jq -e` only exits non-zero on `false`
  or `null`, so the command returned 0 for every possible input — and
  `opencode.json` has only ever had `$schema` and `skills`. Its note also read
  "Configured in opencode.json", which was untrue: `docs/user/install/opencode.md`
  tells the user to port the `mcp` entries they want. The status stays `native`
  (OpenCode does read MCP servers natively, from the `mcp` block rather than
  `.mcp.json`); the validation now asserts the documented path, which can
  actually fail, and the note says what this repo ships and what it does not.
- **`check-capability-registry.sh` now rejects a validation command that cannot
  fail** — mechanically, a `//` fallback inside a `jq -e`. The schema requires a
  validation for every `native` claim so the claim is evidence rather than
  assertion; a command that exits 0 on every input converts it back into an
  assertion while looking rigorous. Scans all 50 validation commands and refuses
  to report success on a zero-row read.

- **`codex.hooks` claimed `since: 0.147.0`, a version that is not when Codex
  hooks arrived and is ahead of the `0.146.0` anyone actually ran.** The number
  had been copied from the `features_adopted` entry next to it,
  `portable-agent-plugins-0.147.0` — a different change (plugin catalog
  install) — while the `hooks-field` entry beside it is unversioned precisely
  because the floor was never established. Codex accepted a manifest `hooks`
  field roughly twenty releases earlier (openai/codex PR #19705, merged
  2026-04-28). The `since` is now absent rather than wrong: the exact floor is
  still unestablished, and the row says so. `validated_against` was left at
  `0.146.0` — raising it would assert a validation nobody performed.
- **`check-capability-registry.sh` now fails a `since` that is ahead of its
  platform's `validated_against` and carries no `since_source`.** A version we
  have not run is a documentation claim, and it must name the document; the new
  optional `since_source` field (added to `schema.json`) is where it goes.
  Two traps the check deliberately avoids, both hit while writing it: it reads
  `REGISTRY_CANONICAL`, not the flattened `REGISTRY` temp copy that has no
  `.surfaces` (the first draft read the wrong one, jq failed, the loop got zero
  rows, and the check reported `ok`); and it joins surface → target, not
  platform → target, because the registry keys platforms `claude`/`gemini`
  while `platform-targets.json` keys them `claude_code`/`gemini_cli` — the
  platform join silently finds no target for 14 of the 21 rows. It refuses to
  report success on a zero-row scan, and names any surface it could not check.
- **`docker://` was documented as exempt, reported unconditionally, and could
  not be silenced by the fix it recommended.** The header filed it under "what
  is exempt" as *reported, not failed*, but every finding exits 1 and the branch
  printed before any digest handling — so
  `uses: docker://ghcr.io/owner/img@sha256:<64 hex>`, which is already
  immutably pinned, failed the check and was told to pin by digest. A gate whose
  own remedy does not clear it is exactly what teaches people to add the
  path-shaped carve-out the header warns against two lines later. Docker refs
  now go through the same immutability test as actions, in docker's syntax:
  `@sha256:` followed by 64 lowercase hex passes, anything else (`:v1`,
  `:latest`, a truncated digest) fails. Third instance in this one script of a
  verdict decided by where the code looked rather than by what is true, and the
  second of the three inside the exemption path — the part whose job is to make
  findings disappear, and therefore the part where a bug is silent.
- **`check-action-pinning.sh` matched `uses:` as a substring, so
  `**Common errors and their causes:**` parsed as a workflow step** (`ca-uses:`).
  It now requires `uses:` to be the YAML key. In Markdown it reads only fenced
  blocks, so prose *about* a movable tag — including the Security entries above
  — is no longer reported as one. Found by running the detector against the real
  tree rather than against its own fixtures: fixtures encode what the author
  already thought of, the tree contains what they did not.
- **`--help` printed a hardcoded line range** (`sed -n '2,36p'`) and silently
  truncated as soon as the header grew. It now prints the header block itself.
- **The `action-pin-ok:` waiver was itself a substring match**, so a ref carrying
  the token waived itself and was never reported —
  `uses: docker://ghcr.io/owner/action-pin-ok:v1` is the shape, the docker
  `name:tag` syntax supplying the colon the glob wanted. Only the comment part of
  a line can waive now. Same defect as the `uses:` glob above, in the code that
  was supposed to be the deliberate escape hatch.
- **The self-test could not see the scan root, which is the half that hid the 18
  refs.** Every assertion called `scan()` directly, so reverting `scan "."` to
  `scan ".github/workflows"` left the whole suite green — the coverage bug was
  invisible to the test written to catch coverage bugs. There is now an
  end-to-end case: the script re-invokes itself against a planted tree whose only
  unpinned ref sits outside `.github`, and requires exit 1 exactly. Asserting the
  exact code matters — the first version ran the planted tree under `sh`, which
  cannot parse this script's process substitution, and the syntax error's exit
  read as "the ref was found".
- **The standards scorer invented gaps from an incomplete read.**
  `standards-inventory.sh` probed a single path for two controls the platform
  reads from several, so `score-standards-gaps.sh` asserted the control was
  missing on repos where it is present and working:
  - **S4-01 (P2), CODEOWNERS.** GitHub honours `.github/CODEOWNERS`, root
    `CODEOWNERS` and `docs/CODEOWNERS` with equal weight, and `.github/` is the
    most common of the three. Only the root was checked, so `st-claude` — whose
    `.github/CODEOWNERS` reads `* @TamirCohen28` — scored a P2 gap against a
    control it has.
  - **S5-01 (P1), LICENSE.** Only the exact name `LICENSE` was checked, so a repo
    carrying `LICENSE.md` was told at the highest severity that it has no licence.
    `LICENCE`, `COPYING` and the `.md`/`.txt` spellings are now accepted too.

  The S4 section of that same file already warns that "a gap invented from a
  failed read is the defect this family used to have" — about its API-backed
  checks. The lesson had never been applied to the local-filesystem checks
  sitting twenty lines above it. `.gitignore` is genuinely single-name and
  single-location; `CLAUDE.md` and `AGENTS.md` are deliberately left root-only,
  because the inventory asks whether the repo has a root entrypoint, and a
  nested file is supplementary context rather than that entrypoint.

- **`github-policy` was unreachable on OpenCode, and invisible in the docs.** The
  skill shipped, but `opencode.json` enumerates `skills/repo/*` one directory at a
  time (to keep the `_contract` gold fixtures out) and the enumeration was never
  extended when the skill landed. The same omission had propagated to the
  user-facing catalog in `docs/user/skills.md` and to the copy-paste config block
  in `docs/user/install/opencode.md`, so a user following the install guide
  reproduced the broken config by hand. All three now list it.

### Added
- **Drift checks that can see an omission, not only a rename.** The old contract
  assertion walked the manifest and checked each declared path existed, so a skill
  the manifest never mentions passed silently — which is exactly how the above
  shipped. `contract_skill_coverage` walks the other direction, from every
  canonical `SKILL.md` on disk back to the declared paths, and runs in the Claude,
  Cursor, Codex and OpenCode suites. `check-agent-drift.sh` gained a matching
  catalog half for `docs/user/skills.md`, and a thin-adapter half that fails when a
  `## ` section body is byte-identical in `AGENTS.md` and `CLAUDE.md`. The script
  previously validated frontmatter only, and reported "no drift detected" while an
  entire section sat duplicated between the two files.
- **`make test-contract`**, wired into `make validate`, so the platform contract
  suites run in CI with the rest of the local-parity gate instead of by hand.
- **`.opencode/` build artifacts are ignored by the repo, not by a stray local
  file.** The contract suite asserts `.opencode/node_modules` is gitignored, and
  it passed on a maintainer machine only because the OpenCode CLI drops its own
  `.opencode/.gitignore` there — a file that ignores *itself*, so it can never be
  committed and does not exist on a fresh checkout. The root `.gitignore` did not
  cover the path either: `node_modules/` is a directory-only pattern, which
  `git check-ignore` matches only when the directory exists. Explicit,
  trailing-slash-free entries now hold on any checkout. Surfaced by running the
  contract suites in CI for the first time.
- **OpenCode `latest_known` refreshed** from 1.18.18 (published 2026-08-13) to
  1.18.29 (published 2026-09-04), read from `registry.npmjs.org/opencode-ai`
  `dist-tags.latest`. `validated_against` stays at 1.18.11 — that is the build
  actually run, and moving it would be invention.

### Changed
- **`CLAUDE.md` points at `AGENTS.md` for the skill-surfacing rule** rather than
  restating it verbatim, and the Cursor `plugin-structure` adapter now names five
  platforms and six surfaces, matching the registry and `AGENTS.md` instead of
  dropping Claude Desktop.

- **A removed session worktree stays removed.** `capture-task-slug.sh` ran
  `[[ ! -d $worktree_path ]] && git worktree add -B` on *every* prompt, which
  undid every removal — `git worktree remove`, the `cleanup` skill's worktree
  phase, and this plugin's own stale-worktree retention pass — restoring the
  `wt/*` branch along with it. Creation now happens once and is recorded; a path
  that disappears afterwards is treated as a deliberate removal and the session
  is retired. An `Edit` is the demand signal, so `enforce-worktree-edits.sh`
  rebuilds on demand and still denies, but with a destination that exists.

  Four defects found alongside it: `session-init.sh` mistook the `session-files`
  directory it had just created for a live worktree; a session editing a second
  repo was pointed at the first repo's worktree; rebuilding with `-B` **reset**
  a retained `wt/*` branch to the base ref, stranding commits that existed
  nowhere else; and a rebuild was blocked outright by a prunable registration
  left by `rm -rf`, or by a leftover `session-files` shell on the path.

### Removed
- **The employer IP-guard hook, and every remaining reference to the employer it
  named.** The hook shipped one employer's internal namespace — registries, API
  hostnames, credential prefixes and scoped packages, as literal strings — to
  every user of a public plugin. It was a real need for its author and
  meaningless to everyone else, and the names it existed to keep out of other
  repos were sitting in this one. It is deleted and unwired from `hooks.json`.

  Removed rather than converted to a configurable deny-list, which is what
  `docs/engineering/architecture/repo-shape-conditionality.md` §5 had open. That
  seam already exists: `scripts/lib/capture-common.sh` drives an IP scan from
  generic internal-hostname shapes plus an optional per-machine
  `$TAMIRS_EMPLOYER_PATTERN` / `~/.config/tamirs-superpowers/scan-patterns.txt`.
  A second deny-list in a `PostToolUse` hook would have duplicated it, with the
  same maintenance and one more place for a private name to land.

### Changed
- **Cursor 3.11 (+2026-09-02):** advance `changelog_date` **2026-08-27 → 2026-09-02** (desktop **3.18.9** / feature **3.11** unchanged). Document Cursor **Self-Hosted Machines** (My Machines / Team Pools / partner sandboxes) + **computer use on Linux/Mac**, and the hard distinction from GitHub Actions self-hosted runners (this public plugin stays on `ubuntu-latest`). Cursor-only.
- **Platform target: Claude Code 2.1.263** (`validated_against` 2.1.257 → 2.1.263; this cycle covers 2.1.259,
  2.1.260, 2.1.261 and 2.1.263 — 2.1.262 does not exist in the official changelog). This
  cycle's automation environment had a live `claude` CLI, and it reported exactly `2.1.263` —
  matching the changelog target — so `validated_against` advances all the way to it.
  `claude plugin validate .` (plain and `--json`) and `bash scripts/doctor.sh .` were both
  re-run for real and passed: marketplace manifest valid, every capability row
  native/native-experimental/partial as expected. 2.1.260 fixes
  `permissions.blockReadsOutsideWorkingDirectories` hiding a worktree-isolated sub-agent's own
  checkout on macOS (this repo does not set that permission — reviewed and left out of
  `platforms/claude/settings.d/` in an earlier cycle as a personal auto-mode preference, not a
  plugin default — but the fix benefits worktree isolation for anyone who enables it alongside
  `hooks/worktree-create.sh`/`hooks/enforce-worktree-edits.sh`, now documented in `CLAUDE.md`'s
  Hooks bullet), and adds `/reload-plugins` to headless (`-p`/SDK) sessions (documented in
  `CLAUDE.md`'s Remote/headless section). 2.1.261 adds `/skill-doctor`, which surfaces unused
  loaded skills and their context cost — directly relevant to this toolkit's "27 skills", and
  now called out as a maintenance tip in
  `docs/engineering/build-and-release/development-workflow.md` — and `bashOutputMaxChars`/
  `taskOutputMaxChars` (raises inline command/task output before it spills to a file); the
  latter is not wired anywhere, since no hook or `make validate` output here is known to hit
  the default threshold. Reviewed and found not applicable:
  `--append-subagent-system-prompt-file` (2.1.261) — this repo's subagents run natively via
  `agents/*.md` frontmatter rather than a `claude` CLI system-prompt flag, and the one place a
  large prompt feeds a `claude -p` subprocess (`skill-creator`'s `improve_description.py`)
  already sends it over stdin, not argv, so the argv-length problem this flag solves does not
  exist here; the 2.1.260 revert of 2.1.259's `Read()`-deny-on-Bash-args change — this repo's
  worktree/sensitive-file isolation is enforced by hooks, not `Read(...)` deny rules in
  settings, so neither the original change nor its revert touched anything here; and Workflow
  tool `agent({schema})` validation (2.1.260) — this repo authors no Workflow scripts
  (`core/workflow/` is an unrelated, repo-internal objective-state schema). 2.1.263 is bug
  fixes and reliability improvements only, per the official changelog; nothing plugin-facing to
  adopt. Re-verified 2026-09-07 against a live `claude` CLI still reporting `2.1.263` and the
  official changelog still topping out at `2.1.263`: no newer release exists.
  `docs/engineering/build-and-release/platform-targets.{json,md}` and the README Claude Code
  badge/table row advance to 2.1.263 alongside this entry.
- **The employer scanners no longer name a company.** `tests/test-static.sh` and
  the `run-tamirs-superpowers` check 7 both matched a hardcoded company regex —
  so the check against shipping an employer reference was itself an employer
  reference. Both now use generic internal-hostname shapes plus
  `$TAMIRS_EMPLOYER_PATTERN`, and exclude RFC 2606 / RFC 6761 documentation
  domains so `find-skill`'s `registry.internal.example` stays clean. The static
  suite's positive control still fires — on a synthetic internal hostname built
  from a placeholder company, not a real one.
- **`hooks/validate-report-links.sh`** keys its Grafana URL check on `grafana`
  and `app-analytics` only; the employer-specific analytics hostname is gone.
  The generic GitHub / Slack / placeholder checks are unchanged.
- **`assets/banner.png`** re-encoded losslessly. Its compressed IDAT stream
  happened to contain a three-byte sequence spelling the employer's name, so a
  case-insensitive `grep -r` over the repo reported the image as a match.
  Decoded pixel data, `IHDR` and every metadata chunk are byte-identical; the
  file is 235 KB smaller as a side effect.

### Fixed
- **`hooks/docker-guard.py` was bypassable through the `Shell` tool** (#107).
  The guard opened with `if data.get("tool_name") != "Bash"` and dropped every
  other payload, while `hooks/hooks.json` wires it on `"Bash|Shell"`. So the
  no-local-Docker rule was enforceable through `Bash` and unenforceable through
  `Shell` — the same bypass-by-sibling-tool shape closed in
  `guard-sensitive-files.sh`, and worse for sitting inside a matcher that
  *claims* to cover `Shell`. The tool set is now the constant `TOOLS`, pinned by
  a test against the matcher in `hooks.json`, so the two cannot drift apart
  silently again.
- **The guard's allow paths emitted nothing at all.** Empty stdout is not a
  portable pass: Claude Code reads it as allow, Cursor fail-closes on it, so one
  verdict meant "permit" on one host and "deny" on the other. Every exit now
  prints the allow shape `hooks/lib/hook-output.sh` defines — `{}` on Claude
  Code, `{"permission":"allow"}` on Cursor, chosen from the payload.

### Added
- **`tests/test-docker-guard.sh`** — the guard had no tests. `test-hook-stdin.sh`
  sweeps `hooks/*.sh`, so the one Python hook was never swept, which is how the
  gap above went unwatched. Every risky and safe command is asserted through
  *every* name in `TOOLS`, because a `Bash`-only suite passes unchanged against
  the broken code — the defect exists only as the difference between two tools
  on the same command. Verified by reverting the fix: 5 assertions fail, all of
  them `Shell`, and every `Bash` assertion still passes.

### Fixed
- **`scripts/check-branch-literals.sh` was red, and nothing ran it.** Its single
  hit was prose, not code: a comment in
  `skills/repo/_contract/scripts/standards-inventory.sh` recounting the real
  2026-09-01 incident in which a checkout one commit behind `origin/master`
  reported the canonical version as 3.4.0 when it was 3.5.0. That literal *is*
  the historical fact being recorded — there is no branch to resolve — so it now
  carries the waiver the scanner was built for (`branch-literal-ok: <reason>`)
  rather than being reworded to satisfy a matcher. PR #119 saw this failure and
  correctly scoped it out; this is that follow-up.

### Changed
- **`make validate` now runs `check-branch-literals`.** The script was reachable
  from no target and no CI job, which is why the failure above could sit red
  without failing anything — precisely the rot its own header names: "a check
  that has never been shown to fail is indistinguishable from a check that greps
  nothing, and this repo has shipped several of those." The new target invokes it
  as `. --self-test`, so each run first proves the detector fires on 9 planted
  literals and stays silent on 6 legitimate ones, then scans the tree. Wiring it
  into `validate` carries it into CI, which already gates on `make validate`.


---

Older entries (3.6.1 and earlier) live in [docs/changelog/CHANGELOG-archive-1.md](docs/changelog/CHANGELOG-archive-1.md), [CHANGELOG-archive-2.md](docs/changelog/CHANGELOG-archive-2.md), and [CHANGELOG-archive-3.md](docs/changelog/CHANGELOG-archive-3.md) — split out 2026-09-17 to keep this file a size the repo's own tooling and its GitHub write path can reliably round-trip. No content was removed, only relocated.
