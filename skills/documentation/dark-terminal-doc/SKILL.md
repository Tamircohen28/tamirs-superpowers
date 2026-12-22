---
name: dark-terminal-doc
description: Design a dark technical reference, comparison, feature breakdown, or release note with terminal-inspired typography and semantic status colors.
user-invocable: true
disable-model-invocation: false
---

# Dark Terminal Doc

Use the information provided in the current request. Return a document design and its structured content in the conversation. If the person explicitly requests HTML, provide a self-contained static document as text in the answer with no active scripts. Do not read files, invoke tools, or perform the work described.

## Palette and type

| Purpose | Color |
| --- | --- |
| Page | #0D0D10 |
| Card and table header | #141418 |
| Elevated section | #1C1C22 |
| Border | #2A2A32 |
| Text | #E8E8EE |
| Muted text | #6B6B7A |
| Supported | #4CAF7D |
| Unsupported | #E05A5A |
| Partial | #D4A843 |
| Warm brand accent | #D97757 |
| Cool brand accent | #6E7FD9 |
| Warm body accent | #EBA98C |
| Cool body accent | #A8B4F0 |

Use Syne or a local system sans-serif for body and headings. Use IBM Plex Mono or a local monospace for technical labels. Use 14-pixel body text, 13-pixel table text, and 11 to 12-pixel labels. All components fit a maximum width of 1200 pixels. Use a four-pixel spacing rhythm and 16-pixel rounded table borders. Avoid external assets, gradients, shadows, and solid status fills.

## Choose a structure

- Comparison: feature, subject A, subject B, and evidence notes. Add three summary cards for A wins, B wins, and ties, but only when the evidence supports those outcomes.
- Reference: item, meaning, and explanation.
- Changelog: change, impact, and description.
- Feature breakdown: feature, status, and notes.

Use uppercase section labels with two-pixel letter spacing. Use pastel brand colors in body text, muted text for context, and translucent status badges after their explanatory text. Status is always identifiable by a written label as well as color.

## Deliverable

Provide the title, subtitle, ordered sections, completed table content, and summary when applicable. Include a compact design reference and note unsupported facts. Keep the visual hierarchy and contrast consistent. This edition provides the specification or requested document text, not a rendered or verified file.
