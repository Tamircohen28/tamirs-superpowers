# The Claude-only distribution (Anthropic's plugin directory)

How this repository ships to [Anthropic's plugin directory](https://claude.ai/directory) without
becoming a Claude-only repository: a generated, tagged subset of `master`, rebuilt on every
release, that nobody edits by hand.

This is the *directory* edition only. The full plugin that the marketplace installs is a
different generated tree, on the tag `claude-full`: see [distributions](distributions.md).

## Why a separate tree at all

The directory reads one plugin folder from one tracked branch or tag and runs its own checks on
every commit it picks up (its [pre-submission checklist](https://claude.com/docs/plugins/pre-submission-checklist)
is the public list). Several of those checks are about the *tree*, not the plugin:

| Directory rule | What this repository has on `master` | Result on `master` |
|---|---|---|
| 512 files or fewer | 1,100+ (tests, docs, evals, fixtures, four platform mirrors) | held for a reviewer |
| No symbolic links | 29 under `.gemini/skills/` | held, and flagged as an inventory gap |
| Only files the plugin needs | `.cursor/`, `.codex-plugin/`, `opencode.json`, `tests/`, … | the validator ran out of budget and stopped (`VALIDATION_INCOMPLETE`) |
| No `CLAUDE.md` at the plugin root | the contributor `CLAUDE.md` | warning |

None of that is wrong for a five-platform source repository, and this toolkit stays one. So the
directory gets the subset it needs, generated from `master`, and `master` stays the only place
anyone commits. The source fixes the directory asked for (credentials from `userConfig` only,
a mod that writes every `$` call at the call site and runs no subprocess, scoped
`allowed-tools`, listing URLs and a privacy policy) were made on `master` and ship to every
platform, because they are correct everywhere.

Leading multi-platform plugins (obra/superpowers, the universal marketplace template,
Anthropic's own official marketplace) all ship one repository that every platform reads in
place, with no lean build. They are small enough not to hit the file-count and symlink holds.
Generating a release artifact that a stable ref tracks is the standard answer elsewhere
(`gh-pages`, Homebrew bottles, a provider's release zip), and it is what this does.

## Directory text preflight

Version 6.5.2 (generated commit `21dda94`) was refused for the directory README's
full-edition install steps and the retrospective's host configuration instructions.
The README now describes only the directory edition. The build supplies report-only
retrospective and planning-only orchestrator text from `platforms/claude/directory/`;
the GitHub edition keeps the original skills and agents.

`make check-claude-dist` also inspects every generated text file, including the
README and JSON manifests, for known policy findings and reports paths and line
numbers. The negative probes reproduce the reported cases. This preflight is
separate from strict CLI validation: a green run is not a portal decision.

## Claude directory workflow expansion

The ten-skill candidate adds six explicitly invoked directory workflows to the
four original skills: implementation planning, targeted debugging, objective
diagnosis, diff review, release readiness, and work handoff. The build copies
their Markdown from `platforms/claude/directory/workflows/` into the Claude
artifact only. It leaves the full toolkit and the OpenAI directory edition
unchanged. The directory README shows what the three evidence workflows return.

The upgraded workflows reason over excerpts pasted directly into the current
request. They do not open project files, attachments or prior conversations:
[the directory policy](https://support.claude.com/en/articles/13145358-anthropic-software-directory-policy)
bars querying or extracting information from user-generated or uploaded files.
There is no file access grant in the workflow frontmatter. The GitHub edition
continues to offer its separate workspace-based workflows.

Regression tests check the ten shipped skills, manifest discovery, the invocation
contracts, and the listing examples. Behavioral scenarios in
[`tests/fixtures/claude-directory-workflow-evals.json`](../../../tests/fixtures/claude-directory-workflow-evals.json)
are not shipped. To evaluate them, load the generated bundle in Claude Code,
invoke each named skill with its input, and check both the answer and tool trace
against the expectations. A static regression pass is not a behavioral or portal
pass. A branch-only preview does not change the published version; the existing
release process governs tagging.

## Listing says less than the package does (6.7.3 rejection)

On 2026-12-31 the portal's latest check, with the `claude` tag at 6.7.3, reported "Directory policy failed: Listing says less than
the product does". The README promised that the workflows read only pasted text, take no
action and change nothing, and did not mention that three agents inherit every tool of the
session. From 6.7.4 the README, the description, the privacy text and the security text state
what each agent reads, writes and runs. `tests/test-claude-dist.sh` fails when an agent is
not named, or an action is left out.

This finding is about our own text, so the answer is a new version. The identity and link
contradiction in the 6.6.6 section below is not among the findings of this result.

## Appeal of 6.7.4, sent: directory changes are on hold

The portal refused v6.7.4 (8d28382) with "Earlier versions didn't pass". The 6.7.3 listing
finding no longer appears, and validation and the security scan passed. The appeal was sent,
as reported on 2027-01-02, and is unanswered.

Until it is answered, **do not release a change to the directory edition**: it moves the
`claude` tag, and a new commit voids the appeal. A release that changes only the edition's
version number leaves the tag alone, so the other platforms can keep releasing. Check before
merging a `plugin-version.json` bump, from the branch that carries it:

```bash
git fetch --force origin refs/tags/claude:refs/tags/claude
d="$(mktemp -d)/dist" && bash scripts/build-claude-dist.sh "$d" --quiet && bash scripts/claude-tag-decision.sh "$d"
```

`hold` is safe to release. `move` would void the appeal. Merges that leave
`plugin-version.json` alone release nothing. v6.5.3 stays live meanwhile.

The appeal text:

> v6.7.4 (8d28382) was refused only because earlier versions didn't pass. This version contains
> the fix, and the earlier finding no longer appears. Validation and the security scan both passed.
>
> The finding before this one was "Listing says less than the product does", and it was correct.
> The README said the workflows only read pasted text and change nothing, but three of the nine
> agents can edit files and run commands. The README, description, privacy policy and security
> policy now say what each part does: ten skills work from pasted text, six agents only read
> project files, and three agents (Implementer, Test Engineer, Integrator) can also edit and
> delete files, run commands, commit and merge, under the user's permission settings.
>
> Publishing this version also corrects the live listing. The live v6.5.3 has the same three
> agents with the same access, but its README doesn't say so.
>
> Other changes since v6.5.3: six new skills that work only from text the user pastes, and no
> more code blocks. The only web address left is my GitHub profile in the author field, which is
> the same in the live version. The agents have the same tools as before. The plugin is Markdown,
> JSON and one PNG icon, with no hooks, MCP servers or scripts.
>
> Please review this version and publish it.

## Update-specific text review (6.6.0 rejection)

On 2026-12-22 the portal refused the 6.6.0 update, listing the privacy policy,
security policy, two visual skills, and the dark-terminal design reference under
its address/link category. Three named files were byte-identical to the prior
approved distribution. The refusal applies to the text in the entire plugin
when any text changes, not just edited files.

The Claude artifact now contains standalone visual specifications in actual
prose, with its palettes and layout guidance intact, rather than bundled code
examples. The decision workflow uses only directly supplied material, and the
two role/policy examples containing fenced sample content are expressed in
plain prose. General and private security support links are in the top-level
README rather than repeated in the policies. The full toolkit and OpenAI
distribution keep their original content and templates.

The local preflight rejects fenced examples and external addresses over the
whole emitted tree, with the documented exceptions for top-level listing
documents and manifest link fields. It also rejects malformed link targets and
download references outside those listing documents. Regression probes pin the
observed cases, including previously unchanged files. A green local scan and
strict CLI run still cannot establish a portal approval. If legitimate
capability requires content the scanner refuses, use the portal appeal route
instead of concealing it.

## Listing metadata refusal (6.6.1)

The portal next refused 6.6.1 with only the generated manifest and listing
README named in its address/link category. The directory-only manifest now
omits the optional homepage, repository and author URLs, retaining the name,
author, license and icon. The README gives the source project identity,
public issue reporting and private security advisory routes in plain
language, without embedded links. Ensure the portal's publisher contact
remains accurate; if a verified link is required, use the appeal channel.

The local whole-artifact checker now rejects external addresses even in
listing files, and Markdown links in the listing README. This is a
conservative project-specific constraint derived from the refusal, not an
assertion about the directory's general rules. The generated artifact's
ten skills, nine agents, visual specifications, policy content and icon
are unchanged. The original full and Codex source metadata is retained.

## Live identity constraint (6.6.2 rejection)

The portal confirmed live v6.5.3 (69fb187) and refused v6.6.2 (2b25eb3)
under its listing-identity category. The generated `author` object had lost
the GitHub profile URL while `name` and absence of `displayName` were unchanged.
The next candidate restores the exact live identity object; no homepage or
repository URL returns, and the README and all workflows remain unchanged.
The local validator pins the complete live identity and permits only its
single metadata URL. All other address checks remain active. The previous
address refusal may still recur: a local check cannot resolve this conflict
in server-side policy. If it recurs, seek manual review without withdrawing
the live listing or removing another capability.

## Explicit published display name (6.6.3 rejection)

The portal refused v6.6.3 (81ff66a) for the restored live author URL,
with the generated manifest as the only named file. The original public
listing title is `Tamirs Superpowers`, not the source edition's differently
punctuated title. The portal's identity guidance recognizes an explicit
`displayName` matching the listing, and the current manifest reference and
pre-submission checklist document this field. The next candidate uses this
exact title and unchanged slug and publisher name, omits the optional
publisher URL, and restores the whole-artifact no-address gate without any
exceptions. This tests a distinct supported identity representation; it
cannot guarantee how the portal compares the complete author object. No
README, skill, agent, or icon changes are made. The published version is
not withdrawn or replaced by this candidate until approved.

## Combined live identity and display title (6.6.4 rejection)

The v6.6.4 portal result again refused listing identity, although validation
and security passed. The portal's remedy says to match the live author object
and explicitly set the listing title if identity already matches. The
[PipingToolset release history](https://github.com/pipingtoolset/pipingtoolset-claude/blob/main/CHANGELOG.md#0105--2026-12-10)
reports the same error and a later passing 0.10.6 version with the original
identity, including its author URL. This is evidence for a distinct candidate,
not proof that our portal will accept it. Preserve the full author object
and the exact public display title together; use the same title in the
README and ordinary publisher wording in the privacy statement. The
exception in the text check is restricted to that original author URL at
that precise manifest field. All other addresses remain prohibited.
The full skills, agents, icon and support information are unchanged.

The official [directory profile](https://code.claude.com/docs/en/plugins/cli-reference#check-a-plugin-against-anthropics-directory)
is available in Claude Code 2.1.305 and later. Run the profile against the
entire generated directory, not merely its manifest. With 2.1.355 the exact
v6.5.3, v6.6.2, v6.6.3 and v6.6.4 bundles all returned zero directory findings;
the last three were refused by the actual portal. Therefore a clean result
does not certify server-side identity acceptance.

## Exact live identity (6.6.5 rejection)

The directory refused v6.6.5 (c3703a9) for identity alone; validation and
security passed, and no address finding was reported. This does not prove
the scanner would accept every address if it got past the identity check.
The published v6.5.3 manifest has no displayName, and v6.6.5's explicit display
title thus differs from the published manifest even though it matches the
listing. The next candidate omits displayName and pins the complete live
author object, preserving v6.6.5's title and privacy wording, skills,
agent files and icon. The generated bundle changes only the manifest
version and omission of displayName. The full and Codex editions keep their
existing metadata. This tests the exact live identity together with the
updated prose; portal approval is not guaranteed.

## Two rules that contradict each other (6.6.6 rejection): appeal, do not re-release

The portal refused v6.6.6 (3f0e9ad) for text changes, naming only the generated
manifest under "download, web address, or link". Validation passed, and so did the
security scan. The manifest's one web address is `author.url`, unchanged from the live
v6.5.3. The `icon` finding (`UNKNOWN_KEY_CROSS_TOOL`) and the image note
(`ASSETS_PASSED_UNREAD`) need no action; the portal says so for the first.

Every combination of the two identity fields has now been refused:

| `author.url` | `displayName` | Version | Refused for |
|---|---|---|---|
| kept | absent (as live) | 6.6.3, 6.6.6 | text change, manifest web address |
| removed | absent | 6.6.2 | listing identity |
| removed | set | 6.6.4 | listing identity |
| kept | set | 6.6.5 | listing identity |

The identity check needs the live URL and the text check refuses it, so no manifest edit
passes both. **Do not cut another version to try one.** Appeal the newest refused version.

Releases 6.6.7 to 6.7.3 have since moved the `claude` tag. Their directory trees differ from
v6.6.6 only in the manifest's `version`, so the same argument applies to them, but an appeal
of v6.6.6 no longer does. What the portal decided on them is not recorded here.

The [appeal rules](https://claude.com/docs/plugins/submit.md#appeal-a-refusal-or-a-rejection)
set the constraints: each decision can be appealed once, an accepted appeal publishes that
version, and a new commit replaces the version and voids the appeal. To appeal, open the plugin
on the [portal](https://claude.ai/directory/manage) and select **Appeal this decision** on the
newest refused version.

If the page offers no appeal, choose **Get help** in the plugin's menu, or email
`directory@anthropic.com`. If the appeal is declined, the remaining route is
[Verified status](https://claude.com/docs/directory/publish.md#prepare-for-review)
(**Help and appeals**, then **Request verified**), which needs a paid plan and a proven domain.

## The two tags

| Tag | Moves? | What it is |
|---|---|---|
| `v<version>-claude` | never | The Claude-only tree of release `v<version>`. The permanent record of what was built. |
| `claude` | when the edition changes | The tag the directory tracks. `release.yml` moves it onto the newest `v<version>-claude` commit, unless only the version number changed since the commit it is on. |

[`scripts/claude-tag-decision.sh`](../../../scripts/claude-tag-decision.sh) decides. A new commit
on the tag voids a pending appeal and starts another review, which a version number alone is
not worth. The listing can therefore show an older version than the newest release; the content
is the same. A comparison that fails stops the job and leaves the tag alone.

The generated commit's parent is the commit `claude` was on, so `git log claude` reads as
the release history of the distribution and nothing else. No branch points at these commits:
git keeps a commit alive as long as a tag does, and the absence of a branch is the point.
There is nothing to check out and edit.

One version number everywhere: the generated `plugin.json` carries the same `version` as
`master`'s, bumped by the usual single-source flow ([`plugin-version-bump.md`](../../../rules/dev/plugin-version-bump.md)),
which satisfies the directory's "raise it with every release" rule without a second counter.

## What is in the tree

**The prose-only edition (6.1.3 onward).** On 2026-11-26 the directory refused 6.1.2 outright,
on seven findings. Every one was a rule for unverified organizations, and `check-claude-dist.sh`
had passed the build. An unverified organization may ship:

- only Markdown, text, JSON, YAML and PNG/JPEG/GIF/WebP/ICO files, none starting with `#!`;
- no `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` in any case, and no `.claude-plugin`
  folder but the plugin's own;
- `allowed-tools` naming only `Read`, `Grep`, `Glob` and `LS`;
- frontmatter keys from an allowed list, and no `${CLAUDE_...}` name in a skill, agent or
  output style;
- a manifest whose every `skills` path ships. A missing one is a load failure, which the portal
  reports as "part of this plugin couldn't be read";
- a manifest with no field outside the directory's allowed list (refused 2026-12-10, "Config
  file fields outside the allowed list accepted only from Verified organizations"): the fields
  Claude Code reads, plus `categories`, `tags`, `contributors`, `_comment` and `$comment`. The
  portal reported the listing links (`documentationUrl`, `supportUrl`, `privacyPolicyUrl`) as
  unrecognized and `displayName` and `engines` as fields from another tool's manifest, so the
  build keeps only `name`, `version`, `description`, `author`, `homepage`, `repository`,
  `license`, `keywords`, `icon` and the component paths (`MANIFEST_KEEP` in
  `scripts/build-dist.sh`), and moves the icon to `.claude-plugin/icon.png`. The source
  manifest keeps every field for the marketplace.
- listing text that describes this edition, not the full plugin (6.3.3): the build writes the
  `description` and `keywords` from `platforms/claude/directory/manifest.json`, because the
  source's name 30 skills, hooks, a statusline and MCP stubs the edition does not ship, and the
  directory policy asks a listing to describe what the plugin does. `check-claude-dist.sh`
  fails a built manifest that names any of them.

Most skills run scripts, so the Claude target now ships:

- the four skills that work as plain instructions and fetch nothing (`DIRECTORY_SKILLS` in
  `scripts/build-dist.sh`: `decision`, `retro`, `field-notebook-ui`, `dark-terminal-doc`).
  `find-skill` and `platform-sync` left in 6.4.0: 6.3.4 was refused on 2026-12-13 with
  "Needs a person's approval" (`AUTO_REFUSED`) for fetching from a server. 6.5.1 drew the
  same refusal with no file named, so from 6.5.2 the build also rewrites what was left that
  reaches the network: `decision` asks the person to paste an issue instead of running
  `gh issue view`, and `field-notebook-ui` and `dark-terminal-doc` name their faces with a
  system fallback instead of loading Google Fonts. Each rewrite asserts its source passage, so
  editing one of those skills fails the build until the rewrite follows;
- nine agents, with the role contracts and policies they link to (`core/roles/`,
  `core/policies/`, both plain Markdown). `research-agent` stays with the full plugin from
  6.5.2, because it tells Claude to search and fetch from the web;
- the output style.

`core/`'s other files, `rules/`, `templates/`, `config/`, `scripts/` and `docs/user/` stay with
the full plugin. The build rewrites each frontmatter to the allowed keys:

- a skill keeps `name`, `description`, `argument-hint`, `model`, `user-invocable`,
  `disable-model-invocation`, and an `allowed-tools` cut to the four safe tools;
- an agent keeps `name`, `description` and `model`. An agent that writes (`Edit`/`Write`) drops
  its `tools` list and inherits the session's tools, and every other agent is cut to a
  read-only `Read, Grep, Glob`, so no reviewer gains write access;
- the output style keeps `name`, `description` and `keep-coding-instructions`.

The allowed key list is not published. This one is the smallest set the portal's finding text
names or implies; widen it only on the portal's evidence. `check-claude-dist.sh` holds every
rule, and `tests/test-claude-dist.sh` plants a violation of each. Adding a skill to the edition
means adding it to `DIRECTORY_SKILLS` after confirming it names no script it needs.

**The directory edition (5.6.2 onward).** Since 5.5.1 the directory *refuses* (not holds) a
version from an organization that is not Verified when it carries a command hook, a local MCP
server, a command in the plugin's settings, or a mod; there is no way to apply for Verified
status yet. 5.5.1 and 5.6.0 were refused on exactly those four findings
(`LOCAL_CODE_HOOK_COMMAND`, `LOCAL_CODE_MCP_SERVER`, `LOCAL_CODE_SETTINGS_COMMAND`,
`LOCAL_CODE_MOD`), while 5.5.0, picked up before the rule changed, stayed in review. So the
Claude target ships skills, agents and the output style only: `hooks/`, `mod/` and `.mcp.json`
are not roots, and the build strips `hooks`, `mcpServers`, `settings`, `types` and
`userConfig` from the manifest copy. `check-claude-dist.sh` fails a tree that carries any of
them (`tests/test-claude-dist.sh` plants each). The full plugin keeps shipping from the
marketplace, unchanged. The list below is the full build's, kept because the checks for
`hooks/`, `mod/` and `.mcp.json` still run when a tree carries them.

[`scripts/build-claude-dist.sh`](../../../scripts/build-claude-dist.sh) writes it — since 5.0.0 a wrapper around [`scripts/build-dist.sh`](../../../scripts/build-dist.sh) `--target claude`, the generic builder every host's subset comes from (see [`distributions.md`](distributions.md)); the Claude arm of its per-target table is what this section describes:

1. **Roots, copied whole**: `.claude-plugin/plugin.json`, `.mcp.json`, `hooks/`, `mod/`, `agents/`, `skills/`, `core/`, `rules/`, `output-styles/`,
   `templates/`, `config/`, `scripts/`, `platforms/claude/`, `LICENSE`, `SECURITY.md`,
   `PRIVACY.md`, `plugin-version.json`. Symbolic links are dereferenced.
2. **Pruned from those roots**: every `evals/`, `fixtures/` and `eval-viewer/` directory,
   the other platforms' build and setup scripts (`build-cursor-commands.sh`,
   `scripts/lib/setup-codex.sh`, …), the other platforms' install and comparison docs,
   `typecheck-mods.sh`, and the two distribution scripts themselves. `CHANGELOG.md`,
   `docs/changelog/` and `docs/engineering/` are left out on purpose: they are where this
   repository describes what it *used* to do, and the directory's scanner reads a sentence
   such as "no longer reads the token from the environment" as a credential read. For the
   same reason no shipped file names a credential variable or the gh token command; the
   check below fails on one.
3. **README**: `platforms/claude/directory/README.md` replaces the five-platform README. It is
   what the listing shows, so it names everything the plugin runs, sends and fetches.
4. **Link closure**: every relative Markdown link in a shipped file is followed; a target
   under `docs/user/` or inside the roots is pulled in, transitively, so no shipped doc points at
   a 404. A target outside the distribution (`CLAUDE.md`, `AGENTS.md`, another platform's
   manifest, a pruned fixture) is left out and listed. A target that exists nowhere is
   reported as already broken on `master`.

The result is around 380 files and no symlinks. Nothing in it is edited after the build.

Not in the tree, deliberately: `CLAUDE.md` and `AGENTS.md` (contributor instructions, never
loaded as plugin context), `tests/`, `evals/`, `docs/engineering/`, `.github/`, the
`.cursor*`/`.codex*`/`.gemini`/`.opencode`/`.agents` mirrors, `gemini-extension.json`,
`opencode.json`, the `Makefile`, and the three root version pins.

## The check that runs on every pull request

[`scripts/check-claude-dist.sh`](../../../scripts/check-claude-dist.sh) holds a built tree to
the directory's rules before anything is pushed: file count, symlinks, file sizes and types,
a manifest holding only fields on the directory's allowed list and a square PNG icon at `.claude-plugin/icon.png`, every credential-shaped `userConfig`
option marked `sensitive`, every MCP credential a `${user_config.KEY}` reference and every
local MCP server started by running a plugin file directly (no shell in front of it), no shipped script or mod
reading a credential from the environment or a file, no download-and-run and no package
launcher, hook commands in the plain `"${CLAUDE_PLUGIN_ROOT}"/path` form, a mod that hands
`$` to no helper and runs no process, no bare `Bash`/`Skill`/`Write`/`Edit`/`WebFetch`/`WebSearch`
in any `allowed-tools`, no credential name in shipped prose, a README that
resolves its links, and, where the `claude` CLI is present, `claude plugin validate --strict`
and `claude plugin test` on the built tree.

It is part of `make validate` (`make check-claude-dist` runs it alone) and the `claude-dist`
job of [`ci.yml`](../../../.github/workflows/ci.yml) runs it with the CLI installed. The
portal is the authority; this is the local stand-in, so a change that would block or hold
the listing fails on the pull request rather than at release. It mirrors the automated rules
only; the [Anthropic Software Directory Policy](https://support.claude.com/en/articles/13145358-anthropic-software-directory-policy)
still applies to what the plugin does.

## What the scanner reads that no checklist says

Each portal validation has taught a rule the public checklist does not state. They are
mirrored in `check-claude-dist.sh`, and `tests/test-claude-dist.sh` plants each shape into
a copy of the built tree and asserts the check names it, so a rule that stops firing is
caught here rather than a release later.

| The scanner's reading | What it looked like here | What the tree does now |
|---|---|---|
| Any script that can "reach" an image is held as running unread code (`UNREAD_ASSET_REFERENCED`), and what counts as reaching widens per validation: on 4.11.1 naming the manifest's folder, on 4.11.3 fourteen scripts of which several name no folder at all | 15 holds on 4.11.1, 0 on 4.11.2 with the icon in `listing/`, 14 on 4.11.3 with nothing changed around it | the distribution ships exactly one image, `.claude-plugin/icon.png`, where the directory asks for it ("Icon isn't at .claude-plugin/icon.png", 2026-12-10). Through 6.3.1 it shipped alone in `listing/`, a folder no script named, because the edition still shipped scripts that could reach it; the edition ships no script now. No other image or font ships |
| A URL host and a credential-looking identifier in the same file is a credential sent to that host (`MCP_FORWARDS_CREDENTIAL_ENV`); `$PWD`, `TARGET_KEYS`, `*_AUTH`, a shell variable named `key` or `pat`, the literal path of the host's own credential store (`~/.claude/.credentials.json`), a camel-case `getToken`, the user config file `~/.claude.json`, the words `printenv` / `export -p`, and a `$schema` URL all count, and the reading widens on every validation | 24 files on 4.11.1, 7 on 4.11.2, 3 on 4.11.3 (`getToken` in the scaffold, `~/.claude.json` in an `mcp-builder` table, an env-dump reading of `platform-specs.md`) | no shipped file pairs a host with any of those; the manifest has no `$schema`; example env vars in `mcp-builder` are `*_ACCESS`; the credential store is described, not named by path; the two files whose vendor credential sits beside the vendor's own host (`notify-pushover.sh`, `github-mcp.sh`) are the only allowed pair |
| `eval` of a program's output, and a here-document, are code the validator cannot follow (`COMMAND_SCRIPT_NOT_FOLLOWED`) | `notify-pushover.sh` evaluated the formatter's output | the formatter prints base64 lines read back as data; no shipped shell script uses `eval`; the here-documents in hooks stay, as a reviewer hold |
| A launcher or a download-and-run command in a string or a comment is one the plugin runs (`RUNTIME_FETCH_EXEC`) | an `npx shadcn` hint in a deny message, a `curl -o` in a comment | strings and comments in what the plugin runs name no launcher; a skill that teaches `npx tsc --noEmit` is content and only warns |
| `Monitor` in `allowed-tools` is a shell grant (`ALLOWED_TOOLS_BROAD`) | two skills | dropped; the person approves the watch |
| A mod that reads files and can submit a prompt is held whatever it submits (`MOD_DATA_LEAVES_BY_PROMPT`) | the handoff button | the button is gone: the band displays "type /switch-dev handoff" and the mod makes no `prompt.submit` call, so there is no pair to name; the directory README says so |
| Every script that names a folder holding the file that names the mod is held (`COMMAND_NAMES_MOD_FILE`); with the `modules` entry in `hooks/hooks.json`, every hook that reached `hooks/lib/` through a variable counted | `hooks/lib/hook-output.sh`, `hooks/lib/platform-tools.sh`, `scripts/notify-pushover.sh` named on 5.0.1, "more places than it lists" | since 5.0.2 the entry lives in `mod/modules.json`, loaded through the manifest's `hooks` field, so `hooks/` holds no mod file (the 5.0.2 scan confirmed: no `hooks/`-folder finding remained); nothing shipped names `mod/` except the manifest's `types` and `hooks` fields, each spelled out to one file. The same scan then held the plugin root *itself* as a folder holding mod files: the root variable written by itself or with a modifier in its braces (`${PLUGIN_ROOT:-}` in `hook-output.sh`, a bare `${CLAUDE_PLUGIN_ROOT}` in a comment and a self-test label of `check-manifest-declares.sh`); 5.0.3 removes those, and `check-claude-dist.sh` refuses every shape named here. `check-manifest-declares.sh` still carries the token in the parser lines that strip it from an audited manifest's paths, which is data, so that file may stay with a reviewer |

Held for a reviewer by design, and left alone: the here-documents, the stdio MCP server, the prompt the handoff button submits, and `hooks/notify.sh` running
`osascript`.

## How a release flows

`release.yml` is unchanged up to the GitHub release; the `claude-dist` job runs after it:

1. Check out the commit `v<version>` names.
2. Build the tree and run the check against it; stop on any failure (the release tag already
   exists, so a failed distribution never blocks the marketplace release).
3. Confirm the built `plugin.json` carries `<version>`.
4. Write the tree as a git tree through a scratch index, commit it with the previous `claude`
   commit as parent (none on the first run), tag the commit `v<version>-claude`, and move the
   tag `claude` onto it with a forced tag push, unless only the version number changed.
5. Write the step summary. The directory finds the new commit through the push webhook or
   its scheduled check; "Check for new commits" on the plugin's portal page runs it at once.

Rollback is one of: move `claude` back to the previous `v<version>-claude` tag, or type that
tag into the **Tracked branch or tag** field on the portal's Settings tab.

## Protecting the tags

A tag ruleset on `v*` and `claude` should allow only the release workflow to create or move
them. Two facts shape it:

- `claude` is moved with a forced tag push on every release, so the ruleset must allow
  updates and non-fast-forwards for the bypass actor, and the bypass actor must be able to
  push `v*-claude`.
- The default `GITHUB_TOKEN` cannot be named in a ruleset's bypass list. Set the repository
  secret `RELEASE_PUSH_TOKEN` to a fine-grained personal access token with **Contents:
  write** on this repository, and the `claude-dist` job pushes with it (the checkout step
  reads `secrets.RELEASE_PUSH_TOKEN || github.token`). Add the token's owner, or a GitHub App
  if one is used instead, to the ruleset's bypass list. Until the secret exists the default
  token pushes, which works as long as no ruleset guards the tags.
- **Contents: write does not reach repository settings.** `repo-description.yml` writes the
  repository *description* (`PATCH /repos/{owner}/{repo}`), which needs **Administration:
  write** on a fine-grained token or the classic `repo` scope. Give it a separate secret,
  `REPO_ADMIN_TOKEN`, scoped to this one repository; the workflow falls back to
  `RELEASE_PUSH_TOKEN` and fails with a 403 (never a silent pass) when that token is
  Contents-only. Keep the release token at Contents: write — the tag push does not need more.

Ruleset settings, in the GitHub UI (Settings → Rules → Rulesets → New tag ruleset):

| Field | Value |
|---|---|
| Target tags | `v*` and `claude` (two include patterns) |
| Rules | Restrict creations, Restrict updates, Restrict deletions |
| Bypass list | the `RELEASE_PUSH_TOKEN` owner (or the App), mode *Always* |
| Enforcement | Active |

## Submitting and resubmitting

The portal submission's repository and folder cannot change after it is created, but the
tracked ref can. The first `v<version>-claude` tag exists only once a release has run, so:

1. Merge the pull request that carries the source changes.
2. Merge a version bump, which runs `release.yml` on its own (or dispatch it:
   `gh workflow run release.yml -f version=X.Y.Z`); wait for the `claude-dist` job to report
   the two tags.
3. On the plugin's page at <https://claude.ai/directory/manage>, Settings → **Tracked branch
   or tag** → `claude` → Save.
4. If the submission was rejected, **Resubmit for review** on the Review tab; otherwise
   **Check for new commits**.

Every later release needs only step 2, and the merge does it: when the edition changed, the tag
moves and is picked up on its own.

## Keeping the three in step

| Change on `master` | What follows |
|---|---|
| A new root-level file the plugin needs | add it to the `claude` arm of `build-dist.sh`'s target table; the link closure does not reach files nothing links to |
| A new development-only subtree under a shipped root | add it to `PRUNE_DIRS`/`PRUNE_PATHS`, or the file count climbs toward 512 |
| A new `userConfig` option whose name contains `token`, `secret`, `key` or `password` | it must be `sensitive: true`, or the check fails |
| A new rule in the directory's checklist | mirror it in `check-claude-dist.sh`, so it fails here first |
| A new outbound call in shipped code | describe it in `PRIVACY.md` and `platforms/claude/directory/README.md` before the security scan asks |

---

<p align="center"><a href="https://github.com/Tamircohen28">Have a Question?</a>&nbsp;·&nbsp;<a href="https://github.com/Tamircohen28/tamirs-superpowers/issues/new/choose">Open an Issue</a></p>
