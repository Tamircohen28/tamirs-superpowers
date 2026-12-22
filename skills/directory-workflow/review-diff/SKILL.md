---
name: review-diff
description: Review a supplied diff for correctness, regressions, and missing tests.
user-invocable: true
disable-model-invocation: true
---

# Review diff

Use only material the person supplied for this request. Provide the result in the conversation. Do not invoke tools or perform the proposed work.

1. State what behavior the change appears to affect. Compare it against the requirements the person provides.
2. Report concrete findings in severity order. For each, name the affected location if supplied, describe the condition that triggers the problem and the user-visible effect, then suggest a fix or test.
3. Omit style preferences unless they hide a correctness issue. If no issue is supported, say so and identify the most important unverified behavior.

Return Findings and Remaining checks. Do not infer surrounding code that was not supplied or say that tests passed without evidence.
