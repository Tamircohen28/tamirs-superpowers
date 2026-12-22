---
name: retro
description: Turn a difficult session into a short, evidence-backed retrospective and a written improvement proposal.
argument-hint: "[optional focus]"
user-invocable: true
disable-model-invocation: true
model: sonnet
---

# Session retrospective

Use evidence already present in the conversation. If the evidence is incomplete,
say what is missing or ask the user to supply it. Do not invent an incident.

1. Identify up to three concrete examples of rework, avoidable delay, or unmet
   expectations. Separate a recurring pattern from a one-off incident.
2. For each, state what happened, the likely cause, and the smallest improvement
   that would help. Mark a cause as uncertain if it is not established.
3. Return a table with **Evidence**, **Likely cause**, **Proposed improvement**,
   and **How to tell whether it helped**. Put the highest-impact change first.

The table is the complete deliverable. Do not apply its proposals, modify files,
invoke tools, or start additional work.
