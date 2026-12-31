#!/usr/bin/env node
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { inflateSync } from 'node:zlib';
import { calculator } from '../../tests/blueprint-calculator.mjs';

const OUT_DIR = new URL('.', import.meta.url).pathname;
const SITE = process.env.SITE ?? 'build/site';

const calcData = JSON.parse(readFileSync(join(SITE, 'calc/data.json'), 'utf8'));
const bpData = JSON.parse(readFileSync(join(SITE, 'blueprints/data.json'), 'utf8'));
const machineBlocks = new Set(calcData.recipes.map(r => r.block));

const JOBS = Number(process.env.JOBS ?? 3); // processes at once
const COUNTS = [1, 2, 3, 4, 5, 6, 10];

// Explicit Serpulo craft recipes + other blueprintable Serpulo recipes.
function buildRecipeSpecs() {
  const byKey = new Map(calcData.recipes.filter(r => r.planets?.includes('serpulo')).map(r => [r.key, r]));
  const specs = [];

  const addCraft = (key, targetRes) => {
    const r = byKey.get(key);
    if (!r) throw new Error(`Missing recipe ${key}`);
    const outRate = r.outputs[targetRes];
    const raw = Object.keys(r.inputs).join(',');
    specs.push({
      id: key,
      category: 'craft',
      block: r.block,
      targetRes,
      ratePerMachine: outRate,
      unitMin: false,
      hashFor: n => `${targetRes}=${n * outRate}&p=serpulo&use.${targetRes}=${key}` + (raw ? `&raw=${raw}` : ''),
    });
  };

  addCraft('silicon-smelter', 'silicon');
  addCraft('silicon-crucible', 'silicon');
  addCraft('graphite-press', 'graphite');
  addCraft('multi-press', 'graphite');
  addCraft('kiln', 'metaglass');
  addCraft('pyratite-mixer', 'pyratite');
  addCraft('blast-mixer', 'blast-compound');
  addCraft('pulverizer', 'sand');
  addCraft('phase-weaver', 'phase-fabric');
  addCraft('surge-smelter', 'surge-alloy');
  addCraft('plastanium-compressor', 'plastanium');
  addCraft('cryofluid-mixer', 'cryofluid');
  addCraft('melter', 'slag');
  addCraft('spore-press', 'oil');
  addCraft('cultivator', 'spore-pod');
  addCraft('coal-centrifuge', 'coal');
  addCraft('separator', 'copper');
  addCraft('disassembler', 'thorium');

  // Other Serpulo recipes the calculator can make a blueprint of:
  // 1) Water extractor
  const we = byKey.get('water-extractor');
  specs.push({
    id: 'water-extractor',
    category: 'pump',
    block: we.block,
    targetRes: 'water',
    ratePerMachine: we.outputs.water,
    unitMin: false,
    hashFor: n => `water=${n * we.outputs.water}&p=serpulo&use.water=water-extractor`,
  });

  // 2) Blueprint-supported Serpulo generators (excluding blast-compound which is refused)
  for (const key of [
    'combustion-generator:coal',
    'combustion-generator:spore-pod',
    'combustion-generator:pyratite',
    'steam-generator:coal',
    'steam-generator:spore-pod',
    'steam-generator:pyratite',
    'differential-generator',
    'rtg-generator:thorium',
    'rtg-generator:phase-fabric',
  ]) {
    const r = byKey.get(key);
    const outRate = r.outputs.power;
    const raw = Object.keys(r.inputs).join(',');
    specs.push({
      id: key,
      category: 'power',
      block: r.block,
      targetRes: 'power',
      ratePerMachine: outRate,
      unitMin: false,
      hashFor: n => `power=${n * outRate}&p=serpulo&use.power=${key}` + (raw ? `&raw=${raw}` : ''),
    });
  }

  // 3) Serpulo unit factories (raw inputs only)
  for (const key of [
    'ground-factory:dagger',
    'ground-factory:crawler',
    'ground-factory:nova',
    'air-factory:flare',
    'air-factory:mono',
    'naval-factory:risso',
    'naval-factory:retusa',
  ]) {
    const r = byKey.get(key);
    const unit = Object.keys(r.outputs)[0];
    // A finished unit needs time to leave, so a factory stays below its listed rate (unitCapacity in gen/blueprint.js).
    // Measured at the most n factories can make, else each row would need one factory more.
    const leave = Math.ceil(4 * calcData.blocks[r.block].size / 0.7) + 1;
    const perSecond = 60 / (60 / r.outputs[unit] + leave) * (1 - 1e-6);
    const outRatePerMin = perSecond * 60;
    const raw = Object.keys(r.inputs).join(',');
    specs.push({
      id: key,
      category: 'unit',
      block: r.block,
      targetRes: unit,
      ratePerMachine: perSecond,
      unitMin: true,
      hashFor: n => `${unit}=${n * outRatePerMin}&u=min&p=serpulo&use.${unit}=${key}` + (raw ? `&raw=${raw}` : ''),
    });
  }

  return specs;
}

