// inlets.mjs <new exports dir> <reference exports dir>: tiles, and inlets that break "one part-full inlet per item", by family
import { readFileSync, existsSync } from 'node:fs';
const [dir, ref] = process.argv.slice(2), J = f => JSON.parse(readFileSync(f, 'utf8'));
const cases = d => new Map(J(d + '/metrics.json').cases.map(c => [c.name, c]));
const ports = (d, n) => existsSync(`${d}/${n}.json`) ? Object.values(J(`${d}/${n}.json`).ports.items ?? {}).map(p => Array.isArray(p) ? p : [p]) : [];
const extra = ps => ps.reduce((n, p) => n + Math.max(0, p.filter(x => x.rate < 30 - 1e-6).length - 1), 0);
const a = cases(ref), b = cases(dir), fam = {}; let t0 = 0, t1 = 0, v0 = 0, v1 = 0, i0 = 0, i1 = 0, mx = 0, grew = 0, shrank = 0;
for (const [n, c] of b) { const o = a.get(n); if (!o || c.why) { console.log('missing', n, c.why); continue; }
  const p = ports(ref, n), q = ports(dir, n), T = x => x.area * x.copies, cnt = x => x.reduce((s, y) => s + y.length, 0);
  const f = fam[n.replace(/-[0-9.]+$/, '')] ??= { main: 0, now: 0, overMain: 0, overNow: 0, inlets: 0 };
  t0 += T(o); t1 += T(c); f.main += T(o); f.now += T(c); if (extra(p)) { v0++; f.overMain++; } if (extra(q)) { v1++; f.overNow++; }
  i0 += cnt(p); i1 += cnt(q); mx = Math.max(mx, cnt(q)); f.inlets = Math.max(f.inlets, cnt(q)); if (T(c) > T(o)) grew++; if (T(c) < T(o)) shrank++; }
console.log(`tiles ${t0} → ${t1} (${((t1 / t0 - 1) * 100).toFixed(1)}%), ${shrank} shrank, ${grew} grew; requests breaking the rule ${v0} → ${v1}; item inlets per copy ${(i0 / b.size).toFixed(1)} → ${(i1 / b.size).toFixed(1)}, most ${mx}`);
for (const [k, f] of Object.entries(fam).sort((x, y) => y[1].now - x[1].now).slice(0, Number(process.argv[4] ?? 40))) console.log(k.padEnd(34), String(f.main).padStart(8), String(f.now).padStart(8), `${((f.now / f.main - 1) * 100).toFixed(0)}%`.padStart(6), ` rule broken ${f.overMain}→${f.overNow}, most inlets ${f.inlets}`);
