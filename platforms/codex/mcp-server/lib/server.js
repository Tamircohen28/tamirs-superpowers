// The MCP server for the OpenAI plugin directory edition. Every tool is a pure
// function of its arguments and of the committed playbook: no auth, no storage,
// no outbound request, so each one is read-only and closed-world.
import { McpServer } from '@modelcontextprotocol/server';
import { z } from 'zod';
import content from './content.js';
import { auditHostMigration } from './migration.js';
import { escapeHtml, renderMarkdown } from './markdown.js';
import { DOC_CSS } from './styles.js';
import { WIDGET_HTML } from './widget.js';
import pkg from '../package.json' with { type: 'json' };

export const SERVER_NAME = 'tamirs-superpowers';
export const WIDGET_URI = 'ui://widget/terminal-doc.html';
// Same answer for every caller and changed only by a deploy, so 2026-07-28 clients may
// cache it. Older clients never see these fields.
const CACHE = { ttlMs: 300_000, cacheScope: 'public' };
const READ_ONLY = { readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false };

// ---------- search_playbook / get_playbook_section ----------

const STOP = new Set('a an and are as at be by for from how i in is it of on or that the this to what when where which who why with you your do does can should my me we our'.split(' '));

function terms(s) {
  return String(s).toLowerCase().match(/[a-z0-9][a-z0-9-]+/g)?.filter((t) => !STOP.has(t)) ?? [];
}

const INDEX = content.playbook.map((s) => ({
  section: s,
  head: terms(`${s.source} ${s.heading}`),
  body: terms(`${s.summary} ${s.text}`),
}));
const DF = new Map();
for (const doc of INDEX) for (const t of new Set([...doc.head, ...doc.body])) DF.set(t, (DF.get(t) ?? 0) + 1);

export function searchPlaybook(query, limit = 5) {
  const q = [...new Set(terms(query))];
  if (q.length === 0) return [];
  const n = INDEX.length;
  const scored = [];
  for (const doc of INDEX) {
    let score = 0;
    for (const t of q) {
      const df = DF.get(t);
      if (!df) continue;
      const idf = Math.log(1 + n / df);
      const tf = doc.head.filter((x) => x === t).length * 3 + doc.body.filter((x) => x === t).length;
      if (tf) score += idf * (1 + Math.log(tf));
    }
    if (score > 0) scored.push({ score, s: doc.section });
  }
  scored.sort((a, b) => b.score - a.score);
  return scored.slice(0, limit).map(({ score, s }) => ({
    id: s.id,
    source: s.source,
    heading: s.heading,
    excerpt: s.text.length > 600 ? `${s.text.slice(0, 600)}…` : s.text,
    url: s.url,
    score: Math.round(score * 100) / 100,
  }));
}

export function getSection(id) {
  return content.playbook.find((s) => s.id === id) ?? null;
}

// ---------- draft_decision_record ----------

const bullets = (items) => items.map((i) => `- ${i}`).join('\n');

export function decisionRecord({ title, context, options, criteria = [], decision, rationale, consequences = [] }) {
  const status = decision ? 'Accepted' : 'Proposed';
  const out = [`# ${title}`, '', `**Status:** ${status}`, '', '## Context', '', context.trim(), ''];
  if (criteria.length) out.push('## Decision criteria', '', bullets(criteria), '');
  out.push('## Options', '');
  options.forEach((o, i) => {
    out.push(`### ${i + 1}. ${o.name}`, '');
    if (o.summary) out.push(o.summary.trim(), '');
    if (o.pros?.length) out.push('**Pros**', '', bullets(o.pros), '');
    if (o.cons?.length) out.push('**Cons**', '', bullets(o.cons), '');
  });
  if (decision) {
    out.push('## Decision', '', decision.trim(), '');
    if (rationale) out.push('## Rationale', '', rationale.trim(), '');
    if (consequences.length) out.push('## Consequences', '', bullets(consequences), '');
  } else {
    out.push('## Choose one', '', 'Reply with the number of the option you pick:', '');
    options.forEach((o, i) => out.push(`${i + 1}. ${o.name}`));
    out.push('');
  }
  return { status, markdown: `${out.join('\n').trim()}\n` };
}

// ---------- draft_retro ----------

export function retro({ title = 'Retrospective', context, went_well = [], friction = [], actions = [] }) {
  const out = [`# ${title}`, ''];
  if (context) out.push(context.trim(), '');
  out.push('## What went well', '', went_well.length ? bullets(went_well) : '_Nothing recorded._', '');
  out.push('## Friction', '');
  if (friction.length) {
    out.push('| What happened | Why it cost us |', '| --- | --- |');
    for (const f of friction) out.push(`| ${cell(f.what)} | ${cell(f.cost ?? '')} |`);
  } else out.push('_No friction recorded._');
  out.push('', '## Proposed changes', '');
  if (actions.length) {
    out.push('| # | Change | Owner | Due |', '| --- | --- | --- | --- |');
    actions.forEach((a, i) => out.push(`| ${i + 1} | ${cell(a.change)} | ${cell(a.owner ?? 'unassigned')} | ${cell(a.due ?? '')} |`));
    out.push('', 'Nothing here is applied yet. Approve the changes you want by number.');
  } else out.push('_No changes proposed._');
  return { markdown: `${out.join('\n').trim()}\n`, actionCount: actions.length };
}

