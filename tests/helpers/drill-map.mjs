// Loads a generated sector map (maps/<base>.json + .tiles) as the drill planner's map interface.
import { readFileSync } from 'node:fs';
import { inflateSync } from 'node:zlib';

export function loadMap(dir, base) {
  const meta = JSON.parse(readFileSync(`${dir}/${base}.json`, 'utf8'));
  const raw = inflateSync(readFileSync(`${dir}/${base}.tiles`));
  const { w, h, kinds } = meta;
  const grid = new Uint16Array(w * h);
  for (let i = 0; i < grid.length; i++) grid[i] = raw.readUInt16LE(i * 2);
  // The grid's first row is the top of the map; the planner uses world coordinates (y up).
  const kind = (x, y) => kinds[grid[(h - 1 - y) * w + x]];
  return {
    meta, w, h, kind,
    drop: (x, y) => kind(x, y)[6] || '',
    ok: (x, y) => kind(x, y)[7] === 1
  };
}

// Every distinct patch seed for an item: one tile per connected patch, largest first.
export function patchSeeds(map, findPatch, item) {
  const seen = new Set(), out = [];
  for (let y = 0; y < map.h; y++) for (let x = 0; x < map.w; x++) {
    if (seen.has(y * map.w + x) || map.drop(x, y) !== item || !map.ok(x, y)) continue;
    const p = findPatch(map, x, y, 1e9);
    for (const k of p.cells) seen.add(k);
    out.push({ x, y, size: p.size });
  }
  return out.sort((a, b) => b.size - a.size);
}

// The planner is a browser script that also exports for node; load it in this realm so its arrays compare normally.
export function loadPlanner() {
  const module = { exports: {} };
  new Function('module', readFileSync(new URL('../../gen/drills.js', import.meta.url), 'utf8'))(module);
  return module.exports;
}
