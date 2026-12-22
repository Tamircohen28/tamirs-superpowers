---
name: work-handoff
description: Turn a project update into a handoff another engineer can act on.
user-invocable: true
disable-model-invocation: true
---

# Work handoff

Use only material the person supplied for this request. Provide the result in the conversation. Do not invoke tools or perform the proposed work.

1. State the current objective and the last verified result. Separate completed work from in-progress and blocked work.
2. Preserve the decisions that change what the next engineer should do, the evidence for those decisions, and how to tell the remaining work is done.
3. Name the first action, why it comes first, and any prerequisite. Keep suggested ownership separate from a confirmed assignment.

Return Objective, Verified progress, Decisions, Open risks, and First action. Leave unknowns explicit instead of inventing owners, paths, or dates.
