import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

test('affinities link usable floors and show capped full-footprint boosts', t => {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-affinities-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const floor = (name, localizedName, attributes, drownTime = 0) => ({
    name, localizedName, classChain: ['Floor'], stats: [], fields: { attributes, drownTime }
  });
  const block = [
    floor('hotrock', 'Hot Rock', { heat: .5, water: -.5 }),
    floor('magmarock', 'Magma Rock', { heat: .75 }),
    floor('molten-slag', 'Slag', { heat: .85 }, 230),
    floor('rhyolite', 'Rhyolite', { water: -1 }),
    {
      name: 'water-extractor', localizedName: 'Water Extractor', classChain: ['SolidPump'],
      fields: { baseEfficiency: 1, size: 2 },
      stats: [{ stat: 'affinities', label: 'Affinities', values: [
        { args: [true, { $class: 'Attribute', name: 'water' }, true, 1, false] }
      ] }]
    },
    {
      name: 'silicon-crucible', localizedName: 'Silicon Crucible', classChain: ['AttributeCrafter'],
      fields: { maxBoost: 1, size: 3 },
      stats: [{ stat: 'affinities', label: 'Affinities', values: [
        { args: [true, { $class: 'Attribute', name: 'heat' }, false, 1.35, [{ item: 'silicon', amount: 8 }], 1.35, 90] }
      ] }]
    }
  ];
  const DATA = join(dir, 'data.json');
  writeFileSync(DATA, JSON.stringify({
    tech: [], logic: { statements: [], categories: [], sensors: [], ops: [] },
    content: { block, item: [], liquid: [], unit: [], planet: [], sector: [], status: [], weather: [] }
  }));
  execFileSync(process.execPath, ['gen/gen.mjs'], { env: { ...process.env, DATA, OUT: dir, GUIDES: join(dir, 'none') } });
  const affinities = name => readFileSync(join(dir, 'block', name, 'index.html'), 'utf8')
    .match(/<th>Affinities<\/th><td>(.*?)<\/td>/s)[1];
  const crucible = affinities('silicon-crucible');
  assert.match(crucible, /href="\/block\/hotrock\/"[^>]*><b[^>]*>\+67\.5%<\/b><span>Hot Rock<\/span>/);
  assert.match(crucible, /href="\/block\/magmarock\/"[^>]*><b[^>]*>\+100%<\/b><span>Magma Rock<\/span>/);
  assert.doesNotMatch(crucible, /molten-slag/);
  const extractor = affinities('water-extractor');
  assert.match(extractor, /-50%<\/b><span>Hot Rock<\/span>/);
  assert.doesNotMatch(extractor, /rhyolite/);
});
