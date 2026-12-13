# Tamir's Superpowers

Five instruction-only skills from the tamirs-superpowers toolkit, for ChatGPT and Codex.

This is the OpenAI plugin directory edition, built from the canonical repository by
`scripts/build-dist.sh --target codex-directory`. It is plain Markdown and JSON: no scripts,
no lifecycle hooks, no agents and no MCP server, which is what the directory accepts in a
skills-only plugin. The full toolkit has 30 skills, including the script-backed development
workflow (`plan-dev`, `start-dev`, `orchestrate-dev`, `pr-dev` and the rest), worktree hooks
and a GitHub MCP server. It installs in Codex from the project's own marketplace (see
Install). Source, issues and the full documentation:
<https://github.com/Tamircohen28/tamirs-superpowers>.

## What you get

- `decision`: turns a pending choice into a plain numbered menu.
- `find-skill`: searches public catalogs for a skill or plugin that fits a task.
- `retro`: turns a rough session into proposed rules, memory or checks, and writes nothing
  without your approval.
- `field-notebook-ui` and `dark-terminal-doc`: two consistent visual styles for documents and
  interactive pages.

## What it runs, sends and fetches

Nothing runs on its own. A skill is a set of instructions the model reads; it starts no
process, reads no credential and sends nothing anywhere. The privacy policy is in
[PRIVACY.md](PRIVACY.md).

## Install

Add it from the plugin directory in ChatGPT or Codex. For the full toolkit in the Codex CLI:

```text
codex plugin marketplace add Tamircohen28/tamirs-superpowers
codex plugin add tamirs-superpowers@tamirs-superpowers
```

## License

MIT. See [LICENSE](LICENSE).
