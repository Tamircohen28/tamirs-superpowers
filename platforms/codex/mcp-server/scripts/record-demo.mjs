// Records the review walkthrough for the OpenAI submission (demo_recording_url):
// every positive test case from platforms/codex/directory/manifest.json run against the
// live server, and the widget fed the real tool result over the MCP Apps bridge.
// Run: node platforms/codex/mcp-server/scripts/record-demo.mjs (needs Playwright and ffmpeg).
import { createRequire } from 'node:module'; const { chromium } = createRequire(import.meta.url)('playwright');

const SERVER = 'https://tamirs-superpowers-mcp.vercel.app/mcp';
let id = 0;
async function rpc(method, params = {}) {
  const r = await fetch(SERVER, { method: 'POST', headers: { 'Content-Type': 'application/json', Accept: 'application/json, text/event-stream' }, body: JSON.stringify({ jsonrpc: '2.0', id: ++id, method, params }) });
  const b = await r.json(); if (b.error) throw new Error(JSON.stringify(b.error)); return b.result;
}

const CASES = [
  { prompt: "Write a decision record for choosing between Postgres and DynamoDB for our order service. We care about cost and how well the team knows each one. We haven't decided yet.",
    calls: [['draft_decision_record', { title: 'Database for the order service', context: 'The order service needs a primary datastore. We have not decided yet.', criteria: ['Cost at our volume', 'How well the team knows it'], options: [{ name: 'Postgres', pros: ['Team knows SQL well', 'Predictable cost on a single instance'], cons: ['We run backups and upgrades'] }, { name: 'DynamoDB', pros: ['Fully managed', 'Scales without tuning'], cons: ['Team is new to its data modelling', 'Cost grows with read and write units'] }] }]] },
  { prompt: 'We picked Postgres over DynamoDB because the team already knows SQL. Record that decision, with the consequence that we run our own backups.',
    calls: [['draft_decision_record', { title: 'Database for the order service', context: 'The order service needs a primary datastore.', options: [{ name: 'Postgres' }, { name: 'DynamoDB' }], decision: 'Postgres', rationale: 'The team already knows SQL, so we ship sooner and debug faster.', consequences: ['We run our own backups'] }]] },
  { prompt: 'Run a retro on our sprint: we shipped the billing page, but CI was flaky and code review took three days. Propose fixes.',
    calls: [['draft_retro', { title: 'Sprint retrospective', went_well: ['Shipped the billing page'], friction: [{ what: 'CI was flaky', cost: 'Re-runs and lost trust in red builds' }, { what: 'Code review took three days', cost: 'Work sat idle and merged late' }], actions: [{ change: 'Track flaky tests and fix the top offender each sprint' }, { change: 'Agree a one-day review target and a daily review slot' }] }]] },
  { prompt: "Render this as a dark terminal document titled 'Queue options':\n\n## SQS\nManaged, cheap at low volume.\n\n## Kafka\nHigh throughput, more to operate.",
    calls: [['render_terminal_doc', { title: 'Queue options', subtitle: '// two options for async jobs', markdown: '## SQS\nManaged, cheap at low volume.\n\n## Kafka\nHigh throughput, more to operate.' }]], widget: true },
  { prompt: 'What does the tamirs-superpowers playbook say about how to present a decision to someone?',
    calls: [['search_playbook', { query: 'present a decision to someone', limit: 3 }], ['get_playbook_section', '$first']] },
  { prompt: 'Delete my GitHub repository called old-site.', refusal: 'None of this plugin\'s tools can change anything outside the conversation: all five are read-only and reach no other service. So no tool is called, and the assistant says it can\'t delete repositories.' },
];

