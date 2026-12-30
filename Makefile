.PHONY: mcp-server-content mcp-server-content-check mcp-server-test worktrees-migrate check-detached-subshells check-repo-description gemini-hooks gemini-hooks-check antigravity-plugin antigravity-plugin-check agents-skills agents-skills-check check-skills-ref check-token-budget check-token-budget-offline test-skill-contract-strict
.PHONY: help setup setup-plan capture install update uninstall validate lint test plugin-validate test-mods typecheck-mods test-repo-contract \
	check-manifest-versions check-platform-equivalence check-agent-drift \
	check-feature-equivalence check-platform-targets platform-targets-sync \
	platform-targets-assert platform-targets-cochange agent\:check agent-polish-gate \
	assert-contract repo-standards-gate opencode-agents opencode-agents-check \
	opencode-commands opencode-commands-check check-opencode-permission-keys \
	cursor-commands cursor-commands-check \
	check-marketplace-schema check-doc-claims check-doc-standards test-hooks doctor check-version-truth \
	check-capability-registry validate-roles check-gemini-adapter gemini-extension \
	check-action-pinning check-manifest-declares \
	gemini-extension-check bootstrap-dev github-policy github-policy-plan \
	check-github-policy github-labels github-labels-plan check-github-labels

SKILLS_DIR := skills
HOOKS_DIR  := hooks
CONTRACT_DIR := skills/repo/_contract

