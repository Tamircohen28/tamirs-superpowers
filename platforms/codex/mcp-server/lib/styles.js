import content from './content.js';

// Prose styles for Markdown output, written against the dark-terminal tokens.
export const PROSE_CSS = `
body { margin: 0; background: var(--bg); color: var(--text, #E8E8EC); font-family: 'Syne', system-ui, -apple-system, 'Segoe UI', sans-serif; }
.doc { max-width: 880px; margin: 0 auto; padding: 32px 24px 48px; line-height: 1.6; }
.doc header { border-bottom: 1px solid var(--border); padding-bottom: 16px; margin-bottom: 24px; display: block; }
.doc header h1 { margin: 0; font-size: 28px; font-weight: 800; }
.doc .subtitle { font-family: 'IBM Plex Mono', ui-monospace, monospace; color: var(--muted); font-size: 13px; margin-top: 8px; }
.doc h1, .doc h2, .doc h3 { font-weight: 700; line-height: 1.25; }
.doc h2 { font-size: 20px; margin-top: 32px; border-left: 3px solid var(--brand-a, #7C6CF0); padding-left: 10px; }
.doc h3 { font-size: 16px; margin-top: 24px; }
.doc a { color: var(--brand-a, #7C6CF0); }
.doc code { font-family: 'IBM Plex Mono', ui-monospace, monospace; font-size: 0.9em; background: var(--surface2); padding: 1px 5px; border-radius: 4px; }
.doc pre { background: var(--surface); border: 1px solid var(--border); border-radius: 6px; padding: 14px; overflow-x: auto; }
.doc pre code { background: none; padding: 0; }
.doc blockquote { margin: 16px 0; padding: 8px 16px; border-left: 3px solid var(--border); color: var(--muted); }
.doc table { border-collapse: collapse; width: 100%; margin: 16px 0; }
.doc th, .doc td { border: 1px solid var(--border); padding: 8px 10px; text-align: left; vertical-align: top; }
.doc th { background: var(--surface); }
.doc hr { border: 0; border-top: 1px solid var(--border); margin: 24px 0; }
`;

export const DOC_CSS = `${content.terminalCss}\n${PROSE_CSS}`;
