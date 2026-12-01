# Review guidance

`/code-review` (Claude Code 2.1.333+) reads this file from the default branch. The full policy is [AGENTS.md](AGENTS.md); these are the checks that matter most in review.

- **Version truth.** The plugin version lives only in `plugin-version.json`. Flag hand-edited versions in manifests, badges or `platform-targets.json`; they must come from `scripts/check-version-truth.sh --sync`.
- **Skills.** Every `SKILL.md` must pass the portable schema in `core/schemas/skill-frontmatter.json`. Flag a hand-written `SKILL.md` that was not produced with `skill-creator`.
- **Hooks.** Flag changes to `hooks/lib/worktree-common.sh` that lack shellcheck and a check of both `capture-task-slug.sh` and `worktree-create.sh`. The four core-safety hooks must never become advisory.
- **Workflows and secrets.** Flag `runs-on: [self-hosted]`, committed secrets (`.mcp.json` takes `${ENV_VAR}` placeholders only) and employer-internal references.
- **Marketplace.** Flag a `marketplace.json` added to this repo; publication goes through `Tamircohen28/tamirs-marketplace`.
- **Platform pins.** `.claude-code-version`, `platform-targets.json`, the README badge and the host notes must agree (`make check-platform-targets check-platform-version-pins`).