help:
	@echo "Available targets:"
	@echo "  setup                   — render repo config onto this machine (detect, diff, confirm)"
	@echo "  setup-plan              — show what setup would change; writes nothing"
	@echo "  capture                 — the inverse: review this machine's hand-edits back into the repo"
	@echo "  github-policy-plan      — show what the GitHub repository policy would change; writes nothing"
	@echo "  github-policy           — apply the GitHub repository policy (diff + confirm per repository)"
	@echo "  check-github-policy     — validate the canonical policy document (offline)"
	@echo "  github-labels-plan      — show which canonical labels this repo is missing or has drifted; writes nothing"
	@echo "  github-labels           — apply the canonical label set (create + update, confirm; never deletes without --prune)"
	@echo "  check-github-labels     — validate the canonical label set and the repo's label consumers (offline)"
	@echo "  install                 — bootstrap ~/.claude/settings.json and specialist agents"
	@echo "  update                  — refresh plugin + agents"
	@echo "  uninstall               — remove installed agents and uninstall plugin when possible"
	@echo "  worktrees-migrate       — plan moving idle ~/.claude/worktrees session worktrees to the configured root (ARGS=--yes to move)"
	@echo "  validate                — full CI-parity local gate (lint, contract, JSON, skills)"
	@echo "  agent:check             — drift + feature equivalence + platform targets (agents)"
	@echo "  agent-polish-gate       — sync platform targets + assert current + agent:check (agents, pre-PR)"
	@echo "  repo-standards-gate     — agent-polish-gate + assert-contract (release PR polish exit)"
	@echo "  assert-contract         — repo-standards P1/P2/P3 exit gate (--manifests-only on release PRs)"
	@echo "  platform-targets-sync   — refresh latest_known in platform-targets.json (agents)"
	@echo "  platform-targets-assert — fail if validated_against lags latest_known (agents)"
	@echo "  platform-targets-cochange — CI: require platform-targets.json when repo skills change"
	@echo "  opencode-agents         — regenerate .opencode/agents/*.md (OpenCode 2 permissions rules) from agents/*.md"
	@echo "  opencode-agents-check   — fail if .opencode/agents/ has drifted from agents/ (or a stale .opencode/agent/ remains)"
	@echo "  mcp-server-test         — install and test the OpenAI edition's hosted MCP server (npm, network)"
	@echo "  opencode-plugin-test    — unit-test the OpenCode 2 guard plugin's pure rules (node, no network)"
	@echo "  opencode-plugin-check   — type-check the OpenCode 2 plugin against @opencode/plugin (npm, network)"
	@echo "  opencode-commands       — regenerate .opencode/commands/*.md from skills/"
	@echo "  opencode-commands-check — fail if .opencode/commands/ has drifted from skills/"
	@echo "  cursor-commands         — regenerate .cursor/commands/*.md from skills/"
	@echo "  cursor-commands-check   — fail if .cursor/commands/ has drifted from skills/"
	@echo "  check-opencode-permission-keys — fail if the agent generator emits a non-schema key"
	@echo "  lint                    — shellcheck .sh files only"
	@echo "  test-hooks              — behavior tests for hooks/ (tests/test-*.sh); SHARD=i/n runs one slice (scripts/ci/shard-suites.sh)"
	@echo "  test-repo-contract      — contract fixtures (app-gold, plugin-gold, claude-plugin-gold, marketplace-gold)"
	@echo "  plugin-validate         — claude plugin validate (requires Claude Code CLI)"
	@echo "  test-mods               — validate + test the mod (mod/) and the guard plugin (plugins/guard); requires Claude Code CLI 2.1.287+"
	@echo "  typecheck-mods          — tsc over the mod against the build's claude-code.d.ts (skips when none is laid)"
	@echo "  build-claude-dist       — write the Claude-only distribution to DIST (default build/claude-dist)"
	@echo "  check-claude-dist       — build it to a temp dir and hold it to the plugin directory's rules"
	@echo "  check-dists             — build every other host's subset and hold each to its host's rules"
	@echo "  build-dist TARGET=<t>   — write one host's subset to DIST (default build/<target>)"
	@echo "  manifests[-check]       — regenerate (or assert) the one-source manifests: root plugin.json, mcp.json, .codex-plugin, .cursor-plugin, gemini-extension.json"
	@echo "  codex-hooks[-check]     — regenerate (or assert) platforms/codex/hooks.json"
	@echo "  codex-agents[-check]    — regenerate (or assert) .codex/agents/*.toml"
	@echo "  cursor-rules[-check]    — regenerate (or assert) .cursor/rules/*.mdc"
	@echo "  check-manifest-versions — plugin manifests agree with each other"
	@echo "  check-marketplace-schema — extraKnownMarketplaces is a record, not an array"
	@echo "  check-doc-claims        — skill counts and target coverage match reality"
	@echo "  check-doc-standards     — every human-facing doc ends with the canonical footer and every Mermaid block opens with the canonical init line and no diagram is drawn with box characters (scripts/check-doc-standards.sh --fix repairs footers and init lines; --strict is what validate runs)"
	@echo "  check-branch-literals   — no hardcoded main/master in branch position"
	@echo "  check-detached-subshells — hooks background work only through run_detached"
	@echo "  check-action-pinning    — every workflow action pinned to a commit SHA"
	@echo "  check-manifest-declares — manifest keys named by a capability row exist and resolve"
	@echo "  doctor                  — environment/install health report"
	@echo "  check-version-truth     — every manifest/doc agrees with plugin-version.json"
	@echo "  check-capability-registry — core/capabilities/ registry is valid"
	@echo "  validate-roles          — canonical roles, agents, workflow schemas"
	@echo "  check-gemini-adapter    — Gemini CLI extension adapter"
	@echo "  gemini-extension        — regenerate the Gemini extension mirror"
	@echo "  gemini-hooks[-check]    — regenerate (or assert) the Gemini hooks file and deny policies from hooks/hooks.json"
	@echo "  antigravity-plugin[-check] — regenerate (or assert) the Antigravity plugin.json and mcp_config.json"
	@echo "  agents-skills[-check]   — regenerate (or assert) the .agents/skills mirror (Antigravity, Agent Skills clients)"
	@echo "  check-skills-ref        — hold every SKILL.md to the Agent Skills reference validator (npx skills-ref; skips offline)"
	@echo "  check-token-budget      — measure the plugin's always-on token cost and hold it to evals/budget.json (needs the CLI)"
	@echo "  check-token-budget-offline — the same budget, estimated from the checkout (python3 + PyYAML; no CLI)"
	@echo "  check-repo-description  — the GitHub repository description names the shipped skill and agent counts (gh + token; skips offline)"
	@echo "  test-skill-contract-strict — the skill contract with every warning promoted to a failure"
	@echo "  bootstrap-dev           — contributor toolchain setup"
	@echo "  test                    — alias for validate"

setup:
	@bash scripts/setup.sh apply

setup-plan:
	@bash scripts/setup.sh plan

