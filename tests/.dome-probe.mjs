import fs from 'node:fs';
import { calculator } from './blueprint-calculator.mjs';
import { sizeCases } from './blueprint-size-cases.mjs';
const data = JSON.parse(fs.readFileSync('/Users/blaise/mindustry-wiki/build/site/calc/data.json'));
const get = calculator(data, null, `(async () => {
  let captured;
  Blueprint.factory = (...args) => { captured = [{...args[0], source: Object.fromEntries(args[0].source), credits: [...args[0].credits]},args[1]]; return { why: ['debug'] }; };
  await factoryBlueprint(nodes);
  return captured;
})()`, {backend: 'wasm'});
fs.mkdirSync("build/plans",{recursive:true});
for (const {name, hash} of sizeCases('serpulo').filter(c=> /^stress-dome-(scepter|quad|vela|sei|antumbra|arkyid|aegires)-/.test(c.name))) fs.writeFileSync('build/plans/'+name+'.json', JSON.stringify(await get(hash)));
