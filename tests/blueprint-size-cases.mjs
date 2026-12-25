import { readFileSync } from 'node:fs';

// Preserve the simulation cohort, including the deliberate order-sensitive
// requests. The additional cases measure size only, not simulated throughput.
export function simulationCases() {
  return readFileSync(new URL('./blueprint-sim-cases.txt', import.meta.url), 'utf8')
    .split(/\r?\n/).filter(line => line && !line.startsWith('#')).map(line => {
      const [name, hash, seconds, repeat, startup] = line.split('|');
      return { name, hash, seconds, repeat, startup };
    });
}

export function originalCases() {
  const cases = simulationCases();
  // Fixed demand ladders, not a sample of whichever layouts happen to fit.
  const items = [.25, .75, 1.25, 2, 3.5, 5, 8, 11, 16, 24];
  const liquids = [5, 9, 15, 24, 36, 48, 72, 96, 144, 180];
  const units = [.25, .5, .75, 1.1, 1.5, 1.9, 2.5, 3, 4.5, 6];
  const power = [60, 120, 240, 360, 540, 720, 900, 1200, 1800, 2400];
  function series(name, target, rates, options = '', planet = 'serpulo') {
    for (const rate of rates) {
      const hash = target + '=' + rate + '&p=' + planet + (options && '&' + options);
      cases.push({ name: 'size-' + name + '-' + rate, hash });
    }
  }

  for (const res of ['silicon', 'graphite', 'metaglass', 'pyratite', 'blast-compound', 'phase-fabric',
    'surge-alloy', 'spore-pod', 'plastanium']) series(res, res, items);
  for (const [target, recipe, raw] of [
    ['silicon', 'silicon-crucible', 'pyratite'], ['graphite', 'multi-press', 'water'],
    ['sand', 'pulverizer', 'scrap'], ['coal', 'coal-centrifuge', 'oil'],
    ['surge-alloy', 'surge-smelter', 'silicon'], ['plastanium', 'plastanium-compressor', 'oil'],
    ['blast-compound', 'blast-mixer', 'pyratite,spore-pod'], ['spore-pod', 'cultivator', 'water']
  ]) series(recipe, target, items, 'use.' + target + '=' + recipe + '&raw=' + raw);

  for (const [name, target, options] of [
    ['water', 'water', 'use.water=water-extractor'], ['cryo', 'cryofluid', 'raw=water'],
    ['cryo-pumps', 'cryofluid', 'use.water=water-extractor'], ['slag', 'slag', 'use.slag=melter'],
    ['oil', 'oil', 'use.oil=spore-press&raw=spore-pod'], ['oil-water', 'oil', 'use.oil=spore-press&raw=water']
  ]) series(name, target, target === 'slag' ? [3, 6, 9, 12, 15, 18, 24, 30, 36, 48] : liquids, options);

  for (const res of ['silicon', 'graphite', 'metaglass', 'pyratite', 'surge-alloy', 'phase-fabric']) {
    series('nx-' + res, res, items, 'nx=1');
    series('dome-' + res, res, items, 'od=overdrive-dome');
    series('projector-' + res, res, items, 'od=overdrive-projector');
  }
  series('vault-graphite', 'graphite', items, 'vault=1');
  series('vault-silicon', 'silicon', [8, 9, 11, 12, 15, 16, 20, 24, 30, 32], 'vault=1');
  for (const res of ['silicon', 'graphite', 'metaglass', 'pyratite']) {
    series('fuel-' + res, res, items, 'od=overdrive-dome&odf=1');
  }
  for (const [res, other] of [['silicon', 'metaglass'], ['silicon', 'graphite'], ['graphite', 'pyratite'],
    ['metaglass', 'phase-fabric'], ['silicon', 'pyratite'], ['silicon', 'surge-alloy']]) {
    series(res + '-' + other, res, items, other + '=1');
  }

  for (const res of ['dagger', 'crawler', 'nova', 'flare', 'mono', 'risso', 'retusa',
    'mace', 'atrax', 'pulsar', 'horizon', 'poly', 'fortress', 'zenith', 'mega']) {
    series(res, res, units, 'u=min');
  }
  const heavy = [.1, .125, .2, .25, .3, .4, .5, .6, .75, 1];
  for (const res of ['scepter', 'quad']) {
    series(res, res, heavy, 'u=min&raw=cryofluid,silicon,plastanium,surge-alloy,phase-fabric,graphite');
  }
  for (const res of ['reign', 'toxopid']) series(res, res, heavy, 'u=min&raw=cryofluid');
  for (const res of ['stell', 'merui', 'elude', 'locus', 'cleroi', 'avert']) {
    series(res, res, units, 'u=min', 'erekir');
  }
  for (const res of ['silicon', 'oxide', 'hydrogen', 'ozone']) {
    series('erekir-' + res, res, res === 'silicon' || res === 'oxide' ? items : liquids, res === 'silicon' ? '' : 'raw=water', 'erekir');
  }
  series('erekir-mixed', 'silicon', items, 'oxide=1&raw=water', 'erekir');
  series('erekir-gases', 'hydrogen', liquids, 'ozone=5&raw=water', 'erekir');
  series('erekir-nx', 'silicon', items, 'nx=1', 'erekir');
  series('erekir-oxide-nx', 'oxide', items, 'raw=ozone&nx=1', 'erekir');

  series('coal-power', 'power', power);
  series('steam-power', 'power', power, 'use.power=steam-generator:coal&raw=water');
  series('mixed-power', 'power', power, 'silicon=2');
  series('erekir-power', 'power', power, 'raw=ozone', 'erekir');
  cases.push({ name: 'size-mega-scrap', hash: 'mega=2&p=serpulo&use.silicon=silicon-crucible&use.graphite=separator&use.oil=spore-press&use.water=impulse-pump&use.slag=melter&use.lead=separator&use.sand=pulverizer&use.coal=coal-centrifuge&use.titanium=separator&raw=copper&boost=1&drill=blast-drill&u=min' });
  return cases;
}

