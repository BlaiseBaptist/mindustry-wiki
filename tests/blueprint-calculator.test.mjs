import { test } from 'node:test';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { calculator } from './blueprint-calculator.mjs';

const resources = Object.fromEntries(['water', 'titanium', 'cryofluid'].map((name, id) =>
  [name, { id, name, type: name === 'titanium' ? 'item' : 'liquid', planets: ['serpulo'] }]));
const blocks = {
  'water-extractor': { name: 'Water Extractor', size: 2, power: 90 },
  'cryofluid-mixer': { name: 'Cryofluid Mixer', size: 2, power: 60 }
};
const recipes = [
  { block: 'water-extractor', key: 'water-extractor', kind: 'pump', inputs: {}, outputs: { water: 6.6 }, power: 90, anywhere: true, planets: ['serpulo'] },
  { block: 'cryofluid-mixer', key: 'cryofluid-mixer', kind: 'craft', inputs: { water: 12, titanium: .5 },
    outputs: { cryofluid: 12 }, power: 60, planets: ['serpulo'] }
];
const data = { resources, blocks, recipes };

test('the calculator rounds groundwater to whole powered extractors and pipes them in', async () => {
  const hash = 'cryofluid=12&use.water=water-extractor&p=serpulo';
  const { lay, powerDraw, ground } = await calculator(data)(hash);
  assert.equal(lay.tiles.filter(t => t.block === 'water-extractor').length, 2);
  assert.equal(powerDraw, 240);
  assert.match(ground, /100%/);
  assert.equal(lay.ports.liquids.water, undefined);
  const { buildings, power } = await calculator(data, undefined, 'T')(hash);
  assert.equal(buildings['water-extractor'], 2);
  assert.equal(power, 240);
});

test('an unsupported factory never offers a loose schematic', async () => {
  const bp = await calculator(data, undefined, 'blueprint(nodes)')('cryofluid=12&raw=cryofluid&p=serpulo');
  assert.ok(bp.why?.length > 0);
  assert.equal(bp.bytes, undefined);
});

test('hydrogen follows the expanded recipe, not an unused import flag', async () => {
  const gas = {
    resources: Object.fromEntries(['hydrogen', 'water', 'stell', 'locus'].map((name, id) =>
      [name, { id, name, planets: ['erekir'], type: id < 2 ? 'liquid' : 'unit' }])),
    blocks: Object.fromEntries(['electrolyzer', 'tank-fabricator', 'tank-refabricator', 'landing-pad'].map(name =>
      [name, { name, size: 3 }])),
    recipes: [
      { key: 'electrolyzer', block: 'electrolyzer', kind: 'craft', inputs: { water: 10 }, outputs: { hydrogen: 6 } },
      { key: 'stell', block: 'tank-fabricator', unitMode: 'factory', kind: 'unit', inputs: {}, outputs: { stell: .1 } },
      { key: 'locus', block: 'tank-refabricator', unitMode: 'upgrade', kind: 'unit', inputs: { stell: .02, hydrogen: 3 }, outputs: { locus: .02 } }
    ].map(r => ({ ...r, power: 1, planets: ['erekir'] }))
  };
  const hash = 'locus=1&u=min&p=erekir';
  const stages = calculator(gas, undefined, 'factoryStages(nodes)');
  const usesElectrolyzer = result => result.stages.some(s => s.block === 'electrolyzer');
  assert.ok(usesElectrolyzer(await stages(hash + '&imp=hydrogen&use.hydrogen=electrolyzer')));
  assert.ok(usesElectrolyzer(await stages(hash + '&imp=hydrogen')));
  assert.ok(!usesElectrolyzer(await stages(hash + '&raw=hydrogen&use.hydrogen=electrolyzer')));
  const imported = { ...gas, recipes: [...gas.recipes, {
    block: 'landing-pad', key: 'import-hydrogen', kind: 'import', inputs: {}, outputs: { hydrogen: 1 }, planets: ['erekir'], power: 1
  }] };
  const importStages = calculator(imported, undefined, 'factoryStages(nodes)');
  assert.ok(!usesElectrolyzer(await importStages(hash + '&imp=hydrogen')));
  assert.ok(usesElectrolyzer(await importStages(hash + '&imp=hydrogen&use.hydrogen=electrolyzer')));
});

