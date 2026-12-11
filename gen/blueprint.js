// Builds a working Mindustry factory schematic for a production chain.
//
// Layout: an item bus snakes up through a line per crafting stage, with crafters
// on both sides of it. Each crafter takes its inputs straight off the bus through an underflow
// gate + sorter; items it doesn't need ride on. Crafters
// dump onto bridge chains that merge into the bus at the turn; the last stage's collection
// goes to OUT instead. Unused bus items and byproducts go to separate exits. Liquid inputs,
// outputs and intermediates use separate, directed pipe networks.
//
// Works in the browser (window.Blueprint) and in node (module.exports) for testing.
(function (root) {
  // A saturated bridge chain delivers 11 items/s in game; leave 1 item/s of headroom.
  const BUS_MAX = 10;
  const PIPE_MAX = 120; // conservative cap on liquid production and merges
  const PIPE_MAX_EXTERNAL = 240; // tested on a pulse-conduit manifold feeding 14 cultivators
  const needs = s => [...Object.keys(s.inputs), ...(s.liquidIn ? [s.liquidIn.res] : [])];
  const rate = (s, k) => s.inputs[k] ?? (s.liquidIn?.res === k ? s.liquidIn.rate : null);

  // Stages keep item inputs on the bus and liquid inputs/outputs separate.
  function plan(stages, product) {
    // topological order: producers before consumers
    const order = [], seen = new Set();
    const byOut = new Map(stages.map(s => [s.out, s]));
    const visit = (s, stack = new Set()) => {
      if (seen.has(s.key) || stack.has(s.key)) return;
      stack.add(s.key);
      for (const i of needs(s)) { const p = byOut.get(i); if (p) visit(p, stack); }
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
  // every item producer gets enough for full speed, except the last consumer along the bus,
  // which gets exactly what it needs. When two stages share an input and the first also
  // makes liquid for the second (e.g. melter/disassembler), meter their combined feed:
  // the pipe backs up and the first stage eventually lets the second take its share. Going back from
  // the product, an intermediate's producers are sized to make that much. Surplus rides on to
  // the excess exit. Returns stages with whole counts (n), raw feed per item and the busiest
  // bus segment: entering line i, the raw inputs lines i.. are fed plus what earlier lines
  // make. The per-side collection belts and the merged product outlet have their own limits.
  function feed(order) {
    const made = new Set(order.map(s => s.out));
    const whole = c => Math.max(1, Math.ceil(c - 1e-9));
    const st = order.map(s => ({ ...s, run: s.count, n: whole(s.count) }));
    const users = k => st.filter(s => rate(s, k) != null);
    const share = (c, k, last) => {
      const liquidUsers = c.liquidOut && Object.hasOwn(c.inputs, k) ? users(c.out) : [];
      const linked = liquidUsers.length && liquidUsers.every(s => Object.hasOwn(s.inputs, k));
      return rate(c, k) * (c === last || linked ? c.run : c.n);
    };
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
    const itemOut = s => s.liquidOut ? 0 : (s.make ?? 0) * (lastOf(s) ? s.run : s.n);
    let load = 0;
    st.forEach((_, i) => {
      let t = 0;
      st.forEach((s, j) => {
        if (j >= i) { for (const k of Object.keys(s.inputs)) if (!made.has(k)) { const u = users(k); t += share(s, k, u.at(-1)); } }
        else t += itemOut(s);
      });
      load = Math.max(load, t);
    });
    // each collection belt takes one side's crafters (the upper side has the odd one)
    const belt = Math.max(0, ...st.map(s => s.byproducts ? s.totalMake * s.n : Math.min(itemOut(s), (s.make ?? 0) * Math.ceil(s.n / 2))));
    const liquidRates = Object.fromEntries([...new Set(st.flatMap(s => s.liquidIn ? [s.liquidIn.res] : []))].map(k => [k, demand(k)]));
    const liquids = Object.fromEntries(Object.entries(liquidRates).filter(([k]) => !made.has(k)));
    return { stages: st.map(s => ({ ...s, count: s.n })), raw, liquids, liquidRates, load, belt, productBelt: st.length ? itemOut(st.at(-1)) : 0 };
  }

  const R = 0, U = 1, L = 2;
  const dirs = [[1, 0], [0, 1], [-1, 0], [0, -1]];
  const PIPE = 'pulse-conduit', BRIDGE = 'bridge-conveyor', PHASE = 'phase-conveyor';
  const RANGE = 6, MAX_LINKS = 10; // power node laser range (tiles) and link limit
  const BUS_MAX_PHASE = 24; // a phase conveyor chain moves ≈30 items/s
  function layout(order, { phase = false, hasRaw = true, liquids = {} } = {}) {
    const busBlock = phase ? PHASE : BRIDGE;
    const hasBus = order.some(s => Object.keys(s.inputs).length);
    const lines = order.map((s, k) => {
      const n = s.count, sz = s.size, hasLiquid = s.liquidIn || s.liquidOut;
      const nt = s.liquidOut || s.byproducts ? n : Math.ceil(n / 2), nb = n - nt;
      const p = Math.max(hasBus ? 3 : 1, sz + (s.liquidIn && s.liquidOut ? 2 : hasLiquid ? 1 : 0));
      // Short regular-bridge links need more relays in the incoming turn column.
      // Keep lower crafters a tile away so they cannot dump into that column.
      const off = !phase && k > 0 && nb > 0 ? 1 : 0;
      const span = off + (nt - 1) * p + sz;
      return { s, k, n, sz, p, nt, nb, off, span, last: k === order.length - 1, mir: k % 2 === 1 };
    });
    const W = Math.max(2, ...lines.map(l => l.span + (l.s.byproducts ? 3 : 0)));
    let y = 0;
    for (const l of lines) {
      l.y0 = y;
      l.lowRow = l.nb > 0 || l.k > 0;
      l.busY = y + (l.nb > 0 ? l.sz + 2 : l.lowRow ? 1 : 0);
      l.topY = l.busY + l.sz + 2;
      y = l.topY + (l.s.byproducts ? 4 : l.s.liquidIn || l.s.liquidOut ? 2 : 1);
    }
    const tiles = new Map(), occupied = new Map(), consumers = [], crafters = [], reserved = new Set();
    const key = (x, y) => `${x},${y}`;
    const lo = t => Math.floor((t.size - 1) / 2), hi = t => t.size - 1 - lo(t);
    const put = (block, x, y, rot = 0, config = null, size = 1) => {
      const t = { block, x, y, rot, config, size };
      for (let a = x - lo(t); a <= x + hi(t); a++) for (let b = y - lo(t); b <= y + hi(t); b++) {
        if (occupied.has(key(a, b))) throw new Error(`no room for ${block} at ${a},${b}`);
        occupied.set(key(a, b), t);
      }
      tiles.set(key(x, y), t);
      if (block === PHASE) consumers.push({ x, y, sz: 1, t });
      return t;
    };
    const linkB = (a, b) => {
      const dx = Math.sign(b.x - a.x), dy = Math.sign(b.y - a.y), range = a.block === PHASE ? 12 : 4;
      const distance = p => Math.abs(b.x - p.x) + Math.abs(b.y - p.y);
      if (a.block !== b.block || (dx && dy) || a === b) throw new Error('invalid item bridge link');
      while (distance(a) > range) {
        let k = range;
        while (k && (occupied.has(key(a.x + dx * k, a.y + dy * k)) || reserved.has(key(a.x + dx * k, a.y + dy * k)))) k--;
        if (!k) throw new Error(`no room for a ${a.block} relay`);
        const r = put(a.block, a.x + dx * k, a.y + dy * k);
        a.config = { point: [r.x - a.x, r.y - a.y] }; a = r;
      }
      a.config = { point: [b.x - a.x, b.y - a.y] };
    };
    const chain = points => { for (let i = 1; i < points.length; i++) linkB(points[i - 1], points[i]); };
    const reserve = (t, sign) => {
      const [dx, dy] = dirs[t.rot];
      reserved.add(key(t.x + sign * dx, t.y + sign * dy));
      return t;
    };
    const turnX = l => l.mir ? (phase ? -2 : -1) : W + (phase ? 1 : 0);
    let input = null, product = null, excess = null, incoming = null;
    const byproducts = [];
    for (const l of lines) {
      const { s, sz, p, mir } = l, E = mir ? L : R, dE = mir ? -1 : 1;
      const gx = (x, w = 1) => (mir ? W - x - w : x) + Math.floor((w - 1) / 2);
      const X = turnX(l), feeds = new Set(), collections = [];
      const half = (cnt, craftY, side) => {
        if (!cnt) return;
        const top = side === 'top', d = top ? 1 : -1, collect = top ? l.topY : l.y0;
        const take = [];
        for (let i = 0; i < cnt; i++) {
          const cx = l.off + i * p;
          if (Object.keys(s.inputs).length) {
            feeds.add(cx);
            // Single-output crafters can't send their output back through the inverted sorter.
            // Disassemblers take only scrap: pass that one input and block all their outputs.
            if (s.byproducts) put('sorter', gx(cx), l.busY + d, 0, { item: Object.keys(s.inputs)[0] });
            else put('inverted-sorter', gx(cx), l.busY + d, 0, s.liquidOut ? null : { item: s.out });
          }
          const c = { x: gx(cx, sz), y: craftY + Math.floor((sz - 1) / 2), sz, l };
          c.t = put(s.block, c.x, c.y, 0, null, sz); crafters.push(c);
          if (s.power !== false) consumers.push(c);
          if (!s.liquidOut) take.push(put(BRIDGE, gx(cx), collect));
        }
        if (take.length) collections.push({ y: collect, take });
      };
      half(l.nt, l.busY + 2, 'top');
      half(l.nb, l.busY - 1 - sz, 'low');

      // Both sides empty into the turn column. The final column merges only product;
      // its bridge links cross the bus without handing product to the excess port.
      const skipBus = l.k === 0 && !hasRaw && !feeds.size;
      if (l.last && l.nb && hasBus) reserved.add(key(X, l.busY)); // keep the horizontal crossing free
      const colYs = [...new Set([
        ...collections.map(c => c.y), ...(!l.last && hasBus && !skipBus ? [l.busY] : []),
        ...(!l.last && hasBus ? [lines[l.k + 1].busY] : [])
      ])].sort((a, b) => a - b);
      const col = new Map(colYs.map(y => [y, put(busBlock, X, y)]));
      chain([...col.values()]);
      const nextEntry = !l.last && hasBus ? col.get(lines[l.k + 1].busY) : null;
      if (l.last && !s.liquidOut) {
        product = reserve(put(busBlock, X + dE, l.topY, E), 1);
        linkB(col.get(l.topY), product);
      }
      for (const { y, take } of collections) {
        if (s.byproducts) {
          const sx = gx(l.span + 1);
          take.push(put(BRIDGE, sx - dE, y));
          chain(take);
          put('sorter', sx, y, 0, { item: s.out });
          take.splice(0, take.length, put(BRIDGE, sx + dE, y));
          const reject = put(BRIDGE, sx, y + 1);
          const end = reserve(put(BRIDGE, sx, y + 2, U), 1);
          linkB(reject, end); byproducts.push({ t: end, res: s.byproducts });
        }
        take.push(phase ? put(BRIDGE, X - dE, y) : col.get(y));
        chain(take);
      }

      if (!hasBus || skipBus) { incoming = nextEntry; continue; }
      if (!feeds.size) feeds.add(0); // pass-through stage
      const G = [...feeds].sort((a, b) => a - b);
      for (const g of G) put('underflow-gate', gx(g), l.busY, E);
      const fx = gx(G[0]) - dE;
      const first = incoming?.x === fx ? incoming : put(busBlock, fx, l.busY);
      if (l.k === 0) {
        input = reserve(put(busBlock, first.x - dE, l.busY, E), -1);
        linkB(input, first);
      } else {
        if (incoming !== first) linkB(incoming, first);
      }
      for (let i = 1; i < G.length; i++) linkB(put(busBlock, gx(G[i - 1]) + dE, l.busY), put(busBlock, gx(G[i]) - dE, l.busY));
      const gl = gx(G.at(-1)), next = col.get(l.busY);
      if (l.last) {
        excess = reserve(put(busBlock, X + (l.nb ? 2 : 1) * dE, l.busY, E), 1);
        linkB(put(busBlock, gl + dE, l.busY), excess);
      } else if (gl + dE !== next.x) linkB(put(busBlock, gl + dE, l.busY), next);
      incoming = nextEntry;
    }
    // Each liquid gets its own directed network. Start with a route from a producer
    // (or an edge inlet) to a consumer, then branch at routers and merge other producers.
    // Route internal pipes first so external supplies can go around them.
    const liquidPorts = {};
    const liquidsInUse = new Set(crafters.flatMap(c => c.l.s.liquidIn ? [c.l.s.liquidIn.res] : []));
    const liquidOutputs = crafters.filter(c => c.l.s.liquidOut);
    const terminal = lines.at(-1).s;
    if (terminal.liquidOut) liquidsInUse.add(terminal.out);
    const adj = (x, y, r) => [x + dirs[r][0], y + dirs[r][1]];
    for (const res of [...liquidsInUse].sort((a, b) => (a in liquids) - (b in liquids))) {
      const sources = liquidOutputs.filter(c => c.l.s.out === res);
      const sinks = crafters.filter(c => c.l.s.liquidIn?.res === res);
      const foreign = new Set(liquidOutputs.filter(c => c.l.s.out !== res).map(c => c.t));
      const sinkTiles = new Set(sinks.map(c => c.t));
      const neighbours = (x, y) => dirs.map((_, r) => occupied.get(key(...adj(x, y, r))));
      const exposed = (x, y) => neighbours(x, y).some(t => foreign.has(t));
      const canBranch = p => !p.outlet && !exposed(p.x, p.y) &&
        neighbours(p.x, p.y).every(t => t?.block !== PIPE);
      const network = new Map();
      const open = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y)) &&
        neighbours(x, y).every(t => !t || (!foreign.has(t) || sinkTiles.has(t)) && t.block !== 'liquid-router');
      const face = c => {
        const points = [];
        for (let x = c.x - lo(c.t) - 1; x <= c.x + hi(c.t) + 1; x++) {
          for (let y = c.y - lo(c.t) - 1; y <= c.y + hi(c.t) + 1; y++) {
            const r = dirs.findIndex((_, r) => occupied.get(key(...adj(x, y, r))) === c.t);
            if (r >= 0) points.push({ x, y, r });
          }
        }
        return points;
      };
      const outputFace = c => face(c).filter(p => !c.l.s.liquidIn || p.y === c.l.topY);
      const bounds = margin => {
        const all = [...tiles.values()];
        return [Math.min(...all.map(t => t.x - lo(t))) - margin, Math.max(...all.map(t => t.x + hi(t))) + margin,
          Math.min(...all.map(t => t.y - lo(t))) - margin, Math.max(...all.map(t => t.y + hi(t))) + margin];
      };
      const ports = ([x0, x1, y0, y1]) => {
        const pp = [];
        for (let x = x0; x <= x1; x++) pp.push({ x, y: y0, r: 3 }, { x, y: y1, r: U });
        for (let y = y0; y <= y1; y++) pp.push({ x: x0, y, r: L }, { x: x1, y, r: R });
        return pp;
      };
      // For a sink, stop at a tile that can point at the crafter. For a producer
      // after the first, stop beside a pipe that accepts from this direction.
      const route = (starts, goals) => {
        for (const margin of [0, 1, 3]) {
          const box = bounds(margin), [x0, x1, y0, y1] = box;
          const ok = (x, y) => x >= x0 && x <= x1 && y >= y0 && y <= y1 && open(x, y) && !network.has(key(x, y));
          const queue = [], seen = new Set();
          const add = (p, prev = null, from = null) => {
            const k = key(p.x, p.y);
            if (seen.has(k)) return;
            seen.add(k); queue.push({ ...p, prev, from });
          };
          for (const p of starts(box)) {
            if (p.out) { // existing pipes can branch, but ports stay directional
              if (!canBranch(p)) continue;
              for (const [r, [dx, dy]] of dirs.entries()) {
                if (ok(p.x + dx, p.y + dy)) add({ x: p.x + dx, y: p.y + dy }, p, r);
              }
            } else if (ok(p.x, p.y)) add(p);
          }
          const ends = new Map(goals(box).filter(p => ok(p.x, p.y)).map(p => [key(p.x, p.y), p]));
          for (let i = 0; i < queue.length; i++) {
            let p = queue[i];
            const end = ends.get(key(p.x, p.y));
            if (end && (p.from == null || end.r !== (p.from + 2) % 4) && (!p.inlet || p.r === end.r)) {
              let rot = end.r;
              if (end.outlet) p.outlet = true;
              for (;;) {
                if (p.out) { p.out.add(rot); break; }
                p.out = new Set([rot]); network.set(key(p.x, p.y), p);
                if (p.inlet) reserved.add(key(...adj(p.x, p.y, (rot + 2) % 4)));
                if (p.outlet) reserved.add(key(...adj(p.x, p.y, rot)));
                if (!p.prev) break;
                rot = p.from; p = p.prev;
              }
              return;
            }
            if (exposed(p.x, p.y)) continue; // only a terminal pipe may touch another liquid producer
            for (const [r, [dx, dy]] of dirs.entries()) {
              if (p.inlet && r !== p.r) continue;
              const x = p.x + dx, y = p.y + dy;
              if (ok(x, y)) add({ x, y }, p, r);
            }
          }
        }
        throw new Error(`no conduit route for ${res}`);
      };
      const outlet = terminal.liquidOut && terminal.out === res;
      const sinksToRoute = sinks.map(c => () => face(c));
      if (outlet) sinksToRoute.push(box => ports(box).map(p => ({ ...p, outlet: true })));
      const from = sources.length ? () => outputFace(sources[0]) :
        box => ports(box).filter(p => sinksToRoute.length === 1 || canBranch(p)).map(p => ({ ...p, r: (p.r + 2) % 4, inlet: true }));
      for (const goal of sinksToRoute) {
        // If the next crafter already touches a pipe pointing at it, there is no new branch.
        if (goal(bounds(0)).some(p => network.get(key(p.x, p.y))?.out.has(p.r))) continue;
        route(network.size ? () => network.values() : from, goal);
      }
      for (const c of sources.slice(1)) {
        if (outputFace(c).some(p => {
          const t = network.get(key(p.x, p.y));
          return t && !t.out.has(p.r);
        })) continue;
        route(() => outputFace(c), () => [...network.values()].flatMap(p => dirs.flatMap((_, r) =>
          p.out.has(r) ? [] : [{ x: p.x + dirs[r][0], y: p.y + dirs[r][1], r: (r + 2) % 4 }])));
      }
      for (const p of network.values()) {
        const t = put(p.out.size > 1 ? 'liquid-router' : PIPE, p.x, p.y, p.out.values().next().value);
        if (p.inlet) liquidPorts[res] = { t: reserve(t, -1), rate: liquids[res] };
        if (p.outlet) product = reserve(t, 1);
      }
    }
    // ---- power ----
    // circle (node laser) vs building hitbox, like PowerNode.overlaps
    const reach = (n, b) => {
      const o = (b.sz - 1) / 2 - Math.floor((b.sz - 1) / 2), h = b.sz / 2;
      const dx = Math.max(0, Math.abs(n.x - (b.x + o)) - h), dy = Math.max(0, Math.abs(n.y - (b.y + o)) - h);
      return dx * dx + dy * dy <= RANGE * RANGE;
    };
    const nodes = [], free = new Map(), preferred = new Set(lines.flatMap(l => [l.busY - 1, l.busY + 1]));
    const dist = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
    const nodeAt = (x, y) => {
      const n = { x, y, sz: 1, links: [] };
      free.delete(key(x, y)); nodes.push(n);
      return n;
    };
    const best = (points, score, valid) => {
      let win, min = Infinity;
      for (const p of points) if (valid(p)) {
        const n = score(p);
        if (n < min) { min = n; win = p; }
      }
      return win;
    };
    const join = (a, b) => { a.links.push(b); b.links.push(a); };
    if (consumers.length) {
      for (let y = 0; y <= lines.at(-1).topY; y++) for (let x = phase ? -2 : -1; x <= W + (phase ? 1 : 0); x++) {
        if (!occupied.has(key(x, y)) && !reserved.has(key(x, y))) free.set(key(x, y), { x, y, sz: 1 });
      }
      for (const c of consumers) {
        let nd = best(nodes, n => dist(n, c), n => n.links.length < MAX_LINKS - 3 && reach(n, c));
        if (!nd) {
          const p = best(free.values(), n => dist(n, c) + (preferred.has(n.y) && n.x >= 0 && n.x < W ? 0 : 2), n => reach(n, c));
          if (!p) throw new Error(`a power node cannot reach ${c.t.block}`);
          nd = nodeAt(p.x, p.y);
        }
        nd.links.push(c);
      }
      // Join into one grid; use empty tiles as relays when two nodes can't link directly.
      const connected = [nodes[0]];
      for (const nd of nodes.slice(1)) {
        const path = [{ ...nd, prev: null }];
        const seen = new Set();
        for (let i = 0; i < path.length; i++) {
          const p = path[i];
          let other = best(connected, n => dist(n, p), n => n.links.length < MAX_LINKS && reach(n, p));
          if (other) {
            for (let r = p; r.prev; r = r.prev) {
              const relay = nodeAt(r.x, r.y);
              join(other, relay); connected.push(relay);
              other = relay;
            }
            join(other, nd); connected.push(nd);
            break;
          }
          for (let dx = -RANGE; dx <= RANGE; dx++) for (let dy = -RANGE; dy <= RANGE; dy++) {
            const k = key(p.x + dx, p.y + dy), q = free.get(k);
            if (q && !seen.has(k) && reach(p, q)) { seen.add(k); path.push({ ...q, prev: p }); }
          }
        }
        if (!connected.includes(nd)) throw new Error('power nodes could not be joined');
      }
      for (const nd of nodes) put('power-node', nd.x, nd.y, 0, { links: nd.links.map(b => [b.x - nd.x, b.y - nd.y]) });
    }
    const all = [...tiles.values()];
    const minX = Math.min(...all.map(t => t.x - lo(t))), minY = Math.min(...all.map(t => t.y - lo(t)));
    const at = t => [t.x - minX, t.y - minY];
    const ports = {
      input: input ? at(input) : null, product: at(product), excess: excess ? at(excess) : null,
      node: nodes.length ? at(nodes[0]) : null,
      liquids: Object.fromEntries(Object.entries(liquidPorts).map(([res, p]) => [res, {
        at: at(p.t), rate: p.rate, from: ['west', 'south', 'east', 'north'][p.t.rot]
      }])),
      byproducts: byproducts.map(p => ({ at: at(p.t), resources: p.res }))
    };
    for (const t of all) { t.x -= minX; t.y -= minY; }
    const width = Math.max(...all.map(t => t.x + hi(t) + 1)), height = Math.max(...all.map(t => t.y + hi(t) + 1));
    return { tiles: all, width, height, ports, phase, rows: lines.map(l => ({ block: l.s.block, out: l.s.out, n: l.n, inputs: [...Object.keys(l.s.inputs), ...(l.s.liquidIn ? [l.s.liquidIn.res] : [])] })) };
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

  const api = { plan, layout, feed, encode, BUS_MAX, BUS_MAX_PHASE, PIPE_MAX, PIPE_MAX_EXTERNAL };
  if (typeof module !== 'undefined') module.exports = api; else root.Blueprint = api;
})(typeof window !== 'undefined' ? window : globalThis);
