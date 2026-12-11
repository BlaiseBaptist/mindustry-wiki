// Builds a working Mindustry factory schematic for a production chain.
//
// Layout: one input belt (the "bus") snakes up through a row per crafting stage. Each crafter
// takes its inputs straight off the bus through an underflow gate + sorter, so nothing is
// stockpiled and items it doesn't need ride on. Crafters dump their output onto a collection
// belt that merges into the bus at the turn, so later stages get the intermediates. The last
// stage's collection belt is the product output; whatever the bus still carries at the end
// leaves through an excess exit (route it back to your core).
//
// Works in the browser (window.Blueprint) and in node (module.exports) for testing.
(function (root) {
  const BUS_MAX = 10; // titanium conveyor ≈ 10 items/s

  // stages: [{ key, block, size, out, inputs: {item: perSecond}, count }]
  function plan(stages, product) {
    // topological order: producers before consumers
    const order = [], seen = new Set();
    const byOut = new Map(stages.map(s => [s.out, s]));
    const visit = (s, stack = new Set()) => {
      if (seen.has(s.key) || stack.has(s.key)) return;
      stack.add(s.key);
      for (const i of Object.keys(s.inputs)) { const p = byOut.get(i); if (p) visit(p, stack); }
      seen.add(s.key); order.push(s);
    };
    // the product stage goes last
    stages.filter(s => s.out !== product).forEach(s => visit(s));
    stages.filter(s => s.out === product).forEach(s => visit(s));
    return order;
  }

  // Row (local coords, bus flowing +x):
  //   y=0        bus: titanium conveyor, with an underflow gate under every crafter input
  //   y=1        sorter set to that input: only that item goes up into the crafter, and only
  //              while the crafter has room; everything else stays on the bus
  //   y=2..s+1   crafters of size s packed side by side (they dump their output upward)
  //   y=s+2      collection belt (also flowing +x); it merges into the bus at the turn
  //   y=s+3      power nodes (lasers reach the crafters below)
  // Odd rows are mirrored so the bus snakes up through all rows.
  function layout(order, product) {
    // Gates and sorters can't hand items straight to each other, so feeds are spaced with a
    // plain conveyor between them. pitch = columns per crafter.
    const pitchOf = (sz, m) => m <= 1 ? (sz === 1 ? 2 : sz) : (sz >= 3 ? sz + 1 : 4);
    const rows = order.map(s => { const ins = Object.keys(s.inputs); return { s, n: Math.max(1, Math.ceil(s.count - 1e-9)), ins, pitch: pitchOf(s.size, ins.length) }; });
    const W = Math.max(...rows.map(r => r.n * r.pitch));
    const R = 0, U = 1, L = 2;
    const tiles = new Map();
    const put = (block, x, y, rot = 0, config = null, size = 1) => tiles.set(`${x},${y}`, { block, x, y, rot, config, size });
    const nodes = [];
    let y0 = 0;
    const rowInfo = [];
    rows.forEach((row, k) => {
      const { s, n, ins, pitch } = row, sz = s.size, mir = k % 2 === 1, last = k === rows.length - 1;
      const H = sz + 4;
      const gc = (x, w = 1) => (mir ? W - 1 - (x + w - 1) : x) + Math.floor((w - 1) / 2);
      const dir = r => mir ? (r === R ? L : r === L ? R : r) : r;
      const P = (block, x, y, rot = 0, config = null, w = 1) => put(block, gc(x, w), y0 + y + Math.floor((w - 1) / 2), dir(rot), config, w);
      const entryX = mir ? W : -1, turnX = mir ? -1 : W;
      put('titanium-conveyor', entryX, y0, mir ? L : R);
      const feed = new Map(); // local x -> input item
      for (let i = 0; i < n; i++) {
        const x = i * pitch;
        if (ins[0]) feed.set(x, ins[0]);
        if (ins[1]) {
          feed.set(x + 2, ins[1]);
          if (sz === 2) P('titanium-conveyor', x + 2, 2, L); // side feed into the crafter
        }
      }
      for (let x = 0; x < W; x++) {
        if (feed.has(x)) { P('underflow-gate', x, 0); P('sorter', x, 1, 0, { item: feed.get(x) }); }
        else P('titanium-conveyor', x, 0, R);
      }
      const crafters = [];
      for (let i = 0; i < n; i++) { P(s.block, i * pitch, 2, 0, null, sz); crafters.push([gc(i * pitch, sz), y0 + 2 + Math.floor((sz - 1) / 2)]); }
      for (let x = 0; x < W; x++) P('titanium-conveyor', x, sz + 2, R);
      // power nodes every 5 tiles above the collection belt
      const rowNodes = [];
      for (let x = 2; x < W + 4; x += 5) {
        const lx = Math.min(x, W - 1), nx = gc(lx), ny = y0 + sz + 3;
        if (rowNodes.some(o => o.x === nx)) continue;
        const nd = { x: nx, y: ny, k, links: [] }; rowNodes.push(nd); nodes.push(nd);
      }
      for (const [cx, cy] of crafters) {
        const nd = rowNodes.reduce((a, b) => Math.abs(b.x - cx) < Math.abs(a.x - cx) ? b : a);
        nd.links.push([cx, cy]);
      }
      for (let i = 1; i < rowNodes.length; i++) rowNodes[i - 1].links.push([rowNodes[i].x, rowNodes[i].y]);
      rowInfo.push({ y0, H, rowNodes });
      if (!last) for (let y = 0; y < H; y++) put('titanium-conveyor', turnX, y0 + y, U);
      else { put('titanium-conveyor', turnX, y0, mir ? L : R); put('titanium-conveyor', turnX, y0 + sz + 2, mir ? L : R); }
      y0 += H;
    });
    // the next row's entry tile replaces the top of the previous turn column
    rows.forEach((row, k) => { if (k === 0) return; const mir = k % 2 === 1; put('titanium-conveyor', mir ? W : -1, rowInfo[k].y0, mir ? L : R); });
    // link rows: a relay node in each row's sorter line (nodes don't take items, so sorters
    // can sit next to them) sits right above a node of the row below, then links up
    for (let k = 1; k < rowInfo.length; k++) {
      const below = rowInfo[k - 1].rowNodes, here = rowInfo[k].rowNodes, ry = rowInfo[k].y0 + 1;
      const free = x => !tiles.has(`${x},${ry}`);
      let relay = null;
      for (const q of below) for (const dx of [0, 1, -1, 2, -2]) if (!relay && free(q.x + dx) && q.x + dx >= 0 && q.x + dx < W) relay = { x: q.x + dx, y: ry, k, links: [[q.x, q.y]], q };
      if (!relay) continue;
      const up = here.reduce((a, b) => Math.hypot(b.x - relay.x, b.y - relay.y) < Math.hypot(a.x - relay.x, a.y - relay.y) ? b : a);
      relay.links.push([up.x, up.y]);
      nodes.push(relay);
    }
    // a node's config replaces all its links when applied, so node↔node links must be listed
    // on both ends (like schematics saved in game) or the later node would drop them
    for (const a of nodes) for (const [x, y] of a.links) { const b = nodes.find(o => o.x === x && o.y === y); if (b && !b.links.some(([bx, by]) => bx === a.x && by === a.y)) b.links.push([a.x, a.y]); }
    for (const nd of nodes) put('power-node', nd.x, nd.y, 0, { links: nd.links.map(([x, y]) => [x - nd.x, y - nd.y]) });
    const all = [...tiles.values()];
    const minX = Math.min(...all.map(t => t.x - Math.floor((t.size - 1) / 2))), minY = Math.min(...all.map(t => t.y - Math.floor((t.size - 1) / 2)));
    for (const t of all) { t.x -= minX; t.y -= minY; }
    const width = Math.max(...all.map(t => t.x + Math.ceil((t.size - 1) / 2) + 1)), height = Math.max(...all.map(t => t.y + Math.ceil((t.size - 1) / 2) + 1));
    const lastK = rows.length - 1, lastMir = lastK % 2 === 1, lr = rowInfo[lastK];
    const ports = {
      input: [-1 - minX, -minY],
      product: [(lastMir ? -1 : W) - minX, lr.y0 + rows[lastK].s.size + 2 - minY],
      excess: [(lastMir ? -1 : W) - minX, lr.y0 - minY],
      node: [nodes[0].x - minX, nodes[0].y - minY],
    };
    return { tiles: all, width, height, ports, rows: rows.map(r => ({ block: r.s.block, out: r.s.out, n: r.n, inputs: r.ins })) };
  }

  // Encode as a .msch (Java DataOutput + zlib, "msch" header, version 1).
  async function encode(lay, meta, ids, deflate) {
    const out = [];
    const u8 = v => out.push(v & 255), u16 = v => { u8(v >> 8); u8(v); }, i32 = v => { u8(v >>> 24); u8(v >>> 16); u8(v >>> 8); u8(v); };
    const utf = str => { const enc = new TextEncoder().encode(str); u16(enc.length); enc.forEach(u8); };
    const names = [...new Set(lay.tiles.map(t => t.block))];
    const tags = [['name', meta.name], ['description', meta.description], ['labels', '[]']];
    u16(lay.width); u16(lay.height);
    u8(tags.length); for (const [k, v] of tags) { utf(k); utf(v); }
    u8(names.length); names.forEach(utf);
    i32(lay.tiles.length);
    for (const t of lay.tiles) {
      u8(names.indexOf(t.block)); i32(((t.x & 0xffff) << 16) | (t.y & 0xffff));
      const c = t.config;
      if (!c) u8(0);
      else if (c.item) { u8(5); u8(0); u16(ids[c.item]); }                              // content: item
      else if (c.links) { u8(8); u8(c.links.length); for (const [x, y] of c.links) i32(((x & 0xffff) << 16) | (y & 0xffff)); } // Point2[]
      else u8(0);
      u8(t.rot);
    }
    const body = await deflate(new Uint8Array(out));
    const all = new Uint8Array(5 + body.length);
    all.set([0x6d, 0x73, 0x63, 0x68, 1]); all.set(body, 5);
    return all;
  }

  const api = { plan, layout, encode, BUS_MAX };
  if (typeof module !== 'undefined') module.exports = api; else root.Blueprint = api;
})(typeof window !== 'undefined' ? window : globalThis);