test('zero targets stay off and tiny positive targets survive URL formatting', async () => {
  const get = calculator(data);
  const { lay } = await get('water=0&cryofluid=0.00125&raw=water&p=serpulo');
  assert.deepEqual(Object.keys(lay.ports.products), ['cryofluid']);
  assert.equal(lay.ports.products.cryofluid.rate, .00125);
  assert.equal(lay.ports.liquids.water[0].rate, .00125);
  assert.match((await get('water=0&p=serpulo')).why[0], /positive target/);

  const rates = calculator(data, undefined, 'state.targets.map(t => urlNum(t.rate * state.mul))');
  assert.deepEqual([...(await rates('water=1e-10&cryofluid=0&p=serpulo'))], [1e-10, 0]);
  assert.deepEqual([...(await rates('water=Infinity&cryofluid=-2&p=serpulo'))], [1, 1]);
  const { buildings } = await calculator(data, undefined, 'T')('water=1e-10&p=serpulo');
  assert.equal(buildings['water-extractor'], 1);
});

test('a co-product target can use a selected separator, but not override a pinned drill', async () => {
  const sep = {
    resources: Object.fromEntries(['copper', 'lead', 'slag'].map((name, id) =>
      [name, { id, name, planets: ['serpulo'], type: id < 2 ? 'item' : 'liquid' }])),
    blocks: { separator: { name: 'Separator' }, 'pneumatic-drill': { name: 'Pneumatic Drill' } },
    recipes: [
      { block: 'pneumatic-drill', kind: 'drill', inputs: {}, outputs: { copper: 1 } },
      { block: 'separator', kind: 'craft', inputs: { slag: 4 }, outputs: { copper: .7, lead: .4 } }
    ].map(r => ({ ...r, key: r.block, power: 1, planets: ['serpulo'] }))
  };
  const stages = calculator(sep, undefined, 'factoryStages(nodes)');
  // Copper is requested before the first separator node, so it isn't in
  // the calculator's byproduct pool yet.
  const hash = 'copper=0.71&lead=0.4&raw=slag&use.lead=separator&p=serpulo';
  const automatic = await stages(hash);
  assert.equal(automatic.why.length, 0);
  assert.equal(automatic.primary.get('copper'), 'separator');
  const pinned = await stages(hash + '&use.copper=pneumatic-drill');
  assert.match(pinned.why[0], /Pneumatic Drill needs map-specific placement/);
  // Same with lead first, when copper is already in the byproduct pool.
  const leadFirst = await stages('lead=0.4&copper=0.7&raw=slag&use.lead=separator&use.copper=pneumatic-drill&p=serpulo');
  assert.match(leadFirst.why[0], /Pneumatic Drill needs map-specific placement/);
  // A pin for a drill that isn't offered here (e.g. left over from another planet) doesn't count.
  const stale = await stages('lead=0.4&copper=0.7&raw=slag&use.lead=separator&use.copper=large-plasma-bore&p=serpulo');
  assert.equal(stale.why.length, 0);
});

test('a zero-rate target does not pick the planet', async () => {
  const two = { resources: {
    lead: { id: 0, name: 'lead', type: 'item', planets: ['serpulo'] },
    beryllium: { id: 1, name: 'beryllium', type: 'item', planets: ['erekir'] }
  }, blocks: {}, recipes: [] };
  const planet = calculator(two, undefined, 'state.planet');
  assert.equal(await planet('lead=0&beryllium=1'), 'erekir');
  assert.equal(await planet('lead=1&beryllium=1'), 'serpulo');
});

