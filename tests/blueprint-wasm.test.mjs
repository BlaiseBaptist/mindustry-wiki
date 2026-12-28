import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import vm from 'node:vm';
import { calculator } from './blueprint-calculator.mjs';

const wasm = new URL('../packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm', import.meta.url);
const resources = Object.fromEntries(['coal', 'sand', 'silicon'].map((name, id) =>
  [name, { id, name, type: 'item', planets: ['serpulo'] }]));
const blocks = { 'silicon-smelter': { name: 'Silicon Smelter', size: 2, power: 30 } };
const recipes = [{ key: 'silicon-smelter', block: 'silicon-smelter', kind: 'craft', inputs: { coal: 1.5, sand: 3 }, outputs: { silicon: 1.5 }, power: 30, planets: ['serpulo'] }];

test('WASM calculator makes and encodes a factory', { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
  const generate = calculator({ resources, blocks, recipes }, undefined, undefined, { backend: 'wasm' });
  const bp = await generate('silicon=1.5&p=serpulo');
  assert.ok(bp.lay, JSON.stringify(bp.why));
  assert.ok(bp.lay.tiles.some(t => t.block === 'silicon-smelter'));
  assert.equal(Buffer.from(bp.bytes.subarray(0, 4)).toString(), 'msch');
  const repeated = await generate('silicon=1.5&p=serpulo');
  assert.deepEqual(Buffer.from(repeated.bytes), Buffer.from(bp.bytes));
});

const gameData = (process.env.SITE ?? 'build/site') + '/calc/data.json';
test('surge banks make their own silicon and take one part-full inlet per raw item in both outlet modes', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const inputs = { coal: 3, sand: 6, copper: 3, lead: 4, titanium: 2 };
  for (const [rate, maxTiles] of [[16, 616], [24, 924], [45, 1540]]) {
    for (const mode of ['', '&nx=1']) {
      const name = `surge-alloy=${rate}${mode}`;
      const { copies, lay } = await generate(`surge-alloy=${rate}&p=serpulo${mode}`);
      assert.ok(lay.width * lay.height * copies <= maxTiles, name);
      const { items, products, excess } = lay.ports;
      assert.equal(excess, null, name);
      assert.ok(Math.abs(products['surge-alloy'].rate * copies - rate) < 1e-9, name);
      assert.deepEqual(Object.keys(items).sort(), Object.keys(inputs).sort(), name);
      for (const [item, factor] of Object.entries(inputs)) {
        // One inlet each. Only a copy that needs more than a full link of sand has a second one.
        const need = rate * factor / copies;
        assert.equal(items[item].length, need > 30 + 1e-9 ? 2 : 1, `${name} ${item}`);
        assert.ok(items[item].filter(p => p.rate < 30 - 1e-9).length <= 1, `${name} ${item}`);
        assert.ok(items[item].every(p => p.rate <= 30 + 1e-9), `${name} ${item}`);
        assert.ok(Math.abs(items[item].reduce((s, p) => s + p.rate, 0) - need) < 1e-9, `${name} ${item}`);
      }
      const count = block => lay.tiles.filter(t => t.block === block).length;
      assert.ok(count('surge-smelter') * 0.8 >= rate / copies - 1e-9, name);
      assert.ok(count('silicon-smelter') * 1.5 >= 3 * rate / copies - 1e-9, name);
    }
  }
  const fallback = await generate('surge-alloy=11&p=serpulo&nx=1');
  assert.equal(fallback.tiled.lay.ports.excess, null);
  assert.ok(Math.abs(fallback.tiled.lay.ports.products['surge-alloy'].rate - 11) < 1e-9);
});

// A copy may repeat an inlet for one item only where the extra inlets run full.
function enterOnce(lay, name) {
  for (const [item, ports] of Object.entries(lay.ports.items)) {
    const partial = [ports].flat().filter(p => p.rate < 30 - 1e-6);
    assert.ok(partial.length <= 1, `${name}: ${partial.length} part-full ${item} inlets`);
  }
}
const supplied = ports => [ports].flat().reduce((sum, p) => sum + p.rate, 0);

test('T5 units on supplied cryofluid meter one inlet per item at the requested rate', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [unit, perMinute] of [['reign', 0.4], ['reign', 0.53], ['toxopid', 0.75], ['reign', 0.91]]) {
    const name = `${unit}=${perMinute}`;
    const { copies, lay } = await generate(`${name}&p=serpulo&u=min&raw=cryofluid`);
    assert.ok(lay, name);
    enterOnce(lay, name);
    const { products, items, liquids } = lay.ports;
    assert.deepEqual(Object.keys(items).sort(), ['coal', 'copper', 'lead', 'sand', 'thorium', 'titanium'], name);
    assert.deepEqual(Object.keys(liquids).sort(), ['cryofluid', 'oil'], name);
    const rate = perMinute / 60 / copies;
    // Copper and thorium only go into the T5's surge alloy and phase fabric. The cryofluid cools a T4 and a T5.
    for (const [ports, each] of [[products[unit], 1], [items.copper, 1500], [items.thorium, 1400],
      // Coolant inlets carry 12% to spare.
      [liquids.cryofluid, (180 * 240 + 60 * 90) * 1.12]]) {
      assert.ok(Math.abs(supplied(ports) - rate * each) < 1e-9 * each, `${name}: ${supplied(ports)} for ${rate * each}`);
    }
    // A T5 takes at least 240 s per unit, so the copies have to cover the rate between them.
    const t5 = lay.tiles.filter(t => t.block === 'tetrative-reconstructor').length;
    assert.ok(t5 / 240 >= rate, `${name}: ${t5} T5 per copy`);
  }
});

test('self-cooled T5 units come from one 29x27 block with one part-full inlet per item', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const data = JSON.parse(readFileSync(gameData));
  const generate = calculator(data, undefined, undefined, { backend: 'wasm' });
  for (const [unit, perMinute, copies] of [
    ['reign', 0.2, 2], ['reign', 0.5, 3], ['corvus', 0.75, 5], ['eclipse', 1.25, 7], ['oct', 2, 12],
    ['navanax', 4, 23], ['omura', 5, 28], ['toxopid', 5, 28]
  ]) {
    const { copies: placed, lay } = await generate(`${unit}=${perMinute}&p=serpulo&u=min`);
    const name = `${unit}=${perMinute}`;
    // Each block is rated for at most 0.18 units a minute.
    assert.equal(placed, copies, name);
    assert.ok(perMinute / copies <= 0.18, name);
    assert.deepEqual([lay.width, lay.height], [29, 27], name);
    enterOnce(lay, name);
    const { products, items, liquids } = lay.ports;
    const rate = perMinute / 60 / copies;
    for (const [ports, each] of [[products[unit], 1], [items.copper, 1500], [items.thorium, 1400]]) {
      assert.ok(Math.abs(supplied(ports) - rate * each) < 1e-9 * each, `${name}: ${supplied(ports)} for ${rate * each}`);
    }
    // Only oil comes from outside. Water and cryofluid stay within the schematic.
    assert.deepEqual(Object.keys(liquids), ['oil'], name);
    const made = (block, liquid, each) => {
      const n = lay.tiles.filter(t => t.block === block).length * each;
      const need = rate * (180 * 240 + 60 * 90);
      assert.ok(n >= need, `${name}: ${n} ${liquid}/s for ${need}`);
    };
    made('water-extractor', 'water', 6.6);
    made('cryofluid-mixer', 'cryofluid', 12);

    const board = new Map();
    for (const t of lay.tiles) {
      const size = data.blocks[t.block]?.size ?? { vault: 3, container: 2, 'payload-router': 3, 'payload-conveyor': 3 }[t.block] ?? 1;
      const low = (size - 1) >> 1;
      for (let x = 0; x < size; x++) for (let y = 0; y < size; y++) {
        const key = `${t.x - low + x},${t.y - low + y}`;
        assert.ok(!board.has(key), `${name}: overlap at ${key}`);
        board.set(key, t);
      }
    }
    // Every mixer touches something that hands it titanium.
    for (const t of lay.tiles.filter(t => t.block === 'cryofluid-mixer')) {
      const near = [[0, -1], [1, -1], [0, 2], [1, 2], [-1, 0], [-1, 1], [2, 0], [2, 1]]
        .map(([x, y]) => board.get(`${t.x + x},${t.y + y}`)?.block).filter(Boolean);
      assert.ok(near.some(b => b === 'unloader' || b.endsWith('conveyor')), `${name}: mixer at ${t.x},${t.y} beside ${near}`);
    }
  }
});

