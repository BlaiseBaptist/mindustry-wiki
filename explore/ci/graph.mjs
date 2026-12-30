// What the main laws rest on, from the imports.
//
//   node explore/ci/graph.mjs            what each main law's file needs; writes needs.svg and unneeded.md
//   node explore/ci/graph.mjs --root DIR for another checkout (gather.mjs makes one of all branches),
//                                        --suffix=-all for needs-all.svg and unneeded-all.md
//
// The main laws are in main-laws.json: file, laws, what they say. A file is needed
// if one of those files imports it, directly or not. The proof that the others
// aren't is the list of who imports them, which unneeded.md gives.
import { existsSync, readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { basename, dirname, join, relative, resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { Reader } from '../../tests/helpers/proofs.mjs';

const here = import.meta.dirname;
const { values: opt } = parseArgs({ options: { root: { type: 'string', default: join(here, '../..') }, out: { type: 'string', default: here }, suffix: { type: 'string', default: '' } } });
const root = resolve(opt.root);
const bends = (dir, deep) => (existsSync(join(root, dir)) ? readdirSync(join(root, dir), { recursive: deep }) : [])
  .filter(f => f.endsWith('.bend') && !f.includes('node_modules')).map(f => join(dir, f)).sort();
const files = [...bends('.'), ...bends('model'), ...bends('tests', true), ...bends('explore', true)];
const reader = new Reader();
const importsOf = new Map(files.map(f => [f, reader.file(join(root, f)).paths.map(p => relative(root, resolve(dirname(join(root, f)), p)))]));
const users = new Map(files.map(f => [f, []]));
for (const [f, list] of importsOf) for (const p of list) users.get(p)?.push(f);
const closure = start => {
  const seen = new Set(), todo = [...start];
  while (todo.length) {
    const f = todo.pop();
    if (seen.has(f)) continue;
    seen.add(f);
    todo.push(...(importsOf.get(f) || []));
  }
  return seen;
};

const { groups } = JSON.parse(readFileSync(join(here, 'main-laws.json'), 'utf8'));
const mains = groups.flatMap(g => g.files.map(m => ({ ...m, group: g.name }))).filter(m => {
  if (importsOf.has(m.file)) return true;
  console.log(`not here: ${m.file}`);
  return false;
});
for (const m of mains) {
  const text = readFileSync(join(root, m.file), 'utf8');
  for (const l of m.laws) if (!new RegExp(`^(law|def) ${l.replace('.', '\\.')}\\b`, 'm').test(text)) throw new Error(`${m.file} has no law ${l}`);
}
const kb = f => Math.round(statSync(join(root, f)).size / 1024);
const total = s => [...s].reduce((n, f) => n + kb(f), 0);
const model = files.filter(f => f.startsWith('model/'));
const needed = closure(mains.map(m => m.file));
const name = f => basename(f, '.bend');

console.log('\nmain law file          files it needs   KB');
for (const m of mains) { const c = closure([m.file]); console.log(`${m.file.padEnd(30)} ${String(c.size).padStart(4)} ${String(total(c)).padStart(6)}`); }

// ---- Files that no main law needs ----

const spare = model.filter(f => !needed.has(f));
const inTests = f => f.startsWith('tests/');
// Every file that imports f, directly or not.
const above = f => { const seen = new Set(), todo = [f]; while (todo.length) for (const u of users.get(todo.pop()) || []) if (!seen.has(u)) { seen.add(u); todo.push(u); } return [...seen]; };
const rows = spare.map(f => {
  const up = above(f);
  if (up.some(u => mains.some(m => m.file === u))) throw new Error(`${f} is needed after all`);
  const list = up.filter(u => !inTests(u) && !u.startsWith('explore/')).map(name);
  return { f, kb: kb(f), files: list, tests: up.filter(inTests).map(name), other: up.filter(u => u.startsWith('explore/')) };
}).sort((a, b) => a.files.length - b.files.length || b.kb - a.kb);
const md = [`# Files under model/ that no main law needs`, '',
  opt.suffix ? 'All branches together (gather.mjs).' : 'This branch.', '', 'Made by `node explore/ci/graph.mjs`. The main laws are those in main-laws.json.', '',
  `${model.length} files under model/, ${total(model)} KB. Needed: ${model.length - spare.length}. Not needed: ${spare.length}, ${total(spare)} KB.`, '',
  'The proof: the columns name every file that imports the file, directly or through others, and none of them is a main law\'s.',
  'A file with an empty second column is imported by no other model file. If a file goes, its tests and everything in its second column go too.', '',
  '| file | KB | model files above it | tests above it | under explore/ |', '| --- | ---: | --- | --- | --- |',
  ...rows.map(r => `| ${name(r.f)} | ${r.kb} | ${r.files.join(', ')} | ${r.tests.join(', ')} | ${r.other.length || ''} |`), ''];
writeFileSync(join(opt.out, `unneeded${opt.suffix}.md`), md.join('\n'));
console.log(`\n${spare.length} of ${model.length} model files are needed by no main law: ${spare.map(name).join(' ')}`);

// ---- The picture ----
// One box for each group of files, laid out in rows by how far a group is from
// the ground. An arrow from A to B: files in A import files in B. Arrows that
// follow from others are left out.

const { boxes } = JSON.parse(readFileSync(join(here, 'boxes.json'), 'utf8'));
const boxOf = f => boxes.find(b => b.files?.some(p => new RegExp(`^${p}$`).test(name(f)))) || boxes.find(b => b.rest);
const members = new Map(boxes.map(b => [b, []]));
for (const f of needed) members.get(boxOf(f)).push(f);
const used = boxes.filter(b => members.get(b).length);
const out = new Map(used.map(b => [b, new Set()]));
for (const f of needed) for (const p of importsOf.get(f)) if (boxOf(f) !== boxOf(p)) out.get(boxOf(f)).add(boxOf(p));
const reach = (b, seen = new Set()) => { for (const o of out.get(b)) if (!seen.has(o)) { seen.add(o); reach(o, seen); } return seen; };
for (const b of used) if (reach(b).has(b)) throw new Error(`boxes.json: "${b.name}" is in a circle with ${[...reach(b)].filter(o => reach(o).has(b)).map(o => `"${o.name}"`).join(', ')}`);
const level = b => (b.level ??= 1 + Math.max(0, ...[...out.get(b)].map(level)));
used.forEach(level);
const arrows = used.flatMap(a => [...out.get(a)].filter(b => ![...out.get(a)].some(o => o !== b && reach(o).has(b))).map(b => [a, b]));

// A row holds its boxes and a narrow slot for every arrow that passes it. Each
// thing stands near the middle of what it is joined to, in the rows above and below.
const W = 1160, H = 74, GAP = 44, SLOT = 12, GUT = 14, top = Math.max(...used.map(level));
const byLevel = Array.from({ length: top }, (_, i) => used.filter(b => b.level === top - i));
const joins = [], paths = arrows.map(([a, b]) => {
  const path = [a];
  for (let l = a.level - 1; l > b.level; l--) { const slot = { slot: true }; byLevel[top - l].push(slot); path.push(slot); }
  path.push(b);
  path.slice(1).forEach((q, i) => joins.push([path[i], q]));
  return path;
});
const at = new Map();
const place = (row, i) => {
  const slots = row.filter(b => b.slot).length, n = row.length - slots;
  const w = Math.min(250, (W - slots * SLOT - GUT * (row.length + 1)) / n);
  let x = (W - n * w - slots * SLOT - GUT * (row.length - 1)) / 2;
  for (const b of row) { const own = b.slot ? SLOT : w; at.set(b, { x, y: 16 + i * (H + GAP), w: own, mid: x + own / 2 }); x += own + GUT; }
};
byLevel.forEach(place);
const crossings = () => { let n = 0; joins.forEach(([a, b], i) => joins.slice(i + 1).forEach(([c, d]) => { if (at.get(a).y === at.get(c).y && (at.get(a).mid - at.get(c).mid) * (at.get(b).mid - at.get(d).mid) < 0) n++; })); return n; };
let best = { n: Infinity };
for (let turn = 0; turn < 24; turn++) {
  const down = turn % 2 === 0;
  for (const i of down ? byLevel.keys() : [...byLevel.keys()].reverse()) {
    const want = new Map(byLevel[i].map(b => {
      const xs = joins.filter(j => j[down ? 1 : 0] === b).map(j => at.get(j[down ? 0 : 1]).mid);
      return [b, xs.length ? xs.reduce((n, x) => n + x, 0) / xs.length : at.get(b).mid];
    }));
    byLevel[i].sort((a, b) => want.get(a) - want.get(b));
    place(byLevel[i], i);
  }
  const n = crossings();
  if (n < best.n) best = { n, rows: byLevel.map(r => [...r]) };
}
best.rows.forEach(place);
const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
const wrap = (s, n) => s.split(' ').reduce((ls, w) => { if ((ls.at(-1) + ' ' + w).trim().length <= n) ls.push((ls.pop() + ' ' + w).trim()); else ls.push(w); return ls; }, ['']);
const svg = [`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${top * (H + GAP) - GAP + 32}" font-family="system-ui, sans-serif" font-size="13">`,
  '<title>How the main laws rest on each other</title>',
  '<defs><marker id="a" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L8 4L0 8z" fill="#667"/></marker></defs>',
  '<rect width="100%" height="100%" fill="#fff"/>'];
for (const path of paths) {
  const f = x => x.toFixed(1), d = [`M${f(at.get(path[0]).mid)} ${at.get(path[0]).y + H}`];
  path.slice(1).forEach((q, i) => {
    const x1 = at.get(path[i]).mid, y1 = at.get(path[i]).y + H, to = at.get(q), y2 = to.y - (q.slot ? 0 : 2), my = (y1 + y2) / 2;
    d.push(`C${f(x1)} ${my} ${f(to.mid)} ${my} ${f(to.mid)} ${y2}`);
    if (q.slot) d.push(`V${to.y + H}`);
  });
  svg.push(`<path d="${d.join('')}" fill="none" stroke="#667" stroke-width="1.2" opacity=".7" marker-end="url(#a)"/>`);
}
for (const [b, p] of at) {
  if (b.slot) continue;
  const main = members.get(b).some(f => mains.some(m => m.file === f));
  const lines = wrap(b.name, Math.floor(p.w / 7.6)).slice(0, 2);
  svg.push(`<g><title>${esc(members.get(b).map(name).sort().join(', '))}</title><rect x="${p.x.toFixed(1)}" y="${p.y}" width="${p.w.toFixed(1)}" height="${H}" rx="7" fill="${main ? '#e4f3e6' : '#f1f3f8'}" stroke="${main ? '#2f7d3b' : '#8a93a8'}" stroke-width="${main ? 2 : 1}"/>`,
    ...lines.map((l, i) => `<text x="${(p.x + p.w / 2).toFixed(1)}" y="${p.y + 24 + i * 17}" text-anchor="middle" font-weight="600" fill="#1b2333">${esc(l)}</text>`),
    `<text x="${(p.x + p.w / 2).toFixed(1)}" y="${p.y + H - 11}" text-anchor="middle" font-size="11.5" fill="#556">${members.get(b).length} file${members.get(b).length > 1 ? 's' : ''}, ${total(members.get(b))} KB</text></g>`);
}
svg.push('</svg>', '');
writeFileSync(join(opt.out, `needs${opt.suffix}.svg`), svg.join('\n'));
