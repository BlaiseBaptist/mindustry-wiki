// The compiled model (drive.bend) for the machine in src/main.rs.
// usage: node trace.mjs drive.mjs plant K FLOAT   the plant without luck, as text
//        node trace.mjs drive.mjs trace < cases   the whole state after every tick
import { createInterface } from 'node:readline';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
const { default: m } = await import(pathToFileURL(resolve(process.argv[2])).href);
const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
const arr = x => { const o = []; for (; x.$ === 'Con'; x = x.tail) o.push(x.head); return o; };
const ITEM = { Sand: 0, Coal: 1, Silicon: 2 }, DIR = { East: 0, North: 1, West: 2, South: 3 }, VALVE = { Sort: 0, Invert: 1, Over: 2, Under: 3 };
const may = (x, f) => x.$ === 'Some' ? f(Object.values(x)[1]) : -1, id = x => x, fields = x => Object.entries(x).filter(e => e[0] !== '$').map(e => e[1]);
const luck = (o, u) => ({ $: 'Luck', orders: list(o.map(xs => ({ $: 'Row', xs: list(xs) }))), used: list(u.map(xs => ({ $: 'Row', xs: list(xs) }))) });
const rate = (num, pred) => ({ $: 'Rate', num, pred });
if (process.argv[3] === 'plant') {
  const x = m.begin(+process.argv[4], process.argv[5] === '1', rate(1, 0), rate(1, 0), luck([], []));
  const cells = arr(x.state.cells), parts = arr(x.plant.parts), out = [String(parts.length)];
  const ways = ws => { const a = arr(ws); return [a.length, ...a.flatMap(w => [w.to, DIR[w.dir.$]])].join(' '); };
  const four = f => fields(f).map(v => may(v, id)).join(' ');
  parts.forEach((p, i) => {
    if (p.$ === 'Track') out.push(`T ${p.speed} ${+p.armored} ${DIR[p.rot.$]} ${may(p.front, id)} ${+p.aligned}`);
    else if (p.$ === 'Oven') out.push(`O ${+p.powered} ${p.gain} ${p.full} ${ways(p.near)}`);
    else if (p.$ === 'Gate') out.push(`G ${VALVE[p.kind.$]} ${may(p.item, v => ITEM[v.$])} ${four(p.near)}`);
    else if (p.$ === 'Lifter') out.push(`L ${may(p.item, v => ITEM[v.$])} ${p.unit} ${p.full} ${ways(cells[i].partners)}`);
    else if (p.$ === 'Span') out.push(`P ${+p.phase} ${+p.powered} ${may(p.to, v => v.to)} ${may(p.to, v => DIR[v.dir.$])} ${fields(p.open).map(Number).join(' ')} ${ways(p.near)}`);
    else if (p.$ === 'Hub') out.push(`H ${ways(p.near)}`);
    else if (p.$ === 'Sink') out.push('S'); else if (p.$ === 'Fixed') out.push('F'); else throw p.$;
  });
  for (const f of arr(x.plant.feeds)) out.push(`I ${may(f.entry, id)} ${DIR[f.dir.$]} ${f.back} ${ITEM[f.item.$]}`);
  out.push('Q ' + arr(x.state.order).join(' '));
  console.log(out.join('\n'));
} else {
  const out = [];
  for await (const line of createInterface({ input: process.stdin })) {
    const [k, float, cn, cp, sn, sp, ticks, n, ...r] = line.trim().split(/\s+/).map(Number), o = [], u = [];
    for (let i = 0; i < n; i++) o.push(r.slice(6 * i, 6 * i + 6));
    for (let i = 0; i < n; i++) u.push(r.slice(6 * n + 6 * i, 6 * n + 6 * i + 6));
    const order = r.slice(12 * n);
    let x = m.begin(k, float === 1, rate(cn, cp), rate(sn, sp), luck(o, u));
    if (order.length) x = { ...x, state: { ...x.state, order: list(order) } };
    for (let t = 0; t < ticks; t++) {
      const rep = m.report ? m.report(x) : null; x = m.step(x); const s = x.state, a = [];
      for (const v of arr(s.cells)) {
        if (v.$ === 'Smelt') a.push(`o${v.coal},${v.sand},${v.made},${v.progress},${v.turn}`);
        else if (v.$ === 'Belt') a.push('b' + fields(v.load).map(y => typeof y === 'object' ? ITEM[y.$] : y).join(',') + '/' + v.low + ',' + v.nap);
        else if (v.$ === 'Flips') a.push('f' + +v.e + +v.n + +v.w + +v.s);
        else if (v.$ === 'Lift') a.push(`l${v.timer},${ITEM[v.last.$]}` + arr(v.partners).map(p => `;${p.to},${p.used}`).join(''));
        else if (v.$ === 'Held') a.push(`h${v.item.$ === 'Some' ? ITEM[Object.values(v.item)[1].$] : 9},${v.age},${v.sand},${v.coal},${v.silicon}`);
        else if (v.$ === 'Stock') a.push(`s${v.sand},${v.coal},${v.silicon},${ITEM[v.take.$]},${v.turn},${v.count},${+v.had}`);
      }
      out.push(a.join(' ') + ' | ' + arr(s.order).join(',') + ' ' + arr(s.levels).join(',') + ' ' + s.clock + ' ' + +s.fault);
      if (out.length === 500) { process.stdout.write(out.join('\n') + '\n'); out.length = 0; }
    }
  }
  process.stdout.write(out.join('\n') + (out.length ? '\n' : ''));
}
