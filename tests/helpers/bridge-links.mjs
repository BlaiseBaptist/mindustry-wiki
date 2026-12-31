import assert from 'node:assert/strict';
import { inflateSync } from 'node:zlib';

export const RANGE = { 'bridge-conveyor': 4, 'bridge-conduit': 4, 'phase-conveyor': 12, 'phase-conduit': 12 };

/** The tiles of a .msch file, each bridge with `to`, the tile it is stored as linked to. */
export function tilesOf(file) {
  const b = inflateSync(Buffer.from(file).subarray(5));
  let at = 4;
  const u8 = () => b[at++], i16 = () => (at += 2, b.readInt16BE(at - 2)), i32 = () => (at += 4, b.readInt32BE(at - 4));
  const utf = () => { const n = b.readUInt16BE(at); at += 2; return b.toString('utf8', at, at += n); };
  for (let n = u8(); n > 0; n--) { utf(); utf(); }
  const names = Array.from({ length: u8() }, utf);
  return Array.from({ length: i32() }, () => {
    const t = { block: names[u8()], x: i16(), y: i16() }, kind = u8();
    if (kind === 5) at += 3;
    else if (kind === 7) t.to = [t.x + i32(), t.y + i32()];
    else if (kind === 8) { const n = u8(); at += 4 * n; }
    else assert.equal(kind, 0);
    u8();
    return t;
  });
}

/** The file's contents without "linked to nowhere": what an encoder writes that leaves such bridges without a link. */
export function withoutNowhere(file) {
  const b = inflateSync(Buffer.from(file).subarray(5)), out = [];
  let at = 4, from = 0;
  const u8 = () => b[at++], utf = () => { at += 2 + b.readUInt16BE(at); return b.toString('utf8', from, at); };
  for (let n = u8(); n > 0; n--) { utf(); utf(); }
  const names = Array.from({ length: u8() }, () => { const start = at + 2; utf(); return b.toString('utf8', start, at); });
  at += 4;
  for (let n = b.readInt32BE(at - 4); n > 0; n--) {
    const block = names[u8()];
    at += 4;
    const kind = u8();
    if (kind === 5) at += 3;
    else if (kind === 8) { const k = u8(); at += 4 * k; }
    else if (kind === 7) {
      if (RANGE[block] && b.readInt32BE(at) === 1000 && b.readInt32BE(at + 4) === 1000) { out.push(b.subarray(from, at - 1), Buffer.of(0)); from = at + 8; }
      at += 8;
    }
    u8();
  }
  return Buffer.concat([...out, b.subarray(from)]);
}

export const link = (from, to) => {
  const dx = Math.abs(from.x - to.x), dy = Math.abs(from.y - to.y);
  return (dx === 0) !== (dy === 0) && dx + dy <= RANGE[from.block];
};

/** The links that the game would add when a player builds the tiles in this order, next to another copy. */
export function added(tiles) {
  const last = {}, out = [];
  for (const t of tiles.filter(t => RANGE[t.block]).map(t => ({ ...t }))) {
    const before = last[t.block];
    if (before && !before.to && link(before, t) && Math.abs(before.x - t.x) + Math.abs(before.y - t.y) > 1 && !(t.to?.[0] === before.x && t.to?.[1] === before.y)) {
      before.to = [t.x, t.y];
      out.push(`${t.block} ${before.x},${before.y} -> ${t.x},${t.y}`);
    }
    last[t.block] = t;
  }
  return out;
}