test('the worker renders a high-rate factory from the calculator hash without the JS generator',
  { skip: !existsSync(wasm) && 'build blueprint WASM first', timeout: 15000 }, async () => {
    const { promise, resolve } = Promise.withResolvers();
    const context = vm.createContext({
      location: { search: '?v=test' }, console, URLSearchParams, TextEncoder, TextDecoder, btoa,
      fetch: async url => {
        if (url === '/assets/blueprint.wasm?v=test') return new Response(readFileSync(wasm));
        assert.equal(url, '/calc/data.json');
        return Response.json({ resources, blocks, recipes });
      },
      postMessage: result => resolve(structuredClone(result)),
      importScripts: url => {
        const filename = new URL(url, 'https://example.org').pathname.split('/').pop();
        return vm.runInContext(readFileSync(new URL('../gen/' + filename, import.meta.url), 'utf8'), context, { filename });
      }
    });
    context.self = context;
    context.importScripts('/assets/blueprint-worker.js');
    await context.onmessage({ data: { hash: '#silicon=123.75&p=serpulo' } });
    const bp = await promise;
    assert.ok(bp.lay, JSON.stringify(bp.why ?? bp.error));
    assert.ok(bp.busMax > 0);
    // A tiny standalone smelter would need 83 placements for the same rate.
    assert.equal(bp.copies, 1);
    assert.ok(bp.width <= 64 && bp.height <= 64);
    const silicon = bp.ports.products.silicon;
    assert.equal(silicon.rate, 123.75);
    assert.deepEqual(silicon.outlets.map(p => p.rate), [30, 30, 30, 30, 3.75]);
    assert.equal(Buffer.from(bp.b64, 'base64').subarray(0, 4).toString(), 'msch');
  });

test('oversized Serpulo vault layouts split without dropping vaults or output',
  { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
    const bp = await calculator({ resources, blocks, recipes }, undefined, undefined, { backend: 'wasm' })(
      'silicon=120&p=serpulo&vault=1');
    assert.ok(bp.lay, JSON.stringify(bp.why));
    assert.ok(bp.lay.width <= 64 && bp.lay.height <= 64);
    assert.ok(bp.lay.ports.inputVaults.length > 0);
    assert.ok(bp.lay.tiles.some(t => t.block === 'unloader'));
    assert.equal(bp.lay.ports.products.silicon.rate * bp.copies, 120);
  });

test('high-rate melters recover when the first power grid cannot connect',
  { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
    const planets = ['serpulo'];
    const data = {
      resources: { scrap: { id: 0, name: 'Scrap', type: 'item', planets },
        slag: { id: 1, name: 'Slag', type: 'liquid', planets } },
      blocks: { melter: { name: 'Melter', size: 1, power: 60 } },
      recipes: [{ key: 'melter', block: 'melter', kind: 'craft', inputs: { scrap: 6 },
        outputs: { slag: 12 }, power: 60, craftSeconds: 1 / 6, liquidCapacity: 10, planets }]
    };
    const bp = await calculator(data, undefined, undefined, { backend: 'wasm' })(
      'slag=900&p=serpulo&use.slag=melter');
    assert.ok(bp.lay, JSON.stringify(bp.why));
    assert.ok(bp.lay.ports.node);
    assert.equal(bp.lay.ports.products.slag.rate * bp.copies, 900);
  });

const calcData = new URL('../build/site/calc/data.json', import.meta.url);
test('compact T5 factories retain their payload chain, cooling choice and aggregate rate',
  { skip: !(existsSync(wasm) && existsSync(calcData)) && 'build site and blueprint WASM first' }, async () => {
    const data = JSON.parse(readFileSync(calcData, 'utf8'));
    for (const [unit, option, budget] of [
      ['corvus', '', 24000],
      ['reign', '&od=overdrive-dome', 15000],
      ['omura', '&raw=cryofluid', 16000]
    ]) {
      const bp = await calculator(data, undefined, undefined, { backend: 'wasm' })(
        unit + '=2&p=serpulo&u=min' + option);
      assert.ok(bp.lay, JSON.stringify(bp.why));
      const { tiles, ports, width, height } = bp.lay;
      assert.ok(width * height * bp.copies <= budget, unit);
      assert.ok(Math.abs(ports.products[unit].rate * bp.copies * 60 - 2) < 1e-9, unit);
      // Strips share the lower tiers between several T5s, so count tiers rather than blocks.
      assert.equal(new Set(tiles.map(t => t.block).filter(b => b.endsWith('-reconstructor'))).size, 4);
      assert.equal(tiles.some(t => t.block === 'cryofluid-mixer'), !option.includes('raw='));
      assert.equal(tiles.some(t => t.block === 'overdrive-dome'), option.includes('od='));
    }
  });

test('T4 factories bring each raw item in through one inlet at every rate',
  { skip: !(existsSync(wasm) && existsSync(calcData)) && 'build site and blueprint WASM first' }, async () => {
    const data = JSON.parse(readFileSync(calcData, 'utf8'));
    const generate = calculator(data, undefined, undefined, { backend: 'wasm' });
    for (const [unit, rate, copies, size] of [['scepter', .4, 1, 342], ['quad', 1.25, 2, 378],
      ['arkyid', 1, 2, 342], ['sei', 6, 10, 378], ['vela', .625, 1, 378], ['antumbra', 1, 2, 342], ['aegires', 1.25, 2, 378]]) {
      const bp = await generate(`${unit}=${rate}&p=serpulo&u=min`);
      assert.ok(bp.lay, JSON.stringify(bp.why));
      const { tiles, ports, width, height } = bp.lay, name = `${unit}=${rate}`;
      assert.equal(bp.copies, copies, name);
      assert.ok(width * height <= size, name);
      assert.ok(Math.abs(ports.products[unit].rate * copies * 60 - rate) < 1e-9, name);
      for (const tier of ['additive', 'multiplicative', 'exponential']) {
        assert.equal(tiles.filter(t => t.block === `${tier}-reconstructor`).length, 1, name);
      }
      assert.ok(Object.keys(ports.items).every(item => ['coal', 'sand', 'lead', 'titanium'].includes(item)), name);
      for (const [item, inlets] of Object.entries(ports.items)) {
        assert.ok(inlets.filter(p => Math.abs(p.rate - 30) > 1e-9).length <= 1, `${name}: ${item} has several part-full inlets`);
      }
      // Coal meters the units: 850 + 130 + 40 silicon, the starter's silicon and coal, and 80 for graphite.
      const coal = ports.items.coal.reduce((sum, p) => sum + p.rate, 0) * 60 * copies / rate;
      const starter = { scepter: 10, quad: 30, arkyid: 8 + 10, sei: 20, vela: 30, antumbra: 15, aegires: 15 }[unit];
      assert.ok(Math.abs(coal - (850 + 130 + 40 + starter + 80)) < 1e-6, `${name}: ${coal}`);
    }
  });

