---
name: release-readiness
description: Assess whether a change is ready to ship from the supplied checks, review notes, and rollout plan.
user-invocable: true
disable-model-invocation: true
---

# Release readiness

Use only material the person supplied for this request. Provide the result in the conversation. Do not invoke tools or perform the proposed work.

1. Organize the supplied evidence into validation, review, rollout, and recovery. Mark each item Confirmed, Failed, or Unknown, and keep the exact evidence attached to each claim.
2. Lead with Ready, Not ready, or Insufficient evidence. Treat failures or missing required signoff as blockers, not as routine follow-ups.
3. Group the remaining actions by what must happen before release and what can be watched afterward. Call out the evidence that would change the decision.

Return Recommendation, Evidence, and Next checkpoint. Do not claim deployment or signoff occurred unless shown.
