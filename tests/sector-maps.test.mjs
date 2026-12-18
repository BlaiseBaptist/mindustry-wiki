import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

test('sector pages publish the matching map for presets and generated sectors', t => {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-maps-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const DATA = join(dir, 'data.json'), OUT = join(dir, 'site'), SECTORS = join(dir, 'scan', 'sectors.json');
  const sector = [{ name: 'onset', localizedName: 'Onset', fields: {}, stats: [] }];
  writeFileSync(DATA, JSON.stringify({
    tech: [], logic: { statements: [], categories: [], sensors: [], ops: [] },
    content: { block: [], item: [], liquid: [], unit: [], planet: [], sector, status: [], weather: [] }
  }));
  mkdirSync(join(dir, 'scan/maps'), { recursive: true });
  const scan = { w: 300, h: 200, threat: 0.2 };
  writeFileSync(SECTORS, JSON.stringify({
    erekir: [{ ...scan, id: 10, preset: 'onset', map: 'erekir-10.png' }],
    serpulo: [{ ...scan, id: 10, map: 'serpulo-10.png' }, { ...scan, id: 11 }]
  }));
  for (const planet of ['erekir', 'serpulo']) writeFileSync(join(dir, 'scan/maps', planet + '-10.png'), planet);
  execFileSync(process.execPath, ['gen/gen.mjs'], { env: { ...process.env, DATA, SECTORS, OUT, GUIDES: join(dir, 'none') } });
  const page = slug => readFileSync(join(OUT, 'sector', slug, 'index.html'), 'utf8');
  for (const [slug, planet] of [['onset', 'erekir'], ['serpulo-10', 'serpulo']]) {
    const src = `/maps/${planet}-10.png`;
    assert.equal(readFileSync(join(OUT, src), 'utf8'), planet);
    assert.ok(page(slug).includes(`<img src="${src}"`));
    assert.ok(page(slug).includes(`href="${src}"`));
  }
  assert.doesNotMatch(page('serpulo-11'), /class="sector-map"/);
});