test('tiled exports of shrunk layouts join the copies as they were before shrinking',
  { skip: !(existsSync(wasm) && existsSync(calcData)) && 'build site and blueprint WASM first' }, async () => {
    const data = JSON.parse(readFileSync(calcData, 'utf8'));
    // Shrunk copies carried sand into silicon (fuel-silicon) or lost power (pyratite) at the seam.
    for (const hash of ['silicon=12.5&p=serpulo&od=overdrive-dome&odf=1']) {
      const { bp, joined, loose } = await calculator(data, undefined, `(async () => {
        const bp = await factoryBlueprint(nodes);
        const { tileFrom } = bp.lay, copies = Math.max(2, bp.copies);
        return { bp, joined: Blueprint.tileCopies(bp.lay, copies), loose: tileFrom && Blueprint.tileCopies(tileFrom, copies) };
      })()`, { backend: 'wasm' })(hash);
      const { tileFrom, width, height } = bp.lay;
      assert.ok(tileFrom && width * height < tileFrom.width * tileFrom.height, hash);
      assert.ok(joined, hash);
      assert.equal(JSON.stringify(joined.tiles), JSON.stringify(loose.tiles), hash);
      if (bp.tiled?.copies === bp.copies) assert.equal(JSON.stringify(bp.tiled.lay.tiles), JSON.stringify(joined.tiles), hash);
    }
  });

test('hub, bank and cryofluid layouts bring each item in through one part-full inlet',
  { skip: !(existsSync(wasm) && existsSync(calcData)) && 'build site and blueprint WASM first' }, async () => {
    const generate = calculator(JSON.parse(readFileSync(calcData, 'utf8')), undefined, undefined, { backend: 'wasm' });
    for (const hash of ['pyratite=36&p=serpulo', 'metaglass=24&p=serpulo', 'silicon=24&p=serpulo&nx=1', 'cryofluid=180&p=serpulo&raw=water']) {
      const bp = await generate(hash);
      for (const [item, ports] of Object.entries(bp.lay.ports.items)) {
        assert.ok(ports.filter(p => p.rate < 30 - 1e-6).length <= 1, `${hash}: ${item}`);
      }
    }
  });

test('pyratite rows take each raw item through one inlet and stay small', {
  skip: !(existsSync(wasm) && existsSync(calcData)) && 'build site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(calcData, 'utf8')), undefined, undefined, { backend: 'wasm' });
  const { lay, copies } = await generate('pyratite=90&p=serpulo');
  assert.ok(lay.width * lay.height * copies <= 825);
  for (const ports of Object.values(lay.ports.items)) assert.equal(ports.length, 1);
});

test('kiln rows press glass from one lead and one sand inlet in under half the old tiles', {
  skip: !(existsSync(wasm) && existsSync(calcData)) && 'build site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(calcData, 'utf8')), undefined, undefined, { backend: 'wasm' });
  for (const [rate, tiles] of [[20, 70], [24, 80]]) {
    const { lay, copies } = await generate(`metaglass=${rate}&p=serpulo`);
    assert.ok(lay.width * lay.height * copies <= tiles, `${rate}`);
    for (const ports of Object.values(lay.ports.items)) assert.equal(ports.length, 1);
  }
});

test('T5 modules needing two copies still offer one tiled export',
  { skip: !(existsSync(wasm) && existsSync(calcData)) && 'build site and blueprint WASM first' }, async () => {
    const generate = calculator(JSON.parse(readFileSync(calcData, 'utf8')), undefined, undefined, { backend: 'wasm' });
    for (const unit of ['reign', 'toxopid']) {
      const bp = await generate(`${unit}=0.25&p=serpulo&u=min&raw=cryofluid`);
      assert.equal(bp.copies, 2);
      assert.equal(bp.tiled?.copies, 2);
      assert.ok(Math.abs(bp.tiled.lay.ports.products[unit].rate * 60 - 0.25) < 1e-9);
    }
  });

test('phase fabric keeps spare weavers where rows get unlike sand, with one part-full inlet per item', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const rate of [5.95, 11.7, 11.9, 23.7, 35, 77.7]) {
    const { lay, copies } = await generate(`phase-fabric=${rate}&p=serpulo`);
    const weavers = lay.tiles.filter(t => t.block === 'phase-weaver').length;
    const load = rate / copies / (weavers / 2);
    assert.ok(load < 0.95 || load > 1 - 1e-9, `${rate}: weavers at ${load}`);
    enterOnce(lay, `phase-fabric=${rate}`);
  }
  for (const hash of ['phase-fabric=20&silicon=20', 'phase-fabric=5&silicon=2', 'phase-fabric=45&graphite=60']) {
    enterOnce((await generate(hash + '&p=serpulo')).lay, hash);
  }
});

test('a domed T4 module is left to rates that fill its glass stock within an hour or so', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const glassVaults = async rate => (await generate(`scepter=${rate}&p=serpulo&u=min&od=overdrive-dome`)).lay
    .tiles.filter(t => t.block === 'vault').length;
  assert.equal(await glassVaults(0.05), 0);
  assert.ok(await glassVaults(0.5) > 0);
});

test('joined T5 copies keep every node and powered block in one power grid', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const hash of ['reign=0.2&p=serpulo&u=min&raw=cryofluid', 'toxopid=0.25&p=serpulo&u=min&raw=cryofluid']) {
    const { tiled } = await generate(hash);
    assert.equal(tiled?.copies, 2, hash);
    const { tiles, ports } = tiled.lay;
    const near = new Map();
    const link = (a, b) => near.set(a, [...near.get(a) ?? [], b]);
    for (const t of tiles) for (const [dx, dy] of /^power-node/.test(t.block) ? t.config?.links ?? [] : []) {
      const a = `${t.x},${t.y}`, b = `${t.x + dx},${t.y + dy}`;
      link(a, b);
      link(b, a);
    }
    const queue = [ports.node.join(',')], seen = new Set(queue);
    for (const at of queue) for (const next of near.get(at)) if (!seen.has(next)) { seen.add(next); queue.push(next); }
    assert.equal(seen.size, near.size, hash);
    for (const p of ports.powered) assert.ok(seen.has(p.join(',')), `${hash}: no power at ${p}`);
  }
});

