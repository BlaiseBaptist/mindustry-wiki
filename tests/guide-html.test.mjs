import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { Marked } from 'marked';
import { guideHtml, safeUrl, sanitizeHtml } from '../gen/guide-html.mjs';

const md = new Marked(guideHtml);

test('raw HTML in guides keeps links and images and drops everything else', () => {
  const out = sanitizeHtml('<img src="images/a.png" width="200" onerror="alert(1)"> <a href="https://x.dev" onclick="x()">x</a>'
    + '<script>alert(1)</script><iframe src="https://evil"></iframe><meta http-equiv="refresh" content="0;url=https://evil">'
    + '<form action="https://evil"><base href="https://evil/"><div style="position:fixed">spoof</div><!-- c --><name>');
  assert.equal(out, '<img src="images/a.png" width="200"> <a href="https://x.dev" rel="noopener noreferrer">x</a>'
    + '&lt;meta http-equiv=&quot;refresh&quot; content=&quot;0;url=https://evil&quot;&gt;'
    + '&lt;form action=&quot;https://evil&quot;&gt;&lt;base href=&quot;https://evil/&quot;&gt;'
    + '&lt;div style=&quot;position:fixed&quot;&gt;spoof&lt;/div&gt;&lt;name&gt;');
});

test('unsafe URL schemes become #', () => {
  for (const u of ['javascript:alert(1)', ' JaVaScRiPt:alert(1)', 'jav&#97;script:alert(1)', 'java\tscript:x', 'data:text/html,x', 'vbscript:x'])
    assert.equal(safeUrl(u), '#', u);
  for (const u of ['https://a.b/c', 'http://a', '/guides/x/', '../images/a.png', 'images/a.png', '#top', 'mailto:a@b.c', 'page?x=1'])
    assert.equal(safeUrl(u), u, u);
  const html = md.parse('[x](javascript:alert(1)) ![i](data:image/svg+xml,<svg>) [ok](https://github.com)');
  assert.ok(!/javascript:|data:/.test(html), html);
  assert.match(html, /href="https:\/\/github.com"/);
});

test('every official guide keeps its images and links', () => {
  const root = new URL('../vendor/wiki/docs', import.meta.url).pathname;
  let files;
  try { statSync(root); } catch { return; } // vendor/wiki is fetched by build.sh
  const walk = d => readdirSync(d).flatMap(f => { const p = join(d, f); return statSync(p).isDirectory() ? walk(p) : p.endsWith('.md') ? [p] : []; });
  files = walk(root);
  assert.ok(files.length > 10);
  for (const f of files) {
    const src = readFileSync(f, 'utf8');
    const plain = new Marked().parse(src), safe = md.parse(src);
    const count = (h, re) => (h.match(re) ?? []).length;
    assert.equal(count(safe, /<img\b/g), count(plain, /<img\b/g), f);
    assert.equal(count(safe, /<a\b/g), count(plain, /<a\b/g), f);
    assert.ok(!/<(script|iframe|meta|form|base|object|embed)\b/i.test(safe), f);
  }
});
