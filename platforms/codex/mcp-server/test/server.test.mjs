import { test, before, after } from 'node:test';
import assert from 'node:assert/strict';
import { start } from '../scripts/serve.mjs';
import { searchPlaybook, terminalDoc } from '../lib/server.js';

let srv;
let url;
before(async () => {
  srv = await start(0);
  url = `http://localhost:${srv.address().port}`;
});
after(() => srv.close());

let id = 0;
async function rpc(method, params = {}) {
  const r = await fetch(`${url}/mcp`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json, text/event-stream', 'MCP-Protocol-Version': '2025-06-18' },
    body: JSON.stringify({ jsonrpc: '2.0', id: ++id, method, params }),
  });
  assert.equal(r.status, 200, `HTTP ${r.status}: ${await r.clone().text()}`);
  const body = await r.json();
  assert.ok(!body.error, JSON.stringify(body.error));
  return body.result;
}
const call = (name, args) => rpc('tools/call', { name, arguments: args });

test('initialize advertises tools and resources', async () => {
  const r = await rpc('initialize', { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'test', version: '0' } });
  assert.equal(r.serverInfo.name, 'tamirs-superpowers');
  assert.ok(r.capabilities.tools);
  assert.ok(r.capabilities.resources);
});

test('every tool is read-only, non-destructive and closed-world', async () => {
  const { tools } = await rpc('tools/list');
  assert.deepEqual(tools.map((t) => t.name).sort(), ['audit_host_migration', 'draft_decision_record', 'draft_retro', 'get_playbook_section', 'render_terminal_doc', 'search_playbook']);
  for (const t of tools) {
    assert.equal(t.annotations.readOnlyHint, true, t.name);
    assert.equal(t.annotations.destructiveHint, false, t.name);
    assert.equal(t.annotations.openWorldHint, false, t.name);
    assert.ok(t.description.length > 40, t.name);
  }
});

