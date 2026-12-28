// Opt-in, like general-proofs.mjs: needs the Bend toolchain.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { test } from 'node:test';

const fixture = JSON.parse(readFileSync('tests/fixtures/model-blocks.json', 'utf8'));
const constructors = {
  'silicon-smelter': 'Smelter', conveyor: 'Conveyor',
  'titanium-conveyor': 'Titanium', 'power-node': 'Node'
};

function check(blocks) {
  let source = 'import Base\nimport ../../model/Game.bend as Game\n';
  for (const [name, constructor] of Object.entries(constructors)) {
    const { size, requirements } = blocks[name];
    const cost = Object.values(requirements).reduce((sum, n) => sum + n, 0);
    for (const [fn, value] of [['size', size], ['cost', cost]]) {
      source += `\ndef ${constructor}_${fn}() -> {Game.${fn}(Game.${constructor}{}) == ${value}n : Nat}:\n  {==}\n`;
    }
  }
  mkdirSync('build', { recursive: true });
  const dir = mkdtempSync('build/model-data-');
  try {
    writeFileSync(dir + '/check.bend', source);
    return execFileSync(process.env.BEND || 'bend', [dir + '/check.bend', '--verdict'], {
      encoding: 'utf8', stdio: 'pipe', timeout: 120000
    }).trim();
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

function extract(data) {
  const blocks = {};
  for (const name of Object.keys(constructors)) {
    const block = data.content.block.find(b => b.name === name);
    const stat = key => block.stats.find(s => s.stat === key)?.values[0].args;
    const consumer = type => block.fields.consumers.find(c => c.$class === type);
    const items = list => list && Object.fromEntries(list.map(s => [s.item, s.amount]));
    const [width, height] = stat('size')[0].split('x').map(Number);
    assert.equal(width, height, `${name} is not square`);
    blocks[name] = {
      id: block.id,
      size: width,
      requirements: items(stat('buildCost')[0]),
      speed: block.fields.speed ?? null,
      displayedSpeed: block.fields.displayedSpeed ?? null,
      itemCapacity: block.fields.itemCapacity ?? null,
      craftTime: block.fields.craftTime ?? null,
      consumesItems: items(consumer('ConsumeItems')?.items) ?? null,
      consumesPower: consumer('ConsumePower')?.usage ?? null,
      outputItems: items(block.fields.outputItems) ?? null,
      laserRange: block.fields.laserRange ?? null,
      maxNodes: block.fields.maxNodes ?? null
    };
  }
  return { version: data.version, blocks };
}

test('fixture size and cost match model/Game.bend', () => {
  assert.equal(check(fixture.blocks), 'ALL PROOFS CHECK');
});

test('Bend rejects a wrong cost', () => {
  const wrong = structuredClone(fixture.blocks);
  wrong['silicon-smelter'].requirements.lead += 1;
  assert.throws(() => check(wrong), err => {
    const diagnostic = err.stdout + err.stderr;
    assert.ok(diagnostic.includes('Location: Smelter_cost'), diagnostic);
    assert.match(diagnostic, /expected : 55n\s+- observed : 56n/);
    return true;
  });
});

test('fixture matches the game dump', {
  skip: !existsSync('build/data.json') && 'build/data.json is absent; run ./build.sh to check the fixture against it'
}, () => {
  assert.deepEqual(fixture, extract(JSON.parse(readFileSync('build/data.json', 'utf8'))));
});
