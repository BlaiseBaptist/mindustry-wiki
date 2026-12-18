// Drill planner: lays floor drills over one ore patch of a sector map and wires
// them into a schematic. Works in the browser (window.DrillPlanner) and in node.
//
// Layout (in a canonical frame, then rotated/mirrored onto the map): drill bands
// pair up around a belt lane that runs east into a collector belt flowing south
// to one exit (or each lane exits east on its own). A drill dumps into any
// adjacent belt. With a liquid (required or boost), a router service lane runs
// along the other side of each band, fed by a router manifold on the west
// side. Powered drills sit beside node columns that rise to a node spine
// above the layout, or (Serpulo) pack densely and draw power from small and
// large nodes placed wherever they fit; the plan keeps whichever delivers more. Every drill is checked with the game's own dominant-ore
// rule (Drill.countOre), so it really mines the clicked item.
(function (root) {
  // BridgeCheck measured 11.06 items/s through a bridge-conveyor chain, 30 through a phase-conveyor
  // chain and TransportCheck 15 for ducts and duct bridges. Belts fed from the side by drills carry less than straight belts
  // (5 and 11.25): DrillCheck measured about 4.2 for copper and 10.2 for titanium conveyors.
  const BELT_RATE = { 'bridge-conveyor': 11, 'phase-conveyor': 30, conveyor: 4.2, 'titanium-conveyor': 10.2, 'duct-bridge': 15, duct: 15 };
  const BRIDGES = { 'bridge-conveyor': { range: 4 }, 'phase-conveyor': { range: 12, power: true }, 'duct-bridge': { range: 4, directional: true } };
  // Transport tiers, each adding blocks to the one before: plain belts, then bridge chains with a belt
  // to the exit, then titanium exit belts, then phase conveyors for lanes and collectors that carry
  // more than a bridge chain. Each chain uses the first bridge fast enough for it, and each exit the
  // first belt fast enough; when none is, the last bridge empties straight into the exit.
  const TIERS = {
    conveyor: { lane: 'conveyor' },
    'bridge-conveyor': { bridges: ['bridge-conveyor'], exits: ['conveyor'] },
    'titanium-conveyor': { bridges: ['bridge-conveyor'], exits: ['conveyor', 'titanium-conveyor'] },
    'phase-conveyor': { bridges: ['bridge-conveyor', 'phase-conveyor'], exits: ['conveyor', 'titanium-conveyor'] },
    duct: { lane: 'duct' },
    'duct-bridge': { bridges: ['duct-bridge'], exits: ['duct'] }
  };
  // Bridge chains are the default: they hop walls and leave room beside them.
  const PLANET_BLOCKS = {
    serpulo: { belts: ['conveyor', 'bridge-conveyor', 'titanium-conveyor', 'phase-conveyor'], belt: 'bridge-conveyor', router: 'liquid-router', node: 'power-node' },
    erekir: { belts: ['duct', 'duct-bridge'], belt: 'duct-bridge', router: 'reinforced-liquid-router', node: 'beam-node' }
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

  // Patches of the same ore this close (in tiles, either axis) are planned as one: a bridge hops the gap.
  const PATCH_JOIN = 4;
  // The patch of `item` (buildable tiles) around (sx, sy), joining nearby patches of the same ore.
  // map: { w, h, drop(x, y) → item name or '', ok(x, y) → buildable }, world coordinates (y up).
  function findPatch(map, sx, sy, radius = PATCH_RADIUS, join = PATCH_JOIN) {
    const item = map.drop(sx, sy);
    if (!item || !map.ok(sx, sy)) return null;
    const cells = new Set(), key = (x, y) => y * map.w + x, q = [[sx, sy]];
    let x0 = sx, x1 = sx, y0 = sy, y1 = sy, clipped = false;
    cells.add(key(sx, sy));
    for (let i = 0; i < q.length; i++) {
      const [x, y] = q[i];
      for (let dy = -join; dy <= join; dy++) for (let dx = -join; dx <= join; dx++) {
        const nx = x + dx, ny = y + dy;
        if ((!dx && !dy) || nx < 0 || ny < 0 || nx >= map.w || ny >= map.h || cells.has(key(nx, ny))) continue;
        if (map.drop(nx, ny) !== item || !map.ok(nx, ny)) continue;
        if (Math.abs(nx - sx) > radius || Math.abs(ny - sy) > radius) { clipped = true; continue; }
        cells.add(key(nx, ny)); q.push([nx, ny]);
        x0 = Math.min(x0, nx); x1 = Math.max(x1, nx); y0 = Math.min(y0, ny); y1 = Math.max(y1, ny);
      }
    }
    return { item, cells, x0, y0, x1, y1, clipped, size: cells.size, sx, sy, radius, join };
  }

  // opts: { drill, boost, belt, merge (true, false or 'auto'), side ('auto' or 0-3, the world direction
  // the output leaves), minOre, planet, target (items/s; 0 or missing for as much as the patch gives) }.
  // 'auto' merges into one exit unless that belt would overflow.
  // With a target, the plan covers only as much of the patch around the clicked tile as it needs:
  // the smallest radius whose plan delivers the target (handy on huge sand or scrap fields).
  function plan(map, patch, opts, data) {
    const target = +opts.target || 0;
    const full = planMax(map, patch, opts, data);
    if (!(target > 0) || patch.sx == null || full.error) return full;
    if (full.delivered < target - 1e-9) return { ...full, target, short: true };
    let lo = -1, hi = patch.radius, best = full;
    while (hi - lo > 1) {
      const mid = (lo + hi) >> 1, p = planMax(map, findPatch(map, patch.sx, patch.sy, mid, patch.join), opts, data);
      if (!p.error && p.delivered >= target - 1e-9) { hi = mid; best = p; } else lo = mid;
    }
    return { ...best, target, short: false };
  }
  function planMax(map, patch, opts, data) {
    // The phase tier includes everything the titanium tier has, so it never delivers less: phase
    // power can cost a drill, and then the bridge-only plan wins (ties too: it needs no power).
    if (opts.belt === 'phase-conveyor') {
      const phase = planExits(map, patch, opts, data), lower = planExits(map, patch, { ...opts, belt: 'titanium-conveyor' }, data);
      return phase.error || (!lower.error && lower.delivered >= phase.delivered - 1e-9) ? { ...lower, belt: opts.belt } : phase;
    }
    return planExits(map, patch, opts, data);
  }
  function planExits(map, patch, opts, data) {
    if (opts.merge === true || opts.merge === false) return planOnce(map, patch, opts, data);
    const merged = planOnce(map, patch, { ...opts, merge: true }, data);
    // Check the untrimmed rate: trimming can hide a full collector. Also try split exits for a missed target.
    if (!merged.error && merged.potential <= merged.beltRate + 1e-9 && !(+opts.target > merged.delivered + 1e-9)) return merged;
    const split = planOnce(map, patch, { ...opts, merge: false }, data);
    if (merged.error) return split.error ? merged : split;
    return split.error || split.delivered <= merged.delivered ? merged : split;
  }
  function planOnce(map, patch, opts, data) {
    const planet = opts.planet === 'erekir' ? 'erekir' : 'serpulo';
    const pb = PLANET_BLOCKS[planet];
    const d = data.drills[opts.drill];
    if (!d) throw new Error('unknown drill');
    const item = { key: patch.item, ...data.items[patch.item] };
    if (item.hardness > d.tier || d.blocked.includes(patch.item)) throw new Error(`${d.name} cannot mine ${item.name}`);
    const s = d.size;
    const boosted = !!opts.boost && !!d.boost && !d.liquid;
    const liquid = d.liquid ?? (boosted ? d.boost : null);
    const belt = pb.belts.includes(opts.belt) ? opts.belt : pb.belt;
    const tier = TIERS[belt], bridged = !!tier.bridges;
    const pickBridge = rate => tier.bridges.find(b => BELT_RATE[b] >= rate - 1e-9) ?? tier.bridges[tier.bridges.length - 1];
    const pickExit = (rate, block) => tier.exits.find(b => BELT_RATE[b] >= rate - 1e-9) ?? (BRIDGES[block].directional ? tier.exits[tier.exits.length - 1] : null);
    // Powered drills and phase conveyors both need power; only powered drills get lasers.
    const drillPowered = d.power > 0, powered = drillPowered || !!tier.bridges?.some(b => BRIDGES[b].power);
    const minOre = Math.max(1, Math.min(s * s, opts.minOre ?? Math.ceil(s * s / 2)));
    const nodeBlock = data.blocks[pb.node];
    // Serpulo nodes reach drills two lattice steps away; Erekir beam nodes only power their neighbours.
    const erekirPower = pb.node === 'beam-node';
    const Q = erekirPower ? 2 * s + 1 : 4 * s + 1;
    const perSide = erekirPower ? 1 : 2;
    const reachNode = erekirPower ? (nodeBlock?.range ?? 10) : (nodeBlock?.laserRange ?? 6);
    const maxLinks = nodeBlock?.maxNodes ?? 10;
    // Serpulo node types for free-standing power (no node columns): large nodes reach 15 tiles.
    const large = erekirPower ? null : data.blocks['power-node-large'];
    const nodeTypes = erekirPower ? [] : [{ block: pb.node, size: 1, range: reachNode, max: maxLinks },
      ...(large ? [{ block: 'power-node-large', size: 2, range: large.laserRange ?? 15, max: large.maxNodes ?? 15 }] : [])];
    const smallNode = (x, y) => ({ x, y, ...nodeTypes[0] });
    // Relay spots around a 1×1 block for each node type, nearest first, so the first one that fits wins.
    const relayOffsets = nodeTypes.map(T => {
      const R = Math.ceil(T.range) + T.size, out = [];
      for (let dy = -R; dy <= R; dy++) for (let dx = -R; dx <= R; dx++) {
        const g = Math.hypot(Math.max(0, Math.abs(dx + T.size / 2 - .5) - .5), Math.max(0, Math.abs(dy + T.size / 2 - .5) - .5));
        if (g < T.range - 1e-6) out.push([dx, dy, g]);
      }
      return out.sort((p, q) => p[2] - q[2]);
    });
    // Laser reach from a node's centre to a block's footprint (PowerNode.overlaps, a strict test, so a block exactly
    // at the range is out); a link is valid if either end reaches.
    const gapTo = (n, r) => Math.hypot(Math.max(0, Math.abs(n.x + n.size / 2 - r.x - r.size / 2) - r.size / 2), Math.max(0, Math.abs(n.y + n.size / 2 - r.y - r.size / 2) - r.size / 2));
    const lasers = (n, r) => gapTo(n, r) < n.range - 1e-6;
    const nodeLink = (p, q) => lasers(p, q) || lasers(q, p);
    const touching = (p, q) => ((p.x + p.size === q.x || q.x + q.size === p.x) && p.y < q.y + q.size && q.y < p.y + p.size)
      || ((p.y + p.size === q.y || q.y + q.size === p.y) && p.x < q.x + q.size && q.x < p.x + p.size);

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
      // Column -1 packs drills densely and powers them from nodes placed wherever they fit (Serpulo only).
      const cols = powered ? [...Array(Q).keys(), ...(nodeTypes.length ? [-1] : [])] : [0];
      // Liquid comes from a router lane beside every band, or (Serpulo) from routers threaded through
      // whatever space the drills leave, which fits more drills on cramped patches.
      for (const tree of liquid ? [false, ...(erekirPower ? [] : [true])] : [false]) {
        const P = 2 * s + 1 + (liquid && !tree ? 1 : 0);
        // Threaded routers compete with node columns for the same gaps, so they only go with dense packing.
        for (let phase = 0; phase < P; phase++) for (const col of tree && powered ? cols.filter(c => c < 0) : cols) {
        const lay = build(grid, phase, col, tree);
        if (!lay) continue;
        const score = delivered(lay, laneSums(lay.drills)) - lay.blocks * 1e-4;
        if (!best || score > best.score + 1e-9) best = { score, lay, m, tu, tv, outWorld };
        }
      }
    }
    if (!best) return { error: `No spot on this patch fits a ${d.name} with at least ${minOre} ${item.name} tile${minOre === 1 ? '' : 's'} under it${minOre > 1 ? '. Lower “Ore per drill” or pick a smaller drill' : ''}.` };
    const potential = best.lay.rate;
    best.lay = trim(best.lay, +opts.target > 0 ? +opts.target : Infinity);
    return { ...finish(best), potential };

    function laneSums(drills) {
      const lanes = new Map();
      for (const t of drills) lanes.set(t.band.lane, (lanes.get(t.band.lane) ?? 0) + t.rate);
      return lanes;
    }

    // Drop the least productive drills while preserving delivery, or just the target if it's reachable.
    function trim(lay, target) {
      const keep = new Set();
      for (let round = 0; round < 12; round++) {
        const out = lanes => delivered(lay, lanes);
        const lanes = laneSums(lay.drills), goal = Math.min(target, out(lanes)) - 1e-9;
        const removed = [];
        for (const t of lay.drills.slice().sort((p, q) => p.rate - q.rate || p.x - q.x)) {
          if (keep.has(t)) continue;
          lanes.set(t.band.lane, lanes.get(t.band.lane) - t.rate);
          if (removed.length < lay.drills.length - 1 && out(lanes) >= goal) removed.push(t); else lanes.set(t.band.lane, lanes.get(t.band.lane) + t.rate);
        }
        if (!removed.length) return lay;
        // Rewiring can cut off more (a bridge chain reroutes), so back off to fewer removals until one holds.
        let next = null;
        for (let n = removed.length; n >= 1 && !next; n = n === 1 ? 0 : Math.ceil(n / 2)) {
          const cut = new Set(removed.slice(0, n));
          // Rewire copies: a rejected trial must not change the kept layout's drills (rate, boost, node).
          const trial = lay.again(lay.drills.filter(t => !cut.has(t)).map(t => ({ ...t })));
          if (trial && delivered(trial, laneSums(trial.drills)) >= goal) next = trial;
        }
        // If even the first removal breaks a route, keep that drill and try the others.
        if (!next) { keep.add(removed[0]); continue; }
        keep.clear();
        next.again = lay.again; lay = next;
      }
      return lay;
    }
    // What gets out: each lane carries at most its belt or bridge, and a merged plan at most its collector.
    function delivered(lay, lanes) {
      let o = 0;
      for (const [y, r] of lanes) o += Math.min(r, lay.laneCap.get(y) ?? BELT_RATE[belt]);
      return lay.outCap == null ? o : Math.min(o, lay.outCap);
    }

    // ---- one candidate layout in the canonical frame ----
    function build(g, phase, col, tree = false) {
      const lanesOfLiquid = !!liquid && !tree;
      const { cw, ch } = g;
      const gridMode = powered && col >= 0;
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
      const P = 2 * s + 1 + (lanesOfLiquid ? 1 : 0);
      for (let b = phase - P; b < ch; b += P) {
        bands.push({ y: b, lane: b + s, svc: lanesOfLiquid ? b - 1 : null });
        bands.push({ y: b + s + 1, lane: b + s, svc: lanesOfLiquid ? b + 2 * s + 1 : null });
      }
      // Candidate drills per band. Dense bands take the spots with the most ore under them in total
      // (fewest drills on ties), so raising "Ore per drill" can only take spots away, never free better
      // ones; spots that wiring rejected are left out when the bands are packed again.
      const vals = new Map();
      const pack = (forbid = new Set()) => {
        const out = [];
        for (const band of bands) {
          if (band.y + s <= 0 || band.y >= ch) continue;
          if (gridMode) {
            for (let xc = col - Q; xc < cw; xc += Q) for (let k = 0; k < (Q - 1) / s; k++) {
              const x = xc + 1 + k * s, n = footprint(x, band.y);
              if (n != null) out.push({ x, y: band.y, band, count: n, node: k < perSide ? xc : xc + Q, adjacent: k === 0 || k === (Q - 1) / s - 1 });
            }
            continue;
          }
          if (!vals.has(band)) vals.set(band, Array.from({ length: Math.max(0, cw - s + 1) }, (_, x) => footprint(x, band.y)));
          const val = vals.get(band), best = [[0, 0]], from = [false]; // best[i]: [ore, -drills] using tiles < i
          for (let i = 1; i <= cw; i++) {
            best[i] = best[i - 1]; from[i] = false;
            const x = i - s, v = x >= 0 && !forbid.has(`${x},${band.y}`) ? val[x] : null;
            if (v != null) {
              const c = [best[x][0] + v, best[x][1] - 1];
              if (c[0] > best[i][0] || (c[0] === best[i][0] && c[1] > best[i][1])) { best[i] = c; from[i] = true; }
            }
          }
          for (let i = cw; i > 0;) if (from[i]) { out.push({ x: i - s, y: band.y, band, count: val[i - s] }); i -= s; } else i--;
        }
        return out;
      };
      // Prune until every remaining drill has a belt path, liquid (if required) and power.
      const settle = (drills, repacks = 0) => {
        const forbid = new Set();
        for (let iter = 0; iter < 40; iter++) {
          if (!drills.length) return null;
          const out = wire(drills);
          if (out.layout) return out.layout;
          if (repacks-- > 0) {
            // Pack again without the rejected spots, so a nearby spot with a little less ore can take over.
            const kept = new Set(out.keep);
            for (const t of drills) if (!kept.has(t)) forbid.add(`${t.x},${t.y}`);
            drills = pack(forbid);
          } else drills = out.keep;
        }
        return null;
      };
      const lay = settle(pack(), gridMode ? 0 : 3);
      if (lay) lay.again = drills => settle(drills); // rewire a subset of the drills (trimming), without repacking
      return lay;

      function wire(drills) {
        const drop = new Set();
        const right = Math.max(...drills.map(t => t.x + s - 1), ...(gridMode ? drills.map(t => t.node) : []));
        const left = Math.min(...drills.map(t => t.x), ...(gridMode ? drills.map(t => t.node) : []));
        const usedBands = new Set(drills.map(t => t.band));
        const laneYs = [...new Set(drills.map(t => t.band.lane))];
        const svcYs = lanesOfLiquid ? [...new Set(drills.map(t => t.band.svc))] : [];
        // Power: one node cell per (column, band); columns chain up to a spine row above everything.
        const nodes = new Map(), links = [];
        let spineY = null, powerPort = null;
        const reach = (ax, ay, bx, by) => erekirPower ? (ax === bx || ay === by) && Math.abs(ax - bx) + Math.abs(ay - by) <= reachNode
          : Math.hypot(Math.max(0, Math.abs(ax - bx) - .5), Math.max(0, Math.abs(ay - by) - .5)) <= reachNode;
        if (gridMode) {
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
            for (const [x, y] of chain) nodes.set(`${x},${y}`, smallNode(x, y));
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
              nodes.set(`${hop},${spineY}`, smallNode(hop, spineY)); links.push([[cur, spineY], [hop, spineY]]); cur = hop;
            }
            if (!reach(cur, spineY, spine[i], spineY)) { for (const t of drills) if (spine.indexOf(t.node) >= i) drop.add(t); break; }
            links.push([[cur, spineY], [spine[i], spineY]]);
          }
          // The power inlet: west of the spine, else above or east of it, on buildable ground.
          if (spine.length) {
            const row = [...nodes.values()].filter(n => n.y === spineY).sort((p, q) => p.x - q.x);
            const spots = [[row[0].x - 1, spineY], ...row.map(n => [n.x, spineY + 1]), [row[row.length - 1].x + 1, spineY]];
            powerPort = spots.find(([x, y]) => okAt(x, y) && !nodes.has(`${x},${y}`)) ?? null;
            if (!powerPort) for (const t of drills) drop.add(t);
          }
          // Serpulo: lasers to drills that do not touch their node.
          if (!erekirPower && drillPowered) for (const t of drills) if (!drop.has(t) && !t.adjacent) {
            const nx = t.node, ny = t.nodeY;
            const dx = Math.max(t.x - (nx + .5), 0, (nx + .5) - (t.x + s)), dy = Math.max(t.y - (ny + .5), 0, (ny + .5) - (t.y + s));
            if (Math.hypot(dx, dy) > reachNode) drop.add(t); else links.push([[nx, ny], t]);
          }
        }
        // Liquid: routers along each used service lane from the manifold (left - 1) to the last drill it serves.
        const routers = new Set(), manifoldX = left - 1;
        let svcLow = null, svcHigh = null, unboosted = new Set();
        const lacks = t => { if (d.liquid) drop.add(t); else unboosted.add(t); };
        let liquidPort = null;
        if (lanesOfLiquid) {
          const ys = svcYs.slice().sort((p, q) => p - q);
          // The manifold climbs from the lowest service lane; a blocked tile cuts off every lane above it.
          let reachable = new Set();
          if (ys.length && okAt(manifoldX, ys[0])) {
            for (let y = ys[0]; y <= ys[ys.length - 1]; y++) { if (!okAt(manifoldX, y)) break; if (ys.includes(y)) reachable.add(y); }
          }
          for (const y of ys) {
            const served = drills.filter(t => t.band.svc === y);
            if (!reachable.has(y)) continue;
            const end = Math.max(...served.map(t => t.x + s - 1));
            let stop = end + 1;
            for (let x = manifoldX + 1; x <= end; x++) if (!okAt(x, y)) { stop = x; break; }
            for (let x = manifoldX + 1; x < stop; x++) routers.add(`${x},${y}`);
            svcLow = svcLow == null ? y : Math.min(svcLow, y); svcHigh = svcHigh == null ? y : Math.max(svcHigh, y);
          }
          if (svcLow != null) for (let y = svcLow; y <= svcHigh; y++) routers.add(`${manifoldX},${y}`);
          // A drill gets liquid from any router it touches: its own lane, or the manifold beside it.
          for (const t of drills) {
            let fed = false;
            for (let i = 0; i < s && !fed; i++) fed = routers.has(`${t.x + i},${t.y - 1}`) || routers.has(`${t.x + i},${t.y + s}`) || routers.has(`${t.x - 1},${t.y + i}`) || routers.has(`${t.x + s},${t.y + i}`);
            if (!fed) lacks(t);
          }
          if (d.liquid && drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        }
        if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        // Items: each lane runs east from its first drill into a collector that runs south to the exit.
        const bottom = Math.min(...drills.map(t => t.y), ...laneYs, ...(svcLow != null ? [svcLow] : []));
        const collectorX = right + 1, belts = [];
        const merge = opts.merge !== false;
        const laneEnd = merge ? collectorX - 1 : right;
        let exitY = bottom - 1;
        // Exits (canonical), and what each lane and the collector can carry.
        const exits = [], laneCap = new Map();
        let outCap = merge ? BELT_RATE[belt] : null;
        if (bridged) {
          const laneRate = new Map();
          for (const t of drills) laneRate.set(t.band.lane, (laneRate.get(t.band.lane) ?? 0) + drillRate(d, item, t.count, boosted && !unboosted.has(t)));
          const laneBlock = new Map(laneYs.map(y => [y, pickBridge(laneRate.get(y))]));
          const collector = pickBridge(laneYs.reduce((t, y) => t + Math.min(laneRate.get(y), BELT_RATE[laneBlock.get(y)]), 0));
          // A lane with a slower bridge than the collector can't link into it, so it ends in a bridge
          // just west of the collector that empties into it. Without room there, or on the collector's last
          // row (an unlinked bridge only takes items from bridges linked into it), it uses the collector's bridge.
          if (merge) for (const y of laneYs) if (laneBlock.get(y) !== collector && (!okAt(right, y) || y === bottom)) laneBlock.set(y, collector);
          // Bridges every few tiles; every drill must touch one. Only the bridge tiles need to be buildable.
          const lanesOk = [];
          // Only a linked bridge takes items from a drill (ItemBridge.checkAccept), so each lane
          // links into a bridge just past the last drill: the collector, or an end bridge with an exit.
          for (const y of laneYs) {
            const served = drills.filter(t => t.band.lane === y), block = laneBlock.get(y), R = BRIDGES[block].range;
            laneCap.set(y, BELT_RATE[block]);
            const end = right + 1, into = merge && block !== collector ? right : end;
            if (!okAt(end, y) || !okAt(into, y)) { served.forEach(t => drop.add(t)); continue; }
            let p = into;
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
            for (let i = 0; i < chain.length; i++) belts.push({ block, x: chain[i], y, dir: 0, to: [i + 1 < chain.length ? chain[i + 1] : into, y] });
            if (into !== end) belts.push({ block, x: into, y, dir: 0, to: null });
            lanesOk.push(y);
          }
          if (merge && lanesOk.length) {
            // Collector bridges at every lane row and the bottom, no more than R apart, then the exit.
            const R = BRIDGES[collector].range;
            outCap = BELT_RATE[collector];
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
            for (let i = 0; i < chain.length; i++) belts.push({ block: collector, x: collectorX, y: chain[i], dir: 3, to: i + 1 < chain.length ? [collectorX, chain[i + 1]] : null });
            if (!okAt(collectorX, bottom - 1)) for (const t of drills) drop.add(t);
            // An exit belt moves the exit one tile further, so only use one when that tile is buildable.
            const exitBelt = okAt(collectorX, bottom - 2) ? pickExit(lanesOk.reduce((t, y) => t + Math.min(laneRate.get(y), laneCap.get(y)), 0), collector) : null;
            if (exitBelt) { belts.push({ block: exitBelt, x: collectorX, y: bottom - 1, dir: 3 }); exitY = bottom - 2; }
            exits.push([collectorX, exitY, 3]);
          } else if (!merge) for (const y of lanesOk) {
            const block = laneBlock.get(y), exitBelt = okAt(right + 3, y) ? pickExit(Math.min(laneRate.get(y), laneCap.get(y)), block) : null;
            if (!okAt(right + 2, y)) drills.filter(t => t.band.lane === y).forEach(t => drop.add(t));
            belts.push({ block, x: right + 1, y, dir: 0, to: null });
            if (exitBelt) belts.push({ block: exitBelt, x: right + 2, y, dir: 0 });
            exits.push([right + (exitBelt ? 3 : 2), y, 0]);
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
            if (!merge) { if (!okAt(right + 1, y)) served.forEach(t => drop.add(t)); exits.push([right + 1, y, 0]); }
          }
          if (merge) {
            const top = Math.max(...laneYs);
            let cut = null;
            for (let y = top; y >= bottom; y--) if (!okAt(collectorX, y)) { cut = y; break; }
            // Lanes at or above a blocked collector tile can't reach the exit.
            if (cut != null) { for (const t of drills) if (t.band.lane >= cut) drop.add(t); }
            else for (let y = top; y >= bottom; y--) belts.push({ block: belt, x: collectorX, y, dir: 3 });
            if (!okAt(collectorX, exitY)) for (const t of drills) drop.add(t);
            exits.push([collectorX, exitY, 3]);
          }
        }
        if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        if (liquid && tree) {
          routerTree();
          if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        }
        if (gridMode && belts.some(b => BRIDGES[b.block]?.power)) {
          powerBridges();
          if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        }
        if (powered && !gridMode) {
          freePower();
          if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        }
        // Erekir beams also stop at the first powered block, so check the network the game would build.
        if (gridMode && erekirPower && !beamsConnect(drills, nodes)) {
          // fall back: drop drills not connected (computed inside)
          return { keep: drills.filter(t => t.powered) };
        }
        if (gridMode && !erekirPower) {
          // Respect each node's link limit (links are counted on both ends).
          const count = new Map();
          const keyOf = p => Array.isArray(p) ? `${p[0]},${p[1]}` : null;
          for (const [p, q] of links) for (const k of [keyOf(p), keyOf(q)]) if (k) count.set(k, (count.get(k) ?? 0) + 1);
          for (const [k, n] of count) {
            const max = nodes.get(k)?.max ?? maxLinks;
            if (n <= max) continue;
            const extra = links.filter(([p, q]) => keyOf(p) === k && drills.includes(q)).slice(0, n - max);
            extra.forEach(([, t]) => drop.add(t));
          }
          if (drop.size) return { keep: drills.filter(t => !drop.has(t)) };
        }
        let rate = 0;
        for (const t of drills) { t.boosted = boosted && !unboosted.has(t); t.rate = drillRate(d, item, t.count, t.boosted); rate += t.rate; }
        const blocks = drills.length + belts.length + routers.size + nodes.size;
        return { layout: { drills, belts, routers: [...routers].map(k => k.split(',').map(Number)), nodes: [...nodes.values()], links, rate, blocks,
          exits, laneCap, outCap, collectorX, bottom, exitY, spineY, powerPort, liquidPort, manifoldX: liquid && svcLow != null ? manifoldX : null, svcLow, right, laneYs } };

        // Liquid through the gaps: from an inlet just outside the plan (so a conduit can reach it), a
        // shortest path of routers to the nearest drill without liquid, then from the routers placed so
        // far to the next, until every drill touches one. Drills no path reaches run unboosted (or go,
        // when they need the liquid).
        function routerTree() {
          // Flat arrays over the canonical grid: this runs for every candidate layout.
          const N = cw * ch, at = (x, y) => x >= 0 && y >= 0 && x < cw && y < ch ? y * cw + x : -1;
          const used = new Uint8Array(N), router = new Uint8Array(N);
          const mark = (x, y) => { const i = at(x, y); if (i >= 0) used[i] = 1; };
          for (const t of drills) for (let yy = t.y; yy < t.y + s; yy++) for (let xx = t.x; xx < t.x + s; xx++) mark(xx, yy);
          for (const b of belts) mark(b.x, b.y);
          for (const n of nodes.values()) for (let yy = n.y; yy < n.y + (n.size ?? 1); yy++) for (let xx = n.x; xx < n.x + (n.size ?? 1); xx++) mark(xx, yy);
          for (const [x, y] of exits) mark(x, y);
          if (powerPort) mark(...powerPort);
          let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
          for (let i = 0; i < N; i++) if (used[i]) { const x = i % cw, y = (i - x) / cw; x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y); }
          const free = i => { const x = i % cw, y = (i - x) / cw; return x >= x0 - 2 && x <= x1 + 2 && y >= y0 - 2 && y <= y1 + 2 && g.ok[i] === 1 && !used[i] && !router[i]; };
          const feeds = new Map(); // tile index beside a drill → drills it would feed
          for (const t of drills) for (let j = 0; j < s; j++) for (const [x, y] of [[t.x + j, t.y - 1], [t.x + j, t.y + s], [t.x - 1, t.y + j], [t.x + s, t.y + j]]) {
            const i = at(x, y); if (i < 0) continue;
            if (!feeds.has(i)) feeds.set(i, []); feeds.get(i).push(t);
          }
          const fed = new Set(), placed = [];
          const lay = i => { router[i] = 1; placed.push(i); for (const t of feeds.get(i) ?? []) fed.add(t); };
          const hungry = i => (feeds.get(i) ?? []).some(t => !fed.has(t));
          const prev = new Int32Array(N);
          // BFS from `starts` over free tiles to the nearest tile beside a drill without liquid; returns the
          // new tiles in order (an inlet start is not a router, so it can't feed a drill itself).
          const reach = starts => {
            prev.fill(-2);
            const q = [];
            for (const i of starts) { prev[i] = -1; q.push(i); }
            for (let h = 0; h < q.length; h++) {
              const i = q[h];
              if (prev[i] !== -1 && hungry(i)) { const path = []; for (let c = i; c !== -1; c = prev[c]) path.push(c); return path.reverse(); }
              const x = i % cw;
              for (const n of [x + 1 < cw ? i + 1 : -1, x > 0 ? i - 1 : -1, i + cw < N ? i + cw : -1, i - cw]) {
                if (n < 0 || prev[n] !== -2 || !free(n)) continue;
                prev[n] = i; q.push(n);
              }
            }
            return null;
          };
          // Open ground a conduit can come in over: buildable tiles joined to the edge of the window.
          const open = new Uint8Array(N), q = [];
          for (let x = 0; x < cw; x++) q.push(x, (ch - 1) * cw + x);
          for (let y = 1; y < ch - 1; y++) q.push(y * cw, y * cw + cw - 1);
          for (let h = 0; h < q.length; h++) {
            const i = q[h];
            if (open[i] || g.ok[i] !== 1 || used[i]) continue;
            open[i] = 1;
            const x = i % cw;
            if (x + 1 < cw) q.push(i + 1); if (x > 0) q.push(i - 1); if (i + cw < N) q.push(i + cw); if (i - cw >= 0) q.push(i - cw);
          }
          // The inlet: a tile of open ground two outside the plan's bounds, joined by routers to the nearest drill.
          const ring = [];
          const edge = (x, y) => { const i = at(x, y); if (i >= 0 && free(i) && open[i]) ring.push(i); };
          for (let x = x0 - 2; x <= x1 + 2; x++) { edge(x, y0 - 2); edge(x, y1 + 2); }
          for (let y = y0 - 1; y <= y1 + 1; y++) { edge(x0 - 2, y); edge(x1 + 2, y); }
          const first = ring.length ? reach(ring) : null;
          if (first) {
            const port = first[0];
            liquidPort = [port % cw, (port - port % cw) / cw];
            used[port] = 1;
            for (const i of first.slice(1)) lay(i);
            while (fed.size < drills.length) {
              const path = reach(placed);
              if (!path) break;
              for (const i of path.slice(1)) lay(i);
            }
          }
          for (const t of drills) if (!fed.has(t)) lacks(t);
          // Boost that reaches nothing isn't worth the routers.
          if (!fed.size) liquidPort = null;
          else for (const i of placed) routers.add(`${i % cw},${(i - i % cw) / cw}`);
        }

        // Free-standing power for densely packed drills: greedily place the node (small or large) that powers
        // the most unpowered consumers (touching ones for free, the rest by laser), join the nodes into one
        // network, with relays where needed, and put the inlet beside it. Unpowered consumers lose their drills.
        function freePower() {
          const k = (x, y) => `${x},${y}`, used = new Set();
          const mark = r => { for (let yy = r.y; yy < r.y + r.size; yy++) for (let xx = r.x; xx < r.x + r.size; xx++) used.add(k(xx, yy)); };
          for (const t of drills) mark({ x: t.x, y: t.y, size: s });
          for (const b of belts) used.add(k(b.x, b.y));
          for (const r of routers) used.add(r);
          for (const [x, y] of exits) used.add(k(x, y));
          if (liquid && svcLow != null) used.add(k(manifoldX, svcLow - 1));
          const cons = [];
          if (drillPowered) for (const t of drills) cons.push({ x: t.x, y: t.y, size: s, obj: t });
          for (const b of belts) if (BRIDGES[b.block]?.power) cons.push({ x: b.x, y: b.y, size: 1, obj: b, bridge: true });
          const lose = c => { if (!c.bridge) drop.add(c.obj); else for (const t of drills) if (c.obj.dir === 3 ? t.band.lane >= c.obj.y : t.band.lane === c.obj.y && t.x <= c.obj.x) drop.add(t); };
          let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
          for (const key of used) { const [x, y] = key.split(',').map(Number); x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y); }
          const fits = (x, y, size) => { for (let yy = y; yy < y + size; yy++) for (let xx = x; xx < x + size; xx++) if (used.has(k(xx, yy)) || !okAt(xx, yy)) return false; return true; };
          // Candidate sites near the layout, and what each one can power.
          const sites = [];
          for (const T of nodeTypes) for (let y = y0 - 1 - T.size; y <= y1 + 2; y++) for (let x = x0 - 1 - T.size; x <= x1 + 2; x++) {
            if (!fits(x, y, T.size)) continue;
            const site = { x, y, ...T, touch: [], reach: [] }, cx = x + T.size / 2, cy = y + T.size / 2, lim = T.range - 1e-6;
            for (let i = 0; i < cons.length; i++) {
              const c = cons[i], h = c.size / 2, gx = Math.abs(cx - c.x - h) - h, gy = Math.abs(cy - c.y - h) - h;
              if (gx > lim || gy > lim) continue;
              if (touching(site, c)) site.touch.push(i); else if (Math.hypot(Math.max(0, gx), Math.max(0, gy)) < lim) site.reach.push(i);
            }
            if (site.touch.length || site.reach.length) sites.push(site);
          }
          const fed = new Uint8Array(cons.length), count = new Map(), chosen = [], laserFrom = new Map(); // consumer index → node
          const slots = n => n.max - (count.get(n) ?? 0);
          const link = (p, q) => { links.push([[p.x, p.y], q.obj ?? [q.x, q.y]]); count.set(p, (count.get(p) ?? 0) + 1); if (!q.obj) count.set(q, (count.get(q) ?? 0) + 1); };
          const gain = st => { let g = 0, r = 0; for (const i of st.touch) if (!fed[i]) g++; for (const i of st.reach) if (!fed[i]) r++; return g + Math.min(r, st.max - 2); };
          // Lazy greedy: gains only shrink, so a site whose fresh gain still beats every stale bound wins.
          const heap = sites.map(st => ({ st, g: gain(st) })).filter(h => h.g > 0).sort((p, q) => q.g - p.g || p.st.size - q.st.size);
          let left = cons.length;
          while (left && heap.length) {
            let bestI = -1, bestG = 0;
            for (let i = 0; i < heap.length && heap[i].g > bestG; i++) {
              const h = heap[i];
              h.g = fits(h.st.x, h.st.y, h.st.size) ? gain(h.st) : 0;
              if (h.g > bestG || (h.g === bestG && bestI >= 0 && h.st.size < heap[bestI].st.size)) { bestG = h.g; bestI = i; }
            }
            if (bestI < 0 || !bestG) break;
            const st = heap.splice(bestI, 1)[0].st;
            heap.sort((p, q) => q.g - p.g || p.st.size - q.st.size);
            mark(st); chosen.push(st);
            for (const i of st.touch) if (!fed[i]) { fed[i] = 1; left--; }
            const far = st.reach.filter(i => !fed[i]).sort((p, q) => gapTo(st, cons[p]) - gapTo(st, cons[q])).slice(0, st.max - 2);
            for (const i of far) { fed[i] = 1; left--; link(st, cons[i]); laserFrom.set(i, st); }
          }
          if (left) { cons.forEach((c, i) => { if (!fed[i]) lose(c); }); return; }
          // One network: nodes join through lasers, touching each other, or touching the same consumer.
          const parent = chosen.map((_, i) => i), find = i => parent[i] === i ? i : (parent[i] = find(parent[i]));
          const unite = (i, j) => { parent[find(i)] = find(j); };
          const owner = new Map(); // consumer → a node powering it
          chosen.forEach((n, i) => cons.forEach((c, j) => {
            if (touching(n, c) || laserFrom.get(j) === n) { if (owner.has(j)) unite(i, owner.get(j)); else owner.set(j, i); }
          }));
          for (let i = 0; i < chosen.length; i++) for (let j = i + 1; j < chosen.length; j++) if (touching(chosen[i], chosen[j])) unite(i, j);
          const pairs = [];
          for (let i = 0; i < chosen.length; i++) for (let j = i + 1; j < chosen.length; j++) if (nodeLink(chosen[i], chosen[j])) pairs.push([gapTo(chosen[i], chosen[j]), i, j]);
          pairs.sort((p, q) => p[0] - q[0]);
          for (const [, i, j] of pairs) if (find(i) !== find(j) && slots(chosen[i]) > 0 && slots(chosen[j]) > 0) { link(chosen[i], chosen[j]); unite(i, j); }
          // Relays between what is still apart: the largest group is the network.
          for (;;) {
            const groups = new Map();
            chosen.forEach((n, i) => { const r = find(i); if (!groups.has(r)) groups.set(r, []); groups.get(r).push(i); });
            if (groups.size <= 1) break;
            const sorted = [...groups.values()].sort((p, q) => q.length - p.length), main = sorted[0];
            let done = false;
            for (const grp of sorted.slice(1)) {
              for (const T of nodeTypes) {
                for (let y = y0 - 1 - T.size; y <= y1 + 2 && !done; y++) for (let x = x0 - 1 - T.size; x <= x1 + 2 && !done; x++) {
                  const site = { x, y, ...T };
                  if (!fits(x, y, T.size)) continue;
                  const a = main.find(i => slots(chosen[i]) > 0 && nodeLink(chosen[i], site)), b = grp.find(i => slots(chosen[i]) > 0 && nodeLink(chosen[i], site));
                  if (a == null || b == null) continue;
                  mark(site); chosen.push(site); parent.push(chosen.length - 1);
                  link(chosen[a], site); link(chosen[b], site); unite(a, chosen.length - 1); unite(b, chosen.length - 1);
                  done = true;
                }
                if (done) break;
              }
              if (done) break;
              // Cut off: its consumers lose power.
              const cut = new Set(grp);
              for (const [j, i] of owner) if (cut.has(i)) lose(cons[j]);
              return;
            }
          }
          // Inlet: a free tile beside the network, preferably outside the layout.
          let best = null;
          for (const n of chosen) for (let i = 0; i < n.size; i++) for (const [x, y] of [[n.x + i, n.y - 1], [n.x + i, n.y + n.size], [n.x - 1, n.y + i], [n.x + n.size, n.y + i]]) {
            if (!fits(x, y, 1)) continue;
            const out = (x < x0 || x > x1 || y < y0 || y > y1 ? 0 : 1) * 1000 + Math.min(x - x0, x1 - x, y - y0, y1 - y);
            if (!best || out < best.out) best = { x, y, out };
          }
          if (!best) { cons.forEach(lose); return; }
          powerPort = [best.x, best.y];
          for (const n of chosen) { const { touch, reach, ...node } = n; nodes.set(k(n.x, n.y), node); }
        }

        // Lasers from the nearest node with a free link to every phase conveyor, through a relay node
        // when none reaches. A bridge left without power stops every drill upstream of it.
        function powerBridges() {
          const used = new Set(), k = (x, y) => `${x},${y}`;
          for (const t of drills) for (let yy = t.y; yy < t.y + s; yy++) for (let xx = t.x; xx < t.x + s; xx++) used.add(k(xx, yy));
          for (const b of belts) used.add(k(b.x, b.y));
          for (const r of routers) used.add(r);
          for (const n of nodes.keys()) used.add(n);
          // Keep the exits and the inlets clear; relays stay off the spine row.
          for (const [x, y] of exits) used.add(k(x, y));
          if (powerPort) used.add(k(...powerPort));
          if (liquid && svcLow != null) used.add(k(manifoldX, svcLow - 1));
          const count = new Map(), keyOf = p => Array.isArray(p) ? k(p[0], p[1]) : null;
          const link = (p, q) => { links.push([p, q]); for (const e of [keyOf(p), keyOf(q)]) if (e) count.set(e, (count.get(e) ?? 0) + 1); };
          for (const [p, q] of links) for (const e of [keyOf(p), keyOf(q)]) if (e) count.set(e, (count.get(e) ?? 0) + 1);
          const free = n => (count.get(k(n.x, n.y)) ?? 0) < n.max;
          const fits = (x, y, size) => { for (let yy = y; yy < y + size; yy++) for (let xx = x; xx < x + size; xx++) if (yy === spineY || used.has(k(xx, yy)) || !okAt(xx, yy)) return false; return true; };
          for (const b of belts) if (BRIDGES[b.block]?.power) {
            const r = { x: b.x, y: b.y, size: 1 };
            const pool = [...nodes.values()];
            let near = null, nearGap = Infinity;
            for (const n of pool) { const g = gapTo(n, r); if (g < n.range - 1e-6 && g < nearGap && free(n)) { near = n; nearGap = g; } }
            if (near) { link([near.x, near.y], b); continue; }
            // A small relay if one fits, else a large node, which reaches much further.
            let relay = null;
            for (const [ti, T] of nodeTypes.entries()) {
              for (const [dx, dy] of relayOffsets[ti]) {
                const x = b.x + dx, y = b.y + dy;
                if (!fits(x, y, T.size)) continue;
                const site = { x, y, ...T }, from = pool.find(n => free(n) && nodeLink(n, site));
                if (from) { relay = { ...site, from }; break; }
              }
              if (relay) break;
            }
            if (relay) {
              const { from, ...n } = relay;
              nodes.set(k(n.x, n.y), n);
              for (let yy = n.y; yy < n.y + n.size; yy++) for (let xx = n.x; xx < n.x + n.size; xx++) used.add(k(xx, yy));
              link([from.x, from.y], [n.x, n.y]); link([n.x, n.y], b);
              continue;
            }
            // The collector carries every lane at or above it; a lane bridge carries the drills west of it.
            for (const t of drills) if (b.dir === 3 ? t.band.lane >= b.y : t.band.lane === b.y && t.x <= b.x) drop.add(t);
          }
        }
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
      for (const t of lay.belts) {
        const tile = put(t.block, t.x, t.y, 1, dirWorld(t.dir), BRIDGES[t.block] && !BRIDGES[t.block].directional ? { config: null } : {});
        beltAt.set(`${t.x},${t.y}`, tile); byCanon.set(t, tile); // phase conveyors take node lasers
      }
      // Bridge conveyors store their link as a relative point; duct bridges link by facing.
      for (const t of lay.belts) if (t.to && !BRIDGES[t.block].directional) {
        const from = beltAt.get(`${t.x},${t.y}`), to = beltAt.get(`${t.to[0]},${t.to[1]}`);
        from.config = { point: [to.x - from.x, to.y - from.y] };
      }
      for (const [x, y] of lay.routers) put(pb.router, x, y, 1);
      const nodeAt = new Map();
      for (const n of lay.nodes) nodeAt.set(`${n.x},${n.y}`, put(n.block ?? pb.node, n.x, n.y, n.size ?? 1, 0, erekirPower ? {} : { config: { links: [] } }));
      // A node's config first clears its links, so a node-to-node link must be listed on both ends
      // or the node configured second would undo it.
      if (!erekirPower) for (const [p, q] of lay.links) {
        const from = nodeAt.get(`${p[0]},${p[1]}`), to = Array.isArray(q) ? nodeAt.get(`${q[0]},${q[1]}`) : byCanon.get(q);
        from.config.links.push([to.x - from.x, to.y - from.y]);
        if (Array.isArray(q)) to.config.links.push([from.x - to.x, from.y - to.y]);
      }
      // Ports, in canonical coordinates first.
      const ports = [];
      for (const [x, y, dir] of lay.exits) ports.push({ kind: 'out', at: [x, y], dir });
      if (lay.manifoldX != null) ports.push({ kind: 'liquid', res: liquid.res, at: [lay.manifoldX, lay.svcLow - 1], dir: 1 });
      else if (lay.liquidPort) ports.push({ kind: 'liquid', res: liquid.res, at: lay.liquidPort, dir: 1 });
      if (lay.powerPort) ports.push({ kind: 'power', at: lay.powerPort, dir: 0 });
      else if (powered && lay.nodes.length) {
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
      const laneRate = laneSums(lay.drills);
      return {
        tiles, width: maxX - minX + 1, height: maxY - minY + 1, origin: [minX, minY], ports: portsWorld,
        drills: drills.length, rate, belt,
        // The most one lane carries, and the most the plan's exit carries when merged.
        laneRate: Math.max(...[...laneRate.keys()].map(y => lay.laneCap.get(y) ?? BELT_RATE[belt])),
        beltRate: lay.outCap ?? Math.max(...[...laneRate.keys()].map(y => lay.laneCap.get(y) ?? BELT_RATE[belt])),
        maxLane: Math.max(...laneRate.values()), lanes, merged: opts.merge !== false,
        delivered: delivered(lay, laneRate),
        power: d.power * drills.length + tiles.reduce((t, x) => t + (BRIDGES[x.block]?.power ? data.blocks[x.block]?.power ?? 0 : 0), 0),
        liquid: liquid ? { res: liquid.res, rate: liquid.rate * drills.filter(t => d.liquid || t.boosted).length } : null,
        unboosted: boosted ? drills.filter(t => !t.boosted).length : 0,
        cost, out: outWorld, item: patch.item
      };
    }
  }

  const api = { findPatch, plan, drillsFor, drillRate, BELT_RATE, BRIDGES, TIERS, PLANET_BLOCKS, PATCH_RADIUS, PATCH_JOIN };
  if (typeof module !== 'undefined') module.exports = api; else root.DrillPlanner = api;
})(typeof window !== 'undefined' ? window : globalThis);
