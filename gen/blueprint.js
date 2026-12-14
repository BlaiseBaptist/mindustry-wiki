// Builds a working Mindustry factory schematic for a production chain.
//
// Single-item inlets join an internal item bus before their first consumer (or
// at the start of simpler layouts). Underflow gates or ducts feed crafters; collections join at
// the turn or feed back at the inlet. Product filters separate pure OUT ports;
// unused bus items and unwanted byproducts have other exits. Each liquid has
// its own directed pipe network. Units travel down face-to-face payload lanes.
// With noExcess, no item shares a belt: each one gets its own bridge lane, so
// a surplus backs up its own inlet and no EXCESS exit is needed.
//
// Works in the browser (window.Blueprint) and in node (module.exports) for testing.
(function (root) {
  // BridgeCheck measured 11.06 items/s through a saturated bridge-conveyor chain.
  const BUS_MAX = 11;
  // TransportCheck measured 15 items/s for ducts, armored ducts, duct bridges,
  // duct routers and underflow ducts.
  const DUCT_MAX = 15;
  const SCHEM_MAX = 64; // Vars.maxSchematicSize (tile selection)
  const SCHEM_IMPORT_MAX = 128; // Schematics.read, for verified banked imports only
  // BridgeCheck measured 2,400 units/s through a pulse conduit, 3,000 through a
  // reinforced conduit and 6,000 through bridge conduits. Machine intake and
  // branching set the practical limit, so keep the budgets Sim has verified:
  // a 400 units/s shared circuit (production and merges) and 600-675 units/s
  // on one external inlet feeding a manifold.
  const PIPE_MAX = 400;
  const PIPE_MAX_EXTERNAL = 600;
  const keys = Object.keys;
  const sum = xs => xs.reduce((a, b) => a + b, 0);
  const needs = s => [...keys(s.inputs), ...keys(s.liquidInputs)];
  const rate = (s, k) => s.inputs[k] ?? s.liquidInputs[k];
  const output = (s, k) => s.itemOutputs[k] ?? s.liquidOutputs[k];
  // Payloads move at 0.7 world units/tick across half a block (4 units/tile).
  const payloadTicks = s => Math.ceil(4 * s.size / .7);
  // Separate external pipes a machine needs for one liquid. Unit factories
  // draw their full rate while building, even when the lane is paced.
  const externalPipes = (s, k) => Math.max(1, Math.ceil((Math.max(s.liquidFeed?.[k] ?? 0,
    s.unit ? s.liquidInputs[k] ?? 0 : 0) - 1e-9) / PIPE_MAX_EXTERNAL));
  // Reconstructors also pull the previous tier's payload in before building.
  // Allow a tick for the handoff.
  const unitCapacity = s => 60 / (60 / s.unitRate + payloadTicks(s) * (s.unitInput ? 2 : 1) + 1);
  const unitUtilizationFloor = lane => lane.chain.length >= 4 ? .5 : 1;

  function plan(stages, targets, primary, credits = new Set()) {
    const byKey = new Map(stages.map(s => [s.key, s]));
    const source = new Map([...primary].map(([k, id]) => [k, byKey.get(id)]));
    const unitLanes = [];
    for (const res of keys(targets)) {
      let s = source.get(res);
      if (!s) return { why: `${res} has no in-factory producer` };
      if (!s.unit) continue;
      const chain = [], seen = new Set();
      while (s?.unit && !seen.has(s)) {
        seen.add(s); chain.unshift(s);
        if (!s.unitInput) break;
        s = source.get(s.unitInput);
      }
      if (!chain[0]?.unitConfig) return { why: `no in-factory unit factory feeds the ${res} upgrade lane` };
      unitLanes.push({ res, chain });
    }
    // Prefer upstream lanes with an ingredient used only by that lane. Feed
    // still checks whether its supply can actually pace the lane.
    const laneNeeds = unitLanes.map(l => new Set(l.chain.flatMap(needs)));
    const laneScore = new Map(unitLanes.map((l, i) => [l, [...laneNeeds[i]]
      .filter(k => !Object.hasOwn(targets, k) && !laneNeeds.some((ks, j) => i !== j && ks.has(k))).length]));
    unitLanes.sort((a, b) => laneScore.get(b) - laneScore.get(a));
    // A single ordinary terminal still gets the short, dedicated collection.
    // Several products (or a product used inside) can share the bus to the tail.
    const itemTargets = keys(targets).filter(k => source.get(k).itemOutputs[k]);
    const single = keys(targets).length === 1 ? keys(targets)[0] : null;
    const direct = single && !stages.some(s => rate(s, single) != null) ? single : null;
    const terminal = direct ? source.get(direct) : null;
    const tail = itemTargets.filter(k => k !== direct);
    stages = stages.filter(s => !s.unit);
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
    const score = s => needs(s).filter(k => !source.has(k) &&
      !stages.some(t => t !== s && rate(t, k) != null) && !laneNeeds.some(ks => ks.has(k))).length;
    const roots = stages.filter(s => s !== terminal);
    // Let independent inputs pace unrelated consumers before they compete
    // for a shared raw item (e.g. lead paces metaglass before silicon uses sand).
    if (keys(targets).length > 1) roots.sort((a, b) => score(b) - score(a));
    roots.forEach(visit);
    if (terminal && !terminal.unit) visit(terminal);
    const deps = s => needs(s).map(k => source.get(k)).filter(Boolean);
    const dependsOn = (s, goal, visited = new Set()) => {
      if (s === goal) return true;
      if (visited.has(s)) return false;
      visited.add(s);
      return deps(s).some(p => dependsOn(p, goal, visited));
    };
    const used = new Set([...keys(targets), ...order.flatMap(needs), ...laneNeeds.flatMap(ks => [...ks])]);
    const back = new Set();
    const lines = order.map((s, i) => {
      const serve = [...used].filter(k => source.get(k) === s);
      const cyclic = needs(s).filter(k => source.has(k) && dependsOn(source.get(k), s));
      const seed = cyclic.filter(k => order.indexOf(source.get(k)) >= i);
      for (const k of keys(s.inputs)) for (const p of producers(k)) if (order.indexOf(p) >= i) back.add(p);
      return { ...s, serve, cyclic, seed, direct: s === terminal && s.itemOutputs[direct] ? direct : null, out: serve[0] ?? s.out };
    });
    if (back.size > 1) return { why: 'the item loop needs more than one return line' };
    for (let i = 0; i < order.length; i++) {
      const s = lines[i], items = keys(s.itemOutputs);
      s.returnItems = back.has(order[i]);
      const ins = keys(s.inputs);
      s.guard = ins.length > 0 && (items.length > 1 && ins.length > 1 || items.some(k => ins.includes(k)));
      const carried = items.filter(k => used.has(k) && producers(k).includes(order[i]));
      s.discardItems = items.length > 0 && !carried.length;
      // Single useful item: strip other outputs at the collection. With several useful items,
      // let the crafters pick what they need off the bus and clear the rest at EXCESS.
      s.sortOutput = items.length > 1 ? s.direct ?? (carried.length === 1 && !s.returnItems ? carried[0] : null) : null;
    }
    // An open outlet can drain a consumer's pipe. On single-output recipes,
    // give exports their own producer row and let the internal circuit back up.
    for (const k of keys(targets)) if (source.get(k).liquidOutputs[k] &&
        [...order, ...unitLanes.flatMap(l => l.chain)].some(s => s.liquidInputs[k])) {
      const s = lines[order.indexOf(source.get(k))];
      const extras = keys(s.liquidOutputs).filter(res => res !== k);
      const separate = !extras.length || [k, ...extras].every(res => s.liquidDirs[res] != null) &&
        extras.every(res => ![...order, ...unitLanes.flatMap(l => l.chain)].some(c => c.liquidInputs[res]) &&
          (!(res in targets) || source.get(res) === source.get(k)));
      if (!separate || keys(s.itemOutputs).length || s.cyclic.length ||
          credits.has(k) && order.some(c => c !== source.get(k) && c.liquidOutputs[k])) {
        return { why: `requested liquid ${k} needs separate circuits for its consumers and its outlet` };
      }
      const exportOutputs = extras.filter(res => res in targets);
      const count = Math.max(...[k, ...exportOutputs].map(res => targets[res] / s.liquidOutputs[res]));
      s.count = Math.max(0, s.count - count);
      s.internalLiquid = k;
      s.serve = s.serve.filter(res => !exportOutputs.includes(res));
      lines.push({ ...s, key: `${s.key}:export-${k}`, count, internalLiquid: null, exportLiquid: k, exportOutputs, serve: [] });
    }
    return { lines, source, credits, targets, tail, unitLanes };
  }

  // Size whole buildings from the target upstream. An earlier consumer of a shared
  // item can eat at full speed, so budget that much unless a backed-up liquid pipe
  // throttles it. For a sole consumer, use its running rate rather than letting
  // rounding increase the required feed each time we go around a loop.
  // `extra` adds per-copy demand for outputs the factory uses itself (overdrive fuel).
  function feed({ lines, source, credits, targets, tail, unitLanes }, copies, { erekir = false, extra = {}, generators = 1 } = {}) {
    const want = k => (targets[k] ?? 0) / copies + (extra[k] ?? 0);
    const whole = c => Math.max(1, Math.ceil(c - 1e-9));
    const st = lines.map(s => {
      const run = s.generation ? generators : s.count / copies;
      return { ...s, run, n: whole(run) };
    });
    const lanes = unitLanes.map(({ res, chain }) => ({
      res, target: targets[res] / copies,
      max: Math.min(...chain.map(s => s.unitRate)),
      // One direct payload path per product per copy. The calculator increases
      // copies if any tier would require a second machine.
      chain: chain.map(s => ({ ...s, run: targets[res] / copies / s.unitRate, n: 1 }))
    }));
    const unitFits = lanes.every(l => l.chain.every(s => l.target <= unitCapacity(s) + 1e-9));
    st.push(...lanes.flatMap(l => l.chain));
    const users = k => st.filter(s => rate(s, k) != null);
    const paced = new Set();
    for (const s of st) {
      if (s.unit) continue;
      if (needs(s).some(k => {
        if (source.has(k)) return false;
        const u = users(k);
        // An exclusive raw supply (item or liquid) caps this stage's draw on
        // other inputs. Keep the existing pacing rule for multi-product stages.
        return u.length === 1 || keys(targets).length > 1 && u.at(-1) === s && u.slice(0, -1).every(c => paced.has(c));
      })) paced.add(s);
    }
    const laneFor = new Map(lanes.flatMap(l => l.chain.map(s => [s, l])));
    // Erekir refabricators draw liquid as soon as a payload is inside, even
    // while moving it to the center and before upgrade progress begins.
    const intakeScale = (s, k) => erekir && s.unitInput && s.liquidInputs[k] ? 1 + payloadTicks(s) * s.unitRate / 60 : 1;
    const pacedLanes = new Set(lanes.filter(l => l.chain.flatMap(needs).some(k => {
      if (Object.hasOwn(targets, k) || !users(k).every(s => laneFor.get(s) === l)) return false;
      if (!source.has(k)) return true;
      const p = st.find(s => s.key === source.get(k).key);
      return paced.has(p) && !p.random && !credits.has(k) && p.serve.length === 1 &&
        !st.some(s => s !== p && output(s, k)) &&
        output(p, k) * p.run <= sum(users(k).map(s => rate(s, k) * s.run * intakeScale(s, k))) + 1e-9;
    })));
    const unitShare = (s, k, last) => {
      const l = laneFor.get(s);
      if (pacedLanes.has(l)) return l.target;
      const shared = erekir && users(k).some(s => laneFor.has(s) && laneFor.get(s) !== l);
      if (!shared && l === laneFor.get(last) && !Object.hasOwn(targets, k)) return l.target;
      // A shared duct can spill items past a full tier instead of holding them
      // for its next batch. Budget for each unpaced tier's own recipe rate,
      // not just the lane's slowest tier or the last lane's target share.
      if (shared && s.inputs[k]) return s.unitRate;
      // Payloads eventually back up within a lane. Use the nominal bottleneck
      // as a safe upper bound, not its derated sizing rate.
      return l.max;
    };
    const liquidConsumers = c => c.exportLiquid ? [] : keys(c.liquidOutputs).flatMap(users);
    const backedUp = c => c.internalLiquid && liquidConsumers(c)
      .every(s => paced.has(s) || pacedLanes.has(laneFor.get(s)));
    const share = (c, k, last) => {
      if (c.unit) return rate(c, k) * unitShare(c, k, last) / c.unitRate * intakeScale(c, k);
      const liquidUsers = liquidConsumers(c);
      const linked = Object.hasOwn(c.inputs, k) && liquidUsers.length && liquidUsers.every(s => Object.hasOwn(s.inputs, k));
      // A loop's liquid draw can be metered by one of this crafter's raw item feeds.
      const metered = c.liquidInputs[k] && c.cyclic?.includes(k) &&
        keys(c.inputs).some(i => !source.has(i) && users(i).at(-1) === c);
      // A pipe-linked producer runs as fast as its consumers' whole buildings can drink.
      const drunk = () => Math.max(...keys(c.liquidOutputs).map(l =>
        sum([...new Set(users(l))].map(u => rate(u, l) * u.n)) / c.liquidOutputs[l]));
      const hasPriority = Object.hasOwn(c.inputs, k) && Object.hasOwn(targets, k);
      return rate(c, k) * (backedUp(c) || paced.has(c) || c === last && !hasPriority || metered ?
        c.run : linked ? Math.min(c.n, Math.max(c.run, drunk())) : c.n);
    };
    const demand = k => { const u = users(k); return sum(u.map(c => share(c, k, u.at(-1)))); };
    // Credit the tree's planned co-production when it lands upstream of every
    // consumer. Do not rely on a co-producer downstream for the balance.
    const supplemental = (p, k) => {
      if (!credits.has(k)) return 0;
      const firstUser = st.findIndex(s => rate(s, k) != null);
      return sum(st.slice(0, firstUser < 0 ? st.length : firstUser)
        .filter(s => s !== p).map(s => (output(s, k) ?? 0) * s.count / copies));
    };
    // Iteration also handles dependencies whose pipe (or return bridge) goes backwards.
    // A non-productive loop must not turn into an arbitrarily huge blueprint.
    let stable = false;
    for (let pass = 0; pass < 128 && !stable; pass++) {
      stable = true;
      for (const p of [...st].reverse()) {
        if (p.unit) continue;
        const run = Math.max(p.run, ...p.serve.map(k => (demand(k) +
          (p.internalLiquid === k ? 0 : want(k)) - supplemental(p, k)) / output(p, k)));
        if (run - p.run > 1e-9) stable = false;
        p.run = run;
        p.n = whole(run);
      }
    }
    if (!stable) return { why: 'the material balance of the recipe loop cannot sustain the requested output' };

    const raw = {};
    for (const s of st) s.itemFeed = {};
    for (const k of new Set(st.flatMap(s => keys(s.inputs)))) if (!source.has(k)) {
      const u = users(k);
      raw[k] = sum(u.map(s => {
        const r = share(s, k, u.at(-1));
        s.itemFeed[k] = r / s.n;
        return r;
      }));
    }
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
    if (!tail.length && !st.some(s => keys(s.inputs).length)) load = 0;
    const belt = Math.max(returnLoad, ...st.map(s => keys(s.liquidOutputs).length || s.sortOutput || s.returnItems || s.discardItems || s.guard ? itemTotal(s) * s.n :
      Math.min(itemOut(s), itemTotal(s) * (erekir ? s.n : Math.ceil(s.n / 2)))));
    const liquidKeys = new Set(st.flatMap(s => [...keys(s.liquidInputs), ...keys(s.liquidOutputs)]));
    const liquidOutputRates = Object.fromEntries([...liquidKeys].map(k => [k,
      Math.max(...[false, true].map(exported => sum(st.filter(s => (s.exportLiquid === k) === exported)
        .map(s => (s.liquidOutputs[k] ?? 0) * s.n))))]));
    const liquidRates = Object.fromEntries([...liquidKeys].map(k => [k, Math.max(demand(k),
      ...st.filter(s => s.unit).map(s => s.liquidInputs[k] ?? 0),
      liquidOutputRates[k])]));
    const liquids = Object.fromEntries([...liquidKeys].filter(k => !source.has(k) && users(k).length)
      .map(k => [k, demand(k)]));
    for (const s of st) s.liquidFeed = Object.fromEntries(keys(s.liquidInputs).filter(k => Object.hasOwn(liquids, k))
      .map(k => [k, share(s, k, users(k).at(-1)) / s.n]));
    // Include the last collection in the mixed tail's transport load.
    if (tail.length) load = Math.max(load, returnLoad + sum(st.map(s => s.discardItems || s.returnItems ? 0 : itemOut(s))));
    // A late inlet keeps its raw supply off the earlier stretches of the bus.
    // Estimate steady-state traffic from the first use of each raw. Use the
    // same starvation-safe inlet rates; only the bus segments they cross change.
    // Account for every item's net change at a row: credit consumers only for
    // their requested throughput, but charge net producers for whole buildings.
    // Leave loops and byproduct reuse on the original layout/budget.
    let stagedLoad = Infinity;
    const rawAt = {};
    const distributed = [];
    if (!credits.size && st.every(s => !s.returnItems && !s.random && !s.cyclic?.length)) {
      let stream = stagedLoad = 0;
      for (const [row, ss] of [...st.slice(0, lines.length).map(s => [s]), ...lanes.map(l => l.chain)].entries()) {
        // Unit tiers are laid out on one row, so their raw inputs enter together.
        for (const k of new Set(ss.flatMap(s => keys(s.inputs)))) if (Object.hasOwn(raw, k) && !Object.hasOwn(rawAt, k)) {
          rawAt[k] = row;
          stream += raw[k];
        }
        stagedLoad = Math.max(stagedLoad, stream);
        for (const s of ss) {
          // Count a recipe's net item change, not both its unused ingredients
          // and the output those same ingredients could make.
          const produced = s.discardItems || s.direct ? 0 : s.sortOutput ? s.itemOutputs[s.sortOutput] : itemTotal(s);
          const net = produced - sum(Object.values(s.inputs));
          stream += net * (s.unit || s.generation ? s.run : net > 0 ? s.n : s.count / copies);
        }
        stagedLoad = Math.max(stagedLoad, stream);
      }
      // The early row only needs its share. If feeding the whole resource
      // there overloads a segment, add an inlet at a later consumer instead.
      // Keep unit/loop priority on the original bus until it can be metered
      // without changing those lanes' material balance.
      if (!lanes.length) {
        const candidates = keys(raw).filter(k => users(k).length > 1).sort((a, b) => raw[b] - raw[a]);
        const split = new Set();
        for (const k of candidates) {
          split.add(k);
          const stream = new Map();
          let load = 0;
          const inlets = st.map((s, row) => {
            const inlets = keys(raw).flatMap(res => {
              const rate = split.has(res) ? s.inputs[res] && share(s, res, users(res).at(-1)) : rawAt[res] === row ? raw[res] : 0;
              return rate > 0 ? [{ res, rate }] : [];
            });
            for (const { res, rate } of inlets) stream.set(res, (stream.get(res) ?? 0) + rate);
            load = Math.max(load, sum([...stream.values()]));
            for (const [res, rate] of Object.entries(s.inputs)) {
              const run = s.generation ? s.run : s.count / copies;
              stream.set(res, Math.max(0, (stream.get(res) ?? 0) - rate * run));
            }
            if (!s.discardItems && !s.direct) for (const [res, rate] of Object.entries(s.itemOutputs)) {
              if (!s.sortOutput || res === s.sortOutput) stream.set(res, (stream.get(res) ?? 0) + rate * s.n);
            }
            load = Math.max(load, sum([...stream.values()]));
            return inlets;
          });
          distributed.push({ inlets, load });
        }
      }
    }
    // Report minimums where whole buildings or shared priority feeds can make
    // more than the requested rate. Dedicated limiting feeds still give exact
    // rates, as do outputs whose full capacity matches the requested rate.
    const atLeast = (k, asked) => {
      const lane = lanes.find(l => l.res === k);
      if (lane) return !pacedLanes.has(lane) && asked + 1e-9 < lane.max;
      const p = st.find(s => s.exportLiquid === k || s.exportOutputs?.includes(k)) ?? st.find(s => s.key === source.get(k).key);
      const used = p.exportLiquid ? 0 : sum(users(k).map(s => rate(s, k) * s.run));
      const upper = output(p, k) * (paced.has(p) || backedUp(p) ? p.run : p.n);
      return credits.has(k) || upper - used > asked + 1e-9;
    };
    return { stages: [
      ...st.filter(s => !s.unit).map(s => ({ ...s, count: s.n })),
      ...lanes.map(l => ({ ...l.chain.at(-1), out: l.res, count: 1, lane: l.chain }))
    ], raw, liquids, liquidRates, liquidOutputRates, load, stagedLoad, rawAt, distributed, belt, unitFits, tail,
      products: Object.fromEntries(keys(targets).map(k => [k, {
        rate: targets[k] / copies,
        atLeast: atLeast(k, targets[k] / copies),
        kind: source.get(k).unit ? 'unit' : source.get(k).liquidOutputs[k] ? 'liquid' : 'item',
        ...(source.get(k).naval ? { naval: true } : {})
      }])),
      productBelt: last.direct ? last.itemOutputs[last.direct] * speed(last) : 0 };
  }

  const R = 0, U = 1, L = 2;
  const dirs = [[1, 0], [0, 1], [-1, 0], [0, -1]];
  const append = (o, k, value) => (o[k] ??= []).push(value);
  const SERPULO_PIPE = 'pulse-conduit', SERPULO_BRIDGE = 'bridge-conveyor', PHASE = 'phase-conveyor';
  const RANGE = 6, MAX_LINKS = 10; // power node laser range (tiles) and link limit
  const BUS_MAX_PHASE = 30; // BridgeCheck measured 30 items/s through a phase conveyor chain
  // TransportCheck measured 5 items/s for copper and 11.25 for titanium.
  // Titanium belts cover the bridge bus cap.
  const BELT_MAX = 4;
  const beltFor = speed => speed <= BELT_MAX ? 'conveyor' : 'titanium-conveyor';
  const sides = ['east', 'north', 'west', 'south'];
  function directPorts(order, raw, products, erekir, parallel = false) {
    const [s] = order;
    if (order.length !== 1 || s.lane || (parallel ? s.count < 2 : s.count !== 1) || s.random ||
        s.returnItems || s.cyclic?.length || s.guard || s.discardItems) return;
    const inputs = keys(s.inputs), outputs = keys(s.itemOutputs), cap = erekir ? DUCT_MAX : BUS_MAX;
    if (!inputs.length || inputs.length !== keys(raw).length || outputs.length > 1 ||
        outputs.length && !products[outputs[0]] ||
        inputs.some(k => !(raw[k] / s.count <= cap)) || outputs.some(k => s.itemOutputs[k] > cap)) return;
    // Every feed goes straight into the crafter, whose output can't enter a
    // belt or armored duct from its front. No mixed bus or filters are needed.
    // Use the whole machine face first so parallel input belts stay separate.
    // Prefer to keep the other two faces available for liquids and power.
    const sz = s.size, c = Math.floor((sz - 1) / 2);
    if (parallel) {
      // A row of small independent feeds is preferable to forcing the
      // combined rate through one trunk. Keep the feeds and pickups on
      // opposite outer edges, leaving an aisle between machine footprints.
      const width = s.count * (sz + 1) - 1;
      if (inputs.length > sz || width > SCHEM_MAX) return;
      return { width, count: s.count, pitch: sz + 1,
        inputs: inputs.map((k, i) => [k, [i, -1, 3]]),
        output: outputs.length ? [outputs[0], [c, sz, U]] : null };
    }
    const faces = [[sz, c, R], [c, sz, U], [-1, c, L], [c, -1, 3]];
    const out = outputs.length ? faces[R] : null;
    const ports = [];
    for (const dir of [L, R, U, 3]) for (let i = 0; i < sz; i++) {
      const [x, y] = faces[dir];
      if (out && dir === R && i === c) continue;
      ports.push(dir % 2 === 0 ? [x, i, dir] : [i, y, dir]);
    }
    if (ports.length >= inputs.length) return { count: 1, pitch: 0,
      inputs: inputs.map((k, i) => [k, ports[i]]), output: out && [outputs[0], out] };
  }

  function layout(order, { phase = false, erekir = false, raw = {}, inletRows = {}, liquids = {}, products = {},
    tail = [], dedicated, inletsByRow, overdrive, lanes = false, lanePitch = 2, credits, pack = 0, load = 0, busMax = Infinity,
    compact: squeeze = false, flush = 0, flushMode = 0, fuelNear = false, bankedLanes = false, isolatedItems = 0, fold = 0, foldOrder = 0, compactAcross = false } = {}) {
    lanes ||= bankedLanes;
    const BRIDGE = erekir ? 'duct' : SERPULO_BRIDGE;
    const PIPE = erekir ? 'reinforced-conduit' : SERPULO_PIPE;
    const router = erekir ? 'reinforced-liquid-router' : 'liquid-router';
    const busBlock = phase ? PHASE : BRIDGE;
    const gap = erekir ? 1 : 2; // a native underflow duct feeds the building itself
    // A duct router takes items from behind, sends matches ahead and rejects to the sides.
    const sorter = (x, y, dir, item) => put(erekir ? 'duct-router' : 'sorter', x, y, erekir ? dir : 0, { item });
    const hasBus = tail.length > 0 || order.some(s => (s.lane ?? [s]).some(t => keys(t.inputs).length));
    const hasReturn = order.some(s => s.returnItems);
    const rawKeys = keys(raw);
    const lines = order.map((s, k) => {
      if (s.lane) {
        const sz = Math.max(...s.lane.map(t => t.size)), span = sum(s.lane.map(t => t.size));
        return { s, k, n: 1, sz, span, last: k === order.length - 1, mir: k % 2 === 1 };
      }
      const n = s.count, sz = s.size, lin = keys(s.liquidInputs).length, lout = keys(s.liquidOutputs).length;
      const guard = s.guard;
      const nt = erekir || lout || s.sortOutput || s.returnItems || s.discardItems || guard ? n : Math.ceil(n / 2), nb = n - nt;
      const p = Math.max(guard ? 4 : hasBus ? 3 : 1, sz + (lin > 1 || lout > 1 || lin && (erekir || lout) ? 2 : lin || lout ? 1 : 0));
      // Short regular-bridge links need more relays in the incoming turn column.
      // Keep lower crafters a tile away so they cannot dump into that column.
      const off = !phase && k > 0 && nb > 0 ? 1 : 0;
      const span = off + (nt - 1) * p + sz;
      return { s, k, n, sz, p, nt, nb, off, span, guard, last: k === order.length - 1, mir: k % 2 === 1 };
    });
    const extra = l => l.s.lane && (!l.last || tail.length) ? 4 : l.s.sortOutput || l.s.returnItems ? 3 : l.guard ? 2 : 0;
    // Repeated directional producers use the original clearance around
    // their shared gas collectors; the vertical item trunk anchors it.
    const gasCollectors = erekir && order.some(s => s.count > 1 && keys(s.liquidDirs).length);
    const firstBus = hasReturn || gasCollectors ? 0 : lines.findIndex(({ s }) =>
      (s.lane ?? [s]).some(t => keys(t.inputs).length) || !s.discardItems && keys(s.itemOutputs).length);
    for (const l of lines) {
      l.here = inletsByRow ? inletsByRow[l.k] : rawKeys.filter(k => Math.max(firstBus, inletRows[k] ?? 0) === l.k)
        .map(res => ({ res, rate: raw[res] }));
      l.beforeBus = l.k < firstBus;
      l.skipBus = l.beforeBus || l.k === firstBus && !l.here.length && !hasReturn &&
        !(l.s.lane ?? [l.s]).some(s => keys(s.inputs).length);
      // Pumps off the bus (such as water extractors) sit side by side in two
      // rows around one shared pipe lane; they can't feed each other.
      const { s } = l;
      if (pack && !erekir && l.skipBus && !s.lane && l.n > 1 && !keys(s.inputs).length && !keys(s.itemOutputs).length &&
          !keys(s.liquidInputs).length && keys(s.liquidOutputs).length === 1 && !keys(s.liquidDirs).length) {
        Object.assign(l, { dense: true, nt: Math.ceil(l.n / 2), nb: Math.floor(l.n / 2), p: l.sz, off: 0 });
        l.span = (l.nt - 1) * l.p + l.sz;
      }
    }
    // Rows can hold several consecutive plain stages side by side on one
    // bus. Each stage's collections join the bus in a junction column just
    // after its own machines, so downstream stages still see its output.
    const packable = l => hasBus && !l.skipBus && !l.s.lane && !l.s.sortOutput && !l.s.returnItems &&
      !l.s.discardItems && !l.guard && !keys(l.s.liquidInputs).length && !keys(l.s.liquidOutputs).length;
    // A later stage's own inlets move to the start of its row, where the
    // bus must still have room for them on top of its planned load.
    const bands = [];
    let early = 0;
    for (const l of lines) {
      const band = bands.at(-1);
      const moved = sum(l.here.map(p => p.rate));
      if (pack && !erekir && !hasReturn && band && packable(l) && packable(band.at(-1)) &&
          load + early + moved <= busMax + 1e-9 && sum(band.map(m => m.span + 2)) + l.span + extra(l) <= pack) {
        band.push(l);
        early += moved;
        band[0].here = [...band[0].here, ...l.here];
        l.here = [];
      } else {
        bands.push([l]);
        early = 0;
      }
    }
    for (const [i, band] of bands.entries()) {
      let ox = 0;
      for (const [j, l] of band.entries()) {
        Object.assign(l, { ox, mir: i % 2 === 1, mid: j < band.length - 1, band });
        ox += l.span + 2;
      }
    }
    const W = dedicated?.width ?? Math.max(2, ...bands.map(b => b.at(-1).ox + b.at(-1).span + extra(b.at(-1))));
    let y = 0;
    for (const band of bands) {
      for (const l of band) l.lowRow = l.nb > 0 || l.k > 0;
      const busY = y + Math.max(...band.map(l => l.dense ? l.sz + 1 : l.nb > 0 ? l.sz + 2 : l.lowRow ? 1 : 0));
      let next = 0;
      for (const l of band) {
        l.busY = busY;
        l.y0 = band.length > 1 ? busY - (l.nb > 0 ? l.sz + 2 : l.lowRow ? 1 : 0) : y;
        // Leave room for the electrolyzer's south gas outlet to turn above the
        // bus (even in the first row), or join the collection trunk.
        const southClearance = l.k > 0 || l.n > 1 || hasBus && !l.skipBus;
        l.gap = l.dense ? 0 : erekir && southClearance && Object.values(l.s.liquidDirs).includes(3) ? 3 : gap;
        l.topY = l.busY + l.sz + l.gap;
        next = Math.max(next, l.topY + (l.s.sortOutput || l.s.returnItems ? 4 : keys(l.s.liquidInputs).length || keys(l.s.liquidOutputs).length ? 2 : 1));
      }
      y = next;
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
    const nativeLinks = [], nativePorts = new Set(), pickups = new Set();
    let relayBlock = null, laneBox = false;
    const linkB = (a, b) => {
      const dx = Math.sign(b.x - a.x), dy = Math.sign(b.y - a.y), range = a.block === PHASE ? 12 : 4;
      const distance = p => Math.abs(b.x - p.x) + Math.abs(b.y - p.y);
      if (a.block !== b.block || (dx && dy) || a === b) throw new Error('invalid item bridge link');
      if (erekir) {
        nativeLinks.push([a, b, dirs.findIndex(([x, y]) => x === dx && y === dy)]);
        return;
      }
      while (distance(a) > range) {
        let k = range;
        while (k && (occupied.has(key(a.x + dx * k, a.y + dy * k)) || reserved.has(key(a.x + dx * k, a.y + dy * k)) ||
          relayBlock?.has(key(a.x + dx * k, a.y + dy * k)))) k--;
        if (!k) throw new Error(`no room for a ${a.block} relay`);
        const r = put(a.block, a.x + dx * k, a.y + dy * k);
        a.config = { point: [r.x - a.x, r.y - a.y] }; a = r;
      }
      a.config = { point: [b.x - a.x, b.y - a.y] };
    };
    const chain = points => { for (let i = 1; i < points.length; i++) linkB(points[i - 1], points[i]); };
    const reserve = (t, sign) => {
      if (erekir && t.block === BRIDGE) nativePorts.add(t);
      const [dx, dy] = dirs[t.rot];
      reserved.add(key(t.x + sign * dx, t.y + sign * dy));
      return t;
    };
    const turnX = l => l.mir ? (phase ? -2 : -1) : W + (phase ? 1 : 0);
    let tailEntry = null, tailDir, excess = null, incoming = null, returnFrom = null, returnTo = null;
    const items = {}, outs = {}, dedicatedOuts = [];
    const byproducts = [];
    if (dedicated) {
      const l = lines[0], c = Math.floor((l.sz - 1) / 2);
      l.topY = l.sz;
      for (let i = 0; i < dedicated.count; i++) {
        const ox = i * dedicated.pitch;
        const t = put(l.s.block, ox + c, c, 0, null, l.sz);
        const machine = { x: t.x, y: t.y, sz: l.sz, l, t };
        crafters.push(machine);
        if (l.s.power !== false) consumers.push(machine);
        for (const [res, [x, y, dir]] of dedicated.inputs) {
          const rate = raw[res] / dedicated.count;
          append(items, res, { rate, t: reserve(put(erekir ? 'armored-duct' : beltFor(rate), ox + x, y, (dir + 2) % 4), -1) });
        }
        if (dedicated.output) {
          const [res, [x, y, dir]] = dedicated.output;
          const t = reserve(put(erekir ? 'duct' : beltFor(l.s.itemOutputs[res]), ox + x, y, dir), 1);
          outs[res] ??= { t };
          dedicatedOuts.push({ t });
        }
      }
    }
    if (flush) {
      // A belt snake with crafters packed flush on both sides. An underflow
      // gate under each crafter offers it the passing items first; between
      // gates, titanium belts. Crafters dump their outputs into the next
      // belt or gate (a belt never takes items from its front), so products
      // ride the same belt downstream. Inverted sorters at the end send each
      // requested item up to its outlet and the rest on to EXCESS.
      // Machines to place, in belt order. A unit lane's tiers sit on the top
      // side of the last row, facing along the belt; payloads pass from tier
      // to tier and leave past the end of the row.
      const units = order.flatMap(s => s.lane ? s.lane.map(t => ({ ...t, count: 1, laneOut: s.out, laneLast: t === s.lane.at(-1) })) : [s]);
      const machines = units.flatMap(s => Array.from({ length: s.unit ? 1 : s.count }, () => s));
      const liquidGap = units.some(s => keys(s.liquidInputs).length || keys(s.liquidOutputs).length) ? 2 : 1;
      // Each raw supply is split by consumer: every consumer but the last may
      // run at full speed, so it gets that much; the last one gets the rest.
      // A row's supplies join where the row starts (the first row's lead into
      // the belt, later ones feed its turn column from outside).
      const shareOf = new Map();
      for (const res of rawKeys) {
        const users = units.filter(s => Object.hasOwn(s.inputs, res));
        let left = raw[res];
        users.forEach((s, i) => {
          const r = i < users.length - 1 ? Math.min(left, s.inputs[res] * s.count) : left;
          left -= r;
          shareOf.set(`${s.key}|${res}`, r);
        });
      }
      const rawOf = s => Object.fromEntries(rawKeys.filter(k => Object.hasOwn(s.inputs, k))
        .map(k => [k, shareOf.get(`${s.key}|${k}`) / s.count]));
      // Steady state: a crafter given a full-speed share of a raw item runs
      // at full speed; otherwise at its planned rate.
      // Bound traffic from both sides: output as if the best-supplied raw
      // input set the pace, consumption as if the scarcest input (or the
      // planned rate, for made-here items and liquids) did.
      const fractions = s => rawKeys.filter(k => Object.hasOwn(s.inputs, k)).map(k => shareOf.get(`${s.key}|${k}`) / (s.inputs[k] * s.count));
      const planned = s => (s.run ?? s.count) / s.count;
      // Nothing meters a crafter fed only made-here items or a shared liquid,
      // so budget its full output.
      const speed = s => Math.min(1, fractions(s).length ? Math.max(...fractions(s)) : 1);
      const drawn = s => {
        const f = fractions(s);
        const madeHere = keys(s.inputs).some(k => !rawKeys.includes(k)) || keys(s.liquidInputs).length;
        return Math.min(1, ...f, ...(madeHere || !f.length ? [planned(s)] : []));
      };
      const unused = rawKeys.filter(k => !units.some(s => Object.hasOwn(s.inputs, k)));
      // Inlets after the first come up from below; keep a spare belt tile so
      // no crafter can dump into an inlet belt.
      // A belt starves a side input under heavy traffic, so every inlet after
      // the first joins through an overflow gate (belt, gate, belt, gate…).
      const leadOf = n => n > 1 ? 2 * n : 1;
      // Fill rows on two sides of the belt. A machine starts after every
      // producer of its inputs in the same row, so it sees their output.
      const bands = [];
      let carry = 0;
      const rowLoad = band => {
        const raws = sum(band.items.flatMap(m => Object.values(rawOf(m.s)))) + (bands.length === 1 ? sum(unused.map(k => raw[k])) : 0);
        let stream = carry + raws, peak = stream;
        for (const m of [...band.items].sort((a, b) => a.start - b.start)) {
          stream += sum(Object.values(m.s.itemOutputs)) * speed(m.s);
          peak = Math.max(peak, stream);
          stream = Math.max(0, stream - sum(Object.values(m.s.inputs)) * drawn(m.s));
        }
        return { peak, stream };
      };
      const newBand = () => {
        if (bands.length) carry = rowLoad(bands.at(-1)).stream;
        const band = { items: [], top: 0, bottom: 0, gates: new Set(), lane: false };
        bands.push(band);
        return band;
      };
      const tryPlace = (band, s) => {
        const lead = bands[0] === band ? leadOf(assumed) : 0;
        // Producers come before their consumers, and earlier consumers of a
        // shared item keep their planned priority (and their own gate).
        const after = Math.max(lead, ...band.items.filter(m => keys(m.s.itemOutputs).some(k => Object.hasOwn(s.inputs, k)) ||
          m.s !== s && keys(m.s.inputs).some(k => Object.hasOwn(s.inputs, k))).map(m => m.start + m.s.size));
        const sides = s.unit ? ['top'] : band.lane ? ['bottom'] : flushMode & 1 ? ['top', 'bottom'] : ['bottom', 'top'];
        // Optionally give a unit lane a row of its own.
        if (flushMode & 2 && s.unit && band.items.some(m => !m.s.unit)) return null;
        let best = null;
        for (const side of sides) {
          const start = Math.max(after, side === 'top' ? band.top : band.bottom);
          // The lane must stay contiguous at the end of the top side.
          if (s.unit && band.items.some(m => m.s.unit) && start !== band.top) continue;
          // A lane closes the factory, so it may run past the row width.
          if (!s.unit && start + s.size > flush) continue;
          if (!best || start < best.start) best = { side, start, s };
        }
        if (!best) return null;
        const items = [...band.items, best];
        const prevCarry = carry;
        const load = rowLoad({ items }).peak;
        carry = prevCarry;
        return load <= BUS_MAX + 1e-9 ? best : null;
      };
      // The first row's inlets come first; retry until it leaves room for all of them.
      let assumed = 1;
      const place = () => {
      bands.length = 0;
      carry = 0;
      for (const s of machines) {
        let band = bands.at(-1);
        let spot = band && tryPlace(band, s);
        if (!spot) {
          if (band?.lane) throw new Error('no room for flush machines after a unit lane');
          band = newBand();
          spot = tryPlace(band, s);
          if (!spot) throw new Error('no room for a flush crafter row');
        }
        band.items.push(spot);
        band[spot.side] = spot.start + s.size;
        if (s.unit) band.lane = true;
      }
      };
      for (;;) {
        place();
        const used = new Set([...bands[0].items.flatMap(m => keys(rawOf(m.s))), ...unused]).size;
        if (used <= assumed) break;
        assumed = used;
      }
      for (const band of bands) {
        band.h = Math.max(1, ...band.items.filter(m => m.side === 'top').map(m => m.s.size));
        band.below = Math.max(0, ...band.items.filter(m => m.side === 'bottom').map(m => m.s.size));
        band.width = Math.max(flush, band.top, band.bottom);
      }
      const width = Math.max(...bands.slice(0, -1).map(b => b.width), flush);
      const portion = bands.map((band, b) => {
        const p = {};
        for (const m of band.items) for (const [k, r] of Object.entries(rawOf(m.s))) p[k] = (p[k] ?? 0) + r;
        if (!b) for (const k of unused) p[k] = raw[k];
        return p;
      });
      const lateInlets = b => keys(portion[b]).filter(k => portion[b][k] > 1e-9);
      const inputs = lateInlets(0);
      let busY = 0;
      let prev = null; // last belt tile, pointing into the next one
      const belt = (x, y, rot) => put('titanium-conveyor', x, y, rot);
      for (const [b, band] of bands.entries()) {
        const east = b % 2 === 0, dir = east ? R : L, step = east ? 1 : -1;
        const below = Math.max(b ? 0 : 1, band.below);
        // The gap rows also hold the turn column's inlet gates, two rows apart.
        const gapRows = Math.max(liquidGap, 2 * (b ? lateInlets(b).length : 0) - 1);
        busY = b ? busY + bands[b - 1].h + 1 + gapRows + below : below;
        const col = i => east ? i : width - 1 - i; // band position → x
        const mergeGates = new Set();
        if (b) {
          // Turn column: up from the previous row, then into this one.
          const tx = east ? -1 : width;
          // Later raw supplies join from outside through overflow gates in
          // the gap rows, where no crafter sits beside the column.
          const late = lateInlets(b);
          const gapTop = prev.y + bands[b - 1].h + gapRows;
          const joins = new Map(late.map((res, i) => [gapTop - 2 * i, res]));
          for (let y = prev.y; y < busY; y++) {
            if (joins.has(y)) put('overflow-gate', tx, y);
            else belt(tx, y, U);
          }
          belt(tx, busY, dir);
          for (const [y, res] of joins) {
            const port = put('titanium-conveyor', tx - step, y, dir);
            reserve(port, -1);
            append(items, res, { rate: portion[b][res], t: port });
          }
          if (prev.x !== tx) throw new Error('flush rows do not meet');
        } else {
          for (let i = 0; i < inputs.length; i++) {
            const res = inputs[i], x = col(i ? 2 * i : 0);
            if (i) mergeGates.add(2 * i);
            const port = i === 0 ? put('titanium-conveyor', x - step, busY, dir) : put('titanium-conveyor', x, busY - 1, U);
            reserve(port, -1);
            append(items, res, { rate: portion[0][res], t: port });
          }
        }
        // Gates: one under each machine with item inputs. A gate can pass an
        // item to one more gate (not from an instant block to a third), so
        // never put three side by side.
        const gates = new Set();
        const crowded = g => gates.has(g - 1) && (gates.has(g - 2) || gates.has(g + 1)) || gates.has(g + 1) && gates.has(g + 2);
        for (const m of [...band.items].sort((a, c) => a.start - c.start)) {
          if (!keys(m.s.inputs).length) continue;
          let g = m.start;
          while (g < m.start + m.s.size && (gates.has(g - 1) || gates.has(g + 1))) g++;
          if (g >= m.start + m.s.size) { g = m.start; while (g < m.start + m.s.size && crowded(g)) g++; }
          if (gates.has(g)) continue;
          if (g >= m.start + m.s.size) {
            if ([...gates].some(x => x >= m.start && x < m.start + m.s.size)) continue;
            throw new Error('no room for a flush gate');
          }
          gates.add(g);
        }
        const end = b < bands.length - 1 ? width : Math.max(band.top, band.bottom);
        for (let i = 0; i < end; i++) {
          if (mergeGates.has(i)) put('overflow-gate', col(i), busY);
          else if (gates.has(i)) put('underflow-gate', col(i), busY);
          else belt(col(i), busY, dir);
        }
        for (const m of band.items) {
          const { s } = m, sz = s.size, lo0 = Math.floor((sz - 1) / 2);
          const left = east ? m.start : width - m.start - sz;
          const y0 = m.side === 'top' ? busY + 1 : busY - sz;
          const c = { x: left + lo0, y: y0 + lo0, sz, l: { s, topY: busY + 1 } };
          c.t = put(s.block, c.x, c.y, s.unit ? dir : 0, s.unitConfig ? { unit: s.unitConfig } : null, sz);
          crafters.push(c);
          if (s.power !== false) consumers.push(c);
          if (s.laneLast) {
            // Keep the payload exit and the spawn's clearance free.
            const faceX = east ? left + sz - 1 : left;
            outs[s.laneOut] = { t: c.t, mark: { x: faceX, y: c.y }, side: east ? 'east' : 'west' };
            for (let dx = 1; dx <= 4; dx++) for (let dy = -Math.min(3, lo0); dy <= Math.min(3, sz - 1 - lo0); dy++) {
              reserved.add(key(faceX + step * dx, c.y + dy));
            }
          }
        }
        prev = { x: east ? width : -1, y: busY };
      }
      // Products, then excess, along the last row.
      const last = bands.length - 1, east = last % 2 === 0, step = east ? 1 : -1, dir = east ? R : L;
      let x = [...tiles.values()].filter(t => t.y === busY && t.size === 1)
        .reduce((m, t) => east ? Math.max(m, t.x) : Math.min(m, t.x), east ? -Infinity : Infinity) + step;
      const itemProducts = keys(products).filter(k => products[k].kind === 'item');
      if (itemProducts.length && bands.at(-1).lane) throw new Error('no room for flush outlets beside a unit exit');
      for (const res of itemProducts) {
        belt(x, busY, dir); x += step;
        put('inverted-sorter', x, busY, 0, { item: res });
        reserved.add(key(x, busY - 1)); // nothing may take products downwards
        const out = reserve(belt(x, busY + 1, U), 1);
        outs[res] = { t: out };
        x += step;
      }
      belt(x, busY, dir); x += step;
      excess = reserve(belt(x, busY, dir), 1);
    }
    if (isolatedItems) {
      // On Erekir, unrelated item streams don't need to snake past the same
      // crafters, even when their liquid networks still need to connect.
      const duct = (x, y, rot = R, armored = false) => put(armored ? 'armored-duct' : 'duct', x, y, rot);
      let shelfX = 0, shelfY = 0, shelfH = 0;
      for (const l of lines) {
        const { s, n, sz } = l, ins = keys(s.inputs), res = keys(s.itemOutputs)[0];
        const pitch = sz + (keys(s.liquidOutputs).length ? 1 : 0);
        const direct = n === 1 && directPorts([s], Object.fromEntries(ins.map(k => [k, raw[k]])), products, true);
        const w = (n - 1) * pitch + sz + (direct ? 4 : ins.length || res ? 2 : 0);
        const h = sz + (keys(s.liquidOutputs).length ? 4 : 3);
        if (shelfX && shelfX + w > isolatedItems) {
          shelfX = 0; shelfY += shelfH; shelfH = 0;
        }
        const x = shelfX + (direct ? 2 : 1), y = shelfY + 1, c = Math.floor((sz - 1) / 2);
        const span = (n - 1) * pitch + sz;
        shelfX += w + 1; shelfH = Math.max(shelfH, h + 1);
        l.topY = y + sz;
        for (let i = 0; i < n; i++) {
          const t = put(s.block, x + i * pitch + c, y + c, 0, null, sz);
          const m = { x: t.x, y: t.y, sz, l, t };
          crafters.push(m);
          if (s.power !== false || s.generation) consumers.push(m);
        }
        if (direct) {
          for (const [item, [dx, dy, dir]] of direct.inputs) {
            append(items, item, { rate: raw[item], t: reserve(duct(x + dx, y + dy, (dir + 2) % 4, true), -1) });
          }
          if (direct.output) {
            const [item, [dx, dy, dir]] = direct.output;
            outs[item] = { t: reserve(duct(x + dx, y + dy, dir), 1) };
          }
          continue;
        }
        if (ins.length) {
          const input = reserve(duct(x - 1, y - 1, R, true), -1);
          append(items, ins[0], { rate: raw[ins[0]], t: input });
          for (let i = 0; i < span; i++) {
            if (i % pitch === c) put('underflow-duct', x + i, y - 1, R);
            else if (i <= (n - 1) * pitch + c) duct(x + i, y - 1);
          }
        }
        if (res) {
          for (let i = 0; i < span; i++) pickups.add(duct(x + i, y + sz));
          outs[res] = { t: reserve(duct(x + span, y + sz), 1) };
        }
      }
    }
    for (const l of dedicated || lanes || flush || isolatedItems ? [] : lines) {
      const { s, sz, p, mir } = l, E = mir ? L : R, dE = mir ? -1 : 1;
      const gx = (x, w = 1) => (mir ? W - l.ox - x - w : l.ox + x) + Math.floor((w - 1) / 2);
      const endX = gx(l.span + (l.s.sortOutput || l.s.returnItems ? 3 : l.guard ? 2 : 0));
      // The final direct collection does not have to reach the turn column
      // used by wider stages above or below it.
      const X = l.mid ? gx(l.span) : l.last && s.direct && !phase ? endX : turnX(l);
      const feeds = new Set(), collections = [];
      const itemIns = keys(s.inputs), itemOuts = keys(s.itemOutputs), makeProduct = s.direct;
      const exitX = X + (l.nb ? 2 : 1) * dE;
      const half = (cnt, craftY, side) => {
        if (!cnt) return;
        const top = side === 'top', d = top ? 1 : -1, collect = top ? l.topY : l.y0;
        const take = [];
        for (let i = 0; i < cnt; i++) {
          const cx = l.off + i * p;
          if (itemIns.length) feeds.add(cx);
          if (itemIns.length && !erekir) {
            // Block the crafter from offloading its own output into the input branch.
            if (l.guard) put('inverted-sorter', gx(cx), l.busY + d);
            else if (itemOuts.length > 1) put('sorter', gx(cx), l.busY + d, 0, { item: itemIns[0] });
            else put('inverted-sorter', gx(cx), l.busY + d, 0, itemOuts.length ? { item: itemOuts[0] } : null);
          }
          const c = { x: gx(cx, sz), y: craftY + Math.floor((sz - 1) / 2), sz, l };
          c.t = put(s.block, c.x, c.y, 0, null, sz); crafters.push(c);
          if (s.power !== false) consumers.push(c);
          if (itemOuts.length) {
            const t = put(BRIDGE, gx(cx), collect);
            take.push(t); pickups.add(t);
          }
        }
        if (take.length) collections.push({ y: collect, take });
      };
      if (s.lane) {
        let left = W - l.span - (!l.last || tail.length ? 4 : 0);
        // Bottom-align the machines so the bus filters directly against each
        // machine's accepted items, not an intervening belt that takes anything.
        for (const tier of s.lane) {
          const x = gx(left, tier.size), cy = l.busY + gap + Math.floor((tier.size - 1) / 2), cx = mir ? W - x - 1 : x;
          const t = put(tier.block, x, cy, E, tier.unitConfig ? { unit: tier.unitConfig } : null, tier.size);
          const c = { x, y: cy, sz: tier.size, l: { ...l, s: tier }, t };
          crafters.push(c); if (tier.power !== false) consumers.push(c);
          if (keys(tier.inputs).length) {
            feeds.add(cx);
            if (!erekir) put('inverted-sorter', x, l.busY + 1);
          }
          left += tier.size;
          if (tier === s.lane.at(-1)) {
            const faceX = x + dE * (mir ? lo(t) : hi(t));
            const at = { x: faceX, y: cy };
            outs[s.out] = { t, mark: at, side: mir ? 'west' : 'east' };
            // Leave the payload exit and the spawn's clearance free of dense pipes or relays.
            for (let dx = 1; dx <= 4; dx++) for (let dy = -Math.min(3, lo(t)); dy <= Math.min(3, hi(t)); dy++) {
              reserved.add(key(faceX + dE * dx, cy + dy));
            }
          }
        }
      } else {
        half(l.nt, l.busY + l.gap, 'top');
        half(l.nb, l.busY - 1 - sz, 'low');
      }

      // Both sides empty into the turn column. A dedicated final collection
      // crosses the bus without handing product to the excess port.
      const { here, skipBus } = l;
      if (l.last && l.nb && hasBus && !tail.length) reserved.add(key(X, l.busY)); // keep the horizontal crossing free
      const colYs = [...new Set([
        ...(!s.discardItems && (!s.returnItems || makeProduct) ? collections.map(c => c.y) : []), ...(hasBus && (!l.last || tail.length) && !skipBus ? [l.busY] : []),
        ...(!l.last && hasBus && !l.beforeBus ? [lines[l.k + 1].busY] : [])
      ])].sort((a, b) => a - b);
      // A terminal collection bridge can also be the outlet. Its incoming
      // links aren't on the exit side, so no second bridge is needed.
      const col = new Map(colYs.map(y => [y, put(busBlock, X, y, makeProduct && !phase && y === l.topY ? E : R)]));
      // A junction inside a row passes everything on along the bus.
      if (l.mid) for (const [y, t] of col) { if (y !== l.busY) linkB(t, col.get(l.busY)); }
      else chain([...col.values()]);
      const nextEntry = !l.last && hasBus ? col.get(lines[l.k + 1].busY) : null;
      if (makeProduct) {
        // A phase bridge receiving from a regular bridge needs a configured
        // onward link in order to accept the transfer.
        const t = phase ? put(busBlock, X + dE, l.topY, E) : col.get(l.topY);
        if (phase) linkB(col.get(l.topY), t);
        outs[makeProduct] = { t: reserve(t, 1) };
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
          sorter(sx, y, E, s.sortOutput);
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

      if (l.last && tail.length) {
        const end = [...col.values()].at(-1);
        tailEntry = put(busBlock, exitX, end.y, E);
        linkB(end, tailEntry); tailDir = E;
      }
      if (!hasBus || skipBus) { incoming = nextEntry; continue; }
      const pass = erekir && !feeds.size;
      if (!feeds.size) feeds.add(0); // pass-through stage
      const G = [...feeds].sort((a, b) => a - b);
      for (const g of G) put(pass ? BRIDGE : erekir ? 'underflow-duct' : 'underflow-gate', gx(g), l.busY, E);
      const fx = gx(G[0]) - dE;
      const first = incoming?.x === fx ? incoming : put(busBlock, fx, l.busY, erekir ? E : R);
      if (erekir) first.rot = E;
      if (incoming && incoming !== first) linkB(incoming, first);
      if (here.length) {
        const startX = gx(-1);
        const entry = incoming ?? (s.lane && fx !== startX ? put(busBlock, startX, l.busY, E) : first);
        if (!incoming && entry !== first) linkB(entry, first);
        // Each external connection feeds only one item. Adjacent, directed
        // branches meet on a short internal trunk before the first gate.
        // Leave the wider layout around lower output faces and around
        // the shared gas plumbing for parallel Erekir payload lanes.
        const short = !incoming && !hasReturn && !l.nb && !gasCollectors &&
          (!erekir || order.filter(s => s.lane).length < 2);
        let downstream = entry;
        for (const [i, { res, rate }] of here.entries()) {
          const join = here.length === 1 || short && i === 0 ? entry :
            put(busBlock, entry.x - (short ? 0 : dE), entry.y - i);
          if (join !== downstream) linkB(join, downstream);
          const port = reserve(put(busBlock, join.x - dE, join.y, E), -1);
          linkB(port, join);
          append(items, res, { t: port, rate });
          downstream = join;
        }
      }
      if (l.k === 0 && hasReturn) returnTo = first;
      // When no single filter can protect a crafter's inputs, an extra
      // pass-through sorter protects the bus. The gate won't transfer from one
      // instant block (the crafter's feeder) to another (this guard), but can
      // take the forward flow from a bridge. The upper-only row leaves the
      // opposite side empty, and the previous bridge can't accept in reverse.
      if (!erekir && l.guard) for (const g of G) put('inverted-sorter', gx(g) + dE, l.busY);
      const step = (!erekir && l.guard ? 2 : 1) * dE;
      for (let i = 1; i < G.length; i++) linkB(put(busBlock, gx(G[i - 1]) + step, l.busY), put(busBlock, gx(G[i]) - dE, l.busY, erekir ? E : R));
      const gl = gx(G.at(-1)), next = col.get(l.busY);
      if (l.last && !tail.length) {
        excess = reserve(put(busBlock, exitX, l.busY, E), 1);
        linkB(put(busBlock, gl + step, l.busY), excess);
      } else if (gl + step !== next.x) linkB(put(busBlock, gl + step, l.busY), next);
      incoming = nextEntry;
    }
    if (!dedicated && !lanes && !flush && !isolatedItems && tail.length) {
      // The crafters have first refusal on their ingredients. Only after the
      // last feeder do item filters separate requested outputs from excess.
      const across = tailDir;
      for (const [i, res] of tail.entries()) {
        const sideways = tailDir === U ? across : U;
        const [dx, dy] = dirs[tailDir], [sx, sy] = dirs[sideways];
        const x = tailEntry.x + dx, y = tailEntry.y + dy;
        sorter(x, y, tailDir, res);
        const straight = put(busBlock, x + dx, y + dy, tailDir);
        const out = reserve(put(busBlock, x + 2 * dx, y + 2 * dy, tailDir), 1);
        linkB(straight, out);
        outs[res] = { t: out };
        reserved.add(key(x - sx, y - sy));
        const reject = put(busBlock, x + sx, y + sy, sideways);
        if (i === tail.length - 1) {
          excess = reserve(put(busBlock, x + 2 * sx, y + 2 * sy, sideways), 1);
          linkB(reject, excess);
        } else {
          tailEntry = put(busBlock, x + 3 * sx, y + 3 * sy, sideways);
          linkB(reject, tailEntry); tailDir = sideways;
        }
      }
    }
    if (returnFrom) {
      const x = -5, dest = phase ? put(BRIDGE, returnTo.x, returnTo.y - 1, U) : returnTo;
      chain([returnFrom, put(BRIDGE, x, returnFrom.y), put(BRIDGE, x, dest.y), dest]);
    }
    if (lanes) {
      // Jam-free variant: every item travels on its own lane, so a surplus
      // only backs up its own inlet or producer. Each row's machines take
      // their inputs from a stack of single-item bridge lanes below them.
      // Underflow gates hand items up a short bridge feeder that ends at the
      // machine's bottom face. Unlinked bridge ends refuse dumped items, so
      // crafter output and neighbouring feeders can't leak into a lane.
      // Outputs leave on a single-item collection lane above the row.
      // Lanes turn between rows in their own outside columns (rows snake).
      if (erekir || phase) throw new Error('no jam-free lanes on Erekir yet');
      if (credits?.size) throw new Error('no jam-free lanes for shared byproduct credits');
      const laneBridge = bankedLanes ? PHASE : BRIDGE, laneCap = bankedLanes ? BUS_MAX_PHASE : BUS_MAX;
      const fail = why => { throw new Error(`no jam-free lanes: ${why}`); };
      const producer = {}, uses = {};
      for (const l of lines) {
        const s = l.s, outs = keys(s.itemOutputs);
        if (s.returnItems || s.cyclic?.length) fail('recipe loops need the shared bus');
        if (s.random) fail('random outputs need byproduct exits');
        if (outs.length > 1 || s.discardItems) fail(`${s.block} makes several items`);
        if (outs.some(k => s.inputs[k] != null)) fail(`${s.block} outputs one of its inputs`);
        if (!s.lane && keys(s.inputs).length > s.size + 1) fail(`${s.block} has more item inputs than its feeders can reach`);
        for (const k of outs) producer[k] = l.k;
        for (const t of s.lane ?? [s]) for (const k of keys(t.inputs)) if (!uses[k]?.includes(l.k)) append(uses, k, l.k);
      }
      // Every raw phase inlet starts with a full bank or the final remainder.
      // A machine whose draw straddles a boundary takes that same item on
      // two face tiles, allowing both independent banks to drain.
      const banks = new Map(), assigned = new Map();
      const grants = (m, k, r) => {
        if (k in producer) return [k];
        let left = m.s.itemFeed?.[k] ?? m.s.inputs[k] * m.share;
        const out = [];
        while (left > 1e-9) {
          let bank = banks.get(k)?.at(-1);
          if (!bank || bank.rate >= laneCap - 1e-9) {
            const id = `raw:${k}:${banks.get(k)?.length ?? 0}`;
            if (!banks.has(k)) banks.set(k, []);
            banks.get(k).push(bank = { id, k, rate: 0, first: r, last: r });
            assigned.set(id, bank);
          }
          const take = Math.min(left, laneCap - bank.rate);
          bank.rate += take; bank.last = r;
          left -= take; out.push(bank.id);
        }
        return out;
      };
      const lastUse = k => assigned.get(k)?.last ?? (uses[k] ? Math.max(...uses[k]) : producer[k]);
      const firstUse = k => assigned.get(k)?.first ?? producer[k];
      for (const [k, rs] of Object.entries(uses)) if (k in producer && rs.some(r => r <= producer[k])) fail('recipe loops need the shared bus');
      for (const k of keys(producer)) if (!uses[k] && products[k]?.kind !== 'item') fail(`${k} has no consumer or outlet`);
      const continues = (k, r) => firstUse(k) <= r && r < lastUse(k);
      const exitsAt = (k, r) => products[k]?.kind === 'item' && lastUse(k) === r;
      // Snaking rows: even rows run east, odd rows west. Ports sit outside the turn columns.
      const rows = lines.map(l => {
        const s = l.s, tiers = s.lane ?? [s];
        const lin = Math.max(...tiers.map(t => keys(t.liquidInputs).length)), lout = Math.max(...tiers.map(t => keys(t.liquidOutputs).length));
        // A machine's feeders use its bottom-face columns in lane order, so a
        // feeder only ever climbs past lanes that feed columns to its left.
        const consumed = [...new Set(tiers.flatMap(t => keys(t.inputs)))];
        const machines = (s.lane ? tiers : Array(s.count).fill(s)).map(t =>
          ({ s: t, sz: t.size, share: s.lane ? t.run ?? 1 : (s.run ?? s.count) / s.count }));
        const feeds = consumed.flatMap(k => {
          if (bankedLanes) {
            const groups = new Map();
            for (const m of machines.filter(m => m.s.inputs[k] != null)) {
              for (const id of grants(m, k, l.k)) {
                if (!groups.has(id)) groups.set(id, { k: id, fed: [], rate: 0 });
                groups.get(id).fed.push(m);
              }
            }
            return [...groups.values()];
          }
          const groups = [];
          let group = null;
          for (const m of machines.filter(m => m.s.inputs[k] != null)) {
            const rate = m.s.inputs[k] * m.share;
            if (!group || !(k in producer) && group.rate + rate > laneCap + 1e-9) groups.push(group = { k, fed: [], rate: 0 });
            group.fed.push(m); group.rate += rate;
          }
          return groups;
        });
        const side = !s.lane && machines.some(m => feeds.filter(f => f.fed.includes(m)).length > s.size);
        let width;
        if (s.lane) {
          // Unit tiers sit face to face. Keep four tiles clear past the last
          // one for the payload exit, inside the turn columns.
          let u = 1;
          for (const m of machines) {
            m.u = u;
            if (feeds.filter(f => f.fed.includes(m)).length > m.sz) fail(`${m.s.block} has more item inputs than tiles on one face`);
            u += m.sz;
          }
          width = u + 5;
        } else {
          // A last input beyond the bottom face climbs a column two tiles left
          // of the crafter, then steps into its left face. Keep that column
          // clear of the previous crafter, whose output would leak into it.
          const wideRow = !bankedLanes && side;
          const p = Math.max(3, s.size + (wideRow ? 3 : 1) + (lin > 1 || lout > 1 || lin && lout ? 2 : lin || lout ? 1 : 0));
          let u = wideRow ? 3 : 1;
          for (const m of machines) {
            if (bankedLanes && side && feeds.filter(f => f.fed.includes(m)).length > s.size) u += 2;
            m.u = u;
            u += p;
          }
          width = machines.at(-1).u + s.size + 1;
        }
        return { l, s, machines, width, consumed: feeds, side, mir: l.k % 2 === 1, wet: lin + lout > 0 };
      });
      const carry = [...keys(producer), ...assigned.keys()];
      if (fold) {
        if (!bankedLanes || overdrive || tail.length) fail('fold needs independent unboosted banks');
        const tile = (x, y, r = 0) => put(laneBridge, x, y, r);
        const routes = new Map(), roots = new Map(), noRelay = new Set(), localLinks = [];
        relayBlock = noRelay;
        const panel = r => {
          r.floor = r.s.lane ? 5 : r.consumed.length ? 3 + 2 * (r.consumed.length - 1) : 0;
          r.height = r.s.lane ? 11 : r.floor + r.s.size + 1;
          r.w = r.s.lane ? r.width - 1 : r.width + 1;
          if (r.w > fold) fail('panel wider than fold');
        };
        const unit = rows.at(-1);
        if (!unit.s.lane || rows.slice(0,-1).some(r => r.s.lane)) fail('fold needs one payload line');
        for (const r of rows) panel(r);
        // Each material panel retains the dedicated-item gates, but the
        // independent panels (unlike snake rows) can share a horizontal band.
        const order = rows.slice(0, -1);
        if (foldOrder === 1) order.sort((a, b) => b.height - a.height || b.w - a.w);
        if (foldOrder === 2) order.sort((a, b) => b.w - a.w || b.height - a.height);
        const shelves = [];
        for (const r of order) {
          let shelf = shelves.find(b => b.width + r.w <= fold);
          if (!shelf) shelves.push(shelf = { width: 0, height: 0, panels: [] });
          shelf.panels.push(r); r.x = shelf.width; shelf.width += r.w;
          shelf.height = Math.max(shelf.height,r.height);
        }
        let y = 0;
        unit.x = Math.min(Math.floor((fold-unit.w)/2), 2);
        for (const b of shelves) {
          for (const r of b.panels) r.y = y;
          y += b.height + 1;
        }
        unit.y = y; y += unit.height;
        for (const r of rows) {
          const { l, s, machines } = r, yc = r.y + r.floor;
          l.y0 = r.y; l.busY = yc; l.topY = yc + Math.max(...machines.map(m => m.sz));
          for (const m of machines) {
            const { s:t, u, sz } = m, a = lo({size:sz});
            const c = { x:r.x+u+a, y:s.lane ? yc : yc+a, sz, l:s.lane ? {...l, s:t} : l };
            c.t = put(t.block,c.x,c.y,s.lane?R:0,t.unitConfig ? {unit:t.unitConfig} : null,sz);
            m.c = c; crafters.push(c);
            if (t.power !== false) consumers.push(c);
          }
          if (s.lane) {
            const { c, sz } = machines.at(-1), faceX = c.x + hi(c.t);
            outs[s.out] = {t:c.t,mark:{x:faceX,y:c.y},side:'east'};
            for (let dx=1; dx<=4; dx++) for (let dy=-Math.min(3,lo(c.t));dy<=Math.min(3,hi(c.t));dy++)
              reserved.add(key(faceX+dx,c.y+dy));
          } else {
            const [made] = keys(s.itemOutputs);
            if (!made || s.itemOutputs[made] * s.count > laneCap + 1e-9) fail('cannot collect folded output');
            const p = machines.map(m => tile(r.x+m.u,l.topY,R));
            localLinks.push(p);
            roots.set(made,{t:p.at(-1), ban:null});
          }
          if (s.lane) {
            const record = (k,t,ban,out) => {
              if (!routes.has(k)) routes.set(k,[]);
              routes.get(k).push({t,ban,out});
            };
            const seen = new Map();
            for (const m of machines) for (const {k,fed} of r.consumed)
              if (fed.includes(m)) seen.set(k,m);
            for (const m of machines) {
              const at = r.consumed.filter(f=>f.fed.includes(m));
              const loX = m.c.x-lo(m.c.t), hiX = m.c.x+hi(m.c.t);
              const by = m.c.y-lo(m.c.t)-1, ty = m.c.y+hi(m.c.t)+1;
              const pos = (x,y) => !occupied.has(key(x,y)) && !reserved.has(key(x,y)) && !noRelay.has(key(x,y));
              const gates = at.filter(({k})=>seen.get(k)!==m);
              for (const {k} of gates) {
                const options = [by,ty].flatMap(y=>Array.from({length:m.sz-2},(_,i)=>[loX+1+i,y,R,y===by?U:3]));
                if (m===machines[0]) options.unshift([loX-1,m.c.y,U,R]);
                const spot = options.find(([x,y,r,d])=>{
                  const [dx,dy]=dirs[r], [sx,sy]=dirs[d];
                  return pos(x-dx,y-dy)&&pos(x,y)&&pos(x+dx,y+dy)&&pos(x-sx,y-sy);
                });
                if (!spot) fail('no face for folded payload gate '+k+' of '+m.s.block);
                const [x,y,r,d] = spot, [dx,dy]=dirs[r], [sx,sy]=dirs[d];
                const a = tile(x-dx,y-dy,r), b = tile(x+dx,y+dy,r);
                put('underflow-gate',x,y);
                for (const off of [-1,0,1]) noRelay.add(key(x+off*dx-sx,y+off*dy-sy));
                noRelay.add(key(x-2*dx,y-2*dy)); noRelay.add(key(x+2*dx,y+2*dy));
                record(k,a,r,{t:b,ban:(r+2)%4});
              }
              for (const {k} of at.filter(({k})=>seen.get(k)===m)) {
                const xs = Array.from({length:m.sz},(_,i)=>loX+i);
                const faces = [by,ty].flatMap(y=>xs.map(x=>[x,y,y===by?U:3]));
                for (let y=by+1;y<ty;y++) if (Math.abs(y-m.c.y)>1 || m===machines[0])
                  faces.push([loX-1,y,R],[hiX+1,y,L]);
                const face = faces.find(([x,y,d])=>pos(x,y)&&dirs.every(([dx,dy],i)=>{
                  if(i===d)return true;
                  const b=occupied.get(key(x+dx,y+dy));
                  return b?.block!==PHASE && b?.block!=='underflow-gate' && !crafters.some(c=>c.t===b && k in c.l.s.inputs);
                }));
                if (!face) fail('no face for folded payload terminal '+k);
                const [x,y,d] = face;
                for (const [i,[dx,dy]] of dirs.entries()) if(i!==d) noRelay.add(key(x+dx,y+dy));
                record(k,tile(x,y,d),d);
              }
            }
            continue;
          }
          {
            const feeds = r.consumed;
            const previous = [], gates = new Map();
            for (const m of machines) {
              let off = -1;
              for (const [j,f] of feeds.entries()) if (f.fed.includes(m)) {
                off = Math.max(off+1, (previous[j] ?? -100)+2-m.u);
                if (off === m.sz && r.side) {
                  gates.set(key(m.u,j),m.u-2); continue;
                }
                if (off >= m.sz) fail('folded feed ran out of face tiles');
                gates.set(key(m.u,j),previous[j]=m.u+off);
              }
            }
            for (const [j,f] of feeds.entries()) {
              const laneY = yc - 3 - 2*j;
              let last;
              for (const [i,m] of f.fed.entries()) {
                const g = gates.get(key(m.u,j)), gx = r.x+g, faceX = r.x+m.u;
                const before = tile(gx-1,laneY,R);
                put('underflow-gate',gx,laneY);
                noRelay.add(key(gx,laneY-1));
                noRelay.add(key(gx-1,laneY-1)); noRelay.add(key(gx-1,laneY+1));
                if (i) localLinks.push([last,before]);
                else { if (!routes.has(f.k)) routes.set(f.k,[]); routes.get(f.k).push({t:before,ban:R}); }
                const elbow = tile(gx,laneY+1,U);
                const faceY = yc - 1;
                if (g < m.u) {
                  noRelay.add(key(faceX-1,yc-1)); noRelay.add(key(faceX-1,yc+1));
                  localLinks.push([elbow,tile(gx,yc,R),tile(faceX-1,yc,R)]);
                } else {
                  noRelay.add(key(gx-1,faceY)); noRelay.add(key(gx+1,faceY));
                  localLinks.push([elbow,tile(gx,faceY,U)]);
                }
                if (i < f.fed.length-1 || continues(f.k,r.l.k)) last = tile(gx+1,laneY,R);
                else noRelay.add(key(gx+1,laneY));
              }
              if (continues(f.k,r.l.k)) routes.get(f.k).at(-1).out = {t:last,ban:L};
            }
          }
        }
        for (const points of localLinks) chain(points);
        const box = [-1,fold,-1,y];
        const canPlace = (x,y) => x>=box[0] && x<=box[1] && y>=box[2] && y<=box[3] &&
          !occupied.has(key(x,y)) && !noRelay.has(key(x,y)) && !reserved.has(key(x,y)) &&
          !dirs.some(([dx,dy])=>{
            const n=occupied.get(key(x+dx,y+dy));
            return n?.block===PHASE && !n.config || n?.block==='underflow-gate' ||
              n?.size>1 || n && crafters.some(c=>c.t===n);
          });
        const linkRoute = (start, end, bank) => {
          const froms = [];
          if (start) froms.push({...start.t});
          else {
            const offer = (x,y,rot) => {
              if (canPlace(x,y)) froms.push({x,y,rot,external:true});
            };
            for (let x=box[0]+1;x<box[1];x++) { offer(x,box[2],U); offer(x,box[3],3); }
            for (let y=box[2]+1;y<box[3];y++) { offer(box[0],y,R); offer(box[1],y,L); }
          }
          const target=end.t, queue=froms, seen=new Set(froms.map(p=>key(p.x,p.y)));
          for (let i=0;i<queue.length;i++) {
            const p=queue[i];
            for (const [r,[dx,dy]] of dirs.entries()) {
              if (!p.prev && (r===start?.ban || p.external&&(r+2)%4===p.rot)) continue;
              for (let n=12;n>=1;n--) {
                const x=p.x+dx*n,y=p.y+dy*n,k=key(x,y);
                if (x===target.x && y===target.y && (r+2)%4!==end.ban) {
                  const points=[target];
                  for (let q=p;q;q=q.prev) {
                    if (q.prev) points.push(tile(q.x,q.y));
                    else if (start) points.push(start.t);
                    else {
                      const inlet=reserve(tile(q.x,q.y,q.rot),-1);
                      append(items,bank.k,{t:inlet,rate:bank.rate}); points.push(inlet);
                    }
                  }
                  chain(points.reverse());
                  return;
                }
                if (seen.has(k)||!canPlace(x,y)) continue;
                seen.add(k); queue.push({x,y,prev:p});
              }
            }
          }
          fail('no folded route for '+(bank?.k??'intermediate')+' into '+key(target.x,target.y));
        };
        const jobs = carry.flatMap(k => {
          let from = roots.get(k);
          return routes.get(k).map(to => {
            const job = {from,to,bank:assigned.get(k)};
            from = to.out;
            return job;
          });
        });
        // Connect constrained inter-panel links before picking edge inlets.
        jobs.sort((a,b)=>Number(!a.from)-Number(!b.from));
        for (const {from,to,bank} of jobs) linkRoute(from,to,bank);
        laneBox = true;
      } else {
      const crossings = lines.map(l => l.k + 1 < lines.length ? carry.filter(k => continues(k, l.k)) : []);
      const outgoingLegs = rows.map(() => new Map());
      const legs = [[], []];
      for (const w of rows) w.pass = bankedLanes ? [] : carry
        .filter(k => firstUse(k) < w.l.k && w.l.k < lastUse(k) && !w.consumed.some(f => f.k === k));
      if (bankedLanes) for (const k of carry) {
        const stops = rows.filter(w => w.consumed.some(f => f.k === k) || producer[k] === w.l.k).map(w => w.l.k);
        const leg = (from, to) => {
          const edge = { from, to, side: from % 2 };
          legs[edge.side].push(edge);
          outgoingLegs[from].set(k, edge);
        };
        for (const [i, from] of stops.slice(0, -1).entries()) {
          const to = stops[i + 1];
          // Stay in a turn column across idle rows whenever the next
          // feed is on this side. Otherwise cross over once, not every row.
          if ((to - from) % 2 === 0) {
            rows[from + 1].pass.push(k);
            leg(from, from + 1);
            leg(from + 1, to);
          } else leg(from, to);
        }
      }
      const turnsOn = side => {
        if (!bankedLanes) return Math.max(0, ...crossings.filter((_, r) => (r % 2 === 1) === (side === L)).map(c => c.length));
        const end = [];
        for (const edge of legs[side === L ? 1 : 0].sort((a, b) => a.from - b.from || a.to - b.to)) {
          let col = end.findIndex(to => to < edge.from);
          if (col < 0) col = end.length;
          end[col] = edge.to;
          edge.col = col;
        }
        return end.length;
      };
      const LW = Math.max(2, ...rows.map(w => w.width));
      const east = LW + turnsOn(R), west = -1 - turnsOn(L);
      const noRelay = new Set();
      relayBlock = noRelay;
      let base = 0;
      const chains = [], arriving = new Map();
      for (const w of rows) {
        const { l, s, machines, consumed, pass, side, mir } = w, E = mir ? L : R;
        const X = u => mir ? LW - 1 - u : u;
        const startX = mir ? east : west, endX = mir ? west : east;
        const turnX = t => mir ? -1 - t : LW + t;
        const L0 = base + (pass.length ? pass.length + 1 : 0);
        // A wider lane pitch leaves a spare row for feeder relays.
        const yc = consumed.length ? L0 + 3 + lanePitch * (consumed.length - 1) : L0;
        const laneY = j => yc - 3 - lanePitch * j, topY = yc + Math.max(...machines.map(m => m.sz));
        l.y0 = base; l.busY = topY + 2; l.topY = topY;
        const keep = (u, y) => noRelay.add(key(X(u), y));
        for (const m of machines) {
          const { s: t, u, sz } = m;
          const c = { x: X(u) - (mir ? sz - 1 : 0) + lo({ size: sz }), y: yc + lo({ size: sz }), sz, l: s.lane ? { ...l, s: t } : l };
          c.t = put(t.block, c.x, c.y, s.lane ? E : 0, t.unitConfig ? { unit: t.unitConfig } : null, sz);
          crafters.push(c); m.c = c;
          if (t.power !== false) consumers.push(c);
          for (let u2 = u - 1; u2 <= u + sz; u2++) keep(u2, yc - 1);
        }
        if (s.lane) {
          const { c, u, sz } = machines.at(-1), dE = mir ? -1 : 1;
          const faceX = c.x + dE * (mir ? lo(c.t) : hi(c.t));
          outs[s.out] = { t: c.t, mark: { x: faceX, y: c.y }, side: mir ? 'west' : 'east' };
          // Leave the payload exit and the spawn's clearance free of relays.
          for (let dx = 1; dx <= 4; dx++) for (let dy = -Math.min(3, lo(c.t)); dy <= Math.min(3, hi(c.t)); dy++) {
            reserved.add(key(faceX + dE * dx, c.y + dy));
          }
          if (u + sz + 4 > LW) fail('no room for the payload exit');
        }
        // Where each lane goes after this row: the next row, a product outlet, or nowhere.
        const destination = (k, y) => {
          if (continues(k, l.k)) {
            const col = bankedLanes ? outgoingLegs[l.k].get(k).col : crossings[l.k].indexOf(k);
            const corner = put(laneBridge, turnX(col), y, U);
            arriving.set(k, corner);
            return corner;
          }
          if (exitsAt(k, l.k)) {
            const out = reserve(put(laneBridge, endX, y, E), 1);
            noRelay.add(key(endX, y - 1)); noRelay.add(key(endX, y + 1));
            outs[k] = { t: out };
            return out;
          }
          return null;
        };
        const source = (k, y, rate = 0) => {
          const from = arriving.get(k);
          if (from) {
            arriving.delete(k);
            const corner = put(laneBridge, from.x, y, E);
            chains.push([from, corner]);
            return corner;
          }
          if (rate > laneCap + 1e-9) fail(`${k} needs ${+rate.toFixed(2)} items/s on one lane`);
          const port = reserve(put(laneBridge, startX, y, E), -1);
          const bank = assigned.get(k);
          append(items, bank?.k ?? k, { t: port, rate: bank?.rate ?? rate });
          return port;
        };
        for (const [i, k] of pass.entries()) chains.push([source(k, base + i), destination(k, base + i)]);
        // Feeder columns climb left to right in lane order within a machine.
        // Successive gates of one lane stay at least two tiles apart.
        const gateAt = new Map(), lastGate = [];
        for (const m of machines) {
          let off = -1;
          for (const [j, f] of consumed.entries()) if (f.fed.includes(m)) {
            off = Math.max(off + 1, lastGate[j] != null ? lastGate[j] + 2 - m.u : 0);
            if (side && off === m.sz) { gateAt.set(`${m.u},${j}`, m.u - 2); continue; }
            if (off >= m.sz) fail(`${m.s.block} has no free face tile for its ${f.k} feeder`);
            gateAt.set(`${m.u},${j}`, lastGate[j] = m.u + off);
          }
        }
        for (const [j, { k, fed, rate }] of consumed.entries()) {
          const y = laneY(j);
          const points = [source(k, y, rate)];
          for (const [i, m] of fed.entries()) {
            const { u } = m, g = gateAt.get(`${u},${j}`), sideways = g < u;
            // Adjacent unit tiers can bring two gates of one lane within two
            // tiles. A belt joins those; it only ever carries this lane's item.
            const prev = points.at(-1);
            if (i > 0 && Math.abs(X(g) - prev.x) < 2) {
              if (bankedLanes) fail('adjacent gates would narrow a phase bank');
              points.pop();
              occupied.delete(key(prev.x, prev.y)); tiles.delete(key(prev.x, prev.y));
              if (prev.block === PHASE) consumers.splice(consumers.findIndex(c => c.t === prev), 1);
              put('titanium-conveyor', X(g - 1), y, E);
            } else points.push(put(laneBridge, X(g - 1), y, E));
            put('underflow-gate', X(g), y);
            keep(g, y - 1); keep(g - 1, y - 1); keep(g - 1, y + 1);
            if (sideways) {
              for (const dy of [-1, 1]) keep(u - 1, yc + dy);
              chains.push([put(laneBridge, X(g), y + 1, U), put(laneBridge, X(g), yc, E), put(laneBridge, X(u - 1), yc, E)]);
            } else chains.push([put(laneBridge, X(g), y + 1, U), put(laneBridge, X(g), yc - 1, U)]);
            const last = i === fed.length - 1, after = last ? destination(k, y) : true;
            if (after) points.push(put(laneBridge, X(g + 1), y, E));
            else keep(g + 1, y);
            if (last && after) points.push(after);
          }
          for (let i = 0; i < points.length; i += 2) chains.push([points[i], points[i + 1]]);
        }
        const [made] = keys(s.itemOutputs);
        if (made && !s.lane) {
          const rate = s.itemOutputs[made] * s.count;
          if (rate > laneCap + 1e-9) fail(`${made} collection needs ${+rate.toFixed(2)} items/s`);
          const take = machines.map(m => put(laneBridge, X(m.u), topY, E));
          const end = destination(made, topY);
          if (!end) fail(`${made} has no destination`);
          chains.push([...take, end]);
        }
        base = topY + 2 + (w.wet || rows[l.k + 1]?.wet ? 1 : 0);
      }
      for (const points of chains) chain(points);
      laneBox = true;
      }
    }
    const itemFeeds = Object.values(items).flat();
    const itemPorts = new Set(itemFeeds.map(p => p.t));
    for (const { t, rate } of itemFeeds) {
      const [dx, dy] = dirs[t.rot];
      if (occupied.has(key(t.x - dx, t.y - dy))) throw new Error('no room for an item inlet feed');
      if (erekir && !dedicated) t.block = 'armored-duct';
      // An adjacent belt can feed a powered trunk, but not a phase
      // terminal with no onward link. Keep phase inlets on fast feeds.
      const next = occupied.get(key(t.x + dx, t.y + dy));
      const clear = side => !side || itemPorts.has(side) && t.rot === side.rot;
      if (!bankedLanes && t.block === PHASE && rate <= BUS_MAX && next?.block === PHASE && next.config?.point &&
          dx * next.config.point[0] + dy * next.config.point[1] >= 0 &&
          clear(occupied.get(key(t.x - dy, t.y + dx))) && clear(occupied.get(key(t.x + dy, t.y - dx)))) {
        t.block = beltFor(rate);
        t.config = null;
        consumers.splice(consumers.findIndex(c => c.t === t), 1);
      }
    }
    if (erekir && !dedicated) {
      // Resolve the joins with directed ducts. Unlike Serpulo bridges, a
      // duct bridge finds the first other bridge in its direction and a
      // terminal cannot accept adjacent inputs; only jump isolated spans.
      const arrivals = new Map(), bridges = new Map();
      for (const [a, b, r] of nativeLinks) {
        arrivals.set(b, (arrivals.get(b) ?? 0) + 1);
        a.rot = r;
        const [dx, dy] = dirs[r], length = Math.abs(b.x - a.x) + Math.abs(b.y - a.y);
        for (let i = 1; i < length; i++) {
          const x = a.x + dx * i, y = a.y + dy * i;
          if (reserved.has(key(x, y))) throw new Error('no room for a duct across a port');
          put(BRIDGE, x, y, r);
        }
      }
      const BRIDGE_RANGE = 4;
      const besideCrafter = t => dirs.some(([dx, dy]) => occupied.get(key(t.x + dx, t.y + dy))?.size > 1);
      const unambiguous = () => [...bridges].every(([a, b]) => {
        const [dx, dy] = dirs[a.rot];
        for (let i = 1; i <= BRIDGE_RANGE; i++) {
          const t = tiles.get(key(a.x + dx * i, a.y + dy * i));
          if (bridges.has(t)) return t === b;
        }
        return b === null;
      });
      for (const [from, to, r] of nativeLinks) {
        const [dx, dy] = dirs[r], length = Math.abs(to.x - from.x) + Math.abs(to.y - from.y);
        const along = i => tiles.get(key(from.x + dx * i, from.y + dy * i));
        for (let i = 0; i + 3 <= length; i++) {
          const a = along(i), n = Math.min(BRIDGE_RANGE, length - i), b = along(i + n);
          if (!a || !b || besideCrafter(a) || b.rot === (r + 2) % 4 || (arrivals.get(b) ?? 0) > 1 ||
              [a, b].some(t => nativePorts.has(t) || pickups.has(t) || bridges.has(t))) continue;
          bridges.set(a, b); bridges.set(b, null);
          if (!unambiguous()) { bridges.delete(a); bridges.delete(b); continue; }
          a.block = b.block = 'duct-bridge';
          for (let j = i + 1; j < i + n; j++) {
            const k = key(from.x + dx * j, from.y + dy * j);
            occupied.delete(k); tiles.delete(k);
          }
          i += n; // never delete a terminal in a second jump
        }
      }
      for (const t of tiles.values()) if (t.block === BRIDGE && !pickups.has(t)) t.block = 'armored-duct';
      for (const t of tiles.values()) {
        if (t.block !== 'armored-duct' || nativePorts.has(t)) continue;
        const [dx, dy] = dirs[t.rot];
        const back = occupied.get(key(t.x - dx, t.y - dy));
        // A straight run away from machines, other branches, and merges
        // doesn't need armor. Keep armor at turns and junctions.
        if ((back?.block === BRIDGE || back?.block === 'armored-duct') && back.rot === t.rot &&
            !occupied.has(key(t.x - dy, t.y + dx)) && !occupied.has(key(t.x + dy, t.y - dx))) t.block = BRIDGE;
      }
    }
    // Each liquid gets its own directed network. Start with a route from a producer
    // (or an edge inlet) to a consumer, then branch at routers and merge other producers.
    // Route internal pipes first so external supplies can go around them.
    const liquidPorts = {};
    const liquidsInUse = new Set(crafters.flatMap(({ l: { s } }) => [...keys(s.liquidInputs), ...keys(s.liquidOutputs)]));
    const liquidOutputs = crafters.filter(c => keys(c.l.s.liquidOutputs).length);
    const seeds = [];
    for (const l of lines) {
      const c = crafters.find(c => c.l === l);
      for (const res of l.s.seed ?? []) {
        const liquid = !!l.s.liquidInputs[res];
        const amount = liquid ? Math.ceil(Math.min(rate(l.s, res), l.s.liquidCapacity)) :
          Math.max(1, Math.round(rate(l.s, res) * l.s.craftSeconds));
        seeds.push({ t: c.t, res, amount, liquid });
      }
    }
    const adj = (x, y, r) => [x + dirs[r][0], y + dirs[r][1]];
    const circuits = [...liquidsInUse].sort((a, b) => (a in liquids) - (b in liquids)).flatMap(res => {
      const users = crafters.filter(c => c.l.s.liquidInputs[res]);
      const splitExport = Object.hasOwn(liquids, res) && users.some(c => c.l.s.exportLiquid) && users.some(c => c.l.s.internalLiquid);
      const waste = Object.hasOwn(liquids, res) ? liquidOutputs.filter(c => c.l.s.liquidOutputs[res]) : [];
      // Large reconstructors drink in bursts while they hold a payload.
      // Separate their external lines and give each a little headroom above
      // its average draw; a backed-up inlet then accepts only what it uses.
      const splitUnitStages = bankedLanes && Object.hasOwn(liquids, res) &&
        (users.length > 1 || fold && users.length === 1) && users.every(c => c.l.s.unit);
      // Native generator liquid feeds need independent pressure; a full
      // branch to one chamber is not proof that the next chamber gets fuel.
      const splitGenerator = erekir && Object.hasOwn(liquids, res) && users.some(c => c.l.s.generation);
      if (splitExport || splitUnitStages || splitGenerator || waste.length || liquids[res] > PIPE_MAX_EXTERNAL + 1e-9 ||
          Object.hasOwn(liquids, res) && users.some(c => externalPipes(c.l.s, res) > 1)) {
        // Divide an external supply by nearby consumers. The new pipes stay
        // independent: merging them would recreate the original bottleneck.
        // A same-resource byproduct still needs its own drain, not this inlet.
        const groups = waste.length ? [{ sources: waste, sinks: [], outlet: false }] : [];
        const shared = splitGenerator ? users.filter(c => !c.l.s.generation) : users;
        const banks = splitExport ? [shared.filter(c => c.l.s.exportLiquid), shared.filter(c => !c.l.s.exportLiquid)] : [shared];
        if (splitGenerator) banks.push(...users.filter(c => c.l.s.generation).map(c => [c]));
        for (const bank of banks) {
          let group;
          for (const c of bank.sort((a, b) => a.x - b.x || a.y - b.y)) {
            const average = c.l.s.liquidFeed?.[res];
            const rate = splitUnitStages ? Math.min(c.l.s.liquidInputs[res], average * 1.12) : average;
            const pipes = externalPipes(c.l.s, res);
            if (pipes > 1) {
              // One machine drinks more than a pipe carries: give it several
              // separate inlets on different faces.
              for (let i = 0; i < pipes; i++) groups.push({ rate: rate / pipes, sinks: [c], sources: [] });
              continue;
            }
            if (!group || splitUnitStages || group.rate + rate > PIPE_MAX_EXTERNAL + 1e-9) {
              group = { rate: 0, sinks: [], sources: [] }; groups.push(group);
            }
            group.rate += rate;
            group.sinks.push(c);
          }
        }
        return groups.map(g => [res, null, g]);
      }
      const exportedByproducts = liquidOutputs.filter(c => c.l.s.exportLiquid && c.l.s.exportLiquid !== res && c.l.s.liquidOutputs[res]);
      if (exportedByproducts.length) {
        return [exportedByproducts, liquidOutputs.filter(c => c.l.s.liquidOutputs[res] && !exportedByproducts.includes(c))]
          .filter(sources => sources.length).map(sources => [res, null, {
            sources, sinks: [], outlet: sources.some(c => c.l.s.exportOutputs?.includes(res))
          }]);
      }
      return liquidOutputs.some(c => c.l.s.exportLiquid === res) ? [[res, false], [res, true]] : [[res, null]];
    });
    const pipeBridges = new Map();
    const isolatedPipes = new Map();
    // For native liquid jumps, track the game-selected link across *all*
    // circuits, so a later bridge can't intercept water or either gas.
    const bridgeFits = pairs => {
      const candidate = new Map(pipeBridges);
      for (const pair of pairs) {
        for (const end of pair) {
          candidate.set(key(end.x, end.y), end);
        }
      }
      return [...candidate.values()].every(({ x, y, rot, to }) => {
        const [dx, dy] = dirs[rot];
        for (let i = 1; i <= 4; i++) {
          const other = candidate.get(key(x + dx * i, y + dy * i));
          if (other) return other.x === to?.x && other.y === to?.y;
        }
        return !to;
      });
    };
    for (const [res, exportOnly, group] of circuits) {
      const sources = group?.sources ?? liquidOutputs.filter(c => c.l.s.liquidOutputs[res] &&
        (exportOnly === null || (c.l.s.exportLiquid === res) === exportOnly));
      const sinks = group?.sinks ?? (exportOnly ? [] : crafters.filter(c => c.l.s.liquidInputs[res]));
      const sourceSet = new Set(sources);
      const foreign = new Map(liquidOutputs.map(c => [c.t, keys(c.l.s.liquidOutputs)
        .filter(k => k !== res || !sourceSet.has(c)).map(k => c.l.s.liquidDirs[k])]));
      const neighbours = (x, y) => dirs.map((_, r) => occupied.get(key(...adj(x, y, r))));
      const exposed = (x, y, ignore = null) => neighbours(x, y).some((t, r) =>
        t !== ignore && foreign.get(t)?.some(d => d == null || d === (r + 2) % 4));
      const network = new Map();
      const canBranch = p => !p.outlet && !p.bridge && !p.collector && !exposed(p.x, p.y) &&
        neighbours(p.x, p.y).every(t => t?.block !== PIPE) && (!erekir || !p.inlet && !p.source &&
          [...p.out].every(r => {
            const child = network.get(key(...adj(p.x, p.y, r)));
            return !child || child.out.has(r) || child.bridge;
          }));
      const open = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y)) &&
        neighbours(x, y).every(t => t?.block !== router && isolatedPipes.get(t) !== res);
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
        return (!erekir || (p.r % 2 === 0 ? p.y === c.y : p.x === c.x)) &&
          (dir == null ? !keys(c.l.s.liquidInputs).length || p.y === c.l.topY : p.r === (dir + 2) % 4);
      }).map(p => erekir ? { ...p, r: (p.r + 2) % 4, source: true } : p);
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
      const pathContains = (p, x, y) => {
        for (; p && !p.out; p = p.prev) if (p.x === x && p.y === y) return true;
        return false;
      };
      const route = (starts, goals, branchLater = false) => {
        for (const [margin, allowJump] of erekir ? [[0, true], [1, true], [3, true], [3, false], [5, false]] :
          [[0, false], [1, false], [3, false]]) {
          const box = bounds(margin), [x0, x1, y0, y1] = box;
          const ok = (x, y) => x >= x0 && x <= x1 && y >= y0 && y <= y1 && open(x, y) && !network.has(key(x, y));
          const queue = [], seen = new Set();
          const add = (p, prev = null, from = null) => {
            const k = erekir ? [p.x, p.y, from, p.jump ?? 0, p.inlet || p.source ? p.r : ''].join(',') : key(p.x, p.y);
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
            const forced = (p.inlet || p.source) ? p.r : erekir && p.prev?.out ? p.from : null;
            if (end && (!erekir || !p.inlet || sinks.length === 1) && (!end.outlet || !p.jump) && (p.incoming == null || end.r !== (p.incoming + 2) % 4) &&
                (p.from == null || end.r !== (p.from + 2) % 4) && (forced == null || forced === end.r)) {
              const pairs = [];
              let direction = end.r, branchable = false;
              for (let q = p; q && !q.out; q = q.prev) {
                // A shared inlet must leave at least one point where a router
                // can feed onward without reversing a conduit or mixing circuits.
                if (!q.inlet && !q.source && !q.jump && q.from === direction &&
                    !exposed(q.x, q.y) && neighbours(q.x, q.y).every(t => t?.block !== PIPE)) branchable = true;
                if (allowJump && q.jump) pairs.push([
                  { x: q.prev.x, y: q.prev.y, rot: q.from, to: q },
                  { x: q.x, y: q.y, rot: direction }
                ]);
                direction = q.from;
              }
              if (branchLater && !branchable || pairs.length && !bridgeFits(pairs)) continue;
              for (const pair of pairs) for (const b of pair) pipeBridges.set(key(b.x, b.y), b);
              let rot = end.r;
              if (end.outlet) p.outlet = true;
              for (;;) {
                if (p.out) { p.out.add(rot); break; }
                p.out = new Set([rot]); network.set(key(p.x, p.y), p);
                if (pipeBridges.has(key(p.x, p.y))) p.bridge = true;
                if (p.inlet) reserved.add(key(...adj(p.x, p.y, (rot + 2) % 4)));
                if (p.outlet) reserved.add(key(...adj(p.x, p.y, rot)));
                if (!p.prev) break;
                rot = p.from; p = p.prev;
              }
              return;
            }
            if (exposed(p.x, p.y)) continue; // only a terminal pipe may touch another liquid producer
            for (const [r, [dx, dy]] of dirs.entries()) {
              if (forced != null && r !== forced || p.incoming != null && r === (p.incoming + 2) % 4) continue;
              const x = p.x + dx, y = p.y + dy;
              if (ok(x, y) && (!erekir || !pathContains(p, x, y))) add({ x, y }, p, r);
              // Directional reinforced bridges span 2–4 tiles. Only jump an
              // obstruction and leave inlets, branch points and outlets on pipe.
              if (allowJump && !p.jump && !p.inlet && occupied.has(key(x, y))) {
                for (let n = 2; n <= 4; n++) {
                  const bx = p.x + dx * n, by = p.y + dy * n;
                  if (ok(bx, by) && !exposed(bx, by) && !pathContains(p, bx, by)) {
                    add({ x: bx, y: by, jump: n }, p, r);
                  }
                }
              }
            }
          }
        }
        throw new Error(`no conduit route for ${res}`);
      };
      const outlet = exportOnly !== false && group?.outlet !== false && products[res]?.kind === 'liquid';
      const reject = sources.length && !outlet && !sinks.length;
      const sinksToRoute = sinks.map(c => () => face(c).filter(p => !exposed(p.x, p.y, c.t)));
      if (outlet || reject) sinksToRoute.push(box => ports(box).filter(p => !exposed(p.x, p.y)).map(p => ({ ...p, outlet: true })));
      let from = sources.length ? () => outputFace(sources[0]).filter(p => !exposed(p.x, p.y)) :
        box => ports(box).filter(p => !exposed(p.x, p.y) && (sinksToRoute.length === 1 ||
          neighbours(p.x, p.y).every(t => t?.block !== PIPE))).map(p => ({ ...p, r: (p.r + 2) % 4, inlet: true }));
      // Merge directional outputs from a repeated row before branching to
      // consumers. Merging into arbitrary downstream branches can leave one
      // crafter's branch saturated while another starves, even at exact feed.
      // Each gas gets a separate trunk a tile outside its output faces.
      let collected = false;
      if (erekir && sources.length > 1) {
        const faces = sources.map(c => outputFace(c)[0]);
        if (faces.every(p => p && p.y === faces[0].y && p.r === faces[0].r) && faces[0].r % 2 === 1) {
          const { y: fy, r } = faces[0], y = fy + dirs[r][1];
          const min = Math.min(...faces.map(p => p.x)), max = Math.max(...faces.map(p => p.x));
          const across = !sinks.length || sinks[0].x > (min + max) / 2 ? R : L;
          const x = across === R ? max + 1 : min - 1;
          const trunk = Array.from({ length: max - min + 1 }, (_, i) => ({ x: min + i, y }));
          if ([...faces, ...trunk, { x, y }].every(p => open(p.x, p.y) && !exposed(p.x, p.y))) {
            for (const [points, dir] of [[faces, r], [trunk, across]]) for (const p of points) {
              network.set(key(p.x, p.y), { ...p, collector: true, out: new Set([dir]) });
            }
            from = () => [{ x, y, incoming: across }];
            collected = true;
          }
        }
      }
      if (erekir && sources.length > 1 && sinks.length && !collected) throw new Error(`no conduit route for ${res} before its branches`);
      for (const [i, goal] of sinksToRoute.entries()) {
        const faces = goal(bounds(0));
        if (faces.some(p => network.get(key(p.x, p.y))?.out.has(p.r))) continue;
        // Adjacent reconstructors can share a router directly between their
        // exposed corners without routing a conduit around the entire lane.
        if (sinks[i]?.l.s.unit) {
          const face = faces.find(p => {
            const pipe = network.get(key(p.x, p.y));
            return pipe && canBranch(pipe);
          });
          if (face) {
            network.get(key(face.x, face.y)).out.add(face.r);
            continue;
          }
        }
        route(network.size && !(collected && i === 0) ? () => network.values() : from, goal,
          erekir && !network.size && !sources.length && sinks.length > 1);
      }
      for (const c of collected ? [] : sources.slice(1)) {
        if (outputFace(c).some(p => {
          const t = network.get(key(p.x, p.y));
          return t && !t.bridge && (erekir ? t.out.has(p.r) || t.out.size > 1 : !t.out.has(p.r));
        })) continue;
        route(() => outputFace(c).filter(p => !exposed(p.x, p.y)), () => [...network.values()].filter(p => !p.bridge).flatMap(p => dirs.flatMap((_, r) =>
          p.out.has(r) ? [] : [{ x: p.x + dirs[r][0], y: p.y + dirs[r][1], r: (r + 2) % 4 }])));
      }
      for (const p of network.values()) {
        const t = put(p.bridge ? 'reinforced-bridge-conduit' : p.out.size > 1 ? router : PIPE, p.x, p.y, p.out.values().next().value);
        if (group) isolatedPipes.set(t, res);
        if (p.inlet) append(liquidPorts, res, { t: reserve(t, -1), rate: group?.rate ?? liquids[res] });
        if (p.outlet) {
          reserve(t, 1);
          if (outlet) outs[res] = { t };
          else byproducts.push({ t, res: [res], liquid: true });
        }
        for (const seed of seeds) if (seed.liquid && seed.res === res && [...p.out].some(r => occupied.get(key(...adj(p.x, p.y, r))) === seed.t)) seed.mark = t;
      }
    }
    const boostTargets = crafters.filter(c => c.l.s.boost > 1);
    const boosters = [];
    // Fuel made inside the factory leaves its product outlet through an
    // overflow gate: projectors fill first, and only the surplus reaches OUT.
    const internal = new Set(keys(overdrive?.internal ?? {}).filter(res => overdrive.fuel[res] && outs[res]));
    const fuelSpots = {}, planned = new Set(), fuelRoutes = {};
    const shareFuel = bankedLanes;
    if (boostTargets.length) {
      if (!overdrive || erekir) throw new Error('overdrive is not buildable with this layout');
      const { block, size, range, fuel } = overdrive;
      const fuels = Object.entries(fuel);
      const offset = t => (t.size - 1) / 2 - lo(t);
      const distance = (a, b) => Math.hypot(a.x + offset(a) - b.x - offset(b), a.y + offset(a) - b.y - offset(b));
      const uncovered = new Set(boostTargets.map(c => c.t));
      const clear = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y));
      const dumpsItems = t => !!t && ((t.block === SERPULO_BRIDGE || t.block === PHASE) && !t.config?.point ||
        /^(?:overflow|underflow)-gate$/.test(t.block) && (internal.size > 0 || shareFuel) || crafters.some(c => c.t === t && keys(c.l.s.itemOutputs).length));
      // A projector takes phase fabric (a dome silicon too) even when it isn't
      // configured as fuel, so keep every block that could deliver one away.
      const accepted = new Set([...keys(fuel), 'phase-fabric', ...(block === 'overdrive-dome' ? ['silicon'] : [])]);
      const spillsFuel = (t, dir) => {
        if (!t) return false;
        if ((t.block === SERPULO_BRIDGE || t.block === PHASE) && !t.config?.point) return true;
        if (/gate$|sorter$/.test(t.block)) return true;
        if (/conveyor$/.test(t.block) && t.rot === (dir + 2) % 4) return true;
        return crafters.some(c => c.t === t && [...accepted].some(res => c.l.s.itemOutputs[res]));
      };
      // Anything that could push items into a belt at (x, y): routers, filters,
      // gates, bridge ends, item crafters, belts that point at it, or a
      // planned fuel gate.
      const pushesInto = (k, x, y) => {
        if (planned.has(k)) return true;
        const q = occupied.get(k);
        if (!q) return false;
        if (/^(?:sorter|inverted-sorter|overflow-gate|underflow-gate|router|distributor|unloader)$/.test(q.block)) return true;
        if (q.block === 'conveyor' || q.block === 'titanium-conveyor') return q.x + dirs[q.rot][0] === x && q.y + dirs[q.rot][1] === y;
        return dumpsItems(q);
      };
      const quiet = (x, y, except = []) => dirs.every(([ex, ey]) => {
        const k = key(x + ex, y + ey);
        return except.includes(k) || !pushesInto(k, x, y);
      });
      // Split each internal fuel off its product outlet before placing
      // projectors, so they keep clear of the junction. An underflow gate
      // serves the fuel line on its sides first and passes the rest straight on.
      for (const res of internal) {
        const o = outs[res].t, [dx, dy] = dirs[o.rot], sx = o.x + dx, sy = o.y + dy, sk = key(sx, sy);
        const rate = (products[res]?.rate ?? 0) + overdrive.internal[res];
        const sides = [o.rot + 1, o.rot + 3].map(r => [sx + dirs[r % 4][0], sy + dirs[r % 4][1]]);
        if (rate > BUS_MAX + 1e-9 || occupied.has(sk) || [1, 2, 3].some(d => !clear(sx + d * dx, sy + d * dy)) ||
            sides.some(([a, b]) => occupied.has(key(a, b))) || !quiet(sx + dx, sy + dy, [sk])) {
          throw new Error(`no room for the ${res} overdrive fuel tap`);
        }
        put('underflow-gate', sx, sy);
        const out = reserve(put(beltFor(rate), sx + dx, sy + dy, o.rot), 1);
        reserved.add(key(sx + 3 * dx, sy + 3 * dy));
        for (const [a, b] of sides) reserved.add(key(a, b));
        for (const d of dedicatedOuts) if (d.t === o) d.t = out;
        outs[res] = { t: out };
        fuelRoutes[res] = { from: sk, starts: sides };
      }
      while (uncovered.size) {
        const all = [...tiles.values()];
        const x0 = Math.min(...all.map(t => t.x - lo(t))), y0 = Math.min(...all.map(t => t.y - lo(t)));
        const x1 = Math.max(...all.map(t => t.x + hi(t))), y1 = Math.max(...all.map(t => t.y + hi(t)));
        const margin = size + 1;
        let best;
        for (let y = y0 - margin; y <= y1 + margin; y++) for (let x = x0 - margin; x <= x1 + margin; x++) {
          const t = { x, y, size };
          const xl = x - lo(t), xr = x + hi(t), yb = y - lo(t), yt = y + hi(t);
          const area = (Math.max(x1, xr) - Math.min(x0, xl) + 1) * (Math.max(y1, yt) - Math.min(y0, yb) + 1);
          const cover = [...uncovered].filter(c => distance(t, c) <= range - .25);
          if (!cover.length || best && (cover.length < best.cover.length || cover.length === best.cover.length && area > best.area)) continue;
          let fits = true;
          for (let i = xl; i <= xr; i++) for (let j = yb; j <= yt; j++) if (!clear(i, j)) fits = false;
          if (!fits) continue;
          const faces = [];
          for (let i = xl; i <= xr; i++) faces.push([i, yb - 1, 3], [i, yt + 1, U]);
          for (let j = yb; j <= yt; j++) faces.push([xl - 1, j, L], [xr + 1, j, R]);
          if (faces.some(([i, j, dir]) => spillsFuel(occupied.get(key(i, j)), dir))) continue;
          const ports = faces.filter(([i, j, dir]) => {
            const [dx, dy] = dirs[dir];
            return clear(i, j) && clear(i + dx, j + dy) &&
              !occupied.has(key(i - dy, j + dx)) && !occupied.has(key(i + dy, j - dx)) &&
              // Neither the fuel belt nor the tile its supply attaches to may
              // touch a block that dumps items (it would clog the fuel feed).
              ![[i, j], [i + dx, j + dy]].some(([a, b]) => dirs.some(([ex, ey]) => dumpsItems(occupied.get(key(a + ex, b + ey)))));
          }).sort(([a, b], [c, d]) =>
            (a < x0 || a > x1 || b < y0 || b > y1) - (c < x0 || c > x1 || d < y0 || d > y1));
          // An internal fuel gate needs a free side for the next projector's
          // line, and gates must not spill into each other's lines.
          const picked = [];
          for (const [res] of fuels) {
            const tap = fuelRoutes[res]?.starts[0];
            const near = tap ? [...ports].sort((a, b) => Math.abs(a[0] - tap[0]) + Math.abs(a[1] - tap[1]) - Math.abs(b[0] - tap[0]) - Math.abs(b[1] - tap[1])) : ports;
            const p = near.find(q => {
              const [i, j, dir] = q;
              return !picked.includes(q) && (!internal.size && !shareFuel || picked.every(([a, b]) => Math.max(Math.abs(a - i), Math.abs(b - j)) >= 3)) &&
              (!internal.has(res) && !shareFuel || (() => {
                const [dx, dy] = dirs[dir];
                return quiet(i, j) && quiet(i + dx, j + dy) &&
                  [[i - dy, j + dx], [i + dy, j - dx]].some(([a, b]) => clear(a, b) && quiet(a, b, [key(i, j)]));
              })());
            });
            if (!p) break;
            picked.push(p);
          }
          if (picked.length < fuels.length) continue;
          const dist = sum(cover.map(c => distance(t, c)));
          const fuelDist = sum(picked.map(([x, y], i) => {
            const starts = fuelRoutes[fuels[i][0]]?.starts;
            return starts ? Math.min(...starts.map(([a, b]) => Math.abs(x - a) + Math.abs(y - b))) : 0;
          }));
          if (!best || cover.length > best.cover.length || area < best.area ||
              area === best.area && (fuelNear ? fuelDist < best.fuelDist || fuelDist === best.fuelDist && dist < best.dist : dist < best.dist))
            best = { t, cover, area, ports: picked, dist, fuelDist };
        }
        if (!best) throw new Error(`no room for ${block} and its fuel feeds within overdrive range`);
        const { x, y } = best.t;
        const t = put(block, x, y, 0, null, size);
        const booster = { t, feeds: [] };
        boosters.push(booster);
        consumers.push({ x, y, sz: size, t });
        for (const c of best.cover) uncovered.delete(c);
        for (const [i, [res, burn]] of fuels.entries()) {
          const [x, y, dir] = best.ports[i];
          if (internal.has(res) || shareFuel) {
            const [dx, dy] = dirs[dir];
            const spot = { x, y, dir, booster, entry: [x + dx, y + dy], sides: [[x - dy, y + dx], [x + dy, y - dx]] };
            for (const p of [[x, y], spot.entry, ...spot.sides]) reserved.add(key(...p));
            planned.add(key(x, y));
            append(fuelSpots, res, spot);
            booster.feeds.push(spot);
            continue;
          }
          // Allow a small buffer to build after startup instead of dropping
          // the boost between deliveries of the last item in each batch.
          const rate = burn * 1.1;
          const feed = reserve(put(beltFor(rate), x, y, (dir + 2) % 4), -1);
          append(items, res, { rate, t: feed });
          booster.feeds.push(feed);
        }
      }
      if (shareFuel) for (const [res, burn] of fuels) {
        if (internal.has(res)) continue;
        const spots = fuelSpots[res], source = spots.shift();
        const gate = spots.length > 0;
        const t = put(gate ? 'overflow-gate' : 'conveyor', source.x, source.y, (source.dir + 2) % 4);
        planned.delete(key(source.x, source.y));
        source.booster.feeds[source.booster.feeds.indexOf(source)] = t;
        append(items, res, { t, rate: burn * 1.1 * (spots.length + 1) });
        if (gate) fuelRoutes[res] = { from: key(source.x, source.y), starts: source.sides };
      }
      // Chain each fuel through its projectors: a belt to the nearest one,
      // then onward from that gate's free side. The last one just backs up.
      const all = [...tiles.values()];
      const bx0 = Math.min(...all.map(t => t.x - lo(t))) - 8, by0 = Math.min(...all.map(t => t.y - lo(t))) - 8;
      const bx1 = Math.max(...all.map(t => t.x + hi(t))) + 8, by1 = Math.max(...all.map(t => t.y + hi(t))) + 8;
      // Keep fuel lines a tile clear of each port, so a supply belt can turn.
      const lanes = new Set();
      const lane = (t, dir) => { for (let d = 1; d <= 2; d++) lanes.add(key(t.x + d * dirs[dir][0], t.y + d * dirs[dir][1])); };
      for (const { t } of [...Object.values(items), ...Object.values(liquidPorts)].flat()) lane(t, (t.rot + 2) % 4);
      for (const t of [...Object.values(outs).map(o => o.t), ...dedicatedOuts.map(o => o.t), excess, ...byproducts.map(b => b.t)]) {
        if (t && !t.unitConfig && t.size === 1) lane(t, t.rot);
      }
      const routeFuel = res => {
        let { from, starts } = fuelRoutes[res];
        const left = [...fuelSpots[res] ?? []];
        while (left.length) {
          const goals = new Map(left.map(s => [key(...s.entry), s]));
          const ok = (x, y, first) => {
            const k = key(x, y);
            if (x < bx0 || x > bx1 || y < by0 || y > by1 || occupied.has(k) || lanes.has(k)) return false;
            if (reserved.has(k) && !goals.has(k) && !first) return false;
            return quiet(x, y, [...(first ? [from] : []), ...(goals.has(k) ? [key(goals.get(k).x, goals.get(k).y)] : [])]);
          };
          // Cheapest route by belt length. A bridge hop (2–4 tiles) costs more
          // than a belt but crosses other lines; its exit dumps only forward, so
          // both exit sides must stay empty.
          const empty = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y)) && !lanes.has(key(x, y)) && !planned.has(key(x, y));
          const prev = new Map(), cost = new Map(), queue = [];
          const push = (x, y, c, from) => {
            const k = key(x, y);
            if (cost.has(k) && cost.get(k) <= c) return;
            cost.set(k, c); prev.set(k, from); queue.push([c, x, y]);
          };
          for (const [x, y] of starts) if (ok(x, y, true)) push(x, y, 0, null);
          let end = null;
          while (queue.length) {
            queue.sort((a, b) => b[0] - a[0]);
            const [c, x, y] = queue.pop();
            if (c > cost.get(key(x, y))) continue;
            if (goals.has(key(x, y))) { end = [x, y]; break; }
            for (const [d, [dx, dy]] of dirs.entries()) {
              if (ok(x + dx, y + dy, false)) push(x + dx, y + dy, c + 1, { at: [x, y] });
              for (let k = 2; k <= 4; k++) {
                const bx = x + k * dx, by = y + k * dy;
                if (!empty(bx, by) || !empty(bx - dy, by + dx) || !empty(bx + dy, by - dx) || !ok(bx + dx, by + dy, false)) continue;
                push(bx + dx, by + dy, c + 4 + k, { at: [x, y], hop: [bx, by], d });
              }
            }
          }
          const fail = () => { throw new Error(`no room for the ${res} overdrive fuel route`); };
          if (!end) fail();
          const spot = goals.get(key(...end));
          left.splice(left.indexOf(spot), 1);
          const path = [];
          for (let p = end, step = null; p; step = prev.get(key(...p)), p = step?.at) path.unshift({ at: p, via: prev.get(key(...p)) });
          // A hop's exit and its empty sides must not reappear elsewhere on the route.
          const claimed = path.flatMap(({ at, via }) => [at, ...(via?.hop ? [via.hop,
            [via.hop[0] - dirs[via.d][1], via.hop[1] + dirs[via.d][0]], [via.hop[0] + dirs[via.d][1], via.hop[1] - dirs[via.d][0]]] : [])]);
          if (new Set(claimed.map(p => key(...p))).size < claimed.length) fail();
          path.forEach(({ at: [x, y] }, i) => {
            const nextStep = path[i + 1];
            if (nextStep?.via.hop) {
              const [bx, by] = nextStep.via.hop, d = nextStep.via.d;
              put(SERPULO_BRIDGE, x, y, d, { point: [bx - x, by - y] });
              put(SERPULO_BRIDGE, bx, by, d);
              reserved.add(key(bx - dirs[d][1], by + dirs[d][0])); reserved.add(key(bx + dirs[d][1], by - dirs[d][0]));
              return;
            }
            const next = nextStep?.at ?? [spot.x, spot.y];
            put('conveyor', x, y, dirs.findIndex(([dx, dy]) => x + dx === next[0] && y + dy === next[1]));
          });
          const gate = left.length > 0;
          const t = put(gate ? 'overflow-gate' : 'conveyor', spot.x, spot.y, gate ? 0 : (spot.dir + 2) % 4);
          planned.delete(key(spot.x, spot.y));
          spot.booster.feeds[spot.booster.feeds.indexOf(spot)] = t;
          from = key(spot.x, spot.y);
          starts = spot.sides;
        }
      };
      // One fuel's line can wall off another's, so try each order before giving up.
      const fuelOrder = keys(fuelRoutes);
      const orders = fuelOrder.length > 1 ? [fuelOrder, [...fuelOrder].reverse()] : [fuelOrder];
      for (const [i, order] of orders.entries()) {
        const saved = [new Map(tiles), new Map(occupied), new Set(planned), boosters.map(b => [...b.feeds]), new Set(reserved)];
        try {
          order.forEach(routeFuel);
          break;
        } catch (err) {
          if (i === orders.length - 1 || !/overdrive fuel route/.test(err.message)) throw err;
          for (const [m, copy] of [[tiles, saved[0]], [occupied, saved[1]]]) { m.clear(); for (const [k, v] of copy) m.set(k, v); }
          planned.clear(); for (const k of saved[2]) planned.add(k);
          reserved.clear(); for (const k of saved[4]) reserved.add(k);
          boosters.forEach((b, j) => { b.feeds = saved[3][j]; });
        }
      }
    }
    // ---- power ----
    // circle (node laser) vs building hitbox, like PowerNode.overlaps
    const reach = (n, b) => {
      const o = (b.sz - 1) / 2 - Math.floor((b.sz - 1) / 2), h = b.sz / 2;
      const dx = Math.max(0, Math.abs(n.x - (b.x + o)) - h), dy = Math.max(0, Math.abs(n.y - (b.y + o)) - h);
      return dx * dx + dy * dy <= RANGE * RANGE;
    };
    // ---- compaction ----
    // Remove whole rows and columns that hold only empty tiles, straight
    // transport along the removed axis, or pass-through bridge relays. Refuse
    // a removal that would make any new contact between blocks (except
    // crafters that cannot exchange anything), move a reserved port tile,
    // overstretch a bridge or change which bridge a directional bridge finds.
    // Power is placed afterwards, in the space that remains.
    const bridgeRange = { [SERPULO_BRIDGE]: 4, [PHASE]: 12 };
    const STRAIGHT = new Set(['conveyor', 'titanium-conveyor', 'duct', 'armored-duct', SERPULO_PIPE, 'reinforced-conduit']);
    const scanned = new Set(['duct-bridge', 'reinforced-bridge-conduit']);
    const fixed = new Set([...Object.values(items).flat(), ...Object.values(liquidPorts).flat(),
      ...Object.values(outs), ...dedicatedOuts, ...byproducts, ...seeds].map(p => p.t).filter(Boolean));
    if (excess) fixed.add(excess);
    for (const b of boosters) for (const f of b.feeds) fixed.add(f);
    const recipeOf = new Map(crafters.map(c => [c.t, c.l.s]));
    const exchanges = (a, b) => keys(a.itemOutputs).some(k => Object.hasOwn(b.inputs, k)) ||
      keys(a.liquidOutputs).some(k => Object.hasOwn(b.liquidInputs, k));
    const LIQUID = new Set([SERPULO_PIPE, 'reinforced-conduit', router, 'reinforced-bridge-conduit']);
    // What a block can push into a neighbour: a linked item bridge only
    // sends along its link, a conduit only moves liquids, and a crafter only
    // its own outputs. A reserved tile stands for the player's connection.
    const kind = t => t.pseudo ? 'port' : recipeOf.has(t) ? recipeOf.get(t).unit ? 'unit' : 'crafter' :
      bridgeRange[t.block] && t.config?.point ? 'linked' : LIQUID.has(t.block) ? 'liquid' : 'other';
    const pushes = (a, b) => {
      const ka = kind(a), kb = kind(b);
      if (ka === 'linked' || kb === 'unit' && ka === 'liquid') return false;
      if (ka === 'port') return kb !== 'linked' && kb !== 'port';
      if (ka === 'liquid') return kb !== 'linked' && kb !== 'other' || kb === 'other' && LIQUID.has(b.block);
      if (ka === 'crafter') {
        const r = recipeOf.get(a);
        if (kb === 'crafter') return exchanges(r, recipeOf.get(b));
        if (kb === 'liquid') return keys(r.liquidOutputs).length > 0;
        if (kb === 'linked') return keys(r.itemOutputs).length > 0;
        return true;
      }
      return kb !== 'liquid';
    };
    const inert = (a, b) => kind(a) !== 'unit' && kind(b) !== 'unit' && !pushes(a, b) && !pushes(b, a);
    const marks = Object.values(outs).map(o => o.mark).filter(Boolean);
    const snapshot = () => ({ tiles: [...tiles.values()].map(t => [t, t.x, t.y, t.config]), reserved: [...reserved],
      marks: marks.map(m => [m, m.x, m.y]), consumers: [...consumers] });
    const rebuild = list => {
      tiles.clear(); occupied.clear();
      for (const t of list) {
        tiles.set(key(t.x, t.y), t);
        for (let a = t.x - lo(t); a <= t.x + hi(t); a++) for (let b = t.y - lo(t); b <= t.y + hi(t); b++) occupied.set(key(a, b), t);
      }
    };
    const restore = snap => {
      for (const [t, x, y, config] of snap.tiles) Object.assign(t, { x, y, config });
      rebuild(snap.tiles.map(([t]) => t));
      reserved.clear(); for (const k of snap.reserved) reserved.add(k);
      for (const [m, x, y] of snap.marks) Object.assign(m, { x, y });
      consumers.splice(0, consumers.length, ...snap.consumers);
    };
    const pairsOf = cells => {
      const pairs = new Set();
      for (const [k, a] of cells) {
        const [x, y] = k.split(',').map(Number);
        for (const [dx, dy] of [dirs[R], dirs[U]]) {
          const b = cells.get(key(x + dx, y + dy));
          if (b && b !== a) pairs.add(a.id < b.id ? `${a.id}|${b.id}` : `${b.id}|${a.id}`);
        }
      }
      return pairs;
    };
    let ids = 0;
    const removeLine = (axis, line) => {
      const along = axis === 'y' ? 1 : 0; // coordinate index being removed
      const pos = t => along ? t.y : t.x;
      const all = [...tiles.values()];
      for (const t of all) t.id ??= ++ids;
      const removed = new Set(), allowed = new Set(), relink = new Map();
      const incoming = new Map();
      for (const t of all) if (t.config?.point) {
        const to = tiles.get(key(t.x + t.config.point[0], t.y + t.config.point[1]));
        if (to) (incoming.get(to) ?? incoming.set(to, []).get(to)).push(t);
      }
      const pairKey = (a, b) => a.id < b.id ? `${a.id}|${b.id}` : `${b.id}|${a.id}`;
      for (const k of reserved) if (Number(k.split(',')[along]) === line) return false;
      for (const t of all) {
        if (pos(t) - lo(t) > line || pos(t) + hi(t) < line) continue;
        if (t.size > 1 || fixed.has(t)) return false;
        const [dx, dy] = dirs[t.rot];
        if (STRAIGHT.has(t.block) && (along ? dy : dx) !== 0) {
          const behind = occupied.get(key(t.x - dx, t.y - dy)), front = occupied.get(key(t.x + dx, t.y + dy));
          if (!behind || !front || STRAIGHT.has(behind.block) && behind.rot !== t.rot) return false;
          removed.add(t); allowed.add(pairKey(behind, front));
          continue;
        }
        const range = bridgeRange[t.block], from = incoming.get(t);
        if (range && t.config?.point && (along ? !t.config.point[0] : !t.config.point[1]) && from?.length === 1 &&
            (along ? !from[0].config.point[0] : !from[0].config.point[1])) {
          const next = tiles.get(key(t.x + t.config.point[0], t.y + t.config.point[1]));
          const prev = from[0];
          if (!next || Math.sign(pos(next) - pos(t)) !== Math.sign(pos(t) - pos(prev)) ||
              Math.abs(pos(next) - pos(prev)) - 1 > range) return false;
          if (dirs.some(([ex, ey]) => {
            const n = occupied.get(key(t.x + ex, t.y + ey));
            return n && n !== prev && n !== next;
          })) return false;
          removed.add(t); relink.set(prev, next);
          if (Math.abs(pos(next) - pos(prev)) === 2) allowed.add(pairKey(prev, next));
          continue;
        }
        return false;
      }
      const shift = v => v > line ? v - 1 : v;
      const moved = t => along ? [t.x, shift(t.y)] : [shift(t.x), t.y];
      const cellsBefore = new Map(), cellsAfter = new Map();
      for (const k of reserved) {
        const [x, y] = k.split(',').map(Number), cell = { id: `r${k}`, pseudo: true };
        cellsBefore.set(k, cell);
        cellsAfter.set(key(...moved({ x, y })), cell);
      }
      for (const [k, t] of occupied) {
        if (removed.has(t)) continue;
        cellsBefore.set(k, t);
        const [x, y] = k.split(',').map(Number);
        cellsAfter.set(key(...moved({ x, y })), t);
      }
      const before = pairsOf(cellsBefore), byId = new Map(all.map(t => [String(t.id), t]));
      for (const p of pairsOf(cellsAfter)) {
        if (before.has(p) || allowed.has(p)) continue;
        const [a, b] = p.split('|');
        const ta = byId.get(a) ?? (a[0] === 'r' && { pseudo: true }), tb = byId.get(b) ?? (b[0] === 'r' && { pseudo: true });
        if (!ta || !tb || !inert(ta, tb)) return false;
      }
      // Item bridges keep explicit links; each must stay aligned and in range.
      const after = new Map(all.filter(t => !removed.has(t)).map(t => [t, moved(t)]));
      for (const [t, [x, y]] of after) if (t.config?.point) {
        let to = tiles.get(key(t.x + t.config.point[0], t.y + t.config.point[1]));
        if (relink.has(t)) to = relink.get(t);
        const [tx, ty] = after.get(to) ?? [];
        if (tx == null) return false;
        const d = Math.abs(tx - x) + Math.abs(ty - y);
        if (tx !== x && ty !== y || d < 1 || d > bridgeRange[t.block]) return false;
      }
      // Directional bridges link to the first matching bridge in range.
      const byCell = new Map([...after].map(([t, p]) => [key(...p), t]));
      const target = (t, [x, y], cells) => {
        const [dx, dy] = dirs[t.rot];
        for (let i = 1; i <= 4; i++) {
          const o = cells.get(key(x + dx * i, y + dy * i));
          if (o?.block === t.block) return o;
        }
        return null;
      };
      for (const [t, p] of after) if (scanned.has(t.block) && target(t, p, byCell) !== target(t, [t.x, t.y], tiles)) return false;
      const targets = new Map([...after.keys()].filter(t => t.config?.point).map(t =>
        [t, relink.get(t) ?? tiles.get(key(t.x + t.config.point[0], t.y + t.config.point[1]))]));
      for (const [t, [x, y]] of after) { t.x = x; t.y = y; }
      for (const [t, to] of targets) t.config = { ...t.config, point: [to.x - t.x, to.y - t.y] };
      for (const m of marks) [m.x, m.y] = moved(m);
      const kept = [...reserved].map(k => key(...moved(Object.fromEntries(k.split(',').map((v, i) => [i ? 'y' : 'x', Number(v)])))));
      reserved.clear(); for (const k of kept) reserved.add(k);
      rebuild([...after.keys()]);
      for (let i = consumers.length - 1; i >= 0; i--) if (removed.has(consumers[i].t)) consumers.splice(i, 1);
      return true;
    };
    // Slide every block towards the origin along one axis, as far as the
    // links allow (a 1-D constraint compaction). Blocks that act on each
    // other through contact keep their exact offset, so belts, sorters,
    // pipes and pickups still meet the same sides. Other blocks keep their
    // order and a free tile between them, unless they cannot pass anything
    // to each other. Item bridges stay aligned and in range, and overdrive
    // targets never move further from their projector.
    const directionTarget = (t, cells) => {
      const [dx, dy] = dirs[t.rot];
      for (let i = 1; i <= 4; i++) {
        const o = cells.get(key(t.x + dx * i, t.y + dy * i));
        if (o?.block === t.block) return o;
      }
      return null;
    };
    const compactAxis = ax => {
      const pos = t => ax ? t.y : t.x, cross = t => ax ? t.x : t.y;
      const real = [...tiles.values()];
      for (const t of real) t.id ??= ++ids;
      const pseudo = [...reserved].filter(k => !occupied.has(k)).map(k => {
        const [x, y] = k.split(',').map(Number);
        return { x, y, size: 1, pseudo: true, id: `r${k}` };
      });
      const all = [...real, ...pseudo];
      const index = new Map(all.map((t, i) => [t, i]));
      const grid = new Map();
      for (const t of all) for (let a = t.x - lo(t); a <= t.x + hi(t); a++) for (let b = t.y - lo(t); b <= t.y + hi(t); b++) grid.set(key(a, b), t);
      const edges = [];
      const ge = (a, b, c) => edges.push([index.get(a), index.get(b), c]); // v(b) - v(a) >= c
      const same = (a, b) => { const d = pos(b) - pos(a); ge(a, b, d); ge(b, a, -d); };
      const pair = (a, b) => index.get(a) < index.get(b) ? `${index.get(a)}|${index.get(b)}` : `${index.get(b)}|${index.get(a)}`;
      const rigid = new Set();
      const free = (a, b) => !a.pseudo && !b.pseudo && inert(a, b) || (a.pseudo || b.pseudo) && kind(a.pseudo ? b : a) === 'linked' && !(a.pseudo && b.pseudo);
      for (const [k, a] of grid) {
        const [x, y] = k.split(',').map(Number);
        for (const [dx, dy] of [dirs[R], dirs[U]]) {
          const b = grid.get(key(x + dx, y + dy));
          if (!b || b === a || rigid.has(pair(a, b))) continue;
          // A reserved tile stays with every block it touches.
          if (a.pseudo || b.pseudo || !inert(a, b)) { rigid.add(pair(a, b)); same(a, b); }
        }
      }
      for (const t of real) if (scanned.has(t.block)) {
        const to = directionTarget(t, tiles);
        if (to) { rigid.add(pair(t, to)); same(t, to); }
      }
      for (let i = 0; i < all.length; i++) for (let j = i + 1; j < all.length; j++) {
        const a = all[i], b = all[j];
        if (rigid.has(pair(a, b))) continue;
        const apart = Math.max(cross(b) - lo(b) - cross(a) - hi(a), cross(a) - lo(a) - cross(b) - hi(b));
        if (apart > 1) continue;
        const [l, r] = pos(a) < pos(b) ? [a, b] : [b, a];
        if (pos(r) - lo(r) <= pos(l) + hi(l)) continue; // already overlapping here: touching across, and inert
        const loose = free(a, b);
        if (apart === 1 && loose) continue;
        ge(l, r, hi(l) + lo(r) + 1 + (apart <= 0 && !loose ? 1 : 0));
      }
      for (const t of real) if (t.config?.point) {
        const to = tiles.get(key(t.x + t.config.point[0], t.y + t.config.point[1]));
        const d = ax ? t.config.point[1] : t.config.point[0];
        if (!d) same(t, to);
        else if (d > 0) { ge(t, to, 1); ge(to, t, -bridgeRange[t.block]); }
        else { ge(to, t, 1); ge(t, to, -bridgeRange[t.block]); }
      }
      for (const b of boosters) for (const c of boostTargets) {
        const d = Math.abs(pos(c.t) - pos(b.t));
        ge(b.t, c.t, -d); ge(c.t, b.t, -d);
      }
      const base = Math.min(...real.map(t => pos(t) - lo(t)));
      const v = all.map(t => t.pseudo ? Math.min(pos(t), base - 1) : base + lo(t));
      for (let pass = 0, changed = true; changed; pass++) {
        if (pass > all.length + 2) throw new Error('compaction constraints are inconsistent');
        changed = false;
        for (const [i, j, c] of edges) if (v[i] + c > v[j]) { v[j] = v[i] + c; changed = true; }
      }
      if (all.every((t, i) => v[i] === pos(t))) return false;
      const targets = new Map(real.filter(t => t.config?.point).map(t =>
        [t, tiles.get(key(t.x + t.config.point[0], t.y + t.config.point[1]))]));
      const partners = new Map(real.filter(t => scanned.has(t.block)).map(t => [t, directionTarget(t, tiles)]));
      const marked = marks.map(m => { const o = Object.values(outs).find(o => o.mark === m); return [m, o.t, m.x - o.t.x, m.y - o.t.y]; });
      const before = snapshot();
      all.forEach((t, i) => { if (ax) t.y = v[i]; else t.x = v[i]; });
      for (const [t, to] of targets) t.config = { ...t.config, point: [to.x - t.x, to.y - t.y] };
      for (const [m, t, dx, dy] of marked) { m.x = t.x + dx; m.y = t.y + dy; }
      reserved.clear(); for (const p of pseudo) reserved.add(key(p.x, p.y));
      rebuild(real);
      if ([...partners].some(([t, to]) => directionTarget(t, tiles) !== to)) { restore(before); return false; }
      return true;
    };
    const compact = limit => {
      let count = 0;
      for (let changed = true; changed && count < limit;) {
        changed = false;
        for (const ax of compactAcross ? [0, 1] : [1, 0]) if (count < limit && compactAxis(ax)) { count++; changed = true; }
        for (const axis of compactAcross ? ['x', 'y'] : ['y', 'x']) {
          const all = [...tiles.values()];
          const along = t => axis === 'y' ? t.y : t.x;
          const min = Math.min(...all.map(t => along(t) - lo(t))), max = Math.max(...all.map(t => along(t) + hi(t)));
          // Work from the far end so earlier lines keep their coordinates.
          for (let line = max; line >= min && count < limit; line--) {
            if (removeLine(axis, line)) { count++; changed = true; }
          }
        }
      }
      return count;
    };
    const original = snapshot();
    const removedLines = squeeze ? compact(Infinity) : 0;
    const runPower = () => {
      if (!removedLines) return placePower(!!flush);
      // Placement can need some of the removed space. Keep the largest
      // number of removals (in the same order) that still powers everything.
      const attempt = n => {
        restore(original);
        compact(n);
        for (const c of consumers) { c.x = c.t.x; c.y = c.t.y; }
        try {
          return placePower(n > 0 || !!flush);
        } catch (err) {
          if (!/^(a power node cannot reach|power nodes could not be joined|no room for an Erekir beam power inlet|no Erekir beam route)/.test(err.message)) throw err;
          return null;
        }
      };
      let nodes = attempt(removedLines);
      if (nodes) return nodes;
      let good = 0, bad = removedLines;
      while (bad - good > 1) {
        const mid = Math.floor((good + bad) / 2);
        restore(original);
        if (attempt(mid)) good = mid; else bad = mid;
        // attempt() leaves its own placement behind; rebuild below.
      }
      restore(original);
      nodes = attempt(good);
      if (!nodes) { restore(original); return placePower(!!flush); }
      return nodes;
    };
    const placePower = compacted => {
    const nodes = [], free = new Map(), preferred = new Set(compacted ? [] : lines.flatMap(l => [l.busY - 1, l.busY + 1]));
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
    if (consumers.length && !erekir) {
      const extra = tail.length ? [...tiles.values()].filter(t => t.block === PHASE) : [];
      const left = Math.min(phase ? -2 : -1, ...extra.map(t => t.x - 1)), right = Math.max(W + (phase ? 1 : 0), ...extra.map(t => t.x + 1));
      const top = Math.max(...lines.map(l => l.topY), ...extra.map(t => t.y + 1));
      const all = [...tiles.values()];
      const minX = Math.min(...all.map(t => t.x - lo(t))), maxX = Math.max(...all.map(t => t.x + hi(t)));
      const minY = Math.min(...all.map(t => t.y - lo(t))), maxY = Math.max(...all.map(t => t.y + hi(t)));
      // A compacted layout no longer has the original turn columns or row
      // spacing, so search its own footprint and one tile around it.
      const wide = boosters.length || laneBox || compacted;
      const px0 = wide ? Math.min(compacted ? minX - 1 : left, minX - 1) : left, px1 = wide ? Math.max(compacted ? maxX + 1 : right, maxX + 1) : right;
      const py0 = wide ? Math.min(compacted ? minY - 1 : 0, minY - 1) : 0, py1 = wide ? Math.max(compacted ? maxY + 1 : top, maxY + 1) : top;
      for (let y = py0; y <= py1; y++) for (let x = px0; x <= px1; x++) {
        if (!occupied.has(key(x, y)) && !reserved.has(key(x, y))) free.set(key(x, y), { x, y, sz: 1 });
      }
      // When adding a node, favor spots that can serve the most remaining
      // buildings without growing the schematic just to fit the node.
      for (const [i, c] of consumers.entries()) {
        let nd = best(nodes, n => dist(n, c), n => n.links.length < MAX_LINKS - 3 && reach(n, c));
        if (!nd) {
          const remaining = consumers.slice(i);
          const p = best(free.values(), n => {
            let cover = 0;
            for (const b of remaining) if (reach(n, b) && ++cover === MAX_LINKS - 3) break;
            const outside = n.x < minX || n.x > maxX || n.y < minY || n.y > maxY;
            return -16 * cover + dist(n, c) +
              (outside ? compacted ? 24 : 4 : 0) +
              (preferred.has(n.y) && n.x >= 0 && n.x < W ? 0 : 2);
          }, n => reach(n, c));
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
          let other = best(connected, n => dist(n, p), n => n.links.length < MAX_LINKS - (bankedLanes && n === nodes[0] ? 1 : 0) && reach(n, p));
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
    if (consumers.length && erekir) {
      // Beams scan the four cardinal rays from a node up to 10 tiles and stop
      // at the first powered building. Find short chains of nodes between
      // building footprints (not just their anchors). Non-power blocks do
      // not stop beams. Placing a node on an earlier ray only splits that link.
      const reach = 10;
      const all = [...tiles.values()];
      const x0 = Math.min(...all.map(t => t.x - lo(t))) - 1, x1 = Math.max(...all.map(t => t.x + hi(t))) + 1;
      const y0 = Math.min(...all.map(t => t.y - lo(t))) - 1, y1 = Math.max(...all.map(t => t.y + hi(t))) + 1;
      const powered = new Set(consumers.map(c => c.t));
      let feedPoint = null;
      const faces = t => {
        const cells = [];
        for (let x = t.x - lo(t); x <= t.x + hi(t); x++) {
          cells.push([x, t.y - lo(t), dirs[3]], [x, t.y + hi(t), dirs[U]]);
        }
        for (let y = t.y - lo(t); y <= t.y + hi(t); y++) {
          cells.push([t.x - lo(t), y, dirs[L]], [t.x + hi(t), y, dirs[R]]);
        }
        return cells;
      };
      const vacant = (x, y) => x >= x0 && x <= x1 && y >= y0 && y <= y1 &&
        !occupied.has(key(x, y)) && !reserved.has(key(x, y));
      const rays = (t, visit) => {
        for (const [x, y, [dx, dy]] of faces(t)) for (let i = 1; i <= reach; i++) {
          const nx = x + dx * i, ny = y + dy * i, b = occupied.get(key(nx, ny));
          if (nx === feedPoint?.x && ny === feedPoint?.y) break;
          if (powered.has(b)) {
            if (t.block === 'beam-node' || b.block === 'beam-node') visit(b);
            break;
          }
          if (vacant(nx, ny)) visit({ x: nx, y: ny, block: 'beam-node', size: 1 });
        }
      };
      const rootChoices = [];
      rays(consumers[0].t, t => {
        if (powered.has(t)) return;
        const face = dirs.find(([dx, dy]) => vacant(t.x + dx, t.y + dy));
        if (face) rootChoices.push({ t, face });
      });
      if (!rootChoices.length) throw new Error('no room for an Erekir beam power inlet');
      // Try to put the feed point just outside the footprint of the crafters.
      const inset = dedicated && rootChoices.find(({ t }) => t.x > x0 && t.x < x1 && t.y > y0 && t.y < y1);
      const { t: anchor, face: [dx, dy] } = inset || rootChoices[0];
      const rootNode = put('beam-node', anchor.x, anchor.y);
      nodes.push(rootNode); powered.add(rootNode);
      feedPoint = { x: anchor.x + dx, y: anchor.y + dy };
      reserved.add(key(feedPoint.x, feedPoint.y));
      const attached = new Set();
      const connect = t => {
        if (attached.has(t)) return;
        attached.add(t);
        rays(t, b => { if (powered.has(b)) connect(b); });
      };
      connect(rootNode);
      for (const { t } of consumers) {
        if (attached.has(t)) continue;
        const queue = [{ t, prev: null }], seen = new Set([key(t.x, t.y)]);
        let end = null;
        for (let i = 0; i < queue.length && !end; i++) {
          const p = queue[i];
          rays(p.t, b => {
            if (end) return;
            if (attached.has(b)) { end = p; return; }
            const k = key(b.x, b.y);
            if (!seen.has(k)) { seen.add(k); queue.push({ t: b, prev: p }); }
          });
        }
        if (!end) throw new Error(`no Erekir beam route to ${t.block}`);
        for (let p = end; p; p = p.prev) if (!powered.has(p.t)) powered.add(put('beam-node', p.t.x, p.t.y));
        // Refresh after placement: a beam may now connect another consumer.
        attached.clear(); connect(rootNode);
        if (!attached.has(t)) throw new Error(`no Erekir beam route to ${t.block}`);
      }
      rootNode.feed = feedPoint;
    }
    return nodes;
    };
    if (bankedLanes && Object.values(items).some(ps => ps.filter(p => p.rate < BUS_MAX_PHASE - 1e-9).length > 1)) {
      throw new Error('no jam-free lanes: projector fuel and raw banks share an external resource');
    }
    const nodes = runPower();
    const all = [...tiles.values()];
    const minX = Math.min(...all.map(t => t.x - lo(t))), minY = Math.min(...all.map(t => t.y - lo(t)));
    const at = t => [t.x - minX, t.y - minY];
    const inlets = grouped => Object.fromEntries(Object.entries(grouped).map(([res, ps]) => [res, ps.map(({ t, rate }) => ({
      at: at(t), rate, from: sides[(t.rot + 2) % 4], block: t.block
    }))]));
    const outlet = ({ t, mark, side }) => ({ at: at(t), mark: at(mark ?? t), side: side ?? sides[t.rot],
      ...(/^(?:titanium-)?conveyor$/.test(t.block) ? { medium: 'conveyor' } : {}) });
    const ports = {
      items: inlets(items),
      products: Object.fromEntries(keys(products).map(res => {
        let p = products[res];
        // Only the fuel the projectors don't burn reaches OUT. That surplus
        // shows up once their buffers and the fuel lines are full, so promise
        // only the requested rate.
        if (internal.has(res)) {
          const surplus = Math.max(0, overdrive.internal[res] - (fuelSpots[res]?.length ?? 0) * overdrive.fuel[res]);
          p = { ...p, atLeast: true, surplus, ...(p.rate > 0 ? {} : { spare: true }) };
        }
        return [res, { ...p, ...outlet(outs[res]), ...(dedicatedOuts.length > 1 && dedicated.output[0] === res ? {
          outlets: dedicatedOuts.map(o => ({ ...p, rate: p.rate / dedicatedOuts.length, ...outlet(o) }))
        } : {}) }];
      })),
      excess: excess ? at(excess) : null,
      node: nodes.length ? at(nodes[0]) : null,
      powered: consumers.map(c => at(c.t)),
      ...(boosters.length ? { overdrive: { at: boosters.map(b => at(b.t)), feeds: boosters.map(b => b.feeds.map(at)),
        targets: boostTargets.map(c => at(c.t)), mult: overdrive.mult, range: overdrive.range,
        ...(internal.size ? { internal: [...internal] } : {}) } } : {}),
      ...(erekir ? { planet: 'erekir', ...(nodes.length ? { powerFeed: at(nodes[0].feed) } : {}) } : {}),
      liquids: inlets(liquidPorts),
      byproducts: byproducts.map(p => ({ at: at(p.t), resources: p.res, liquid: !!p.liquid })),
      seeds: seeds.map(p => ({ at: at(p.mark ?? p.t), craftAt: at(p.t), res: p.res, amount: p.amount, liquid: p.liquid }))
    };
    for (const t of all) { t.x -= minX; t.y -= minY; }
    const width = Math.max(...all.map(t => t.x + hi(t) + 1)), height = Math.max(...all.map(t => t.y + hi(t) + 1));
    return { tiles: all, width, height, ports, phase: phase || bankedLanes, ...(bankedLanes ? { bankedLanes } : {}), ...(fold ? { foldedLanes: true } : {}), rows: lines.flatMap(l => (l.s.lane ?? [l.s]).map(s => ({ block: s.block, out: s.out, n: s.unit ? 1 : s.count, inputs: needs(s) }))) };
  }

  // A phase conveyor can bring 30 items/s to an inlet, even when the
  // factory fans that out over several slower belts. Never sum the labels
  // unless the schematic also includes the routing to those belts.
  const fullInlet = (p, capacity) => Math.abs(p.rate - capacity) <= 1e-9;
  const inletsPacked = ({ ports }) => {
    const capacity = ports.planet === 'erekir' ? DUCT_MAX : BUS_MAX_PHASE;
    return Object.values(ports.items).every(ps => ps.every(p => p.rate <= capacity + 1e-9) &&
      ps.filter(p => !fullInlet(p, capacity)).length <= 1);
  };

  function packInlets(lay, backpressure = false, raw = {}) {
    if (inletsPacked(lay)) return lay;
    const { ports } = lay;
    const native = ports.planet === 'erekir';
    const cap = native ? DUCT_MAX : BUS_MAX_PHASE;
    const branchCap = native ? DUCT_MAX : BUS_MAX_PHASE;
    const key = ([x, y]) => x + ',' + y;
    const step = ([x, y], dir, d = 1) => [x + d * dirs[dir][0], y + d * dirs[dir][1]];
    const angle = ([x, y], [a, b]) => dirs.findIndex(([dx, dy]) => Math.sign(a - x) === dx && Math.sign(b - y) === dy);
    const xy = ({ x, y }) => [x, y];
    const isNode = t => t?.block === 'power-node' || t?.block === 'beam-node';
    const occupied = new Map(), reserved = new Set();
    for (const t of lay.tiles) {
      const off = Math.floor((t.size - 1) / 2);
      for (let i = 0; i < t.size; i++) for (let j = 0; j < t.size; j++) occupied.set(key([t.x + i - off, t.y + j - off]), t);
    }
    const back = p => {
      const t = occupied.get(key(p.at));
      return step(p.at, (t.rot + 2) % 4);
    };
    for (const ps of [...Object.values(ports.items), ...Object.values(ports.liquids)]) {
      for (const p of ps) reserved.add(key(back(p)));
    }
    for (const p of [...ports.byproducts, ...(ports.excesses ?? (ports.excess ? [ports.excess] : [])).map(at => ({ at })),
      ...Object.values(ports.products).flatMap(p => p.outlets ?? [p])]) {
      if (p.kind === 'unit') {
        const dir = sides.indexOf(p.side), sz = occupied.get(key(p.at)).size;
        for (let i = 1; i <= 4; i++) for (let w = -Math.min(3, Math.floor((sz - 1) / 2)); w <= Math.min(3, Math.floor(sz / 2)); w++) {
          reserved.add(key(step(step(p.mark, dir, i), (dir + 1) % 4, w)));
        }
      } else {
        const t = occupied.get(key(p.at));
        reserved.add(key(step(p.at, t.rot)));
      }
    }
    if (ports.powerFeed) reserved.add(key(ports.powerFeed));
    const additions = [];
    let nativeHops = false, longSpur = false;
    const cells = (p, n) => Array.from({ length: n * n }, (_, i) => [p[0] + i % n, p[1] + Math.floor(i / n)]);
    const add = (p, block, rot, config = null, size = 1) => {
      const t = { x: p[0], y: p[1], size, block, rot, config };
      for (const q of cells(p, size)) occupied.set(key(q), t);
      additions.push(t);
    };
    const rollback = n => {
      while (additions.length > n) {
        const t = additions.pop();
        for (const q of cells(xy(t), t.size)) occupied.delete(key(q));
      }
    };
    const near = (p, f) => dirs.some((_, d) => f(step(p, d), d));
    const placedAt = p => occupied.get(key(p));
    const clear = p => !reserved.has(key(p)) && !placedAt(p);
    const canSpill = (t, side) => {
      if (!t || isNode(t) || /conduit|liquid-router|^overdrive-/.test(t.block)) return false;
      if (t.block === SERPULO_BRIDGE || t.block === PHASE) return !t.config?.point;
      if (/^(?:(?:titanium-)?conveyor|(?:armored-)?duct)$/.test(t.block)) return t.rot === (side + 2) % 4;
      return true;
    };
    const bridgeLink = (p, rot, map) => {
      for (let d = 1; d <= 4; d++) {
        const k = key(step(p, rot, d));
        if (map.has(k)) return k;
      }
    };
    const nativeBridgePlan = (path, end) => {
      const existing = new Map([...occupied].filter(([, t]) => t.block === 'duct-bridge'));
      const expected = new Map([...existing].map(([k, t]) => [k, bridgeLink(xy(t), t.rot, existing)]));
      const newBridges = new Map();
      for (let i = 0; i + 1 < path.length; i++) {
        const p = path[i], q = path[i + 1], dir = angle(p, q);
        if (key(step(p, dir)) === key(q)) continue;
        const from = key(p), to = key(q);
        newBridges.set(from, { p, rot: dir });
        newBridges.set(to, { p: q, rot: angle(q, path[i + 2] ?? end) });
        expected.set(from, to); expected.set(to, undefined);
      }
      const all = new Map([...existing, ...newBridges]);
      for (const [k, t] of all) {
        if (bridgeLink(t.p ?? xy(t), t.rot, all) !== expected.get(k)) return;
      }
      return newBridges;
    };
    // A bridge leg never visits another inlet or uses a tile that could accept
    // unrelated factory items. The open end may only dump into the receiver.
    const leg = (source, from, goal, receive, bounds, fast, linkToPort = false, continuous = false) => {
      const [x0, y0, x1, y1] = bounds;
      const ok = (p, start = false, end = false) =>
        p[0] >= x0 && p[0] <= x1 && p[1] >= y0 && p[1] <= y1 &&
        !placedAt(p) && (end || !reserved.has(key(p))) &&
        !near(p, (q, side) => !(start && placedAt(q) === placedAt(source) || end && key(q) === key(receive)) &&
          (end && !native ? (reserved.has(key(q)) || !!placedAt(q) && !isNode(placedAt(q))) : canSpill(placedAt(q), side)));
      if (key(from) === key(goal)) return native && ok(from, true) && ok(goal, false, true) ? [goal] : undefined;
      if (!ok(from, true) || !linkToPort && !ok(goal, false, true)) return;
      const queue = [{ p: from, prev: null }], seen = new Set([key(from)]), end = key(goal), to = angle(goal, receive);
      for (const visit of queue) {
        for (let dir = 0; dir < 4; dir++) for (let n = native ? (nativeHops && (continuous || !visit.hop) ? 4 : 1) : fast ? 12 : 4; n >= 1; n--) {
          if (visit.prev === null && dir === angle(from, source) ||
              native && n > 1 && (!placedAt(step(visit.p, dir)) ||
                visit.prev && dir === angle(visit.p, visit.prev.p))) continue;
          const q = step(visit.p, dir, n), k = key(q), finish = k === end;
          if (finish) {
            if (!linkToPort && to === (dir + 2) % 4) continue;
            const route = [goal];
            for (let s = visit; s; s = s.prev) route.unshift(s.p);
            if (new Set(route.map(key)).size !== route.length ||
                !linkToPort && route.slice(0, -2).some(p => Math.abs(p[0] - goal[0]) + Math.abs(p[1] - goal[1]) === 1)) continue;
            if (nativeHops && !nativeBridgePlan(route, receive)) continue;
            return route;
          }
          // Do not run the bridge past the router on its input side.
          const state = nativeHops ? k + ':' + (n > 1 ? dir : '-') : k;
          if (seen.has(state) || !ok(q)) continue;
          seen.add(state);
          queue.push({ p: q, prev: visit, hop: native && n > 1 });
        }
      }
    };
    const split = (children, rate, n) => {
      const points = children.map(c => c.back);
      const margin = 9;
      const bounds = [
        Math.max(-margin, Math.min(...points.map(p => p[0])) - margin),
        Math.max(-margin, Math.min(...points.map(p => p[1])) - margin),
        Math.min(lay.width + margin - 1, Math.max(...points.map(p => p[0])) + margin),
        Math.min(lay.height + margin - 1, Math.max(...points.map(p => p[1])) + margin)
      ];
      const [x0, y0, x1, y1] = bounds;
      const faces = p => Array.from({ length: n }, (_, i) => [
        { base: [p[0] + n - 1, p[1] + i], d: R }, { base: [p[0] + i, p[1] + n - 1], d: U },
        { base: [p[0], p[1] + i], d: L }, { base: [p[0] + i, p[1]], d: 3 }
      ]).flat().map(f => ({ ...f, at: step(f.base, f.d) }));
      const choices = [];
      for (let x = x0; x <= x1; x++) for (let y = y0; y <= y1; y++) {
        const p = [x, y], ns = faces(p);
        if (cells(p, n).some(q => !clear(q)) || ns.some(q => !clear(q.at))) continue;
        const extra = Math.max(0, -x, x + n - lay.width) + Math.max(0, -y, y + n - lay.height);
        const distance = sum(points.map(([a, b]) => Math.abs(a - x) + Math.abs(b - y)));
        choices.push({ p, ns, score: distance + 2 * extra });
      }
      choices.sort((a, b) => a.score - b.score);
      for (const { p, ns } of choices.slice(0, 32)) {
        const saved = additions.length, used = new Set();
        add(p, native ? 'duct-router' : n === 1 ? 'router' : 'distributor', 0, null, n);
        for (const entry of ns) {
          if (key(entry.base) !== key(p) || near(entry.at, q => placedAt(q) && placedAt(q) !== placedAt(p))) continue;
          const entryKey = key(entry.at), before = new Set(reserved);
          reserved.add(entryKey);
          const remainder = rate - BUS_MAX_PHASE;
          // A distributor has room for two supplies and three or more
          // branches. Both supplies feed the same pool, so 30 and the
          // remainder do not become two differently paced banks.
          let extra = null;
          if (remainder > 1e-9) {
            const fast = remainder > BUS_MAX;
            const tail = ns.filter(f => f !== entry).map(f => {
              const front = step(f.at, f.d);
              if (!fast) {
                if (!clear(front) || key(front) === entryKey ||
                    near(f.at, (q, d) => placedAt(q) !== placedAt(p) && canSpill(placedAt(q), d))) return;
                return { f, start: f.at, end: null, back: front };
              }
              // Faster remainder: an actual phase hop, not a 21/s label
              // attached to a titanium conveyor.
              if (near(f.at, q => placedAt(q) !== placedAt(p) &&
                  (reserved.has(key(q)) || placedAt(q) && !isNode(placedAt(q))))) return;
              for (let d = 2; d <= 4; d++) {
                const start = step(f.at, f.d, d), back = step(start, f.d);
                if (clear(start) && clear(back) && key(back) !== entryKey &&
                    !near(start, (q, side) => canSpill(placedAt(q), side))) return { f, start, end: f.at, back };
              }
            }).find(Boolean);
            if (!tail) { reserved.delete(entryKey); continue; }
            const dir = (tail.f.d + 2) % 4, block = fast ? PHASE : beltFor(remainder);
            add(tail.start, block, dir, tail.end ? { point: [tail.end[0] - tail.start[0], tail.end[1] - tail.start[1]] } : null);
            if (tail.end) add(tail.end, PHASE, dir);
            reserved.add(key(tail.back)); before.add(key(tail.back)); used.add(tail.f);
            extra = { back: tail.back, port: { at: tail.start, rate: remainder, block, from: sides[tail.f.d] } };
          }
          const order = children.slice().sort((a, b) =>
            Math.abs(b.back[0] - p[0]) + Math.abs(b.back[1] - p[1]) - Math.abs(a.back[0] - p[0]) - Math.abs(a.back[1] - p[1]));
          for (const { port, back: goal } of order) {
            const options = ns.filter(f => !used.has(f) && f !== entry).sort((a, b) =>
              Math.abs(a.at[0] - goal[0]) + Math.abs(a.at[1] - goal[1]) - Math.abs(b.at[0] - goal[0]) - Math.abs(b.at[1] - goal[1]));
            let routed = false;
            for (const f of options) {
              // A leg cannot consume another free splitter face.
              for (const g of options) if (g !== f) reserved.add(key(g.at));
              const fast = !native && port.rate > BUS_MAX + 1e-9;
              const bridge = fast ? PHASE : SERPULO_BRIDGE;
              const inherited = !native && placedAt(port.at)?.block === bridge && placedAt(port.at).config?.point &&
                leg(f.base, f.at, port.at, port.at, bounds, fast, true);
              let path = inherited || leg(f.base, f.at, goal, port.at, bounds, fast), end = port.at;
              if (!native && !fast && !path && !placedAt(goal) && !near(goal, (q, d) => key(q) !== key(port.at) && canSpill(placedAt(q), d))) {
                // At a crowded factory edge a directed belt can approach the
                // old inlet without letting a bridge dump into its neighbours.
                const i = additions.length;
                add(goal, 'titanium-conveyor', angle(goal, port.at));
                for (let d = 0; d < 4 && !path; d++) {
                  const relay = step(goal, d);
                  if (key(relay) === key(port.at) || !clear(relay)) continue;
                  path = leg(f.base, f.at, relay, goal, bounds);
                }
                if (path) end = goal;
                else if (longSpur) {
                  for (let d = 0; d < 4 && !path; d++) {
                    const spur = step(goal, d);
                    if (key(spur) === key(port.at) || !clear(spur) ||
                        near(spur, (q, side) => key(q) !== key(goal) && canSpill(placedAt(q), side))) continue;
                    add(spur, 'titanium-conveyor', (d + 2) % 4);
                    for (let r = 0; r < 4 && !path; r++) {
                      const relay = step(spur, r);
                      if (!clear(relay)) continue;
                      path = leg(f.base, f.at, relay, spur, bounds);
                    }
                    if (path) end = spur;
                    else rollback(i + 1);
                  }
                  if (!path) rollback(i);
                } else rollback(i);
              }
              for (const g of options) if (g !== f && !before.has(key(g.at))) reserved.delete(key(g.at));
              if (!path) continue;
              const bridgeTiles = nativeHops && nativeBridgePlan(path, end);
              for (let j = 0; j < path.length - (inherited ? 1 : 0); j++) {
                const cur = path[j], next = path[j + 1], jump = bridgeTiles && bridgeTiles.get(key(cur));
                if (jump) {
                  add(cur, 'duct-bridge', jump.rot);
                  continue;
                }
                add(cur, native ? (j ? 'armored-duct' : 'duct') : bridge, angle(cur, next ?? end),
                  !native && next ? { point: [next[0] - cur[0], next[1] - cur[1]] } : null);
              }
              used.add(f); routed = true; break;
            }
            if (!routed) break;
          }
          reserved.delete(entryKey);
          if (used.size === children.length + (extra ? 1 : 0)) {
            const t = placedAt(p);
            t.rot = (entry.d + 2) % 4;
            return [{ back: entry.at, port: { at: p, rate: Math.min(rate, BUS_MAX_PHASE), block: t.block, from: sides[entry.d] } },
              ...(extra ? [extra] : [])];
          }
          if (extra) reserved.delete(key(extra.back));
          used.clear(); rollback(saved + 1);
        }
        rollback(saved);
      }
    };
    // For two aligned west-fed copies, the lower router splits equally
    // between its own row and the upper row. Cross the other vertical ducts
    // with isolated eastbound bridge pairs on Erekir, or junctions on Serpulo.
    // A cascade of routers is not an
    // equal splitter for three or more copies.
    const westBank = () => {
      const belt = native ? 'armored-duct' : 'armored-conveyor';
      const router = native ? 'duct-router' : 'router';
      const entries = Object.entries(ports.items);
      const other = entries.filter(([, ps]) => ps.some(p => p.from !== 'west'));
      if (other.length > 1 || native && other.length) return;
      const rows = entries.filter(([res]) => res !== other[0]?.[0]).map(([res, ps]) =>
        ({ res, ps: [...ps].sort((a, b) => a.at[1] - b.at[1]), rate: sum(ps.map(p => p.rate)) }))
        .sort((a, b) => a.ps[0].at[1] - b.ps[0].at[1]);
      const edge = rows[0]?.ps[0]?.at[0];
      if (!(edge === 0 || !native && edge === 1) || rows.some(r => r.ps.length !== 2 || r.rate > cap ||
          r.ps.some(p => p.at[0] !== edge || p.from !== 'west'))) return;
      // Long armored runs saturate at 10/s in the game. A faster leg
      // needs phase hops all the way to an existing live phase link.
      const fast = r => !native && r.ps.some(p => p.rate > 10 + 1e-9);
      const phasePort = p => p.block === PHASE ? p.at : step(p.at, R);
      if (rows.some(r => fast(r) && r.ps.some(p => {
        const t = placedAt(phasePort(p));
        return t?.block !== PHASE || !t.config?.point;
      }))) return;

      // Native endpoints straddle the vertical duct by one tile. The
      // receiving bridge must not see the next sender in its four-tile scan.
      const x = i => edge - (native ? 7 : 3) * (rows.length - i);
      if (lay.width - x(0) > SCHEM_MAX) return;
      const existing = new Map([...occupied].filter(([, t]) => t.block === 'duct-bridge'));
      const expected = new Map([...existing].map(([k, t]) => [k, bridgeLink(xy(t), t.rot, existing)]));
      const put = (p, b, d, goal = false) => {
        if (placedAt(p) || !goal && reserved.has(key(p))) return false;
        add(p, b, d);
        return true;
      };
      // Every added phase block has an onward link; there is no open
      // receiver that can dump sideways into another resource's circuit.
      const phase = (points, goal) => {
        for (const [i, p] of points.entries()) {
          const q = points[i + 1] ?? goal;
          if (!clear(p) || Math.abs(p[0] - q[0]) + Math.abs(p[1] - q[1]) > 12 ||
              p[0] !== q[0] && p[1] !== q[1]) return false;
          add(p, PHASE, angle(p, q), { point: [q[0] - p[0], q[1] - p[1]] });
        }
        return true;
      };
      const grouped = {};
      for (const [i, r] of rows.entries()) {
        const [low, high] = r.ps.map(p => p.at[1]);
        if (low === high || !put([x(i), low], router, R)) return;
        // A junction is not a conveyor: the last Serpulo bend must accept
        // its output from the side, which an armored conveyor won't do.
        if (fast(r)) {
          const upper = [[x(i), low + 1]];
          const lanes = rows.slice(0, i).flatMap(r => r.ps.map(p => p.at[1]));
          for (let y = low + 1; high - y > 12;) {
            let to = Math.min(high, y + 12);
            while (lanes.includes(to) || !clear([x(i), to])) to--;
            if (to <= y) return;
            upper.push([x(i), to]); y = to;
          }
          upper.push([x(i), high]);
          if (!phase([[x(i) + 1, low]], phasePort(r.ps[0])) || !phase(upper, phasePort(r.ps[1]))) return;
        } else for (let y = low + 1; y <= high; y++) {
          const turn = y === high;
          if (!put([x(i), y], !native && turn ? 'titanium-conveyor' : belt, turn ? R : U)) return;
        }
        grouped[r.res] = [{ at: [x(i), low], rate: r.rate, from: 'west', block: router }];
      }
      for (const [i, r] of rows.entries()) for (const { at: [, y] } of r.ps) {
        if (fast(r)) continue;
        const bridges = new Map();
        for (let j = i + 1; j < rows.length; j++) {
          if (fast(rows[j])) continue;
          const ps = rows[j].ps, low = ps[0].at[1], high = ps.at(-1).at[1];
          if (y < low || y > high) continue;
          if (y === low || y === high) return;
          if (!native) { bridges.set(x(j), x(j)); continue; }
          bridges.set(x(j) - 1, x(j) + 1);
          existing.set(key([x(j) - 1, y]), { x: x(j) - 1, y, rot: R });
          existing.set(key([x(j) + 1, y]), { x: x(j) + 1, y, rot: R });
          expected.set(key([x(j) - 1, y]), key([x(j) + 1, y]));
          expected.set(key([x(j) + 1, y]), undefined);
        }
        for (let xx = x(i) + 1; xx < edge; xx++) {
          const far = bridges.get(xx);
          if (far) {
            if (native) {
              if (!put([xx, y], 'duct-bridge', R) || !put([far, y], 'duct-bridge', R)) return;
            } else {
              const crossing = placedAt([xx, y]);
              if (crossing?.block !== belt || crossing.rot !== U) return;
              crossing.block = 'junction';
            }
            xx = far;
          } else if (!put([xx, y], belt, R, xx === edge - 1)) return;
        }
      }
      if ([...existing].some(([k, t]) => bridgeLink(xy(t), t.rot, existing) !== expected.get(k))) return;
      for (const ps of Object.values(grouped)) {
        const back = step(ps[0].at, L);
        if (!clear(back)) return;
        reserved.add(key(back));
      }
      // One opposite-side supply (e.g. high-rate titanium) can use
      // the normal splitter while the aligned feeds share the west bank.
      return other.length ? routeAll(other, grouped) : grouped;
    };
    // Four duct routers divide a feed into six equal branches. Five feed
    // copies; the sixth goes into the inlet duct, which also takes the
    // external supply. The shared duct therefore carries 6/5 of the feed.
    const splitNativeFive = (children, rate) => {
      const goalX = children[0].back[0];
      const bounds = [Math.max(lay.width - SCHEM_MAX, goalX - 7), -5, goalX + 2, lay.height + 4];
      const [left, bottom, right, top] = bounds;
      const body = [
        [-1, 0, 'duct', R], [0, 0, 'duct-router', R], [1, 0, 'duct-router', R],
        [0, 1, 'duct-router', U], [0, -1, 'duct-router', 3], [-1, -1, 'duct', U]
      ];
      const arms = [[1, 0, R], [1, 0, U], [0, 1, U], [0, 1, L], [0, -1, 3]];
      const choices = [];
      for (let x = left + 3; x < right - 2; x++) for (let y = bottom + 3; y < top - 2; y++) for (let rot = 0; rot < 4; rot++) {
        const at = (a, b) => step(step([x, y], rot, a), (rot + 1) % 4, b);
        const origin = at(-1, 0), entry = at(-2, 0);
        const tiles = body.map(([a, b, block, dir]) => ({ at: at(a, b), block, rot: (dir + rot) % 4 }));
        const faces = arms.map(([a, b, dir]) => {
          const out = (dir + rot) % 4;
          return { at: step(at(a, b), out), out };
        });
        if (![...tiles.map(p => p.at), ...faces.map(p => p.at), entry].every(clear) ||
            near(entry, p => placedAt(p))) continue;
        // Keep all otherwise unused splitter faces blocked to the route
        // search. An adjacent duct could create a seventh branch.
        const own = new Set([...tiles.map(p => p.at), ...faces.map(p => p.at), entry].map(key));
        const spare = tiles.filter(t => t.block === 'duct-router')
          .flatMap(t => dirs.map((_, d) => step(t.at, d))).filter(p => !own.has(key(p)));
        if (spare.some(p => !clear(p))) continue;
        const distance = sum(children.map(({ back: [a, b] }) => Math.abs(a - x) + Math.abs(b - y)));
        choices.push({ origin, entry, rot, faces, tiles, spare, score: distance + 1.5 * Math.max(0, -x) });
      }
      choices.sort((a, b) => a.score - b.score);
      for (const { origin, entry, rot, faces, tiles, spare } of choices.slice(0, 32)) {
        const saved = additions.length;
        for (const t of tiles) add(t.at, t.block, t.rot);
        const free = new Set(faces);
        const keep = new Set([entry, ...spare].map(key));
        for (const k of keep) reserved.add(k);
        const order = children.slice().sort((a, b) => Math.abs(b.back[1] - origin[1]) - Math.abs(a.back[1] - origin[1]));
        for (const { port, back: goal } of order) {
          const distance = ([x, y]) => Math.abs(x - goal[0]) + Math.abs(y - goal[1]);
          const choices = [...free].sort((a, b) => distance(a.at) - distance(b.at));
          let found = false;
          for (const f of choices) {
            for (const g of choices) if (g !== f) reserved.add(key(g.at));
            const branch = additions.length;
            add(f.at, 'armored-duct', f.out);
            const path = leg(f.at, step(f.at, f.out), goal, port.at, bounds, false, false, true);
            for (const g of choices) if (g !== f) reserved.delete(key(g.at));
            if (!path) { rollback(branch); continue; }
            const bridges = nativeBridgePlan(path, port.at);
            for (const [i, p] of path.entries()) {
              const bridge = bridges.get(key(p));
              add(p, bridge ? 'duct-bridge' : 'armored-duct', bridge ? bridge.rot : angle(p, path[i + 1] ?? port.at));
            }
            free.delete(f);
            found = true;
            break;
          }
          if (!found) break;
        }
        if (!free.size) return { at: origin, rate, block: 'duct', from: sides[(rot + 2) % 4] };
        for (const k of keep) reserved.delete(k);
        rollback(saved);
      }
    };
    const nativeFiveBank = () => {
      const rows = Object.entries(ports.items).sort(([, a], [, b]) => a[0].at[1] - b[0].at[1]);
      const copies = 5, spacing = 6;
      if (!rows.length || rows.length > 3 || rows.some(([, ps]) => ps.length !== copies ||
          ps[0].rate * (copies + 1) > DUCT_MAX + 1e-9 ||
          ps.some(p => p.at[0] !== 0 || p.from !== 'west' || Math.abs(p.rate - ps[0].rate) > 1e-9))) return;
      // Fan the crowded west-edge inputs into separate strips. Each old
      // inlet gets one directed route; only the left ends can branch.
      const put = (p, rot, oldInlet = false) => {
        if (placedAt(p) || !oldInlet && reserved.has(key(p))) return false;
        add(p, 'armored-duct', rot);
        return true;
      };
      const groups = rows.map(([res, ps], i) => {
        const offset = rows.length - 1 - i, corner = -2 - 2 * offset, x = corner - 3 - spacing * offset;
        const children = [];
        for (const port of ps) {
          const y = port.at[1], high = y + 2 * i;
          for (let u = -1; u >= corner; u--) if (!put([u, y], R, u === -1)) return;
          for (let v = y + 1; v <= high; v++) if (!put([corner, v], 3)) return;
          for (let u = corner - 1; u >= x; u--) if (!put([u, high], R)) return;
          const back = [x - 1, high];
          if (!clear(back)) return;
          reserved.add(key(back));
          children.push({ port: { at: [x, high] }, back });
        }
        return { res, children, rate: sum(ps.map(p => p.rate)) };
      });
      if (groups.some(g => !g)) return;
      const grouped = {};
      for (const { res, children, rate } of groups.reverse()) {
        const inlet = splitNativeFive(children, rate);
        if (!inlet) return;
        grouped[res] = [inlet];
      }
      return grouped;
    };
    const initial = new Set(reserved);
    const routeAll = (order, grouped = {}) => {
      for (const [res, ps] of order) {
        if (ps.some(p => p.rate > cap + 1e-9)) return;
        const full = ps.filter(p => fullInlet(p, cap)), partial = ps.filter(p => !fullInlet(p, cap));
        if (partial.length <= 1) {
          grouped[res] = ps;
          continue;
        }
        const r = partial[0].rate;
        const total = Math.max(sum(partial.map(p => p.rate)), (raw[res] ?? 0) - full.length * cap);
        if (native && (partial.length > 3 || total > cap + 1e-9) ||
            !native && (partial.length > (total > cap + 1e-9 ? lay.balancedEight ? 8 : 6 : 7) || total > cap * 2 + 1e-9) ||
            partial.some(p => !backpressure && Math.abs(p.rate - r) > 1e-9 || p.rate > branchCap + 1e-9)) return;
        const entries = partial.map(port => ({ port, back: back(port) }));
        let result;
        if (lay.balancedEight && entries.length === 8 && total > cap) {
          // Each of four branches gets the same share from the distributor,
          // then splits again. Unequal groups underfeed one of the copies.
          for (let attempt = 0; attempt < 32 && !result; attempt++) {
            const saved = additions.length, before = new Set(reserved);
            const sorted = entries.slice().sort((a, b) => attempt % 2 ? a.back[0] - b.back[0] || a.back[1] - b.back[1] : a.back[1] - b.back[1] || a.back[0] - b.back[0]);
            const shift = Math.floor(attempt / 2) % entries.length;
            const rotated = [...sorted.slice(shift), ...sorted.slice(0, shift)];
            const pairs = Array.from({length: 4}, (_, i) => attempt >= 16 ? [rotated[i],rotated[7 - i]] : rotated.slice(2 * i, 2 * i + 2));
            const branches = [];
            for (const pair of pairs) {
              const branch = split(pair, sum(pair.map(e => e.port.rate)), 1);
              if (!branch || branch.length !== 1) break;
              branches.push(branch[0]);
              reserved.add(key(branch[0].back));
            }
            if (branches.length === 4) result = split(branches, total, 2);
            if (!result) { rollback(saved); reserved.clear(); for (const k of before) reserved.add(k); }
          }
        } else result = (entries.length < 4 && total <= cap + 1e-9 && split(entries, total, 1)) || (!native && split(entries, total, 2));
        if (!result) return;
        for (const { back } of result) reserved.add(key(back));
        grouped[res] = [...full, ...result.map(({ port }) => port)];
      }
      return grouped;
    };
    const order = Object.entries(ports.items).sort(([, a], [, b]) => b.length - a.length || b[0].rate - a[0].rate);
    let grouped = routeAll(order);
    if (!grouped) {
      rollback(0); reserved.clear();
      for (const k of initial) reserved.add(k);
      grouped = routeAll(order.reverse());
    }
    if (!grouped && native) {
      nativeHops = true;
      rollback(0); reserved.clear();
      for (const k of initial) reserved.add(k);
      grouped = routeAll(order);
      if (!grouped) {
        rollback(0); reserved.clear();
        for (const k of initial) reserved.add(k);
        grouped = routeAll(order.reverse());
      }
    }
    if (!grouped && !native && lay.cols && order.length <= 5) {
      longSpur = true;
      for (let shift = 0; shift < order.length && !grouped; shift++) {
        rollback(0); reserved.clear();
        for (const k of initial) reserved.add(k);
        grouped = routeAll([...order.slice(shift), ...order.slice(0, shift)]);
      }
    }
    if (!grouped && lay.cols === 1 && lay.stacks === 2) {
      rollback(0); reserved.clear();
      for (const k of initial) reserved.add(k);
      grouped = westBank();
    }
    if (!grouped && native && lay.cols === 1 && lay.stacks === 5) {
      rollback(0); reserved.clear();
      for (const k of initial) reserved.add(k);
      grouped = nativeFiveBank();
    }
    if (!grouped) return;
    // Fast branches may use phase links. Connect those new consumers to
    // the existing grid without changing any of its established links.
    const extraPower = additions.filter(t => t.block === PHASE);
    const cloned = new Map(), nodes = extraPower.length ? lay.tiles.filter(isNode).map(t => {
      const copy = { ...t, config: { links: [...t.config.links] } };
      cloned.set(t, copy);
      return copy;
    }) : [];
    const link = (a, b) => a.config.links.push([b.x - a.x, b.y - a.y]);
    const reaches = (a, b) => Math.hypot(a.x - b.x, a.y - b.y) <= RANGE;
    let node = ports.node;
    for (const t of extraPower) {
      let n = nodes.find(a => a.config.links.length < MAX_LINKS && reaches(a, t));
      if (!n) {
        let score = Infinity, best;
        for (let x = t.x - RANGE; x <= t.x + RANGE; x++) for (let y = t.y - RANGE; y <= t.y + RANGE; y++) {
          if (!clear([x, y]) || !reaches({ x, y }, t)) continue;
          const other = nodes.find(a => a.config.links.length < MAX_LINKS && reaches(a, { x, y }));
          if (nodes.length && !other) continue;
          const d = Math.max(0, -x, x - lay.width + 1) + Math.max(0, -y, y - lay.height + 1);
          const cost = d * 10 + Math.hypot(x - t.x, y - t.y);
          if (cost < score) { score = cost; best = { x, y, other }; }
        }
        // A west bank can be farther from its original grid than one
        // relay can reach. Add a second hop if both legal spots are free.
        if (!best && lay.cols === 1 && lay.stacks === 2 && !native) {
          let relay;
          for (let x = t.x - RANGE; x <= t.x + RANGE; x++) for (let y = t.y - RANGE; y <= t.y + RANGE; y++) {
            if (!clear([x, y]) || !reaches({ x, y }, t)) continue;
            for (let u = x - RANGE; u <= x + RANGE; u++) for (let v = y - RANGE; v <= y + RANGE; v++) {
              if (x === u && y === v || !clear([u, v]) || !reaches({ x, y }, { x: u, y: v })) continue;
              const other = nodes.find(a => a.config.links.length < MAX_LINKS && reaches(a, { x:u, y:v }));
              if (!other) continue;
              const cost = x < 0 ? -10 * x + Math.hypot(x - t.x, y - t.y) : Math.hypot(x - t.x, y - t.y);
              if (cost < score) { score = cost; best = { x, y }; relay = { u, v, other }; }
            }
          }
          if (relay) {
            add([relay.u, relay.v], 'power-node', 0, { links: [] });
            const n = additions.at(-1); nodes.push(n); link(n, relay.other); link(relay.other, n);
            best.other = n;
          }
        }
        if (!best) return;
        add([best.x, best.y], 'power-node', 0, { links: [] });
        n = additions.at(-1); nodes.push(n);
        if (best.other) { link(best.other, n); link(n, best.other); }
        node ??= [n.x, n.y];
      }
      link(n, t);
    }
    const tiles = [...lay.tiles.map(t => cloned.get(t) ?? t), ...additions];
    const x0 = Math.min(0, ...additions.map(t => t.x)), y0 = Math.min(0, ...additions.map(t => t.y));
    const width = Math.max(lay.width, ...additions.map(t => t.x + t.size)) - x0;
    const height = Math.max(lay.height, ...additions.map(t => t.y + t.size)) - y0;
    if (Math.max(width, height) > SCHEM_MAX) return;
    const move = p => p && [p[0] - x0, p[1] - y0];
    const movePort = p => ({ ...p, at: move(p.at), ...(p.mark ? { mark: move(p.mark) } : {}), ...(p.craftAt ? { craftAt: move(p.craftAt) } : {}) });
    const moveGroups = g => Object.fromEntries(Object.entries(g).map(([key, ps]) => [key, ps.map(movePort)]));
    const products = Object.fromEntries(Object.entries(ports.products).map(([res, p]) => [res, {
      ...movePort(p), ...(p.outlets ? { outlets: p.outlets.map(movePort) } : {})
    }]));
    const od = ports.overdrive;
    return { ...lay, phase: lay.phase || extraPower.length > 0, width, height, tiles: tiles.map(t => ({ ...t, x: t.x - x0, y: t.y - y0 })), ports: {
      ...ports, items: moveGroups(grouped), liquids: moveGroups(ports.liquids), products,
      byproducts: ports.byproducts.map(movePort), seeds: ports.seeds.map(movePort),
      powered: [...ports.powered, ...extraPower.map(xy)].map(move), node: move(node), excess: move(ports.excess),
      ...(ports.powerFeed ? { powerFeed: move(ports.powerFeed) } : {}),
      ...(ports.excesses ? { excesses: ports.excesses.map(move) } : {}),
      ...(od ? { overdrive: { ...od, at: od.at.map(move), targets: od.targets.map(move), feeds: od.feeds.map(ps => ps.map(move)) } } : {})
    } };
  }

  // Treat a copy's rectangle as the repeat pitch. Only offer a combined
  // schematic if port clearances, transport and a single grid survive the seam.
  function tileCopies(lay, copies, { balancedEight = false, verticalClearance = 0, pitches = [0, 1, 2, 3, 5, 7] } = {}) {
    if (copies < 2 || copies > SCHEM_MAX * SCHEM_MAX / (lay.width * lay.height)) return;
    const { ports } = lay;
    const native = ports.planet === 'erekir';
    const key = (x, y) => `${x},${y}`;
    const half = t => Math.floor((t.size - 1) / 2);
    const isNode = t => t.block === (native ? 'beam-node' : 'power-node');
    const layouts = pitches.flatMap(pitch => Array.from({ length: copies }, (_, i) => {
      const cols = i + 1, rows = Math.ceil(copies / cols);
      return { cols, rows, pitch, width: lay.width * cols + pitch * (cols - 1), height: lay.height * rows + (pitch + verticalClearance) * (rows - 1) };
    })).filter(p => Math.max(p.width, p.height) <= SCHEM_MAX)
      .sort((a, b) => a.pitch - b.pitch || a.cols * a.rows - b.cols * b.rows || Math.max(a.width, a.height) - Math.max(b.width, b.height));
    for (const { cols, rows, pitch, width, height } of layouts) {
      const tiles = [], occupied = new Map(), reserved = new Set(), nodes = [], powered = new Set();
      const joined = { items: {}, liquids: {}, products: {}, excess: null, excesses: [], seeds: [], byproducts: [],
        ...(native ? { planet: 'erekir' } : {}), powered: [], node: ports.node, ...(ports.powerFeed ? { powerFeed: ports.powerFeed } : {}) };
      if (ports.generation) joined.generation = Object.fromEntries(
        Object.entries(ports.generation).map(([key, rate]) => [key, rate * copies]));
      if (ports.overdrive) joined.overdrive = { ...ports.overdrive, at: [], feeds: [], targets: [] };
      const reserves = (x, y) => {
        const k = key(x, y);
        if (reserved.has(k)) return false;
        reserved.add(k);
        return true;
      };
      let safe = true;
      for (let i = 0; i < copies && safe; i++) {
        const ox = i % cols * (lay.width + pitch), oy = Math.floor(i / cols) * (lay.height + pitch + verticalClearance);
        const at = ([x, y]) => [x + ox, y + oy];
        const move = p => ({ ...p, at: at(p.at), ...(p.mark ? { mark: at(p.mark) } : {}), ...(p.craftAt ? { craftAt: at(p.craftAt) } : {}) });
        const map = new Map();
        for (const t of lay.tiles) {
          const tile = { ...t, x: t.x + ox, y: t.y + oy, copy: i,
            config: t.config?.links ? { links: [...t.config.links] } : t.config };
          tiles.push(tile);
          map.set(key(t.x, t.y), tile);
          if (isNode(t)) nodes.push(tile);
          for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) {
            const x = tile.x + dx - half(t), y = tile.y + dy - half(t);
            occupied.set(key(x, y), tile);
          }
        }
        for (const p of ports.powered ?? []) {
          powered.add(map.get(key(...p)));
          joined.powered.push(at(p));
        }
        const clearPort = (p, sign) => {
          const t = map.get(key(...p.at)), [dx, dy] = dirs[t.rot];
          if (!reserves(t.x + sign * dx, t.y + sign * dy)) safe = false;
        };
        for (const k of ['items', 'liquids']) for (const [res, ps] of Object.entries(ports[k])) for (const p of ps) {
          append(joined[k], res, move(p));
          clearPort(p, -1);
        }
        for (const [res, p] of Object.entries(ports.products)) {
          joined.products[res] ??= { ...move(p), rate: p.rate * copies, outlets: [] };
          for (const o of p.outlets ?? [p]) {
            joined.products[res].outlets.push(move(o));
            if (o.kind !== 'unit') clearPort(o, 1);
            else {
              const [x, y] = at(o.mark), [dx, dy] = dirs[sides.indexOf(o.side)];
              const t = map.get(key(...o.at)), span = Math.min(3, half(t));
              for (let d = 1; d <= 4; d++) for (let w = -span; w <= span; w++) {
                if (!reserves(x + dx * d - dy * w, y + dy * d + dx * w)) safe = false;
              }
            }
          }
        }
        for (const p of ports.byproducts) { joined.byproducts.push(move(p)); clearPort(p, 1); }
        for (const p of ports.seeds) joined.seeds.push(move(p));
        if (ports.excess) {
          joined.excesses.push(at(ports.excess));
          clearPort({ at: ports.excess }, 1);
        }
        if (ports.overdrive) {
          for (const k of ['at', 'targets']) joined.overdrive[k].push(...ports.overdrive[k].map(at));
          joined.overdrive.feeds.push(...ports.overdrive.feeds.map(ps => ps.map(at)));
        }
      }
      // A projector fed from its own copy's outlet is part of that fuel line; keep it.
      if (joined.overdrive && !joined.overdrive.internal) {
        const od = joined.overdrive;
        const center = p => {
          const t = occupied.get(key(...p)), d = (t.size - 1) / 2 - half(t);
          return [t.x + d, t.y + d];
        };
        for (let i = od.at.length - 1; i >= 0; i--) {
          if (!od.targets.every(p => {
            const [x, y] = center(p);
            return od.at.some((a, j) => {
              if (i === j) return false;
              const [cx, cy] = center(a);
              return Math.hypot(cx - x, cy - y) <= od.range - .25;
            });
          })) continue;
          const removed = new Set([od.at[i], ...od.feeds[i]].map(p => key(...p)));
          for (const p of od.feeds[i]) {
            const t = occupied.get(key(...p)), [dx, dy] = dirs[t.rot];
            reserved.delete(key(t.x - dx, t.y - dy));
          }
          od.at.splice(i, 1); od.feeds.splice(i, 1);
          joined.powered = joined.powered.filter(p => !removed.has(key(...p)));
          for (const n of nodes) n.config.links = n.config.links.filter(([dx, dy]) => !removed.has(key(n.x + dx, n.y + dy)));
          for (const [res, ps] of Object.entries(joined.items)) {
            joined.items[res] = ps.filter(p => !removed.has(key(...p.at)));
            if (!joined.items[res].length) delete joined.items[res];
          }
          for (let j = tiles.length - 1; j >= 0; j--) {
            const t = tiles[j];
            if (!removed.has(key(t.x, t.y))) continue;
            for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) {
              occupied.delete(key(t.x + dx - half(t), t.y + dy - half(t)));
            }
            tiles.splice(j, 1);
          }
        }
      }
      if (joined.powerFeed && !reserves(...joined.powerFeed)) safe = false;
      if (!safe || [...reserved].some(k => occupied.has(k))) continue;
      // Do not let adjacent copies dump items or liquids into one another.
      for (const [k, a] of occupied) {
        const [x, y] = k.split(',').map(Number);
        for (const [dx, dy] of [dirs[R], dirs[U]]) {
          const b = occupied.get(key(x + dx, y + dy));
          if (b && a.copy !== b.copy && !isNode(a) && !isNode(b)) safe = false;
        }
      }
      if (native) for (const a of tiles) if (a.block === 'duct-bridge' || a.block === 'reinforced-bridge-conduit') {
        const [dx, dy] = dirs[a.rot];
        for (let d = 1; d <= 4; d++) {
          const b = occupied.get(key(a.x + dx * d, a.y + dy * d));
          if (b?.block !== a.block) continue;
          if (b.copy !== a.copy) safe = false;
          break;
        }
      }
      if (!safe) continue;
      if (nodes.length && !native) {
        const connected = new Set([0]);
        const reach = (a, b) => Math.hypot(a.x - b.x, a.y - b.y) <= RANGE;
        const join = (a, b) => { a.config.links.push([b.x - a.x, b.y - a.y]); b.config.links.push([a.x - b.x, a.y - b.y]); };
        while (connected.size < copies) {
          const starts = nodes.filter(n => connected.has(n.copy) && n.config.links.length < MAX_LINKS);
          const goals = nodes.filter(n => !connected.has(n.copy) && n.config.links.length < MAX_LINKS);
          const queue = starts.map(n => ({ ...n, origin: n })), seen = new Set();
          let linked = false;
          for (let i = 0; i < queue.length; i++) {
            const p = queue[i], b = goals.find(b => reach(p, b));
            if (b) {
              let next = b;
              for (let q = p; q; q = q.prev) {
                if (q.origin) { join(q.origin, next); break; }
                const n = { block: 'power-node', x: q.x, y: q.y, size: 1, rot: 0, config: { links: [] }, copy: b.copy };
                join(n, next); tiles.push(n); nodes.push(n); occupied.set(key(n.x, n.y), n); next = n;
              }
              connected.add(b.copy);
              linked = true;
              break;
            }
            for (let x = Math.max(0, p.x - RANGE); x <= Math.min(width - 1, p.x + RANGE); x++) {
              for (let y = Math.max(0, p.y - RANGE); y <= Math.min(height - 1, p.y + RANGE); y++) {
                const k = key(x, y);
                if (!seen.has(k) && !occupied.has(k) && !reserved.has(k) && reach(p, { x, y })) {
                  seen.add(k); queue.push({ x, y, prev: p });
                }
              }
            }
          }
          if (!linked) { safe = false; break; }
        }
      }
      if (nodes.length && native) {
        const linked = new Set(), all = new Set([...powered, ...nodes]);
        const visit = t => {
          if (linked.has(t)) return;
          linked.add(t);
          for (const [dx, dy] of dirs) for (let i = 0; i < t.size; i++) {
            const x = dx < 0 ? t.x - half(t) : dx > 0 ? t.x - half(t) + t.size - 1 : t.x - half(t) + i;
            const y = dy < 0 ? t.y - half(t) : dy > 0 ? t.y - half(t) + t.size - 1 : t.y - half(t) + i;
            for (let d = 1; d <= 10; d++) {
              const k = key(x + dx * d, y + dy * d), b = occupied.get(k);
              if (k === key(...joined.powerFeed)) break;
              if (!all.has(b)) continue;
              if (isNode(t) || isNode(b)) visit(b);
              break;
            }
          }
        };
        const root = occupied.get(key(...joined.node));
        visit(root);
        while (linked.size < all.size) {
          let winner, coverage = linked.size;
          for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
            const k = key(x, y);
            if (occupied.has(k) || reserved.has(k)) continue;
            const t = { block: 'beam-node', x, y, size: 1, rot: 0, config: null };
            occupied.set(k, t); all.add(t); linked.clear(); visit(root);
            if (linked.has(t) && linked.size - 1 > coverage) { winner = t; coverage = linked.size - 1; }
            occupied.delete(k); all.delete(t);
          }
          if (!winner) { safe = false; break; }
          tiles.push(winner); occupied.set(key(winner.x, winner.y), winner);
          all.add(winner); linked.clear(); visit(root);
        }
      }
      if (safe) {
        const result = packInlets({ tiles, width, height, ports: joined, phase: lay.phase, rows: lay.rows, cols, stacks: rows, gap: pitch, balancedEight });
        if (result) return result;
      }
    }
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
      else if (c.unit) { u8(5); u8(6); u16(ids[c.unit]); }                              // content: unit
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

  // `overdrive.internal` lists fuels the factory makes itself, by burn rate per
  // projector. Each copy then makes enough for its own projectors plus 10%,
  // even while its fuel crafters are unboosted: they sit inside the projector's
  // range, so the projector could never start (or recover) otherwise.
  function factory(plan, { erekir = false, overdrive, noExcess = false, generation, gameVersion } = {}) {
    const hasBus = plan.tail.length || plan.lines.some(s => keys(s.inputs).length) ||
      plan.unitLanes.some(l => l.chain.some(s => keys(s.inputs).length));
    const fuelBurn = overdrive?.internal ?? {};
    const fueled = keys(fuelBurn).length > 0;
    const fuelFor = boosters => Object.fromEntries(Object.entries(fuelBurn).map(([res, burn]) => [res, burn * 1.1 * (overdrive.mult ?? 1) * boosters]));
    const generator = plan.lines.find(s => s.generation);
    const generatorsFor = (copies, draw = 0) => Math.max(1, Math.ceil((generation.target / copies + draw) / generator.generation - 1e-9));
    const sized = (copies, boosters = 1, generators = generator ? generatorsFor(copies) : 0) =>
      Object.assign(feed(plan, copies, { erekir, extra: fuelFor(boosters), generators }), { boosters, generators });
    const fuelOd = fed => fueled ? { ...overdrive, internal: fuelFor(fed.boosters) } : overdrive;
    // Without an item bus there is nothing to jam or spill.
    const jamFree = noExcess && hasBus;
    const first = sized(1);
    const itemCap = erekir ? DUCT_MAX : BUS_MAX;
    const internalLiquids = f => Object.entries(f.liquidRates).map(([k, r]) => [k,
      Object.hasOwn(f.liquids, k) ? f.liquidOutputRates[k] : r]);
    // A machine that drinks more than one external pipe carries gets several
    // inlets during layout; only shared internal circuits limit the copy count.
    const pipesFit = f => internalLiquids(f).every(([, r]) => r <= PIPE_MAX + 1e-9);
    const tryVerifiedFolded = () => {
      const [lane] = plan.unitLanes;
      if (String(gameVersion) !== '160.8' || erekir || noExcess || overdrive || plan.tail.length ||
          plan.unitLanes.length !== 1 || keys(plan.targets).length !== 1 || plan.credits.size ||
          !['ground-factory', 'air-factory', 'naval-factory'].includes(lane.chain[0].block) ||
          lane.chain.some(s => s.needsErekir)) return;
      const tiers = lane.chain.slice(1).map(s => s.block).join();
      const four = 'additive-reconstructor,multiplicative-reconstructor,exponential-reconstructor';
      const stock = plan.lines.map(s => s.block).sort().join();
      const ratio = plan.targets[lane.res] / lane.chain.at(-1).unitRate;
      let copies, profiles;
      if (tiers === four + ',tetrative-reconstructor' &&
          stock === 'graphite-press,kiln,phase-weaver,plastanium-compressor,silicon-smelter,surge-smelter' &&
          ['reign', 'toxopid', 'eclipse', 'corvus', 'oct', 'omura', 'navanax'].includes(lane.res)) {
        if (Math.abs(ratio - 1) < 1e-9) {
          copies = 2;
          profiles = [{ fold: 35 }];
        } else if (Math.abs(ratio - 4) < 1e-9) {
          copies = 5;
          profiles = [{ fold: 33 }, { fold: 33, foldOrder: 1 }, { fold: 33, foldOrder: 2, compactAcross: true }];
        }
      } else if (tiers === four && Math.abs(ratio - 4) < 1e-9 &&
          ['scepter', 'quad', 'vela', 'sei', 'antumbra', 'arkyid', 'aegires'].includes(lane.res) &&
          stock === 'graphite-press,kiln,plastanium-compressor,silicon-smelter') {
        copies = 5;
        profiles = [{ fold: 25 }, { fold: 31 }];
      }
      if (!profiles) return;
      const fed = sized(copies);
      if (fed.why || !fed.unitFits || !pipesFit(fed) || fed.products[lane.res].atLeast ||
          keys(fed.liquids).sort().join() !== 'cryofluid,oil') return;
      let lay;
      for (const profile of profiles) {
        let candidate;
        try {
          candidate = layout(fed.stages, { ...fed, bankedLanes: true, compact: true, ...profile, credits: plan.credits });
        } catch (err) {
          if (!/^(no jam-free |no conduit route for |no room for |a power node cannot reach|power nodes could not be joined|invalid item bridge link)/.test(err.message)) throw err;
          continue;
        }
        if (Math.max(candidate.width, candidate.height) > SCHEM_MAX || !inletsPacked(candidate)) continue;
        if (!lay || candidate.width * candidate.height < lay.width * lay.height) lay = candidate;
      }
      if (!lay) return;
      const at = new Map(lay.tiles.map(t => [`${t.x},${t.y}`, t]));
      const { items, liquids } = lay.ports;
      if (keys(items).length !== keys(fed.raw).length || keys(liquids).length !== keys(fed.liquids).length) return;
      for (const [res,needed] of Object.entries(fed.raw)) {
        const ports = items[res] ?? [];
        if (Math.abs(sum(ports.map(p => p.rate)) - needed) > 1e-9) return;
        for (const p of ports) {
          const t = at.get(p.at.join()), hop = t?.config?.point;
          if (!(p.rate > 0 && p.rate <= BUS_MAX_PHASE + 1e-9) || t?.block !== PHASE || !hop ||
              at.get(`${t.x + hop[0]},${t.y + hop[1]}`)?.block !== PHASE) return;
        }
      }
      for (const [res,needed] of Object.entries(fed.liquids)) {
        const ports = liquids[res] ?? [];
        if (sum(ports.map(p => p.rate)) + 1e-9 < needed ||
            ports.some(p => !(p.rate > 0 && p.rate <= PIPE_MAX_EXTERNAL + 1e-9))) return;
      }
      return { fed, lay, phase: true, copies, foldedFast: tiers !== four };
    };
    const tryVerifiedBanked = () => {
      // Validate only stock ground T5 chains with external dome fuel and
      // liquids, in the measured payload utilization band. Changed graphs,
      // unboosted factories and other versions keep their existing search.
      const [lane] = plan.unitLanes;
      const stock = 'silicon-smelter,graphite-press,kiln,plastanium-compressor,surge-smelter,phase-weaver';
      if (String(gameVersion) !== '160.8' || erekir || noExcess || fueled || overdrive?.block !== 'overdrive-dome' ||
          plan.unitLanes.length !== 1 || lane.chain.length !== 5 || lane.chain[0].block !== 'ground-factory' ||
          lane.chain.some(s => s.naval || s.needsErekir) || keys(plan.targets).length !== 1 || plan.tail.length ||
          plan.credits.size || plan.lines.map(s => s.block).join() !== stock) return;
      const copies = 2, fed = sized(copies);
      if (fed.why || !fed.unitFits || !pipesFit(fed) || fed.products[lane.res].atLeast ||
          keys(fed.liquids).sort().join() !== 'cryofluid,oil') return;
      const utilization = fed.products[lane.res].rate / lane.chain.at(-1).unitRate;
      if (utilization < .726 || utilization > .809) return;
      let lay;
      try {
        lay = layout(fed.stages, { ...fed, overdrive, bankedLanes: true, compact: true, credits: plan.credits });
      } catch (err) {
        if (!/^(no jam-free |no conduit route for |no room for |a power node cannot reach|power nodes could not be joined|invalid item bridge link)/.test(err.message)) throw err;
        return;
      }
      if (Math.max(lay.width, lay.height) > SCHEM_IMPORT_MAX) return;
      const { items, liquids } = lay.ports;
      const at = new Map(lay.tiles.map(t => [`${t.x},${t.y}`, t]));
      // Rates must match the real inlet blocks. Full ports start a configured
      // phase jump; a slow local feeder cannot stand in for a second full port.
      for (const [res, ps] of Object.entries(items)) {
        if (sum(ps.map(p => p.rate)) + 1e-9 < (fed.raw[res] ?? 0) ||
            ps.filter(p => p.rate < BUS_MAX_PHASE - 1e-9).length > 1) return;
        for (const p of ps) {
          if (!(p.rate > 0 && p.rate <= BUS_MAX_PHASE + 1e-9)) return;
          if (p.rate < BUS_MAX_PHASE - 1e-9) continue;
          const t = at.get(p.at.join()), hop = t?.config?.point;
          if (t?.block !== PHASE || !hop || at.get(`${t.x + hop[0]},${t.y + hop[1]}`)?.block !== PHASE) return;
        }
      }
      if (keys(fed.raw).some(res => !items[res])) return;
      // Check each inlet after liquid splitting and headroom, not just the
      // steady-state balance that went into planning.
      for (const [res, needed] of Object.entries(fed.liquids)) {
        const ps = liquids[res] ?? [];
        if (sum(ps.map(p => p.rate)) + 1e-9 < needed ||
            ps.some(p => !(p.rate > 0 && p.rate <= PIPE_MAX_EXTERNAL + 1e-9))) return;
      }
      return { fed, lay, phase: true, copies };
    };
    const fits = (f, max, load, raw) => !f.why && f.unitFits &&
      Math.max(load, f.productBelt, ...(raw ?? Object.values(f.raw))) <= max + 1e-9 && f.belt <= itemCap + 1e-9 && pipesFit(f);
    const meetsUnitUtilization = fed => plan.unitLanes.every(lane =>
      fed.products[lane.res].rate + 1e-9 >= lane.chain.at(-1).unitRate * unitUtilizationFloor(lane));
    let why = first.why;
    const failure = f => {
      if (why || f.why) return { why: why ?? f.why };
      const max = hasBus && !erekir ? BUS_MAX_PHASE : itemCap;
      if (!f.unitFits) return { why: 'the requested unit rate exceeds the payload lane capacity at the supported copy count' };
      const source = Object.entries(f.raw).find(([, rate]) => rate > max + 1e-9);
      if (source) return { why: `${source[0]} needs ${+source[1].toFixed(2)} items/s on a remaining shared route limited to ${max} items/s` };
      const fluid = internalLiquids(f).find(([, rate]) => rate > PIPE_MAX + 1e-9);
      if (fluid) return { why: `${fluid[0]} needs ${+fluid[1].toFixed(2)} units/s in a shared internal circuit limited to ${PIPE_MAX} units/s` };
      if (f.belt > itemCap + 1e-9) return { why: `a remaining crafter pickup needs ${+f.belt.toFixed(2)} items/s but carries at most ${itemCap} items/s` };
      if (f.productBelt > max + 1e-9) return { why: `the shared product outlet needs ${+f.productBelt.toFixed(2)} items/s (limit ${max} items/s)` };
      return { why: `the remaining shared item circuit needs ${+Math.min(f.load, f.stagedLoad).toFixed(2)} items/s (limit ${max} items/s)` };
    };
    // Compact only the chosen wiring: it's the slowest step of a layout.
    const squeeze = option => {
      if (!option) return option;
      const { args, ...rest } = option;
      let lay;
      try {
        lay = layout(rest.fed.stages, { ...args, compact: true });
      } catch {
        return rest; // keep the uncompacted wiring
      }
      return Math.max(lay.width, lay.height) <= SCHEM_MAX && lay.width * lay.height <= option.lay.width * option.lay.height ? { ...rest, lay } : rest;
    };
    const packed = option => {
      if (!option) return;
      const fitting = option.args ? squeeze(option) : option;
      const backpressure = jamFree && !fitting.lay.ports.excess && !fitting.fed.stages.some(s => s.random);
      // Separate feeds previously metered each minimum-rate product. Once
      // joined, an earlier producer can run at full speed, so use the
      // planner's starvation-safe raw budget instead of those smaller shares.
      const minimum = backpressure && keys(fitting.lay.ports.products).length > 1 &&
        Object.values(fitting.lay.ports.products).every(p => p.kind === 'item' && p.atLeast);
      const raw = minimum ? fitting.fed.raw : {};
      const result = packInlets(fitting.lay, backpressure, raw) ??
        (fitting.lay !== option.lay ? packInlets(option.lay, backpressure, raw) : null);
      if (result) return { ...fitting, lay: result, phase: result.phase };
      why = 'the item inlets could not be combined into full feeds and one remainder per item';
    };
    // Deep No excess banks have room for at most the verified low-rate
    // candidates. Avoid repeatedly trying the wider banks on large lanes;
    // keep the ordinary No excess search available at every copy count.
    const deepBank = plan.unitLanes.filter(l => l.chain.length >= 5).map(l => l.res);
    let deepBankTries = 0;
    const tryLayout = (fed, copies, fuelNear = false) => {
      if (fed.why) return;
      if (generator && fed.generators * generator.size ** 2 > SCHEM_MAX ** 2) {
        why = `the generators alone exceed the game's ${SCHEM_MAX}-tile schematic size limit`;
        return;
      }
      const tryDirect = parallel => {
        const dedicated = pipesFit(fed) && directPorts(fed.stages, fed.raw, fed.products, erekir, parallel);
        if (dedicated) {
          try {
            const args = { ...fed, erekir, dedicated, overdrive: fuelOd(fed), fuelNear };
            const lay = layout(fed.stages, args);
            if (Math.max(lay.width, lay.height) <= SCHEM_MAX) return { fed, lay, phase: false, copies, args };
          } catch (err) {
            // If close-packed ports leave no room for pipes or beam power,
            // retain the normal wiring at this copy count.
            if (!/^(no conduit route for |no room for|no Erekir beam route|a power node cannot reach)/.test(err.message)) throw err;
          }
        }
      };
      const direct = packed(tryDirect(false));
      if (direct) return direct;
      if (jamFree) {
        let banked;
        if (!erekir && !fueled && !overdrive && fed.unitFits && pipesFit(fed) &&
            (copies < 10 && fed.stages.length <= 8 && fed.stages.every(s => s.count <= 12)) &&
            (!deepBank.length || deepBankTries < 3 &&
              deepBank.every(res => fed.products[res].rate <= 1 / 300 + 1e-9))) {
          if (deepBank.length) deepBankTries++;
          try {
            const args = { ...fed, overdrive, bankedLanes: true, compact: true, credits: plan.credits };
            const lay = layout(fed.stages, args);
            if (Math.max(lay.width, lay.height) <= SCHEM_MAX && inletsPacked(lay)) banked = { fed, lay, phase: true, copies };
          } catch (err) {
            if (!/^(no jam-free |no conduit route for |no room for |a power node cannot reach|power nodes could not be joined|invalid item bridge link)/.test(err.message)) throw err;
          }
        }
        // Only layouts with a separate path for every item: nothing needs an EXCESS exit.
        if (!erekir && fed.unitFits) {
          for (const lanePitch of [2, 3]) {
            try {
              const args = { ...fed, overdrive: fuelOd(fed), lanes: true, lanePitch, credits: plan.credits, fuelNear };
              const lay = layout(fed.stages, args);
              if (Math.max(lay.width, lay.height) <= SCHEM_MAX) {
                const option = packed({ fed, lay, phase: false, copies, args });
                if (option) return banked && banked.lay.width * banked.lay.height < option.lay.width * option.lay.height ? banked : option;
              } else why = `the jam-free wiring exceeds the game's ${SCHEM_MAX}-tile schematic size limit`;
              break;
            } catch (err) {
              if (!/^(no jam-free |no conduit route for |no room for a (?:bridge-conveyor|power-node) relay|a power node cannot reach|power nodes could not)/.test(err.message) &&
                  !(overdrive && /within overdrive range|overdrive fuel/.test(err.message))) throw err;
              why = err.message;
              if (!err.message.endsWith('relay')) break;
            }
          }
        }
        // Parallel outlets would split the fuel tap's surplus unevenly.
        return banked || (fueled ? undefined : packed(tryDirect(true)));
      }
      // Several wirings can work. Keep the one with the smallest footprint
      // (the first of equal ones, in the order below).
      const options = [];
      if (erekir && fed.stages.length > 1 && pipesFit(fed) &&
          fed.stages.every(s => !s.lane && !s.random && !s.guard && !s.sortOutput && !s.discardItems &&
            !s.returnItems && !s.cyclic?.length && (!keys(s.inputs).length || (s.count === 1 || keys(s.inputs).length === 1)) &&
            keys(s.inputs).every(k => Object.hasOwn(fed.raw, k) && fed.raw[k] <= DUCT_MAX &&
              fed.stages.filter(other => k in other.inputs).length === 1) &&
            keys(s.itemOutputs).length <= 1 && keys(s.itemOutputs).every(k =>
              fed.products[k] && s.itemOutputs[k] * s.count <= DUCT_MAX))) {
        for (const isolatedItems of [7, 11, 16, 22, 32]) {
          try {
            const args = { ...fed, erekir, isolatedItems };
            const lay = layout(fed.stages, args);
            if (Math.max(lay.width, lay.height) <= SCHEM_MAX) options.push({ fed, lay, phase: false, copies, args });
          } catch (err) {
            if (!/^(no conduit route for |no room for |no Erekir beam route)/.test(err.message)) throw err;
          }
        }
      }
      const area = o => o.lay.width * o.lay.height;
      for (const phase of hasBus && !erekir ? [false, true] : [false]) {
        // Phase conveyors cost phase fabric: only use them when needed.
        if (phase && options.length) {
          if (options.some(o => inletsPacked(o.lay))) break;
        }
        const max = phase ? BUS_MAX_PHASE : itemCap;
        for (const [staged, pack] of [false, true].flatMap(staged => [0, ...(erekir ? [] : [16, 24, 32, 48, 64])].map(w => [staged, w]))) {
          if (!fits(fed, max, staged ? fed.stagedLoad : fed.load) ||
              staged && !Object.values(fed.rawAt).some(row => row > 0)) continue;
          try {
            const args = { ...fed, phase, erekir, overdrive: fuelOd(fed), pack, fuelNear, inletRows: staged ? fed.rawAt : {},
              load: staged ? fed.stagedLoad : fed.load, busMax: max };
            const lay = layout(fed.stages, args);
            if (Math.max(lay.width, lay.height) <= SCHEM_MAX) { options.push({ fed, lay, phase, copies, args }); continue; }
            why = `the wiring exceeds the game's ${SCHEM_MAX}-tile schematic size limit`;
          } catch (err) {
            if (!(pack && /^(no room for|a power node cannot reach|power nodes could not be joined|invalid item bridge link)/.test(err.message)) &&
                !err.message.startsWith('no conduit route for ') &&
                !(overdrive && /within overdrive range|overdrive fuel/.test(err.message)) &&
                !(erekir && /^(no room for|no Erekir beam route)/.test(err.message)) &&
                !(staged && /^no room for (?:an item inlet feed|(?:a )?(?:phase|bridge)-conveyor)/.test(err.message))) throw err;
            why = err.message;
          }
        }
        for (const { inlets, load } of fed.distributed) {
          if (!fits(fed, max, load, inlets.flat().map(p => p.rate))) continue;
          for (const pack of erekir ? [0] : [0, 16, 24, 32, 48, 64]) {
            try {
              const args = { ...fed, phase, erekir, overdrive: fuelOd(fed), inletsByRow: inlets, pack, load, busMax: max, fuelNear };
              const lay = layout(fed.stages, args);
              if (Math.max(lay.width, lay.height) <= SCHEM_MAX) options.push({ fed, lay, phase, copies, args });
            } catch (err) {
              if (!/^(no room for |no conduit route for |no Erekir beam route)/.test(err.message) &&
                  !(pack && /^(a power node cannot reach|power nodes could not be joined|invalid item bridge link)/.test(err.message))) throw err;
              why = err.message;
            }
          }
        }
      }
      // The flush belt snake, for item-only Serpulo chains (it checks its own belt load).
      // The flush belt has no outlet gate to tap overdrive fuel from.
      const flushable = !erekir && !fueled && fits(fed, BUS_MAX, 0) && !fed.stages.some(s => s.returnItems || s.cyclic?.length || s.guard || s.naval ||
          // Packed pipes haven't kept up with made-here liquids (spore pods
          // from extractor water ran 20% short), so liquids must come from outside.
          (s.lane ?? [s]).some(t => t.needsErekir || keys(t.liquidOutputs).length) ||
          // A crafter that waits for two made-here items lets the one that
          // arrives first pass by to EXCESS (seen in game for blast compound).
          !s.lane && keys(s.inputs).filter(k => !Object.hasOwn(fed.raw, k)).length > 1 ||
          keys(s.liquidDirs ?? {}).length) && fed.stages.filter(s => s.lane).length <= 1 &&
        !Object.values(fed.products).some(p => p.naval) && keys(fed.raw).length > 0;
      if (flushable) {
        {
          for (const flush of [6, 8, 10, 12, 16, 20, 24, 32]) for (const flushMode of [0, 1, 2, 3]) {
            if (flushMode & 2 && !fed.stages.some(s => s.lane)) continue;
            try {
              const args = { ...fed, erekir, overdrive, flush, flushMode };
              const lay = layout(fed.stages, args);
              if (Math.max(lay.width, lay.height) <= SCHEM_MAX) options.push({ fed, lay, phase: false, copies, args });
            } catch (err) {
              // An optional wiring: any failure leaves the other options.
              if (!/^(no room for|no conduit route|flush rows|a power node cannot reach|power nodes could not be joined|overdrive is not buildable)/.test(err.message) &&
                  !(overdrive && err.message.includes('within overdrive range'))) throw err;
            }
          }
        }
      }
      options.sort((a, b) => area(a) - area(b));
      let best;
      // Skip equivalent broken guesses quickly: the route search is
      // optional, but any layout we return must have valid inlets.
      let joins = 0;
      for (const o of options) {
        if (!inletsPacked(o.lay) && joins++ >= 3) continue;
        const candidate = packed(o);
        if (candidate && (!best || area(candidate) < area(best))) best = candidate;
        if (best && inletsPacked(o.lay)) break;
      }
      // Choose parallel feeds only if the packed result is actually smaller
      // or no shared wiring works.
      // Parallel outlets would split the fuel tap's surplus unevenly.
      const separate = fueled ? undefined : tryDirect(true);
      const parallel = separate && (!best || area(separate) < area(best)) ? packed(separate) : undefined;
      return parallel && (!best || area(parallel) < area(best)) ? parallel : best;
    };
    // Size the fuel for the projectors a layout actually places, then lay it
    // out again. More fuel never needs fewer projectors, so this settles fast.
    const tryFueled = (fed, copies) => {
      for (let i = 0; i < (generator ? 12 : 4); i++) {
        let f = tryLayout(fed, copies);
        if (fueled) {
          const near = tryLayout(fed, copies, true);
          if (near && (!f || near.lay.width * near.lay.height < f.lay.width * f.lay.height)) f = near;
        }
        if (!f) return;
        if (generator && generation.net) {
          // Rounding up machines and adding powered transport changes the
          // budget. Size fuel for the whole generators and lay it out again.
          const draw = sum(f.lay.tiles.map(t => generation.draw(t.block)));
          const n = generatorsFor(copies, draw);
          if (n > fed.generators) {
            why = 'this layout cannot sustain its rated load and requested net power with the selected generator and fuel chain';
            fed = sized(copies, fed.boosters, n);
            continue;
          }
        }
        const placed = f.lay.ports.overdrive?.at.length ?? 0;
        if (!fueled || placed <= fed.boosters) return f;
        fed = sized(copies, placed, fed.generators);
      }
    };
    // The normal Horizon layout is smaller per request. A whole tiled
    // export at this verified rate needs separate lanes so uneven delivery
    // during startup cannot clog the mixed bus.
    const horizonTile = () => {
      if (erekir || overdrive || gameVersion !== '160.8' || plan.tail.length || plan.credits.size ||
          keys(plan.targets).length !== 1 || Math.abs((plan.targets.horizon ?? 0) - .4) > 1e-9 ||
          plan.unitLanes.length !== 1 || plan.unitLanes[0].chain.map(s => s.key).join() !==
            'air-factory:flare,additive-reconstructor:horizon' || plan.lines.map(s => s.key).sort().join() !==
            'graphite-press,silicon-smelter') return;
      const copies = 8, fed = sized(copies);
      if (fed.why || !fed.unitFits || !pipesFit(fed) || keys(fed.raw).length !== 2 ||
          Math.abs((fed.raw.coal ?? 0) - 6.75) > 1e-9 || Math.abs((fed.raw.sand ?? 0) - 5.5) > 1e-9) return;
      try {
        const layoutArgs = { ...fed, lanes: true, lanePitch: 2, compact: true, credits: plan.credits };
        const bank = layout(fed.stages, { ...layoutArgs, bankedLanes: true });
        if (bank.width === 13 && bank.height === 24 && inletsPacked(bank)) {
          const tile = tileCopies(bank, copies, { balancedEight: true, pitches: [2] });
          if (tile) return { lay: tile, copies };
        }
        const lay = packInlets(layout(fed.stages, layoutArgs), true);
        if (lay?.width !== 15 || lay.height !== 25) return;
        const tile = tileCopies(lay, copies, { balancedEight: true, verticalClearance: 7 });
        if (tile) return { lay: tile, copies };
      } catch {
        // Keep the normal individual copies if the optional tile cannot route.
      }
    };
    // Whole buildings make transport load nonmonotonic. Check each copy
    // count for normal requests; use a bounded search for very large rates.
    const scan = 64;
    const total = f => f.lay.width * f.lay.height * f.copies;
    // The stock folded profiles need fewer copies and fit in the editor's
    // normal size. Their mixed-bus counterparts cannot export as one tiled
    // schematic, so there is no older combined layout to retain here.
    const folded = tryVerifiedFolded();
    if (folded?.foldedFast) return folded;
    const banked = folded ?? tryVerifiedBanked();
    for (let copies = 1; copies <= scan; copies++) {
      let f = tryFueled(copies === 1 ? first : sized(copies), copies);
      if (!f) continue;
      // A few more, smaller copies can take less room in total (each copy's
      // belt carries less). Take them only for a clear saving.
      const limit = total(f) * .88;
      let best = f;
      for (let more = copies + 1; more <= Math.min(scan, copies + 3); more++) {
        const g = tryFueled(sized(more), more);
        // A smaller total footprint cannot justify idling the final reconstructor below its tier floor.
        if (g && meetsUnitUtilization(g.fed) && total(g) <= limit && total(g) < total(best)) best = g;
      }
      const winner = banked && meetsUnitUtilization(banked.fed) && total(banked) < total(best) ? banked : best;
      const tileFallback = winner !== f && f.copies > 1 ? { lay: f.lay, copies: f.copies } : undefined;
      return tileFallback || plan.targets.horizon && winner.copies > 1 ? { ...winner, tileFallback, horizonTile } : winner;
    }
    if (banked) return banked;
    if (jamFree) {
      // Very large rates: double the copies until one fits, then look back
      // for fewer. Whole buildings make fits nonmonotonic, so scan every
      // count past 64 up to a bound of 1024 and bisect only above that.
      let lo = scan, found = null;
      for (let hi = scan * 2; hi <= 1 << 20; lo = hi, hi *= 2) if ((found = tryFueled(sized(hi), hi))) break;
      if (found) {
        let hi = found.copies;
        if (hi <= 1024) {
          // A failed doubling probe doesn't rule out smaller counts.
          for (let copies = scan + 1; copies < hi; copies++) {
            const f = tryFueled(sized(copies), copies);
            if (f) return f;
          }
        } else while (hi - lo > 1) {
          const mid = Math.floor((lo + hi) / 2), f = tryFueled(sized(mid), mid);
          if (f) { found = f; hi = mid; } else lo = mid;
        }
        return found;
      }
    }
    if (jamFree) return { why: why ?? first.why ?? (erekir ?
      'no jam-free layout: on Erekir only a single machine type fed directly avoids the shared bus' :
      'no jam-free layout fits within the game\'s schematic size limit') };
    const canFit = f => fits(f, hasBus && !erekir ? BUS_MAX_PHASE : itemCap, Math.min(f.load, f.stagedLoad));
    let lo = scan, hi = scan * 2;
    for (let f = sized(hi); !canFit(f); f = sized(hi)) {
      if (hi >= 1e9) return failure(f);
      lo = hi; hi *= 2;
    }
    while (hi - lo > 1) {
      const mid = Math.floor((lo + hi) / 2);
      if (canFit(sized(mid))) hi = mid;
      else lo = mid;
    }
    for (let attempt = 0; attempt < 4; attempt++, hi *= 2) {
      const f = tryFueled(sized(hi), hi);
      if (f) return f;
    }
    return failure(sized(hi));
  }

  // The connections the game draws for a layout: item and liquid bridge links,
  // power node lasers and Erekir beams. `powered(block)` says whether a block
  // takes power, so beams know where they stop. Each link is [kind, from, to],
  // with kind 'bridge', 'power' (node laser) or 'beam', and from/to as tiles
  // or bare {x, y} cells.
  function links(lay, powered) {
    const key = (x, y) => `${x},${y}`;
    const cells = new Map(), origin = new Map(), out = [], seen = new Set();
    for (const t of lay.tiles) {
      const size = t.size ?? 1, off = Math.floor((size - 1) / 2);
      origin.set(key(t.x, t.y), t);
      for (let x = t.x - off; x < t.x - off + size; x++) for (let y = t.y - off; y < t.y - off + size; y++) cells.set(key(x, y), t);
    }
    const add = (kind, a, b) => {
      const id = [a, b].map(t => key(t.x, t.y)).sort().join(' ');
      if (!seen.has(id)) { seen.add(id); out.push([kind, a, b]); }
    };
    const to = (t, [dx, dy]) => origin.get(key(t.x + dx, t.y + dy)) ?? { x: t.x + dx, y: t.y + dy };
    for (const t of lay.tiles) {
      const c = t.config;
      if (c?.point) add('bridge', t, to(t, c.point));
      if (c?.links) for (const p of c.links) add('power', t, to(t, p));
      // Duct bridges and reinforced bridge conduits link to the first one of
      // their own kind up to 4 tiles ahead.
      if (t.block === 'duct-bridge' || t.block === 'reinforced-bridge-conduit') {
        const [dx, dy] = dirs[t.rot];
        for (let i = 1; i <= 4; i++) {
          const o = cells.get(key(t.x + dx * i, t.y + dy * i));
          if (o?.block === t.block) { add('bridge', t, o); break; }
        }
      }
      // A beam node reaches 10 tiles each way, through unpowered blocks, to
      // the first powered one (never a power node). The beam stays straight,
      // so it ends at the cell it hits rather than the building's center. The
      // game draws no beam to a block right next to the node.
      if (t.block === 'beam-node') for (const [dx, dy] of dirs) for (let i = 1; i <= 10; i++) {
        const x = t.x + dx * i, y = t.y + dy * i, o = cells.get(key(x, y));
        if (o && o.block !== 'power-node' && (o.block === 'beam-node' || powered(o.block))) {
          if (i > 1) add('beam', t, o.block === 'beam-node' ? o : { x, y });
          break;
        }
      }
    }
    return out;
  }

  const api = { plan, layout, feed, factory, tileCopies, encode, links, BUS_MAX, BUS_MAX_PHASE, DUCT_MAX, PIPE_MAX, PIPE_MAX_EXTERNAL, SCHEM_MAX, unitUtilizationFloor };
  if (typeof module !== 'undefined') module.exports = api; else root.Blueprint = api;
})(typeof window !== 'undefined' ? window : globalThis);