test('sectors with tile data get the interactive viewer with named kinds and resource tags', t => {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-maps-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const DATA = join(dir, 'data.json'), OUT = join(dir, 'site'), SECTORS = join(dir, 'scan', 'sectors.json');
  const block = (name, localizedName, $class, fields = {}) => ({ name, localizedName, classChain: [$class, 'Block'], fields: { $class, ...fields }, stats: [] });
  writeFileSync(DATA, JSON.stringify({
    tech: [], logic: { statements: [], categories: [], sensors: [], ops: [] },
    content: {
      block: [
        block('sand-floor', 'Sand', 'Floor', { itemDrop: { $ref: 'item', name: 'sand' } }),
        block('shallow-water', 'Water', 'Floor', { liquidDrop: { $ref: 'liquid', name: 'water' } }),
        block('ore-copper', 'Copper', 'OreBlock', { itemDrop: { $ref: 'item', name: 'copper' }, wallOre: false }),
        block('graphitic-wall', 'Graphitic Wall', 'StaticWall', { itemDrop: { $ref: 'item', name: 'graphite' } }),
        block('core-shard', 'Core: Shard', 'CoreBlock')
      ],
      item: ['sand', 'copper', 'graphite'].map(name => ({ name, localizedName: name[0].toUpperCase() + name.slice(1), fields: {}, stats: [] })),
      liquid: [{ name: 'water', localizedName: 'Water', fields: {}, stats: [] }],
      unit: [], planet: [], sector: [], status: [], weather: []
    }
  }));
  mkdirSync(join(dir, 'scan/maps'), { recursive: true });
  mkdirSync(join(OUT, 'icons/block'), { recursive: true });
  writeFileSync(join(OUT, 'icons/block/core-shard.png'), 'icon');
  writeFileSync(SECTORS, JSON.stringify({ serpulo: [{ id: 7, map: 'serpulo-7.png', w: 2, h: 2, threat: 0, ores: { copper: 1 }, wallOres: { graphite: 1 }, liquids: { water: 1 } }] }));
  writeFileSync(join(dir, 'scan/maps/serpulo-7.png'), 'png');
  writeFileSync(join(dir, 'scan/maps/serpulo-7.tiles'), 'tiles');
  const raw = {
    w: 2, h: 2, player: 'sharded',
    kinds: [['sand-floor', 'ore-copper', 'air', '', 1], ['sand-floor', 'air', 'graphitic-wall', '', 2], ['shallow-water', 'air', 'air', '', 3], ['sand-floor', 'air', 'core-shard', 'sharded', 4]],
    cores: [{ x: 1, y: 0, block: 'core-shard', size: 3, team: 'sharded' }], spawns: [[0, 1]],
    buildings: [[1, 0, 'core-shard', 3, 2], [0, 1, 'graphitic-wall', 1, 0]]
  };
  writeFileSync(join(dir, 'scan/maps/serpulo-7.json'), JSON.stringify(raw));
  execFileSync(process.execPath, ['gen/gen.mjs'], { env: { ...process.env, DATA, SECTORS, OUT, GUIDES: join(dir, 'none') } });
  const page = readFileSync(join(OUT, 'sector/serpulo-7/index.html'), 'utf8');
  assert.match(page, /<figure class="sector-map" data-map="\/maps\/serpulo-7"/);
  assert.match(page, /src="\/assets\/map\.js\?v=/);
  assert.ok(page.includes('<img src="/maps/serpulo-7.png"'), 'static map stays as the fallback');
  for (const key of ['item:copper', 'item:graphite', 'liquid:water']) assert.ok(page.includes(`data-res="${key}"`), key);
  assert.equal(readFileSync(join(OUT, 'maps/serpulo-7.tiles'), 'utf8'), 'tiles');
  const meta = JSON.parse(readFileSync(join(OUT, 'maps/serpulo-7.json'), 'utf8'));
  assert.deepEqual(meta.kinds.map(k => k[5]), ['item:copper', 'item:graphite', 'liquid:water', '']);
  // Drill planner flags: what a floor drill mines (the overlay ore wins over the floor) and whether it can be built on.
  assert.deepEqual(meta.kinds.map(k => k.slice(6)), [['copper', 1], ['sand', 0], ['', 1], ['sand', 0]]);
  assert.match(page, /data-planet="serpulo" data-drills="\/maps\/drills\.json" data-encoder="\/assets\/blueprint\.js\?v=/);
  assert.match(page, /src="\/assets\/drills\.js\?v=/);
  const drills = JSON.parse(readFileSync(join(OUT, 'maps/drills.json'), 'utf8'));
  assert.deepEqual(Object.keys(drills.items), ['sand', 'copper', 'graphite']);
  assert.equal(meta.names['ore-copper'], 'Copper ore');
  assert.equal(meta.names['graphitic-wall'], 'Graphitic Wall');
  assert.equal(meta.cores[0].name, 'Core: Shard');
  assert.deepEqual(meta.spawns, [[0, 1]]);
  assert.deepEqual(meta.buildings, [[1, 0, 'core-shard', 3, 2]]);
  delete raw.buildings;
  writeFileSync(join(dir, 'scan/maps/serpulo-7.json'), JSON.stringify(raw));
  execFileSync(process.execPath, ['gen/gen.mjs'], { env: { ...process.env, DATA, SECTORS, OUT, GUIDES: join(dir, 'none') } });
  assert.deepEqual(JSON.parse(readFileSync(join(OUT, 'maps/serpulo-7.json'), 'utf8')).buildings, []);
});

test('planets with globe data get a globe with sector pages, scan summaries and links back from sectors', t => {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-globe-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const DATA = join(dir, 'data.json'), OUT = join(dir, 'site'), SECTORS = join(dir, 'scan', 'sectors.json'), GLOBE = join(dir, 'scan', 'globe.json');
  writeFileSync(DATA, JSON.stringify({
    tech: [], logic: { statements: [], categories: [], sensors: [], ops: [] },
    content: {
      block: [], item: [{ name: 'copper', localizedName: 'Copper', fields: {}, stats: [] }], liquid: [], unit: [],
      planet: [{ name: 'serpulo', localizedName: 'Serpulo', fields: {}, stats: [] }],
      sector: [{ name: 'groundZero', localizedName: 'Ground Zero', fields: { planet: { $ref: 'planet', name: 'serpulo' } }, stats: [] }],
      status: [], weather: []
    }
  }));
  mkdirSync(join(dir, 'scan/maps'), { recursive: true });
  writeFileSync(SECTORS, JSON.stringify({ serpulo: [
    { id: 15, preset: 'groundZero', w: 2, h: 2, threat: 0.1, capture: 10, ores: { copper: 40 }, wallOres: {}, liquids: {} },
    { id: 3, w: 2, h: 2, threat: 0.6, base: true, ores: { copper: 5 } }
  ] }));
  const sector = (id, preset, landable) => ({ id, preset, landable, threat: 0.3, base: false, center: [0, 0, 1], outline: [0, .1, 1, .1, 0, 1, 0, -.1, 1] });
  writeFileSync(GLOBE, JSON.stringify({ serpulo: { atmosphere: '3c1b8f', corners: [0, 0, 1, 1, 0, 0, 0, 1, 0], tiles: [[0, 1, 2]], colors: 'a7896f', owner: [15],
    sectors: [sector(15, 'groundZero', true), sector(3, null, true), sector(4, null, false)] } }));
  execFileSync(process.execPath, ['gen/gen.mjs'], { env: { ...process.env, DATA, SECTORS, GLOBE, OUT, GUIDES: join(dir, 'none') } });
  const globe = JSON.parse(readFileSync(join(OUT, 'maps/globe-serpulo.json'), 'utf8'));
  const [gz, s3, s4] = globe.sectors;
  assert.equal(gz.name, 'Ground Zero');
  assert.equal(gz.url, '/sector/groundZero/');
  assert.deepEqual(gz.ores, [['item:copper', 40]]);
  assert.equal(gz.waves, 10);
  assert.equal(s3.url, '/sector/serpulo-3/');
  assert.equal(s3.base, true);
  assert.equal(s4.land, false);
  assert.equal(s4.url, undefined);
  assert.deepEqual(globe.resources, { 'item:copper': { name: 'Copper', icon: '' } });
  const planet = readFileSync(join(OUT, 'planet/serpulo/index.html'), 'utf8');
  assert.match(planet, /<section id="globe">.*data-globe="\/maps\/globe-serpulo.json"/s);
  assert.match(planet, /data-mode="threat"/);
  for (const [slug, id] of [['groundZero', 15], ['serpulo-3', 3]])
    assert.ok(readFileSync(join(OUT, 'sector', slug, 'index.html'), 'utf8').includes(`href="/planet/serpulo/?sector=${id}#globe"`));
});
