---
name: field-notebook-ui
description: Design a warm technical notebook interface or explainer with a stone-paper palette, annotated margins, and a clear visual hierarchy.
user-invocable: true
disable-model-invocation: false
---

# Field Notebook UI

Use the details supplied in the current request. Return a visual specification in the conversation, with a layout, interaction states, and a color and type reference. If the person explicitly requests HTML, provide a self-contained static document as text in the answer with no active scripts. Do not open files, invoke tools, or execute the proposed work.

## Design palette

| Purpose | Color |
| --- | --- |
| Stone-paper background | #ECE9DF |
| Panel | #E5E1D5 |
| Inset surface | #DDD9CC |
| Primary text | #172423 |
| Secondary text | #3D4F4E |
| Captions | #6E7D7C |
| Divider | #C8C3B4 |
| Hairline border | #B8B2A2 |
| Success and structure | #0F6E56 |
| Error | #B94A2C |
| Warning | #C17D11 |
| Model and concept | #5B3F8C |
| Information | #1B5FA8 |

Use only two or three semantic accents in a view. Use translucent accent fills over the paper, never solid saturated panels. Use a faint graph-paper rhythm if it improves orientation. No gradients or shadows.

## Typography and components

- Display: Space Grotesk or a local geometric sans-serif, semibold headings.
- Body: Inter or a local system sans-serif, 13 to 14 pixels.
- Technical labels: JetBrains Mono or a local monospace, 11 to 12 pixels.
- Header: uppercase domain eyebrow, sentence-case title, short muted subtitle.
- Tabs: wrapping horizontal pills with 8-pixel gaps and clearly distinguished active state.
- Cards: fine border, compact padding, a meaningful accent strip, and a clear heading.
- Air-gap annotation: one important insight in a dashed green outline per view.
- For a two-column view, reserve 200 to 260 pixels for navigation and the remainder for detail. Use a single readable column on narrow screens.
- Specify visible focus, keyboard navigation, reduced motion, empty states, and contrast.

## Deliverable

Describe a composition matched to the user's content: header, sections, components, interactions, and responsive behavior. Include the exact palette, typography, and accessibility checklist. Distinguish design intent from tested behavior. No external fonts, assets, or executable examples are part of this edition.
