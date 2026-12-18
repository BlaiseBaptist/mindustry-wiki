// Drill planner: lays floor drills over one ore patch of a sector map and wires
// them into a schematic. Works in the browser (window.DrillPlanner) and in node.
//
// Layout (in a canonical frame, then rotated/mirrored onto the map): drill bands
// pair up around a belt lane that runs east into a collector belt flowing south
// to one exit (or each lane exits east on its own). A drill dumps into any
// adjacent belt. With a liquid (required or boost), a router service lane runs
// along the other side of each band, fed by a router manifold on the west
// side. Powered drills sit beside node columns that rise to a node spine
// above the layout. Every drill is checked with the game's own dominant-ore
// rule (Drill.countOre), so it really mines the clicked item.
(function (root) {
  // BridgeCheck measured 11.06 items/s through a bridge-conveyor chain and TransportCheck 15 for
  // ducts and duct bridges. Belts fed from the side by drills carry less than straight belts
  // (5 and 11.25): DrillCheck measured about 4.2 for copper and 10.2 for titanium conveyors.
  const BELT_RATE = { 'bridge-conveyor': 11, conveyor: 4.2, 'titanium-conveyor': 10.2, 'duct-bridge': 15, duct: 15 };
  const BRIDGES = { 'bridge-conveyor': { range: 4, exit: 'conveyor' }, 'duct-bridge': { range: 4, exit: 'duct', directional: true } };
  // The first transport is the default: bridge chains hop walls and leave room beside them.
  const PLANET_BLOCKS = {
    serpulo: { belts: ['bridge-conveyor', 'conveyor', 'titanium-conveyor'], router: 'liquid-router', node: 'power-node' },
    erekir: { belts: ['duct-bridge', 'duct'], router: 'reinforced-liquid-router', node: 'beam-node' }
  };
  const DIRS = [[1, 0], [0, 1], [-1, 0], [0, -1]]; // Mindustry rotations: east, north, west, south
  // The 8 grid symmetries as [a, b, c, d]: canonical (u, v) = (a x + b y, c x + d y).
  const MATS = [[1, 0, 0, 1], [0, -1, 1, 0], [-1, 0, 0, -1], [0, 1, -1, 0], [-1, 0, 0, 1], [1, 0, 0, -1], [0, 1, 1, 0], [0, -1, -1, 0]];
  const PATCH_RADIUS = 22; // keeps a plan (patch + manifold, collector and spine) near the 64-tile selection limit

  // Drills that can mine an item on a planet (Drill.canMine: hardness ≤ tier, not blocked).
  function drillsFor(data, planet, item) {
    const it = data.items[item];
    if (!it) return [];
    return Object.entries(data.drills)
      .filter(([, d]) => (!planet || !d.planets.length || d.planets.includes(planet)) && it.hardness <= d.tier && !d.blocked.includes(item))
      .map(([key, d]) => ({ key, ...d }));
  }
  const drillTime = (d, item) => (d.drillTime + d.hardnessMul * item.hardness) / (d.multipliers[item.key] ?? 1);
  // Items per second from a drill covering `count` tiles of the item (Drill.updateTile).
  const drillRate = (d, item, count, boosted) => 60 * count / drillTime(d, item) * (boosted && d.boost ? d.boost.mult : 1);

  // The connected patch of `item` (4-neighbours, buildable tiles) around (sx, sy).
  // map: { w, h, drop(x, y) → item name or '', ok(x, y) → buildable }, world coordinates (y up).
  function findPatch(map, sx, sy, radius = PATCH_RADIUS) {
    const item = map.drop(sx, sy);
    if (!item || !map.ok(sx, sy)) return null;
    const cells = new Set(), key = (x, y) => y * map.w + x, q = [[sx, sy]];
    let x0 = sx, x1 = sx, y0 = sy, y1 = sy, clipped = false;
    cells.add(key(sx, sy));
    for (let i = 0; i < q.length; i++) {
      const [x, y] = q[i];
      for (const [dx, dy] of DIRS) {
        const nx = x + dx, ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= map.w || ny >= map.h || cells.has(key(nx, ny))) continue;
        if (map.drop(nx, ny) !== item || !map.ok(nx, ny)) continue;
        if (Math.abs(nx - sx) > radius || Math.abs(ny - sy) > radius) { clipped = true; continue; }
        cells.add(key(nx, ny)); q.push([nx, ny]);
        x0 = Math.min(x0, nx); x1 = Math.max(x1, nx); y0 = Math.min(y0, ny); y1 = Math.max(y1, ny);
      }
    }
    return { item, cells, x0, y0, x1, y1, clipped, size: cells.size };
  }

  // opts: { drill, boost, belt, merge (true, false or 'auto'), side ('auto' or 0-3, the world direction
  // the output leaves), minOre, planet }. 'auto' merges into one exit unless that belt would overflow.
  function plan(map, patch, opts, data) {
    if (opts.merge === true || opts.merge === false) return planOnce(map, patch, opts, data);
    const merged = planOnce(map, patch, { ...opts, merge: true }, data);
    if (merged.error || merged.rate <= merged.beltRate + 1e-9) return merged;
    const split = planOnce(map, patch, { ...opts, merge: false }, data);
    return split.error || split.delivered <= merged.delivered ? merged : split;
  }
  function planOnce(map, patch, opts, data) {
    const planet = opts.planet === 'erekir' ? 'erekir' : 'serpulo';
    const pb = PLANET_BLOCKS[planet];
    const d = data.drills[opts.drill];
    if (!d) throw new Error('unknown drill');
    const item = { key: patch.item, ...data.items[patch.item] };
    if (item.hardness > d.tier || d.blocked.includes(patch.item)) throw new Error(`${d.name} cannot mine ${item.name}`);
    const s = d.size, powered = d.power > 0;
    const boosted = !!opts.boost && !!d.boost && !d.liquid;
    const liquid = d.liquid ?? (boosted ? d.boost : null);
    const belt = pb.belts.includes(opts.belt) ? opts.belt : pb.belts[0];
    const bridge = BRIDGES[belt];
    // The exit belt after a bridge chain carries everything; pick one fast enough when the planet has it.
    let exitBelt = bridge?.exit;
    const minOre = Math.max(1, Math.min(s * s, opts.minOre ?? Math.ceil(s * s / 2)));
    const nodeBlock = data.blocks[pb.node];
    // Serpulo nodes reach drills two lattice steps away; Erekir beam nodes only power their neighbours.
    const erekirPower = pb.node === 'beam-node';
    const Q = erekirPower ? 2 * s + 1 : 4 * s + 1;
    const perSide = erekirPower ? 1 : 2;
    const reachNode = erekirPower ? (nodeBlock?.range ?? 10) : (nodeBlock?.laserRange ?? 6);
    const maxLinks = nodeBlock?.maxNodes ?? 10;

    // Window around the patch, with room for the manifold, collector and spine.
    const M = s + 3;
    const X0 = Math.max(0, patch.x0 - M), Y0 = Math.max(0, patch.y0 - M);
    const W = Math.min(map.w, patch.x1 + M + 1) - X0, H = Math.min(map.h, patch.y1 + M + 1) - Y0;
    const itemKeys = [], itemIndex = new Map();
    const idx = name => { if (!name) return -1; if (!itemIndex.has(name)) { itemIndex.set(name, itemKeys.length); itemKeys.push(name); } return itemIndex.get(name); };
    const target = idx(patch.item);
    const wDrop = new Int16Array(W * H), wOk = new Uint8Array(W * H), wPatch = new Uint8Array(W * H);
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const gx = X0 + x, gy = Y0 + y, i = y * W + x;
      wDrop[i] = idx(map.drop(gx, gy)); wOk[i] = map.ok(gx, gy) ? 1 : 0; wPatch[i] = patch.cells.has(gy * map.w + gx) ? 1 : 0;
    }
    // Drill.canMine per item index, and the countOre ordering: low priority last, then count, then id.
    const mineable = itemKeys.map(k => { const it = data.items[k]; return !!it && it.hardness <= d.tier && !d.blocked.includes(k); });
    const better = (a, ca, b, cb) => {
      const A = data.items[itemKeys[a]], B = data.items[itemKeys[b]];
      if (A.lowPriority !== B.lowPriority) return !A.lowPriority;
      if (ca !== cb) return ca > cb;
      return A.id > B.id;
    };

    let best = null;
    const sides = opts.side === 'auto' || opts.side == null ? null : +opts.side;
    for (const [mi, m] of MATS.entries()) {
      const [a, b, c, e] = m;
      // World direction of the exit: the collector runs canonical south, separate lanes run east (world = Mᵀ · canonical).
      const [ou, ov] = opts.merge === false ? [1, 0] : [0, -1];
      const outWorld = DIRS.findIndex(([dx, dy]) => dx === a * ou + c * ov && dy === b * ou + e * ov);
      if (sides != null && outWorld !== sides) continue;
      // canonical bounds of the window
      const us = [0, W - 1].flatMap(x => [0, H - 1].map(y => a * x + b * y)), vs = [0, W - 1].flatMap(x => [0, H - 1].map(y => c * x + e * y));
      const tu = -Math.min(...us), tv = -Math.min(...vs);
      const cw = Math.max(...us) + tu + 1, ch = Math.max(...vs) + tv + 1;
      const drop = new Int16Array(cw * ch), ok = new Uint8Array(cw * ch), inPatch = new Uint8Array(cw * ch);
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
        const u = a * x + b * y + tu, v = c * x + e * y + tv, i = v * cw + u, j = y * W + x;
        drop[i] = wDrop[j]; ok[i] = wOk[j]; inPatch[i] = wPatch[j];
      }
      const grid = { cw, ch, drop, ok, inPatch };
      const P = 2 * s + 1 + (liquid ? 1 : 0);
      for (let phase = 0; phase < P; phase++) for (let col = 0; col < (powered ? Q : 1); col++) {
        const lay = build(grid, phase, col);
        if (!lay) continue;
        const score = lay.rate - lay.blocks * 1e-4;
        if (!best || score > best.score + 1e-9) best = { score, lay, m, tu, tv, outWorld };
      }
    }
    if (!best) return { error: `No spot on this patch fits a ${d.name} with at least ${minOre} ${item.name} tile${minOre === 1 ? '' : 's'} under it${minOre > 1 ? '. Lower “Ore per drill” or pick a smaller drill' : ''}.` };
    return finish(best);

    // ---- one candidate layout in the canonical frame ----
    function build(g, phase, col) {
      const { cw, ch } = g;
      const okAt = (x, y) => x >= 0 && y >= 0 && x < cw && y < ch && g.ok[y * cw + x] === 1;
      // Dominant item and its count under a footprint, or null if it cannot be built.
      const footprint = (x, y) => {
        const counts = new Map();
        let touches = false;
        for (let yy = y; yy < y + s; yy++) for (let xx = x; xx < x + s; xx++) {
          if (!okAt(xx, yy)) return null;
          const i = yy * cw + xx, k = g.drop[i];
          if (g.inPatch[i]) touches = true;
          if (k >= 0 && mineable[k]) counts.set(k, (counts.get(k) ?? 0) + 1);
        }
        if (!touches) return null;
        let top = -1, tc = 0;
        for (const [k, n] of counts) if (top < 0 || better(k, n, top, tc)) { top = k; tc = n; }
        return top === target && tc >= minOre ? tc : null;
      };
      // Bands bottom to top: band A, lane, band B, [service lane]; service lanes also sit below each band A.
      const bands = [];
      const P = 2 * s + 1 + (liquid ? 1 : 0);
      for (let b = phase - P; b < ch; b += P) {
        bands.push({ y: b, lane: b + s, svc: liquid ? b - 1 : null });
        bands.push({ y: b + s + 1, lane: b + s, svc: liquid ? b + 2 * s + 1 : null });
      }
      // Candidate drills per band.
      let drills = [];
      for (const band of bands) {
        if (band.y + s <= 0 || band.y >= ch) continue;
        if (powered) {
          for (let xc = col - Q; xc < cw; xc += Q) for (let k = 0; k < (Q - 1) / s; k++) {
            const x = xc + 1 + k * s, n = footprint(x, band.y);
            if (n != null) drills.push({ x, y: band.y, band, count: n, node: k < perSide ? xc : xc + Q, adjacent: k === 0 || k === (Q - 1) / s - 1 });
          }
        } else {
          for (let x = 0; x + s <= cw;) {
            const n = footprint(x, band.y);
            if (n != null) { drills.push({ x, y: band.y, band, count: n }); x += s; } else x++;
          }
        }
      }
      // Prune until every remaining drill has a belt path, liquid (if required) and power.
      for (let iter = 0; iter < 40; iter++) {
        if (!drills.length) return null;
        const out = wire(drills);
        if (out.layout) return out.layout;
        drills = out.keep;
      }
      return null;

      function wire(drills) {
        const drop = new Set();
        const right = Math.max(...drills.map(t => t.x + s - 1), ...(powered ? drills.map(t => t.node) : []));
        const left = Math.min(...drills.map(t => t.x), ...(powered ? drills.map(t => t.node) : []));
        const usedBands = new Set(drills.map(t => t.band));
        const laneYs = [...new Set(drills.map(t => t.band.lane))];
        const svcYs = liquid ? [...new Set(drills.map(t => t.band.svc))] : [];
        // Power: one node cell per (column, band); columns chain up to a spine row above everything.
        const nodes = new Map(), links = [];
        let spineY = null;
        if (powered) {
          const rowsUsed = [...[...usedBands].flatMap(b => [b.y + s - 1]), ...laneYs, ...svcYs];
          spineY = Math.max(...rowsUsed) + 1;
          const nodeCell = (xc, band) => { for (let yy = band.y; yy < band.y + s; yy++) if (okAt(xc, yy)) return yy; return null; };
          const cols = new Map();
          for (const t of drills) {
            const yn = nodeCell(t.node, t.band);
            if (yn == null) { drop.add(t); continue; }
            if (!cols.has(t.node)) cols.set(t.node, new Map());
            cols.get(t.node).set(t.band.y, yn);
            t.nodeY = yn;
          }
          // Candidate node rows for each column: every used band, so Serpulo lasers can hop band to band.
          const allBands = [...new Set(bands.map(b => b))].filter(b => b.y + s > 0 && b.y < ch).sort((p, q) => q.y - p.y);
          const reach = (ax, ay, bx, by) => erekirPower ? (ax === bx || ay === by) && Math.abs(ax - bx) + Math.abs(ay - by) <= reachNode
            : Math.hypot(Math.max(0, Math.abs(ax - bx) - .5), Math.max(0, Math.abs(ay - by) - .5)) <= reachNode;
          const spine = [];
          for (const [xc, need] of [...cols].sort((p, q) => p[0] - q[0])) {
            if (!okAt(xc, spineY)) { for (const t of drills) if (t.node === xc) drop.add(t); continue; }
            const chain = [[xc, spineY]];
            const needed = [...need].sort((p, q) => q[0] - p[0]); // top band first
            const optional = allBands.filter(b => b.y < spineY).map(b => [b.y, nodeCell(xc, b)]).filter(([, yy]) => yy != null);
            let cur = spineY, broken = false;
            for (const [by, yy] of needed) {
              while (!broken && !reach(xc, cur, xc, yy)) {
                // hop to the lowest optional node still in reach above the target
                const hop = optional.filter(([, oy]) => oy < cur && oy > yy && reach(xc, cur, xc, oy)).sort((p, q) => p[1] - q[1])[0];
                if (!hop) broken = true; else { chain.push([xc, hop[1]]); cur = hop[1]; }
              }
              if (broken) { for (const t of drills) if (t.node === xc && t.band.y === by) drop.add(t); continue; }
              chain.push([xc, yy]); cur = yy;
            }
            for (const [x, y] of chain) nodes.set(`${x},${y}`, { x, y });
            for (let i = 1; i < chain.length; i++) links.push([chain[i - 1], chain[i]]);
            spine.push(xc);
          }
          // Spine: join the columns along the spine row, with relays where they are too far apart.
          for (let i = 1; i < spine.length; i++) {
            let cur = spine[i - 1];
            while (!reach(cur, spineY, spine[i], spineY)) {
              let hop = null;
              for (let x = spine[i] - 1; x > cur; x--) if (okAt(x, spineY) && reach(cur, spineY, x, spineY)) { hop = x; break; }
              if (hop == null) break;
              nodes.set(`${hop},${spineY}`, { x: hop, y: spineY }); links.push([[cur, spineY], [hop, spineY]]); cur = hop;
            }
            if (!reach(cur, spineY, spine[i], spineY)) { for (const t of drills) if (spine.indexOf(t.node) >= i) drop.add(t); break; }
            links.push([[cur, spineY], [spine[i], spineY]]);
          }
          // Serpulo: lasers to drills that do not touch their node.
          if (!erekirPower) for (const t of drills) if (!drop.has(t) && !t.adjacent) {
            const nx = t.node, ny = t.nodeY;
            const dx = Math.max(t.x - (nx + .5), 0, (nx + .5) - (t.x + s)), dy = Math.max(t.y - (ny + .5), 0, (ny + .5) - (t.y + s));
            if (Math.hypot(dx, dy) > reachNode) drop.add(t); else links.push([[nx, ny], t]);
          }
        }
        // Liquid: routers along each used service lane from the manifold (left - 1) to the last drill it serves.
        const routers = new Set(), manifoldX = left - 1;
        let svcLow = null, svcHigh = null, unboosted = new Set();
        if (liquid) {
          const lacks = t => { if (d.liquid) drop.add(t); else unboosted.add(t); };
          const ys = svcYs.slice().sort((p, q) => p - q);
          // The manifold climbs from the lowest service lane; a blocked tile cuts off every lane above it.
          let reachable = new Set();
          if (ys.length && okAt(manifoldX, ys[0])) {
            for (let y = ys[0]; y <= ys[ys.length - 1]; y++) { if (!okAt(manifoldX, y)) break; if (ys.includes(y)) reachable.add(y); }
          }
          for (const y of ys) {
            const served = drills.filter(t => t.band.svc === y);
            if (!reachable.has(y)) { served.forEach(lacks); continue; }
            const end = Math.max(...served.map(t => t.x + s - 1));
            let stop = end + 1;
            for (let x = manifoldX + 1; x <= end; x++) if (!okAt(x, y)) { stop = x; break; }
            for (const t of served) if (t.x >= stop) lacks(t);
            for (let x = manifoldX + 1; x < stop; x++) routers.add(`${x},${y}`);
            svcLow = svcLow == null ? y : Math.min(svcLow, y); svcHigh = svcHigh == null ? y : Math.max(svcHigh, y);
          }
          if (svcLow != null) for (let y = svcLow; y <= svcHigh; y++) routers.add(`${manifoldX},${y}`);
          if (d.liquid && drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        }
        if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        // Items: each lane runs east from its first drill into a collector that runs south to the exit.
        const bottom = Math.min(...drills.map(t => t.y), ...laneYs, ...(svcLow != null ? [svcLow] : []));
        const collectorX = right + 1, belts = [];
        const merge = opts.merge !== false;
        const laneEnd = merge ? collectorX - 1 : right;
        let exitY = bottom - 1;
        if (bridge) {
          const total = drills.reduce((t, x) => t + drillRate(d, item, x.count, boosted), 0);
          const perLane = Math.max(...laneYs.map(y => drills.filter(t => t.band.lane === y).reduce((t, x) => t + drillRate(d, item, x.count, boosted), 0)));
          exitBelt = (merge ? total : perLane) > BELT_RATE[bridge.exit] && pb.belts.includes('titanium-conveyor') ? 'titanium-conveyor' : bridge.exit;
          // Bridges every few tiles; every drill must touch one. Only the bridge tiles need to be buildable.
          const R = bridge.range;
          const lanesOk = [];
          // Only a linked bridge takes items from a drill (ItemBridge.checkAccept), so each lane
          // links into a bridge just past the last drill: the collector, or an end bridge with an exit belt.
          for (const y of laneYs) {
            const served = drills.filter(t => t.band.lane === y);
            const end = right + 1;
            if (!okAt(end, y)) { served.forEach(t => drop.add(t)); continue; }
            let p = end;
            const chain = [];
            for (;;) {
              const left = served.filter(t => t.x + s - 1 < p);
              if (!left.length) break;
              const need = Math.max(...left.map(t => t.x));
              const smallestOk = (lo, hi) => { for (let x = lo; x <= hi; x++) if (okAt(x, y)) return x; return null; };
              let q = smallestOk(Math.max(p - R, need), Math.min(p - 1, need + s - 1)) ?? smallestOk(p - R, p - 1);
              if (q == null) { left.forEach(t => drop.add(t)); break; }
              chain.push(q); p = q;
            }
            for (const t of served) if (!chain.some(x => x >= t.x && x < t.x + s)) drop.add(t);
            if (!chain.length) continue;
            chain.reverse(); // west to east
            for (let i = 0; i < chain.length; i++) belts.push({ block: belt, x: chain[i], y, dir: 0, to: [i + 1 < chain.length ? chain[i + 1] : end, y] });
            lanesOk.push(y);
          }
          if (merge && lanesOk.length) {
            // Collector bridges at every lane row and the bottom, no more than R apart, then one exit belt.
            const rows = [...new Set([...lanesOk, bottom])].sort((p, q) => q - p);
            const chain = [rows[0]];
            let cur = rows[0];
            for (const r of rows.slice(1)) {
              while (cur - r > R) {
                let q = null;
                for (let y = cur - R; y < cur; y++) if (okAt(collectorX, y)) { q = y; break; }
                if (q == null) break;
                chain.push(q); cur = q;
              }
              if (cur - r > R || !okAt(collectorX, r)) { for (const t of drills) if (t.band.lane >= cur) drop.add(t); break; }
              chain.push(r); cur = r;
            }
            for (let i = 0; i < chain.length; i++) belts.push({ block: belt, x: collectorX, y: chain[i], dir: 3, to: i + 1 < chain.length ? [collectorX, chain[i + 1]] : null });
            if (!okAt(collectorX, bottom - 1)) for (const t of drills) drop.add(t);
            belts.push({ block: exitBelt, x: collectorX, y: bottom - 1, dir: 3 });
            exitY = bottom - 2;
          } else if (!merge) for (const y of lanesOk) {
            if (!okAt(right + 2, y)) drills.filter(t => t.band.lane === y).forEach(t => drop.add(t));
            belts.push({ block: belt, x: right + 1, y, dir: 0, to: null }, { block: exitBelt, x: right + 2, y, dir: 0 });
          }
        } else {
          // Belts: a blocked tile cuts off everything west of it.
          for (const y of laneYs) {
            const served = drills.filter(t => t.band.lane === y);
            const start = Math.min(...served.map(t => t.x));
            let block = start - 1;
            for (let x = start; x <= laneEnd; x++) if (!okAt(x, y)) block = x;
            for (const t of served) if (t.x + s - 1 <= block) drop.add(t);
            for (let x = Math.max(start, block + 1); x <= laneEnd; x++) belts.push({ block: belt, x, y, dir: 0 });
          }
          if (merge) {
            const top = Math.max(...laneYs);
            let cut = null;
            for (let y = top; y >= bottom; y--) if (!okAt(collectorX, y)) { cut = y; break; }
            // Lanes at or above a blocked collector tile can't reach the exit.
            if (cut != null) { for (const t of drills) if (t.band.lane >= cut) drop.add(t); }
            else for (let y = top; y >= bottom; y--) belts.push({ block: belt, x: collectorX, y, dir: 3 });
          }
        }
        if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        // Erekir beams also stop at the first powered block, so check the network the game would build.
        if (powered && erekirPower && !beamsConnect(drills, nodes)) {
          // fall back: drop drills not connected (computed inside)
          return { keep: drills.filter(t => t.powered) };
        }
        if (powered && !erekirPower) {
          // Respect each node's link limit (links are counted on both ends).
          const count = new Map();
          const keyOf = p => Array.isArray(p) ? `${p[0]},${p[1]}` : null;
          for (const [p, q] of links) for (const k of [keyOf(p), keyOf(q)]) if (k) count.set(k, (count.get(k) ?? 0) + 1);
          for (const [k, n] of count) if (n > maxLinks) {
            const extra = links.filter(([p, q]) => keyOf(p) === k && !Array.isArray(q)).slice(0, n - maxLinks).map(([, q]) => q);
            extra.forEach(t => drop.add(t));
          }
          if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        }
        let rate = 0;
        for (const t of drills) { t.boosted = boosted && !unboosted.has(t); t.rate = drillRate(d, item, t.count, t.boosted); rate += t.rate; }
        const blocks = drills.length + belts.length + routers.size + nodes.size;
        return { layout: { drills, belts, routers: [...routers].map(k => k.split(',').map(Number)), nodes: [...nodes.values()], links, rate, blocks,
          collectorX, bottom, exitY, spineY, manifoldX: liquid && svcLow != null ? manifoldX : null, svcLow, right, laneYs } };
      }

      // Beam nodes reach 10 tiles each way to the first powered block. Marks t.powered.
      function beamsConnect(drills, nodes) {
        const at = new Map();
        for (const t of drills) for (let y = t.y; y < t.y + s; y++) for (let x = t.x; x < t.x + s; x++) at.set(`${x},${y}`, t);
        for (const n of nodes.values()) at.set(`${n.x},${n.y}`, n);
        const adj = new Map(), edge = (p, q) => { if (!adj.has(p)) adj.set(p, []); if (!adj.has(q)) adj.set(q, []); adj.get(p).push(q); adj.get(q).push(p); };
        for (const n of nodes.values()) for (const [dx, dy] of DIRS) for (let i = 1; i <= reachNode; i++) {
          const o = at.get(`${n.x + dx * i},${n.y + dy * i}`);
          if (o) { edge(n, o); break; }
        }
        const spine = [...nodes.values()].filter(n => n.y === Math.max(...[...nodes.values()].map(m => m.y))).sort((p, q) => p.x - q.x)[0];
        const seen = new Set([spine]), q = [spine];
        for (let i = 0; i < q.length; i++) for (const o of adj.get(q[i]) ?? []) if (!seen.has(o)) { seen.add(o); q.push(o); }
        for (const t of drills) t.powered = seen.has(t);
        return drills.every(t => t.powered);
      }
    }

    // ---- map the winning layout back onto the world and build schematic tiles ----
    function finish({ lay, m, tu, tv, outWorld }) {
      const [a, b, c, e] = m;
      const toWorld = (u, v) => { const uu = u - tu, vv = v - tv; return [a * uu + c * vv + X0, b * uu + e * vv + Y0]; };
      const dirWorld = r => { const [du, dv] = DIRS[r]; return DIRS.findIndex(([dx, dy]) => dx === a * du + c * dv && dy === b * du + e * dv); };
      const rect = (u, v, size) => {
        const [x1, y1] = toWorld(u, v), [x2, y2] = toWorld(u + size - 1, v + size - 1);
        return [Math.min(x1, x2), Math.min(y1, y2)];
      };
      const placed = [];
      const put = (block, u, v, size, rot = 0, extra = {}) => {
        const [lx, ly] = rect(u, v, size);
        const o = (size - 1) >> 1;
        const t = { block, x: lx + o, y: ly + o, size, rot, ...extra };
        placed.push(t);
        return t;
      };
      const byCanon = new Map();
      for (const t of lay.drills) byCanon.set(t, put(opts.drill, t.x, t.y, s, 0, { count: t.count, rate: t.rate, boosted: t.boosted }));
      const beltAt = new Map();
      for (const t of lay.belts) beltAt.set(`${t.x},${t.y}`, put(t.block, t.x, t.y, 1, dirWorld(t.dir), bridge && !bridge.directional && t.block === belt ? { config: null } : {}));
      // Bridge conveyors store their link as a relative point; duct bridges link by facing.
      if (bridge && !bridge.directional) for (const t of lay.belts) if (t.to) {
        const from = beltAt.get(`${t.x},${t.y}`), to = beltAt.get(`${t.to[0]},${t.to[1]}`);
        from.config = { point: [to.x - from.x, to.y - from.y] };
      }
      for (const [x, y] of lay.routers) put(pb.router, x, y, 1);
      const nodeAt = new Map();
      for (const n of lay.nodes) nodeAt.set(`${n.x},${n.y}`, put(pb.node, n.x, n.y, 1, 0, erekirPower ? {} : { config: { links: [] } }));
      // A node's config first clears its links, so a node-to-node link must be listed on both ends
      // or the node configured second would undo it.
      if (!erekirPower) for (const [p, q] of lay.links) {
        const from = nodeAt.get(`${p[0]},${p[1]}`), to = Array.isArray(q) ? nodeAt.get(`${q[0]},${q[1]}`) : byCanon.get(q);
        from.config.links.push([to.x - from.x, to.y - from.y]);
        if (Array.isArray(q)) to.config.links.push([from.x - to.x, from.y - to.y]);
      }
      // Ports, in canonical coordinates first.
      const ports = [];
      if (opts.merge !== false) ports.push({ kind: 'out', at: [lay.collectorX, lay.exitY], dir: 3 });
      else for (const y of lay.laneYs) ports.push({ kind: 'out', at: [lay.right + (bridge ? 3 : 1), y], dir: 0 });
      if (lay.manifoldX != null) ports.push({ kind: 'liquid', res: liquid.res, at: [lay.manifoldX, lay.svcLow - 1], dir: 1 });
      if (powered && lay.nodes.length) {
        const first = lay.nodes.filter(n => n.y === lay.spineY).sort((p, q) => p.x - q.x)[0];
        ports.push({ kind: 'power', at: [first.x - 1, first.y], dir: 0 });
      }
      // Normalize to schematic coordinates.
      let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
      for (const t of placed) {
        const o = (t.size - 1) >> 1;
        minX = Math.min(minX, t.x - o); minY = Math.min(minY, t.y - o); maxX = Math.max(maxX, t.x - o + t.size - 1); maxY = Math.max(maxY, t.y - o + t.size - 1);
      }
      const tiles = placed.map(t => ({ ...t, x: t.x - minX, y: t.y - minY }));
      const portsWorld = ports.map(p => { const [x, y] = toWorld(...p.at); return { ...p, x, y, sx: x - minX, sy: y - minY, dir: dirWorld(p.dir) }; });
      const drills = tiles.filter(t => t.block === opts.drill);
      const rate = drills.reduce((t, x) => t + x.rate, 0);
      const cost = {};
      for (const t of tiles) for (const [k, v] of Object.entries((t.block === opts.drill ? d : data.blocks[t.block])?.req ?? {})) cost[k] = (cost[k] ?? 0) + v;
      for (const t of tiles) if (t.config === null) delete t.config;
      const lanes = opts.merge === false ? lay.laneYs.length : 1;
      const laneRate = new Map();
      for (const t of lay.drills) laneRate.set(t.band.lane, (laneRate.get(t.band.lane) ?? 0) + t.rate);
      return {
        tiles, width: maxX - minX + 1, height: maxY - minY + 1, origin: [minX, minY], ports: portsWorld,
        drills: drills.length, rate, belt, beltRate: BELT_RATE[belt],
        maxLane: Math.max(...laneRate.values()), lanes, merged: opts.merge !== false,
        // What the belts can actually carry: each lane, then the collector, holds at most one belt's worth.
        delivered: (() => {
          const cap = BELT_RATE[belt], lanesOut = [...laneRate.values()].reduce((t, r) => t + Math.min(r, cap), 0);
          return opts.merge === false ? lanesOut : Math.min(lanesOut, cap);
        })(),
        power: d.power * drills.length,
        liquid: liquid ? { res: liquid.res, rate: liquid.rate * drills.filter(t => d.liquid || t.boosted).length } : null,
        unboosted: boosted ? drills.filter(t => !t.boosted).length : 0,
        cost, out: outWorld, item: patch.item
      };
    }
  }

  const api = { findPatch, plan, drillsFor, drillRate, BELT_RATE, BRIDGES, PLANET_BLOCKS, PATCH_RADIUS };
  if (typeof module !== 'undefined') module.exports = api; else root.DrillPlanner = api;
})(typeof window !== 'undefined' ? window : globalThis);
