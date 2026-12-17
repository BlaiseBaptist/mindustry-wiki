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
