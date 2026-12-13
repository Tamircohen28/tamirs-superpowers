# Privacy

This edition of tamirs-superpowers has two parts: four skills, which are instructions the
model reads, and one hosted tool server at `https://tamirs-superpowers-mcp.vercel.app/mcp`.
It has no telemetry, no analytics and no accounts.

## Categories of personal data collected

- **Tool arguments.** When ChatGPT or Codex calls one of the tools, the call carries the text
  the tool works on: for example the options of a decision, notes for a retrospective, or
  Markdown to render. That text may contain personal data if you put it there.
- **Request metadata.** Like any web service, the hosting provider (Vercel) sees the time,
  path, status, IP address and user agent of each request.

The server receives no sign-in, no account identifier, no conversation history and no files
beyond what a single tool call carries.

## Purposes of use

Tool arguments are used only to compute that call's result, which is sent straight back.
Request metadata is used only to run and debug the service.

## Recipients

Nobody receives tool arguments: the server sends them nowhere and makes no outbound request.
Request metadata is processed by Vercel, the hosting provider, under its own privacy policy
(<https://vercel.com/legal/privacy-policy>). Nothing is sold or shared for advertising.

## Retention

- **Tool arguments and results:** not stored. They exist in memory for the duration of the
  request and are discarded when the response is sent. The server writes no database, file
  or cache, and does not log arguments.
- **Request metadata:** kept in Vercel's runtime logs for at most one hour (the retention
  period of the hosting plan), then deleted automatically. If the project moves to a paid
  hosting plan the period becomes at most one day, and this page will say so.
- **Skills:** collect nothing, so they retain nothing.

Whatever ChatGPT or Codex itself keeps (your conversations) is governed by OpenAI's policies,
not by this plugin.

## Controls

There is nothing to opt out of and nothing to delete, because nothing is kept beyond the log
window above. Removing the plugin stops all calls to the server.

## Where to ask

Open an issue at <https://github.com/Tamircohen28/tamirs-superpowers/issues>, or see
[`SECURITY.md`](SECURITY.md) for a private channel.
