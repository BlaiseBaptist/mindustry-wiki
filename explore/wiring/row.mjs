// Turns a print fixture into the "print" and "file" of a row of gen/prints/*.json:
//   node explore/wiring/row.mjs FIXTURE.json [FILE.msch]
// The fixture has the format of tests/fixtures/banks: x, y is a block's lower left tile, rates are items (or
// units of liquid) a second at "want" a second of the product.
// With FILE.msch the row gets those very bytes, for example the ones a Bend writer made. Without it the file is
// written as model/BlockFile.bend does: no tags, the 17 names of the silicon prints and then any other block of the
// print, and an uncompressed zlib stream. A row that is called proved needs the bytes its law is about.
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

export const NAMES = ['silicon-smelter', 'power-node', 'conveyor', 'titanium-conveyor', 'armored-conveyor',
  'plastanium-conveyor', 'junction', 'bridge-conveyor', 'phase-conveyor', 'sorter', 'inverted-sorter', 'router',
  'distributor', 'overflow-gate', 'underflow-gate', 'unloader', 'mass-driver'];

// An end without a link is stored as linked to nowhere (see encode in gen/blueprint.js).
const BRIDGES = ['bridge-conveyor', 'phase-conveyor', 'bridge-conduit', 'phase-conduit'], NOWHERE = 1000;

/** The bytes of a print. size(block): its side in tiles. id(item): its content id. */
export function write(print, size, id) {
  const out = [];
  const u8 = v => out.push(v & 255), u16 = v => { u8(v >> 8); u8(v); }, i32 = v => { u16(v >> 16); u16(v); };
  const names = [...NAMES, ...new Set(print.tiles.map(t => t.block).filter(b => !NAMES.includes(b)))];
  const low = b => Math.floor((size(b) - 1) / 2); // from the lower left tile to the one a file names
  u16(Math.max(...print.tiles.map(t => t.x + size(t.block))));
  u16(Math.max(...print.tiles.map(t => t.y + size(t.block))));
  u8(0);
  u8(names.length);
  for (const n of names) { const b = Buffer.from(n); u16(b.length); out.push(...b); }
  i32(print.tiles.length);
  for (const t of print.tiles) {
    const o = low(t.block);
    u8(names.indexOf(t.block)); u16(t.x + o); u16(t.y + o);
    if (t.item) { u8(5); u8(0); u16(id(t.item)); }
    else if (t.to) { u8(7); i32(t.to[0] - t.x - o); i32(t.to[1] - t.y - o); }
    else if (BRIDGES.includes(t.block)) { u8(7); i32(NOWHERE); i32(NOWHERE); }
    else if (t.links) { u8(8); u8(t.links.length); for (const [x, y] of t.links) { u16(x - t.x - o); u16(y - t.y - o); } }
    else u8(0);
    u8(t.rot ?? 0);
  }
  if (out.length > 65535) throw new Error('longer than one stored block');
  let a = 1, b = 0;
  for (const v of out) { a = (a + v) % 65521; b = (b + a) % 65521; }
  const n = out.length;
  return Buffer.from([0x6d, 0x73, 0x63, 0x68, 1, 120, 1, 1, n & 255, n >> 8, ~n & 255, (~n >> 8) & 255, ...out, b >> 8, b & 255, a >> 8, a & 255]);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const print = JSON.parse(readFileSync(process.argv[2], 'utf8'));
  const D = JSON.parse(readFileSync('build/data.json', 'utf8')).content;
  const block = n => D.block.find(b => b.name === n), item = n => D.item.find(i => i.name === n);
  const file = process.argv[3] ? readFileSync(process.argv[3]) : write(print, b => block(b).fields.size, i => item(i).id);
  console.log(JSON.stringify({ print, file: file.toString('base64') }, null, 1));
}
