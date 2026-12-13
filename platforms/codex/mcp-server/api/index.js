// A plain landing response for anyone who opens the server's address.
export default function handler(req, res) {
  res.setHeader('Content-Type', 'text/plain; charset=utf-8');
  res.status(200).send(
    'tamirs-superpowers MCP server. Connect an MCP client to /mcp.\n' +
      'Source: https://github.com/Tamircohen28/tamirs-superpowers/tree/master/platforms/codex/mcp-server\n',
  );
}