test('overdrive sizes machines by its sustained speed but exports the nominal boost', async () => {
  const od = { key: 'overdrive-dome', block: 'overdrive-dome', name: 'Overdrive Dome', size: 3, mult: 2.5,
    effective: (60 * 2.5 + 1) / 61, power: 600, fuel: {}, range: 25, planets: ['serpulo'] };
  const boosted = { ...data, blocks: { ...data.blocks, 'overdrive-dome': { name: 'Overdrive Dome', size: 3, power: 600 } },
    overdrive: [od] };
  // One mixer makes 30 cryofluid/s at the nominal 2.5×, but only 29.7/s sustained.
  const hash = 'cryofluid=30&raw=water,titanium&od=overdrive-dome&p=serpulo';
  const { buildings } = await calculator(boosted, undefined, 'T')(hash);
  assert.ok(Math.abs(buildings['cryofluid-mixer'] - 30 / (12 * od.effective)) < 1e-9);
  const { lay, copies, powerDraw } = await calculator(boosted)(hash);
  assert.equal(lay.ports.overdrive.mult, 2.5);
  const mixers = lay.tiles.filter(t => t.block === 'cryofluid-mixer').length;
  assert.equal(mixers * copies, 2);
  assert.equal(powerDraw, 600 * lay.ports.overdrive.at.length + mixers * 60 * 2.5);
});

test('overdrive speeds generators up and raises power draw with the speed', async () => {
  const od = { key: 'overdrive-dome', block: 'overdrive-dome', name: 'Overdrive Dome', size: 3, mult: 2.5,
    effective: (60 * 2.5 + 1) / 61, power: 600, fuel: {}, range: 25, planets: ['serpulo'] };
  const gens = { ...data,
    resources: { ...resources, coal: { id: 9, name: 'Coal', type: 'item', planets: ['serpulo'] }, power: { id: 10, name: 'Power', type: 'power', planets: ['serpulo'] } },
    blocks: { ...data.blocks, 'combustion-generator': { name: 'Combustion Generator', size: 1, canOverdrive: true }, 'overdrive-dome': { name: 'Overdrive Dome', size: 3, power: 600 } },
    recipes: [...recipes, { block: 'combustion-generator', key: 'combustion-generator:coal', kind: 'power', inputs: { coal: .5 }, outputs: { power: 60 }, power: 0, planets: ['serpulo'] }],
    overdrive: [od] };
  // In game (v160): an overdriven generator makes and burns 2.25× under a 2.25× boost,
  // and an overdriven crafter draws 2.25× the power.
  const T = calculator(gens, undefined, 'T');
  const gen = await T('power=600&raw=coal&od=overdrive-dome&p=serpulo');
  assert.ok(Math.abs(gen.buildings['combustion-generator'] - 600 / (60 * od.effective)) < 1e-9);
  assert.ok(Math.abs(gen.raw.coal - 5) < 1e-9);
  const mix = await T('cryofluid=30&raw=water,titanium&od=overdrive-dome&p=serpulo');
  assert.ok(Math.abs(mix.power - 30 / 12 * 60) < 1e-9);
});

test('a pinned block count survives net power, overdrive and recipe changes until a rate is typed', async () => {
  const od = { key: 'overdrive-dome', block: 'overdrive-dome', name: 'Overdrive Dome', size: 3, mult: 2.5,
    effective: (60 * 2.5 + 1) / 61, power: 600, fuel: {}, range: 25, planets: ['serpulo'] };
  const gens = { ...data,
    resources: { ...resources, coal: { id: 9, name: 'Coal', type: 'item', planets: ['serpulo'] }, power: { id: 10, name: 'Power', type: 'power', planets: ['serpulo'] } },
    blocks: { ...data.blocks, 'combustion-generator': { name: 'Combustion Generator', size: 1, canOverdrive: true },
      'steam-generator': { name: 'Steam Generator', size: 2, canOverdrive: true }, 'coal-drill': { name: 'Coal Drill', size: 2 }, 'overdrive-dome': { name: 'Overdrive Dome', size: 3, power: 600 } },
    recipes: [...recipes,
      { block: 'combustion-generator', key: 'combustion-generator:coal', kind: 'power', inputs: { coal: .5 }, outputs: { power: 60 }, power: 0, planets: ['serpulo'] },
      { block: 'steam-generator', key: 'steam-generator:coal', kind: 'power', inputs: { coal: .5 }, outputs: { power: 330 }, power: 0, planets: ['serpulo'] },
      { block: 'coal-drill', key: 'coal-drill', kind: 'drill', inputs: {}, outputs: { coal: .5 }, power: 30, planets: ['serpulo'] }],
    overdrive: [od] };
  const near = (a, b) => Math.abs(a - b) <= 1e-6 * Math.max(1, Math.abs(b));
  const pinned = calculator(gens, undefined, '(applyPins(), { rate: state.targets[0].rate, count: compute().nodes[0].count, hash: hashOf() })');
  const base = 'power=100&n.power=7&use.power=combustion-generator:coal&p=serpulo';

  // Seven generators, whatever rate the link carried.
  let r = await pinned(base);
  assert.ok(near(r.count, 7) && near(r.rate, 7 * 60), JSON.stringify(r));
  assert.match(r.hash, /n\.power=7/);
  // Net power: each generator's coal drill takes 30 of its 60 power/s.
  r = await pinned(base + '&gen=1');
  assert.ok(near(r.count, 7) && near(r.rate, 7 * 30), JSON.stringify(r));
  // Overdrive raises the output per generator; the count stays.
  r = await pinned(base + '&od=overdrive-dome');
  assert.ok(near(r.count, 7) && near(r.rate, 7 * 60 * od.effective), JSON.stringify(r));
  // Another generator: seven of those instead.
  r = await pinned(base.replace('combustion-generator', 'steam-generator'));
  assert.ok(near(r.count, 7) && near(r.rate, 7 * 330), JSON.stringify(r));

  // Typing (or stepping) a rate unpins the count, so the link no longer carries it.
  const typed = await calculator(gens, undefined, '(setRate(state.targets[0], 100), applyPins(), { rate: state.targets[0].rate, hash: hashOf() })')(base + '&gen=1');
  assert.equal(typed.rate, 100);
  assert.doesNotMatch(typed.hash, /n\.power/);
});