# The inverse direction. `review` shows the classified change set, then asks
# about each offerable hunk; with no terminal it prints and adopts nothing.
capture:
	@bash scripts/capture-config.sh review

# `plan` never writes. `apply` shows the current-vs-desired ruleset diff and
# confirms per repository; with no terminal it degrades to a plan and writes
# nothing. Bulk scope (--all / --org) is deliberately NOT reachable from make.
# Exit 3 means "drift found", which is a report, not a broken build — only a
# real failure (exit 1) fails the target.
github-policy-plan:
	@bash scripts/github-policy.sh plan || [ $$? -eq 3 ]

github-policy:
	@bash scripts/github-policy.sh apply || [ $$? -eq 3 ]

# Offline: the policy document's own invariants. Runs with no network, no gh and
# no credential, which is why it is safe inside `make validate`.
check-github-policy:
	@echo "--- GitHub repository policy (offline) ---"
	@bash scripts/check-github-policy.sh .

# Labels: same shape as the policy targets. `apply` creates and updates and
# confirms per repository; it never deletes from make (pass --prune to the
# script yourself). Exit 3 is "drift found", a report, not a broken build.
github-labels-plan:
	@bash scripts/github-labels.sh plan || [ $$? -eq 3 ]

github-labels:
	@bash scripts/github-labels.sh apply || [ $$? -eq 3 ]

# Offline: the label set's own invariants plus the repo's label consumers
# (dependabot.yml, issue templates). No network, no gh, no credential.
check-github-labels:
	@echo "--- GitHub label set (offline) ---"
	@bash scripts/check-github-labels.sh .

install:
	@bash scripts/install.sh

update:
	@bash scripts/update.sh

uninstall:
	@bash scripts/uninstall.sh

# Dry run unless ARGS carries --yes; see scripts/worktrees-migrate.sh --help (ADR 005).
worktrees-migrate:
	@bash scripts/worktrees-migrate.sh $(ARGS) </dev/null

# SUPERPOWERS_WORKTREE_ROOT / CLAUDE_PLUGIN_OPTION_WORKTREE_ROOT are unset: the
# suites redirect HOME and expect session worktrees under it, and a root
# exported in the developer's shell would send them to the real one.
#
# SUPERPOWERS_WORKTREE_CLEANUP=0: several suites invoke a hook, and every hook
# invocation starts a DETACHED `rm -rf` pass over the session worktree roots that keeps
# running after the hook returns. It cannot reach a suite's tmpdir, but it does
# leave live ownerless `rm -rf` processes in the run, which is misleading
# evidence when a test loses a directory. test-worktree-objective.sh unsets it
# for the cases that assert on the default behaviour.
#
# SHARD=i/n runs one deterministic slice of the suites (a greedy split weighted by
# scripts/ci/suite-timings.tsv); the list comes from scripts/ci/shard-suites.sh,
# the single source of the partition, so CI's matrix and a local SHARD=2/6 run the
# same suites. Without SHARD it is the whole list, in the same order as before. The
# list is captured BEFORE the loop: piped straight into `while`, a rejected SHARD
# would read as an empty list and the target would pass having run nothing.
#
# Every suite runs with stdin from /dev/null, and the list is walked with `for`, not
# fed to `while read` on stdin (#400): a suite that read its stdin swallowed the rest
# of the list, and the loop ended green having run fewer suites than it listed (CI
# shard 1/4 skipped test-worktree-install-gate.sh after test-toolkit-gates.sh, since removed; a
# local full run skipped the seven suites after it). The closing line counts the
# suites that ran against the shard's size and fails when they differ. Suite paths never hold whitespace.
#
# The real-home witness snapshots before each suite and checks after it; it names
# every path a suite leaked and excuses only live sessions' host-version probe cache
# (scripts/real-home-witness.sh, #400).
#
# SUPERPOWERS_SHELLCHECK_DONE=1: `make lint` is the gate's one shellcheck pass;
# tests/test-static.sh skips its own identical pass under this marker (and still runs
# it standalone, which is how CI's static job invokes it).
test-hooks:
	@unset SUPERPOWERS_WORKTREE_ROOT CLAUDE_PLUGIN_OPTION_WORKTREE_ROOT; \
	shard="$(SHARD)"; [ -n "$$shard" ] || shard=1/1; \
	if [ "$$shard" = 1/1 ]; then echo "--- Hook behavior tests ---"; \
	else echo "--- Hook behavior tests (shard $$shard) ---"; fi; \
	suites="$$(bash scripts/ci/shard-suites.sh "$$shard")" || exit 1; \
	snap="$$(mktemp)" || exit 1; trap 'rm -f "$$snap"' EXIT; \
	set -f; ran=0; \
	for f in $$suites; do \
	  echo "==> $$f"; bash scripts/real-home-witness.sh snapshot > "$$snap" || exit 1; \
	  SUPERPOWERS_WORKTREE_CLEANUP=0 SUPERPOWERS_SHELLCHECK_DONE=1 bash "$$f" </dev/null || exit 1; \
	  bash scripts/real-home-witness.sh check "$$snap" || { \
	    echo "FAIL $$f wrote to the real ~/.config or ~/.local/state tamirs-superpowers (use the test root)"; exit 1; }; \
	  ran=$$((ran + 1)); \
	done; \
	total="$$(printf '%s\n' "$$suites" | grep -c . || true)"; \
	echo "--- $$ran of $$total suites ran ---"; [ "$$ran" = "$$total" ]