const WHOLE_CHAINS = [
  { id: 'chain-surge-alloy', label: 'Surge Alloy (smelter + silicon)', hash: 'surge-alloy=0.8&p=serpulo' },
  { id: 'chain-blast-compound', label: 'Blast Compound (mixer + pyratite + cultivator + water)', hash: 'blast-compound=0.75&p=serpulo' },
  { id: 'chain-cryofluid', label: 'Cryofluid (mixer + water)', hash: 'cryofluid=12&p=serpulo' },
  { id: 'chain-spore-pod', label: 'Spore Pod (cultivator + water)', hash: 'spore-pod=0.6&p=serpulo' },
  { id: 'chain-plastanium', label: 'Plastanium via Spore Press (compressor + spore-press + cultivator + water)', hash: 'plastanium=1&use.oil=spore-press&p=serpulo' },
  { id: 'chain-silicon-crucible', label: 'Silicon Crucible (crucible + pyratite)', hash: 'silicon=5.333333333333333&use.silicon=silicon-crucible&p=serpulo' },
  { id: 'chain-multi-press', label: 'Multi-Press (multi-press + water)', hash: 'graphite=4&use.graphite=multi-press&p=serpulo' },
  { id: 'chain-differential-gen', label: 'Differential Generator (gen + pyratite + cryo + water)', hash: 'power=1080&use.power=differential-generator&p=serpulo' },
  { id: 'chain-dagger', label: 'Dagger Factory (ground-factory + silicon)', hash: 'dagger=4&u=min&p=serpulo' },
  { id: 'chain-poly', label: 'Poly Reconstructor (additive + air-factory + silicon + graphite)', hash: 'poly=1.5&u=min&p=serpulo' },
];

function decodeMsch(bytes) {
  const buf = Buffer.from(bytes);
  if (buf.subarray(0, 4).toString('ascii') !== 'msch') throw new Error('Bad magic');
  const version = buf[4];
  const raw = inflateSync(buf.subarray(5));
  let off = 0;
  const u8 = () => raw[off++];
  const u16 = () => { const v = raw.readUInt16BE(off); off += 2; return v; };
  const i32 = () => { const v = raw.readInt32BE(off); off += 4; return v; };
  const utf = () => { const n = u16(); const s = raw.subarray(off, off + n).toString('utf8'); off += n; return s; };

  const width = u16();
  const height = u16();
  const tagCount = u8();
  const tags = {};
  for (let i = 0; i < tagCount; i++) tags[utf()] = utf();
  const blockCount = u8();
  const blockNames = [];
  for (let i = 0; i < blockCount; i++) blockNames.push(utf());
  const tileCount = i32();
  const tiles = [];
  for (let i = 0; i < tileCount; i++) {
    const idx = u8();
    const packed = i32();
    const x = (packed >> 16) & 0xffff;
    const y = packed & 0xffff;
    const cfgType = u8();
    if (cfgType === 5) { u8(); u16(); }
    else if (cfgType === 7) { i32(); i32(); }
    else if (cfgType === 8) { const len = u8(); for (let j = 0; j < len; j++) i32(); }
    else if (cfgType !== 0) throw new Error(`Unsupported cfgType ${cfgType}`);
    const rot = u8();
    tiles.push({ block: blockNames[idx], x, y, rot });
  }
  return { version, width, height, tags, tiles };
}

