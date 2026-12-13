# tamirs-superpowers for Cursor

A development workflow toolkit for Cursor's agent: plan a change, run it in an isolated
worktree, review it, and ship one pull request, with guard hooks that keep the agent off
other branches and away from sensitive files.

This is the Cursor Marketplace edition, built from the canonical repository by
`scripts/build-dist.sh --target cursor-marketplace`. Source, issues and the full
documentation: <https://github.com/Tamircohen28/tamirs-superpowers>.

## What you get

- **Skills** (`skills/`): planning (`plan-dev`), implementation in a worktree
  (`start-dev`), multi-task orchestration (`orchestrate-dev`), driving a pull request to
  merge (`pr-dev`), repository standards, debugging, documentation review and more.
- **Agents** (`agents/`): role-based specialists such as an implementer, a test engineer and
  read-only reviewers for security, architecture and performance.
- **Commands** (`.cursor/commands/`): one slash command per user-facing skill.
- **Rules** (`.cursor/rules/`): commit conventions, worktree workflow and skill authoring
  rules, each applied only where it is relevant.
- **Hooks** (`platforms/cursor/hooks.json`): guards that block edits outside the active
  worktree, pushes to other branches and writes to sensitive files, plus session start and
  end bookkeeping and short reminders (handoff, scope, done checks).
- **MCP** (`platforms/cursor/mcp.json`): an optional GitHub server. It stays off until you set
  `GITHUB_TOKEN` under Plugins > Configure.

## What it runs, sends and fetches

The hooks are local shell scripts that read the event Cursor passes them and allow or deny
the action, or add a short note for the agent. They send nothing anywhere. The GitHub MCP server starts only when you give it a
token, and talks only to GitHub. The privacy policy is in [PRIVACY.md](PRIVACY.md) and the
security policy in [SECURITY.md](SECURITY.md).

## Install

Install it from the Cursor Marketplace, or import the repository as a team marketplace:
**Settings > Plugins > Team Marketplaces > Add Marketplace > Import from Repo**, then point
it at `Tamircohen28/tamirs-superpowers`.

## License

MIT. See [LICENSE](LICENSE).