test('WASM tileCopies and packInlets join power-node-large grids across copies',
  { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
    const lay = {
      width: 6,
      height: 6,
      tiles: [
        { block: 'silicon-smelter', x: 2, y: 2, rot: 0, size: 2 },
        { block: 'conveyor', x: 4, y: 2, rot: 0, size: 1 },
        { block: 'phase-conveyor', x: 1, y: 2, rot: 0, size: 1, config: { point: [1, 0] } },
        { block: 'power-node-large', x: 2, y: 0, rot: 0, size: 2, config: { links: [[-1, 2], [0, 2]] } }
      ],
      ports: {
        items: { sand: [{ at: [1, 2], rate: 12, from: 'west', block: 'phase-conveyor' }] },
        liquids: {},
        products: { silicon: { at: [4, 2], mark: [4, 2], side: 'east', kind: 'item', rate: 6 } },
        excess: null,
        node: [2, 0],
        powered: [[1, 2], [2, 2]],
        byproducts: [],
        seeds: []
      },
      phase: true,
      rows: []
    };
    const tiled = await calculator({ resources, blocks, recipes }, undefined, `(() => {
      return Blueprint.tileCopies(${JSON.stringify(lay)}, 3, { pitches: [1] });
    })()`, { backend: 'wasm' })('silicon=1.5&p=serpulo');
    assert.ok(tiled, 'expected tiled layout');
    const nodes = tiled.tiles.filter(t => t.block === 'power-node' || t.block === 'power-node-large');
    const byPos = new Map(tiled.tiles.map(t => [`${t.x},${t.y}`, t]));
    const seen = new Set();
    const queue = [byPos.get(tiled.ports.node.join(','))];
    while (queue.length) {
      const cur = queue.shift();
      const k = `${cur.x},${cur.y}`;
      if (seen.has(k)) continue;
      seen.add(k);
      for (const [dx, dy] of cur.config?.links ?? []) {
        const nb = byPos.get(`${cur.x + dx},${cur.y + dy}`);
        if (nb) queue.push(nb);
      }
    }
    for (const n of nodes) assert.ok(seen.has(`${n.x},${n.y}`), `unlinked node at ${n.x},${n.y}`);
    for (const p of tiled.ports.powered) assert.ok(seen.has(p.join(',')), `unpowered tile at ${p.join(',')}`);
  });

test('WASM minimizePhases does not downgrade a multi-feed merge phase-conveyor into a belt',
  { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
    const resNames = ['coal', 'sand', 'lead', 'titanium', 'silicon', 'graphite', 'metaglass', 'dagger', 'mace', 'fortress'];
    const uRes = Object.fromEntries(resNames.map((name, id) => [name, {
      id, name, type: id >= 7 ? 'unit' : 'item', planets: ['serpulo']
    }]));
    const uBlocks = {
      'silicon-smelter': { name: 'Silicon Smelter', size: 2, power: 30 },
      'graphite-press': { name: 'Graphite Press', size: 2, power: 0 },
      'kiln': { name: 'Kiln', size: 2, power: 30 },
      'ground-factory': { name: 'Ground Factory', size: 3, power: 72 },
      'additive-reconstructor': { name: 'Additive Reconstructor', size: 3, power: 180 },
      'multiplicative-reconstructor': { name: 'Multiplicative Reconstructor', size: 5, power: 360 }
    };
    const uRecipes = [
      { key: 'silicon-smelter', block: 'silicon-smelter', kind: 'craft', inputs: { coal: 1.5, sand: 3 }, outputs: { silicon: 1.5 }, power: 30, planets: ['serpulo'] },
      { key: 'graphite-press', block: 'graphite-press', kind: 'craft', inputs: { coal: 4 / 3 }, outputs: { graphite: 2 / 3 }, power: 0, planets: ['serpulo'] },
      { key: 'kiln', block: 'kiln', kind: 'craft', inputs: { lead: 2, sand: 2 }, outputs: { metaglass: 2 }, power: 30, planets: ['serpulo'] },
      { key: 'ground-factory:dagger', block: 'ground-factory', kind: 'unit', unitMode: 'factory', inputs: { silicon: 1, lead: 2 / 3 }, outputs: { dagger: 1 / 15 }, power: 72, planets: ['serpulo'] },
      { key: 'additive-reconstructor:mace', block: 'additive-reconstructor', kind: 'unit', unitMode: 'upgrade', inputs: { dagger: 0.1, silicon: 4, graphite: 4 }, outputs: { mace: 0.1 }, power: 180, planets: ['serpulo'] },
      { key: 'multiplicative-reconstructor:fortress', block: 'multiplicative-reconstructor', kind: 'unit', unitMode: 'upgrade', inputs: { mace: 1 / 30, silicon: 13 / 3, titanium: 8 / 3, metaglass: 4 / 3 }, outputs: { fortress: 1 / 30 }, power: 360, planets: ['serpulo'] }
    ];
    const res = await calculator({ resources: uRes, blocks: uBlocks, recipes: uRecipes, version: '160.9' }, undefined, `(() => {
      const { stages, primary, credits } = factoryStages(nodes);
      const targets = Object.fromEntries(state.targets.map(({ res, rate }) => [res, rate]));
      const p = Blueprint.plan(stages, targets, primary, credits);
      return Blueprint.factory(p, { combine: false, gameVersion: D.version });
    })()`, { backend: 'wasm' })('fortress=2&u=min&p=serpulo');
    const belts = new Set(['conveyor', 'titanium-conveyor', 'armored-conveyor']);
    const dirs = [[1, 0], [0, 1], [-1, 0], [0, -1]];
    const byPos = new Map(res.lay.tiles.map(t => [`${t.x},${t.y}`, t]));
    for (const t of res.lay.tiles) {
      if (!belts.has(t.block)) continue;
      let feeders = 0;
      for (const ps of Object.values(res.lay.ports.items)) {
        for (const p of ps) if (p.at[0] === t.x && p.at[1] === t.y) feeders++;
      }
      for (let d = 0; d < 4; d++) {
        if (d === t.rot) continue;
        const nb = byPos.get(`${t.x + dirs[d][0]},${t.y + dirs[d][1]}`);
        if (nb && belts.has(nb.block) && nb.rot === (d + 2) % 4) feeders++;
      }
      assert.ok(feeders <= 1, `belt ${t.block} at ${t.x},${t.y} merges ${feeders} streams`);
    }
  });

