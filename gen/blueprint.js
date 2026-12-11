// Builds a working Mindustry factory schematic for a production chain.
//
// Layout: one input belt (the "bus") snakes up through a line per crafting stage, with crafters
// on both sides of it. Each crafter takes its inputs straight off the bus through an underflow
// gate + inverted sorter, so nothing is stockpiled and items it doesn't need ride on. Crafters
// dump their output onto collection belts that merge into the bus at the turn, so later stages
// get the intermediates. The last stage's belts are the product output; whatever the bus still
// carries at the end leaves through an excess exit (route it back to your core).
//
// Works in the browser (window.Blueprint) and in node (module.exports) for testing.
(function (root) {
  // A titanium conveyor moves 10-12 items/s (10 shown in game); plan its belts for 10 at most.
  const BUS_MAX = 10;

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

  // How many crafters to build, what to feed and how busy the bus gets, for stages in bus
  // order. Crafters take what they can as items pass, so an earlier consumer of a shared item
  // (rounded up to whole buildings) could eat more than planned and starve a later one. So
  // every consumer of an item gets enough for full speed, except the last one along the bus,
  // which gets exactly what it needs (that also holds it to its planned rate). Going back from
  // the product, an intermediate's producers are sized to make that much. Surplus rides on to
  // the excess exit. Returns stages with whole counts (n), raw feed per item and the busiest
  // bus segment: entering line i, the raw inputs lines i.. are fed plus what earlier lines
  // make (columns and collection belts carry less: no recipe here makes more than it eats).
  function feed(order) {
    const made = new Set(order.map(s => s.out));
    const whole = c => Math.max(1, Math.ceil(c - 1e-9));
    const st = order.map(s => ({ ...s, run: s.count, n: whole(s.count) }));
    const users = k => st.filter(s => s.inputs[k] != null);
    const share = (c, k, last) => c.inputs[k] * (c === last ? c.run : c.n); // what consumer c is fed of k
    const demand = k => { const u = users(k), last = u.at(-1); return u.reduce((t, c) => t + share(c, k, last), 0); };
    for (let i = st.length - 1; i >= 0; i--) {
      const p = st[i];
      if (!users(p.out).length || !p.make) continue; // the product
      p.run = Math.max(p.count, demand(p.out) / p.make);
      p.n = whole(p.run);
    }
    const raw = {};
    for (const k of new Set(st.flatMap(s => Object.keys(s.inputs)))) if (!made.has(k)) raw[k] = demand(k);
    // most an earlier line can put on the bus: full speed, unless it's the last user of something
    const lastOf = s => Object.keys(s.inputs).some(k => users(k).at(-1) === s);
    let load = 0;
    st.forEach((_, i) => {
      let t = 0;
      st.forEach((s, j) => {
        if (j >= i) { for (const k of Object.keys(s.inputs)) if (!made.has(k)) { const u = users(k); t += share(s, k, u.at(-1)); } }
        else t += (s.make ?? 0) * (lastOf(s) ? s.run : s.n);
      });
      load = Math.max(load, t);
    });
    // each collection belt takes one side's crafters (the upper side has the odd one)
    const belt = Math.max(0, ...st.map(s => (s.make ?? 0) * (lastOf(s) ? s.run : s.n) * Math.ceil(s.n / 2) / s.n));
    return { stages: st.map(s => ({ ...s, count: s.n })), raw, load, belt };
  }

  // One line per crafting stage (local coords, bus flowing +x toward the exit side):
  //   belt A      collection belt for the lower crafters (only when there are any)
  //   crafters    lower crafters, dumping their output down onto belt A
  //   sorters     inverted sorter set to the stage's output under each crafter's feed column
  //   bus         an underflow gate in every feed column, joined by belt (see below)
  //   sorters     the same for the upper crafters
  //   crafters    upper crafters, dumping up onto belt B
  //   belt B      collection belt for the upper crafters
  // A gate offers every bus item to the sorters on both sides first. An inverted sorter set
  // to the output passes everything else straight into its crafter, which only takes the
  // inputs it uses and only while it has room; the rest rides on. Output can't come back
  // down through the sorter (it's the one item the sorter turns aside, and nothing is there).
  // At the exit side the bus and both belts merge into one column that climbs to the next
  // line, which runs the other way; so later stages get the intermediates. The last line's
  // bus leaves through the excess exit, its belts through the product exit.
  // Belt: titanium conveyor (≈10 items/s), or with { phase: true } phase conveyors (≈30/s,
  // powered). Instant blocks (gates, sorters) can't hand items to each other, so gates sit
  // apart: with conveyor between them, or a phase conveyor pair (in → out) in phase mode. A
  // phase conveyor that ends a chain only takes items from the chain and hands them to anything
  // next to it except back toward where they came from, so every chain end only has the next
  // gate (or the exit) beside it; belts and gates feed chain starts.
  // Power nodes sit in the free tiles of the sorter rows; lines join through shared consumers.
  const R = 0, U = 1, L = 2;
  const RANGE = 6, MAX_LINKS = 10; // power node laser range (tiles) and link limit
  const BUS_MAX_PHASE = 24;          // a phase conveyor chain moves ≈30 items/s
  function layout(order, { phase = false } = {}) {
    const lines = order.map((s, k) => {
      const n = Math.max(1, Math.ceil(s.count - 1e-9)), sz = s.size, p = phase ? Math.max(3, sz) : sz === 1 ? 2 : sz;
      const nt = Math.ceil(n / 2), nb = n - nt, last = k === order.length - 1;
      // with conveyors the previous line's column runs up beside this line's lower half; the
      // last line keeps its crafters off it so nothing it makes leaks into the bus (and out
      // the excess exit). Phase columns only touch the bus and belt rows.
      const off = !phase && last && k > 0 ? 1 : 0;
      return { s, k, n, sz, p, nt, nb, last, off, mir: k % 2 === 1, span: nt * p - (p - sz) };
    });
    const W = Math.max(2, ...lines.map(l => l.off + l.span));
    let y = 0;
    for (const l of lines) {
      l.y0 = y;
      l.lowRow = l.nb > 0 || l.k > 0; // lower sorter row (a spacer above the previous line's belt)
      l.busY = y + (l.nb > 0 ? l.sz + 2 : l.lowRow ? 1 : 0);
      l.topY = l.busY + l.sz + 2;
      y = l.topY + 1;
    }
    const tiles = new Map(), consumers = [];
    const put = (block, x, y, rot = 0, config = null, size = 1) => { const t = { block, x, y, rot, config, size }; tiles.set(`${x},${y}`, t); return t; };
    const bridge = (x, y, rot = 0) => { const t = put('phase-conveyor', x, y, rot); consumers.push({ x, y, sz: 1, t }); return t; };
    const linkB = (a, b) => { a.config = { point: [b.x - a.x, b.y - a.y] }; };
    const exitX = l => l.mir ? -1 : W, entryX = l => l.mir ? W : -1;
    const crafters = [];
    let input = null, product = null, excess = null;
    for (const l of lines) {
      const { s, sz, p, mir } = l, E = mir ? L : R, dE = mir ? -1 : 1;
      const gx = (x, w = 1) => (mir ? W - 1 - (x + w - 1) : x) + Math.floor((w - 1) / 2); // origin of a w-wide block at local x
      const feeds = new Set();
      const half = (cnt, sorterY, craftY, side) => {
        for (let i = 0; i < cnt; i++) {
          const cx = l.off + i * p;
          feeds.add(cx);
          put('inverted-sorter', gx(cx), sorterY, 0, { item: s.out });
          const c = { x: gx(cx, sz), y: craftY + Math.floor((sz - 1) / 2), sz, l, side };
          put(s.block, c.x, c.y, 0, null, sz); crafters.push(c);
          if (s.power !== false) consumers.push(c);
        }
      };
      half(l.nt, l.busY + 1, l.busY + 2, 'top');
      half(l.nb, l.busY - 1, l.busY - 1 - sz, 'low');
      for (let x = 0; x < W; x++) put('titanium-conveyor', gx(x), l.topY, E);
      if (l.nb > 0) for (let x = 0; x < W; x++) put('titanium-conveyor', gx(x), l.y0, E);
      const X = exitX(l), bottom = l.nb > 0 ? l.y0 : l.busY;
      if (!phase) {
        for (let x = 0; x < W; x++) put(feeds.has(x) ? 'underflow-gate' : 'titanium-conveyor', gx(x), l.busY, E);
        if (l.k === 0) input = put('titanium-conveyor', entryX(l), l.busY, E);
        if (!l.last) {
          const next = lines[l.k + 1];
          for (let y = bottom; y < next.busY; y++) put('titanium-conveyor', X, y, U);
          put('titanium-conveyor', X, next.busY, mir ? R : L);
        } else if (l.nb > 0) {
          for (let y = bottom; y < l.topY; y++) if (y !== l.busY) put('titanium-conveyor', X, y, U);
          put('junction', X, l.busY);
          excess = put('titanium-conveyor', X + dE, l.busY, E);
          product = put('titanium-conveyor', X, l.topY, E);
        } else {
          excess = put('titanium-conveyor', X, l.busY, E);
          product = put('titanium-conveyor', X, l.topY, E);
        }
        continue;
      }
      // phase: gates, with a phase conveyor pair between each two
      const G = [...feeds].sort((a, b) => a - b);
      for (const g of G) put('underflow-gate', gx(g), l.busY, E);
      // the chain coming in (the input, or the previous line's column) ends next to the first gate
      // (a chain end only takes items from phase conveyors, so the input is a chain start)
      let anchor = tiles.get(`${entryX(l)},${l.busY}`);
      if (l.k === 0) { anchor = bridge(entryX(l), l.busY); input = bridge(entryX(l) - dE, l.busY, E); linkB(input, anchor); }
      if (G[0] > 0) linkB(anchor, bridge(gx(G[0] - 1), l.busY));
      for (let i = 1; i < G.length; i++) linkB(bridge(gx(G[i - 1] + 1), l.busY), bridge(gx(G[i] - 1), l.busY));
      // after the last gate: into the exit column (or straight across it to the excess exit)
      let out;
      if (!l.last) {
        const next = lines[l.k + 1], col = [...(l.nb > 0 ? [l.y0] : []), l.busY, l.topY, next.busY].map(y => bridge(X, y));
        for (let i = 1; i < col.length; i++) linkB(col[i - 1], col[i]);
        out = col.find(t => t.y === l.busY);
      } else {
        excess = bridge(X + dE, l.busY, E);
        product = bridge(X + dE, l.topY, E);
        const top = bridge(X, l.topY); // belts feed chain starts/middles, which pass items on
        linkB(top, product);
        if (l.nb > 0) linkB(bridge(X, l.y0), top);
        out = excess;
      }
      const gl = G.at(-1);
      if (gl < W - 1 || out === excess) linkB(bridge(gl < W - 1 ? gx(gl + 1) : X, l.busY), out);
    }
    // ---- power ----
    // circle (node laser) vs building hitbox, like PowerNode.overlaps
    const reach = (n, b) => {
      const o = (b.sz - 1) / 2 - Math.floor((b.sz - 1) / 2), h = b.sz / 2;
      const dx = Math.max(0, Math.abs(n.x - (b.x + o)) - h), dy = Math.max(0, Math.abs(n.y - (b.y + o)) - h);
      return dx * dx + dy * dy <= RANGE * RANGE;
    };
    const one = b => ({ x: b.x, y: b.y, sz: 1 });
    const link = (a, b) => { // a: node, b: node or consumer
      if (!a.links.includes(b)) a.links.push(b);
      if (b.links && !b.links.includes(a)) b.links.push(a);
    };
    const nodes = [], rows = [];
    if (consumers.length) {
      const lineOf = y => lines.find(l => y >= l.y0 && y <= l.topY) ?? lines.at(-1);
      for (const l of lines) for (const side of ['low', 'top']) if (side === 'top' || l.lowRow) rows.push({ l, side, y: side === 'top' ? l.busY + 1 : l.busY - 1, nodes: [], cons: [] });
      for (const c of consumers) {
        const l = c.l ?? lineOf(c.y), side = c.side ?? (c.y < l.busY && l.lowRow ? 'low' : 'top');
        rows.find(r => r.l === l && r.side === side).cons.push(c);
      }
      for (const row of rows) {
        const free = [];
        for (let x = 0; x < W; x++) if (!tiles.has(`${x},${row.y}`)) free.push(x);
        if (!free.length) continue;
        const at = x => { const fx = free.reduce((a, b) => Math.abs(b - x) < Math.abs(a - x) ? b : a); let nd = row.nodes.find(o => o.x === fx); if (!nd) { nd = { x: fx, y: row.y, links: [] }; row.nodes.push(nd); nodes.push(nd); } return nd; };
        const ctr = c => c.x + (c.sz - 1) / 2 - Math.floor((c.sz - 1) / 2);
        let cur = null;
        for (const c of row.cons.sort((a, b) => ctr(a) - ctr(b))) {
          if (!cur || Math.abs(ctr(c) - cur.x) > 3 || cur.links.length >= MAX_LINKS - 3 || !reach(cur, c)) cur = at(ctr(c));
          if (!reach(cur, c)) throw new Error('a power node cannot reach ' + (c.t?.block ?? 'a crafter'));
          link(cur, c);
        }
        // a row without consumers still gets a node: it joins the lines above and below
        if (!row.nodes.length) at(free[Math.floor(free.length / 2)]);
        row.nodes.sort((a, b) => a.x - b.x);
        for (let i = 1; i < row.nodes.length; i++) {
          // fill gaps wider than a laser with extra nodes
          while (!reach(row.nodes[i - 1], one(row.nodes[i]))) {
            const a = row.nodes[i - 1], fx = free.filter(x => x > a.x && x < row.nodes[i].x && reach(a, { x, y: row.y, sz: 1 })).at(-1);
            if (fx == null) throw new Error('power nodes could not be joined');
            const nd = { x: fx, y: row.y, links: [] }; row.nodes.splice(i, 0, nd); nodes.push(nd);
            link(a, nd); i++;
          }
          link(row.nodes[i - 1], row.nodes[i]);
        }
      }
      const near = (as, bs, ok) => { let best = null; for (const a of as) for (const b of bs) { const d = Math.hypot(a.x - b.x, a.y - b.y); if (ok(a, b) && (!best || d < best.d)) best = { a, b, d }; } return best; };
      const live = rows.filter(r => r.nodes.length);
      for (let i = 1; i < live.length; i++) {
        const lo = live[i - 1], hi = live[i];
        const j = near(hi.nodes, lo.nodes, (a, b) => reach(a, one(b))) ?? near(hi.nodes, lo.cons, reach) ?? near(lo.nodes, hi.cons, reach);
        if (!j) throw new Error('power nodes could not be joined');
        link(j.a, j.b);
      }
      if (nodes.some(n => n.links.length > MAX_LINKS)) throw new Error('too many power links');
      for (const nd of nodes) put('power-node', nd.x, nd.y, 0, { links: nd.links.map(b => [b.x - nd.x, b.y - nd.y]) });
    }
    const all = [...tiles.values()];
    const lo = t => Math.floor((t.size - 1) / 2), hi = t => t.size - 1 - lo(t);
    const minX = Math.min(...all.map(t => t.x - lo(t))), minY = Math.min(...all.map(t => t.y - lo(t)));
    const at = t => [t.x - minX, t.y - minY];
    const ports = { input: at(input), product: at(product), excess: at(excess), node: nodes.length ? at(nodes[0]) : null };
    for (const t of all) { t.x -= minX; t.y -= minY; }
    const width = Math.max(...all.map(t => t.x + hi(t) + 1)), height = Math.max(...all.map(t => t.y + hi(t) + 1));
    return { tiles: all, width, height, ports, phase, rows: lines.map(l => ({ block: l.s.block, out: l.s.out, n: l.n, inputs: Object.keys(l.s.inputs) })) };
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
      else if (c.point) { u8(7); i32(c.point[0]); i32(c.point[1]); }                    // Point2: bridge link
      else if (c.links) { u8(8); u8(c.links.length); for (const [x, y] of c.links) i32(((x & 0xffff) << 16) | (y & 0xffff)); } // Point2[]
      else u8(0);
      u8(t.rot);
    }
    const body = await deflate(new Uint8Array(out));
    const all = new Uint8Array(5 + body.length);
    all.set([0x6d, 0x73, 0x63, 0x68, 1]); all.set(body, 5);
    return all;
  }

  const api = { plan, layout, feed, encode, BUS_MAX, BUS_MAX_PHASE };
  if (typeof module !== 'undefined') module.exports = api; else root.Blueprint = api;
})(typeof window !== 'undefined' ? window : globalThis);
