// OpenAI domain verification: serves the token at
// /.well-known/openai-apps-challenge (see vercel.json). The token is set as the
// OPENAI_APPS_CHALLENGE environment variable in the Vercel project.
export default function handler(req, res) {
  const token = (process.env.OPENAI_APPS_CHALLENGE || '').trim();
  if (!token) {
    res.status(404).send('Not found');
    return;
  }
  res.setHeader('Content-Type', 'text/plain; charset=utf-8');
  res.setHeader('Cache-Control', 'no-store');
  res.status(200).send(token);
}
