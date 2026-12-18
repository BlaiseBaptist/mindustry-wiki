// Runs drill plans for real sector patches inside the game (dumper/DrillCheck.java) and
// compares the measured output with the planner's estimate. Needs a full ./build.sh
// (build/site/maps and vendor/ jars) and a JDK: `npm run test:drills`.
// ROOT points at another built checkout; MAPS at another site's maps directory.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { loadMap, loadPlanner, patchSeeds } from './helpers/drill-map.mjs';
import { simulate } from './helpers/drill-sim.mjs';

const ROOT = resolve(process.env.ROOT ?? '.');
const MAPS = resolve(process.env.MAPS ?? `${ROOT}/build/site/maps`);
const CLASSES = resolve('build/classes');
const P = loadPlanner();

// [map, planet, item, drill, transport, boost, exits, target items/s]
const CASES = [
  ['serpulo-0', 'serpulo', 'copper', 'mechanical-drill', 'bridge-conveyor', false, 'auto'],
  ['serpulo-0', 'serpulo', 'copper', 'mechanical-drill', 'bridge-conveyor', false, false],
  ['serpulo-0', 'serpulo', 'copper', 'mechanical-drill', 'conveyor', false, 'auto'],
  ['serpulo-0', 'serpulo', 'copper', 'pneumatic-drill', 'bridge-conveyor', true, 'auto'],
  ['serpulo-0', 'serpulo', 'titanium', 'laser-drill', 'bridge-conveyor', false, 'auto'],
  ['serpulo-0', 'serpulo', 'titanium', 'laser-drill', 'bridge-conveyor', true, 'auto'],
  ['serpulo-0', 'serpulo', 'coal', 'laser-drill', 'bridge-conveyor', true, 'auto'],
  ['serpulo-0', 'serpulo', 'lead', 'pneumatic-drill', 'titanium-conveyor', true, 'auto'],
  ['serpulo-0', 'serpulo', 'copper', 'mechanical-drill', 'phase-conveyor', true, 'auto'],
  ['serpulo-0', 'serpulo', 'copper', 'pneumatic-drill', 'phase-conveyor', true, false],
  ['serpulo-0', 'serpulo', 'titanium', 'laser-drill', 'phase-conveyor', true, 'auto'],
  ['serpulo-0', 'serpulo', 'sand', 'blast-drill', 'phase-conveyor', true, 'auto'],
  ['serpulo-102', 'serpulo', 'sand', 'pneumatic-drill', 'bridge-conveyor', true, 'auto', 30],
  ['serpulo-102', 'serpulo', 'sand', 'blast-drill', 'phase-conveyor', true, 'auto', 60],
  // A walled lead pocket: water routers thread between the drills from an inlet on open ground.
  ['serpulo-145', 'serpulo', 'lead', 'blast-drill', 'phase-conveyor', true, 'auto'],
  // More ore than the lanes carry: drills back up, and only the delivery is checked.
  ['serpulo-0', 'serpulo', 'sand', 'blast-drill', 'bridge-conveyor', true, 'auto'],
  ['erekir-12', 'erekir', 'tungsten', 'impact-drill', 'duct-bridge', false, 'auto'],
  ['erekir-12', 'erekir', 'tungsten', 'impact-drill', 'duct', false, 'auto'],
  ['erekir-12', 'erekir', 'beryllium', 'impact-drill', 'duct-bridge', false, 'auto'],
  ['erekir-18', 'erekir', 'thorium', 'eruption-drill', 'duct-bridge', false, 'auto']
];

const ready = existsSync(`${MAPS}/drills.json`) && existsSync(`${ROOT}/vendor/server-release.jar`) && existsSync(`${CLASSES}/DrillCheck.class`);
const data = ready ? JSON.parse(readFileSync(`${MAPS}/drills.json`, 'utf8')) : null;

for (const [base, planet, item, drill, belt, boost, merge, target = 0] of CASES) {
  test(`${base}: ${drill} on ${item} with ${belt}${boost ? ', boosted' : ''}${merge === false ? ', one exit per lane' : ''}${target ? `, ${target}/s target` : ''}`, { skip: !ready && 'needs a full build and npm run test:drills' }, async () => {
    const map = loadMap(MAPS, base);
    // The largest patch this drill can be planned on (some are scattered tiles no big drill fits).
    const opts = { drill, belt, boost, merge, planet, side: 'auto', target };
    const plans = patchSeeds(map, P.findPatch, item).slice(0, 5).map(seed => P.plan(map, P.findPatch(map, seed.x, seed.y), opts, data));
    assert.ok(plans.length, `no ${item} on ${base}`);
    const plan = plans.find(p => !p.error) ?? plans[0];
    assert.ok(!plan.error, plan.error);
    if (target) assert.ok(!plan.short && plan.delivered >= target - 1e-9, `${plan.delivered}/s for a ${target}/s target`);
    const r = await simulate(map, plan, { planet, boost, root: ROOT, classes: CLASSES });
    const result = r.out.split('\n').filter(l => !l.startsWith('POWER')).slice(-8).join('\n');
    assert.ok(r.ok, result);
  });
}
