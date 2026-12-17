// The guides come from the MindustryGame/wiki repo, pulled on every nightly build and published on a
// public site. Markdown can carry raw HTML, so we keep only the tags the guides use (images and links)
// with plain attributes, and only safe URL schemes. Anything else shows up as text.
const SAFE_URL = /^(https?:|mailto:|#|\/|\.{0,2}\/|[^:/?#]*([/?#]|$))/i;
const ALLOWED = {
  a: ['href', 'title', 'name', 'id'],
  img: ['src', 'alt', 'title', 'width', 'height'],
  br: [],
};
const escText = s => s.replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const escAttr = s => s.replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
// Decode just enough entities that "jav&#97;script:" can't slip past the scheme check.
const decode = s => s
  .replace(/&#x([0-9a-f]+);?/gi, (m, h) => String.fromCodePoint(parseInt(h, 16)))
  .replace(/&#(\d+);?/g, (m, d) => String.fromCodePoint(+d))
  .replace(/&colon;/gi, ':').replace(/&tab;|&newline;/gi, '');

export function safeUrl(u) {
  const v = decode(String(u ?? '')).replace(/[\u0000-\u0020\u007f]/g, '');
  return SAFE_URL.test(v) ? String(u).trim() : '#';
}

function tag(m, close, name, rest) {
  const allowed = ALLOWED[name.toLowerCase()];
  if (!allowed) return escText(m);
  if (close) return name.toLowerCase() === 'br' ? '' : `</${name.toLowerCase()}>`;
  const attrs = [];
  for (const [, k, , dq, sq, bare] of rest.matchAll(/([a-zA-Z_:][\w:.-]*)\s*(=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+)))?/g)) {
    const key = k.toLowerCase();
    if (!allowed.includes(key)) continue;
    let v = dq ?? sq ?? bare ?? '';
    if (key === 'href' || key === 'src') v = safeUrl(v);
    attrs.push(` ${key}="${escAttr(v)}"`);
  }
  if (name.toLowerCase() === 'a' && attrs.some(a => a.startsWith(' href="http'))) attrs.push(' rel="noopener noreferrer"');
  return `<${name.toLowerCase()}${attrs.join('')}>`;
}

export function sanitizeHtml(html) {
  return String(html)
    .replace(/<!--[\s\S]*?(-->|$)/g, '')
    .replace(/<(script|style|iframe|object|embed|noscript|template|textarea|title|xmp)\b[\s\S]*?(<\/\1\s*>|$)/gi, '')
    .replace(/<(\/?)([a-zA-Z][\w-]*)((?:[^>"']|"[^"]*"|'[^']*')*)>/g, tag)
    .replace(/<(?![a-z/])/gi, '&lt;');
}

// marked extension: sanitize raw HTML blocks/inline HTML and neutralize unsafe link/image URLs.
export const guideHtml = {
  walkTokens(t) {
    if (t.type === 'link' || t.type === 'image') t.href = safeUrl(t.href);
  },
  renderer: {
    html(t) { return sanitizeHtml(t.text); },
  },
};