test('made overdrive fuel covers the burn before the boost; supplied fuel does not need to', async () => {
  const fuel = {
    resources: { sand: { id: 0, name: 'Sand', type: 'item', planets: ['serpulo'] }, silicon: { id: 1, name: 'Silicon', type: 'item', planets: ['serpulo'] } },
    blocks: { 'silicon-smelter': { name: 'Silicon Smelter', size: 2, power: 30 } },
    recipes: [{ block: 'silicon-smelter', key: 'silicon-smelter', kind: 'craft', inputs: { sand: 2 }, outputs: { silicon: 1 }, power: 30, planets: ['serpulo'] }],
    overdrive: [{ key: 'overdrive-dome', block: 'overdrive-dome', name: 'Overdrive Dome', size: 3, mult: 2.5, fuel: { silicon: .2 }, range: 25, planets: ['serpulo'] }]
  };
  const rate = calculator(fuel, undefined, 'nodes.find(n => n.odFuel).rate');
  assert.ok(Math.abs(await rate('sand=1&od=overdrive-dome&odf=1&p=serpulo') - .2 * 1.1 * 2.5) < 1e-9);
  assert.ok(Math.abs(await rate('sand=1&od=overdrive-dome&odf=1&raw=silicon&p=serpulo') - .2 * 1.1) < 1e-9);
  assert.equal(await calculator(fuel, undefined, 'nodes.some(n => n.odFuel)')('sand=1&od=overdrive-dome&p=serpulo'), false);
});

test('tiled native item feeds can cross without mixing or duplicating their inlets', async () => {
  const data = JSON.parse(readFileSync(new URL('./fixtures/erekir-mixed-data.json', import.meta.url)));
  const { tiled } = await calculator(data)('silicon=3&oxide=3&raw=water&p=erekir');
  assert.ok(tiled);
  const { ports, tiles } = tiled.lay;
  assert.ok(tiles.some(t => t.block === 'duct-bridge'));
  for (const [res, rate] of [['sand', 3], ['graphite', .75], ['beryllium', 3]]) {
    assert.deepEqual([...ports.items[res].map(p => p.rate)], [rate]);
  }
  for (const res of ['silicon', 'oxide']) assert.equal(ports.products[res].rate, 3);
});

test('two native refabrication chains share the west item feeds without sharing liquid feeds', async () => {
  const data = JSON.parse(readFileSync(new URL('./fixtures/erekir-precept-data.json', import.meta.url)));
  const { copies, lay, tiled } = await calculator(data)('precept=0.016666666666666666&p=erekir');
  assert.equal(copies, 2);
  assert.ok(tiled);
  assert.equal(tiled.lay.ports.products.precept.outlets.length, 2);
  for (const [res, ps] of Object.entries(lay.ports.items)) {
    const [shared, ...rest] = tiled.lay.ports.items[res];
    assert.equal(rest.length, 0);
    assert.equal(shared.rate, 2 * ps[0].rate);
    assert.equal(shared.block, 'duct-router');
  }
  assert.equal(tiled.lay.ports.liquids.nitrogen.length, 2);
});