// Mixed-planet simulation fixtures belong to neither planet's size score.
// Keep Erekir at the historical rates while tuning Serpulo.
export function sizeCases(planet = 'serpulo') {
  if (planet === 'erekir') return originalCases().filter(c => new URLSearchParams(c.hash).get('p') === planet);
  if (planet !== 'serpulo') throw new Error('Unknown planet: ' + planet);
  const cases = [];
  function series(name, target, rates, options = '') {
    for (const rate of rates) {
      cases.push({ name: 'stress-' + name + '-' + rate,
        hash: target + '=' + rate + '&p=' + planet + (options && '&' + options) });
    }
  }
  const units = [
    'dagger mace fortress scepter reign', 'nova pulsar quasar vela corvus',
    'crawler atrax spiroct arkyid toxopid', 'flare horizon zenith antumbra eclipse',
    'mono poly mega quad oct', 'risso minke bryde sei omura', 'retusa oxynoe cyerce aegires navanax',
  ];
  const unitRates = [
    [6.25, 8, 10, 12.5, 15, 18, 21, 24, 30, 36],
    [4, 5, 6.5, 8, 10, 12, 15, 18, 21, 24],
    [2.25, 3, 4, 5, 6, 7.5, 9, 10, 12, 15],
    [.75, 1, 1.25, 1.5, 2, 2.5, 3, 4, 5, 6],
    [.5, .75, 1, 1.25, 1.5, 2, 2.5, 3, 4, 5]
  ];
  for (const line of units) {
    const chain = line.split(' ');
    chain.forEach((unit, tier) => series(unit, unit, unitRates[tier], 'u=min'));
  }

  const items = [12.5, 15, 20, 24, 30, 36, 45, 60, 90, 120];
  const liquids = [90, 120, 150, 180, 240, 300, 360, 480, 600, 900];
  const power = [1800, 2400, 3000, 3600, 4500, 6000, 7200, 9000, 12000, 18000];
  for (const res of ['silicon', 'graphite', 'metaglass', 'pyratite', 'blast-compound',
    'phase-fabric', 'surge-alloy', 'spore-pod', 'plastanium']) {
    series(res, res, items);
    series('nx-' + res, res, items, 'nx=1');
  }
  for (const res of ['silicon', 'surge-alloy', 'blast-compound', 'phase-fabric']) {
    series('fuel-' + res, res, items, 'od=overdrive-dome&odf=1');
    series('projector-' + res, res, items, 'od=overdrive-projector%2Bphase');
  }
  for (const [name, target, options] of [
    ['water', 'water', 'use.water=water-extractor'], ['cryo', 'cryofluid', 'raw=water'],
    ['cryo-pumps', 'cryofluid', 'use.water=water-extractor'], ['slag', 'slag', 'use.slag=melter'],
    ['oil', 'oil', 'use.oil=spore-press&raw=spore-pod'], ['oil-water', 'oil', 'use.oil=spore-press&raw=water']
  ]) series(name, target, liquids, options);
  for (const [name, target, options] of [
    ['crucible', 'silicon', 'use.silicon=silicon-crucible&raw=pyratite'],
    ['press', 'graphite', 'use.graphite=multi-press&raw=water'],
    ['vault', 'silicon', 'vault=1'], ['vault-graphite', 'graphite', 'vault=1'],
    ['alloy-glass', 'surge-alloy', 'metaglass=12'], ['blast-silicon', 'blast-compound', 'silicon=15'],
    ['triple', 'silicon', 'graphite=15&pyratite=12']
  ]) series(name, target, items, options);
  series('coal-power', 'power', power);
  series('steam-power', 'power', power, 'use.power=steam-generator:coal&raw=water');
  // Coal reaches these over powered bridges, so a cold plant needs a start-up charge in Sim.
  for (const c of cases) if (c.name.startsWith('stress-steam-power-')) c.startup = 120;
  for (const line of units) {
    const [, , , fourth, fifth] = line.split(' ');
    series('dome-' + fifth, fifth, unitRates[4], 'u=min&od=overdrive-dome');
    series('cryo-' + fifth, fifth, unitRates[4], 'u=min&raw=cryofluid');
    series('dome-' + fourth, fourth, unitRates[3], 'u=min&od=overdrive-dome');
  }
  series('pulverizer', 'sand', items, 'use.sand=pulverizer&raw=scrap');
  series('centrifuge', 'coal', items, 'use.coal=coal-centrifuge&raw=oil');
  series('plastanium-oil', 'plastanium', items, 'use.oil=spore-press&raw=water');
  return cases;
}
