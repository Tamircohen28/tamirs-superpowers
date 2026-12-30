// Vercel function: the MCP endpoint, served at /mcp (see vercel.json).
// Answers both protocol eras from the one buildServer() factory: 2026-07-28
// clients (self-contained requests, server/discover) and 2025-era clients
// (initialize). Nothing is kept between requests in either era.
import { NodeStreamableHTTPServerTransport, toNodeHandler, toWebRequest } from '@modelcontextprotocol/node';
import { createMcpHandler, isLegacyRequest } from '@modelcontextprotocol/server';
import { buildServer } from '../lib/server.js';

const report = (err) => console.error('mcp request failed', err);

// maxSubscriptions 0: the tools and the widget only change with a deploy, so there is
// nothing to notify about, and an open subscriptions/listen stream would hold a function.
const modern = toNodeHandler(createMcpHandler(buildServer, { legacy: 'reject', maxSubscriptions: 0, onerror: report }), { onerror: report });

// Kept apart from the SDK's own 2025-era fallback, which answers over SSE: existing
// clients of this endpoint have always been answered with plain JSON.
async function legacy(req, res) {
  const server = buildServer();
  const transport = new NodeStreamableHTTPServerTransport({ sessionIdGenerator: undefined, enableJsonResponse: true });
  res.on('close', () => {
    transport.close();
    server.close();
  });
  await server.connect(transport);
  await transport.handleRequest(req, res, req.body);
}

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    res.setHeader('Allow', 'POST');
    res.status(405).json({ jsonrpc: '2.0', error: { code: -32000, message: 'Method not allowed: this server is stateless, use POST.' }, id: null });
    return;
  }
  try {
    const body = req.body;
    if (await isLegacyRequest(await toWebRequest(req, body), body)) await legacy(req, res);
    else await modern(req, res, body);
  } catch (err) {
    report(err);
    if (!res.headersSent) res.status(500).json({ jsonrpc: '2.0', error: { code: -32603, message: 'Internal error' }, id: null });
  }
}