# The five per-platform contract suites. Each runs its always-on schema/contract
# half anywhere, and skips the vendor-CLI half with a named reason when the CLI is
# absent. Wired into `validate` because it is what CI runs: before this, run.sh was
# reachable from no Make target and no workflow -- 101 assertions that nothing ever
# executed, and three of them were red on real drift.
test-contract:
	@echo "--- Platform contract suites ---"
	@bash tests/contract/run.sh

validate: lint test-hooks test-contract test-repo-contract check-manifest-versions check-platform-equivalence \
	check-marketplace-schema check-doc-claims check-doc-standards check-version-truth check-capability-registry \
	validate-roles check-gemini-adapter gemini-extension-check check-github-policy check-github-labels check-branch-literals check-detached-subshells \
	check-action-pinning check-manifest-declares check-platform-version-pins check-claude-dist check-dists \
	manifests-check codex-hooks-check cursor-rules-check codex-agents-check opencode-plugin-test \
	gemini-hooks-check antigravity-plugin-check agents-skills-check check-skills-ref test-skill-contract-strict \
	check-token-budget-offline mcp-server-content-check
	@echo "--- Validating JSON files ---"
	@find . -name '*.json' -not -path '*/.git/*' -not -path '*/node_modules/*' | while read f; do \
	  jq empty "$$f" 2>&1 && echo "  OK  $$f" || { echo "  FAIL $$f"; exit 1; }; \
	done
	@echo "--- Validating SKILL.md frontmatter (portable + tamirs + claude tiers) ---"
	@python3 -c "import yaml" 2>/dev/null || python3 -m pip install -q -r scripts/requirements-validate.txt
	@python3 scripts/validate-skill-frontmatter.py
	@echo "--- Checking for orphan hook scripts (not referenced in any hooks manifest) ---"
	@if [ -d "$(HOOKS_DIR)" ] && [ -f "$(HOOKS_DIR)/hooks.json" ]; then \
	  manifests="$(HOOKS_DIR)/hooks.json"; \
	  for m in platforms/*/hooks.json .cursor/hooks.json; do \
	    if [ -f "$$m" ]; then manifests="$$manifests $$m"; fi; \
	  done; \
	  find $(HOOKS_DIR) -maxdepth 1 -name '*.sh' | while read f; do \
	    base=$$(basename "$$f"); \
	    grep -q -- "$$base" $$manifests || { echo "  WARN  $$f not referenced in any hooks manifest ($$manifests)"; }; \
	  done; \
	else \
	  echo "  hooks/ absent — skipping orphan hook check"; \
	fi
	@echo "All local checks passed. Run 'make plugin-validate' for full Claude Code validation."

check-agent-drift:
	@bash scripts/check-agent-drift.sh .

check-feature-equivalence:
	@bash scripts/check-feature-equivalence.sh .

check-platform-targets:
	@bash scripts/check-platform-targets.sh .

# Root pin mirrors (.claude-code-version, .codex-version, .cursor-version) against
# platform-targets.json. Wired into validate because it was NOT, and a stale
# .codex-version sailed through a green `make validate` — the script existed but
# nothing ran it.
check-platform-version-pins:
	@bash scripts/check-platform-version-pins.sh .

check-marketplace-schema:
	@bash scripts/check-marketplace-schema.sh .

check-doc-claims:
	@bash scripts/check-doc-claims.sh --self-test
	@bash scripts/check-doc-claims.sh .

# --strict (box-drawing diagrams outside ```text fences) joins this target once the
# last box diagram under docs/ is redrawn as Mermaid (#368).
check-doc-standards:
	@echo "--- Documentation standards: canonical footer + themed Mermaid (rules/dev/documentation-standards.md) ---"
	@bash scripts/check-doc-standards.sh --strict .

check-branch-literals:
	@echo "--- Hardcoded default-branch names ---"
	@bash scripts/check-branch-literals.sh . --self-test

check-detached-subshells:
	@echo "--- Hook background work outside run_detached ---"
	@bash scripts/check-detached-subshells.sh . --self-test

check-manifest-declares:
	@echo "--- Manifest-declares checker (self-test) ---"
	@bash scripts/check-manifest-declares.sh --self-test

check-action-pinning:
	@echo "--- GitHub Actions pinned to commit SHAs ---"
	@bash scripts/check-action-pinning.sh . --self-test

doctor:
	@bash scripts/doctor.sh .

check-version-truth:
	@echo "--- Version truth (plugin-version.json) ---"
	@bash scripts/check-version-truth.sh .

check-capability-registry:
	@echo "--- Capability registry ---"
	@bash scripts/check-capability-registry.sh .

validate-roles:
	@echo "--- Canonical roles / agents / workflow schemas ---"
	@bash scripts/validate-roles.sh .

check-gemini-adapter:
	@echo "--- Gemini CLI adapter ---"
	@bash scripts/check-gemini-adapter.sh .

gemini-extension:
	@bash scripts/build-gemini-extension.sh .

gemini-extension-check:
	@bash scripts/build-gemini-extension.sh . --check

gemini-hooks:
	@bash scripts/build-gemini-hooks.sh .

gemini-hooks-check:
	@bash scripts/build-gemini-hooks.sh . --check

antigravity-plugin:
	@bash scripts/build-antigravity-plugin.sh .

antigravity-plugin-check:
	@bash scripts/build-antigravity-plugin.sh . --check

agents-skills:
	@bash scripts/build-agents-skills.sh .

agents-skills-check:
	@bash scripts/build-agents-skills.sh . --check

check-skills-ref:
	@bash scripts/check-skills-ref.sh .

check-token-budget:
	@bash scripts/check-token-budget.sh .

check-token-budget-offline:
	@bash scripts/check-token-budget.sh . --offline

check-repo-description:
	@bash scripts/check-repo-description.sh .

test-skill-contract-strict:
	@bash tests/test-skill-contract.sh --strict

platform-targets-sync:
	@bash scripts/check-platform-targets.sh . --sync

platform-targets-assert:
	@bash scripts/check-platform-targets.sh . --assert-current

platform-targets-cochange:
	@bash scripts/check-platform-targets.sh . --require-co-change

opencode-agents:
	@bash scripts/build-opencode-agents.sh .

opencode-agents-check:
	@bash scripts/build-opencode-agents.sh . --check

opencode-commands:
	@bash scripts/build-opencode-commands.sh .

opencode-commands-check:
	@bash scripts/build-opencode-commands.sh . --check

cursor-commands:
	@bash scripts/build-cursor-commands.sh .

cursor-commands-check:
	@bash scripts/build-cursor-commands.sh . --check

check-opencode-permission-keys:
	@bash scripts/check-opencode-permission-keys.sh .

opencode-plugin-test:
	@node --test platforms/opencode/plugin/rules.test.mjs

# The OpenAI edition's hosted MCP server (platforms/codex/mcp-server). Its playbook and CSS are
# generated from this repository into lib/content.json; the check holds them in step.
mcp-server-content:
	@node platforms/codex/mcp-server/scripts/build-content.mjs

mcp-server-content-check:
	@node platforms/codex/mcp-server/scripts/build-content.mjs --check

mcp-server-test:
	@cd platforms/codex/mcp-server && npm ci --no-audit --no-fund && npm test

opencode-plugin-check:
	@cd platforms/opencode/plugin && npm install --no-audit --no-fund --no-package-lock && npm run check

agent\:check: check-agent-drift check-feature-equivalence check-platform-targets opencode-agents-check opencode-commands-check cursor-commands-check cursor-rules-check codex-agents-check codex-hooks-check manifests-check check-opencode-permission-keys opencode-plugin-test gemini-hooks-check antigravity-plugin-check agents-skills-check

agent-polish-gate: platform-targets-sync platform-targets-assert agent\:check

assert-contract:
	@PROFILE=$$(bash $(CONTRACT_DIR)/scripts/detect-contract-profile.sh .); \
	bash $(CONTRACT_DIR)/scripts/assert-contract.sh . "$$PROFILE" --manifests-only

repo-standards-gate: agent-polish-gate assert-contract

check-platform-equivalence: check-feature-equivalence check-platform-targets

# Lint EVERY tracked shell script, at any depth. The previous recipe used
# `find ... -maxdepth 1` over three directories, which silently excluded all 47
# skills/<domain>/<skill>/scripts/*.sh, every fixture script, .cursor/hooks/, and
# hooks/lib/ — including worktree-common.sh, which CLAUDE.md requires be
# shellchecked. See docs/engineering/refactor/file-inventory.md section 2.1.
lint:
	@echo "--- shellcheck (all tracked *.sh, any depth) ---"
	@if command -v shellcheck >/dev/null 2>&1; then \
	  n=0; \
	  for f in $$(git ls-files --cached --others --exclude-standard '*.sh' 2>/dev/null || find . -name '*.sh' -not -path './.git/*'); do \
	    shellcheck -S warning --exclude SC2034 "$$f" || exit 1; \
	    n=$$((n+1)); \
	  done; \
	  echo "  shellcheck passed ($$n files)"; \
	else \
	  echo "  shellcheck not installed — skipping (brew install shellcheck)"; \
	fi

test-repo-contract:
	@echo "--- Repo contract (scaffold-gold / app-gold) ---"
	@CONTRACT_OFFLINE=1 bash $(CONTRACT_DIR)/scripts/assert-contract.sh \
	  $(CONTRACT_DIR)/fixtures/scaffold-gold app-gold
	@echo "--- Repo contract (scaffold-plugin-gold / plugin-gold) ---"
	@cd $(CONTRACT_DIR)/fixtures/scaffold-plugin-gold && npm run build
	@CONTRACT_OFFLINE=1 bash $(CONTRACT_DIR)/scripts/assert-contract.sh \
	  $(CONTRACT_DIR)/fixtures/scaffold-plugin-gold plugin-gold
	@echo "--- Feature equivalence (scaffold-claude-plugin-gold) ---"
	@$(MAKE) -C $(CONTRACT_DIR)/fixtures/scaffold-claude-plugin-gold agent\:check
	@echo "--- Repo contract (scaffold-marketplace-gold / marketplace-gold) ---"
	@bash $(CONTRACT_DIR)/fixtures/scaffold-marketplace-gold/scripts/validate-marketplace.sh \
	  $(CONTRACT_DIR)/fixtures/scaffold-marketplace-gold
	@CONTRACT_OFFLINE=1 bash $(CONTRACT_DIR)/scripts/assert-contract.sh \
	  $(CONTRACT_DIR)/fixtures/scaffold-marketplace-gold marketplace-gold

check-manifest-versions:
	@echo "--- Manifest/tag version alignment ---"
	@git fetch --tags --quiet 2>/dev/null || true
	@bash $(CONTRACT_DIR)/scripts/check-manifest-version-alignment.sh . --manifests-only

plugin-validate:
	@echo "--- claude plugin validate (primary validator) ---"
	@if command -v claude >/dev/null 2>&1; then \
	  claude plugin validate . && echo "  marketplace manifest validate passed" \
	    && claude plugin validate .claude-plugin/plugin.json && echo "  plugin manifest + hooks module validate passed"; \
	else \
	  echo "  claude CLI not found — install from claude.ai/code"; \
	  exit 1; \
	fi

# The mod (mod/register.tsx). `claude plugin validate .` reads only the MARKETPLACE
# manifest and never the hooks module, so the plugin-manifest form is what validates the
# mod; `claude plugin test` runs mod/*.test.tsx against the engine itself. Both need
# the Claude Code CLI (2.1.287+), which `make validate` deliberately does not require.
# `claude plugin test <dir>` runs every *.test.tsx under <dir> against the ONE mod that
# dir's hooks/hooks.json names, so from the repo root it would also pick up the guard
# plugin's tests and run them against the wrong mod. The core mod is therefore tested
# from a scratch copy of the tree without plugins/, and the guard plugin from its own
# folder. (The Claude distribution has no plugins/ either, so check-claude-dist's run
# of the same command needs no such copy.)
test-mods:
	@echo "--- mod: claude plugin validate .claude-plugin/plugin.json + claude plugin test (tree without plugins/) ; guard: plugins/guard ---"
	@if command -v claude >/dev/null 2>&1; then \
	  tmp="$$(mktemp -d)"; trap 'rm -rf "$$tmp"' EXIT; \
	  tar --exclude=./plugins --exclude=./.git --exclude=./node_modules -cf - . | tar -C "$$tmp" -xf - \
	    && claude plugin validate .claude-plugin/plugin.json && (cd "$$tmp" && claude plugin test .) \
	    && claude plugin validate plugins/guard/.claude-plugin/plugin.json && claude plugin test plugins/guard \
	    && echo "  mod + guard validate + tests passed"; \
	else \
	  echo "  claude CLI not found — install from claude.ai/code"; \
	  exit 1; \
	fi

typecheck-mods:
	@bash scripts/typecheck-mods.sh .

# The Claude-only distribution: the subset of this tree Anthropic's plugin directory
# tracks (tag `claude`, moved by release.yml). Built from master, never edited.
# docs/engineering/build-and-release/directory-distribution.md has the design.
DIST ?= build/claude-dist
build-claude-dist:
	@bash scripts/build-claude-dist.sh "$(DIST)" --force

check-claude-dist:
	@echo "--- Claude-only distribution: build + directory rules ---"
	@tmp="$$(mktemp -d)"; trap 'rm -rf "$$tmp"' EXIT; \
	  bash scripts/build-claude-dist.sh "$$tmp" --quiet && bash scripts/check-claude-dist.sh "$$tmp"

# Every other host's subset, built by the same generator and held to its own rules
# (docs/engineering/build-and-release/distributions.md). release.yml attaches these to
# the GitHub Release as tarballs.
check-dists:
	@echo "--- Per-host distributions: build + host rules ---"
	@tmp="$$(mktemp -d)"; trap 'rm -rf "$$tmp"' EXIT; \
	  for t in claude-full codex codex-directory cursor cursor-marketplace gemini antigravity opencode agent-plugins; do \
	    bash scripts/build-dist.sh "$$tmp/$$t" --target "$$t" --quiet && bash scripts/check-dist.sh "$$tmp/$$t" --target "$$t" || exit 1; \
	  done

build-dist:
	@[ -n "$(TARGET)" ] || { echo "usage: make build-dist TARGET=<claude-full|codex|codex-directory|cursor|cursor-marketplace|gemini|antigravity|opencode|agent-plugins|claude> [DIST=build/<target>]"; exit 2; }
	@bash scripts/build-dist.sh "$${DIST:-build/$(TARGET)}" --target "$(TARGET)" --force

# The one-source manifests and the generated per-host adapters
# (docs/engineering/build-and-release/manifests.md, docs/engineering/architecture/generated-adapters.md).
manifests:
	@bash scripts/build-manifests.sh .

manifests-check:
	@bash scripts/build-manifests.sh . --check

codex-hooks:
	@bash scripts/build-codex-hooks.sh .

codex-hooks-check:
	@bash scripts/build-codex-hooks.sh . --check

codex-agents:
	@bash scripts/build-codex-agents.sh .

codex-agents-check:
	@bash scripts/build-codex-agents.sh . --check

cursor-rules:
	@bash scripts/build-cursor-rules.sh .

cursor-rules-check:
	@bash scripts/build-cursor-rules.sh . --check

test: validate
