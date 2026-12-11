// Builds a working Mindustry factory schematic for a production chain.
//
// Single-item inlets join an internal item bus that snakes through the crafting
// stages. Underflow gates feed the crafters; their collections join the bus at
// the turn or feed back at the inlet. Only the requested item goes to OUT;
// unused bus items and unwanted byproducts have other exits. Each liquid has
// its own directed pipe network.
//
// Works in the browser (window.Blueprint) and in node (module.exports) for testing.
(function (root) {
  // A saturated bridge chain delivers 11 items/s in game; leave 1 item/s of headroom.
  const BUS_MAX = 10;
  const PIPE_MAX = 120; // conservative cap on liquid production and merges
  const PIPE_MAX_EXTERNAL = 240; // tested on a pulse-conduit manifold feeding 14 cultivators
  const keys = Object.keys;
  const sum = xs => xs.reduce((a, b) => a + b, 0);
  const needs = s => [...keys(s.inputs), ...keys(s.liquidInputs)];
  const rate = (s, k) => s.inputs[k] ?? s.liquidInputs[k];
  const output = (s, k) => s.itemOutputs[k] ?? s.liquidOutputs[k];

  function plan(stages, product, primary, credits = new Set()) {
    const byKey = new Map(stages.map(s => [s.key, s]));
    const source = new Map([...primary].map(([k, id]) => [k, byKey.get(id)]));
    const terminal = source.get(product);
    // A dedicated recipe can cover the rest of a partially credited ingredient.
    // Its byproduct producer still feeds that resource into the same bus.
    const producers = k => {
      const p = source.get(k);
      return !p ? [] : credits.has(k) ? [p, ...stages.filter(s => s !== p && output(s, k))] : [p];
    };
    const order = [], seen = new Set();
    const visit = s => {
      if (seen.has(s)) return;
      seen.add(s);
      for (const k of needs(s)) for (const p of producers(k)) if (p !== terminal) visit(p);
      order.push(s);
    };
    stages.filter(s => s !== terminal).forEach(visit);
    visit(terminal);
    const deps = s => needs(s).map(k => source.get(k)).filter(Boolean);
    const dependsOn = (s, goal, visited = new Set()) => {
      if (s === goal) return true;
      if (visited.has(s)) return false;
      visited.add(s);
      return deps(s).some(p => dependsOn(p, goal, visited));
    };
    const used = new Set([product, ...order.flatMap(needs)]), back = new Set();
    const lines = order.map((s, i) => {
      const serve = [...used].filter(k => source.get(k) === s);
      const cyclic = needs(s).filter(k => source.has(k) && dependsOn(source.get(k), s));
      const seed = cyclic.filter(k => order.indexOf(source.get(k)) >= i);
      for (const k of keys(s.inputs)) for (const p of producers(k)) if (order.indexOf(p) >= i) back.add(p);
      return { ...s, serve, cyclic, seed, out: s === terminal ? product : serve[0] ?? s.out };
    });
    if (back.size > 1) return { why: 'the item loop needs more than one return line' };
    if (order.some(s => rate(s, product) != null)) {
      return { why: 'the requested product is also needed inside the factory and needs a priority outlet' };
    }
    for (let i = 0; i < order.length; i++) {
      const s = lines[i], items = keys(s.itemOutputs);
      s.returnItems = back.has(order[i]);
      const ins = keys(s.inputs);
      s.guard = ins.length > 0 && (items.length > 1 && ins.length > 1 || items.some(k => ins.includes(k)));
      const carried = items.filter(k => used.has(k) && producers(k).includes(order[i]));
      s.discardItems = items.length > 0 && !carried.length;
      if (keys(s.liquidInputs).some(k => !source.has(k) && order.some(p => p.liquidOutputs[k]))) {
        return { why: 'an externally supplied liquid is also made inside the factory and needs a separate circuit' };
      }
      // Single useful item: strip other outputs at the collection. With several useful items,
      // let the crafters pick what they need off the bus and clear the rest at EXCESS.
      s.sortOutput = items.length > 1 && (s === lines.at(-1) && s.itemOutputs[product]
        ? product : carried.length === 1 && !s.returnItems ? carried[0] : null);
    }
    return { lines, source, credits };
  }

  // Size whole buildings from the target upstream. An earlier consumer of a shared
  // item can eat at full speed, so budget that much unless a backed-up liquid pipe
  // throttles it. For a sole consumer, use its running rate rather than letting
  // rounding increase the required feed each time we go around a loop.
  function feed({ lines, source, credits }, product, target, copies) {
    const whole = c => Math.max(1, Math.ceil(c - 1e-9));
    const st = lines.map(s => ({ ...s, run: s.count / copies, n: whole(s.count / copies) }));
    const users = k => st.filter(s => rate(s, k) != null);
    const share = (c, k, last) => {
      const liquidUsers = keys(c.liquidOutputs).flatMap(users);
      const linked = Object.hasOwn(c.inputs, k) && liquidUsers.length && liquidUsers.every(s => Object.hasOwn(s.inputs, k));
      // A loop's liquid draw can be metered by one of this crafter's raw item feeds.
      const metered = c.liquidInputs[k] && c.cyclic.includes(k) &&
        keys(c.inputs).some(i => !source.has(i) && users(i).at(-1) === c);
      // A pipe-linked producer runs as fast as its consumers' whole buildings can drink.
      const drunk = () => Math.max(...keys(c.liquidOutputs).map(l =>
        sum([...new Set(users(l))].map(u => rate(u, l) * u.n)) / c.liquidOutputs[l]));
      return rate(c, k) * (c === last || metered ? c.run : linked ? Math.min(c.n, Math.max(c.run, drunk())) : c.n);
    };
    const demand = k => { const u = users(k); return sum(u.map(c => share(c, k, u.at(-1)))); };
    // Credit the tree's planned co-production when it lands upstream of every
    // consumer. Do not rely on a co-producer downstream for the balance.
    const supplemental = (p, k) => !credits.has(k) ? 0 : sum(st
      .slice(0, st.findIndex(s => rate(s, k) != null))
      .filter(s => s !== p).map(s => (output(s, k) ?? 0) * s.count / copies));
    // Iteration also handles dependencies whose pipe (or return bridge) goes backwards.
    // A non-productive loop must not turn into an arbitrarily huge blueprint.
    let stable = false;
    for (let pass = 0; pass < 128 && !stable; pass++) {
      stable = true;
      for (const p of [...st].reverse()) {
        const run = Math.max(p.run, ...p.serve.map(k => (demand(k) + (k === product ? target / copies : 0) - supplemental(p, k)) / output(p, k)));
        if (run - p.run > 1e-9) stable = false;
        p.run = run;
        p.n = whole(run);
      }
    }
    if (!stable) return { why: 'the material balance of the recipe loop cannot sustain the requested output' };

    const raw = {};
    for (const k of new Set(st.flatMap(s => keys(s.inputs)))) if (!source.has(k)) raw[k] = demand(k);
    const lastOf = s => keys(s.inputs).some(k => users(k).at(-1) === s);
    const itemTotal = s => sum(Object.values(s.itemOutputs));
    const speed = s => lastOf(s) && keys(s.itemOutputs).length === 1 ? s.run : s.n;
    const itemOut = s => (s.sortOutput ? s.itemOutputs[s.sortOutput] : itemTotal(s)) * speed(s);
    const last = st.at(-1);
    const returnLoad = sum(st.filter(s => s.returnItems).map(s =>
      s === last && s.sortOutput ? itemTotal(s) * s.n - itemOut(s) : itemOut(s)));
    // Upper bound on entering each line: remaining raw supplies plus earlier outputs
    // (some of those will already have been consumed). Returns enter at the start.
    let load = Math.max(...st.map((_, i) => returnLoad + sum(st.map((s, j) => j >= i
      ? sum(keys(s.inputs).filter(k => !source.has(k)).map(k => share(s, k, users(k).at(-1))))
      : s.returnItems || s.discardItems ? 0 : itemOut(s)))));
    if (!st.some(s => keys(s.inputs).length)) load = 0;
    const belt = Math.max(returnLoad, ...st.map(s => keys(s.liquidOutputs).length || s.sortOutput || s.returnItems || s.discardItems || s.guard ? itemTotal(s) * s.n :
      Math.min(itemOut(s), itemTotal(s) * Math.ceil(s.n / 2))));
    const liquidKeys = new Set(st.flatMap(s => [...keys(s.liquidInputs), ...keys(s.liquidOutputs)]));
    const liquidRates = Object.fromEntries([...liquidKeys].map(k => [k, Math.max(demand(k),
      sum(st.map(s => (s.liquidOutputs[k] ?? 0) * s.n)))]));
    const liquids = Object.fromEntries([...liquidKeys].filter(k => !source.has(k) &&
      !st.some(s => s.liquidOutputs[k])).map(k => [k, demand(k)]));
    return { stages: st.map(s => ({ ...s, count: s.n })), raw, liquids, liquidRates, load, belt,
      productBelt: last.itemOutputs[product] ? last.itemOutputs[product] * speed(last) : 0 };
  }

  const R = 0, U = 1, L = 2;
  const dirs = [[1, 0], [0, 1], [-1, 0], [0, -1]];
  const PIPE = 'pulse-conduit', BRIDGE = 'bridge-conveyor', PHASE = 'phase-conveyor';
  const RANGE = 6, MAX_LINKS = 10; // power node laser range (tiles) and link limit
  const BUS_MAX_PHASE = 24; // a phase conveyor chain moves ≈30 items/s
  function layout(order, { phase = false, raw = {}, liquids = {} } = {}) {
    const busBlock = phase ? PHASE : BRIDGE;
    const hasBus = order.some(s => keys(s.inputs).length);
    const hasReturn = order.some(s => s.returnItems);
    const rawKeys = keys(raw), hasRaw = rawKeys.length > 0;
    const lines = order.map((s, k) => {
      const n = s.count, sz = s.size, lin = keys(s.liquidInputs).length, lout = keys(s.liquidOutputs).length;
      const guard = s.guard;
      const nt = lout || s.sortOutput || s.returnItems || s.discardItems || guard ? n : Math.ceil(n / 2), nb = n - nt;
      const p = Math.max(guard ? 4 : hasBus ? 3 : 1, sz + (lin > 1 || lout > 1 || lin && lout ? 2 : lin || lout ? 1 : 0));
      // Short regular-bridge links need more relays in the incoming turn column.
      // Keep lower crafters a tile away so they cannot dump into that column.
      const off = !phase && k > 0 && nb > 0 ? 1 : 0;
      const span = off + (nt - 1) * p + sz;
      return { s, k, n, sz, p, nt, nb, off, span, guard, last: k === order.length - 1, mir: k % 2 === 1 };
    });
    const W = Math.max(2, ...lines.map(l => l.span + (l.s.sortOutput || l.s.returnItems ? 3 : l.guard ? 2 : 0)));
    let y = 0;
    for (const l of lines) {
      l.y0 = y;
      l.lowRow = l.nb > 0 || l.k > 0;
      l.busY = y + (l.nb > 0 ? l.sz + 2 : l.lowRow ? 1 : 0);
      l.topY = l.busY + l.sz + 2;
      y = l.topY + (l.s.sortOutput || l.s.returnItems ? 4 : keys(l.s.liquidInputs).length || keys(l.s.liquidOutputs).length ? 2 : 1);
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
    let product = null, excess = null, incoming = null, returnFrom = null, returnTo = null;
    const items = {};
    const byproducts = [];
    for (const l of lines) {
      const { s, sz, p, mir } = l, E = mir ? L : R, dE = mir ? -1 : 1;
      const gx = (x, w = 1) => (mir ? W - x - w : x) + Math.floor((w - 1) / 2);
      const X = turnX(l), feeds = new Set(), collections = [];
      const itemIns = keys(s.inputs), itemOuts = keys(s.itemOutputs), makeProduct = l.last && s.itemOutputs[s.out];
      const half = (cnt, craftY, side) => {
        if (!cnt) return;
        const top = side === 'top', d = top ? 1 : -1, collect = top ? l.topY : l.y0;
        const take = [];
        for (let i = 0; i < cnt; i++) {
          const cx = l.off + i * p;
          if (itemIns.length) {
            feeds.add(cx);
            // Block the crafter from offloading its own output into the input branch.
            if (l.guard) put('inverted-sorter', gx(cx), l.busY + d);
            else if (itemOuts.length > 1) put('sorter', gx(cx), l.busY + d, 0, { item: itemIns[0] });
            else put('inverted-sorter', gx(cx), l.busY + d, 0, itemOuts.length ? { item: itemOuts[0] } : null);
          }
          const c = { x: gx(cx, sz), y: craftY + Math.floor((sz - 1) / 2), sz, l };
          c.t = put(s.block, c.x, c.y, 0, null, sz); crafters.push(c);
          if (s.power !== false) consumers.push(c);
          if (itemOuts.length) take.push(put(BRIDGE, gx(cx), collect));
        }
        if (take.length) collections.push({ y: collect, take });
      };
      half(l.nt, l.busY + 2, 'top');
      half(l.nb, l.busY - 1 - sz, 'low');

      // Both sides empty into the turn column. The final column merges only product;
      // its bridge links cross the bus without handing product to the excess port.
      const skipBus = l.k === 0 && !hasRaw && !hasReturn && !feeds.size;
      if (l.last && l.nb && hasBus) reserved.add(key(X, l.busY)); // keep the horizontal crossing free
      const colYs = [...new Set([
        ...(!s.discardItems && (!s.returnItems || makeProduct) ? collections.map(c => c.y) : []), ...(!l.last && hasBus && !skipBus ? [l.busY] : []),
        ...(!l.last && hasBus ? [lines[l.k + 1].busY] : [])
      ])].sort((a, b) => a - b);
      const col = new Map(colYs.map(y => [y, put(busBlock, X, y)]));
      chain([...col.values()]);
      const nextEntry = !l.last && hasBus ? col.get(lines[l.k + 1].busY) : null;
      if (makeProduct) {
        product = reserve(put(busBlock, X + dE, l.topY, E), 1);
        linkB(col.get(l.topY), product);
      }
      for (const { y, take } of collections) {
        if (s.discardItems) {
          const end = reserve(put(BRIDGE, X + dE, y, E), 1);
          chain([...take, end]);
          byproducts.push({ t: end, res: itemOuts });
          continue;
        }
        if (s.sortOutput) {
          const sx = gx(l.span + 1);
          take.push(put(BRIDGE, sx - dE, y));
          chain(take);
          put('sorter', sx, y, 0, { item: s.sortOutput });
          take.splice(0, take.length, put(BRIDGE, sx + dE, y));
          const reject = put(BRIDGE, sx, y + 1);
          const end = put(BRIDGE, sx, y + 2, U);
          linkB(reject, end);
          if (s.returnItems) returnFrom = end;
          else byproducts.push({ t: reserve(end, 1), res: itemOuts.filter(k => k !== s.sortOutput) });
        } else if (s.returnItems) {
          // This collection rejoins the bus at the inlet, not at this row's turn.
          const x = gx(l.span + 1), end = put(BRIDGE, x, y + 2);
          chain([...take, put(BRIDGE, x, y), end]);
          returnFrom = end;
          continue;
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
        // Each external connection feeds only one item. Adjacent, directed
        // branches meet on a short internal trunk before the first gate.
        let downstream = first;
        for (const [i, res] of rawKeys.entries()) {
          const join = rawKeys.length === 1 ? first : put(busBlock, first.x - 1, first.y - i);
          if (join !== downstream) linkB(join, downstream);
          const port = reserve(put(busBlock, join.x - 1, join.y, R), -1);
          linkB(port, join);
          items[res] = port;
          downstream = join;
        }
        if (hasReturn) returnTo = first;
      } else {
        if (incoming !== first) linkB(incoming, first);
      }
      // When no single filter can protect a crafter's inputs, an extra
      // pass-through sorter protects the bus. The gate won't transfer from one
      // instant block (the crafter's feeder) to another (this guard), but can
      // take the forward flow from a bridge. The upper-only row leaves the
      // opposite side empty, and the previous bridge can't accept in reverse.
      if (l.guard) for (const g of G) put('inverted-sorter', gx(g) + dE, l.busY);
      const step = (l.guard ? 2 : 1) * dE;
      for (let i = 1; i < G.length; i++) linkB(put(busBlock, gx(G[i - 1]) + step, l.busY), put(busBlock, gx(G[i]) - dE, l.busY));
      const gl = gx(G.at(-1)), next = col.get(l.busY);
      if (l.last) {
        excess = reserve(put(busBlock, X + (l.nb ? 2 : 1) * dE, l.busY, E), 1);
        linkB(put(busBlock, gl + step, l.busY), excess);
      } else if (gl + step !== next.x) linkB(put(busBlock, gl + step, l.busY), next);
      incoming = nextEntry;
    }
    if (returnFrom) {
      const x = -5, dest = phase ? put(BRIDGE, returnTo.x, returnTo.y - 1, U) : returnTo;
      chain([returnFrom, put(BRIDGE, x, returnFrom.y), put(BRIDGE, x, dest.y), dest]);
    }
    // Each liquid gets its own directed network. Start with a route from a producer
    // (or an edge inlet) to a consumer, then branch at routers and merge other producers.
    // Route internal pipes first so external supplies can go around them.
    const liquidPorts = {};
    const liquidsInUse = new Set(order.flatMap(s => [...keys(s.liquidInputs), ...keys(s.liquidOutputs)]));
    const liquidOutputs = crafters.filter(c => keys(c.l.s.liquidOutputs).length);
    const terminal = lines.at(-1).s;
    const seeds = [];
    for (const l of lines) {
      const c = crafters.find(c => c.l === l);
      for (const res of l.s.seed) {
        const liquid = !!l.s.liquidInputs[res];
        const amount = liquid ? Math.ceil(Math.min(rate(l.s, res), l.s.liquidCapacity)) :
          Math.max(1, Math.round(rate(l.s, res) * l.s.craftSeconds));
        seeds.push({ t: c.t, res, amount, liquid });
      }
    }
    const adj = (x, y, r) => [x + dirs[r][0], y + dirs[r][1]];
    for (const res of [...liquidsInUse].sort((a, b) => (a in liquids) - (b in liquids))) {
      const sources = liquidOutputs.filter(c => c.l.s.liquidOutputs[res]);
      const sinks = crafters.filter(c => c.l.s.liquidInputs[res]);
      const foreign = new Map(liquidOutputs.map(c => [c.t, keys(c.l.s.liquidOutputs)
        .filter(k => k !== res).map(k => c.l.s.liquidDirs[k])]));
      const neighbours = (x, y) => dirs.map((_, r) => occupied.get(key(...adj(x, y, r))));
      const exposed = (x, y, ignore = null) => neighbours(x, y).some((t, r) =>
        t !== ignore && foreign.get(t)?.some(d => d == null || d === (r + 2) % 4));
      const canBranch = p => !p.outlet && !exposed(p.x, p.y) &&
        neighbours(p.x, p.y).every(t => t?.block !== PIPE);
      const network = new Map();
      const open = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y)) &&
        neighbours(x, y).every(t => t?.block !== 'liquid-router');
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
      const outputFace = c => face(c).filter(p => {
        const dir = c.l.s.liquidDirs[res];
        return dir == null ? !keys(c.l.s.liquidInputs).length || p.y === c.l.topY : p.r === (dir + 2) % 4;
      });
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
      const outlet = terminal.out === res && terminal.liquidOutputs[res];
      const reject = sources.length && !outlet && !sinks.length;
      const sinksToRoute = sinks.map(c => () => face(c).filter(p => !exposed(p.x, p.y, c.t)));
      if (outlet || reject) sinksToRoute.push(box => ports(box).filter(p => !exposed(p.x, p.y)).map(p => ({ ...p, outlet: true })));
      const from = sources.length ? () => outputFace(sources[0]).filter(p => !exposed(p.x, p.y)) :
        box => ports(box).filter(p => !exposed(p.x, p.y) && (sinksToRoute.length === 1 ||
          neighbours(p.x, p.y).every(t => t?.block !== PIPE))).map(p => ({ ...p, r: (p.r + 2) % 4, inlet: true }));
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
        route(() => outputFace(c).filter(p => !exposed(p.x, p.y)), () => [...network.values()].flatMap(p => dirs.flatMap((_, r) =>
          p.out.has(r) ? [] : [{ x: p.x + dirs[r][0], y: p.y + dirs[r][1], r: (r + 2) % 4 }])));
      }
      for (const p of network.values()) {
        const t = put(p.out.size > 1 ? 'liquid-router' : PIPE, p.x, p.y, p.out.values().next().value);
        if (p.inlet) liquidPorts[res] = { t: reserve(t, -1), rate: liquids[res] };
        if (p.outlet) {
          reserve(t, 1);
          if (outlet) product = t;
          else byproducts.push({ t, res: [res], liquid: true });
        }
        for (const seed of seeds) if (seed.liquid && seed.res === res && [...p.out].some(r => occupied.get(key(...adj(p.x, p.y, r))) === seed.t)) seed.mark = t;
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
      items: Object.fromEntries(Object.entries(items).map(([res, t]) => [res, { at: at(t), rate: raw[res], from: 'west' }])),
      product: at(product), excess: excess ? at(excess) : null,
      node: nodes.length ? at(nodes[0]) : null,
      liquids: Object.fromEntries(Object.entries(liquidPorts).map(([res, p]) => [res, {
        at: at(p.t), rate: p.rate, from: ['west', 'south', 'east', 'north'][p.t.rot]
      }])),
      byproducts: byproducts.map(p => ({ at: at(p.t), resources: p.res, liquid: !!p.liquid })),
      seeds: seeds.map(p => ({ at: at(p.mark ?? p.t), craftAt: at(p.t), res: p.res, amount: p.amount, liquid: p.liquid }))
    };
    for (const t of all) { t.x -= minX; t.y -= minY; }
    const width = Math.max(...all.map(t => t.x + hi(t) + 1)), height = Math.max(...all.map(t => t.y + hi(t) + 1));
    return { tiles: all, width, height, ports, phase, rows: lines.map(l => ({ block: l.s.block, out: l.s.out, n: l.n, inputs: needs(l.s) })) };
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