test('WASM Erekir unitShelf puts oxidation-chamber upstream of tank-fabricator and clear of pickup duct',
  { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
    const eRes = Object.fromEntries([
      ['water', 'liquid'], ['hydrogen', 'liquid'], ['ozone', 'liquid'],
      ['sand', 'item'], ['graphite', 'item'], ['silicon', 'item'], ['beryllium', 'item'],
      ['tungsten', 'item'], ['oxide', 'item'], ['stell', 'unit'], ['locus', 'unit']
    ].map(([name, type], id) => [name, { id, name, type, planets: ['erekir'] }]));
    const eBlocks = Object.fromEntries([
      ['silicon-arc-furnace', 90], ['electrolyzer', 60], ['oxidation-chamber', 60],
      ['tank-fabricator', 90], ['tank-refabricator', 120]
    ].map(([name, power]) => [name, { name, size: 3, power }]));
    const eRecipes = [
      { key: 'silicon-arc-furnace', block: 'silicon-arc-furnace', kind: 'craft', inputs: { graphite: 1.2, sand: 4.8 }, outputs: { silicon: 4.8 }, power: 90, planets: ['erekir'] },
      { key: 'electrolyzer', block: 'electrolyzer', kind: 'craft', inputs: { water: 10 }, outputs: { hydrogen: 6, ozone: 4 }, liquidDirs: { hydrogen: 3, ozone: 1 }, power: 60, planets: ['erekir'] },
      { key: 'oxidation-chamber', block: 'oxidation-chamber', kind: 'craft', inputs: { beryllium: 0.5, ozone: 2 }, outputs: { oxide: 0.5 }, power: 60, planets: ['erekir'] },
      { key: 'tank-fabricator:stell', block: 'tank-fabricator', kind: 'unit', unitMode: 'factory', inputs: { silicon: 50 / 35, beryllium: 40 / 35 }, outputs: { stell: 1 / 35 }, power: 90, planets: ['erekir'] },
      { key: 'tank-refabricator:locus', block: 'tank-refabricator', kind: 'unit', unitMode: 'upgrade', inputs: { stell: 1 / 30, silicon: 40 / 30, tungsten: 1, hydrogen: 3 }, outputs: { locus: 1 / 30 }, power: 120, planets: ['erekir'] }
    ];
    const bp = await calculator({ resources: eRes, blocks: eBlocks, recipes: eRecipes, version: '160.9' }, undefined, undefined, { backend: 'wasm' })(
      'locus=1.2&oxide=60&u=min&raw=water,hydrogen&p=erekir'
    );
    assert.ok(bp.lay && bp.copies === 2);
    const ox = bp.lay.tiles.find(t => t.block === 'oxidation-chamber');
    const tf = bp.lay.tiles.find(t => t.block === 'tank-fabricator');
    assert.ok(ox.x < tf.x, `expected oxidation-chamber (${ox.x}) upstream of tank-fabricator (${tf.x})`);
    const pickup = bp.lay.tiles.find(t => t.block === 'duct' && t.y === ox.y + 2);
    assert.ok(pickup && Math.abs(pickup.x - ox.x) > 1, 'oxidation-chamber must not touch the silicon pickup duct');
  });

test('spore rows share extractor water across uneven banks and keep stacked copies powered', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [rate, copies, plants, pumps, area] of [
    [1.25, 1, 3, 6, 48], [5.25, 1, 9, 24, 200], [24, 1, 40, 110, 756], [36, 5, 12, 33, 225]
  ]) {
    const bp = await generate(`spore-pod=${rate}&p=serpulo`);
    const { lay } = bp;
    assert.equal(bp.copies, copies);
    assert.ok(lay.width * lay.height <= area);
    assert.equal(lay.tiles.filter(t => t.block === 'cultivator').length, plants);
    // Whole rows may hold a few extractors more than the plants drink.
    const placed = lay.tiles.filter(t => t.block === 'water-extractor').length;
    assert.ok(placed >= pumps);
    const powered = plants + placed + lay.tiles.filter(t => t.block === 'phase-conveyor').length;
    assert.equal(lay.ports.powered.length, powered);
    assert.equal(Object.keys(lay.ports.liquids).length, 0);
    assert.equal(lay.ports.products['spore-pod'].rate * copies, rate);
    if (copies > 1) {
      assert.equal(bp.tiled.copies, copies);
      const { ports, tiles } = bp.tiled.lay;
      assert.equal(ports.products['spore-pod'].outlets.length, copies);
      assert.equal(ports.powered.length, powered * copies);
      for (const node of tiles.filter(t => t.block === 'power-node')) {
        assert.ok(node.config.links.length <= 10);
      }
    }
  }
  const { lay } = await generate('spore-pod=3.5&raw=water&p=serpulo');
  assert.ok(!lay.tiles.some(t => t.block === 'water-extractor'));
  assert.ok(Math.abs(lay.ports.liquids.water[0].rate - 105) < 1e-9);
});

test('one dome boosts a whole T5 line at half a unit per minute', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const data = JSON.parse(readFileSync(gameData));
  const generate = calculator(data, undefined, undefined, { backend: 'wasm' });
  const raw = ['coal', 'sand', 'copper', 'lead', 'titanium', 'thorium', 'silicon', 'phase-fabric'];
  for (const unit of ['reign', 'corvus', 'toxopid', 'eclipse', 'oct', 'omura', 'navanax']) {
    for (const [rate, copies] of [[0.5, 1], [1.25, 3], [5, 10]]) {
      const bp = await generate(`${unit}=${rate}&u=min&od=overdrive-dome&p=serpulo`);
      const { width, height, tiles, ports } = bp.lay;
      assert.equal(bp.copies, copies);
      assert.ok(width * height <= 783);
      assert.ok(Math.abs(ports.products[unit].rate * copies * 60 - rate) < 1e-9);
      const cells = new Set();
      for (const t of tiles) {
        const a = (t.size - 1) >> 1;
        for (let i = 0; i < t.size; i++) for (let j = 0; j < t.size; j++) cells.add(`${t.x - a + i},${t.y - a + j}`);
      }
      assert.equal(cells.size, tiles.reduce((n, t) => n + t.size ** 2, 0));
      // Every machine the calculator speeds up is a target inside the dome's range.
      const boosted = tiles.filter(t => data.blocks[t.block]?.canOverdrive);
      assert.equal(ports.overdrive.at.length, 1);
      assert.equal(ports.overdrive.targets.length, boosted.length);
      const [dx, dy] = ports.overdrive.at[0];
      const middle = t => t.size % 2 ? 0 : 0.5;
      for (const t of boosted) assert.ok(Math.hypot(t.x + middle(t) - dx, t.y + middle(t) - dy) <= 24.75);
      // Only raw items and the dome's own fuel come from outside, each through the edge.
      for (const [res, inlets] of Object.entries(ports.items)) {
        assert.ok(raw.includes(res), res);
        assert.ok(inlets.filter(p => Math.abs(p.rate - 30) > 1e-9).length <= 1, `${unit}=${rate}: ${res} has several part-full inlets`);
        for (const { at: [x, y], rate: r, block } of inlets) {
          assert.ok(x === 0 || y === 0 || x === width - 1 || y === height - 1);
          assert.ok(r <= (block === 'phase-conveyor' ? 30 : 11));
        }
        // Whoever builds this connects each inlet by hand: full phase inlets, then one for the rest.
        assert.ok(inlets.filter(p => p.rate < 30).length <= 1, `${unit} takes ${res} through several part-full inlets`);
      }
      assert.deepEqual(Object.keys(ports.liquids), ['oil']);
      assert.ok(Object.values(ports.items).flat().length <= 16);
      const total = res => ports.items[res].reduce((n, p) => n + p.rate, 0);
      assert.ok(Math.abs(total('silicon') - 0.22) < 1e-9);
      assert.ok(Math.abs(total('phase-fabric') - 0.22) < 1e-9);
      // These two meter the finished units; the rest must cover what a unit takes.
      const each = ports.products[unit].rate;
      assert.ok(Math.abs(total('thorium') - each * 1400) < 1e-9);
      assert.ok(Math.abs(total('copper') - each * 1500) < 1e-9);
      for (const [res, n] of [['coal', 3600], ['sand', 10600], ['lead', 2040], ['titanium', 6355]]) {
        assert.ok(total(res) >= each * n, `${unit} lacks ${res}`);
      }
    }
  }
  // At a trickle the general search needs so few crafters that it can still be smaller.
  for (const [rate, area] of [[0.1, 660], [0.16, 756]]) {
    const { copies, lay } = await generate(`reign=${rate}&u=min&od=overdrive-dome&p=serpulo`);
    assert.ok(copies === 1 && lay.width * lay.height <= area, `reign=${rate}`);
  }
  // Outside coolant drops the extractor rows.
  const { copies, lay } = await generate('reign=1&u=min&raw=cryofluid&od=overdrive-dome&p=serpulo');
  assert.equal(copies, 2);
  assert.ok(lay.width * lay.height <= 580);
  assert.ok(Object.values(lay.ports.items).every(ps => ps.filter(p => p.rate < 30).length <= 1));
  assert.ok(!lay.tiles.some(t => t.block === 'cryofluid-mixer'));
  assert.ok(Math.abs(lay.ports.liquids.cryofluid[0].rate - 405) < 1e-6);
});

