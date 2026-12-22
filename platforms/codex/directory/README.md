# Tamir's Superpowers

Audit a migration between agent hosts against the Superpowers integration registry. The
ChatGPT and Codex edition also includes decision records, retrospectives, styled documents
and the engineering playbook.

This is the OpenAI plugin directory edition, built from the canonical repository by
`scripts/build-dist.sh --target codex-directory`. It has four instruction-only skills and one
hosted tool server, and no scripts, lifecycle hooks or agents. The full toolkit has 30
skills, including the script-backed development workflow (`plan-dev`, `start-dev`,
`orchestrate-dev`, `pr-dev` and the rest) and worktree hooks. It installs in Codex from the
project's own marketplace (see Install). Source, issues and the full documentation:
<https://github.com/Tamircohen28/tamirs-superpowers>.

## What you get

Tools, from the hosted server at `https://tamirs-superpowers-mcp.vercel.app/mcp` (source in
[`platforms/codex/mcp-server`](https://github.com/Tamircohen28/tamirs-superpowers/tree/master/platforms/codex/mcp-server)):

- `audit_host_migration`: compare an explicit inventory with the bundled, dated integration
  registry. It distinguishes native references from adaptations, blockers, and unverified
  features. It does not open file paths or test your actual checkout.
- `draft_decision_record`: a decision record with context, criteria and options, and either
  the decision or a numbered menu to pick from.
- `draft_retro`: a retrospective with a friction table and numbered proposed changes.
- `render_terminal_doc`: Markdown rendered as a styled dark document, shown inline and
  returned as one HTML file.
- `search_playbook` and `get_playbook_section`: answers from the toolkit's own playbook, with
  a link to the source.

Skills:

- `decision`: turns a pending choice into a plain numbered menu.
- `retro`: turns a rough session into proposed rules, memory or checks, and writes nothing
  without your approval.
- `field-notebook-ui` and `dark-terminal-doc`: two consistent visual styles for documents and
  interactive pages.

## What it runs, sends and fetches

Every tool is read-only. The server needs no sign-in, reads none of your accounts, fetches
nothing from the web and stores nothing: it receives the text a tool call carries, returns
its result, and forgets it. The skills are instructions the model reads and run nothing.
Details are in [PRIVACY.md](PRIVACY.md).

## Install

Add it from the plugin directory in ChatGPT or Codex. For the full toolkit in the Codex CLI:

```text
codex plugin marketplace add Tamircohen28/tamirs-superpowers
codex plugin add tamirs-superpowers@tamirs-superpowers
```

## License

MIT. See [LICENSE](LICENSE).