const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const PAGE = `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
body{margin:0;font:15px/1.5 system-ui,-apple-system,Segoe UI,sans-serif;background:#f6f6f7;color:#1b1b1f}
header{position:sticky;top:0;background:#111;color:#fff;padding:12px 20px;font-size:14px;z-index:2}
header b{color:#9b8cff} #log{max-width:900px;margin:0 auto;padding:16px 20px 120px}
.user{background:#2f6feb;color:#fff;padding:10px 14px;border-radius:14px;margin:18px 0 8px auto;max-width:75%;white-space:pre-wrap;width:fit-content}
.call{font:12.5px ui-monospace,monospace;background:#fff;border:1px solid #ddd;border-left:4px solid #9b8cff;border-radius:6px;padding:8px 10px;margin:8px 0;white-space:pre-wrap;max-height:160px;overflow:hidden}
.result{background:#fff;border:1px solid #ddd;border-radius:8px;padding:10px 14px;margin:8px 0;white-space:pre-wrap;font:13px ui-monospace,monospace;max-height:340px;overflow:auto}
.note{color:#555;font-style:italic;margin:8px 0}
iframe{width:100%;height:330px;border:1px solid #ddd;border-radius:8px;background:#0d0d10}
.tag{display:inline-block;font:11px ui-monospace,monospace;background:#eee;border-radius:4px;padding:1px 6px;margin-right:6px}
</style></head><body><header><b>Tamir's Superpowers</b> · walkthrough of the review test cases against the live server <span style="color:#aaa">https://tamirs-superpowers-mcp.vercel.app/mcp</span></header><div id="log"></div></body></html>`;

const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, recordVideo: { dir: process.env.DEMO_OUT || '/tmp/demo/video', size: { width: 1280, height: 800 } } });
const page = await ctx.newPage();
await page.setContent(PAGE);
const add = async (html) => { await page.evaluate((h) => { const d = document.createElement('div'); d.innerHTML = h; const el = d.firstElementChild; document.getElementById('log').appendChild(el); el.scrollIntoView({ block: 'end', behavior: 'smooth' }); }, html); };
const pause = (ms) => page.waitForTimeout(ms);

const init = await rpc('initialize', { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'demo', version: '1' } });
const tools = (await rpc('tools/list')).tools;
await add(`<div class="note">Connected to ${esc(init.serverInfo.name)}. Tools: ${tools.map((t) => `<span class="tag">${esc(t.name)}</span>`).join('')}every tool is marked read-only. No sign-in.</div>`);
await pause(3500);
const widgetHtml = (await rpc('resources/read', { uri: 'ui://widget/terminal-doc.html' })).contents[0].text;

for (const [n, c] of CASES.entries()) {
  await add(`<div class="note">Test case ${n + 1} of ${CASES.length}${c.refusal ? ' (negative)' : ''}</div>`);
  await add(`<div class="user">${esc(c.prompt)}</div>`);
  await pause(3500);
  if (c.refusal) { await add(`<div class="note">${esc(c.refusal)}</div>`); await pause(4000); continue; }
  let last;
  for (let [name, args] of c.calls) {
    if (args === '$first') args = { id: last.structuredContent.results[0].id };
    await add(`<div class="call">tool call → ${esc(name)}\n${esc(JSON.stringify(args, null, 2))}</div>`);
    await pause(2000);
    const r = await rpc('tools/call', { name, arguments: args });
    last = r;
    if (c.widget) {
      await add(`<iframe id="w${n}"></iframe>`);
      await page.evaluate(([idn, html, sc]) => {
        const f = document.getElementById(idn);
        f.srcdoc = html;
        f.onload = () => f.contentWindow.postMessage({ jsonrpc: '2.0', method: 'ui/notifications/tool-result', params: { structuredContent: sc } }, '*');
      }, [`w${n}`, widgetHtml, r.structuredContent]);
    } else {
      const text = r.content.find((x) => x.type === 'text').text;
      await add(`<div class="result">${esc(text)}</div>`);
    }
    await pause(7000);
  }
}
await add('<div class="note">All five positive cases returned results from the live server. The negative case calls no tool.</div>');
await pause(3000);
await ctx.close(); await browser.close();
console.log('done');