test('one dome boosts a whole T4 line at up to 1.5 units per minute', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const data = JSON.parse(readFileSync(gameData));
  const generate = calculator(data, undefined, undefined, { backend: 'wasm' });
  const raw = ['coal', 'sand', 'lead', 'titanium', 'silicon', 'phase-fabric'];
  const items = ['silicon-smelter', 'plastanium-compressor', 'graphite-press', 'kiln', 'unloader'];
  const liquids = ['water-extractor', 'cryofluid-mixer', 'liquid-router'];
  for (const unit of ['scepter', 'quad', 'vela', 'sei', 'antumbra', 'arkyid', 'aegires']) {
    for (const [rate, copies, area] of [[0.75, 1, 342], [1.5, 1, 378], [2.5, 2, 342], [4, 3, 378], [6, 4, 378]]) {
      const bp = await generate(`${unit}=${rate}&u=min&od=overdrive-dome&p=serpulo`);
      const { width, height, tiles, ports } = bp.lay;
      assert.equal(bp.copies, copies);
      assert.ok(width * height <= area);
      assert.ok(Math.abs(ports.products[unit].rate * copies * 60 - rate) < 1e-9);
      const cells = new Map();
      for (const t of tiles) {
        const a = (t.size - 1) >> 1;
        for (let i = 0; i < t.size; i++) for (let j = 0; j < t.size; j++) cells.set(`${t.x - a + i},${t.y - a + j}`, t);
      }
      assert.equal(cells.size, tiles.reduce((n, t) => n + t.size ** 2, 0));
      // A linked bridge accepts from every side but its link's. Nothing that
      // discharges items may touch one, except the smelters handing silicon on and
      // the unloader that sends the press its coal, and nothing else.
      const contacts = [];
      for (const t of tiles.filter(t => t.config?.point && /^(bridge|phase)-conveyor$/.test(t.block))) {
        const [lx, ly] = t.config.point.map(Math.sign);
        for (const [x, y] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) if (x !== lx || y !== ly) {
          const next = cells.get(`${t.x + x},${t.y + y}`);
          if (items.includes(next?.block)) contacts.push(next.block + (next.block === 'unloader' ? `:${next.config?.item}` : ''));
        }
      }
      assert.deepEqual([...new Set(contacts)].sort(), ['silicon-smelter', 'unloader:coal']);
      // Water and cryofluid never share a neighbouring pipe with oil.
      for (const { at: [x, y] } of ports.liquids.oil) for (const [i, j] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        const next = cells.get(`${x + i},${y + j}`);
        if (next?.block !== 'liquid-router') assert.ok(!liquids.includes(next?.block));
      }
      const [dx, dy] = ports.overdrive.at[0];
      const middle = t => t.size % 2 ? 0 : 0.5;
      const crafters = tiles.filter(t => items.includes(t.block) && t.block !== 'unloader' || liquids.slice(0, 2).includes(t.block));
      for (const t of crafters) assert.ok(Math.hypot(t.x + middle(t) - dx, t.y + middle(t) - dy) <= 24.75);
      for (const [res, inlets] of Object.entries(ports.items)) {
        assert.ok(raw.includes(res), res);
        for (const { at: [x, y], rate: r, block } of inlets) {
          assert.ok(x === 0 || y === 0 || x === width - 1 || y === height - 1);
          assert.ok(r <= (block === 'phase-conveyor' ? 30 : 11));
        }
      }
      assert.deepEqual(Object.keys(ports.liquids), ['oil']);
    }
  }
});

test('paired rows never cost more tiles than the search without them', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  // Footprints of the unpaired rows, with and without input vaults around them.
  for (const [hash, tiles] of [['graphite=60', 720], ['silicon=120&vault=1', 2120], ['graphite=45&vault=1', 720]]) {
    const { copies, lay } = await generate(`${hash}&p=serpulo`);
    assert.ok(lay.width * lay.height * copies <= tiles, `${hash}: ${copies}x ${lay.width}x${lay.height}`);
  }
});

test('low-tier unit rows meet the rate with exact feeds through one part-full inlet per item and never outgrow the old layouts', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  // Total tiles before the hand-off modules, and the raw items one unit costs.
  // The last flag turns off the belt-beside-a-crafter check for layouts the shrinker has rerouted.
  for (const [unit, rate, before, raw, strict = true] of [
    ['dagger', 6.25, 42, { lead: 10, coal: 10, sand: 20 }],
    ['horizon', 10, 378, { coal: 135, sand: 110 }],
    ['poly', 12, 864, { lead: 15, coal: 150, sand: 140 }, false],
    ['poly', 24, 1620, { lead: 15, coal: 150, sand: 140 }, false],
  ]) {
    const { copies, lay } = await generate(`${unit}=${rate}&p=serpulo&u=min`);
    const name = `${unit}=${rate}`, { width, height, tiles, ports } = lay;
    assert.ok(width * height * copies <= before, `${name}: ${copies}x ${width}x${height}`);
    assert.ok(Math.max(width, height) <= 64, name);
    assert.ok(Math.abs(ports.products[unit].rate * copies * 60 - rate) < 1e-6, name);
    assert.deepEqual(Object.keys(ports.items).sort(), Object.keys(raw).sort(), name);
    for (const [item, amount] of Object.entries(raw)) {
      const total = ports.items[item].reduce((n, p) => n + p.rate, 0);
      assert.ok(Math.abs(total * copies * 60 - rate * amount) < 1e-3 * rate * amount, `${name} ${item}`);
      // Whoever builds it connects each inlet by hand: one part-full inlet per item.
      assert.ok(ports.items[item].filter(p => Math.abs(p.rate - 30) > 1e-9).length <= 1, `${name} ${item} has several inlets`);
      for (const { at: [x, y], rate: r } of ports.items[item]) {
        assert.ok(r <= 11, `${name} ${item}`);
      }
    }
    // No belt may lie beside a crafter (other than the machine it feeds) or an unloader.
    const at = new Map();
    for (const t of tiles) {
      const a = Math.floor((t.size - 1) / 2);
      for (let i = 0; i < t.size; i++) for (let j = 0; j < t.size; j++) at.set(`${t.x - a + i},${t.y - a + j}`, t);
    }
    assert.equal(at.size, tiles.reduce((n, t) => n + t.size ** 2, 0), `${name} has overlaps`);
    const steps = [[1, 0], [0, 1], [-1, 0], [0, -1]];
    for (const t of tiles.filter(t => strict && t.block.endsWith('conveyor'))) steps.forEach(([dx, dy], dir) => {
      const near = at.get(`${t.x + dx},${t.y + dy}`)?.block;
      if (dir !== t.rot) assert.ok(!['silicon-smelter', 'graphite-press', 'kiln', 'unloader'].includes(near), `${name}: belt at ${t.x},${t.y} touches a ${near}`);
    });
  }
});

