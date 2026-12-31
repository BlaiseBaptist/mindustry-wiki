// Runs the compiled model (drive.bend) on cases from stdin, one JSON a line, and prints the state after every tick.
// usage: node trace.mjs drive.mjs < cases
import { createInterface } from 'node:readline';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
const { default: m } = await import(pathToFileURL(resolve(process.argv[2])).href);
const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
const arr = x => { const o = []; for (; x.$ === 'Con'; x = x.tail) o.push(x.head); return o; };
const item = { Coal: 'c', Sand: 's', Silicon: 'i' };
const load = l => { const v = Object.values(l).slice(1).map(x => typeof x === 'object' ? item[x.$] : x), o = [];
  for (let i = 0; i < v.length; i += 2) o.push([v[i], v[i + 1]]); return o; };
const out = [];
for await (const line of createInterface({ input: process.stdin })) {
  const c = JSON.parse(line);
  let x = m.begin(c.wide, c.float, list(c.rates.map(([num, pred]) => ({ $: 'Rate', num, pred }))),
    { $: 'Luck', orders: list(c.orders.map(xs => ({ $: 'Row', xs: list(xs) }))), used: list(c.used.map(xs => ({ $: 'Row', xs: list(xs) }))) });
  if (c.order) x = { ...x, state: { ...x.state, order: list(c.order) } };
  for (let t = 0; t < c.ticks; t++) {
    x = m.step(x);
    const s = x.state, ov = [], belt = [], flip = [], tail = [];
    for (const v of arr(s.cells)) {
      if (v.$ === 'Smelt') ov.push([v.coal, v.sand, v.made, v.progress, v.turn]);
      if (v.$ === 'Belt') belt.push([load(v.load), v.low, v.nap]);
      if (v.$ === 'Flips') flip.push([+v.e, +v.n, +v.w, +v.s]);
      if (v.$ === 'Lift') tail.push(v.timer, item[v.last.$], arr(v.partners).map(p => [p.to, p.used]));
    }
    out.push(JSON.stringify([ov, belt, flip, tail, arr(s.order), arr(s.levels), s.clock, s.fault]));
    if (out.length === 500) { process.stdout.write(out.join('\n') + '\n'); out.length = 0; }
  }
}
process.stdout.write(out.join('\n') + (out.length ? '\n' : ''));
