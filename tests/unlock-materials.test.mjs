import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

// A small campaign: Ground Zero has copper, Frozen Forest has titanium and beryllium walls,
// and Craters has sand. Titanium hangs under sand in the tree. Only a beryllium-built bore
// drills beryllium, as on Erekir, but the core unit can mine it by hand.
const ref = ($ref, name) => ({ $ref, name });
const node = (type, name, parent, objectives = []) => ({ content: ref(type, name), parent: parent && ref(...parent), root: parent ? 'serpulo' : '', planet: '', requirements: [], objectives, x: 0, y: 0 });
const produce = name => ({ class: 'Produce', content: ref('item', name) });
const research = (type, name) => ({ class: 'Research', content: ref(type, name) });
const tech = [
  node('block', 'core-shard', null),
  node('sector', 'groundZero', ['block', 'core-shard']),
  node('sector', 'frozenForest', ['sector', 'groundZero'], [{ class: 'SectorComplete', content: ref('sector', 'groundZero') }]),
  node('sector', 'craters', ['sector', 'frozenForest'], [{ class: 'SectorComplete', content: ref('sector', 'frozenForest') }]),
  node('item', 'copper', ['block', 'core-shard'], [produce('copper')]),
  node('item', 'sand', ['item', 'copper'], [produce('sand')]),
  node('item', 'titanium', ['item', 'sand'], [produce('titanium')]),
  node('item', 'beryllium', ['item', 'copper'], [produce('beryllium')]),
  node('item', 'metaglass', ['item', 'sand'], [produce('metaglass')]),
  node('block', 'kiln', ['block', 'core-shard']),
  node('item', 'spore-pod', ['item', 'copper'], [produce('spore-pod')]),
  node('block', 'cultivator', ['block', 'core-shard']),
  node('block', 'mechanical-pump', ['block', 'core-shard']),
  node('item', 'plastanium', ['item', 'copper'], [produce('plastanium')]),
  node('block', 'pneumatic-drill', ['block', 'core-shard'], [research('item', 'copper')]),
  node('block', 'titanium-conveyor', ['block', 'core-shard'], [research('item', 'copper')]),
  node('block', 'sand-wall', ['block', 'core-shard']),
  node('block', 'plastanium-wall', ['block', 'core-shard']),
  node('block', 'plasma-bore', ['block', 'core-shard']),
  node('block', 'beryllium-wall', ['block', 'core-shard']),
];
const serpulo = { databaseTabs: [ref('planet', 'serpulo')] };
const block = (name, classChain, fields = {}) => ({ name, localizedName: name, classChain: [...classChain, 'Block'], fields: { ...serpulo, ...fields }, stats: [] });
const cost = (...items) => ({ requirements: items.map(item => ({ item, amount: 1 })) });