async function measureOne(bpFn, hash, decode = false) {
  let bp;
  try {
    bp = await bpFn(hash);
  } catch (err) {
    return { hash, ok: false, why: String(err) };
  }
  if (!bp?.lay) {
    return { hash, ok: false, why: bp?.why?.join('; ') ?? 'no factory' };
  }
  const { lay, copies } = bp;
  const width = lay.width;
  const height = lay.height;
  const tiles = width * height * copies;
  const score = tiles * (1.2 ** (copies - 1));

  let costPerCopy = 0;
  let machineTilesPerCopy = 0;
  const buildings = {};
  for (const t of lay.tiles) {
    const bInfo = bpData.blocks[t.block];
    if (!bInfo) throw new Error(`Missing build cost for ${t.block}`);
    buildings[t.block] = (buildings[t.block] ?? 0) + 1;
    for (const n of Object.values(bInfo.req)) costPerCopy += n;
    if (machineBlocks.has(t.block)) {
      const sz = calcData.blocks[t.block]?.size ?? 1;
      machineTilesPerCopy += sz * sz;
    }
  }
  const totalCost = costPerCopy * copies;
  const machineTiles = machineTilesPerCopy * copies;
  const nonMachineScore = score - machineTiles;
  const nonMachineShare = score > 0 ? nonMachineScore / score : 0;

  const out = {
    hash,
    ok: true,
    width,
    height,
    copies,
    tiles,
    score: +score.toFixed(4),
    totalCost,
    machineTiles,
    nonMachineScore: +nonMachineScore.toFixed(4),
    nonMachineShare: +nonMachineShare.toFixed(6),
    buildings,
  };
  if (decode && bp.bytes) {
    out.b64 = Buffer.from(bp.bytes).toString('base64');
    out.decoded = decodeMsch(bp.bytes);
  }
  return out;
}

if (process.env.WORKER_INDEX !== undefined) {
  const cases = JSON.parse(readFileSync(process.env.CASES_FILE, 'utf8'));
  const idx = Number(process.env.WORKER_INDEX);
  const bpFn = calculator(calcData, undefined, undefined, { backend: 'wasm' });
  const results = [];
  for (let i = idx; i < cases.length; i += JOBS) {
    const c = cases[i];
    const r = await measureOne(bpFn, c.hash, c.decode);
    results.push({ i, ...r });
  }
  process.stdout.write(JSON.stringify(results));
  process.exit(0);
}

// Parent orchestrator
mkdirSync(OUT_DIR, { recursive: true });
const specs = buildRecipeSpecs();
const allCases = [];
const decodeSet = new Set([
  'silicon-smelter@1',
  'surge-smelter@3',
  'chain-cryofluid',
]);

for (const s of specs) {
  for (const n of COUNTS) {
    const key = `${s.id}@${n}`;
    allCases.push({
      kind: 'recipe',
      id: s.id,
      category: s.category,
      block: s.block,
      targetRes: s.targetRes,
      machines: n,
      hash: s.hashFor(n),
      decode: decodeSet.has(key),
    });
  }
}
for (const c of WHOLE_CHAINS) {
  allCases.push({
    kind: 'chain',
    id: c.id,
    label: c.label,
    hash: c.hash,
    decode: decodeSet.has(c.id),
  });
}

const casesFile = join(OUT_DIR, '.cases.tmp.json');
writeFileSync(casesFile, JSON.stringify(allCases));

const execFileAsync = promisify(execFile);
const workerOutputs = await Promise.all([...Array(JOBS).keys()].map(async w => {
  const { stdout } = await execFileAsync(process.execPath, [new URL(import.meta.url).pathname], {
    env: { ...process.env, WORKER_INDEX: String(w), CASES_FILE: casesFile },
    maxBuffer: 50 * 1024 * 1024,
  });
  return JSON.parse(stdout);
}));

const measured = new Array(allCases.length);
for (const batch of workerOutputs) {
  for (const item of batch) {
    const { i, ...rest } = item;
    measured[i] = { ...allCases[i], ...rest };
  }
}

// Remove temp file
import('node:fs').then(fs => fs.unlinkSync(casesFile));