test('two mixed-rule Arkyid chains share west feeds and split the fast east feed at phase capacity', async () => {
  const data = JSON.parse(readFileSync(new URL('./fixtures/arkyid-mixed-data.json', import.meta.url)));
  const { copies, tiled } = await calculator(data)('arkyid=0.016666666666666666&p=');
  assert.equal(copies, 2);
  assert.ok(tiled);
  const { ports, tiles } = tiled.lay;
  assert.deepEqual(Array.from(ports.items.titanium, p => p.rate), [30, 5.5]);
  for (const [res, ps] of Object.entries(ports.items)) if (res !== 'titanium') assert.equal(ps.length, 1);
  assert.ok(tiles.some(t => t.block === 'junction'));
  assert.equal(ports.products.arkyid.outlets.length, 2);
});

test('five native copies share one feed of each item and five unit outlets', async () => {
  const data = JSON.parse(readFileSync(new URL('./fixtures/erekir-five-data.json', import.meta.url)));
  const get = calculator(data);
  for (const [unit, block, rate] of [['stell', 'tank', 4 / 35], ['merui', 'mech', .1], ['elude', 'ship', .1]]) {
    const { lay, copies, tiled } = await get(`${unit}=${rate}&p=erekir&use.${unit}=${block}-fabricator%3A${unit}`);
    assert.equal(copies, 5);
    assert.equal(tiled.lay.ports.products[unit].outlets.length, 5);
    for (const [res, ps] of Object.entries(lay.ports.items)) {
      const combined = tiled.lay.ports.items[res];
      assert.equal(combined.length, 1);
      assert.equal(combined[0].rate, copies * ps[0].rate);
      assert.ok(combined[0].rate * 6 / 5 <= 15);
    }
  }
});

const horizonHash = 'horizon=0.4&p=serpulo&use.horizon=additive-reconstructor%3Ahorizon';

test('Horizon combines into one reproducible schematic with full-rate feeds and clear exits', async () => {
  const data = JSON.parse(readFileSync(new URL('./fixtures/horizon-data.json', import.meta.url)));
  const get = calculator(data);
  const { copies, lay, bytes } = await get(horizonHash);
  assert.equal(copies, 1);
  assert.ok(lay.width <= 64 && lay.height <= 64 && lay.width * lay.height <= 7 * 14 * 10);
  assert.ok(!lay.tiles.some(t => t.block === 'phase-conveyor'));
  assert.deepEqual(Buffer.from(bytes), Buffer.from((await get(horizonHash)).bytes));
  const { items, products } = lay.ports;
  for (const [item, total] of [['coal', 54], ['sand', 44]]) {
    assert.ok(items[item].every(p => p.rate <= 11));
    assert.equal(items[item].reduce((sum, p) => sum + p.rate, 0), total);
  }
  const { rate, outlets } = products.horizon;
  assert.equal(rate, .4);
  assert.equal(outlets.length, 8);
  for (const outlet of outlets) {
    assert.equal(outlet.rate, rate / outlets.length);
    assert.equal(outlet.side, 'north');
    assert.equal(outlet.mark[1], lay.height - 1);
  }
});

test('without combine Horizon keeps its compact individual layout and tiles eight copies on capped inputs', async () => {
  const data = JSON.parse(readFileSync(new URL('./fixtures/horizon-data.json', import.meta.url)));
  const { copies, tiled } = await calculator(data, null, `(() => {
    const factory = Blueprint.factory;
    Blueprint.factory = (plan, options) => factory(plan, { ...options, combine: false });
    return factoryBlueprint(nodes);
  })()`)(horizonHash);
  assert.equal(copies, 7);
  assert.equal(tiled.copies, 8);
  const { items, products, excesses } = tiled.lay.ports;
  assert.deepEqual(Array.from(items.coal, p => Math.round(p.rate * 1e9) / 1e9), [30, 24]);
  assert.deepEqual(Array.from(items.sand, p => p.rate), [30, 14]);
  assert.equal(products.horizon.outlets.length, 8);
  assert.equal(products.horizon.rate, .4);
  assert.equal(excesses.length, 0);
});

