---
name: decision
description: Explain a pending decision from the details provided and present a grounded numbered menu of choices.
user-invocable: true
disable-model-invocation: false
---
# Decision

Use only the material provided directly in the current request. Ask for the relevant issue text or decision details if they are not supplied. Do not look up an issue, open files, or invoke tools.

Summarize the decision in one to three plain-language sentences. Present two to four mutually exclusive numbered choices with what each would mean. Include a way to suggest another option. If evidence supports no meaningful choice, ask for the one missing fact. Avoid inventing tradeoffs. Capture the user's choice without taking the resulting action.