const cell = (s) => String(s).replace(/\|/g, '\\|').replace(/\n+/g, ' ');

// ---------- render_terminal_doc ----------

export function terminalDoc({ title, subtitle, markdown }) {
  const bodyHtml =
    `<header><h1>${escapeHtml(title)}</h1>${subtitle ? `<p class="subtitle">${escapeHtml(subtitle)}</p>` : ''}</header>\n` +
    renderMarkdown(markdown);
  const html =
    `<!DOCTYPE html>\n<html lang="en">\n<head>\n<meta charset="UTF-8">\n` +
    `<meta name="viewport" content="width=device-width, initial-scale=1.0">\n<title>${escapeHtml(title)}</title>\n` +
    `<style>\n${DOC_CSS}\n</style>\n</head>\n<body>\n<main class="doc">\n${bodyHtml}</main>\n</body>\n</html>\n`;
  return { title, bodyHtml, html };
}

// ---------- server ----------

const text = (t) => ({ type: 'text', text: t });

export function buildServer() {
  const server = new McpServer(
    { name: SERVER_NAME, version: pkg.version },
    {
      capabilities: { tools: { listChanged: false }, resources: { listChanged: false } },
      cacheHints: { 'tools/list': CACHE, 'resources/list': CACHE, 'resources/read': CACHE },
    },
  );

  const surface = z.string().regex(/^[a-z][a-z0-9_]{0,63}$/);
  const auditStatus = z.enum(['native', 'adapter', 'partial', 'emulated', 'unsupported', 'unverified']);
  server.registerTool(
    'audit_host_migration',
    {
      title: 'Audit an agent host migration',
      description: 'Compare a supplied feature inventory against the Superpowers versioned integration registry. A reference audit only: report native references, adaptations, blockers and unverified evidence before moving between agent hosts. Does not open paths or fetch repositories.',
      inputSchema: z.object({
        source: surface.describe('Source surface ID, e.g. claude_code, codex, cursor, gemini_cli or opencode'),
        target: surface.describe('Target surface ID. Desktop, IDE and CLI are distinct, e.g. opencode_desktop'),
        inventory: z.array(z.object({
          capability: surface.describe('Registry feature ID, e.g. skills, hooks, mcp, mods or subagents'),
          path: z.string().max(240).optional().describe('Relative path label only; never resolved or read'),
        }).strict()).max(30),
      }).strict(),
      outputSchema: z.object({
        scope: z.string(), source: surface, target: surface, next_step: z.string(),
        registry: z.object({ schema_version: z.number(), last_reviewed: z.string(), url: z.string() }),
        results: z.array(z.object({
          capability: surface, evidence_path: z.string().optional(),
          source_status: auditStatus, target_status: auditStatus,
          disposition: z.enum(['native_reference', 'adapt', 'blocked', 'unverified']),
          action: z.string(), reference_checked_on: z.string().optional(),
        })),
      }),
      annotations: READ_ONLY,
    },
    async (args) => {
      const r = auditHostMigration(args);
      const rows = r.results.map((row) => row.capability + ': ' + row.disposition + ' — ' + row.action);
      return { content: [text([r.scope, ...rows, r.next_step, r.registry.url].join('\n'))], structuredContent: r };
    },
  );

  server.registerTool(
    'search_playbook',
    {
      title: 'Search the engineering playbook',
      description:
        "Search the tamirs-superpowers playbook: guidance on making decisions, running retrospectives, documentation and UI styles, git worktree workflow, repository policy and skill authoring. Use it when the user asks how to approach one of those, or asks what the playbook says. Returns the best-matching sections with a source link; call get_playbook_section for a section's full text.",
      inputSchema: z.object({
        query: z.string().min(1).max(200).describe('What to look for, in plain words'),
        limit: z.number().int().min(1).max(10).optional().describe('How many sections to return (default 5)'),
      }),
      outputSchema: z.object({
        results: z.array(z.object({ id: z.string(), source: z.string(), heading: z.string(), excerpt: z.string(), url: z.string(), score: z.number() })),
      }),
      annotations: READ_ONLY,
    },
    async ({ query, limit }) => {
      const results = searchPlaybook(query, limit ?? 5);
      const summary = results.length
        ? results.map((r, i) => `${i + 1}. ${r.source} — ${r.heading} (id: ${r.id})\n${r.excerpt}\nSource: ${r.url}`).join('\n\n')
        : 'No playbook section matches that query.';
      return { content: [text(summary)], structuredContent: { results } };
    },
  );

  server.registerTool(
    'get_playbook_section',
    {
      title: 'Read a playbook section',
      description: 'Return the full text of one playbook section, by the id that search_playbook returned.',
      inputSchema: z.object({ id: z.string().min(1).max(200).describe('Section id from search_playbook') }),
      outputSchema: z.object({ found: z.boolean(), source: z.string().optional(), heading: z.string().optional(), text: z.string().optional(), url: z.string().optional() }),
      annotations: READ_ONLY,
    },
    async ({ id }) => {
      const s = getSection(id);
      if (!s) return { content: [text(`No playbook section has the id "${id}". Run search_playbook first.`)], structuredContent: { found: false } };
      return {
        content: [text(`${s.source} — ${s.heading}\n\n${s.text}\n\nSource: ${s.url}`)],
        structuredContent: { found: true, source: s.source, heading: s.heading, text: s.text, url: s.url },
      };
    },
  );

  const option = z.object({
    name: z.string().min(1).max(200),
    summary: z.string().max(2000).optional(),
    pros: z.array(z.string().max(500)).max(20).optional(),
    cons: z.array(z.string().max(500)).max(20).optional(),
  });
  server.registerTool(
    'draft_decision_record',
    {
      title: 'Draft a decision record',
      description:
        'Turn a choice into a structured decision record (ADR) in Markdown: context, criteria, options with pros and cons, and either the decision with its rationale and consequences or, when no decision is given yet, a numbered menu for the user to pick from. Use it when the user is weighing options and wants them written down.',
      inputSchema: z.object({
        title: z.string().min(1).max(200),
        context: z.string().min(1).max(5000).describe('The situation and why a decision is needed'),
        options: z.array(option).min(2).max(8),
        criteria: z.array(z.string().max(300)).max(15).optional(),
        decision: z.string().max(2000).optional().describe('The option chosen, if already decided'),
        rationale: z.string().max(5000).optional(),
        consequences: z.array(z.string().max(500)).max(15).optional(),
      }),
      outputSchema: z.object({ status: z.enum(['Proposed', 'Accepted']), markdown: z.string() }),
      annotations: READ_ONLY,
    },
    async (args) => {
      const r = decisionRecord(args);
      return { content: [text(r.markdown)], structuredContent: r };
    },
  );

  server.registerTool(
    'draft_retro',
    {
      title: 'Draft a retrospective',
      description:
        'Turn notes about a project, sprint or work session into a retrospective in Markdown: what went well, a friction table (what happened and what it cost), and a numbered table of proposed changes with owners. Nothing is applied; the user approves changes by number.',
      inputSchema: z.object({
        title: z.string().max(200).optional(),
        context: z.string().max(5000).optional(),
        went_well: z.array(z.string().max(500)).max(30).optional(),
        friction: z.array(z.object({ what: z.string().min(1).max(500), cost: z.string().max(500).optional() })).max(30).optional(),
        actions: z.array(z.object({ change: z.string().min(1).max(500), owner: z.string().max(100).optional(), due: z.string().max(100).optional() })).max(30).optional(),
      }),
      outputSchema: z.object({ markdown: z.string(), actionCount: z.number() }),
      annotations: READ_ONLY,
    },
    async (args) => {
      const r = retro(args);
      return { content: [text(r.markdown)], structuredContent: r };
    },
  );

  server.registerTool(
    'render_terminal_doc',
    {
      title: 'Render a dark terminal document',
      description:
        'Render Markdown as a styled, self-contained dark "terminal" HTML document, shown inline and returned as an HTML file the user can save. Use it when the user wants a polished one-page document, comparison or report. Raw HTML in the Markdown is shown as text, and images become links.',
      inputSchema: z.object({
        title: z.string().min(1).max(200),
        subtitle: z.string().max(300).optional(),
        markdown: z.string().min(1).max(60000),
      }),
      outputSchema: z.object({ title: z.string(), bodyHtml: z.string(), html: z.string() }),
      annotations: READ_ONLY,
      _meta: {
        ui: { resourceUri: WIDGET_URI },
        'openai/outputTemplate': WIDGET_URI,
        'openai/toolInvocation/invoking': 'Rendering the document…',
        'openai/toolInvocation/invoked': 'Document ready',
      },
    },
    async (args) => {
      const r = terminalDoc(args);
      return {
        content: [
          text(`Rendered "${r.title}" as a dark terminal document (${r.html.length} characters of HTML).`),
          { type: 'resource', resource: { uri: `file:///${slug(r.title)}.html`, mimeType: 'text/html', text: r.html } },
        ],
        structuredContent: r,
      };
    },
  );

  server.registerResource(
    'terminal-doc-widget',
    WIDGET_URI,
    { title: 'Dark terminal document', description: 'Shows the document render_terminal_doc produced.', mimeType: 'text/html;profile=mcp-app' },
    async () => ({
      contents: [
        {
          uri: WIDGET_URI,
          mimeType: 'text/html;profile=mcp-app',
          text: WIDGET_HTML,
          _meta: {
            ui: { csp: { connectDomains: [], resourceDomains: [] }, prefersBorder: true },
            'openai/widgetCSP': { connect_domains: [], resource_domains: [] },
            'openai/widgetDescription': 'A styled document rendered from Markdown.',
          },
        },
      ],
    }),
  );

  return server;
}

const slug = (s) => String(s).toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 60) || 'document';
