// Export a banked factory selected by the calculator, or probe the wiring directly.
// Build v160.8 data first, then run this from the repo root:
//   node tests/probe-banked-unit-chain.mjs [output directory] [unit] [copies] [units per minute] [--layout-only]
// Run Sim on the resulting .b64 and .json files at 96000 seconds.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { calculator } from './blueprint-calculator.mjs';

const args = process.argv.slice(2), layoutOnly = args.includes('--layout-only');
const [out = 'build/probe-banked-unit-chain', unit = 'reign', count = '2', perMinute = '1'] =
  args.filter(a => a !== '--layout-only');
const copies = Number(count);
if (!/^[a-z][a-z-]*$/.test(unit) || !Number.isSafeInteger(copies) || copies < 1 ||
    !Number.isFinite(Number(perMinute)) || Number(perMinute) <= 0) {
  throw new Error('Expected a unit name, a positive integer copy count, and a positive rate');
}
const data = JSON.parse(readFileSync(join(process.env.SITE ?? 'build/site', 'calc/data.json')));
const probe = calculator(data, undefined, layoutOnly ? `(async () => {
  const { stages, primary, credits, why } = factoryStages(nodes);
  if (why.length) throw new Error(why.join('; '));
  const targets = Object.fromEntries(state.targets.map(({ res, rate }) => [res, rate]));
  const p = Blueprint.plan(stages, targets, primary, credits);
  if (p.why) throw new Error(p.why);
  const fed = Blueprint.feed(p, ${copies});
  if (fed.why || !fed.unitFits) throw new Error(fed.why ?? 'unit lane cannot reach the target rate');
  const lay = Blueprint.layout(fed.stages, { ...fed, bankedLanes: true, compact: true, overdrive: odInfo(), credits });
  if (Math.max(lay.width, lay.height) > 128) throw new Error('layout exceeds the import limit');
  const bytes = await Blueprint.encode(lay, { name: 'Banked unit chain probe' }, contentIds(), deflate);
  return { lay, bytes };
})()` : undefined);
const result = await probe(`${unit}=${Number(perMinute)}&u=min&raw=cryofluid&od=overdrive-dome&p=serpulo`);
if (!result.lay?.bankedLanes || !layoutOnly && result.copies !== copies) {
  throw new Error('Calculator did not select the requested banked layout; use --layout-only to probe it directly');
}
const { lay, bytes } = result;
mkdirSync(out, { recursive: true });
writeFileSync(join(out, `${unit}.b64`), Buffer.from(bytes).toString('base64') + '\n');
writeFileSync(join(out, `${unit}.json`), JSON.stringify({ ports: lay.ports }) + '\n');
console.log(`Mindustry ${data.version}: ${copies} copies of ${lay.width}×${lay.height} = ${lay.width * lay.height * copies} tiles`);
const buildingCount = block => lay.tiles.filter(t => t.block === block).length * copies;
const draw = lay.tiles.reduce((n, t) => n + (data.blocks[t.block]?.power ?? 0), 0) * copies;
const costs = lay.tiles.reduce((n, t) => n + Object.values(data.blocks[t.block]?.req ?? {}).reduce((a, b) => a + b, 0), 0) * copies;
console.log(`${lay.tiles.length * copies} blocks total (${buildingCount('phase-conveyor')} phase conveyors), ${costs} build items, ${draw} power/s`);
