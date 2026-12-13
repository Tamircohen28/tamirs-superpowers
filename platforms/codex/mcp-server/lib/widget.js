// The UI component for render_terminal_doc. It fetches nothing: it draws the
// structuredContent the host hands it, over the MCP Apps bridge or, in older
// ChatGPT clients, window.openai.toolOutput.
import { DOC_CSS } from './styles.js';

const SCRIPT = `
(function () {
  var root = document.getElementById('root');
  var save = document.getElementById('save');
  var current = null;
  function render(sc) {
    if (!sc || typeof sc.bodyHtml !== 'string') return;
    current = sc;
    root.innerHTML = sc.bodyHtml; // built server-side with raw HTML escaped
    save.hidden = typeof sc.html !== 'string';
  }
  save.addEventListener('click', function () {
    if (!current) return;
    var a = document.createElement('a');
    a.href = URL.createObjectURL(new Blob([current.html], { type: 'text/html' }));
    a.download = (current.title || 'document').replace(/[^A-Za-z0-9]+/g, '-') + '.html';
    document.body.appendChild(a); a.click(); a.remove();
  });
  // MCP Apps bridge
  var nextId = 1;
  function send(msg) { window.parent.postMessage(Object.assign({ jsonrpc: '2.0' }, msg), '*'); }
  var initId = nextId++;
  window.addEventListener('message', function (e) {
    if (e.source !== window.parent) return;
    var m = e.data || {};
    if (m.id === initId && (m.result || m.error)) { send({ method: 'ui/notifications/initialized', params: {} }); return; }
    if (m.method === 'ui/notifications/tool-result') render(m.params && m.params.structuredContent);
  });
  send({ id: initId, method: 'ui/initialize', params: { protocolVersion: '2026-01-26', appInfo: { name: 'terminal-doc', version: '1.0.0' }, appCapabilities: {} } });
  // ChatGPT compatibility
  if (window.openai && window.openai.toolOutput) render(window.openai.toolOutput);
  window.addEventListener('openai:set_globals', function (e) {
    var g = e.detail && e.detail.globals;
    if (g && g.toolOutput) render(g.toolOutput);
  });
})();
`;

export const WIDGET_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
${DOC_CSS}
#save { position: fixed; top: 12px; right: 12px; font: 12px 'IBM Plex Mono', ui-monospace, monospace; background: var(--surface2); color: var(--text, #E8E8EC); border: 1px solid var(--border); border-radius: 4px; padding: 4px 10px; cursor: pointer; }
</style>
</head>
<body>
<button id="save" type="button" hidden>save .html</button>
<main class="doc" id="root"><p class="subtitle">Waiting for the document…</p></main>
<script>${SCRIPT}</script>
</body>
</html>
`;