test('search_playbook finds the decision guidance and the section reads back', async () => {
  const r = await call('search_playbook', { query: 'present options for a decision', limit: 3 });
  assert.ok(r.structuredContent.results.length > 0);
  assert.equal(r.structuredContent.results[0].source, 'decision');
  const s = await call('get_playbook_section', { id: r.structuredContent.results[0].id });
  assert.equal(s.structuredContent.found, true);
  assert.match(s.structuredContent.url, /^https:\/\/github\.com\//);
});

test('search_playbook with no match returns an empty list', async () => {
  assert.deepEqual(searchPlaybook('zzqx unobtainium'), []);
});

test('get_playbook_section with an unknown id says so', async () => {
  const r = await call('get_playbook_section', { id: 'nope#nope' });
  assert.equal(r.structuredContent.found, false);
});

test('draft_decision_record: proposed menu without a decision, accepted with one', async () => {
  const base = { title: 'Pick a queue', context: 'We need async jobs.', options: [{ name: 'SQS', pros: ['managed'] }, { name: 'Kafka', cons: ['ops load'] }] };
  const p = await call('draft_decision_record', base);
  assert.equal(p.structuredContent.status, 'Proposed');
  assert.match(p.structuredContent.markdown, /## Choose one[\s\S]*1\. SQS[\s\S]*2\. Kafka/);
  const a = await call('draft_decision_record', { ...base, decision: 'SQS', rationale: 'Least ops.', consequences: ['AWS lock-in'] });
  assert.equal(a.structuredContent.status, 'Accepted');
  assert.match(a.structuredContent.markdown, /## Decision\n\nSQS/);
});

test('draft_decision_record rejects a single option', async () => {
  const r = await call('draft_decision_record', { title: 't', context: 'c', options: [{ name: 'only' }] });
  assert.equal(r.isError, true);
});

test('draft_retro builds the friction and changes tables', async () => {
  const r = await call('draft_retro', { went_well: ['shipped'], friction: [{ what: 'CI | flaky', cost: '2h' }], actions: [{ change: 'quarantine flaky job', owner: 'Dana' }] });
  assert.match(r.structuredContent.markdown, /CI \\\| flaky/);
  assert.match(r.structuredContent.markdown, /\| 1 \| quarantine flaky job \| Dana \|/);
  assert.equal(r.structuredContent.actionCount, 1);
});

test('render_terminal_doc escapes raw HTML, drops unsafe links, and links its widget', async () => {
  const { tools } = await rpc('tools/list');
  const t = tools.find((x) => x.name === 'render_terminal_doc');
  assert.equal(t._meta.ui.resourceUri, 'ui://widget/terminal-doc.html');
  const r = await call('render_terminal_doc', { title: 'A <b>doc</b>', markdown: '## Hi\n<script>alert(1)</script>\n[x](javascript:alert(1)) ![p](https://e.com/p.png)' });
  const { html, bodyHtml } = r.structuredContent;
  assert.doesNotMatch(bodyHtml, /<script/);
  assert.doesNotMatch(bodyHtml, /javascript:/);
  assert.doesNotMatch(bodyHtml, /<img/);
  assert.match(bodyHtml, /A &lt;b&gt;doc&lt;\/b&gt;/);
  assert.match(html, /^<!DOCTYPE html>/);
  assert.doesNotMatch(html, /@import|https:\/\/fonts\./);
  assert.ok(r.content.some((c) => c.type === 'resource' && c.resource.mimeType === 'text/html'));
});

test('the widget resource fetches nothing', async () => {
  const { resources } = await rpc('resources/list');
  assert.equal(resources[0].uri, 'ui://widget/terminal-doc.html');
  const { contents } = await rpc('resources/read', { uri: 'ui://widget/terminal-doc.html' });
  assert.equal(contents[0].mimeType, 'text/html;profile=mcp-app');
  assert.doesNotMatch(contents[0].text, /https?:\/\/(?!github\.com)/);
  assert.deepEqual(contents[0]._meta.ui.csp, { connectDomains: [], resourceDomains: [] });
});

test('GET /mcp is refused (stateless server)', async () => {
  const r = await fetch(`${url}/mcp`);
  assert.equal(r.status, 405);
});

test('domain challenge is 404 until the token is set, then plain text', async () => {
  delete process.env.OPENAI_APPS_CHALLENGE;
  assert.equal((await fetch(`${url}/.well-known/openai-apps-challenge`)).status, 404);
  process.env.OPENAI_APPS_CHALLENGE = 'tok123';
  const r = await fetch(`${url}/.well-known/openai-apps-challenge`);
  assert.equal(await r.text(), 'tok123');
  delete process.env.OPENAI_APPS_CHALLENGE;
});

test('pure renderer keeps tables and code', () => {
  const { bodyHtml } = terminalDoc({ title: 't', markdown: '| a | b |\n|---|---|\n| 1 | 2 |\n\n```js\nx<1\n```' });
  assert.match(bodyHtml, /<table>/);
  assert.match(bodyHtml, /x&lt;1/);
});


test('MCP migration audit distinguishes blocked, unverified and emulated results', async () => {
  const inventory = [{ capability: 'mods', path: 'mod/register.tsx' }, { capability: 'example_adapter' }, { capability: 'worktree_isolation' }];
  const r = await call('audit_host_migration', { source: 'claude_code', target: 'codex', inventory });
  assert.deepEqual(r.structuredContent.results.map((x) => x.disposition), ['blocked', 'unverified', 'adapt']);
  assert.equal(r.structuredContent.results[2].target_status, 'emulated');
  assert.match(r.structuredContent.results[2].action, /worktree add\/remove/);
  assert.equal(r.structuredContent.results[0].evidence_path, 'mod/register.tsx');
  const invalid = await call('audit_host_migration', { source: 'claude_code', target: 'codex',
    inventory: [{ capability: 'hooks', path: 'https://example.com/repo' }] });
  assert.equal(invalid.isError, true);
});

// ---------- protocol revision 2026-07-28 ----------

const MODERN = '2026-07-28';
async function modern(method, params = {}, { version = MODERN, headers = {} } = {}) {
  const name = params.name ?? params.uri;
  const r = await fetch(`${url}/mcp`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json', Accept: 'application/json, text/event-stream',
      'MCP-Protocol-Version': version, 'Mcp-Method': method, ...(name ? { 'Mcp-Name': name } : {}), ...headers,
    },
    body: JSON.stringify({ jsonrpc: '2.0', id: ++id, method, params: { ...params, _meta: {
      'io.modelcontextprotocol/protocolVersion': version,
      'io.modelcontextprotocol/clientCapabilities': {},
      'io.modelcontextprotocol/clientInfo': { name: 'test', version: '0' },
    } } }),
  });
  assert.equal(r.headers.get('mcp-session-id'), null);
  return { status: r.status, type: r.headers.get('content-type'), body: await r.json() };
}

test('2026-07-28: server/discover works with no initialize', async () => {
  const { status, body } = await modern('server/discover');
  assert.equal(status, 200, JSON.stringify(body));
  assert.ok(body.result.supportedVersions.includes(MODERN));
  assert.equal(body.result.resultType, 'complete');
  assert.equal(body.result.capabilities.tools.listChanged, false);
});

test('2026-07-28: tools/list is cacheable and lists what older clients see', async () => {
  const { body } = await modern('tools/list');
  assert.equal(body.result.resultType, 'complete');
  assert.equal(body.result.ttlMs, 300_000);
  assert.equal(body.result.cacheScope, 'public');
  const old = await rpc('tools/list');
  assert.deepEqual(body.result.tools, old.tools);
  assert.equal(old.ttlMs, undefined);
});

test('2026-07-28: a tool call and the widget read are plain JSON', async () => {
  const c = await modern('tools/call', { name: 'draft_retro', arguments: { went_well: ['shipped'] } });
  assert.equal(c.status, 200, JSON.stringify(c.body));
  assert.match(c.type, /^application\/json/);
  assert.equal(c.body.result.structuredContent.actionCount, 0);
  const w = await modern('resources/read', { uri: 'ui://widget/terminal-doc.html' });
  assert.equal(w.body.result.contents[0].mimeType, 'text/html;profile=mcp-app');
});

test('2026-07-28: an unknown revision and a header that contradicts the body are refused', async () => {
  const v = await modern('tools/list', {}, { version: '2099-01-01' });
  assert.equal(v.body.error.code, -32022);
  assert.ok(v.body.error.data.supported.includes(MODERN));
  const h = await modern('tools/list', {}, { headers: { 'Mcp-Method': 'tools/call' } });
  assert.equal(h.status, 400);
  assert.equal(h.body.error.code, -32020);
});

test('2026-07-28: subscriptions/listen is refused instead of holding a function open', async () => {
  const { body } = await modern('subscriptions/listen', { notifications: { toolsListChanged: true } });
  assert.ok(body.error, JSON.stringify(body));
});
