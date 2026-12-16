import { readFileSync } from 'node:fs';
import vm from 'node:vm';
import { deflateSync } from 'node:zlib';

// blueprint.js exposes its Node API through CommonJS, while this project is ESM.
const module = { exports: {} };
vm.runInNewContext(readFileSync(new URL('../../gen/blueprint.js', import.meta.url), 'utf8'),
  { module, TextEncoder });
const { plan, factory, encode } = module.exports;

export async function siliconPrint(variant = 'good') {
  if (!['good', 'bad', 'broken', 'costly', 'blocked'].includes(variant)) throw new RangeError(`Unknown silicon print variant: ${variant}`);
  const s = {
    key: 'silicon-smelter', block: 'silicon-smelter', out: 'silicon', size: 2, count: 1,
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 },
    liquidInputs: {}, liquidOutputs: {}, liquidDirs: {}, craftSeconds: 1, liquidCapacity: 10
  };
  const { lay } = factory(plan([s], { silicon: 1.5 }, new Map([['silicon', s.key]])));
  const [x, y] = lay.ports.products.silicon.at;
  const output = lay.tiles.find(t => t.x === x && t.y === y);
  if (variant === 'costly') output.block = 'titanium-conveyor';
  if (variant === 'broken') output.rot = (output.rot + 2) % 4;
  if (variant === 'bad' || variant === 'blocked') {
    const [dx, dy] = [[1, 0], [0, 1], [-1, 0], [0, -1]][output.rot];
    lay.tiles.push({ block: 'conveyor', x: x + dx, y: y + dy, rot: output.rot, config: null, size: 1 });
    if (variant === 'blocked') output.rot = (output.rot + 2) % 4;
    lay.width = Math.max(lay.width, x + dx + 1);
    lay.height = Math.max(lay.height, y + dy + 1);
  }
  return encode(lay, { name: 'Silicon', description: '' }, {}, deflateSync);
}
