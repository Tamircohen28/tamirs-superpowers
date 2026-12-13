#!/usr/bin/env node
// Local run of the same handlers, for tests and for ChatGPT developer mode
// through a tunnel: PORT=3000 node scripts/serve.mjs
import { createServer } from 'node:http';
import mcp from '../api/mcp.js';
import challenge from '../api/challenge.js';
import index from '../api/index.js';

function adapt(res) {
  res.status = (code) => { res.statusCode = code; return res; };
  res.json = (obj) => { if (!res.getHeader('Content-Type')) res.setHeader('Content-Type', 'application/json'); res.end(JSON.stringify(obj)); return res; };
  res.send = (body) => { res.end(body); return res; };
  return res;
}

async function readJson(req) {
  const chunks = [];
  for await (const c of req) chunks.push(c);
  const raw = Buffer.concat(chunks).toString('utf8');
  return raw ? JSON.parse(raw) : undefined;
}

export function start(port = Number(process.env.PORT) || 3000) {
  const server = createServer(async (req, res) => {
    adapt(res);
    const path = new URL(req.url, 'http://localhost').pathname;
    try {
      if (path === '/mcp') {
        if (req.method === 'POST') req.body = await readJson(req);
        return await mcp(req, res);
      }
      if (path === '/.well-known/openai-apps-challenge') return challenge(req, res);
      if (path === '/') return index(req, res);
      res.status(404).send('Not found');
    } catch (err) {
      if (!res.headersSent) res.status(400).json({ jsonrpc: '2.0', error: { code: -32700, message: 'Parse error' }, id: null });
    }
  });
  return new Promise((resolve) => server.listen(port, () => resolve(server)));
}

if (import.meta.url === `file://${process.argv[1]}`) {
  start().then((s) => console.log(`listening on http://localhost:${s.address().port}/mcp`));
}
