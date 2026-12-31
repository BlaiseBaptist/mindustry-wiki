// Opt-in: node --test tests/gen-traces.mjs
// Runs small prints of every recipe in model/GenRecipes.bend in the real game (dumper/BlockTrace.java) and
// in model/GenBlocks.bend, and compares what every block holds after every tick: items, craft progress,
// belts, turns, timers, the update order, and what leaves. Prints with a liquid (model/GenWetRecipes.bend) have their
// pipes only in the game, with a full liquid source behind them; prints that make a liquid have a void to take it.  Needs bend, Java and v160.9's
// server-release.jar (in vendor/, or in the folder MINDUSTRY_VENDOR names); skipped without them.
//   ONLY=text   just the cases with this in their name
import assert from 'node:assert/strict';
import { execFile, execFileSync, spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { delimiter, resolve } from 'node:path';
import { test } from 'node:test';
import { promisify } from 'node:util';

const facts = JSON.parse(readFileSync(new URL('../explore/facts/facts.json', import.meta.url), 'utf8'));
const crafter = Object.fromEntries(facts.crafters.map(c => [c.name, c]));
const ITEMS = ['copper', 'lead', 'metaglass', 'graphite', 'sand', 'coal', 'titanium', 'thorium', 'scrap', 'silicon', 'plastanium',
  'phase-fabric', 'surge-alloy', 'spore-pod', 'blast-compound', 'pyratite'];
// The recipe's name in GenRecipes.bend, and its maker there and in the game.
const RECIPES = {
  silicon: 'silicon-smelter', graphite: 'graphite-press', metaglass: 'kiln', pyratite: 'pyratite-mixer', blast_compound: 'blast-mixer',
  sand: 'pulverizer', phase_fabric: 'phase-weaver', surge_alloy: 'surge-smelter', crucible_silicon: 'silicon-crucible'
};
// Recipes with two kinds of maker: the one that makes the goal, and the one that makes what it needs.
const CHAINS = {
  silicon_from_scrap: ['silicon-smelter', 'pulverizer'], metaglass_from_scrap: ['kiln', 'pulverizer'], pyratite_from_scrap: ['pyratite-mixer', 'pulverizer'],
  phase_from_scrap: ['phase-weaver', 'pulverizer'], surge_from_coal: ['surge-smelter', 'silicon-smelter'], blast_from_coal: ['blast-mixer', 'pyratite-mixer']
};
// Recipes with a liquid from outside: the maker and the liquid.
const WETS = {
  graphite_with_water: ['multi-press', 'water'], plastanium: ['plastanium-compressor', 'oil'], coal_from_oil: ['coal-centrifuge', 'oil'], spores: ['cultivator', 'water']
};
// Recipes whose goal is a liquid: the maker and the liquid it drinks.
const POURS = { slag: ['melter'], oil: ['spore-press'], cryofluid: ['cryofluid-mixer', 'water'] };
// Recipes in which the second maker gives a liquid to the first (GenGifts.bend).
const GIFTS = { coal_from_spores: ['coal-centrifuge', 'spore-press', 'oil'], plastanium_from_spores: ['plastanium-compressor', 'spore-press', 'oil'] };
const makersOf = recipe => CHAINS[recipe] || GIFTS[recipe]?.slice(0, 2) || [RECIPES[recipe] || (WETS[recipe] || POURS[recipe])[0]], goalOf = recipe => crafter[makersOf(recipe)[0]].outputItems[0]?.item;
const SIDE = ['east', 'north', 'west', 'south'];
const BLOCKS = {
  conveyor: 'Conveyor', 'titanium-conveyor': 'Titanium', 'power-node': 'Node', 'power-node-large': 'Large', unloader: 'Unloader', router: 'Router',
  sorter: 'Sorter', 'inverted-sorter': 'Inverted', 'bridge-conveyor': 'Bridge', 'phase-conveyor': 'Phase', 'plastanium-conveyor': 'Plastanium', 'armored-conveyor': 'Armored', junction: 'Junction', 'underflow-gate': 'Underflow', 'overflow-gate': 'Overflow', distributor: 'Distributor'
};

function itemsOf(recipe) {
  return [...new Set(makersOf(recipe).flatMap(m => [...crafter[m].inputItems, ...crafter[m].outputItems]).map(i => i.item))].sort((a, b) => ITEMS.indexOf(a) - ITEMS.indexOf(b)).concat(POURS[recipe] || GIFTS[recipe] ? ['no item'] : []);
}

function cases() {
  const list = [], TICKS = 900;
  for (const [recipe, maker] of Object.entries(RECIPES)) {
    const c = crafter[maker], s = c.size, goal = c.outputItems[0].item, needs = c.inputItems.map(i => i.item);
    const b = (block, x, y, rot = 0, more = {}) => ({ block, x, y, rot, ...more });
    const powered = c.powerPerTick > 0;
    // Items a second at full speed, and somewhat more or less than that.
    const rate = (item, k) => Math.round(1000 * k * 60 * c.inputItems.find(i => i.item === item).amount / c.craftTimeTicks) / 1000;
    const add = (name, tiles, inlets, outlets, prox = 'placed') => list.push({
      // A plastanium conveyor waits for ten items.
      name: `${recipe}: ${name}`, recipe, ticks: name.includes('plastanium') ? Math.max(TICKS, 25 * c.craftTimeTicks) : TICKS, prox,
      design: { tiles, inlets, outlets, nodes: tiles.filter(t => t.block.startsWith('power-node')).map(t => [t.x, t.y]).slice(0, 1) }
    });
    const node = (x, y, ...links) => powered ? [b('power-node', x, y, 0, { links })] : [];
    const large = (x, y, ...links) => powered ? [b('power-node-large', x, y, 0, { links })] : [];
    const mid = Math.floor((s - 1) / 2), own = (x, y) => [x + mid, y + mid];
    const inlet = (item, x, y, side, k) => ({ item, x, y, from: SIDE[side], rate: rate(item, k) });
    const out = (x, y, side = 0) => ({ x, y, side: SIDE[side] });
    const fast = 'titanium-conveyor';
    // An inlet brings one item on a belt of its own. Here each has a belt that leads into the maker, whose
    // lower left tile is x, y: from the west, then from the south.
    const spots = (x, y) => needs.map((item, i) => i < s ? [item, x - 1, y + i, 0, 2] : [item, x + i - s, y - 1, 1, 3]);
    const belts = (x, y) => spots(x, y).map(([, a, c, rot]) => b(fast, a, c, rot));
    const ins = (x, y, k) => spots(x, y).map(([item, a, c, , side]) => inlet(item, a, c, side, k));
    // Or all are merged on one belt in the row y = 1 that ends at x = 3.
    const joins = [[0, 1, 0, 2], [1, 2, 3, 1], [1, 0, 1, 3], [2, 2, 3, 1]];
    const mix = [b(fast, 1, 1), b(fast, 2, 1), b(fast, 3, 1), ...needs.map((_, i) => b(fast, joins[i][0], joins[i][1], joins[i][2]))];
    const mixed = k => needs.map((item, i) => inlet(item, joins[i][0], joins[i][1], joins[i][3], k));
    for (const k of [0.6, 1]) add(`own belts in, ${k} of the full rate`,
      [...belts(1, 1), b(maker, 1, 1), b('conveyor', 1 + s, 1), ...node(1 + s, 2, own(1, 1))], ins(1, 1, k), [out(1 + s, 1)]);
    for (const prox of ['placed', 'reversed']) add(`a set unloader and a belt out, neighbors ${prox}`,
      [b(maker, 1, 1), ...belts(1, 1), b('unloader', 1 + s, 1, 0, { item: goal }), b(fast, 2 + s, 1), b('conveyor', 1, 1 + s, 1), ...large(12, 9, own(1, 1))],
      ins(1, 1, 1.2), [out(2 + s, 1), out(1, 1 + s, 1)], prox);
    add('two makers with an unset unloader between them',
      [...belts(1, 1), b(maker, 1, 1), b('unloader', 1 + s, 1), b(maker, 2 + s, 1), b('conveyor', 2 + 2 * s, 1), ...node(1 + s, 1 + s, own(1, 1), own(2 + s, 1))],
      ins(1, 1, 1.5), [out(2 + 2 * s, 1)]);
    add('a mixed belt', [...mix, b(maker, 4, 1), b('conveyor', 4 + s, 1), ...node(4, 1 + s, own(4, 1))], mixed(0.8), [out(4 + s, 1)]);
    for (const prox of ['placed', 'reversed']) for (const block of ['router', 'distributor']) {
      const w = block === 'router' ? 1 : 2;
      add(`${block} from a mixed belt, sorter out, neighbors ${prox}`,
        [...mix, b(block, 4, 1), b(maker, 4 + w, 1), b('sorter', 4 + w + s, 1, 0, { item: goal }), b('conveyor', 5 + w + s, 1), ...node(4 + w + s, 2, own(4 + w, 1))], mixed(0.9), [out(5 + w + s, 1)], prox);
    }
    add('a bridge from a mixed belt', [...mix, b('bridge-conveyor', 4, 1, 0, { to: [7, 1] }), b('bridge-conveyor', 7, 1), b(maker, 8, 1), b('conveyor', 8 + s, 1), ...node(8, 1 + s, own(8, 1))],
      mixed(0.8), [out(8 + s, 1)]);
    const power = (x, y, ...links) => [b('power-node-large', x, y, 0, { links })];
    for (const prox of ['placed', 'reversed']) add(`a phase conveyor from a mixed belt, neighbors ${prox}`, [...mix, b('phase-conveyor', 4, 1, 0, { to: [9, 1] }), b('phase-conveyor', 9, 1), b(maker, 10, 1), b('conveyor', 10 + s, 1),
      ...power(5, 6, [4, 1], ...(powered ? [own(10, 1)] : []))], mixed(0.8), [out(10 + s, 1)], prox);
    for (const k of [0.7, 1.2]) add(`a plastanium conveyor out, ${k} of the full rate`, [...belts(1, 1), b(maker, 1, 1), b(fast, 1 + s, 1), ...[2, 3, 4].map(i => b('plastanium-conveyor', i + s, 1)), b(fast, 5 + s, 1),
      ...node(1 + s, 2, own(1, 1))], ins(1, 1, k), [out(5 + s, 1)]);
    add('a junction and armored belts from a mixed belt, underflow gate out', [...mix, b('junction', 4, 1), b('armored-conveyor', 5, 1), b(maker, 6, 1), b('underflow-gate', 6 + s, 1), b('conveyor', 7 + s, 1),
      ...node(6 + s, 2, own(6, 1))], mixed(0.8), [out(7 + s, 1)]);
  }
  // One maker of the needed item (lower left tile 1, 1) beside the maker of the goal, or a belt between them.
  for (const [recipe, [last, first]] of Object.entries(CHAINS)) {
    const f = crafter[first], l = crafter[last], u = f.size, s = l.size, link = f.outputItems[0].item, goal = l.outputItems[0].item;
    const b = (block, x, y, rot = 0, more = {}) => ({ block, x, y, rot, ...more }), fast = 'titanium-conveyor';
    const own = (n, x, y) => [x + Math.floor((n - 1) / 2), y + Math.floor((n - 1) / 2)];
    // Belts in: for the first maker from the west and the south, for the last from below and above.
    const into = (c, x, y, west) => c.inputItems.filter(i => i.item !== link).map((i, k) => {
      const [a, d, rot] = west ? (k < u ? [x - 1, y + k, 0] : [x + k - u, y - 1, 1]) : (k < c.size ? [x + k, y - 1, 1] : [x + k - c.size, y + c.size, 3]);
      return { item: i.item, x: a, y: d, rot, side: (rot + 2) % 4, rate: 60 * i.amount / c.craftTimeTicks };
    });
    const print = (name, gap, k, middle, prox = 'placed') => {
      const x = 1 + u + gap, feeds = [...into(f, 1, 1, true), ...into(l, x, 1, false)];
      list.push({
        name: `${recipe}: ${name}, ${k} of the full rate, neighbors ${prox}`, recipe, ticks: TICKS, prox,
        design: {
          tiles: [b(first, 1, 1), ...feeds.map(i => b(fast, i.x, i.y, i.rot)), ...middle, b(last, x, 1), b('conveyor', x + s, 1), b('power-node-large', 12, 9, 0, { links: [own(u, 1, 1), own(s, x, 1)] })],
          inlets: feeds.map(i => ({ item: i.item, x: i.x, y: i.y, from: SIDE[i.side], rate: Math.round(1000 * k * i.rate) / 1000 })),
          outlets: [{ x: x + s, y: 1, side: 'east' }], nodes: [[12, 9]]
        }
      });
    };
    for (const prox of ['placed', 'reversed']) for (const k of [0.7, 1.2]) print('side by side', 0, k, [], prox);
    print('a belt between', 1, 1.2, [b('conveyor', 1 + u, 1)]);
    print('an unloader between', 1, 1.2, [b('unloader', 1 + u, 1, 0, { item: link })]);
    print('an unset unloader between', 1, 1.2, [b('unloader', 1 + u, 1)]);
    print('a router between', 1, 1.2, [b('router', 1 + u, 1)]);
  }
  // The liquid comes down through two pipes above the maker, or for plastanium also through one (2x4).
  for (const [recipe, [maker, liquid]] of Object.entries(WETS)) {
    const c = crafter[maker], s = c.size, b = (block, x, y, rot = 0, more = {}) => ({ block, x, y, rot, ...more });
    const own = [1 + Math.floor((s - 1) / 2), 1 + Math.floor((s - 1) / 2)], goal = c.outputItems[0].item;
    const ways = {
      conduits: [b('conduit', 1, 2 + s, 3), b('conduit', 1, 1 + s, 3)], 'pulse and plated conduit': [b('pulse-conduit', 1, 2 + s, 3), b('plated-conduit', 1, 1 + s, 3)],
      'a junction and a liquid router': [b('liquid-junction', 1, 2 + s), b('liquid-router', 1, 1 + s)],
      'bridge conduits': [b('bridge-conduit', 1, 2 + s, 0, { to: [1, 1 + s] }), b('bridge-conduit', 1, 1 + s)]
    };
    for (const [way, pipes] of Object.entries(ways)) for (const [out, prox] of [['a belt', 'placed'], ['a belt', 'reversed'], ['an unloader and a belt', 'placed'], ['an unloader and a belt', 'reversed']]) for (const k of c.inputItems.length ? [0.6, 1.2] : [1]) {
      const feeds = c.inputItems.map((i, j) => ({ item: i.item, x: 0, y: 1 + j, rate: Math.round(k * 60000 * i.amount / c.craftTimeTicks) / 1000 }));
      const unloader = out === 'a belt' ? [] : [b('unloader', s, 0, 0, { item: goal }), b('conveyor', s + 1, 0)];
      list.push({
        name: `${recipe}: ${way}, ${out} out, ${k} of the full rate, neighbors ${prox}`, recipe, ticks: TICKS, prox,
        design: {
          tiles: [...feeds.map(f => b('titanium-conveyor', f.x, f.y)), b(maker, 1, 1), b('conveyor', 1 + s, 1), ...unloader, b('power-node', 2, 1 + s, 0, { links: [own] })],
          pipes: [...pipes, b('liquid-source', 1, 3 + s, 0, { liquid })],
          start: [{ x: own[0], y: own[1], items: {}, liquid }],
          inlets: feeds.map(f => ({ ...f, from: 'west' })), outlets: [{ x: 1 + s, y: 1, side: 'east' }, ...(unloader.length ? [{ x: s + 1, y: 0, side: 'east' }] : [])], nodes: [[2, 1 + s]]
        }
      });
    }
  }
  // What is made runs through one pipe into a void.
  for (const [recipe, [maker, liquid]] of Object.entries(POURS)) {
    const c = crafter[maker], s = c.size, b = (block, x, y, rot = 0, more = {}) => ({ block, x, y, rot, ...more }), i = c.inputItems[0];
    for (const way of ['conduit', 'liquid-router']) for (const prox of ['placed', 'reversed']) for (const k of [0.6, 1, 1.2]) list.push({
      name: `${recipe}: out through a ${way}, ${k} of the full rate, neighbors ${prox}`, recipe, ticks: 2 * TICKS, prox,
      design: {
        tiles: [b('titanium-conveyor', 0, 1), b(maker, 1, 1), b('power-node', 0, 1 + s, 0, { links: [[1, 1]] })],
        pipes: [b(way, 1 + s, 1), b('liquid-void', 2 + s, 1), ...(liquid ? [b('conduit', 1, 1 + s, 3), b('liquid-source', 1, 2 + s, 0, { liquid })] : [])],
        ...(liquid ? { start: [{ x: 1, y: 1, items: {}, liquid }] } : {}),
        inlets: [{ item: i.item, x: 0, y: 1, from: 'west', rate: Math.round(k * 60000 * i.amount / c.craftTimeTicks) / 1000 }], outlets: [], nodes: [[0, 1 + s]]
      }
    });
  }
  // Water from extractors of the print (GenSprings.bend), which touch the maker, the belt out and an unloader. Only the game has them.
  for (const [recipe, maker, spots] of [['spores', 'cultivator', [[0, 0], [0, 2], [4, 2]]], ['graphite_with_water', 'multi-press', [[0, 1]]], ['cryofluid', 'cryofluid-mixer', [[0, 0], [4, 1]]]]) {
    const c = crafter[maker], s = c.size, b = (block, x, y, rot = 0, more = {}) => ({ block, x, y, rot, ...more }), i = c.inputItems[0], own = [2 + Math.floor((s - 1) / 2), 1 + Math.floor((s - 1) / 2)];
    const goal = c.outputItems[0]?.item;
    for (const prox of ['placed', 'reversed']) for (const k of i ? [0.6, 1, 1.2] : [1]) for (const unload of goal ? [false, true] : [false]) list.push({
      name: `${recipe}: water from extractors beside the maker, ${unload ? 'an unloader and a belt' : 'a belt'} out, ${k} of the full rate, neighbors ${prox}`, recipe, ticks: 2 * TICKS, prox,
      design: {
        tiles: [...(i ? [b('titanium-conveyor', 2, 0, 1)] : []), b(maker, 2, 1), ...(goal ? [b('conveyor', 3, 1 + s, 1)] : []), b('power-node-large', 9, 6, 0, { links: [own, ...spots] }),
          ...(unload ? [b('unloader', 3, 0, 0, { item: goal }), b('conveyor', 4, 0, 0)] : [])],
        pipes: [...spots.map(([x, y]) => b('water-extractor', x, y)), ...(goal ? [] : [b('conduit', 3, 1 + s, 1), b('liquid-void', 3, 2 + s)])],
        start: [{ x: own[0], y: own[1], items: {}, liquid: 'water' }],
        inlets: i ? [{ item: i.item, x: 2, y: 0, from: 'south', rate: Math.round(k * 60000 * i.amount / c.craftTimeTicks) / 1000 }] : [],
        outlets: goal ? [{ x: 3, y: 1 + s, side: 'north' }, ...(unload ? [{ x: 4, y: 0, side: 'east' }] : [])] : [], nodes: [[9, 6]]
      }
    });
  }
  // A press beside the maker that drinks its oil, or a liquid router between them. The drinker starts with a full tank; the press
  // gets the spores for what it drinks. In GenBlocks the drinker always has oil, and the press never waits.
  for (const [recipe, [last, first, liquid]] of Object.entries(GIFTS)) {
    const l = crafter[last], f = crafter[first], b = (block, x, y, rot = 0, more = {}) => ({ block, x, y, rot, ...more });
    const pods = 60 * Number(l.inputLiquids[0].amountPerTick.split('/').reduce((a, c) => a / c)) / 6, needs = l.inputItems[0];
    for (const gap of [0, 1]) for (const prox of ['placed', 'reversed']) for (const k of needs ? [0.6, 1] : [1]) {
      const x = 2 + gap;
      list.push({
        name: `${recipe}: ${gap ? 'a liquid router between' : 'side by side'}, ${k} of the full rate, neighbors ${prox}`, recipe, ticks: 2 * TICKS, prox,
        design: {
          tiles: [b('titanium-conveyor', 0, 2, 3), b(first, 0, 0), b(last, x, 0), ...(needs ? [b('titanium-conveyor', x, 2, 3)] : []), b('conveyor', x + 2, 0), b('power-node', x + 2, 1, 0, { links: [[0, 0], [x, 0]] })],
          pipes: gap ? [b('liquid-router', 2, 0)] : [], start: [{ x, y: 0, items: {}, liquid }],
          inlets: [{ item: f.inputItems[0].item, x: 0, y: 2, from: 'north', rate: Math.round(1000 * k * pods) / 1000 }, ...(needs ? [{ item: needs.item, x, y: 2, from: 'north', rate: Math.round(k * 60000 * needs.amount / l.craftTimeTicks) / 1000 }] : [])],
          outlets: [{ x: x + 2, y: 0, side: 'east' }], nodes: [[x + 2, 1]]
        }
      });
    }
  }
  return list.filter(c => c.name.includes(process.env.ONLY || ''));
}

const vendor = resolve(process.env.MINDUSTRY_VENDOR || 'vendor'), jar = vendor + '/server-release.jar', bend = process.env.BEND || 'bend';
function missing() {
  if (!existsSync(jar)) return `no ${jar}; set MINDUSTRY_VENDOR to the folder that has it`;
  if (spawnSync('javac', ['-version']).status !== 0 || spawnSync('java', ['-version']).status !== 0) return 'no working java and javac on PATH';
  if (spawnSync(bend, ['--help']).status !== 0) return 'no bend on PATH';
  return false;
}
const RUN = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'], timeout: 300000, maxBuffer: 1 << 29 };

function gameRuns(list, dir) {
  // With two more things in a design: the liquid of a source, and a block that is full of one at the start.
  let source = readFileSync('dumper/BlockTrace.java', 'utf8');
  const change = (from, to) => { assert.equal(source.split(from).length, 2, from); source = source.replace(from, to); };
  change('if (t.has("item")) config', 'if (t.has("liquid")) config = Vars.content.liquid(t.getString("liquid"));\n            else if (t.has("item")) config');
  change('for (JsonValue n : st.get("items"))', 'if (st.has("liquid")) b.liquids.add(Vars.content.liquid(st.getString("liquid")), b.block.liquidCapacity);\n            for (JsonValue n : st.get("items"))');
  // The planner drops sandbox blocks such as the liquid source unless the rules allow them.
  change('var plans = new Schematics()', 'Vars.state.rules.infiniteResources = true; var plans = new Schematics()');
  change('for (var p : plans) if (p.config != null)', 'Vars.state.rules.infiniteResources = false; for (var p : plans) if (p.config != null)');
  writeFileSync(dir + '/BlockTrace.java', source);
  execFileSync('javac', ['-nowarn', '-cp', jar, '-d', dir, dir + '/BlockTrace.java'], RUN);
  writeFileSync(dir + '/cases.json', JSON.stringify(list.map(c => ({ ...c, design: { ...c.design, tiles: [...c.design.tiles, ...(c.design.pipes || [])] } }))));
  const out = execFileSync('java', ['--enable-native-access=ALL-UNNAMED', `-Dbundle=${vendor}/assets/bundles/bundle`, '-cp', [dir, jar].join(delimiter),
    'BlockTrace', dir + '/cases.json'], RUN);
  return out.split('\n').filter(l => l.startsWith('CASE ')).map(l => JSON.parse(l.slice(5)));
}

const BEND_SIDE = `import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenRecipes.bend as Rs
import ../../model/GenWetRecipes.bend as Wet
import ../../model/GenGiftRecipes.bend as Gifts
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

def nats(xs: +List<Nat>) -> String:
  match xs:
    case Nil{}:
      ""
    case Con{x, r}:
      Nat.show(x) ++ "," ++ nats(r)

def thing(i: Nat, p: U32) -> String:
  Nat.show(i) ++ "@" ++ U32.show(p) ++ ","

def load(l: G.Load) -> String:
  match l:
    case G.Empty{}:
      ""
    case G.One{a, p}:
      thing(a, p)
    case G.Two{a, p, b, q}:
      thing(a, p) ++ thing(b, q)
    case G.Three{a, p, b, q, c, r}:
      thing(a, p) ++ thing(b, q) ++ thing(c, r)

def some(i: Maybe<&2, Nat>) -> String:
  match i:
    case None{}:
      "-"
    case Some{k}:
      Nat.show(k)

def cell(c: G.Cell) -> String:
  match c:
    case G.Belt{l, low, nap}:
      "B/" ++ load(l) ++ "/" ++ U32.show(low)
    case G.Craft{k, held, p, turn}:
      "C/" ++ nats(held) ++ "/" ++ U32.show(p) ++ "/" ++ Nat.show(turn)
    case G.Held{item, from, gate, age, turns}:
      "R/" ++ some(item) ++ "/" ++ nats(turns)
    case G.Stock{held, take, turn, buffer, count, had}:
      "S/" ++ nats(held) ++ "/" ++ Nat.show(turn)
    case G.Lift{timer, last, partners}:
      "U/" ++ U32.show(timer) ++ "/" ++ Nat.show(last)
    case o:
      "-"

def cells(cs: +List<G.Cell>) -> String:
  match cs:
    case Nil{}:
      ""
    case Con{c, r}:
      cell(c) ++ ";" ++ cells(r)

def state(x: G.Live) -> String:
  match x:
    case G.Live{m, G.State{cs, o, levels, clock, warm, fault}}:
      cells(cs) ++ " " ++ nats(o) ++ " " ++ Nat.show(M.ones(fault))

# With power from the first tick, as in the game. The model turns it on after that tick; only a maker
# that needs no items can tell.
def hot(x: G.Live) -> G.Live:
  match x:
    case G.Live{m, G.State{cs, o, levels, clock, warm, fault}}:
      G.Live{m, G.State{cs, o, levels, clock, True{}, fault}}

def trace(n: Nat, +x: G.Live) -> IO(Unit):
  match n:
    case 0n:
      IO.pure(Unit, Unit{})
    case 1n+p:
      +y = G.step(x)
      do IO<Unit>:
        IO.print(Nat.show(G.report(x)) ++ " " ++ state(y))
        trace(p, y)

def main() -> IO(Unit):
  do IO<Unit>:
`;

const from = recipe => GIFTS[recipe] ? 'Gifts' : WETS[recipe] || POURS[recipe] ? 'Wet' : 'Rs';
const ROT = ['East', 'North', 'West', 'South'];
function bendDesign(c) {
  const names = itemsOf(c.recipe), at = i => names.indexOf(i), link = ([x, y]) => `Game.Link{${x}n, ${y}n}`;
  const makers = makersOf(c.recipe), inside = makers.length > 1 ? '_in_' + c.recipe : '';
  const tiles = c.design.tiles.map(t => `G.Tile{${makers.includes(t.block) ? `G.Factory{${from(c.recipe)}.${t.block.replaceAll('-', '_')}${inside}()}` : `G.${BLOCKS[t.block]}{}`}, ${t.x}n, ${t.y}n, Game.${ROT[t.rot]}{}, ${
    t.item ? `Some{${at(t.item)}n}` : 'None{}'}, ${t.to ? `Some{${link(t.to)}}` : 'None{}'}, [${(t.links || []).map(link).join(', ')}]}`);
  const inlets = c.design.inlets.map(i => `G.Inlet{${i.x}n, ${i.y}n, Game.${ROT[SIDE.indexOf(i.from)]}{}, ${at(i.item)}n, R.Rate{${Math.round(i.rate * 1000)}n, 999n}}`);
  const outlets = c.design.outlets.map(o => `P.Outlet{${o.x}n, ${o.y}n, Game.${ROT[SIDE.indexOf(o.side)]}{}}`);
  return `G.Design{G.Layout{20n, 20n, [${tiles.join(', ')}]}, [${inlets.join(', ')}], [${outlets.join(', ')}], [${c.design.nodes.map(link).join(', ')}]}`;
}
// The buildings that are only in the game, by index, and a building's neighbors without them.
const inert = (c, t) => new Set(t.builds.flatMap((b, i) => (c.design.pipes || []).some(p => p.x === b[2] && p.y === b[3]) ? [i] : []));
const nearOf = (b, not) => b[5].filter(i => !not.has(i));
// Neighbors in reverse: the last one left each time.
const luck = (c, t, not = inert(c, t)) => c.prox === 'placed' ? 'B.no_luck()' : `B.Luck{[${t.builds.filter((_, i) => !not.has(i)).map(b => `B.Row{[${nearOf(b, not).map((_, i, a) => `${a.length - 1 - i}n`).join(', ')}]}`).join(', ')}], []}`;

/** In four parts at the same time. */
async function bendRuns(list, traces, dir) {
  const size = Math.ceil(list.length / 4), parts = [];
  for (let i = 0; i < list.length; i += size) parts.push(bendPart(list.slice(i, i + size), traces.slice(i, i + size), `${dir}/run${i}.bend`));
  return (await Promise.all(parts)).flat();
}

async function bendPart(list, traces, file) {
  const jobs = list.map((c, i) => `    trace(${c.ticks}n, ${WETS[c.recipe] || POURS[c.recipe] || GIFTS[c.recipe] ? 'hot' : ''}(G.init(G.Job{${from(c.recipe)}.${c.recipe}(), ${bendDesign(c)}, M.Float{}, ${luck(c, traces[i])}})))`);
  writeFileSync(file, BEND_SIDE + jobs.join('\n') + '\n');
  const lines = (await promisify(execFile)(bend, [file], RUN)).stdout.trimEnd().split('\n');
  const runs = list.map(c => lines.splice(0, c.ticks));
  assert.equal(lines.length, 0);
  return runs;
}

const f32 = (u, bits) => Math.fround(u / 2 ** bits);
const nums = s => s.split(',').filter(Boolean).map(Number);

/** The game's state of the print after each tick, in the words of the model's. */
function gameLines(c, t) {
  const n = c.design.tiles.length, names = itemsOf(c.recipe);
  // Where the model's tiles are among the game's buildings.
  const spot = c.design.tiles.map(p => t.builds.findIndex(b => b[2] === p.x && b[3] === p.y));
  const place = new Map(spot.map((s, i) => [s, i]));
  const now = structuredClone(t.start.state), not = inert(c, t);
  // The next neighbor in turn that is in the model too, counted among those.
  const turn = (b, k) => {
    const all = t.builds[b][5];
    if (!nearOf(t.builds[b], not).length) return k;
    while (not.has(all[k % all.length])) k++;
    return all.slice(0, k % all.length).filter(i => !not.has(i)).length;
  };
  let order = t.start.order;
  return t.ticks.map(tick => {
    for (const [i, fields] of Object.entries(tick.state || {})) now[i] = { ...now[i], ...fields };
    order = tick.order || order;
    const held = s => names.map(i => s.items?.[i] || 0).join();
    const cells = spot.map((b, i) => {
      const s = now[b] || {}, block = c.design.tiles[i].block;
      if (s.belt) return `B/${s.belt.map(([k, y]) => `${names.indexOf(k)}@${Math.fround(y)}`).join()}/${Math.fround(s.minitem)}`;
      if ('progress' in s) return `C/${held(s)}/${Math.fround(s.progress)}/${turn(b, s.cdump)}`;
      if ('cycles' in s) return `R/${s.lastItem ? names.indexOf(s.lastItem) : '-'}/${names.map(k => s.cycles[k] || 0).join()}`;
      if ('incoming' in s) return `S/${held(s)}/${s.cdump}`;
      if ('timer' in s) return `U/${Math.fround(s.timer)}/${s.rotations ? names.indexOf(ITEMS[s.rotations]) : '?'}`;
      return '-';
    });
    return `${(tick.out || []).filter(o => o[1] === goalOf(c.recipe)).length} ${cells.join(';')} ${
      order.filter(b => place.has(b)).map(b => place.get(b)).join()} ${(tick.out || []).some(o => o[1] !== goalOf(c.recipe)) ? 1 : 0}`;
  });
}

function modelLines(c, t, lines) {
  const near = c.design.tiles.map(p => nearOf(t.builds.find(b => b[2] === p.x && b[3] === p.y), inert(c, t)).length);
  // 1f / craftTime is a whole number of 2^-29, or of 2^-30.
  const bits = c.design.tiles.map(p => crafter[p.block] && Math.fround(1 / crafter[p.block].craftTimeTicks) * 2 ** 29 % 1 ? 30 : 29);
  return lines.map(line => {
    const [sold, cells, order, fault] = line.split(' ');
    const list = cells.split(';').slice(0, c.design.tiles.length).map((s, i) => {
      const f = s.split('/'), turn = x => near[i] ? x % near[i] : x;
      if (f[0] === 'B') return `B/${f[1].split(',').filter(Boolean).map(x => { const [k, y] = x.split('@'); return `${k}@${f32(+y, 29)}`; }).join()}/${f32(+f[2], 29)}`;
      if (f[0] === 'C') return `C/${nums(f[1]).join()}/${f32(+f[2], bits[i])}/${turn(+f[3])}`;
      if (f[0] === 'R') return `R/${f[1]}/${nums(f[2]).map(turn).join()}`;
      if (f[0] === 'S') return `S/${nums(f[1]).join()}/${turn(+f[2])}`;
      if (f[0] === 'U') return `U/${f32(+f[1], 21)}/${f[2]}`;
      return '-';
    });
    return `${sold} ${list.join(';')} ${nums(order).filter(i => i < c.design.tiles.length).join()} ${fault}`;
  });
}

const alike = (game, model) => game === model || (game.includes('/?') && new RegExp('^' + game.replace(/[.*+^${}()|[\]\\]/g, '\\$&').replace(/\/\\?\?/g, '/\\d+') + '$').test(model));

test('model/GenBlocks.bend does what the game does', { skip: missing() }, async t => {
  mkdirSync('build', { recursive: true });
  const dir = mkdtempSync('build/gen-traces-'), list = cases();
  try {
    const traces = gameRuns(list, dir), runs = await bendRuns(list, traces, dir);
    const bad = [];
    let sold = 0, faults = 0, crafts = 0;
    list.forEach((c, i) => {
      const game = gameLines(c, traces[i]), model = modelLines(c, traces[i], runs[i]);
      // Once something else leaves, the model has failed for good and stops counting.
      const end = game.findIndex(l => l.endsWith(' 1')), upto = end < 0 ? game.length : end;
      if (end >= 0) { faults++; if (!model[end].endsWith(' 1')) bad.push(`${c.name}: no fault at tick ${end + 1}`); }
      const k = game.slice(0, upto).findIndex((l, j) => !alike(l, model[j]));
      if (k >= 0) bad.push(`${c.name}: tick ${k + 1}\n  game  ${game[k]}\n  model ${model[k]}`);
      if (POURS[c.recipe]) {
        // Nothing leaves as an item, so count crafts: full speed but for the start, or what the belt brings.
        const p = game.map(l => +l.split(' ')[1].split(';')[1].split('/')[2]), done = p.filter((x, j) => j && x < p[j - 1]).length;
        const most = c.ticks / crafter[makersOf(c.recipe)[0]].craftTimeTicks * Math.min(1, +c.name.match(/, ([\d.]+) of/)[1]);
        crafts += done;
        if (done < 0.85 * most - 1 || done > most + 1) bad.push(`${c.name}: ${done} crafts, not about ${most}`);
      }
      sold += model.slice(0, upto).reduce((a, l) => a + +l.split(' ')[0], 0);
      if (process.env.SHOW) console.log(c.name, 'sold', model.slice(0, upto).reduce((a, l) => a + +l.split(' ')[0], 0), end < 0 ? '' : `fault at ${end + 1}`);
    });
    t.diagnostic(`${list.length} prints, ${sold} products, ${crafts} crafts that make a liquid, ${faults} with a fault`);
    assert.equal(bad.length, 0, bad.length + ' differ\n' + bad.slice(0, 6).join('\n'));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
