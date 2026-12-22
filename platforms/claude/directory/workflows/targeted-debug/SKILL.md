---
name: targeted-debug
description: Diagnose a failing test or application error from the evidence the user supplies.
user-invocable: true
disable-model-invocation: true
---

# Targeted debug

Use only material the person supplied for this request. Provide the result in the conversation. Do not invoke tools or perform the proposed work.

1. Identify the first meaningful failure, not the last symptom. Quote the shortest fragment that supports it.
2. Rank up to three ordinary software causes. Say what supports each one and what evidence would rule it out. Keep observations separate from hypotheses.
3. Name one small, reversible verification step for the person to perform and say what result would distinguish the top causes. If a key detail is absent, ask for that one detail rather than guessing.

Return Observation, Likely cause, Alternatives, and Next verification. Do not claim the failure was reproduced.