test('a smaller standalone copy does not hide a working alternate tiled layout', async () => {
  const data = JSON.parse(readFileSync(new URL('./fixtures/erekir-mixed-data.json', import.meta.url)));
  const { copies, lay, tiled } = await calculator(data)('silicon=3&oxide=3&raw=water&p=erekir');
  assert.equal(copies, 3);
  assert.ok(lay.width * lay.height * copies < 480);
  assert.equal(tiled.copies, 2);
  assert.equal(tiled.lay.ports.products.oxide.outlets.length, 2);
  assert.equal(tiled.lay.ports.products.oxide.rate, 3);
});

test('cryofluid keeps crafting internally for unit chains unless marked raw or imported', async () => {
  const cryo = {
    resources: Object.fromEntries(['cryofluid', 'water', 'titanium', 'dagger', 'scepter'].map((name, id) =>
      [name, { id, name, planets: ['serpulo'], type: id < 2 ? 'liquid' : id < 3 ? 'item' : 'unit' }])),
    blocks: Object.fromEntries(['cryofluid-mixer', 'ground-factory', 'exponential-reconstructor', 'water-extractor'].map(name =>
      [name, { name, size: name === 'exponential-reconstructor' ? 7 : 3 }])),
    recipes: [
      { key: 'water-extractor', block: 'water-extractor', kind: 'drill', inputs: {}, outputs: { water: 6.6 } },
      { key: 'cryofluid-mixer', block: 'cryofluid-mixer', kind: 'craft', inputs: { water: 12, titanium: 0.5 }, outputs: { cryofluid: 12 } },
      { key: 'dagger', block: 'ground-factory', unitMode: 'factory', kind: 'unit', inputs: {}, outputs: { dagger: 1 / 15 } },
      { key: 'scepter', block: 'exponential-reconstructor', unitMode: 'upgrade', kind: 'unit', inputs: { dagger: 1 / 90, cryofluid: 1 }, outputs: { scepter: 1 / 90 } }
    ].map(r => ({ ...r, power: 1, planets: ['serpulo'] }))
  };
  const stages = calculator(cryo, undefined, 'factoryStages(nodes)');
  const hasMixer = res => res.stages.some(s => s.block === 'cryofluid-mixer');
  assert.ok(hasMixer(await stages('scepter=0.5&u=min&p=serpulo&use.cryofluid=cryofluid-mixer')));
  assert.ok(hasMixer(await stages('scepter=0.5&u=min&p=serpulo&imp=cryofluid')));
  assert.ok(!hasMixer(await stages('scepter=0.5&u=min&p=serpulo&raw=cryofluid')));
});

test('vault=1 routes raw item inlets through a vault with configured unloaders', async () => {
  const bp = await calculator(data)('cryofluid=12&raw=water,titanium&vault=1&p=serpulo');
  assert.ok(!bp.why?.length);
  assert.equal(bp.copies, 1);
  assert.equal(Object.keys(bp.lay.ports.items).length, 0);
  assert.equal(bp.lay.ports.inputVaults.length, 1);
  assert.equal(bp.lay.ports.inputVaults[0].items.titanium, 0.5);
  assert.ok(bp.lay.tiles.some(t => t.block === 'vault'));
  assert.ok(bp.lay.tiles.some(t => t.block === 'unloader' && t.config?.item === 'titanium'));
});

