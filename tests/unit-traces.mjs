// Compares model/UnitMachine.bend with the real game, tick by tick, on the prints of model/UnitLaw.bend and UnitNova.bend.
// Opt-in: needs the Bend toolchain ($BEND), Java and Mindustry v160.9's server-release.jar ($JAR, or in vendor/).
//   node tests/unit-traces.mjs [ticks] [cases for each unit] [seed]
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const [ticks = '12000', cases = '6', seed = '1'] = process.argv.slice(2);
mkdirSync('build', { recursive: true });
execFileSync(process.env.BEND || 'bend', ['tests/model/units.bend', '-o', 'build/units-model.mjs'], { stdio: 'pipe', timeout: 120000 });
const { default: F } = await import(pathToFileURL(resolve('build/units-model.mjs')).href);
if (process.argv[2] === 'exports') { console.log(Object.keys(F)); process.exit(0); }

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
const array = xs => { const out = []; for (; xs.$ === 'Con'; xs = xs.tail) out.push(xs.head); return out; };
const bits = xs => list(xs.map(x => x === '1' || x === 1));
const game = execFileSync('sh', ['explore/units/lab.sh', ticks, cases, seed],
  { env: { ...process.env, MAIN: 'UnitTrace' }, stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 1 << 30, encoding: 'utf8' }).trim().split('\n');
const sizes = { B0: 0, B1: 1, B2: 2, B3: 3 };
const units = {}; let compared = 0;
let swaps = 0;
for (let i = 0; i < game.length; i += 2) {
  const name = game[i].split(' ')[1];
  const unit = { $: name[0].toUpperCase() + name.slice(1) };
  const words = game[i + 1].split(' ').map(w => w.split(','));
  // For each item: in which ticks its conveyor updates before the factory.
  const orders = [...words[0][1]].map((_, k) => bits(words.map(w => w[1][k])));
  let print = F.begin_print(unit, list(orders));
  units[name] ??= 0;
  words.forEach(([came, order, ...want], t) => {
    const haul = { $: 'Haul', brings: bits([...came]) };
    const out = Number(F.units_out(unit, haul, print));
    print = F.next_print(unit, haul, print);
    const got = array(print.lanes).flatMap(l => [l.level, sizes[l.side.belt.$], l.side.stock].map(Number));
    assert.equal([...got, out].join(), want.join(), `${game[i]}, run ${i / 2}, tick ${t + 1}: wait,belt,stock for each item, then units`);
    units[name] += out; compared++; if (t && order !== words[t - 1][1]) swaps++;
  });
}
assert.equal(Object.keys(units).length, 7);
assert.ok(Object.values(units).every(n => n > 0), `a unit was never built: ${JSON.stringify(units)}`);
console.log(`${game.length / 2} runs, ${compared} ticks, ${swaps} changes of the update order, no difference. Units: ${JSON.stringify(units)}`);