test('tiled exports keep a power link free and inlet feeders clear of weavers', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const press = (await generate('silicon=12.5&p=serpulo&graphite=15&pyratite=12')).tiled.lay;
  const root = press.tiles.find(t => t.x === press.ports.node[0] && t.y === press.ports.node[1]);
  assert.ok(root.config.links.length < 10);

  const { lay } = (await generate('phase-fabric=12.5&p=serpulo&od=overdrive-projector%2Bphase')).tiled;
  const sides = { east: [1, 0], north: [0, 1], west: [-1, 0], south: [0, -1] };
  const weavers = lay.tiles.filter(t => t.block === 'phase-weaver');
  for (const port of Object.values(lay.ports.items).flat()) {
    const [x, y] = port.at.map((v, i) => v + sides[port.from][i]);
    for (const [dx, dy] of Object.values(sides)) {
      assert.ok(!weavers.some(w => [0, 1].includes(x + dx - w.x) && [0, 1].includes(y + dy - w.y)),
        `feeder at ${x},${y} touches a weaver`);
    }
  }
});

test('liquid products from dry inputs keep a labelled output', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [res, rate, options] of [['oil', 120, 'use.oil=spore-press&raw=spore-pod'],
    ['slag', 30, 'use.slag=melter'], ['slag', 150, 'use.slag=melter'],
    ['cryofluid', 120, 'use.water=water-extractor']]) {
    const { lay, copies } = await generate(`${res}=${rate}&p=serpulo&${options}`);
    assert.ok(Math.abs(lay.ports.products[res]?.rate * copies - rate) < 1e-9, `${res}=${rate} has no output`);
  }
});

test('merged neural-hub banks link into their collector bridge', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const { lay } = await generate('sand=30&p=serpulo&use.sand=pulverizer&raw=scrap');
  const [x, y] = lay.ports.products.sand.at;
  const beside = lay.tiles.filter(t => t.block.endsWith('-conveyor') && Math.abs(t.x - x) + Math.abs(t.y - y) === 1);
  for (const t of beside.filter(t => t.block === 'phase-conveyor' || t.block === 'bridge-conveyor')) {
    assert.ok(t.config?.point, `bank exit at ${t.x},${t.y} cannot enter the collector`);
  }
});

const sides = { east: [1, 0], north: [0, 1], west: [-1, 0], south: [0, -1] };
const beside = (lay, [x, y]) => {
  const covers = (t, cx, cy) => {
    const lo = Math.floor((t.size - 1) / 2);
    return cx >= t.x - lo && cx < t.x - lo + t.size && cy >= t.y - lo && cy < t.y - lo + t.size;
  };
  return Object.values(sides).flatMap(([dx, dy]) => lay.tiles.filter(t => covers(t, x + dx, y + dy)));
};
const outside = (port, side) => port.at.map((v, i) => v + sides[side][i]);

test('hubs do not leave two products competing for a raw item', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  // Smelters with spare capacity took the mixers' coal and sand, or presses the smelters' coal.
  for (const request of ['silicon=8&pyratite=1', 'silicon=8&graphite=1', 'graphite=3.5&pyratite=1']) {
    const { lay, copies } = await generate(request + '&p=serpulo');
    assert.ok(!lay.tiles.some(t => t.block === 'unloader'), request);
    for (const [res, rate] of new URLSearchParams(request)) {
      assert.ok(Math.abs(lay.ports.products[res].rate * copies - rate) < 1e-9, `${request}: ${res}`);
    }
  }
  // Metaglass and silicon each have a raw item of their own, so they still share a hub.
  const shared = await generate('silicon=3.5&p=serpulo&metaglass=1');
  assert.ok(shared.lay.tiles.some(t => t.block === 'unloader'));
});

test('a hub outlet faces away from the bridges that feed it, and inlets stay clear of crafters', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const { lay } = await generate('graphite=2&p=serpulo&pyratite=1');
  for (const out of Object.values(lay.ports.products)) {
    const senders = lay.tiles.filter(t => t.config?.point && t.block.endsWith('conveyor') &&
      t.x + t.config.point[0] === out.at[0] && t.y + t.config.point[1] === out.at[1]);
    for (const t of senders) {
      assert.notDeepEqual([Math.sign(t.x - out.at[0]), Math.sign(t.y - out.at[1])], sides[out.side]);
    }
  }
  const glass = await generate('silicon=8&p=serpulo&metaglass=1');
  for (const port of Object.values(glass.lay.ports.items).flat()) {
    assert.ok(!beside(glass.lay, outside(port, port.from)).some(t => ['silicon-smelter', 'kiln'].includes(t.block)));
  }
});

test('tiled copies keep other machines and splitters off each port', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const mixers = (await generate('cryofluid=24&p=serpulo&raw=water')).tiled.lay;
  for (const out of mixers.ports.products.cryofluid.outlets) {
    const machines = beside(mixers, outside(out, out.side)).filter(t => t.block === 'cryofluid-mixer');
    assert.deepEqual(machines, [], `another mixer drains into the outlet at ${out.at}`);
  }
  const glass = (await generate('silicon=16&p=serpulo&metaglass=1')).tiled?.lay;
  for (const [res, ports] of Object.entries(glass?.ports.items ?? {})) {
    for (const port of ports) {
      const splitters = beside(glass, outside(port, port.from))
        .filter(t => (t.block === 'router' || t.block === 'distributor') && t.res && t.res !== res);
      assert.deepEqual(splitters, [], `another item splits into the ${res} inlet at ${port.at}`);
    }
  }
});

test('folded panels keep each feed off the next panel\'s collector', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const { lay } = await generate('silicon=11&p=serpulo&graphite=1');
  assert.ok(lay.foldedLanes);
  const at = new Map(lay.tiles.map(t => [`${t.x},${t.y}`, t]));
  // Follow the coal from its inlet: nothing it reaches may lead to the silicon outlet.
  const isBridge = t => /^(bridge|phase)-conveyor$/.test(t.block);
  const queue = lay.ports.items.coal.map(p => at.get(p.at.join())), seen = new Set(queue);
  const senders = Object.groupBy(lay.tiles.filter(t => isBridge(t) && t.config?.point),
    t => `${t.x + t.config.point[0]},${t.y + t.config.point[1]}`);
  while (queue.length) {
    const t = queue.pop();
    const from = senders[`${t.x},${t.y}`] ?? [];
    let next = [];
    if (t.config?.point) next = [[t.x + t.config.point[0], t.y + t.config.point[1]]];
    else if (t.block.endsWith('conveyor') && !isBridge(t)) next = [[t.x + [1, 0, -1, 0][t.rot], t.y + [0, 1, 0, -1][t.rot]]];
    else if (t.size === 1) next = Object.values(sides).map(([dx, dy]) => [t.x + dx, t.y + dy]);
    for (const [x, y] of next) {
      const n = at.get(`${x},${y}`);
      const back = !t.config?.point &&
        from.some(f => Math.sign(f.x - t.x) === Math.sign(x - t.x) && Math.sign(f.y - t.y) === Math.sign(y - t.y));
      if (!n || back || seen.has(n) || n.size > 1 || n.block === 'power-node') continue;
      if (isBridge(n) && !n.config?.point && !t.config?.point) continue;
      // Nor does a linked bridge take what is dumped from the side it links to.
      const link = n.config?.point?.map(Math.sign);
      if (isBridge(n) && link && !t.config?.point && link[0] === t.x - n.x && link[1] === t.y - n.y) continue;
      // A belt takes nothing from the tile it points at.
      const [fx, fy] = [[1, 0], [0, 1], [-1, 0], [0, -1]][n.rot];
      if (n.block.endsWith('conveyor') && !isBridge(n) && n.x + fx === t.x && n.y + fy === t.y) continue;
      seen.add(n);
      queue.push(n);
    }
  }
  assert.ok(!seen.has(at.get(lay.ports.products.silicon.at.join())));
});