test('overdriven unit chains above 400 units/s internal cryofluid peak still produce a blueprint', async () => {
  const od = { key: 'overdrive-dome', block: 'overdrive-dome', name: 'Overdrive Dome', size: 3, mult: 2.5,
    effective: (60 * 2.5 + 1) / 61, power: 600, fuel: {}, range: 25, planets: ['serpulo'] };
  const unitData = {
    resources: Object.fromEntries(['water', 'titanium', 'cryofluid', 'dagger', 'reign'].map((name, id) =>
      [name, { id, name, planets: ['serpulo'], type: id === 0 || id === 2 ? 'liquid' : id === 1 ? 'item' : 'unit' }])),
    blocks: {
      'cryofluid-mixer': { name: 'Cryofluid Mixer', size: 2, power: 60 },
      'ground-factory': { name: 'Ground Factory', size: 3, power: 72 },
      'tetrative-reconstructor': { name: 'Tetrative Reconstructor', size: 9, power: 1500 },
      'overdrive-dome': { name: 'Overdrive Dome', size: 3, power: 600 }
    },
    recipes: [
      { key: 'cryofluid-mixer', block: 'cryofluid-mixer', kind: 'craft', inputs: { water: 12, titanium: 0.5 }, outputs: { cryofluid: 12 }, power: 60, planets: ['serpulo'] },
      { key: 'dagger', block: 'ground-factory', unitMode: 'factory', kind: 'unit', inputs: {}, outputs: { dagger: 1 / 15 }, power: 72, planets: ['serpulo'] },
      { key: 'reign', block: 'tetrative-reconstructor', unitMode: 'upgrade', kind: 'unit', inputs: { dagger: 1 / 240, cryofluid: 180 }, outputs: { reign: 1 / 240 }, power: 1500, planets: ['serpulo'] }
    ],
    overdrive: [od]
  };
  const bp = await calculator(unitData)('reign=0.001&raw=water,titanium&od=overdrive-dome&p=serpulo');
  assert.ok(!bp.why?.length, bp.why?.join('; '));
  assert.ok(bp.bytes?.length > 0);
  assert.equal(bp.lay.ports.overdrive.mult, 2.5);
  assert.ok(bp.lay.tiles.some(t => t.block === 'tetrative-reconstructor'));
  assert.ok(bp.lay.tiles.some(t => t.block === 'cryofluid-mixer'));
});

test('nx=1 under overdrive falls back to phase-banked lanes when collection exceeds 11 items/s', async () => {
  const od = { key: 'overdrive-dome', block: 'overdrive-dome', name: 'Overdrive Dome', size: 3, mult: 2.5,
    effective: (60 * 2.5 + 1) / 61, power: 600, fuel: { 'phase-fabric': 0.2, silicon: 0.2 }, range: 25, planets: ['serpulo'] };
  const crucibleData = {
    resources: Object.fromEntries(['coal', 'sand', 'pyratite', 'silicon', 'phase-fabric'].map((name, id) =>
      [name, { id, name, type: 'item', planets: ['serpulo'] }])),
    blocks: {
      'silicon-crucible': { name: 'Silicon Crucible', size: 3, power: 240 },
      'overdrive-dome': { name: 'Overdrive Dome', size: 3, power: 600 }
    },
    recipes: [
      { key: 'silicon-crucible', block: 'silicon-crucible', kind: 'craft',
        inputs: { coal: 4 / 1.5, sand: 6 / 1.5, pyratite: 1 / 1.5 }, outputs: { silicon: 8 / 1.5 }, power: 240, planets: ['serpulo'] }
    ],
    overdrive: [od]
  };
  const bp = await calculator(crucibleData)('silicon=12&raw=coal,sand,pyratite&od=overdrive-dome&nx=1&p=serpulo');
  assert.ok(!bp.why?.length, bp.why?.join('; '));
  assert.ok(bp.bytes?.length > 0);
  assert.equal(bp.lay.ports.excess, null);
  assert.ok(bp.lay.tiles.some(t => t.block === 'phase-conveyor'));
});

test('minimizePhases downgrades low-rate chains on multi-copy phase layouts without losing throughput', async () => {
  const siliconData = {
    resources: Object.fromEntries(['coal', 'sand', 'silicon'].map((name, id) =>
      [name, { id, name, type: 'item', planets: ['serpulo'] }])),
    blocks: {
      'silicon-smelter': { name: 'Silicon Smelter', size: 2, power: 30 }
    },
    recipes: [
      { key: 'silicon-smelter', block: 'silicon-smelter', kind: 'craft',
        inputs: { coal: 1.5, sand: 3 }, outputs: { silicon: 1.5 }, power: 30, planets: ['serpulo'] }
    ],
    overdrive: []
  };
  const bp = await calculator(siliconData)('silicon=15&raw=coal,sand&p=serpulo');
  assert.ok(!bp.why?.length, bp.why?.join('; '));
  const phases = bp.lay.tiles.filter(t => t.block === 'phase-conveyor').length;
  const bridges = bp.lay.tiles.filter(t => t.block === 'bridge-conveyor').length;
  assert.ok(bridges > 0, 'expected low-rate phase chains to downgrade to bridge-conveyor');
  assert.ok(phases <= 24, `expected reduced phase-conveyor count, got ${phases}`);
});