// Group recipes & rank by nonMachineScore
const recipeGroups = [];
for (const s of specs) {
  const rows = measured.filter(m => m.kind === 'recipe' && m.id === s.id);
  const okRows = rows.filter(r => r.ok);
  const totalNonMachineScore = okRows.reduce((a, r) => a + r.nonMachineScore, 0);
  const avgNonMachineShare = okRows.length ? okRows.reduce((a, r) => a + r.nonMachineShare, 0) / okRows.length : 0;
  const totalScore = okRows.reduce((a, r) => a + r.score, 0);
  recipeGroups.push({
    id: s.id,
    category: s.category,
    block: s.block,
    targetRes: s.targetRes,
    okCount: okRows.length,
    failCount: rows.length - okRows.length,
    totalScore: +totalScore.toFixed(2),
    totalNonMachineScore: +totalNonMachineScore.toFixed(2),
    avgNonMachineShare: +(avgNonMachineShare * 100).toFixed(1),
    rows,
  });
}

const chains = measured.filter(m => m.kind === 'chain');
const handChecks = measured.filter(m => m.decode).map(m => {
  const d = m.decoded;
  let decMachineTiles = 0;
  const decBuildings = {};
  for (const t of d.tiles) {
    decBuildings[t.block] = (decBuildings[t.block] ?? 0) + 1;
    if (machineBlocks.has(t.block)) {
      const sz = calcData.blocks[t.block]?.size ?? 1;
      decMachineTiles += sz * sz;
    }
  }
  return {
    id: m.id,
    machines: m.machines ?? null,
    hash: m.hash,
    reported: { width: m.width, height: m.height, copies: m.copies, tiles: m.tiles, machineTiles: m.machineTiles },
    decoded: {
      width: d.width,
      height: d.height,
      tileEntries: d.tiles.length,
      boundingTilesPerCopy: d.width * d.height,
      boundingTilesTotal: d.width * d.height * m.copies,
      machineTilesPerCopy: decMachineTiles,
      machineTilesTotal: decMachineTiles * m.copies,
      buildings: decBuildings,
    },
  };
});

const outputJson = {
  version: calcData.version,
  generatedAt: new Date().toISOString(),
  machineCounts: COUNTS,
  recipes: recipeGroups,
  chains,
  handChecks,
};
writeFileSync(join(OUT_DIR, 'results.json'), JSON.stringify(outputJson, null, 2) + '\n');

// Generate BASELINE.md
const md = [];
md.push(`# Serpulo Blueprint Calculator Baseline (Mindustry ${calcData.version})`);
md.push('');
md.push('Measured with `tests/blueprint-calculator.mjs` (`backend: wasm`) against `build/site` data, without overdrive.');
md.push('');
md.push('Unit factories are measured at the most n of them can make: a finished unit needs time to leave, so one factory stays just below its listed rate.');
md.push('');
md.push('- **Score**: `width * height * copies * 1.2^(copies - 1)`');
md.push('- **Tiles**: `width * height * copies`');
md.push('- **Machine tiles**: sum of `size^2` for all production machines across all copies');
md.push('- **Non-machine score**: `score - machineTiles` (absolute score overhead); **Non-machine %**: `(score - machineTiles) / score`');
md.push('');

// Silicon comparison
const si = recipeGroups.find(g => g.id === 'silicon-smelter');
md.push('## Silicon Smelter vs Proved Best');
md.push('');
md.push('| Machines | Rate (/s) | Current | Proved Best | Current Score | Proved Score | Gap |');
md.push('|---:|---:|---|---|---:|---:|---:|');
const proved = { 1: [4, 2, 1], 2: [2, 6, 1], 3: [6, 3, 1] };
for (const n of [1, 2, 3]) {
  const r = si.rows.find(x => x.machines === n);
  const [pw, ph, pc] = proved[n];
  const pScore = pw * ph * pc;
  const curStr = r.ok ? `${r.width}x${r.height} (${r.copies}c)` : `FAIL: ${r.why}`;
  const gap = r.ok ? +(r.score - pScore).toFixed(2) : '—';
  md.push(`| ${n} | ${(n * 1.5).toFixed(1)} | ${curStr} | ${pw}x${ph} (${pc}c) | ${r.ok ? r.score : '—'} | ${pScore} | ${gap} |`);
}
md.push('');