test('folded lanes never unload raw items into a neighbouring lane', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const { lay } = await generate('blast-compound=20&p=serpulo&od=overdrive-dome&odf=1');
  const at = new Map(lay.tiles.map(t => [`${t.x},${t.y}`, t]));
  // Follow every inlet's own bridges to the one that unloads them.
  for (const [item, ports] of Object.entries(lay.ports.items)) for (const port of ports) {
    let end = at.get(port.at.join());
    if (!end.config?.point) continue;
    while (end.config?.point) end = at.get(`${end.x + end.config.point[0]},${end.y + end.config.point[1]}`);
    for (const [dx, dy] of [[1, 0], [0, 1], [-1, 0], [0, -1]]) {
      const n = at.get(`${end.x + dx},${end.y + dy}`);
      if (n?.block !== end.block || !n.config?.point) continue;
      const [x, y] = n.config.point.map(Math.sign);
      assert.ok(x === -dx && y === -dy, `${item} spills into the bridge at ${n.x},${n.y}`);
    }
  }
});

test('blast compound modules bring in each raw item once and serve smelters last', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [hash, tiles] of [['blast-compound=30', 1665], ['blast-compound=30&silicon=15', 1935]]) {
    const { lay, copies } = await generate(`${hash}&p=serpulo`);
    assert.ok(lay.width * lay.height * copies <= tiles, `${copies}x ${lay.width}x${lay.height}`);
    for (const [item, ports] of Object.entries(lay.ports.items)) assert.equal(ports.length, 1, item);
    const gates = lay.tiles.filter(t => t.block === 'overflow-gate').length;
    assert.equal(gates, hash.includes('silicon') ? 2 : 0);
  }
  // This rate's smallest module can't join its copies, so another one must.
  const { copies, tiled } = await generate('blast-compound=12.5&p=serpulo&nx=1');
  assert.ok(copies > 1 && tiled);
});

test('silicon banks share a sand row, including without an excess outlet', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const mode of ['', '&nx=1']) {
    const { copies, lay } = await generate(`silicon=60&p=serpulo${mode}`);
    assert.equal(copies, 1);
    assert.ok(lay.width * lay.height <= 22 * 21);
    const { items, excess } = lay.ports;
    assert.equal(excess, null);
    for (const [item, rate] of [['coal', 60], ['sand', 120]]) {
      assert.ok(items[item].every(p => p.rate <= 30));
      assert.equal(items[item].reduce((s, p) => s + p.rate, 0), rate);
    }
  }
});

test('pumped cryofluid banks pipe no water and keep one labelled outlet', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [rate, mixers] of [[120, 10], [150, 13]]) {
    const { copies, lay } = await generate(`cryofluid=${rate}&p=serpulo&use.water=water-extractor`);
    assert.equal(copies, 1);
    assert.ok(lay.width <= 3 * mixers + 1 && lay.height <= 7);
    assert.ok(!lay.tiles.some(t => t.block === 'liquid-router'));
    assert.equal(lay.ports.products.cryofluid.side, 'east');
    assert.equal(lay.ports.products.cryofluid.rate, rate);
  }
});

test('extractor banks share one conduit between two rows', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const { copies, lay } = await generate('water=240&p=serpulo&use.water=water-extractor');
  assert.equal(copies, 4);
  assert.ok(lay.height <= 5 && lay.width <= 11);
  assert.equal(lay.ports.products.water.rate * copies, 240);
});

test('melter banks take five melters per phase inlet', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const { copies, lay } = await generate('slag=120&p=serpulo&use.slag=melter');
  assert.equal(copies, 1);
  assert.ok(lay.width * lay.height <= 35);
  assert.equal(lay.ports.items.scrap.map(p => p.rate).join(), '30,30');
  assert.equal(lay.ports.products.slag.rate, 120);
});

test('pulverizer banks take all their scrap through one inlet', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const { copies, lay } = await generate('sand=30&p=serpulo&use.sand=pulverizer&raw=scrap');
  // Either one bank or a few small copies, each taking its scrap through one inlet.
  assert.ok(lay.width * lay.height * copies <= 16 * 6);
  assert.ok(lay.ports.items.scrap.filter(p => p.rate < 30 - 1e-6).length <= 1);
  assert.ok(Math.abs(lay.ports.items.scrap.reduce((n, p) => n + p.rate, 0) * copies - 30) < 1e-9);
  assert.ok(Math.abs(lay.ports.products.sand.rate * copies - 30) < 1e-9);
});

test('spore press banks feed ten presses from one inlet', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const { copies, lay } = await generate('oil=600&p=serpulo&use.oil=spore-press&raw=spore-pod');
  assert.ok(lay.width * lay.height * copies <= 22 * 7 * 2);
  assert.ok(lay.ports.items['spore-pod'].every(p => p.rate <= 30));
  assert.equal(lay.ports.products.oil.rate * copies, 600);
});

test('kiln banks share their lead line and pack the outer sand rows', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const mode of ['', '&nx=1']) {
    const { copies, lay } = await generate(`metaglass=90&p=serpulo${mode}`);
    // Small kiln rows now beat the banks here; either way each copy has one part-full inlet.
    assert.ok(lay.width * lay.height * copies <= 18 * 31);
    for (const item of ['lead', 'sand']) {
      const rates = lay.ports.items[item].map(p => p.rate);
      assert.ok(rates.every(r => r <= 30));
      assert.ok(rates.filter(r => r < 30).length <= 1);
      assert.ok(Math.abs(rates.reduce((a, b) => a + b, 0) * copies - 90) < 1e-9);
    }
  }
});

test('copies join after shrinking when the loose layout cannot, with ports clear of each other', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const sides = { east: [1, 0], north: [0, 1], west: [-1, 0], south: [0, -1] };
  for (const hash of ['pyratite=12.5&p=serpulo', 'pyratite=12.5&p=serpulo&nx=1', 'silicon=24&p=serpulo&od=overdrive-dome']) {
    const { tiled, copies } = await generate(hash);
    assert.equal(tiled?.copies, copies, hash);
    const { tiles, ports } = tiled.lay;
    // Nothing may unload into the belt that takes a copy's product, except the outlet itself.
    for (const { at, side } of Object.values(ports.products).flatMap(p => p.outlets)) {
      const [x, y] = at.map((v, i) => v + sides[side][i]);
      for (const [dx, dy] of Object.values(sides)) {
        const n = tiles.find(t => t.x === x + dx && t.y === y + dy);
        if (!n || n.x === at[0] && n.y === at[1]) continue;
        assert.ok(!n.block.includes('-conveyor') || n.config?.point, `${hash}: ${n.block} beside the outlet at ${at}`);
      }
    }
  }
});