test('where things unlock accounts for when you can first get their materials', t => {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-unlock-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const DATA = join(dir, 'data.json'), OUT = join(dir, 'site'), SECTORS = join(dir, 'scan', 'sectors.json');
  writeFileSync(DATA, JSON.stringify({
    tech, logic: { statements: [], categories: [], sensors: [], ops: [] },
    content: {
      block: [
        block('core-shard', ['CoreBlock'], { unitType: ref('unit', 'evoke') }),
        block('ore-copper', ['OreBlock'], { itemDrop: ref('item', 'copper'), wallOre: false }),
        block('ore-titanium', ['OreBlock'], { itemDrop: ref('item', 'titanium'), wallOre: false }),
        block('sand-floor', ['Floor'], { itemDrop: ref('item', 'sand') }),
        block('pneumatic-drill', ['Drill'], { tier: 3, ...cost('copper') }),
        block('titanium-conveyor', ['Conveyor'], cost('copper', 'titanium')),
        block('sand-wall', ['Wall'], cost('sand')),
        block('plastanium-wall', ['Wall'], cost('plastanium')),
        block('beryllic-wall', ['StaticWall'], { itemDrop: ref('item', 'beryllium') }),
        // only a beryllium-built bore can mine beryllium, as on Erekir
        block('plasma-bore', ['BeamDrill'], { tier: 3, ...cost('beryllium') }),
        block('beryllium-wall', ['Wall'], cost('beryllium')),
        // the cultivator's only input is water, which needs a pump on Frozen Forest's lake
        block('cultivator', ['GenericCrafter'], { outputItem: { item: 'spore-pod', amount: 1 }, consumers: [{ $class: 'ConsumeLiquid', liquid: ref('liquid', 'water'), amount: 0.1, optional: false, booster: false }] }),
        block('mechanical-pump', ['Pump'], { $class: 'Pump' }),
        block('kiln', ['GenericCrafter'], { outputItem: { item: 'metaglass', amount: 1 }, consumers: [{ $class: 'ConsumeItems', items: [{ item: 'sand', amount: 1 }], optional: false, booster: false }] }),
      ],
      item: [['copper', 1], ['titanium', 3], ['sand', 0], ['plastanium', 0], ['beryllium', 3], ['metaglass', 0], ['spore-pod', 0]].map(([name, hardness]) => ({ name, localizedName: name, fields: { hardness, ...serpulo }, stats: [] })),
      // the core unit mines floors and walls by hand; mineItems only steers the mining AI
      unit: [{ name: 'evoke', localizedName: 'evoke', classChain: ['UnitType'], fields: { mineTier: 3, mineFloor: true, mineWalls: true, mineItems: [], ...serpulo }, stats: [] }],
      liquid: [{ name: 'water', localizedName: 'water', fields: { ...serpulo }, stats: [] }], planet: [{ name: 'serpulo', localizedName: 'Serpulo', fields: {}, stats: [] }],
      sector: ['groundZero', 'frozenForest', 'craters'].map(name => ({ name, localizedName: name, fields: { planet: ref('planet', 'serpulo') }, stats: [] })),
      status: [], weather: []
    }
  }));
  mkdirSync(join(dir, 'scan/maps'), { recursive: true });
  const scan = { w: 1, h: 1, threat: 0, wallOres: {}, liquids: {} };
  writeFileSync(SECTORS, JSON.stringify({ serpulo: [{ ...scan, id: 1, preset: 'groundZero', ores: { copper: 9 } }, { ...scan, id: 2, preset: 'frozenForest', ores: { titanium: 9 }, wallOres: { beryllium: 9 }, liquids: { water: 9 } }, { ...scan, id: 3, preset: 'craters', ores: { sand: 9 } }] }));
  execFileSync(process.execPath, ['gen/gen.mjs'], { env: { ...process.env, DATA, SECTORS, OUT, GUIDES: join(dir, 'none') } });
  const unlock = path => readFileSync(join(OUT, path, 'index.html'), 'utf8').match(/<th>Where it unlocks<\/th><td>(.*?)<\/td>/)[1].replace(/<[^>]+>/g, '');
  // Titanium is first on Frozen Forest's map, so neither it nor anything built from it comes
  // earlier. Getting titanium unlocks it, so waiting on sand (its tree parent) doesn't hold it back.
  assert.match(unlock('item/titanium'), /^After you land on frozenForest/);
  assert.equal(unlock('block/titanium-conveyor'), 'After you land on frozenForest');
  assert.equal(unlock('block/pneumatic-drill'), 'Available from the start of the campaign');
  // Hand mining breaks the bore loop.
  assert.match(unlock('item/beryllium'), /^After you land on frozenForest/);
  assert.equal(unlock('block/beryllium-wall'), 'After you land on frozenForest');
  assert.match(unlock('item/sand'), /^After you land on craters/);
  assert.equal(unlock('block/sand-wall'), 'After you land on craters');
  // A producer waits for its inputs.
  assert.match(unlock('item/metaglass'), /^After you land on craters/);
  assert.match(unlock('item/spore-pod'), /^After you land on frozenForest/);
  // A material with no known source leaves the research order alone.
  assert.equal(unlock('block/plastanium-wall'), 'Available from the start of the campaign');
});
