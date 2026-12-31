# Tamirs Superpowers

Ten skills and nine agents for planning, building, debugging, review and handoffs. The skills answer from text you share. The agents work in your project: six only read it, and three can change it.

## What it can do

**The ten skills** answer in the conversation from what you paste. They do not ask Claude to change files, run commands or send anything.

**Six agents only read.** Architecture Reviewer, Debugging Specialist, Orchestrator, Performance Reviewer, Security Reviewer and Spec Reviewer open and search files in your project and report back. They cannot edit files or run commands.

**Three agents can change things.** Implementer, Test Engineer and Integrator get every tool your session has, including web access and any connected MCP tools, under your permission settings. With those tools they edit, create and delete files, run commands such as tests and linters, make git commits and merge local branches. Their instructions tell them not to open a pull request or push to a protected branch. Those are instructions, not a barrier: they can push, or send or change anything else, as far as your session's tools and permissions allow.

No instruction in this plugin asks them to buy anything or send a message. The cost is your own session's model usage, and nothing is sent to the publisher.

## Skills in use

Each example below is a skill working from pasted text.

### Map a change to code and tests

> Add CSV export for filtered results. Here are the export handler, filter helper, and current test cases.

**Implementation Plan** identifies which pieces need to change, which are already covered, and the first acceptance check to add. It labels anything it cannot verify from your excerpts.

### Trace a failing test

> The second page repeats the last row from page one. Here are the assertion, cursor logic, and returned IDs.

**Targeted Debug** traces the mismatch through the evidence and gives one check that separates the most likely causes.

### Recover a stalled objective

> The integration task is waiting on the export work. Here are the task statuses and the last handoff.

**Diagnose Objective** calls out the first supported blocker and tells you where to resume without repeating work that is already complete.

### Review a change

> Here’s the pagination diff. Could it skip rows when two results have the same timestamp?

**Review Diff** ranks supported findings and explains what would reproduce each one.

## What’s included

- **Build and ship:** Implementation Plan, Targeted Debug, Diagnose Objective, Review Diff, Release Readiness, and Work Handoff.
- **Decide and reflect:** Decision turns a tradeoff into a short choice menu. Retro turns a difficult session into a written improvement proposal.
- **Present findings:** Field Notebook UI and Dark Terminal Doc provide visual specifications in two styles; Evidence separates observations from assumptions.
- **Agents, read-only:** Architecture Reviewer, Debugging Specialist, Orchestrator, Performance Reviewer, Security Reviewer and Spec Reviewer.
- **Agents that edit, run commands and commit:** Implementer, Test Engineer and Integrator.

The included privacy policy and license explain the scope.

Publisher: Tamir Cohen. For product concerns, open an issue in the Tamircohen28 tamirs-superpowers GitHub project. For security concerns, use its private GitHub Security Advisory channel rather than a public issue.
