# Security Policy

## Scope

This edition contains Markdown instruction files, JSON metadata and the declaration of one
hosted tool server (`https://tamirs-superpowers-mcp.vercel.app/mcp`, source in
`platforms/codex/mcp-server`). Every tool is read-only: the server needs no credentials,
stores no data and makes no outbound request.

**In scope for reports:**
- A way to make the server store, leak or send data, or reach another host
- Output of `render_terminal_doc` that runs script or loads remote content
- Instructions that would lead the model to run a dangerous command without asking you

**Out of scope:**
- Vulnerabilities in ChatGPT, Codex or the hosting provider (report to their vendors)

## Reporting a vulnerability

Please **do not** open a public GitHub issue for security vulnerabilities. Open a private
[GitHub Security Advisory](https://github.com/Tamircohen28/tamirs-superpowers/security/advisories/new)
instead, with a description, steps to reproduce, the potential impact and any suggested fix.

I aim to acknowledge reports within 48 hours and resolve confirmed issues within 14 days.