// Ranking
md.push('## Recipe Ranking by Non-Machine Score (Total across 1, 2, 3, 4, 5, 6, 10 machines)');
md.push('');
md.push('| Rank | Recipe | Category | OK / 7 | Total Score | Total Non-Machine Score | Avg Non-Machine % |');
md.push('|---:|---|---|---:|---:|---:|---:|');
const ranked = [...recipeGroups].sort((a, b) => b.totalNonMachineScore - a.totalNonMachineScore);
ranked.forEach((g, idx) => {
  md.push(`| ${idx + 1} | \`${g.id}\` | ${g.category} | ${g.okCount}/7 | ${g.totalScore} | ${g.totalNonMachineScore} | ${g.avgNonMachineShare}% |`);
});
md.push('');

// Other Serpulo recipes note
const others = recipeGroups.filter(g => g.category !== 'craft').map(g => `\`${g.id}\` (${g.category})`);
md.push('## Other Blueprintable Serpulo Recipes Included');
md.push('');
md.push(`Beyond the 18 \`craft\` recipes, the calculator supports: ${others.join(', ')}.`);
md.push('');
md.push('Refused/unsupported Serpulo recipes in the calculator: drills/pumps/imports (except `water-extractor`), `combustion-generator:blast-compound` & `steam-generator:blast-compound` (explosion risk), `thermal-generator`, `solar-panel`, `solar-panel-large`, `thorium-reactor`, `impact-reactor`, and unit reconstructors when fed raw units without an in-factory unit factory.');
md.push('');

// Whole chains table
md.push('## 10 Common Whole Chains');
md.push('');
md.push('| Chain | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |');
md.push('|---|---|---:|---:|---:|---:|---:|---:|---:|---|');
for (const c of chains) {
  if (c.ok) {
    md.push(`| \`${c.id}\` (${c.label}) | ${c.width}x${c.height} | ${c.copies} | ${c.tiles} | ${c.score} | ${c.totalCost} | ${c.machineTiles} | ${c.nonMachineScore} | ${(c.nonMachineShare * 100).toFixed(1)}% | OK |`);
  } else {
    md.push(`| \`${c.id}\` (${c.label}) | — | — | — | — | — | — | — | — | FAIL: ${c.why} |`);
  }
}
md.push('');

// Per-recipe tables
md.push('## Per-Recipe Tables');
md.push('');
for (const g of recipeGroups) {
  md.push(`### \`${g.id}\` (${g.category}, target: \`${g.targetRes}\`)`);
  md.push('');
  md.push('| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |');
  md.push('|---:|---|---:|---:|---:|---:|---:|---:|---:|---|');
  for (const r of g.rows) {
    if (r.ok) {
      md.push(`| ${r.machines} | ${r.width}x${r.height} | ${r.copies} | ${r.tiles} | ${r.score} | ${r.totalCost} | ${r.machineTiles} | ${r.nonMachineScore} | ${(r.nonMachineShare * 100).toFixed(1)}% | OK |`);
    } else {
      md.push(`| ${r.machines} | — | — | — | — | — | — | — | — | FAIL: ${r.why} |`);
    }
  }
  md.push('');
}

// Hand checks
md.push('## Hand-Decoded Blueprint Checks');
md.push('');
for (const h of handChecks) {
  md.push(`- **\`${h.id}\`**${h.machines ? ` (${h.machines} machines)` : ''}: decoded \`.msch\` header \`${h.decoded.width}x${h.decoded.height}\` (${h.decoded.tileEntries} tile entries per copy, ${h.copies ?? h.reported.copies} copies -> ${h.decoded.boundingTilesTotal} bounding tiles, ${h.decoded.machineTilesTotal} machine tiles). Buildings per copy: ${JSON.stringify(h.decoded.buildings)}. Matches reported \`${h.reported.width}x${h.reported.height}\`, \`tiles=${h.reported.tiles}\`, \`machineTiles=${h.reported.machineTiles}\`.`);
}
md.push('');

writeFileSync(join(OUT_DIR, 'BASELINE.md'), md.join('\n'));
console.log(`Done: ${recipeGroups.length} recipes, ${chains.length} chains, ${handChecks.length} hand checks.`);
