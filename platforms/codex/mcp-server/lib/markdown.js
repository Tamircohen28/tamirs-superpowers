// Markdown to HTML for render_terminal_doc. The input comes from the model, so
// it is untrusted: raw HTML is escaped, links keep only http(s), mailto and
// in-page anchors, and images become plain links so nothing is fetched.
import { Marked } from 'marked';

export function escapeHtml(s) {
  return String(s)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function safeHref(href) {
  const h = String(href || '').trim();
  return /^(https?:\/\/|mailto:|#)/i.test(h) ? h : null;
}

const marked = new Marked({ gfm: true, breaks: false });
marked.use({
  renderer: {
    html(token) {
      return escapeHtml(token.text);
    },
    link(token) {
      const text = this.parser.parseInline(token.tokens);
      const href = safeHref(token.href);
      if (!href) return text;
      return `<a href="${escapeHtml(href)}" target="_blank" rel="noopener noreferrer">${text}</a>`;
    },
    image(token) {
      const href = safeHref(token.href);
      const alt = escapeHtml(token.text || 'image');
      return href ? `<a href="${escapeHtml(href)}" target="_blank" rel="noopener noreferrer">[${alt}]</a>` : `[${alt}]`;
    },
  },
});

export function renderMarkdown(md) {
  return marked.parse(String(md), { async: false });
}
