import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

// Two trees that share an item, as Serpulo and Erekir share sand, graphite and others.
const ref = ($ref, name) => ({ $ref, name });
const node = (type, name, parent, root, x, y) => ({ content: ref(type, name), parent: parent && ref(...parent), root, planet: '', requirements: [], objectives: [], x, y });
const tech = [
  node('block', 'core-shard', null, '', 0, 0),
  node('block', 'conveyor', ['block', 'core-shard'], 'serpulo', -80, 80),
  node('item', 'sand', ['block', 'core-shard'], 'serpulo', 80, -80),
  node('item', 'scrap', ['item', 'sand'], 'serpulo', 240, -160),
  node('block', 'core-bastion', null, '', 0, 0),
  node('item', 'sand', ['block', 'core-bastion'], 'erekir', 0, -80),
  node('item', 'beryllium', ['item', 'sand'], 'erekir', 0, -160),
];
const block = (name, planet) => ({ name, localizedName: name, fields: planet ? { databaseTabs: [ref('planet', planet)] } : {}, stats: [], classChain: ['Block'] });
const item = name => ({ name, localizedName: name, fields: {}, stats: [] });

test('tech tree pages draw each tree with the game layout and keep shared nodes apart', t => {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-tech-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const DATA = join(dir, 'data.json'), OUT = join(dir, 'site');
  writeFileSync(DATA, JSON.stringify({
    tech, logic: { statements: [], categories: [], sensors: [], ops: [] },
    content: { block: [block('core-shard', 'serpulo'), block('conveyor'), block('core-bastion', 'erekir')], item: ['sand', 'scrap', 'beryllium'].map(item), liquid: [], unit: [], planet: [], sector: [], status: [], weather: [] }
  }));
  execFileSync(process.execPath, ['gen/gen.mjs'], { env: { ...process.env, DATA, OUT, SECTORS: join(dir, 'none.json'), GUIDES: join(dir, 'none') } });
  const page = slug => readFileSync(join(OUT, 'tech', slug, 'index.html'), 'utf8');
  const hrefs = html => [...html.matchAll(/class="tt-node"[^>]*href="([^"]+)"/g)].map(m => m[1]);
  const serpulo = page('serpulo'), erekir = page('erekir');
  assert.deepEqual(hrefs(serpulo), ['/block/core-shard/', '/block/conveyor/', '/item/sand/', '/item/scrap/']);
  assert.deepEqual(hrefs(erekir), ['/block/core-bastion/', '/item/sand/', '/item/beryllium/']);
  assert.ok(!serpulo.includes('/item/beryllium/') && !erekir.includes('/item/scrap/'), 'a shared item keeps only its own tree\'s children');
  // Game y points up: the conveyor (y=80) sits above the root and sand (y=-80) below it.
  // Bounds start 30 (half a node) + 40 (padding) past the extreme centres, so the root lands at (150,150).
  assert.match(serpulo, /href="\/block\/core-shard\/" style="left:120px;top:120px"/);
  assert.match(serpulo, /href="\/block\/conveyor\/" style="left:40px;top:40px"/);
  assert.match(serpulo, /href="\/item\/sand\/" style="left:200px;top:200px"/);
  // ResearchDialog.View: an exact short diagonal is one straight line, anything else goes across then down.
  const d = serpulo.match(/<path d="([^"]+)"/)[1];
  assert.equal(d, 'M150 150L70 70M150 150L230 230M230 230H390V310');
  assert.match(serpulo, /<script src="\/assets\/tech\.js\?v=/);
});