test('nx=1 folded banked lanes prefer regular bridges and downgrade <=11/s hops', async () => {
  const plastData = {
    resources: Object.fromEntries(['water', 'spore-pod', 'oil', 'titanium', 'plastanium'].map((name, id) =>
      [name, { id, name, type: id === 0 || id === 2 ? 'liquid' : 'item', planets: ['serpulo'] }])),
    blocks: {
      'cultivator': { name: 'Cultivator', size: 2, power: 80 },
      'spore-press': { name: 'Spore Press', size: 2, power: 42 },
      'plastanium-compressor': { name: 'Plastanium Compressor', size: 2, power: 180 }
    },
    recipes: [
      { key: 'cultivator', block: 'cultivator', kind: 'craft',
        inputs: { water: 18 }, outputs: { 'spore-pod': 1 / 1.4 }, power: 80, planets: ['serpulo'] },
      { key: 'spore-press', block: 'spore-press', kind: 'craft',
        inputs: { 'spore-pod': 3 }, outputs: { oil: 18 }, power: 42, planets: ['serpulo'] },
      { key: 'plastanium-compressor', block: 'plastanium-compressor', kind: 'craft',
        inputs: { titanium: 2, oil: 15 }, outputs: { plastanium: 1 }, power: 180, planets: ['serpulo'] }
    ],
    overdrive: []
  };
  const bp = await calculator(plastData)('plastanium=2&raw=water,titanium&nx=1&p=serpulo');
  assert.ok(!bp.why?.length, bp.why?.join('; '));
  const phases = bp.lay.tiles.filter(t => t.block === 'phase-conveyor').length;
  const bridges = bp.lay.tiles.filter(t => t.block === 'bridge-conveyor').length;
  assert.ok(bridges > 0, 'expected bridge-conveyor relays in place of phase-conveyor');
  assert.ok(phases <= 2, `expected <= 2 phase-conveyors, got ${phases}`);
});

test('drills are counted by the ore tiles they cover and step one tile at a time', async () => {
  const drill = {
    resources: { copper: { id: 0, name: 'Copper', type: 'item', planets: ['serpulo'] } },
    blocks: { 'mechanical-drill': { name: 'Mechanical Drill', size: 2 } },
    recipes: [{ key: 'md', block: 'mechanical-drill', kind: 'drill', tiles: 4, inputs: {}, outputs: { copper: 0.26 }, power: 0, planets: ['serpulo'] }]
  };
  const view = calculator(drill, undefined, '({ row: nodeHtml(compute().nodes[0]), flow: flowHtml(compute().nodes) })');
  const partial = await view('copper=1&p=serpulo'); // 3.85 drills = 15.38 tiles
  assert.match(partial.row, /data-bn="4"[^>]*exactly 16 ore tiles"><b>16 tiles<\/b>/);
  assert.match(partial.row, /\(15\.38\)/);
  assert.match(partial.flow, /<b>16 tiles<\/b>/);
  const whole = await view('copper=1.04&p=serpulo'); // exactly 16 tiles
  assert.match(whole.row, /data-bn="3\.75"[\s\S]*<b>16 tiles<\/b>[\s\S]*data-bn="4\.25"/);
});

test('floor pumps are counted by the liquid tiles they cover', async () => {
  const pump = {
    resources: { water: { id: 0, name: 'Water', type: 'liquid', planets: ['serpulo'] } },
    blocks: { 'rotary-pump': { name: 'Rotary Pump', size: 2 } },
    recipes: [{ key: 'rp', block: 'rotary-pump', kind: 'pump', tiles: 4, inputs: {}, outputs: { water: 48 }, power: 0, planets: ['serpulo'] }]
  };
  const row = await calculator(pump, undefined, 'nodeHtml(compute().nodes[0])')('water=100&p=serpulo'); // 2.08 pumps = 8.33 tiles
  assert.match(row, /exactly 9 liquid tiles"><b>9 tiles<\/b>/);
});
