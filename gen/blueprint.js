// Builds a working Mindustry factory schematic for a production chain.
//
// Single-item inlets join an internal item bus before their first consumer (or
// at the start of simpler layouts). Underflow gates or ducts feed crafters; collections join at
// the turn or feed back at the inlet. Product filters separate pure OUT ports;
// unused bus items and unwanted byproducts have other exits. Each liquid has
// its own directed pipe network. Units use direct handoffs or routed payload trees.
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
    const head = (s, r) => unitLanes.length && s.block === 'cryofluid-mixer' ? r + 0.25 : r;
    const st = lines.map(s => {
      const run = s.generation ? generators : s.count / copies;
      return { ...s, run, n: whole(head(s, run)) };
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
        p.n = whole(head(p, run));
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
    const liquidExportRates = Object.fromEntries([...liquidKeys].map(k => [k,
      Object.hasOwn(targets, k)
        ? sum(st.filter(s => (s.liquidOutputs[k] ?? 0) > 0 && (s.exportLiquid === k || !users(k).length))
          .map(s => (s.liquidOutputs[k] ?? 0) * s.n))
        : 0]));
    const liquidInternalRates = Object.fromEntries([...liquidKeys].map(k => [k,
      Math.max(demand(k), sum(st.filter(s => s.exportLiquid !== k).map(s => (s.liquidOutputs[k] ?? 0) * s.n)))]));
    const liquidMaxProducer = Object.fromEntries([...liquidKeys].map(k => [k,
      Math.max(0, ...st.map(s => s.liquidOutputs[k] ?? 0))]));
    const liquidRates = Object.fromEntries([...liquidKeys].map(k => [k, Math.max(demand(k),
      ...st.filter(s => s.unit).map(s => s.liquidInputs[k] ?? 0),
      liquidOutputRates[k])]));
    const liquids = Object.fromEntries([...liquidKeys].filter(k => !source.has(k) && users(k).length)
      .map(k => [k, demand(k)]));
    for (const s of st) s.liquidFeed = Object.fromEntries(keys(s.liquidInputs)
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
    ], raw, liquids, liquidRates, liquidOutputRates, liquidExportRates, liquidInternalRates, liquidMaxProducer, load, stagedLoad, rawAt, distributed, belt, unitFits, tail,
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
  const append = (o, k, value) => {
    if (o instanceof Map) {
      let arr = o.get(k);
      if (!arr) o.set(k, arr = []);
      return arr.push(value);
    }
    return (o[k] ??= []).push(value);
  };
  const SERPULO_PIPE = 'pulse-conduit', SERPULO_BRIDGE = 'bridge-conveyor', PHASE = 'phase-conveyor';
  const bridgeRate = new WeakMap();
  const tagRate = (t, r) => {
    if (t && r != null) bridgeRate.set(t, Math.max(bridgeRate.get(t) ?? 0, r));
    return t;
  };
  const cloneTile = (t, patch) => {
    const c = { ...t, ...patch };
    if (bridgeRate.has(t)) bridgeRate.set(c, bridgeRate.get(t));
    return c;
  };
  const RANGE = 6, MAX_LINKS = 10; // power node laser range (tiles) and link limit
  const BUS_MAX_PHASE = 30; // BridgeCheck measured 30 items/s through a phase conveyor chain
  // TransportCheck measured 5 items/s for copper and 11.25 for titanium.
  // Titanium belts cover the bridge bus cap.
  const BELT_MAX = 4;
  const beltFor = speed => speed <= BELT_MAX ? 'conveyor' : 'titanium-conveyor';
  const sides = ['east', 'north', 'west', 'south'];
  function directPorts(order, raw, products, erekir, parallel = false) {
    const [s] = order;
    if (order.length !== 1 || s.lane || (parallel ? s.count < 2 : s.count !== 1) ||
        s.random || s.returnItems || s.cyclic?.length || s.guard || s.discardItems) return;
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
    attempted, compact: squeeze = false, flush = 0, flushMode = 0, flushPhase = false, fuelNear = false,
    bankedLanes = false, allowSharedFuel = false, isolatedItems = 0, unitShelf = 0, splitRaw = false, fold = 0, foldOrder = 0,
    bayFirst = false, splitBanks = false, compactAcross = false, unitTurn = 0, preferBridge = false } = {}) {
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
    // Several nominal packing widths give the same rows. Deduplicate
    // before routing liquids, power or overdrive, not after encoding.
    if (attempted && !flush) {
      const signature = JSON.stringify(bands.map(b => b.map(l => [l.k, !!l.dense, l.here])));
      if (attempted.has(signature)) return;
      attempted.add(signature);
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
      const flushTurn = !!(flushMode & 4);
      const turnLane = flushTurn ? order.find(s => s.lane) : null;
      const allUnits = order.flatMap(s => s.lane ? s.lane.map(t => ({ ...t, count: 1, laneOut: s.out, laneLast: t === s.lane.at(-1) })) : [s]);
      const units = flushTurn ? order.filter(s => !s.lane) : allUnits;
      const machines = units.flatMap(s => Array.from({ length: s.unit ? 1 : s.count }, () => s));
      if (flushTurn && !machines.length) throw new Error('no room for flush crafters');
      const liquidGap = allUnits.some(s => keys(s.liquidInputs).length || keys(s.liquidOutputs).length) ? 2 : 1;
      // Each raw supply is split by consumer: every consumer but the last may
      // run at full speed, so it gets that much; the last one gets the rest.
      // A row's supplies join where the row starts (the first row's lead into
      // the belt, later ones feed its turn column from outside).
      const shareOf = new Map();
      for (const res of rawKeys) {
        const users = allUnits.filter(s => Object.hasOwn(s.inputs, res));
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
      const flushCap = flushPhase ? BUS_MAX_PHASE : BUS_MAX;
      const flushBlock = flushPhase ? PHASE : 'titanium-conveyor';
      const leadOf = n => flushPhase ? n + 1 : n > 1 ? 2 * n : 1;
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
        // The sum bounds each raw inlet as well as the shared stream.
        const load = rowLoad({ items }).peak;
        return load <= flushCap + 1e-9 ? best : null;
      };
      // The first row's inlets come first; retry until it leaves room for all of them.
      let assumed = 1;
      const place = () => {
      bands.length = 0;
      carry = 0;
      for (let idx = 0; idx < machines.length; idx++) {
        const s = machines[idx];
        let band = bands.at(-1);
        let spot = band && tryPlace(band, s);
        // Prefer keeping a new stage's machines on one band instead of splitting
        // its raw inlets across rows, whenever the whole stage fits in one band.
        if (flushPhase && spot && band.items.length > 0 && !band.items.some(m => m.s === s)) {
          const group = machines.slice(idx).filter(m => m === s);
          if (group.length > 1) {
            const sim = { ...band, items: [...band.items], gates: new Set(band.gates) };
            let fitsHere = true;
            for (const m of group) {
              const sp = tryPlace(sim, m);
              if (!sp) { fitsHere = false; break; }
              sim.items.push(sp);
              sim[sp.side] = sp.start + m.size;
            }
            if (!fitsHere && Object.values(rawOf(s)).every(r => r * group.length <= flushCap + 1e-9)) {
              const fresh = { items: [], top: 0, bottom: 0, gates: new Set(), lane: false };
              let fitsFresh = true;
              for (const m of group) {
                const sp = tryPlace(fresh, m);
                if (!sp) { fitsFresh = false; break; }
                fresh.items.push(sp);
                fresh[sp.side] = sp.start + m.size;
              }
              if (fitsFresh) spot = null;
            }
          }
        }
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
      if (attempted) {
        const signature = JSON.stringify([flushTurn, bands.length > 1 ? width : 0,
          bands.map(b => b.items.map(m => [m.side, m.start]))]);
        if (attempted.has(signature)) return;
        attempted.add(signature);
      }
      const portion = bands.map(band => {
        const p = {};
        for (const m of band.items) for (const [k, r] of Object.entries(rawOf(m.s))) p[k] = (p[k] ?? 0) + r;
        return p;
      });
      for (const k of rawKeys) {
        const rest = raw[k] - sum(portion.map(p => p[k] ?? 0));
        if (rest <= 1e-9) continue;
        const idx = bands.findIndex((b, bi) => b !== bands.at(-1) && (portion[bi][k] ?? 0) > 1e-9 &&
          portion[bi][k] + rest <= flushCap + 1e-9);
        const targetB = idx >= 0 ? idx : bands.length - 1;
        if (targetB >= 0) {
          portion[targetB][k] = (portion[targetB][k] ?? 0) + rest;
          if (portion[targetB][k] > flushCap + 1e-9) throw new Error('no flush raw capacity');
        }
      }
      {
        let streamCheck = 0;
        for (const [bi, band] of bands.entries()) {
          streamCheck += sum(Object.values(portion[bi]));
          if (streamCheck > flushCap + 1e-9) throw new Error('no flush belt capacity');
          for (const m of [...band.items].sort((a, c) => a.start - c.start)) {
            streamCheck += sum(Object.values(m.s.itemOutputs)) * speed(m.s);
            if (streamCheck > flushCap + 1e-9) throw new Error('no flush belt capacity');
            streamCheck = Math.max(0, streamCheck - sum(Object.values(m.s.inputs)) * drawn(m.s));
          }
        }
      }
      const lateInlets = b => keys(portion[b]).filter(k => portion[b][k] > 1e-9);
      const inputs = lateInlets(0);
      let busY = 0;
      let prev = null; // last belt tile, pointing into the next one
      const belt = (x, y, rot) => put(flushBlock, x, y, rot);
      const pathRuns = [];
      let curRun = null;
      const pushRun = t => {
        if (!t) {
          if (flushPhase && curRun?.length === 1) throw new Error('no room for flush phase link');
          if (curRun && curRun.length > 1) pathRuns.push(curRun);
          curRun = null;
        } else {
          if (!curRun) curRun = [];
          curRun.push(t);
        }
      };
      let flushFlow = 0;
      for (const [b, band] of bands.entries()) {
        const east = b % 2 === 0, dir = east ? R : L, step = east ? 1 : -1;
        const below = Math.max(b ? 0 : 1, band.below);
        // The gap rows also hold the turn column's inlet joins.
        const gapRows = Math.max(liquidGap, (flushPhase ? 1 : 2) * (b ? lateInlets(b).length : 0) - (flushPhase ? 0 : 1));
        busY = b ? busY + bands[b - 1].h + 1 + gapRows + below : below;
        const col = i => east ? i : width - 1 - i; // band position → x
        const mergeGates = new Set(), mergeJoins = [];
        if (b) {
          // Turn column: up from the previous row, then into this one.
          const tx = east ? -1 : width;
          const late = lateInlets(b);
          const gapTop = prev.y + bands[b - 1].h + gapRows;
          const joins = new Map(late.map((res, i) => [gapTop - (flushPhase ? 1 : 2) * i, res]));
          for (let y = prev.y; y < busY; y++) {
            if (joins.has(y)) {
              flushFlow += portion[b][joins.get(y)];
              if (flushPhase) {
                const trunk = tagRate(belt(tx, y, U), flushFlow);
                pushRun(trunk);
                mergeJoins.push([trunk, tx - step, y, portion[b][joins.get(y)], joins.get(y)]);
              } else { put('overflow-gate', tx, y); pushRun(null); }
            } else pushRun(tagRate(belt(tx, y, U), flushFlow));
          }
          pushRun(tagRate(belt(tx, busY, dir), flushFlow));
          if (flushPhase) {
            for (const [trunk, px, py, rate, res] of mergeJoins) {
              const port = tagRate(put(PHASE, px, py, dir), rate);
              linkB(port, trunk);
              reserve(port, -1);
              append(items, res, { rate, t: port });
            }
          } else {
            for (const [y, res] of joins) {
              const port = put('titanium-conveyor', tx - step, y, dir);
              reserve(port, -1);
              append(items, res, { rate: portion[b][res], t: port });
            }
          }
          if (prev.x !== tx) throw new Error('flush rows do not meet');
        } else {
          for (let i = 0; i < inputs.length; i++) {
            const res = inputs[i], x = col(flushPhase ? i : (i ? 2 * i : 0)), rate = portion[0][res];
            if (i === 0) {
              flushFlow += rate;
              const port = tagRate(belt(x - step, busY, dir), flushFlow);
              if (flushPhase) pushRun(port);
              reserve(port, -1);
              append(items, res, { rate, t: port });
            } else if (flushPhase) {
              mergeJoins.push([i, res, x, rate]);
            } else {
              mergeGates.add(2 * i);
              const port = put('titanium-conveyor', x, busY - 1, U);
              reserve(port, -1);
              append(items, res, { rate, t: port });
            }
          }
        }
        // Gates: one under each machine with item inputs. A gate can pass an
        // item to one more gate (not from an instant block to a third), so
        // never put three side by side. On phase-flush, keep 2 phase tiles
        // between gate runs so every bridge immediately after a gate is linked.
        const gates = new Set();
        const crowded = g => flushPhase
          ? (gates.has(g - 1) ? gates.has(g - 2) || gates.has(g + 1) || gates.has(g + 2)
            : gates.has(g + 1) ? gates.has(g + 2) || gates.has(g - 1) || gates.has(g - 2)
            : gates.has(g - 2) || gates.has(g + 2) || mergeGates.has(g - 1) || mergeGates.has(g - 2))
          : (gates.has(g - 1) && (gates.has(g - 2) || gates.has(g + 1)) || gates.has(g + 1) && gates.has(g + 2));
        for (const m of [...band.items].sort((a, c) => a.start - c.start)) {
          if (!keys(m.s.inputs).length) continue;
          if (flushPhase) {
            if ([...gates].some(x => x >= m.start && x < m.start + m.s.size)) continue;
            const limitX = b < bands.length - 1 ? width - 1 : Infinity;
            const cols = Array.from({ length: m.s.size }, (_, idx) => m.start + idx).filter(x => x < limitX);
            const g = cols.find(x => gates.has(x - 1) && !crowded(x)) ??
              cols.find(x => x === m.start + 1 && !crowded(x)) ??
              cols.find(x => !crowded(x)) ?? -1;
            if (g < 0 || gates.has(g)) throw new Error('no room for a flush gate');
            gates.add(g);
          } else {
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
        }
        let end = b < bands.length - 1 ? width : Math.max(band.top, band.bottom);
        if (flushPhase && b === bands.length - 1 && (gates.has(end - 1) || gates.has(end - 2))) end++;
        const fedDone = new Set();
        for (let i = 0; i < end; i++) {
          for (const m of band.items) {
            if (m.start === i) {
              flushFlow += sum(keys(m.s.itemOutputs).map(k => (m.s.itemOutputs[k] ?? 0)));
            }
          }
          if (mergeGates.has(i)) {
            const mi = i / 2;
            if (inputs[mi]) flushFlow += portion[0][inputs[mi]] ?? 0;
            put('overflow-gate', col(i), busY); pushRun(null);
          } else if (gates.has(i)) {
            for (const m of band.items) {
              if (!fedDone.has(m) && i >= m.start && i < m.start + m.s.size && keys(m.s.inputs).length) {
                fedDone.add(m);
                const cnt = m.s.unit ? 1 : (m.s.count || 1);
                const mIn = sum(keys(m.s.inputs).map(k => (m.s.itemFeed?.[k] ?? m.s.inputs[k] * (m.s.run ?? cnt)) / cnt));
                flushFlow = Math.max(0, flushFlow - mIn);
              }
            }
            put('underflow-gate', col(i), busY); pushRun(null);
          } else {
            if (!b && flushPhase) {
              const join = mergeJoins.find(([idx]) => idx === i);
              if (join) flushFlow += join[3];
            }
            const trunk = tagRate(belt(col(i), busY, dir), flushFlow);
            pushRun(trunk);
            if (!b && flushPhase) {
              const join = mergeJoins.find(([idx]) => idx === i);
              if (join) {
                const [, res, x, rate] = join;
                const port = tagRate(put(PHASE, x, busY - 1, U), rate);
                linkB(port, trunk);
                reserve(port, -1);
                append(items, res, { rate, t: port });
              }
            }
          }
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
            const dxMax = s.naval ? 5 : 4, dyLo = s.naval ? 4 : Math.min(3, lo0), dyHi = s.naval ? 4 : Math.min(3, sz - 1 - lo0);
            for (let dx = 1; dx <= dxMax; dx++) for (let dy = -dyLo; dy <= dyHi; dy++) {
              reserved.add(key(faceX + step * dx, c.y + dy));
            }
          }
        }
        prev = { x: east ? width : -1, y: busY };
      }
      // Products, then excess, along the last row — or into a turned unit block.
      if (flushTurn && turnLane) {
        const uy = Math.max(0, ...[...tiles.values()].map(t => t.y + hi(t))) + liquidGap + 1;
        const nTiers = turnLane.lane.length;
        const spec = nTiers === 5 ? {
          places: [[1, 1, R], [4, 1, U], [3, 4, U], [1, 9, R], [8, 8, R]],
          entry: [-1, 13],
          path: [
            ['P', 0, 13], ['u', 0, 12], ['P', 0, 11], ['P', 0, 0], ['P', 1, 0], ['u', 2, 0], ['P', 3, 0],
            ['P', 4, 0], ['u', 5, 0], ['P', 6, 0], ['P', 8, 0], ['P', 8, 4], ['u', 8, 5], ['P', 8, 6],
            ['P', 10, 6], ['P', 10, 7], ['u', 11, 7], ['P', 12, 7], ['E', 13, 7, R]
          ]
        } : nTiers === 4 ? {
          places: [[1, 1, R], [4, 1, U], [3, 4, R], [8, 3, R]],
          entry: [-1, 7],
          path: [
            ['P', 2, 7], ['u', 2, 6], ['P', 2, 5], ['P', 0, 5], ['P', 0, 0], ['P', 1, 0], ['u', 2, 0],
            ['P', 3, 0], ['P', 4, 0], ['u', 5, 0], ['P', 6, 0], ['P', 9, 0], ['P', 9, 2], ['u', 10, 2],
            ['P', 11, 2], ['E', 12, 2, R]
          ]
        } : {
          places: [[1, 1, R], [4, 1, U], [3, 4, R]],
          entry: [-1, 7],
          path: [
            ['P', 2, 7], ['u', 2, 6], ['P', 2, 5], ['P', 0, 5], ['P', 0, 0], ['P', 1, 0], ['u', 2, 0],
            ['P', 3, 0], ['P', 4, 0], ['u', 5, 0], ['P', 6, 0], ['E', 7, 0, R]
          ]
        };
        turnLane.lane.forEach((tier, i) => {
          const sz = tier.size, a = Math.floor((sz - 1) / 2), [px, py, rot] = spec.places[i];
          const t = put(tier.block, px + a, uy + py + a, rot, tier.unitConfig ? { unit: tier.unitConfig } : null, sz);
          const c = { x: t.x, y: t.y, sz, l: { s: tier, topY: uy + py + sz }, t };
          crafters.push(c);
          if (tier.power !== false) consumers.push(c);
          if (i === nTiers - 1) {
            const [dE, dN] = dirs[rot];
            const faceX = t.x + (dE > 0 ? hi(t) : dE < 0 ? -lo(t) : 0);
            const faceY = t.y + (dN > 0 ? hi(t) : dN < 0 ? -lo(t) : 0);
            outs[turnLane.out] = { t, mark: { x: faceX, y: faceY }, side: sides[rot] };
            const dxMax = tier.naval ? 5 : 4, dyLo = tier.naval ? 4 : Math.min(3, lo(t)), dyHi = tier.naval ? 4 : Math.min(3, hi(t));
            for (let dx = 1; dx <= dxMax; dx++) for (let dy = -dyLo; dy <= dyHi; dy++) {
              reserved.add(key(faceX + dE * dx - dN * dy, faceY + dN * dx + dE * dy));
            }
          }
        });
        const last = bands.length - 1, east = last % 2 === 0, step = east ? 1 : -1, dir = east ? R : L;
        const xLast = [...tiles.values()].filter(t => t.y === busY && t.size === 1)
          .reduce((m, t) => east ? Math.max(m, t.x) : Math.min(m, t.x), east ? -Infinity : Infinity);
        pushRun(tagRate(put(PHASE, xLast + step, busY, dir), flushFlow));
        pushRun(tagRate(put(PHASE, xLast + step, uy - 1, L), flushFlow));
        if (xLast + step !== -1) pushRun(tagRate(put(PHASE, -1, uy - 1, U), flushFlow));
        pushRun(tagRate(put(PHASE, spec.entry[0], uy + spec.entry[1], R), flushFlow));
        let uIdx = 0;
        const turnTiers = turnLane.lane.filter(t => keys(t.inputs).length);
        for (const [kind, px, py, rot = R] of spec.path) {
          if (kind === 'u') {
            put('underflow-gate', px, uy + py); pushRun(null);
            const t = turnTiers[uIdx++];
            if (t) flushFlow = Math.max(0, flushFlow - sum(keys(t.inputs).map(k => t.itemFeed?.[k] ?? t.inputs[k] * (t.run ?? 1))));
          } else if (kind === 'E') {
            excess = tagRate(reserve(put(PHASE, px, uy + py, rot), 1), flushFlow);
            pushRun(excess);
            pushRun(null);
          } else pushRun(tagRate(put(PHASE, px, uy + py, rot), flushFlow));
        }
        for (const run of pathRuns) chain(run);
      } else {
      const last = bands.length - 1, east = last % 2 === 0, step = east ? 1 : -1, dir = east ? R : L;
      let x = [...tiles.values()].filter(t => t.y === busY && t.size === 1)
        .reduce((m, t) => east ? Math.max(m, t.x) : Math.min(m, t.x), east ? -Infinity : Infinity) + step;
      const itemProducts = keys(products).filter(k => products[k].kind === 'item');
      if (itemProducts.length && bands.at(-1).lane) throw new Error('no room for flush outlets beside a unit exit');
      for (const res of itemProducts) {
        if (flushPhase || overdrive?.internal?.[res]) { pushRun(tagRate(belt(x, busY, dir), flushFlow)); x += step; }
        pushRun(tagRate(belt(x, busY, dir), flushFlow)); x += step;
        put('inverted-sorter', x, busY, 0, { item: res });
        pushRun(null);
        reserved.add(key(x, busY - 1)); // nothing may take products downwards
        const outRate = products[res].rate + (overdrive?.internal?.[res] ?? 0);
        let out;
        if (flushPhase && outRate > BUS_MAX + 1e-9) {
          const p0 = tagRate(put(PHASE, x, busY + 1, U), outRate), p1 = tagRate(put(PHASE, x, busY + 2, U), outRate);
          chain([p0, p1]);
          out = reserve(p1, 1);
        } else {
          out = reserve(put('titanium-conveyor', x, busY + 1, U), 1);
        }
        flushFlow = Math.max(0, flushFlow - outRate);
        outs[res] = { t: out };
        x += step;
      }
      const prevTile = tiles.get(key(x - step, busY));
      if ((reserved.has(key(x, busY)) || reserved.has(key(x + step, busY))) &&
          prevTile?.block === flushBlock && !occupied.has(key(x - step, busY - 1)) && !reserved.has(key(x - step, busY - 1)) &&
          !reserved.has(key(x - step, busY - 2)) && !occupied.has(key(x - step, busY - 2))) {
        prevTile.rot = 3;
        excess = tagRate(reserve(belt(x - step, busY - 1, 3), 1), flushFlow);
        pushRun(excess);
        pushRun(null);
      } else {
        pushRun(tagRate(belt(x, busY, dir), flushFlow)); x += step;
        excess = tagRate(reserve(belt(x, busY, dir), 1), flushFlow);
        pushRun(excess);
        pushRun(null);
      }
      if (flushPhase) for (const run of pathRuns) chain(run);
      }
      for (const k of reserved) if (occupied.has(k)) throw new Error('flush blocked reserved clearance');
      for (const k of rawKeys) if (Math.abs(sum((items[k] ?? []).map(p => p.rate)) - raw[k]) > 1e-6) throw new Error('missing flush raw inlet');
    }
    if (splitRaw) {
      laneBox = true;
      // Two parallel raw trunks on opposite faces. Gates come in pairs,
      // leaving two phase tiles between pairs. A second full-rate bank
      // can enter from the other end without merging onto the first one.
      const [l] = lines, { s, n } = l, width = 2 * n;
      const [made] = keys(s.itemOutputs), collector = [];
      const gate = i => 2 * i + 1 - i % 2;
      const outRate = (s.itemOutputs[made] ?? 0) * n;
      for (let i = 0; i < n; i++) {
        const t = put(s.block, 2 * i, 2, 0, null, 2);
        const c = { x: t.x, y: t.y, sz: 2, l, t };
        crafters.push(c);
        if (s.power !== false) consumers.push(c);
        collector.push(tagRate(put(PHASE, 2 * i + i % 2, 4, R), outRate));
      }
      const out = tagRate(reserve(put(PHASE, width, 4, R), 1), outRate);
      chain([...collector, out]);
      outs[made] = { t: out };
      for (const [j, k] of rawKeys.entries()) {
        const y = j ? 6 : 0;
        const cut = raw[k] > BUS_MAX_PHASE + 1e-9 ? Math.round(BUS_MAX_PHASE / s.inputs[k]) : n;
        const bank = (first, stop, step, rate) => {
          const dir = step === 1 ? R : L;
          let rem = rate;
          let last = tagRate(reserve(put(PHASE, step === 1 ? -1 : width, y, dir), -1), rem);
          append(items, k, { t: last, rate });
          for (let i = first; i !== stop; i += step) {
            const x = gate(i);
            if (i === first || gate(i - step) !== x - step) linkB(last, tagRate(put(PHASE, x - step, y, dir), rem));
            put('underflow-gate', x, y);
            rem = Math.max(0, rem - (s.inputs[k] ?? 0));
            if (i + step !== stop && gate(i + step) !== x + step) last = tagRate(put(PHASE, x + step, y, dir), rem);
            // Keep a terminal bridge a tile away from the collector: it
            // would otherwise dump unconsumed raw items into the output.
            if (j) put('titanium-conveyor', x, 5, 3);
            put('titanium-conveyor', x, j ? 4 : 1, j ? 3 : U);
          }
        };
        if (cut === n) bank(n - 1, -1, -1, raw[k]);
        else {
          bank(0, cut, 1, BUS_MAX_PHASE);
          bank(n - 1, cut - 1, -1, raw[k] - BUS_MAX_PHASE);
        }
      }
    }
    if (unitShelf) {
      // One duct between the two shelves. The furnaces get first refusal
      // on their ingredients; their silicon joins one tile later, before
      // the first unit gate. Armor everywhere except the actual pickup.
      const units = lines.filter(l => l.s.lane);
      const furnace = lines.find(l => l.s.block === 'silicon-arc-furnace');
      const gases = lines.filter(l => l.s.block === 'electrolyzer');
      const oxides = lines.filter(l => l.s.block === 'oxidation-chamber');
      const place = (l, s, x, y, rot = R) => {
        const t = put(s.block, x, y, rot, s.unitConfig ? { unit: s.unitConfig } : null, s.size);
        const c = { x, y, sz: s.size, l: { ...l, s, topY: y + hi(t) + 1 }, t };
        crafters.push(c);
        if (s.power !== false) consumers.push(c);
        return t;
      };
      const duct = (x, y, d) => put('armored-duct', x, y, d);
      for (const [i, k] of rawKeys.entries()) {
        const y = -i;
        append(items, k, { rate: raw[k], t: reserve(duct(-2, y, R), -1) });
        duct(-1, y, i ? U : R);
      }
      for (let i = 0; i < furnace.n; i++) place(furnace, furnace.s, 1, i ? -2 : 2);
      put('underflow-duct', 0, 0, R);
      pickups.add(put('duct', 1, 0, R));
      duct(2, 0, R);
      const turn = unitShelf === 2;
      const gates = new Set();
      for (const [i, l] of units.entries()) {
        const tiers = l.s.lane;
        let left = 3;
        for (const [j, tier] of tiers.entries()) {
          const last = j === tiers.length - 1, corner = turn && j === 2;
          const x = corner ? 6 : left + (tier.size - 1) / 2;
          const y = corner ? 6 : (i ? -1 : 1) * (tier.size + 1) / 2;
          const rot = turn && j >= 1 ? U : R;
          const t = place(l, tier, x, y, rot);
          if (!corner) gates.add(x);
          if (last) {
            const [dx, dy] = dirs[rot], mark = { x: x + dx * hi(t), y: y + dy * hi(t) };
            outs[l.s.out] = { t, mark, side: sides[rot] };
            const radius = tier.naval ? 4 : hi(t);
            for (let n = 1; n <= (tier.naval ? 5 : 4); n++) for (let k = -radius; k <= radius; k++) {
              reserved.add(key(mark.x + dx * n - dy * k, mark.y + dy * n + dx * k));
            }
          }
          left += tier.size;
        }
      }
      for (const ox of oxides) {
        for (let i = 0; i < ox.n; i++) {
          const x = 4 + i * 4;
          place(ox, ox.s, x, -2);
          gates.add(x);
        }
        if (ox.n === 1) {
          const out = reserve(put('duct', 4, -4, 3), 1);
          pickups.add(out);
          outs[ox.s.out] = { t: out, mark: { x: 4, y: -4 }, side: sides[3] };
        } else {
          const lastX = 4 + (ox.n - 1) * 4;
          for (let x = 4; x <= lastX; x++) pickups.add(put('duct', x, -4, R));
          const out = reserve(put('duct', lastX + 1, -4, R), 1);
          outs[ox.s.out] = { t: out, mark: { x: lastX + 1, y: -4 }, side: sides[R] };
        }
      }
      const end = Math.max(...gates);
      for (let x = 3; x <= end; x++) {
        if (gates.has(x)) put('underflow-duct', x, 0, R);
        else duct(x, 0, R);
      }
      if (turn) {
        // Jump the hydrogen intake on the east face of the refabricator.
        duct(8, 0, R);
        put('duct-bridge', 9, 0, U);
        put('duct-bridge', 9, 4, U);
        put('underflow-duct', 9, 5, U);
        excess = reserve(duct(9, 6, U), 1);
      } else if (products.silicon && products.silicon.kind === 'item') {
        sorter(end + 1, 0, R, 'silicon');
        outs.silicon = { t: reserve(duct(end + 2, 0, R), 1) };
        excess = reserve(duct(end + 1, -1, 3), 1);
      } else excess = reserve(duct(end + 1, 0, R), 1);
      let gi = 0;
      for (const gas of gases) {
        for (let i = 0; i < gas.n; i++, gi++) {
          const spots = turn ? [[11, 4], [11, 8]] :
            units.length > 1 ? [[-2, 4], [-2, 8]] :
            Object.hasOwn(liquids, 'hydrogen') ? [[8, -6], [11, 7], [7, 6]] : [[7, 6], [1, 7], [11, 7]];
          const [x, y] = spots[gi] ?? [7 + gi * 4, 6];
          place(gas, gas.s, x, y);
        }
      }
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
    let busFlow = hasReturn ? Infinity : 0;
    for (const l of dedicated || lanes || flush || splitRaw || unitShelf || isolatedItems ? [] : lines) {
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
      const stageOut = sum(itemOuts.map(k => (s.itemOutputs[k] ?? 0) * s.count));
      const rowInFlow = busFlow + sum(here.map(h => h.rate));
      const stageIn = s.lane
        ? sum(s.lane.flatMap(t => keys(t.inputs).map(k => t.itemFeed?.[k] ?? t.inputs[k] * (t.run ?? 1))))
        : sum(itemIns.map(k => s.itemFeed?.[k] ?? s.inputs[k] * (s.run ?? s.count)));
      const afterGatesFlow = Math.max(0, rowInFlow - stageIn);
      const colFlow = makeProduct && !colYs.includes(l.busY) ? stageOut
        : afterGatesFlow + (s.discardItems || s.returnItems || makeProduct ? 0 : stageOut);
      // A terminal collection bridge can also be the outlet. Its incoming
      // links aren't on the exit side, so no second bridge is needed.
      const col = new Map(colYs.map(y => [y, tagRate(put(busBlock, X, y, makeProduct && !phase && y === l.topY ? E : R), colFlow)]));
      // A junction inside a row passes everything on along the bus.
      if (l.mid) for (const [y, t] of col) { if (y !== l.busY) linkB(t, col.get(l.busY)); }
      else chain([...col.values()]);
      const nextEntry = !l.last && hasBus ? col.get(lines[l.k + 1].busY) : null;
      if (makeProduct) {
        // A phase bridge receiving from a regular bridge needs a configured
        // onward link in order to accept the transfer.
        const t = phase ? tagRate(put(busBlock, X + dE, l.topY, E), stageOut) : col.get(l.topY);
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
        tailEntry = tagRate(put(busBlock, exitX, end.y, E), colFlow);
        linkB(end, tailEntry); tailDir = E;
      }
      if (!hasBus || skipBus) { incoming = nextEntry; busFlow = colFlow; continue; }
      const pass = erekir && !feeds.size;
      if (!feeds.size) feeds.add(0); // pass-through stage
      const G = [...feeds].sort((a, b) => a - b);
      for (const g of G) put(pass ? BRIDGE : erekir ? 'underflow-duct' : 'underflow-gate', gx(g), l.busY, E);
      const fx = gx(G[0]) - dE;
      const first = incoming?.x === fx ? tagRate(incoming, rowInFlow) : tagRate(put(busBlock, fx, l.busY, erekir ? E : R), rowInFlow);
      if (erekir) first.rot = E;
      if (incoming && incoming !== first) linkB(tagRate(incoming, rowInFlow), first);
      if (here.length) {
        const startX = gx(-1);
        const entry = incoming ?? (s.lane && fx !== startX ? tagRate(put(busBlock, startX, l.busY, E), rowInFlow) : first);
        if (!incoming && entry !== first) linkB(entry, first);
        // Each external connection feeds only one item. Adjacent, directed
        // branches meet on a short internal trunk before the first gate.
        // Leave the wider layout around lower output faces and around
        // the shared gas plumbing for parallel Erekir payload lanes.
        const short = !incoming && !hasReturn && !l.nb && !gasCollectors &&
          (!erekir || order.filter(s => s.lane).length < 2);
        const orderedHere = here;
        let suffixRate = sum(orderedHere.map(h => h.rate));
        let downstream = entry;
        for (const [i, { res, rate }] of orderedHere.entries()) {
          const isEntry = orderedHere.length === 1 || short && i === 0;
          const join = isEntry ? entry :
            tagRate(put(busBlock, entry.x - (short ? 0 : dE), entry.y - i), suffixRate);
          if (join !== downstream) linkB(join, downstream);
          const port = tagRate(reserve(put(busBlock, join.x - dE, join.y, E), -1), rate);
          linkB(port, join);
          append(items, res, { t: port, rate });
          downstream = join;
          suffixRate = Math.max(0, suffixRate - rate);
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
      // Track per-gate flow reduction across this row.
      let segFlow = rowInFlow;
      const gateTake = i => {
        if (s.lane) {
          const tier = s.lane.filter(t => keys(t.inputs).length)[i];
          return tier ? sum(keys(tier.inputs).map(k => tier.itemFeed?.[k] ?? tier.inputs[k] * (tier.run ?? 1))) : 0;
        }
        const perM = s.count ? stageIn / s.count : 0;
        const cntAt = (i < l.nt ? 1 : 0) + (i < l.nb ? 1 : 0);
        return perM * cntAt;
      };
      for (let i = 1; i < G.length; i++) {
        segFlow = Math.max(0, segFlow - gateTake(i - 1));
        linkB(tagRate(put(busBlock, gx(G[i - 1]) + step, l.busY), segFlow), tagRate(put(busBlock, gx(G[i]) - dE, l.busY, erekir ? E : R), segFlow));
      }
      const gl = gx(G.at(-1)), next = col.get(l.busY);
      if (l.last && !tail.length) {
        excess = tagRate(reserve(put(busBlock, exitX, l.busY, E), 1), afterGatesFlow);
        linkB(tagRate(put(busBlock, gl + step, l.busY), afterGatesFlow), excess);
      } else if (gl + step !== next.x) linkB(tagRate(put(busBlock, gl + step, l.busY), afterGatesFlow), next);
      incoming = nextEntry;
      busFlow = colFlow;
    }
    if (!dedicated && !lanes && !flush && !splitRaw && !unitShelf && !isolatedItems && tail.length) {
      // The crafters have first refusal on their ingredients. Only after the
      // last feeder do item filters separate requested outputs from excess.
      const across = tailDir;
      let tailFlow = busFlow;
      for (const [i, res] of tail.entries()) {
        const sideways = tailDir === U ? across : U;
        const [dx, dy] = dirs[tailDir], [sx, sy] = dirs[sideways];
        const x = tailEntry.x + dx, y = tailEntry.y + dy;
        const prodRate = products[res]?.rate ?? tailFlow;
        sorter(x, y, tailDir, res);
        const straight = tagRate(put(busBlock, x + dx, y + dy, tailDir), prodRate);
        const out = tagRate(reserve(put(busBlock, x + 2 * dx, y + 2 * dy, tailDir), 1), prodRate);
        linkB(straight, out);
        outs[res] = { t: out };
        reserved.add(key(x - sx, y - sy));
        tailFlow = Math.max(0, tailFlow - prodRate);
        const reject = tagRate(put(busBlock, x + sx, y + sy, sideways), tailFlow);
        if (i === tail.length - 1) {
          excess = tagRate(reserve(put(busBlock, x + 2 * sx, y + 2 * sy, sideways), 1), tailFlow);
          linkB(reject, excess);
        } else {
          tailEntry = tagRate(put(busBlock, x + 3 * sx, y + 3 * sy, sideways), tailFlow);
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
      const grants = (m, k, r, split = true) => {
        if (k in producer) return [k];
        let left = m.s.itemFeed?.[k] ?? m.s.inputs[k] * m.share;
        if (!split && left > laneCap + 1e-9) fail(`${k} needs ${+left.toFixed(2)} items/s on one lane`);
        const out = [];
        while (left > 1e-9) {
          let bank = banks.get(k)?.at(-1);
          if (!bank || (split ? bank.rate >= laneCap - 1e-9 : bank.rate + left > laneCap + 1e-9)) {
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
          if (bankedLanes || fold) {
            const groups = new Map();
            for (const m of machines.filter(m => m.s.inputs[k] != null)) {
              for (const id of grants(m, k, l.k, bankedLanes)) {
                if (!groups.has(id)) groups.set(id, { k: id, res: k, fed: [], rate: 0 });
                groups.get(id).fed.push(m);
              }
            }
            return [...groups.values()];
          }
          const groups = [];
          let group = null;
          for (const m of machines.filter(m => m.s.inputs[k] != null)) {
            const rate = m.s.inputs[k] * m.share;
            if (!group || !(k in producer) && group.rate + rate > laneCap + 1e-9) groups.push(group = { k, res: k, fed: [], rate: 0 });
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
      const laneRate = (k, fallback = BUS_MAX_PHASE) => k in producer
        ? lines[producer[k]].s.itemOutputs[k] * lines[producer[k]].s.count
        : (assigned.get(k)?.rate ?? products[k]?.rate ?? fallback);
      if (fold) {
        const tile = (x, y, r = 0, rate = null) => tagRate(put(laneBridge, x, y, r), rate);
        const routes = new Map(), roots = new Map(), remRate = new Map(), noRelay = new Set(), localLinks = [];
        const takeOf = (m, res) => m.s.itemFeed?.[res] ?? (m.s.inputs[res] ?? 0) * m.share;
        relayBlock = noRelay;
        const unitShape = r => {
          const ms = r.machines;
          if (!unitTurn || ms.length < 3) return null;
          const szs = ms.map(m => m.sz).join();
          if (ms.length === 5 && szs === '3,3,5,7,9') {
            return {
              w: 21, height: 18,
              // Keep the bay under tetrative (y=0..6) open for height<=6 crafter panels.
              boxes: [[0, 0, 9, 9], [0, 7, 21, 18]],
              places: [[1, 1, R], [4, 1, U], [3, 4, U], [1, 9, R], [8, 8, R]]
            };
          }
          if (ms.length === 4 && szs === '3,3,5,7') {
            return {
              w: 19, height: 11,
              boxes: [[0, 0, 19, 11]],
              places: [[1, 1, R], [4, 1, U], [3, 4, R], [8, 3, R]]
            };
          }
          if (ms.length === 3 && szs === '3,3,5') {
            return {
              w: 12, height: 10,
              boxes: [[0, 0, 12, 10]],
              places: [[1, 1, R], [4, 1, U], [3, 4, R]]
            };
          }
          return null;
        };
        const gateCol = (col, j, sz) => 1 + sz * col + (sz === 2 ? (j === 0 ? col % 2 : 1 - col % 2) : j);
        const panel = r => {
          if (r.s.lane) {
            const turned = unitShape(r);
            if (turned) {
              Object.assign(r, { mode: 'unitTurn', ...turned });
            } else {
              r.mode = 'unitStraight';
              const maxSz = Math.max(...r.machines.map(m => m.sz));
              r.floor = maxSz <= 3 ? 3 : 5;
              r.height = r.floor + maxSz + 1;
              r.w = r.width - 1;
              r.boxes = [[0, 0, r.w, r.height]];
            }
            if (r.w > fold) fail('panel wider than fold');
            return;
          }
          const sz = r.s.size, n = r.machines.length, k = r.consumed.length;
          const maxDualK = bankedLanes ? 3 : 2;
          const allCols = r.consumed.every(f => f.fed.length > 0);
          const beltDrop = k === 1 && !r.wet && sz <= 3 &&
            r.consumed[0].fed.every(m => (m.s.itemFeed?.[r.consumed[0].res] ?? m.s.inputs[r.consumed[0].res] * m.share) <= BUS_MAX + 1e-9);
          const tightWet = r.wet && !r.side && (
            sz === 2 && k <= 1 && keys(r.s.liquidInputs).length + keys(r.s.liquidOutputs).length === 1 &&
              (!k || r.consumed[0].fed.every(m => (m.s.itemFeed?.[r.consumed[0].res] ?? m.s.inputs[r.consumed[0].res] * m.share) <= BUS_MAX + 1e-9)) ||
            sz === 3 && k === 1 && !keys(r.s.itemOutputs).length && keys(r.s.liquidInputs).length + keys(r.s.liquidOutputs).length <= 2 &&
              r.consumed[0].fed.every(m => (m.s.itemFeed?.[r.consumed[0].res] ?? m.s.inputs[r.consumed[0].res] * m.share) <= BUS_MAX + 1e-9)
          );
          if (!k && n >= 2 && !keys(r.s.liquidInputs).length && !keys(r.s.itemOutputs).length &&
              keys(r.s.liquidOutputs).length === 1 && !keys(r.s.liquidDirs).length) {
            // Both banks empty into the same one-tile manifold. Let the
            // regular liquid router choose its exit and join the consumers.
            r.mode = 'pumps';
            r.w = Math.ceil(n / 2) * sz;
            r.height = 2 * sz + 1;
            r.boxes = [[0, 0, r.w, r.height]];
          } else if (!r.wet && n >= 4 && allCols && (sz === 2 && k <= 2 || sz === 3 && k <= maxDualK || bankedLanes && sz === 4 && k <= 4)) {
            const nt = Math.ceil(n / 2), nb = Math.floor(n / 2);
            r.mode = 'dual';
            r.nt = nt; r.nb = nb;
            r.w = nt * sz + 3;
            r.height = 5 + 2 * sz + 2 * k;
            r.boxes = [[0, 0, r.w, r.height]];
          } else if (!r.wet && (sz === 3 && k === 4 || splitBanks && sz === 2 && k === 3)) {
            r.mode = 'splitFace';
            r.floor = 1 + 2 * sz;
            r.w = n * sz + 2;
            r.height = r.floor + sz + 3;
            r.boxes = [[0, 0, r.w, r.height]];
          } else if (tightWet) {
            r.mode = 'tightWet';
            r.beltFeed = k === 1;
            r.floor = k ? 2 : 0;
            r.w = n * sz + 2;
            r.height = r.floor + sz + 1;
            r.boxes = [[0, 0, r.w, r.height]];
          } else if (!r.wet && (sz === 2 && k <= 2 || sz === 3 && k <= 3 || sz === 4 && k <= 4)) {
            r.mode = 'tight';
            r.beltFeed = beltDrop;
            r.floor = k ? (beltDrop ? 2 : 3 + 2 * (k - 1)) : 0;
            r.w = n * sz + 2;
            r.height = r.floor + sz + 1;
            r.boxes = [[0, 0, r.w, r.height]];
          } else {
            r.mode = 'plain';
            if (r.wet && !r.side && bankedLanes) {
              const p = sz + 1;
              r.machines.forEach((m, i) => { m.u = 1 + i * p; });
              r.width = r.machines.at(-1).u + sz + 1;
            }
            r.floor = k ? 3 + 2 * (k - 1) : 0;
            r.height = r.floor + sz + 1;
            r.w = r.width + (r.side ? 1 : 0);
            r.boxes = [[0, 0, r.w, r.height]];
          }
          if (r.w > fold) fail('panel wider than fold');
        };
        for (const r of rows) panel(r);
        const unitRows = rows.filter(r => r.s.lane);
        const crafterRows = rows.filter(r => !r.s.lane);
        if (foldOrder === 1) crafterRows.sort((a, b) => b.height - a.height || b.w - a.w);
        else if (foldOrder === 2) crafterRows.sort((a, b) => b.w - a.w || b.height - a.height);
        else crafterRows.sort((a, b) => b.w * b.height - a.w * a.height || b.height - a.height);
        if (bayFirst && unitRows[0]?.machines.length === 5) {
          // Reserve the shallow recess under the last tier for a wet
          // panel before a taller panel can straddle its right edge.
          const priority = r => r.w <= 12 && r.height <= 6 && r.wet ? 0 : r.mode === 'splitFace' && r.s.size === 3 ? 1 :
            r.mode === 'dual' ? 2 : r.w === 4 ? 3 : 4;
          crafterRows.sort((a, b) => priority(a) - priority(b));
        }
        const placed = [];
        const collides = (boxes, px, py, gap = 1) => boxes.some(([x0, y0, x1, y1]) =>
          placed.some(([ax0, ay0, ax1, ay1]) =>
            px + x0 < ax1 + gap && px + x1 + gap > ax0 && py + y0 < ay1 + gap && py + y1 + gap > ay0));
        const commitPlace = (r, px, py) => {
          r.x = px; r.y = py;
          for (const [x0, y0, x1, y1] of r.boxes) placed.push([px + x0, py + y0, px + x1, py + y1]);
        };
        if (unitTurn && unitRows.length) {
          for (const u of unitRows) {
            let done = false;
            for (let py = 0; !done; py++) for (let px = 0; px + u.w <= fold; px++) {
              if (!collides(u.boxes, px, py)) { commitPlace(u, px, py); done = true; break; }
            }
          }
          for (const r of crafterRows) {
            let done = false;
            for (let py = 0; !done; py++) for (let px = 0; px + r.w <= fold; px++) {
              if (!collides(r.boxes, px, py, bayFirst && px === 22 && !py ? 0 : 1)) { commitPlace(r, px, py); done = true; break; }
            }
          }
        } else {
          const gx = unitRows.length ? 1 : 0;
          const collides2d = (boxes, px, py) => boxes.some(([x0, y0, x1, y1]) =>
            placed.some(([ax0, ay0, ax1, ay1]) =>
              px + x0 < ax1 + gx && px + x1 + gx > ax0 && py + y0 < ay1 + 1 && py + y1 + 1 > ay0));
          for (const r of crafterRows) {
            let done = false;
            for (let py = 0; !done; py++) for (let px = 0; px + r.w <= fold; px++) {
              if (!collides2d(r.boxes, px, py)) { commitPlace(r, px, py); done = true; break; }
            }
          }
          let sy = crafterRows.length ? Math.max(...crafterRows.map(r => r.y + r.height)) + 1 : 0;
          for (const u of unitRows) {
            u.x = Math.min(Math.floor((fold - u.w) / 2), 2);
            u.y = sy;
            sy += u.height + 1;
          }
        }
        const y = Math.max(0, ...rows.map(r => r.y + r.height));
        for (const r of rows) {
          const { l, s, machines } = r;
          if (r.mode === 'unitTurn') {
            l.y0 = r.y; l.busY = r.y; l.topY = r.y + r.height;
            machines.forEach((m, i) => {
              const { s: t, sz } = m, a = lo({ size: sz }), [px, py, rot] = r.places[i];
              const c = { x: r.x + px + a, y: r.y + py + a, sz, l: { ...l, s: t } };
              c.t = put(t.block, c.x, c.y, rot, t.unitConfig ? { unit: t.unitConfig } : null, sz);
              m.c = c; crafters.push(c);
              if (t.power !== false) consumers.push(c);
            });
          } else if (r.mode === 'pumps') {
            const sz = s.size, a = lo({ size: sz });
            l.topY = r.y + sz;
            for (const [i, m] of machines.entries()) {
              const x = r.x + Math.floor(i / 2) * sz + a, y = r.y + (i % 2) * (sz + 1) + a;
              const t = put(s.block, x, y, 0, null, sz);
              m.c = { x, y, sz, l, t };
              crafters.push(m.c);
              if (s.power !== false) consumers.push(m.c);
            }
            continue;
          } else if (r.mode === 'dual') {
            const sz = s.size, k = r.consumed.length, nt = r.nt, nb = r.nb;
            const botOut = r.y, ycBot = r.y + 1, botIn = ycBot + sz;
            const ycTop = botIn + 3 + 2 * k, topIn = ycTop - 1, topOut = ycTop + sz;
            l.y0 = r.y; l.busY = ycTop; l.topY = topOut;
            const topMs = machines.slice(0, nt), botMs = machines.slice(nt);
            topMs.forEach((m, i) => {
              const a = lo({ size: sz });
              m.u = 1 + i * sz;
              const c = { x: r.x + m.u + a, y: ycTop + a, sz, l };
              c.t = put(s.block, c.x, c.y, 0, null, sz);
              m.c = c; crafters.push(c);
              if (s.power !== false) consumers.push(c);
            });
            botMs.forEach((m, i) => {
              const a = lo({ size: sz });
              m.u = 1 + i * sz;
              const c = { x: r.x + m.u + a, y: ycBot + a, sz, l };
              c.t = put(s.block, c.x, c.y, 0, null, sz);
              m.c = c; crafters.push(c);
              if (s.power !== false) consumers.push(c);
            });
            const [made] = keys(s.itemOutputs);
            const madeRate = s.itemOutputs[made] * s.count;
            if (!made || madeRate > laneCap + 1e-9) fail('cannot collect folded output');
            const pTop = topMs.map(m => tile(r.x + m.u, topOut, R, madeRate));
            const pBot = botMs.map(m => tile(r.x + m.u, botOut, R, madeRate));
            const collector = tile(r.x + nt * sz + 2, topOut, R, madeRate);
            const botEnd = tile(r.x + nt * sz + 2, botOut, U, madeRate);
            localLinks.push([...pTop, collector], [...pBot, botEnd], [botEnd, collector]);
            roots.set(made, { t: collector, ban: [L, 3] });
            for (const [j, f] of r.consumed.entries()) {
              let rem = remRate.get(f.k) ?? laneRate(f.k);
              const inEach = s.inputs[f.res] ?? BUS_MAX;
              const laneY = botIn + 2 + 2 * j;
              const cols = [...new Set(f.fed.map(m => machines.indexOf(m) % nt))].sort((a, b) => a - b);
              let last;
              for (const [ci, col] of cols.entries()) {
                const g = gateCol(col, j, sz), gx = r.x + g;
                const adjPrev = ci > 0 && g === gateCol(cols[ci - 1], j, sz) + 1;
                const adjNext = ci + 1 < cols.length && gateCol(cols[ci + 1], j, sz) === g + 1;
                if (!adjPrev) {
                  const before = tile(gx - 1, laneY, R, rem);
                  noRelay.add(key(gx - 1, laneY - 1)); noRelay.add(key(gx - 1, laneY + 1));
                  if (ci) localLinks.push([last, before]);
                  else { if (!routes.has(f.k)) routes.set(f.k, []); routes.get(f.k).push({ t: before, ban: R, rate: rem }); }
                }
                put('underflow-gate', gx, laneY);
                noRelay.add(key(gx, laneY - 1)); noRelay.add(key(gx, laneY + 1));
                const needTop = f.fed.includes(topMs[col]);
                const needBot = col < nb && f.fed.includes(botMs[col]);
                if (needTop) {
                  const elbow = tile(gx, laneY + 1, U, inEach);
                  noRelay.add(key(gx - 1, topIn)); noRelay.add(key(gx + 1, topIn));
                  localLinks.push([elbow, tile(gx, topIn, U, inEach)]);
                  rem = Math.max(0, rem - takeOf(topMs[col], f.res));
                }
                if (needBot) {
                  const elbow = tile(gx, laneY - 1, 3, inEach);
                  noRelay.add(key(gx - 1, botIn)); noRelay.add(key(gx + 1, botIn));
                  localLinks.push([elbow, tile(gx, botIn, 3, inEach)]);
                  rem = Math.max(0, rem - takeOf(botMs[col], f.res));
                }
                if (!adjNext) {
                  if (ci < cols.length - 1 || continues(f.k, r.l.k)) {
                    last = tile(gx + 1, laneY, R, rem);
                    noRelay.add(key(gx + 1, laneY - 1)); noRelay.add(key(gx + 1, laneY + 1));
                  } else noRelay.add(key(gx + 1, laneY));
                }
              }
              remRate.set(f.k, rem);
              if (continues(f.k, r.l.k)) routes.get(f.k).at(-1).out = { t: last, ban: L, rate: rem };
            }
            continue;
          } else {
            const yc = r.y + r.floor;
            l.y0 = r.y; l.busY = yc; l.topY = yc + Math.max(...machines.map(m => m.sz));
            for (const [i, m] of machines.entries()) {
              const { s: t, sz } = m, a = lo({ size: sz });
              if (r.mode === 'tight' || r.mode === 'tightWet' || r.mode === 'splitFace') m.u = 1 + i * sz;
              const c = { x: r.x + m.u + a, y: s.lane ? yc : yc + a, sz, l: s.lane ? { ...l, s: t } : l };
              c.t = put(t.block, c.x, c.y, s.lane ? R : 0, t.unitConfig ? { unit: t.unitConfig } : null, sz);
              m.c = c; crafters.push(c);
              if (t.power !== false) consumers.push(c);
            }
          }
          if (s.lane) {
            const { c } = machines.at(-1), dE = dirs[c.t.rot][0], dN = dirs[c.t.rot][1];
            const faceX = c.x + (dE > 0 ? hi(c.t) : dE < 0 ? -lo(c.t) : 0);
            const faceY = c.y + (dN > 0 ? hi(c.t) : dN < 0 ? -lo(c.t) : 0);
            outs[s.out] = { t: c.t, mark: { x: faceX, y: faceY }, side: sides[c.t.rot] };
            const dxMax = c.t.block === 'naval-factory' || machines.at(-1).s.naval ? 5 : 4;
            const dyLo = machines.at(-1).s.naval ? 4 : Math.min(3, lo(c.t)), dyHi = machines.at(-1).s.naval ? 4 : Math.min(3, hi(c.t));
            for (let dx = 1; dx <= dxMax; dx++) for (let dy = -dyLo; dy <= dyHi; dy++) {
              reserved.add(key(faceX + dE * dx - dN * dy, faceY + dN * dx + dE * dy));
            }
          } else {
            const [made] = keys(s.itemOutputs);
            if (made) {
              const madeRate = s.itemOutputs[made] * s.count;
              if (madeRate > laneCap + 1e-9) fail('cannot collect folded output');
              const p = r.mode === 'splitFace'
                ? machines.map((m, i) => tile(r.x + m.u + (i % 2 === 0 ? 0 : s.size - 1), l.topY, R, madeRate))
                : machines.map(m => tile(r.x + m.u, l.topY, R, madeRate));
              if (r.mode === 'tightWet') {
                for (const m of machines) {
                  noRelay.add(key(r.x + m.u + 1, l.topY));
                  noRelay.add(key(r.x + m.u + 1, l.topY + 1));
                }
              }
              localLinks.push(p);
              roots.set(made, { t: p.at(-1), ban: r.mode === 'splitFace' ? [L, 3] : machines.length > 1 ? [L, 3] : 3 });
            }
          }
          if (s.lane) {
            const record = (k, t, ban, out) => {
              if (!routes.has(k)) routes.set(k, []);
              routes.get(k).push({ t, ban, out });
            };
            const seen = new Map();
            for (const m of machines) for (const { k, fed } of r.consumed)
              if (fed.includes(m)) seen.set(k, m);
            for (const m of machines) {
              const at = r.consumed.filter(f => f.fed.includes(m));
              const loX = m.c.x - lo(m.c.t), hiX = m.c.x + hi(m.c.t);
              const by = m.c.y - lo(m.c.t) - 1, ty = m.c.y + hi(m.c.t) + 1;
              const pos = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y)) && !noRelay.has(key(x, y));
              const keepGoing = k => continues(k, r.l.k) || exitsAt(k, r.l.k);
              const gates = at.filter(({ k }) => keepGoing(k) || seen.get(k) !== m);
              for (const { k } of gates) {
                const options = [
                  ...[by, ty].flatMap(y => Array.from({ length: m.sz - 2 }, (_, i) => [loX + 1 + i, y, R, y === by ? U : 3])),
                  ...[loX - 1, hiX + 1].flatMap(x => Array.from({ length: m.sz - 2 }, (_, i) => [x, by + 2 + i, U, x < loX ? R : L]))
                ];
                if (m === machines[0]) options.unshift([loX - 1, m.c.y, U, R]);
                const spot = options.find(([x, y, r, d]) => {
                  const [dx, dy] = dirs[r], [sx, sy] = dirs[d];
                  return pos(x - dx, y - dy) && pos(x, y) && pos(x + dx, y + dy) && pos(x - sx, y - sy) &&
                    occupied.get(key(x + sx, y + sy)) === m.c.t;
                });
                if (!spot) fail('no face for folded payload gate ' + k + ' of ' + m.s.block);
                const [x, y, r, d] = spot, [dx, dy] = dirs[r], [sx, sy] = dirs[d], kr = laneRate(k);
                const a = tile(x - dx, y - dy, r, kr), b = tile(x + dx, y + dy, r, kr);
                put('underflow-gate', x, y);
                for (const off of [-1, 0, 1]) noRelay.add(key(x + off * dx - sx, y + off * dy - sy));
                noRelay.add(key(x - 2 * dx, y - 2 * dy)); noRelay.add(key(x + 2 * dx, y + 2 * dy));
                record(k, a, r, { t: b, ban: (r + 2) % 4 });
              }
              for (const { k } of at.filter(({ k }) => !keepGoing(k) && seen.get(k) === m)) {
                const xs = Array.from({ length: m.sz }, (_, i) => loX + i);
                const faces = [by, ty].flatMap(y => xs.map(x => [x, y, y === by ? U : 3]));
                for (let y = by + 1; y < ty; y++) faces.push([loX - 1, y, R], [hiX + 1, y, L]);
                const face = faces.find(([x, y, d]) => pos(x, y) &&
                  occupied.get(key(x + dirs[d][0], y + dirs[d][1])) === m.c.t &&
                  dirs.every(([dx, dy], i) => {
                    if (i === d) return true;
                    const b = occupied.get(key(x + dx, y + dy));
                    return b?.block !== PHASE && b?.block !== BRIDGE && b?.block !== 'underflow-gate' && !crafters.some(c => c.t === b && k in c.l.s.inputs);
                  }));
                if (!face) fail('no face for folded payload terminal ' + k);
                const [x, y, d] = face;
                for (const [i, [dx, dy]] of dirs.entries()) if (i !== d) noRelay.add(key(x + dx, y + dy));
                record(k, tile(x, y, d, m.s.inputs[k] ?? BUS_MAX), d);
              }
            }
            continue;
          }
          {
            const yc = r.y + r.floor;
            const feeds = r.consumed;
            const gates = new Map();
            if (r.mode === 'tight' || r.mode === 'tightWet' || r.mode === 'splitFace') {
              machines.forEach((m, i) => {
                for (let j = 0; j < feeds.length; j++) if (feeds[j].fed.includes(m)) {
                  const col = r.mode === 'splitFace' && j === s.size ? m.u + (i % 2 === 0 ? s.size - 1 : 0) : gateCol(i, j, s.size);
                  gates.set(key(m.u, j), col);
                }
              });
            } else {
              const previous = [];
              for (const m of machines) {
                let off = -1;
                for (const [j, f] of feeds.entries()) if (f.fed.includes(m)) {
                  off = Math.max(off + 1, (previous[j] ?? -100) + 2 - m.u);
                  if (off === m.sz && r.side) {
                    gates.set(key(m.u, j), m.u - 2); continue;
                  }
                  if (off >= m.sz) fail('folded feed ran out of face tiles');
                  gates.set(key(m.u, j), previous[j] = m.u + off);
                }
              }
            }
            for (const [j, f] of feeds.entries()) {
              let rem = remRate.get(f.k) ?? laneRate(f.k);
              const inEach = s.inputs[f.res] ?? BUS_MAX;
              const topFeed = r.mode === 'splitFace' && j === s.size;
              // A terminal bridge next to a collector can unload into it.
              // Use a directed pair of belts for the short top drop instead.
              const drop = r.beltFeed || topFeed && splitBanks && f.fed.every(m => m.s.inputs[f.res] <= BUS_MAX);
              const laneY = topFeed ? l.topY + 2 : yc - (r.beltFeed ? 2 : 3) - 2 * j;
              let last;
              for (const [i, m] of f.fed.entries()) {
                const g = gates.get(key(m.u, j)), gx = r.x + g, faceX = r.x + m.u;
                const adjPrev = i > 0 && g === gates.get(key(f.fed[i - 1].u, j)) + 1;
                const adjNext = i + 1 < f.fed.length && gates.get(key(f.fed[i + 1].u, j)) === g + 1;
                if (!adjPrev) {
                  const before = tile(gx - 1, laneY, R, rem);
                  noRelay.add(key(gx - 1, laneY - 1)); noRelay.add(key(gx - 1, laneY + 1));
                  if (i) localLinks.push([last, before]);
                  else { if (!routes.has(f.k)) routes.set(f.k, []); routes.get(f.k).push({ t: before, ban: R, rate: rem }); }
                }
                put('underflow-gate', gx, laneY);
                noRelay.add(key(gx, laneY - 1)); noRelay.add(key(gx, laneY + 1));
                const faceY = topFeed ? l.topY : yc - 1;
                if (drop) {
                  noRelay.add(key(gx - 1, faceY)); noRelay.add(key(gx + 1, faceY));
                  if (topFeed) put('titanium-conveyor', gx, faceY + 1, 3);
                  put('titanium-conveyor', gx, faceY, topFeed ? 3 : U);
                } else {
                  const elbow = tile(gx, topFeed ? laneY - 1 : laneY + 1, topFeed ? 3 : U, inEach);
                  if (g < m.u) {
                    noRelay.add(key(faceX - 1, yc - 1)); noRelay.add(key(faceX - 1, yc + 1));
                    localLinks.push([elbow, tile(gx, yc, R, inEach), tile(faceX - 1, yc, R, inEach)]);
                  } else {
                    noRelay.add(key(gx - 1, faceY)); noRelay.add(key(gx + 1, faceY));
                    localLinks.push([elbow, tile(gx, faceY, topFeed ? 3 : U, inEach)]);
                  }
                }
                rem = Math.max(0, rem - takeOf(m, f.res));
                if (!adjNext) {
                  if (i < f.fed.length - 1 || continues(f.k, r.l.k)) {
                    last = tile(gx + 1, laneY, R, rem);
                    noRelay.add(key(gx + 1, laneY - 1)); noRelay.add(key(gx + 1, laneY + 1));
                  } else noRelay.add(key(gx + 1, laneY));
                }
              }
              remRate.set(f.k, rem);
              if (continues(f.k, r.l.k)) routes.get(f.k).at(-1).out = { t: last, ban: L, rate: rem };
            }
          }
        }
        for (const points of localLinks) chain(points);
        // Tight panels can expose their outermost row and column. Keep
        // a second track below the payload terminals for crossing links.
        const box = bayFirst ? [0, fold - 1, -2, y - 1] :
          compactAcross && foldOrder === 2 && rows.some(r => r.s.block === 'silicon-arc-furnace') ? [-1, fold - 1, -1, y - 1] : [-1, fold, -1, y];
        const canPlace = (x, y, allow = null) => x >= box[0] && x <= box[1] && y >= box[2] && y <= box[3] &&
          !occupied.has(key(x, y)) && !noRelay.has(key(x, y)) && !reserved.has(key(x, y)) &&
          !dirs.some(([dx, dy]) => {
            const n = occupied.get(key(x + dx, y + dy));
            return (n?.block === PHASE || n?.block === BRIDGE) && !n.config && n !== allow || n?.block === 'underflow-gate' ||
              n?.size > 1 || n && crafters.some(c => c.t === n);
          });
        const maxJump = laneBridge === PHASE ? 12 : 4;
        const linkRoute = (start, end, bank, exportRes = null, routeRate = BUS_MAX_PHASE) => {
          const target = end?.t;
          const tryWithJump = jumpLimit => {
          const froms = [];
          if (start) froms.push({ ...start.t });
          else {
            const offer = (x, y, rot) => {
              if (canPlace(x, y, target)) froms.push({ x, y, rot, external: true });
            };
            for (let x = box[0] + 1; x < box[1]; x++) { offer(x, box[2], U); offer(x, box[3], 3); }
            for (let y = box[2] + 1; y < box[3]; y++) { offer(box[0], y, R); offer(box[1], y, L); }
          }
          const isEdge = (x, y) => x === box[0] || x === box[1] || y === box[2] || y === box[3];
          const edgeDir = (x, y) => x === box[0] ? L : x === box[1] ? R : y === box[2] ? 3 : U;
          const queue = froms, seen = new Set(froms.map(p => key(p.x, p.y)));
          for (let i = 0; i < queue.length; i++) {
            const p = queue[i];
            if (!target && isEdge(p.x, p.y) && p.prev && !dirs.some(([ex, ey]) => {
              const n = occupied.get(key(p.x + ex, p.y + ey));
              return n?.block === PHASE || n?.block === BRIDGE;
            })) {
              const dir = edgeDir(p.x, p.y), [dx, dy] = dirs[dir];
              if (!occupied.has(key(p.x + dx, p.y + dy)) && !reserved.has(key(p.x + dx, p.y + dy))) {
                const points = [];
                for (let q = p; q; q = q.prev) points.push(q.prev ? tile(q.x, q.y, q === p ? dir : 0, routeRate) : tagRate(start.t, routeRate));
                const outTile = points[0];
                reserve(outTile, 1);
                outs[exportRes] = { t: outTile };
                chain(points.reverse());
                return true;
              }
            }
            for (const [r, [dx, dy]] of dirs.entries()) {
              if (!p.prev && ((Array.isArray(start?.ban) ? start.ban.includes(r) : r === start?.ban) || p.external && (r + 2) % 4 === p.rot)) continue;
              for (let n = jumpLimit; n >= 1; n--) {
                const x = p.x + dx * n, y = p.y + dy * n, k = key(x, y);
                if (target && x === target.x && y === target.y && (r + 2) % 4 !== end.ban) {
                  const points = [tagRate(target, routeRate)];
                  for (let q = p; q; q = q.prev) {
                    if (q.prev) points.push(tile(q.x, q.y, 0, routeRate));
                    else if (start) points.push(tagRate(start.t, routeRate));
                    else {
                      const inlet = reserve(tile(q.x, q.y, q.rot, bank.rate), -1);
                      append(items, bank.k, { t: inlet, rate: bank.rate }); points.push(inlet);
                    }
                  }
                  chain(points.reverse());
                  return true;
                }
                if (seen.has(k) || !canPlace(x, y)) continue;
                seen.add(k); queue.push({ x, y, prev: p });
              }
            }
          }
          return false;
          };
          if (preferBridge && routeRate <= BUS_MAX + 1e-9 && maxJump > 4 && tryWithJump(4)) return;
          if (tryWithJump(maxJump)) return;
          fail('no folded route for ' + (exportRes ?? bank?.k ?? 'intermediate') + ' into ' + (target ? key(target.x, target.y) : 'outlet'));
        };
        const jobs = carry.flatMap(k => {
          let from = roots.get(k);
          const kr = laneRate(k);
          const list = (routes.get(k) ?? []).map(to => {
            const legRate = from?.rate ?? to.rate ?? kr;
            const job = { from, to, bank: assigned.get(k), routeRate: legRate };
            from = to.out;
            return job;
          });
          if (k in producer && products[k]?.kind === 'item') list.push({ from, to: null, exportRes: k, routeRate: from?.rate ?? products[k]?.rate ?? kr });
          return list;
        });
        // Connect constrained inter-panel links before picking edge inlets.
        jobs.sort((a, b) => (preferBridge ? Number(a.routeRate <= BUS_MAX + 1e-9) - Number(b.routeRate <= BUS_MAX + 1e-9) : 0) || Number(!a.from) - Number(!b.from) || Number(!a.to) - Number(!b.to));
        for (const { from, to, bank, exportRes, routeRate } of jobs) linkRoute(from, to, bank, exportRes, routeRate);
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
          const kr = laneRate(k);
          if (continues(k, l.k)) {
            const col = bankedLanes ? outgoingLegs[l.k].get(k).col : crossings[l.k].indexOf(k);
            const corner = tagRate(put(laneBridge, turnX(col), y, U), kr);
            arriving.set(k, corner);
            return corner;
          }
          if (exitsAt(k, l.k)) {
            const out = tagRate(reserve(put(laneBridge, endX, y, E), 1), kr);
            noRelay.add(key(endX, y - 1)); noRelay.add(key(endX, y + 1));
            outs[k] = { t: out };
            return out;
          }
          return null;
        };
        const source = (k, y, rate = 0) => {
          const from = arriving.get(k);
          const kr = laneRate(k, rate);
          if (from) {
            arriving.delete(k);
            const corner = tagRate(put(laneBridge, from.x, y, E), kr);
            chains.push([from, corner]);
            return corner;
          }
          if (rate > laneCap + 1e-9) fail(`${k} needs ${+rate.toFixed(2)} items/s on one lane`);
          const port = reserve(put(laneBridge, startX, y, E), -1);
          const bank = assigned.get(k);
          tagRate(port, bank?.rate ?? rate);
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
            } else points.push(tagRate(put(laneBridge, X(g - 1), y, E), laneRate(k, rate)));
            put('underflow-gate', X(g), y);
            keep(g, y - 1); keep(g - 1, y - 1); keep(g - 1, y + 1);
            const inEach = s.inputs[k] ?? BUS_MAX;
            if (sideways) {
              for (const dy of [-1, 1]) keep(u - 1, yc + dy);
              chains.push([tagRate(put(laneBridge, X(g), y + 1, U), inEach), tagRate(put(laneBridge, X(g), yc, E), inEach), tagRate(put(laneBridge, X(u - 1), yc, E), inEach)]);
            } else chains.push([tagRate(put(laneBridge, X(g), y + 1, U), inEach), tagRate(put(laneBridge, X(g), yc - 1, U), inEach)]);
            const last = i === fed.length - 1, after = last ? destination(k, y) : true;
            if (after) points.push(tagRate(put(laneBridge, X(g + 1), y, E), laneRate(k, rate)));
            else keep(g + 1, y);
            if (last && after) points.push(after);
          }
          for (let i = 0; i < points.length; i += 2) chains.push([points[i], points[i + 1]]);
        }
        const [made] = keys(s.itemOutputs);
        if (made && !s.lane) {
          const rate = s.itemOutputs[made] * s.count;
          if (rate > laneCap + 1e-9) fail(`${made} collection needs ${+rate.toFixed(2)} items/s`);
          const take = machines.map(m => tagRate(put(laneBridge, X(m.u), topY, E), rate));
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
      if (!erekir && !Object.hasOwn(liquids, res) && users.length) {
        const internalSources = liquidOutputs.filter(c => c.l.s.liquidOutputs[res] && c.l.s.exportLiquid !== res);
        const exportSources = liquidOutputs.filter(c => c.l.s.exportLiquid === res);
        const totalProd = sum(internalSources.map(c => c.l.s.liquidOutputs[res]));
        if (internalSources.length > 1 && totalProd > PIPE_MAX + 1e-9) {
          // Partition high-flow internal liquid networks into independent <= PIPE_MAX
          // sub-circuits so neither merges nor high-draw consumers hit a single-pipe cap.
          const sortedSources = [...internalSources].sort((a, b) => a.x - b.x || a.y - b.y);
          const sortedSinks = [...users].sort((a, b) => a.x - b.x || a.y - b.y);
          const sinkNeed = c => c.l.s.liquidFeed?.[res] ?? (c.l.s.liquidInputs[res] * (c.l.s.unit ? c.l.s.run : 1));
          const groups = [];
          const hasBigSink = sortedSinks.some(c => sinkNeed(c) > PIPE_MAX + 1e-9);
          const count = Math.ceil(totalProd / PIPE_MAX - 1e-9);
          if (!hasBigSink && sortedSinks.length >= count) {
            const sinkGroups = [];
            let cur = null;
            for (const c of sortedSinks) {
              const need = sinkNeed(c);
              if (!cur || cur.need + need > PIPE_MAX + 1e-9) {
                cur = { sinks: [], sources: [], need: 0, supply: 0, outlet: false };
                sinkGroups.push(cur);
              }
              cur.sinks.push(c);
              cur.need += need;
            }
            const remaining = [...sortedSources];
            for (const g of sinkGroups) {
              const cx = sum(g.sinks.map(s => s.x)) / g.sinks.length;
              const cy = sum(g.sinks.map(s => s.y)) / g.sinks.length;
              remaining.sort((a, b) => (Math.abs(a.x - cx) + Math.abs(a.y - cy)) - (Math.abs(b.x - cx) + Math.abs(b.y - cy)));
              while (remaining.length && g.supply + 1e-9 < g.need) {
                const idx = remaining.findIndex(s => g.supply + s.l.s.liquidOutputs[res] <= PIPE_MAX + 1e-9);
                const pick = remaining.splice(idx >= 0 ? idx : 0, 1)[0];
                g.sources.push(pick);
                g.supply += pick.l.s.liquidOutputs[res];
              }
            }
            for (const s of remaining) {
              const target = sinkGroups
                .filter(g => g.supply + s.l.s.liquidOutputs[res] <= PIPE_MAX + 1e-9)
                .sort((a, b) => a.supply - b.supply)[0] ?? sinkGroups.sort((a, b) => a.supply - b.supply)[0];
              target.sources.push(s);
              target.supply += s.l.s.liquidOutputs[res];
            }
            groups.push(...sinkGroups.filter(g => g.sources.length && g.sinks.length));
          } else {
            // Split sources into balanced <= PIPE_MAX banks and feed consumers across them.
            const banks = Array.from({ length: count }, () => ({ sources: [], sinks: [], supply: 0, outlet: false }));
            let bi = 0;
            const targetPerBank = totalProd / count;
            for (const s of sortedSources) {
              const out = s.l.s.liquidOutputs[res];
              if (bi + 1 < count && banks[bi].sources.length &&
                  (banks[bi].supply + out > PIPE_MAX + 1e-9 || banks[bi].supply >= targetPerBank - 1e-9)) bi++;
              banks[bi].sources.push(s);
              banks[bi].supply += out;
            }
            const activeBanks = banks.filter(b => b.sources.length);
            const totalNeed = sum(sortedSinks.map(sinkNeed)) || 1;
            let assigned = 0;
            for (const c of sortedSinks) {
              const frac = sinkNeed(c) / totalNeed;
              const wantBanks = Math.max(1, Math.min(activeBanks.length, Math.ceil(frac * activeBanks.length - 1e-9)));
              for (let i = 0; i < wantBanks; i++) {
                const bank = activeBanks[(assigned + i) % activeBanks.length];
                if (!bank.sinks.includes(c)) bank.sinks.push(c);
              }
              assigned = (assigned + wantBanks) % activeBanks.length;
            }
            for (const b of activeBanks) {
              if (!b.sinks.length) b.sinks.push(sortedSinks[0]);
              groups.push(b);
            }
          }
          if (exportSources.length) groups.push({ sources: exportSources, sinks: [], outlet: true });
          return groups.map(g => [res, null, g]);
        }
      }
      return liquidOutputs.some(c => c.l.s.exportLiquid === res) ? [[res, false], [res, true]] : [[res, null]];
    });
    const pipeBridges = new Map();
    const isolatedPipes = new Map();
    const conduitRes = new Map();
    const unlinkedLiquids = new Map();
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
      const sinksRaw = group?.sinks ?? (exportOnly ? [] : crafters.filter(c => c.l.s.liquidInputs[res]));
      const sinks = !erekir && sources.length > 1 && sinksRaw.length > 1
        ? [...sinksRaw].sort((a, b) => (b.l.s.liquidInputs[res] ?? 0) - (a.l.s.liquidInputs[res] ?? 0))
        : sinksRaw;
      const sourceSet = new Set(sources);
      const foreign = new Map(liquidOutputs.map(c => [c.t, keys(c.l.s.liquidOutputs)
        .filter(k => k !== res || !sourceSet.has(c)).map(k => c.l.s.liquidDirs[k])]));
      const neighbours = (x, y) => dirs.map((_, r) => occupied.get(key(...adj(x, y, r))));
      const exposed = (x, y, ignore = null) => neighbours(x, y).some((t, r) =>
        t !== ignore && foreign.get(t)?.some(d => d == null || d === (r + 2) % 4));
      const network = new Map();
      const canBranch = p => !p.outlet && !p.bridge && !p.collector && !exposed(p.x, p.y) &&
        neighbours(p.x, p.y).every(t => t?.block !== PIPE && (!conduitRes.has(t) || conduitRes.get(t) === res)) &&
        (!erekir || !p.inlet && !p.source &&
          [...p.out].every(r => {
            const child = network.get(key(...adj(p.x, p.y, r)));
            return !child || child.out.has(r) || child.bridge;
          }));
      const open = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y)) &&
        neighbours(x, y).every(t => t?.block !== router && isolatedPipes.get(t) !== res && (!unlinkedLiquids.has(t) || unlinkedLiquids.get(t) === res));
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
      }).map(p => erekir ? { ...p, r: (p.r + 2) % 4, source: true } : { ...p, faceOut: true });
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
          [[0, false], [1, false], [3, false], [3, true]]) {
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
              if (branchLater && !branchable || erekir && pairs.length && !bridgeFits(pairs)) continue;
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
              if (allowJump && !p.jump && !p.inlet && (!p.faceOut || r !== p.r) && occupied.has(key(x, y))) {
                for (let n = 2; n <= 4; n++) {
                  const bx = p.x + dx * n, by = p.y + dy * n;
                  if (ok(bx, by) && !exposed(bx, by) && !pathContains(p, bx, by) &&
                      (erekir || !neighbours(bx, by).some(t => conduitRes.has(t) && conduitRes.get(t) !== res))) {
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
        // Adjacent machines can branch off a conduit already running along
        // their intake face without routing a separate branch around them.
        if (sinks[i] && (!erekir || sinks[i].l.s.unit)) {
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
        if (i === 0 && !collected) {
          for (const c of sources.slice(1)) {
            if (outputFace(c).some(p => {
              const t = network.get(key(p.x, p.y));
              return t && !t.bridge && (erekir ? t.out.has(p.r) || t.out.size > 1 : !t.out.has(p.r));
            })) continue;
            route(() => outputFace(c).filter(p => !exposed(p.x, p.y)), () => [...network.values()].filter(p => !p.bridge).flatMap(p => dirs.flatMap((_, r) =>
              p.out.has(r) ? [] : [{ x: p.x + dirs[r][0], y: p.y + dirs[r][1], r: (r + 2) % 4 }])));
          }
        }
      }
      for (const p of network.values()) {
        const bInfo = pipeBridges.get(key(p.x, p.y));
        const bCfg = !erekir && bInfo?.to ? { point: [bInfo.to.x - p.x, bInfo.to.y - p.y] } : null;
        const t = put(p.bridge ? (erekir ? 'reinforced-bridge-conduit' : 'bridge-conduit') : p.out.size > 1 ? router : PIPE, p.x, p.y, p.out.values().next().value, bCfg);
        conduitRes.set(t, res);
        if (!erekir && (t.block === router || (p.bridge && !bCfg))) unlinkedLiquids.set(t, res);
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
        const fastTap = o.block === PHASE && rate > BUS_MAX + 1e-9 && rate <= BUS_MAX_PHASE + 1e-9;
        const sides = [o.rot + 1, o.rot + 3].map(r => [sx + dirs[r % 4][0], sy + dirs[r % 4][1]]);
        if ((!fastTap && rate > BUS_MAX + 1e-9) || rate > BUS_MAX_PHASE + 1e-9 || occupied.has(sk) ||
            [1, 2, 3, ...(fastTap ? [4] : [])].some(d => !clear(sx + d * dx, sy + d * dy)) ||
            sides.some(([a, b]) => occupied.has(key(a, b))) || !quiet(sx + dx, sy + dy, [sk])) {
          throw new Error(`no room for the ${res} overdrive fuel tap`);
        }
        put('underflow-gate', sx, sy);
        let out;
        if (fastTap) {
          put(PHASE, sx + dx, sy + dy, o.rot, { point: [dx, dy] });
          out = reserve(put(PHASE, sx + 2 * dx, sy + 2 * dy, o.rot), 1);
          reserved.add(key(sx + 4 * dx, sy + 4 * dy));
        } else {
          out = reserve(put(beltFor(rate), sx + dx, sy + dy, o.rot), 1);
          reserved.add(key(sx + 3 * dx, sy + 3 * dy));
        }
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
      const origX0 = Math.min(...all.map(t => t.x - lo(t))), origY0 = Math.min(...all.map(t => t.y - lo(t)));
      const origX1 = Math.max(...all.map(t => t.x + hi(t))), origY1 = Math.max(...all.map(t => t.y + hi(t)));
      const bx0 = origX0 - 8, by0 = origY0 - 8, bx1 = origX1 + 8, by1 = origY1 + 8;
      const outPen = (x, y) => (x < origX0 ? origX0 - x : x > origX1 ? x - origX1 : 0) * 18 + (y < origY0 ? origY0 - y : y > origY1 ? y - origY1 : 0) * 18;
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
              if (ok(x + dx, y + dy, false)) push(x + dx, y + dy, c + 1 + outPen(x + dx, y + dy), { at: [x, y] });
              for (let k = 2; k <= 4; k++) {
                const bx = x + k * dx, by = y + k * dy;
                if (!empty(bx, by) || !empty(bx - dy, by + dx) || !empty(bx + dy, by - dx) || !ok(bx + dx, by + dy, false)) continue;
                push(bx + dx, by + dy, c + 4 + k + outPen(bx, by) + outPen(bx + dx, by + dy), { at: [x, y], hop: [bx, by], d });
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
              const [bx, by] = nextStep.via.hop, d = nextStep.via.d, hb = nextStep.via.block ?? SERPULO_BRIDGE;
              const h1 = put(hb, x, y, d, { point: [bx - x, by - y] });
              const h2 = put(hb, bx, by, d);
              if (hb === PHASE) { consumers.push({ x: h1.x, y: h1.y, sz: 1, t: h1 }); consumers.push({ x: h2.x, y: h2.y, sz: 1, t: h2 }); }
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
    const bridgeRange = { [SERPULO_BRIDGE]: 4, 'bridge-conduit': 4, [PHASE]: 12 };
    const STRAIGHT = new Set(['conveyor', 'titanium-conveyor', 'duct', 'armored-duct', SERPULO_PIPE, 'reinforced-conduit']);
    const scanned = new Set(['duct-bridge', 'reinforced-bridge-conduit']);
    const fixed = new Set([...Object.values(items).flat(), ...Object.values(liquidPorts).flat(),
      ...Object.values(outs), ...dedicatedOuts, ...byproducts, ...seeds].map(p => p.t).filter(Boolean));
    if (excess) fixed.add(excess);
    for (const b of boosters) for (const f of b.feeds) fixed.add(f);
    const recipeOf = new Map(crafters.map(c => [c.t, c.l.s]));
    const exchanges = (a, b) => keys(a.itemOutputs).some(k => Object.hasOwn(b.inputs, k)) ||
      keys(a.liquidOutputs).some(k => Object.hasOwn(b.liquidInputs, k));
    const LIQUID = new Set([SERPULO_PIPE, 'bridge-conduit', 'reinforced-conduit', router, 'reinforced-bridge-conduit']);
    // What a block can push into a neighbour: a linked item bridge only
    // sends along its link, a conduit only moves liquids, and a crafter only
    // its own outputs. A reserved tile stands for the player's connection.
    const kind = t => t.pseudo ? 'port' : recipeOf.has(t) ? recipeOf.get(t).unit ? 'unit' : 'crafter' :
      bridgeRange[t.block] && t.config?.point ? (LIQUID.has(t.block) ? 'linked-liquid' : 'linked') : LIQUID.has(t.block) ? 'liquid' : 'other';
    const pushes = (a, b) => {
      const ka = kind(a), kb = kind(b);
      if (ka === 'linked' || ka === 'linked-liquid' || kb === 'unit' && ka === 'liquid') return false;
      if (ka === 'port') return kb !== 'linked' && kb !== 'linked-liquid' && kb !== 'port';
      if (ka === 'liquid') return kb === 'linked-liquid' || kb !== 'linked' && kb !== 'other' || kb === 'other' && LIQUID.has(b.block);
      if (ka === 'crafter') {
        const r = recipeOf.get(a);
        if (kb === 'crafter') return exchanges(r, recipeOf.get(b));
        if (kb === 'liquid' || kb === 'linked-liquid') return keys(r.liquidOutputs).length > 0;
        if (kb === 'linked') return keys(r.itemOutputs).length > 0;
        return true;
      }
      return kb !== 'liquid' && kb !== 'linked-liquid';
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
      if (!removedLines) return placePower(!!flush || splitRaw);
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
      if (!nodes) { restore(original); return placePower(!!flush || splitRaw); }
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
        if ((splitRaw || fold) && (x < minX || x > maxX || y < minY || y > maxY)) continue;
        if (!occupied.has(key(x, y)) && !reserved.has(key(x, y))) free.set(key(x, y), { x, y, sz: 1 });
      }
      let bx0 = minX, bx1 = maxX, by0 = minY, by1 = maxY;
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
            const added = compacted ? (Math.max(bx1, n.x) - Math.min(bx0, n.x) + 1) * (Math.max(by1, n.y) - Math.min(by0, n.y) + 1) -
              (bx1 - bx0 + 1) * (by1 - by0 + 1) : 0;
            return -16 * cover + dist(n, c) + (outside ? (compacted ? 24 + added * 2 : 4) : 0) +
              (preferred.has(n.y) && n.x >= 0 && n.x < W ? 0 : 2);
          }, n => reach(n, c));
          if (!p) throw new Error(`a power node cannot reach ${c.t.block}`);
          bx0 = Math.min(bx0, p.x); bx1 = Math.max(bx1, p.x);
          by0 = Math.min(by0, p.y); by1 = Math.max(by1, p.y);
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
    if (bankedLanes && !allowSharedFuel && Object.values(items).some(ps => ps.filter(p => p.rate < BUS_MAX_PHASE - 1e-9).length > 1)) {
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
      ...(excess ? { excessSide: sides[excess.rot] } : {}),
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
    const outLay = { tiles: all, width, height, ports, phase: phase || bankedLanes || flushPhase, ...(bankedLanes ? { bankedLanes } : {}), ...(fold ? { foldedLanes: true } : {}), rows: lines.flatMap(l => (l.s.lane ?? [l.s]).map(s => ({ block: s.block, out: s.out, n: s.unit ? 1 : s.count, inputs: needs(s) }))) };
    if (fold && bankedLanes && !preferBridge && !erekir && all.some(t => t.block === PHASE)) {
      try {
        const alt = layout(order, { phase, erekir, raw, inletRows, liquids, products, tail, dedicated, inletsByRow,
          overdrive, lanes, lanePitch, credits, pack, load, busMax, attempted, compact: squeeze, flush, flushMode,
          flushPhase, fuelNear, bankedLanes, allowSharedFuel, isolatedItems, unitShelf, splitRaw, fold, foldOrder,
          bayFirst, splitBanks, compactAcross, unitTurn, preferBridge: true });
        if (alt && alt.width * alt.height <= outLay.width * outLay.height) {
          const countPh = l => l.tiles.filter(t => t.block === PHASE).length;
          // Compare after a dry-run minimizePhases on clones? Even simpler: minimizePhases mutates in place,
          // so only check raw jump>4 count on <=BUS_MAX tiles, which is what preferBridge improves!
          const longLow = l => l.tiles.filter(t => t.block === PHASE && (bridgeRate.get(t) ?? BUS_MAX_PHASE) <= BUS_MAX + 1e-9 &&
            t.config?.point && Math.abs(t.config.point[0]) + Math.abs(t.config.point[1]) > 4).length;
          if (longLow(alt) < longLow(outLay) || (longLow(alt) === longLow(outLay) && countPh(alt) < countPh(outLay))) {
            return alt;
          }
        }
      } catch {}
    }
    return outLay;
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
    // These constraints are independent of splitter position and route
    // order. Reject an impossible group before searching the others.
    for (const ps of Object.values(ports.items)) {
      const partial = ps.filter(p => !fullInlet(p, cap));
      if (ps.some(p => p.rate > cap + 1e-9) ||
          !backpressure && partial.some(p => Math.abs(p.rate - partial[0].rate) > 1e-9) ||
          !native && (partial.length > (lay.balancedEight ? 8 : 7) || sum(partial.map(p => p.rate)) > 2 * cap + 1e-9)) return;
    }
    // A failed optional tiling can otherwise search every face of every
    // distributor for each pitch, even on a nearly solid mixed bus.
    const perTryBudget = lay.cols && !native && !ports.overdrive && !lay.balancedEight ? 12000 : Infinity;
    let searchBudget = perTryBudget;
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
      const t = { x: p[0], y: p[1], size, block, rot, config, ...(curRes ? { res: curRes } : {}) };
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
    let curRes = null;
    const canSpill = (t, side) => {
      if (!t || isNode(t) || /conduit|liquid-router|^overdrive-/.test(t.block)) return false;
      if (t.block === SERPULO_BRIDGE) return !t.config?.point || t.res && curRes && t.res !== curRes;
      if (t.block === PHASE) return !t.config?.point;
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
        if (--searchBudget < 0) return;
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
          if (seen.has(state)) continue;
          seen.add(state);
          if (!ok(q)) continue;
          queue.push({ p: q, prev: visit, hop: native && n > 1 });
        }
      }
    };
    const split = (children, rate, n) => {
      if (searchBudget < 0) return;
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
        if (searchBudget < 0) return;
        const saved = additions.length, used = new Set();
        add(p, native ? 'duct-router' : n === 1 ? 'router' : 'distributor', 0, null, n);
        const entryRayClear = entry => {
          const [dx, dy] = dirs[entry.d];
          let [x, y] = entry.at;
          if (!native && Math.min(rate, BUS_MAX_PHASE) > 11) {
            let clearDist = 0;
            for (let dist = 2; dist <= 12; dist++) {
              const cx = x + dx * dist, cy = y + dy * dist;
              const fx = cx + dx, fy = cy + dy;
              if (clear([cx, cy]) && clear([fx, fy]) &&
                  !near([cx, cy], q => placedAt(q) || reserved.has(key(q))) &&
                  !near([fx, fy], q => placedAt(q)?.size > 1)) {
                clearDist = dist; break;
              }
            }
            if (!clearDist) return 0;
          }
          for (let d = 1; d <= 12; d++) {
            x += dx; y += dy;
            if (x < 0 || x >= lay.width || y < 0 || y >= lay.height) return d;
            const t = placedAt([x, y]);
            if (t && !isNode(t) || reserved.has(key([x, y])) ||
                near([x, y], q => (q[0] !== x - dx || q[1] !== y - dy) && placedAt(q)?.size > 1)) return 0;
          }
          return 12;
        };
        const orderedEntries = [...ns].sort((a, b) => {
          const ra = entryRayClear(a), rb = entryRayClear(b);
          return Number(!ra) - Number(!rb) || ra - rb;
        });
        for (const entry of orderedEntries) {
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
      curRes = null;
      return grouped;
    };
    const initial = new Set(reserved);
    const routeAll = (order, grouped = {}) => {
      curRes = null;
      for (const [res, ps] of order) {
        curRes = res;
        if (ps.some(p => p.rate > cap + 1e-9)) return;
        const full = ps.filter(p => fullInlet(p, cap)), partial = ps.filter(p => !fullInlet(p, cap));
        if (partial.length <= 1) {
          grouped[res] = ps;
          continue;
        }
        const total = Math.max(sum(partial.map(p => p.rate)), (raw[res] ?? 0) - full.length * cap);
        if (native && (partial.length > 3 || total > cap + 1e-9) ||
            !native && (partial.length > (total > cap + 1e-9 ? lay.balancedEight ? 8 : 6 : 7) || total > cap * 2 + 1e-9)) return;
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
      curRes = null;
      return grouped;
    };
    const order = Object.entries(ports.items).sort(([, a], [, b]) => b.length - a.length || b[0].rate - a[0].rate);
    let grouped = routeAll(order);
    if (!grouped) {
      rollback(0); reserved.clear();
      for (const k of initial) reserved.add(k);
      searchBudget = Math.min(perTryBudget, 6000);
      grouped = routeAll(order.reverse());
    }
    if (!grouped && native) {
      nativeHops = true;
      rollback(0); reserved.clear();
      for (const k of initial) reserved.add(k);
      searchBudget = perTryBudget;
      grouped = routeAll(order);
      if (!grouped) {
        rollback(0); reserved.clear();
        for (const k of initial) reserved.add(k);
        searchBudget = perTryBudget;
        grouped = routeAll(order.reverse());
      }
    }
    if (!grouped && !native && lay.cols && order.length <= 5) {
      longSpur = true;
      for (let shift = 0; shift < order.length && !grouped; shift++) {
        rollback(0); reserved.clear();
        for (const k of initial) reserved.add(k);
        searchBudget = Math.min(perTryBudget, order.length <= 3 ? 12000 : 4000);
        grouped = routeAll([...order.slice(shift), ...order.slice(0, shift)]);
      }
    }
    if (!grouped && lay.cols === 1 && lay.stacks === 2) {
      rollback(0); reserved.clear();
      for (const k of initial) reserved.add(k);
      searchBudget = Infinity; // the aligned bank has just one remaining splitter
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
    return { ...lay, phase: lay.phase || extraPower.length > 0, width, height, tiles: tiles.map(t => cloneTile(t, { x: t.x - x0, y: t.y - y0 })), ports: {
      ...ports, items: moveGroups(grouped), liquids: moveGroups(ports.liquids), products,
      byproducts: ports.byproducts.map(movePort), seeds: ports.seeds.map(movePort),
      powered: [...ports.powered, ...extraPower.map(xy)].map(move), node: move(node), excess: move(ports.excess),
      ...(ports.powerFeed ? { powerFeed: move(ports.powerFeed) } : {}),
      ...(ports.excesses ? { excesses: ports.excesses.map(move) } : {}),
      ...(ports.excessSides ? { excessSides: ports.excessSides } : {}),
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
        ...(ports.inputVaults?.length ? { inputVaults: [] } : {}),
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
          const tile = cloneTile(t, { x: t.x + ox, y: t.y + oy, copy: i,
            config: t.config?.links ? { links: [...t.config.links] } : t.config });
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
        if (ports.inputVaults?.length) joined.inputVaults.push(...ports.inputVaults.map(v => ({ ...v, at: at(v.at) })));
        if (ports.excess) {
          joined.excesses.push(at(ports.excess));
          if (ports.excessSide) (joined.excessSides ??= []).push(ports.excessSide);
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
        if (result) return minimizePhases(result, BUS_MAX);
      }
    }
  }

  // Encode as a .msch (Java DataOutput + zlib, "msch" header, version 1).
  // A bridge end without a link is stored as linked to nowhere, which is also how the game saves one.
  // Without that the next bridge a player builds in line and in range links it to itself
  // (ItemBridge.playerPlaced: only an end whose link is -1). The offset is diagonal, so it is never a
  // valid link, and so long that it leaves the map however the print is turned.
  const LINKED_BRIDGES = new Set(['bridge-conveyor', 'phase-conveyor', 'bridge-conduit', 'phase-conduit']), NOWHERE = [1000, 1000];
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
      const c = LINKED_BRIDGES.has(t.block) && !t.config?.point ? { point: NOWHERE } : t.config;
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
  // Shared orthogonal bridge/phase router, power attachment, full-phase I/O consolidation,
  // input-vault adapter, and WASM nn_packer bridge.
  let wasmInst = null;
  async function initWasm(source) {
    if (wasmInst) return true;
    if (typeof WebAssembly === 'undefined' || !source) return false;
    try {
      if (source instanceof WebAssembly.Instance) { wasmInst = source; return true; }
      const mod = source instanceof WebAssembly.Module ? source
        : await (typeof Response !== 'undefined' && source instanceof Response && WebAssembly.instantiateStreaming
          ? WebAssembly.instantiateStreaming(source, {}).then(r => r.instance)
          : WebAssembly.instantiate(source, {}).then(r => r.instance));
      wasmInst = mod;
      return true;
    } catch { return false; }
  }
  const routeOrthogonalBridge = (occ, reserved, start, goal, maxD, bounds, safeCell = null, maxHops = 5, forbidFirstDirs = null, forbidLastDirs = null) => {
    const key = (x, y) => `${x},${y}`;
    const [sx, sy] = start, [gx, gy] = goal;
    const isForbidF = (dx, dy) => forbidFirstDirs?.some(([fx, fy]) => fx === dx && fy === dy);
    const isForbidL = (px, py) => forbidLastDirs?.some(([fx, fy]) => fx === Math.sign(px - gx) && fy === Math.sign(py - gy));
    if ((sx === gx || sy === gy) && Math.abs(gx - sx) + Math.abs(gy - sy) >= 1 && Math.abs(gx - sx) + Math.abs(gy - sy) <= maxD &&
        !isForbidF(Math.sign(gx - sx), Math.sign(gy - sy)) && !isForbidL(sx, sy)) {
      return [start, goal];
    }
    const q = [{ x: sx, y: sy, prev: null, hops: 0 }], seen = new Set([key(sx, sy)]);
    for (let i = 0; i < q.length; i++) {
      const cur = q[i];
      if (cur.hops >= maxHops) continue;
      for (const [dx, dy] of dirs) {
        if (cur.hops === 0 && isForbidF(dx, dy)) continue;
        for (let d = maxD; d >= 1; d--) {
          const nx = cur.x + dx * d, ny = cur.y + dy * d;
          if (nx === gx && ny === gy) {
            if (isForbidL(cur.x, cur.y)) continue;
            const path = [goal];
            for (let p = cur; p; p = p.prev) path.push([p.x, p.y]);
            return path.reverse();
          }
          if (nx < bounds.x0 || nx > bounds.x1 || ny < bounds.y0 || ny > bounds.y1) continue;
          const nk = key(nx, ny);
          if (occ.has(nk) || reserved.has(nk) || seen.has(nk) || (safeCell && !safeCell(nx, ny))) continue;
          seen.add(nk); q.push({ x: nx, y: ny, prev: cur, hops: cur.hops + 1 });
        }
      }
    }
    return null;
  };
  const attachPowerTiles = (tiles, occ, extraTiles, bounds, reserved = new Set(), ports = null) => {
    const key = (x, y) => `${x},${y}`;
    const need = extraTiles.filter(t => t.block === PHASE && !tiles.some(n => /power-node/.test(n.block) &&
      n.config?.links?.some(([dx, dy]) => n.x + dx === t.x && n.y + dy === t.y)));
    if (!need.length) return true;
    for (const wp of need) {
      const allNodes = tiles.filter(n => /power-node/.test(n.block));
      let host = allNodes.find(n => {
        const maxN = n.block === 'power-node-large' ? 14 : 9, rad = n.block === 'power-node-large' ? 14.5 : 5.8;
        return (n.config?.links?.length ?? 0) < maxN && Math.hypot(wp.x - n.x, wp.y - n.y) <= rad;
      });
      if (!host) {
        let best = null;
        for (let x = bounds.x0; x <= bounds.x1; x++) for (let y = bounds.y0; y <= bounds.y1; y++) {
          const nk = key(x, y);
          if (occ.has(nk) || reserved.has(nk) || Math.hypot(wp.x - x, wp.y - y) > 5.8) continue;
          const parent = allNodes.length ? allNodes.find(n => {
            const maxN = n.block === 'power-node-large' ? 14 : 9, rad = n.block === 'power-node-large' ? 14.5 : 5.8;
            return (n.config?.links?.length ?? 0) < maxN && Math.hypot(x - n.x, y - n.y) <= rad;
          }) : null;
          if (allNodes.length && !parent) continue;
          const sc = Math.hypot(wp.x - x, wp.y - y) + (parent ? Math.hypot(parent.x - x, parent.y - y) : 0);
          if (!best || sc < best.sc) best = { x, y, parent, sc };
        }
        if (!best) return false;
        host = { block: 'power-node', x: best.x, y: best.y, size: 1, rot: 0, config: { links: [] } };
        if (best.parent) {
          best.parent.config.links.push([host.x - best.parent.x, host.y - best.parent.y]);
          host.config.links.push([best.parent.x - host.x, best.parent.y - host.y]);
        } else if (ports && !ports.node) ports.node = [host.x, host.y];
        tiles.push(host); occ.set(key(host.x, host.y), host);
      }
      host.config.links.push([wp.x - host.x, wp.y - host.y]);
    }
    return true;
  };
  const shiftLayoutAndPorts = (lay, dx, dy) => {
    if (!dx && !dy) return lay;
    const sh = ([x, y]) => [x + dx, y + dy];
    for (const t of lay.tiles) { t.x += dx; t.y += dy; }
    const p = lay.ports;
    for (const k of ['items', 'liquids']) for (const ps of Object.values(p[k] ?? {})) for (const q of ps) q.at = sh(q.at);
    for (const pr of Object.values(p.products ?? {})) {
      pr.at = sh(pr.at); if (pr.mark) pr.mark = sh(pr.mark);
      if (pr.outlets) for (const o of pr.outlets) { o.at = sh(o.at); if (o.mark) o.mark = sh(o.mark); }
    }
    for (const bp of p.byproducts ?? []) bp.at = sh(bp.at);
    for (const sd of p.seeds ?? []) sd.at = sh(sd.at);
    for (const iv of p.inputVaults ?? []) iv.at = sh(iv.at);
    if (p.excess) p.excess = sh(p.excess);
    if (p.excesses) p.excesses = p.excesses.map(sh);
    if (p.node) p.node = sh(p.node);
    if (p.powerFeed) p.powerFeed = sh(p.powerFeed);
    if (p.powered) p.powered = p.powered.map(sh);
    if (p.overdrive) {
      p.overdrive.at = p.overdrive.at.map(sh);
      p.overdrive.targets = p.overdrive.targets.map(sh);
      p.overdrive.feeds = p.overdrive.feeds.map(fs => fs.map(sh));
    }
    return lay;
  };
  const consolidateHubPorts = cand => {
    const key = (x, y) => `${x},${y}`, loS = s => Math.floor((s - 1) / 2);
    const cloneT = (t, extra = {}) => ({ ...t, ...extra });
    const itemsIn = cand.ports.items ?? {}, prodsIn = cand.ports.products ?? {};
    const binGroups = list => {
      const rem = list.map((p, i) => ({ p, i })).sort((a, b) => a.p.at[1] - b.p.at[1] || a.p.at[0] - b.p.at[0]);
      const bins = [];
      while (rem.length) {
        const cur = rem.shift(), g = [cur.p];
        let tot = cur.p.rate;
        for (;;) {
          let bestJ = -1, bestD = Infinity;
          for (let j = 0; j < rem.length; j++) if (tot + rem[j].p.rate <= BUS_MAX_PHASE + 1e-9) {
            const d = Math.hypot(rem[j].p.at[0] - cur.p.at[0], rem[j].p.at[1] - cur.p.at[1]);
            if (d < bestD) { bestD = d; bestJ = j; }
          }
          if (bestJ < 0) break;
          tot += rem[bestJ].p.rate; g.push(rem.splice(bestJ, 1)[0].p);
        }
        bins.push(g);
      }
      return bins;
    };
    const needsIn = Object.values(itemsIn).some(ps => ps.length >= 2 && binGroups(ps).some(g => g.length >= 2));
    const needsOut = Object.values(prodsIn).some(p => (p.outlets ?? [p]).length >= 2 && binGroups(p.outlets ?? [p]).some(g => g.length >= 2));
    if (!needsIn && !needsOut) return cand;

    const tiles = cand.tiles.map(t => cloneT(t, { size: t.size ?? 1, config: t.config?.links ? { links: t.config.links.map(l => [...l]) } : t.config ? { ...t.config } : null }));
    const occ = new Map(), reserved = new Set(), extraTiles = [];
    for (const t of tiles) { const off = loS(t.size); for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) occ.set(key(t.x + dx - off, t.y + dy - off), t); }
    const tileAtPos = new Map(tiles.map(t => [key(t.x, t.y), t]));
    let minX = 0, minY = 0, maxX = cand.width - 1, maxY = cand.height - 1;
    const expandB = (x, y) => { minX = Math.min(minX, x); minY = Math.min(minY, y); maxX = Math.max(maxX, x); maxY = Math.max(maxY, y); };
    const cleanRelay = (x, y) => !dirs.some(([dx, dy]) => { const b = occ.get(key(x + dx, y + dy)); return b && !/^power-node/.test(b.block); });
    const cleanGoal = (occM, x, y, tx, ty) => !dirs.some(([dx, dy]) => {
      const ax = x + dx, ay = y + dy;
      if (ax === tx && ay === ty) return false;
      const b = occM.get(key(ax, ay));
      return b && !/^power-node/.test(b.block);
    });
    const itemsOut = {}, outBuilt = {}, powered = [...(cand.ports.powered ?? [])];
    const reservePort = (at, d) => { reserved.add(key(at[0] + d[0], at[1] + d[1])); };
    for (const ps of Object.values(itemsIn)) for (const p of ps) { const fd = sides.indexOf(p.from); if (fd >= 0) reservePort(p.at, dirs[fd]); }
    for (const p of Object.values(prodsIn)) for (const o of p.outlets ?? [p]) { const sd = sides.indexOf(o.side); if (sd >= 0) reservePort(o.at, dirs[sd]); }

    const beltPick = speed => speed <= BELT_MAX ? 'conveyor' : 'titanium-conveyor';
    for (const [res, ps] of Object.entries(itemsIn)) {
      const bins = binGroups(ps);
      itemsOut[res] = [];
      for (const g of bins) {
        if (g.length <= 1 || g.length > 3) { itemsOut[res].push(...g); continue; }
        const totalR = sum(g.map(p => p.rate)), needPhIn = totalR > BUS_MAX + 1e-9;
        const bounds = { x0: minX - 4, y0: minY - 4, x1: maxX + 4, y1: maxY + 4 };
        const targets = g.map(p => {
          const fd = sides.indexOf(p.from), [dx, dy] = dirs[fd];
          return { p, orig: tileAtPos.get(key(...p.at)), bx: p.at[0] + dx, by: p.at[1] + dy };
        });
        const avgX = sum(g.map(p => p.at[0])) / g.length, avgY = sum(g.map(p => p.at[1])) / g.length;
        const gateCands = [];
        for (let gx = minX - 2; gx <= maxX + 2; gx++) for (let gy = minY - 2; gy <= maxY + 2; gy++) {
          const gk = key(gx, gy);
          if (occ.has(gk) || reserved.has(gk) || !cleanRelay(gx, gy)) continue;
          for (let inD = 0; inD < 4; inD++) {
            const [fdx, fdy] = dirs[inD], ix = gx - fdx, iy = gy - fdy, bx = ix - fdx, by = iy - fdy;
            if (occ.has(key(ix, iy)) || reserved.has(key(ix, iy)) || !cleanRelay(ix, iy)) continue;
            if (occ.has(key(bx, by)) || reserved.has(key(bx, by)) || !cleanRelay(bx, by)) continue;
            if (!(bx < minX && ix <= minX || bx > maxX && ix >= maxX || by < minY && iy <= minY || by > maxY && iy >= maxY)) continue;
            const sendPts = [];
            let sOk = true;
            for (const sd of [0, 1, 2, 3]) if (sd !== (inD + 2) % 4) {
              const sx = gx + dirs[sd][0], sy = gy + dirs[sd][1];
              if (occ.has(key(sx, sy)) || reserved.has(key(sx, sy)) || !cleanRelay(sx, sy)) { sOk = false; break; }
              sendPts.push([sx, sy]);
            }
            if (!sOk || sendPts.length < g.length) continue;
            const grow = (Math.max(maxX, gx, ix, ...sendPts.map(s => s[0])) - Math.min(minX, gx, ix, ...sendPts.map(s => s[0])) + 1) *
              (Math.max(maxY, gy, iy, ...sendPts.map(s => s[1])) - Math.min(minY, gy, iy, ...sendPts.map(s => s[1])) + 1);
            gateCands.push({ gx, gy, inD, ix, iy, bx, by, sendPts: sendPts.slice(0, g.length),
              sc: grow * 100 + Math.hypot(gx - avgX, gy - avgY) });
          }
        }
        gateCands.sort((a, b) => a.sc - b.sc);
        let wired = null;
        for (const gc of gateCands.slice(0, 24)) {
          const localOcc = new Map(occ), localRes = new Set(reserved), localTiles = [];
          const gate = { block: 'overflow-gate', x: gc.gx, y: gc.gy, rot: gc.inD, config: null, size: 1 };
          const inB = needPhIn ? PHASE : beltPick(totalR);
          const inTile = { block: inB, x: gc.ix, y: gc.iy, rot: gc.inD, config: null, size: 1 };
          localOcc.set(key(gate.x, gate.y), gate); localOcc.set(key(inTile.x, inTile.y), inTile);
          localRes.add(key(gc.bx, gc.by)); localTiles.push(gate, inTile);
          for (const [sx, sy] of gc.sendPts) localRes.add(key(sx, sy));
          let okG = true;
          for (let ti = 0; ti < targets.length; ti++) {
            const tgt = targets[ti], [sx, sy] = gc.sendPts[ti];
            localRes.delete(key(sx, sy));
            const tryTypes = tgt.p.rate <= BUS_MAX + 1e-9 ? [[SERPULO_BRIDGE, 4], [PHASE, 12]] : [[PHASE, 12]];
            let path = null, bBlock = null;
            for (const [bb, md] of tryTypes) {
              const directSame = tgt.orig?.block === bb;
              const goal = directSame ? tgt.p.at : [tgt.bx, tgt.by];
              if (!directSame && (localOcc.has(key(goal[0], goal[1])) || !cleanGoal(localOcc, goal[0], goal[1], tgt.p.at[0], tgt.p.at[1]))) continue;
              const safeIn = (x, y) => (x === goal[0] && y === goal[1]) ? (directSame || cleanGoal(localOcc, x, y, tgt.p.at[0], tgt.p.at[1])) : cleanRelay(x, y);
              const fd = sides.indexOf(tgt.p.from), dumpDir = fd >= 0 ? [[-dirs[fd][0], -dirs[fd][1]]] : null;
              const pth = routeOrthogonalBridge(localOcc, localRes, [sx, sy], goal, md, bounds, safeIn, 5, [[Math.sign(gc.gx - sx), Math.sign(gc.gy - sy)]], (!directSame || !tgt.orig?.config?.point) ? dumpDir : null);
              if (pth) { path = pth; bBlock = bb; break; }
            }
            if (!path) { okG = false; break; }
            for (let k2 = 0; k2 < path.length - 1; k2++) {
              const [px, py] = path[k2], [nx, ny] = path[k2 + 1];
              const bt = { block: bBlock, x: px, y: py, rot: 0, config: { point: [nx - px, ny - py] }, size: 1 };
              localOcc.set(key(px, py), bt); localTiles.push(bt);
            }
            const [gx2, gy2] = path.at(-1);
            if (!localOcc.has(key(gx2, gy2))) {
              const rt = { block: bBlock, x: gx2, y: gy2, rot: 0, config: null, size: 1 };
              localOcc.set(key(gx2, gy2), rt); localTiles.push(rt);
            }
          }
          if (!okG) continue;
          wired = { localTiles, inTile, inD: gc.inD, bx: gc.bx, by: gc.by };
          break;
        }
        if (!wired) { itemsOut[res].push(...g); continue; }
        for (const t of wired.localTiles) {
          tiles.push(t); occ.set(key(t.x, t.y), t); extraTiles.push(t); expandB(t.x, t.y);
          if (t.block === PHASE) powered.push([t.x, t.y]);
        }
        reserved.add(key(wired.bx, wired.by));
        itemsOut[res].push({ at: [wired.inTile.x, wired.inTile.y], rate: totalR, from: sides[(wired.inD + 2) % 4], block: wired.inTile.block });
      }
    }

    for (const [prod, p] of Object.entries(prodsIn)) {
      const outlets = p.outlets ?? [p], bins = binGroups(outlets), mergedOuts = [];
      for (const g of bins) {
        if (g.length <= 1) { mergedOuts.push(...g); continue; }
        const totalR = sum(g.map(o => o.rate)), bounds = { x0: minX - 3, y0: minY - 3, x1: maxX + 3, y1: maxY + 3 };
        let hitOut = null;
        for (let di = 0; di < g.length && !hitOut; di++) {
          const destO = g[di], sd = sides.indexOf(destO.side);
          if (sd < 0) continue;
          const dcx = destO.at[0] + dirs[sd][0], dcy = destO.at[1] + dirs[sd][1];
          const exitX = dcx + dirs[sd][0], exitY = dcy + dirs[sd][1];
          if (occ.has(key(dcx, dcy)) || !cleanGoal(occ, dcx, dcy, destO.at[0], destO.at[1]) || occ.has(key(exitX, exitY)) || !cleanRelay(exitX, exitY)) continue;
          const localOcc = new Map(occ), localRes = new Set(reserved), localTiles = [];
          const bBlock = totalR > BUS_MAX + 1e-9 ? PHASE : SERPULO_BRIDGE, maxD = bBlock === PHASE ? 12 : 4;
          const destTile = { block: bBlock, x: dcx, y: dcy, rot: sd, config: null, size: 1 };
          localOcc.set(key(dcx, dcy), destTile); localRes.add(key(exitX, exitY)); localTiles.push(destTile);
          let okO = true;
          for (let oi = 0; oi < g.length; oi++) if (oi !== di) {
            const o = g[oi], osd = sides.indexOf(o.side);
            if (osd < 0) { okO = false; break; }
            const sx = o.at[0] + dirs[osd][0], sy = o.at[1] + dirs[osd][1];
            if (localOcc.has(key(sx, sy)) || !cleanGoal(localOcc, sx, sy, o.at[0], o.at[1])) { okO = false; break; }
            const safeOut = (x, y) => (x === sx && y === sy) ? cleanGoal(localOcc, x, y, o.at[0], o.at[1])
              : (x === dcx && y === dcy) ? cleanGoal(localOcc, x, y, destO.at[0], destO.at[1])
              : cleanRelay(x, y);
            const path = routeOrthogonalBridge(localOcc, localRes, [sx, sy], [dcx, dcy], maxD, bounds, safeOut, 5, [[Math.sign(o.at[0] - sx), Math.sign(o.at[1] - sy)]], [[dirs[sd][0], dirs[sd][1]]]);
            if (!path) { okO = false; break; }
            for (let k2 = 0; k2 < path.length - 1; k2++) {
              const [px, py] = path[k2], [nx, ny] = path[k2 + 1];
              const bt = { block: bBlock, x: px, y: py, rot: 0, config: { point: [nx - px, ny - py] }, size: 1 };
              localOcc.set(key(px, py), bt); localTiles.push(bt);
            }
          }
          if (!okO) continue;
          hitOut = { localTiles, destO, dcx, dcy, exitX, exitY };
        }
        if (!hitOut) { mergedOuts.push(...g); continue; }
        for (const t of hitOut.localTiles) {
          tiles.push(t); occ.set(key(t.x, t.y), t); extraTiles.push(t); expandB(t.x, t.y);
          if (t.block === PHASE) powered.push([t.x, t.y]);
        }
        reserved.add(key(hitOut.exitX, hitOut.exitY));
        mergedOuts.push({ ...hitOut.destO, at: [hitOut.dcx, hitOut.dcy], mark: [hitOut.dcx, hitOut.dcy], rate: totalR });
      }
      outBuilt[prod] = mergedOuts.length === 1 ? mergedOuts[0] : { ...mergedOuts[0], rate: p.rate, outlets: mergedOuts };
    }

    const portsObj = { ...cand.ports, items: itemsOut, products: outBuilt, powered };
    if (!attachPowerTiles(tiles, occ, extraTiles, { x0: minX - 1, y0: minY - 1, x1: maxX + 1, y1: maxY + 1 }, reserved, portsObj)) return cand;
    for (const t of tiles) { const off = loS(t.size); expandB(t.x - off, t.y - off); expandB(t.x + t.size - 1 - off, t.y + t.size - 1 - off); }
    const fw = maxX - minX + 1, fh = maxY - minY + 1;
    if (Math.max(fw, fh) > SCHEM_MAX) return cand;
    const out = shiftLayoutAndPorts({ tiles, width: fw, height: fh, phase: tiles.some(t => t.block === PHASE), ports: portsObj }, -minX, -minY);
    // Re-check phase ray clearance on every external high-rate inlet.
    const occ2 = new Map(), res2 = new Set();
    for (const t of out.tiles) { const off = loS(t.size); for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) occ2.set(key(t.x + dx - off, t.y + dy - off), t); }
    for (const ps of Object.values(out.ports.items)) for (const p of ps) {
      const fd = sides.indexOf(p.from); if (fd < 0) continue;
      const ax = p.at[0] + dirs[fd][0], ay = p.at[1] + dirs[fd][1];
      if (occ2.has(key(ax, ay)) || res2.has(key(ax, ay))) return cand;
      res2.add(key(ax, ay));
    }
    for (const p of Object.values(out.ports.products)) for (const o of p.outlets ?? [p]) {
      const sd = sides.indexOf(o.side); if (sd < 0) continue;
      const ax = o.at[0] + dirs[sd][0], ay = o.at[1] + dirs[sd][1];
      if (occ2.has(key(ax, ay)) || res2.has(key(ax, ay))) return cand;
      res2.add(key(ax, ay));
    }
    for (const ps of Object.values(out.ports.items)) for (const p of ps) if (p.rate > BUS_MAX + 1e-9) {
      const [dx, dy] = dirs[sides.indexOf(p.from)];
      let hit = false;
      for (let d = 2; d <= 12; d++) {
        const sx = p.at[0] + dx * d, sy = p.at[1] + dy * d, fx = sx + dx, fy = sy + dy;
        if (occ2.has(key(sx, sy)) || res2.has(key(sx, sy)) || occ2.has(key(fx, fy)) || res2.has(key(fx, fy))) continue;
        if (dirs.some(([ax, ay]) => occ2.has(key(sx + ax, sy + ay)) || res2.has(key(sx + ax, sy + ay)))) continue;
        res2.add(key(sx, sy)); res2.add(key(fx, fy)); hit = true; break;
      }
      if (!hit) return cand;
    }
    return out;
  };
  const attachInputVaults = lay => {
    if (!lay?.tiles?.length || lay.ports?.planet === 'erekir' || lay.ports?.inputVaults) return lay;
    const rawEntries = Object.entries(lay.ports.items ?? {}).flatMap(([res, ps]) =>
      ps.map(p => ({ res, p, needU: Math.max(1, Math.ceil(p.rate / BUS_MAX - 1e-9)) })));
    if (!rawEntries.length) return lay;
    const key = (x, y) => `${x},${y}`, loS = s => Math.floor((s - 1) / 2);
    const tiles = lay.tiles.map(t => ({ ...t, size: t.size ?? 1, config: t.config?.links ? { links: t.config.links.map(l => [...l]) } : t.config ? { ...t.config } : null }));
    const occ = new Map(), reserved = new Set(), tileAtPos = new Map(tiles.map(t => [key(t.x, t.y), t]));
    for (const t of tiles) { const off = loS(t.size); for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) occ.set(key(t.x + dx - off, t.y + dy - off), t); }
    for (const ps of Object.values(lay.ports.liquids ?? {})) for (const p of ps) { const d = sides.indexOf(p.from); if (d >= 0) reserved.add(key(p.at[0] + dirs[d][0], p.at[1] + dirs[d][1])); }
    for (const pr of Object.values(lay.ports.products ?? {})) for (const o of pr.outlets ?? [pr]) { const d = sides.indexOf(o.side); if (d >= 0) reserved.add(key(o.at[0] + dirs[d][0], o.at[1] + dirs[d][1])); }
    for (const bp of lay.ports.byproducts ?? []) { const d = sides.indexOf(bp.side); if (d >= 0) reserved.add(key(bp.at[0] + dirs[d][0], bp.at[1] + dirs[d][1])); }
    if (lay.ports.excess && lay.ports.excessSide) { const d = sides.indexOf(lay.ports.excessSide); if (d >= 0) reserved.add(key(lay.ports.excess[0] + dirs[d][0], lay.ports.excess[1] + dirs[d][1])); }
    // Assign feeds to 3x3 Vault faces cleanly: each face holds 1 multi-unloader group (2..3) OR 2 spaced 1-unloader groups at -1 and +1.
    const sorted = [...rawEntries].sort((a, b) => b.needU - a.needU);
    const vaults = [];
    const newVault = () => ({ faces: [[], [], [], []], items: {} }); // 0:E, 1:N, 2:W, 3:S
    for (const e of sorted) {
      let placed = false;
      for (const v of vaults) {
        if (e.needU >= 2) {
          const fi = v.faces.findIndex(f => !f.length);
          if (fi >= 0) { v.faces[fi].push({ ...e, slots: e.needU === 3 ? [-1, 0, 1] : [-1, 0], mid: 0 }); placed = true; break; }
        } else {
          const fi = v.faces.findIndex(f => f.length === 1 && f[0].needU === 1);
          if (fi >= 0) { v.faces[fi].push({ ...e, slots: [1], mid: 1 }); placed = true; break; }
          const fi0 = v.faces.findIndex(f => !f.length);
          if (fi0 >= 0) { v.faces[fi0].push({ ...e, slots: [-1], mid: -1 }); placed = true; break; }
        }
      }
      if (!placed) {
        const v = newVault();
        v.faces[0].push({ ...e, slots: e.needU === 3 ? [-1, 0, 1] : e.needU === 2 ? [-1, 0] : [-1], mid: e.needU >= 2 ? 0 : -1 });
        vaults.push(v);
      }
      e && (vaults.at(-1).items[e.res] = (vaults.at(-1).items[e.res] ?? 0) + e.p.rate);
    }
    // Note: fix item attribution per vault directly from faces
    for (const v of vaults) {
      v.items = {};
      for (const f of v.faces) for (const e of f) v.items[e.res] = (v.items[e.res] ?? 0) + e.p.rate;
    }

    const avgY = Math.round(sum(rawEntries.map(e => e.p.at[1])) / rawEntries.length);
    const avgX = Math.round(sum(rawEntries.map(e => e.p.at[0])) / rawEntries.length);
    const candidates = [
      Array.from({ length: vaults.length }, (_, vi) => [-5, Math.max(3, Math.min(lay.height - 4, avgY)) + vi * 8]),
      Array.from({ length: vaults.length }, (_, vi) => [Math.max(3, Math.min(lay.width - 4, avgX)) + vi * 8, -5]),
      Array.from({ length: vaults.length }, (_, vi) => [lay.width + 4, Math.max(3, Math.min(lay.height - 4, avgY)) + vi * 8]),
      Array.from({ length: vaults.length }, (_, vi) => [Math.max(3, Math.min(lay.width - 4, avgX)) + vi * 8, lay.height + 4])
    ];
    for (const anchors of candidates) {
      const lTiles = tiles.map(t => ({ ...t, config: t.config?.links ? { links: t.config.links.map(l => [...l]) } : t.config ? { ...t.config } : null }));
      const lOcc = new Map(lTiles.flatMap(t => { const o = loS(t.size), r = []; for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) r.push([key(t.x + dx - o, t.y + dy - o), t]); return r; }));
      const lRes = new Set(reserved), extra = [], vaultsMeta = [], powered = [...(lay.ports.powered ?? [])];
      const lMap = new Map(lTiles.map(t => [key(t.x, t.y), t]));
      let minX = 0, minY = 0, maxX = lay.width - 1, maxY = lay.height - 1;
      const expand = (x, y) => { minX = Math.min(minX, x); minY = Math.min(minY, y); maxX = Math.max(maxX, x); maxY = Math.max(maxY, y); };
      const clean = (x, y) => !dirs.some(([dx, dy]) => { const b = lOcc.get(key(x + dx, y + dy)); return b && !/^power-node/.test(b.block); });
      let okAll = true;
      for (let vi = 0; vi < vaults.length && okAll; vi++) {
        const [vx, vy] = anchors[vi], v = vaults[vi];
        const vt = { block: 'vault', x: vx, y: vy, rot: 0, size: 3, config: null };
        for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 1; dy++) {
          if (lOcc.has(key(vx + dx, vy + dy)) || lRes.has(key(vx + dx, vy + dy))) okAll = false;
          lOcc.set(key(vx + dx, vy + dy), vt);
        }
        lTiles.push(vt); expand(vx - 1, vy - 1); expand(vx + 1, vy + 1);
        vaultsMeta.push({ at: [vx, vy], items: v.items });
        const bounds = { x0: Math.min(minX, vx - 4) - 2, y0: Math.min(minY, vy - 4) - 2, x1: Math.max(maxX, vx + 4) + 2, y1: Math.max(maxY, vy + 4) + 2 };
        for (let fi = 0; fi < 4 && okAll; fi++) {
          const [nx, ny] = dirs[fi], [tx, ty] = [-ny, nx];
          for (const g of v.faces[fi]) {
            const sx = vx + nx * 3 + tx * g.mid, sy = vy + ny * 3 + ty * g.mid;
            for (const sOff of g.slots) {
              const ux = vx + nx * 2 + tx * sOff, uy = vy + ny * 2 + ty * sOff;
              const bx = vx + nx * 3 + tx * sOff, by = vy + ny * 3 + ty * sOff;
              if (lOcc.has(key(ux, uy)) || lRes.has(key(ux, uy)) || lOcc.has(key(bx, by)) || lRes.has(key(bx, by))) { okAll = false; break; }
              const un = { block: 'unloader', x: ux, y: uy, rot: fi, size: 1, config: { item: g.res } };
              lOcc.set(key(ux, uy), un); lTiles.push(un); expand(ux, uy);
              if (sOff !== g.mid) {
                const convDir = dirs.findIndex(([dx, dy]) => dx === Math.sign(g.mid - sOff) * tx && dy === Math.sign(g.mid - sOff) * ty);
                const cv = { block: 'titanium-conveyor', x: bx, y: by, rot: convDir, size: 1, config: null };
                lOcc.set(key(bx, by), cv); lTiles.push(cv); expand(bx, by);
              }
            }
            if (!okAll) break;
            const fd = sides.indexOf(g.p.from), origT = lMap.get(key(...g.p.at));
            const backX = g.p.at[0] + dirs[fd][0], backY = g.p.at[1] + dirs[fd][1];
            const tryBlocks = g.p.rate <= BUS_MAX + 1e-9 ? [[SERPULO_BRIDGE, 4], [PHASE, 12]] : [[PHASE, 12]];
            let path = null, bBlock = null;
            for (const [bb, md] of tryBlocks) {
              const directSame = origT?.block === bb;
              const goal = directSame ? g.p.at : [backX, backY];
              const goalClean = (x, y) => !dirs.some(([dx, dy]) => {
                const ax = x + dx, ay = y + dy;
                if (ax === g.p.at[0] && ay === g.p.at[1]) return false;
                const b = lOcc.get(key(ax, ay));
                return b && !/^power-node/.test(b.block);
              });
              if (!directSame && (lOcc.has(key(goal[0], goal[1])) || !goalClean(goal[0], goal[1]))) continue;
              const forbid = [[-nx, -ny]];
              for (const sOff of g.slots) if (sOff !== g.mid) forbid.push([Math.sign(sOff - g.mid) * tx, Math.sign(sOff - g.mid) * ty]);
              const safeMid = (x, y) => (x === goal[0] && y === goal[1]) ? (directSame || goalClean(x, y)) : (!lRes.has(key(x, y)) && clean(x, y));
              const dumpForbid = (!directSame || !origT?.config?.point) ? [[-dirs[fd][0], -dirs[fd][1]]] : null;
              const pth = routeOrthogonalBridge(lOcc, lRes, [sx, sy], goal, md, bounds, safeMid, 6, forbid, dumpForbid);
              if (pth) { path = pth; bBlock = bb; break; }
            }
            if (!path) { okAll = false; break; }
            for (let k2 = 0; k2 < path.length - 1; k2++) {
              const [px, py] = path[k2], [nx2, ny2] = path[k2 + 1];
              const bt = { block: bBlock, x: px, y: py, rot: 0, config: { point: [nx2 - px, ny2 - py] }, size: 1 };
              lOcc.set(key(px, py), bt); lTiles.push(bt); extra.push(bt); expand(px, py);
              if (bBlock === PHASE) powered.push([px, py]);
            }
            const [gx2, gy2] = path.at(-1);
            if (!lOcc.has(key(gx2, gy2))) {
              const rt = { block: bBlock, x: gx2, y: gy2, rot: 0, config: null, size: 1 };
              lOcc.set(key(gx2, gy2), rt); lTiles.push(rt); extra.push(rt); expand(gx2, gy2);
              if (bBlock === PHASE) powered.push([gx2, gy2]);
            }
          }
        }
      }
      if (!okAll) continue;
      const portsObj = { ...lay.ports, items: {}, inputVaults: vaultsMeta, powered };
      if (!attachPowerTiles(lTiles, lOcc, extra, { x0: minX - 1, y0: minY - 1, x1: maxX + 1, y1: maxY + 1 }, lRes, portsObj)) continue;
      for (const t of lTiles) { const off = loS(t.size); expand(t.x - off, t.y - off); expand(t.x + t.size - 1 - off, t.y + t.size - 1 - off); }
      const fw = maxX - minX + 1, fh = maxY - minY + 1;
      if (Math.max(fw, fh) > SCHEM_MAX) continue;
      return shiftLayoutAndPorts({ tiles: lTiles, width: fw, height: fh, phase: lTiles.some(t => t.block === PHASE), ports: portsObj }, -minX, -minY);
    }
    return null;
  };
  const runNnPacker = (fed, noExcess = false, seed = 0) => {
    const e = wasmInst?.exports;
    if (!e?.alloc || !e?.pack_factory_wasm || !e?.last_out_ptr || !e?.last_out_len) return null;
    try {
      const stages = (fed.stages ?? []).map(s => ({
        block: s.block, size: s.size, count: s.count, run: s.run ?? s.count,
        inputs: s.inputs ?? {}, itemOutputs: s.itemOutputs ?? {},
        liquidInputs: s.liquidInputs ?? {}, liquidOutputs: s.liquidOutputs ?? {}, power: s.power !== false
      }));
      const payload = JSON.stringify({ stages, raw: fed.raw ?? {}, products: fed.products ?? {}, noExcess: !!noExcess });
      const enc = new TextEncoder().encode(payload);
      const inPtr = e.alloc(enc.length);
      if (!inPtr) return null;
      new Uint8Array(e.memory.buffer, inPtr, enc.length).set(enc);
      const ok = e.pack_factory_wasm(inPtr, enc.length, seed >>> 0, Math.floor(seed / 4294967296) >>> 0);
      e.dealloc(inPtr, enc.length);
      if (!ok) return null;
      const outPtr = e.last_out_ptr(), outLen = e.last_out_len();
      const jsonStr = new TextDecoder().decode(new Uint8Array(e.memory.buffer, outPtr, outLen));
      const res = JSON.parse(jsonStr);
      if (!res?.tiles?.length || Math.max(res.width, res.height) > SCHEM_MAX) return null;
      return consolidateHubPorts(res);
    } catch { return null; }
  };

  // Downgrade connected phase-conveyor components carrying <= maxPortRate whose hops stay
  // within range 4 (or range 5..8 splittable across an isolated midpoint cell) to bridge-conveyor.
  function minimizePhases(lay, maxPortRate = BUS_MAX) {
    if (!lay?.tiles?.length || lay.ports?.planet === 'erekir') return lay;
    const { width, height, ports } = lay;
    const key = (x, y) => `${x},${y}`;
    const origin = new Map(), occ = new Map(), reserved = new Set();
    for (const t of lay.tiles) {
      origin.set(key(t.x, t.y), t);
      const sz = t.size ?? 1, off = Math.floor((sz - 1) / 2);
      for (let dx = 0; dx < sz; dx++) for (let dy = 0; dy < sz; dy++) occ.set(key(t.x + dx - off, t.y + dy - off), t);
    }
    const step = ([x, y], d, k = 1) => [x + dirs[d][0] * k, y + dirs[d][1] * k];
    const inBounds = ([x, y]) => x >= 0 && x < width && y >= 0 && y < height;
    const itemPorts = new Map(), outPorts = new Map();
    for (const ps of Object.values(ports.items ?? {})) {
      for (const p of ps) {
        const t = origin.get(key(...p.at));
        if (t) append(itemPorts, t, p);
        const fd = sides.indexOf(p.from);
        if (fd >= 0) reserved.add(key(...step(p.at, fd)));
      }
    }
    for (const ps of Object.values(ports.liquids ?? {})) {
      for (const p of ps) {
        const fd = sides.indexOf(p.from);
        if (fd >= 0) reserved.add(key(...step(p.at, fd)));
      }
    }
    const registerOut = (p, rate) => {
      const t = origin.get(key(...p.at));
      if (t) append(outPorts, t, { ...p, rate });
      if (p.kind === 'unit') {
        const d = sides.indexOf(p.side), sz = occ.get(key(...p.at))?.size ?? 1;
        for (let i = 1; i <= 4; i++) for (let w = -Math.min(3, Math.floor((sz - 1) / 2)); w <= Math.min(3, Math.floor(sz / 2)); w++) {
          reserved.add(key(...step(step(p.mark ?? p.at, d, i), (d + 1) % 4, w)));
        }
      } else {
        const sd = sides.indexOf(p.side);
        if (sd >= 0) reserved.add(key(...step(p.at, sd)));
      }
    };
    for (const p of Object.values(ports.products ?? {})) {
      for (const o of p.outlets ?? [p]) registerOut(o, o.rate ?? p.rate);
    }
    for (const p of ports.byproducts ?? []) registerOut(p, p.rate ?? BUS_MAX);
    const exList = ports.excesses ?? (ports.excess ? [ports.excess] : []);
    exList.forEach((at, i) => {
      const t = origin.get(key(...at));
      if (t) append(outPorts, t, { at, side: ports.excessSides?.[i] ?? ports.excessSide ?? sides[t.rot], rate: BUS_MAX_PHASE, isExcess: true });
      const sd = sides.indexOf(ports.excessSides?.[i] ?? ports.excessSide ?? sides[t?.rot ?? 0]);
      if (sd >= 0) reserved.add(key(...step(at, sd)));
    });
    if (ports.powerFeed) reserved.add(key(...ports.powerFeed));

    const adj = new Map();
    const phases = lay.tiles.filter(t => t.block === PHASE);
    if (!phases.length) return lay;
    for (const t of phases) {
      if (!adj.has(t)) adj.set(t, []);
      if (t.config?.point) {
        const v = origin.get(key(t.x + t.config.point[0], t.y + t.config.point[1]));
        if (v?.block === PHASE) {
          adj.get(t).push(v);
          if (!adj.has(v)) adj.set(v, []);
          adj.get(v).push(t);
        }
      }
    }
    const seen = new Set(), downgraded = new Set(), addedRelays = [];
    const PASSIVE_RELAY_NEIGHBORS = new Set([
      'power-node', 'power-node-large', 'battery', 'battery-large', 'solar-panel', 'solar-panel-large',
      'overdrive-projector', 'overdrive-dome', 'mend-projector', 'mender',
      'conduit', 'pulse-conduit', 'plated-conduit', 'liquid-router', 'liquid-junction',
      'liquid-container', 'liquid-tank', 'bridge-conduit', 'phase-conduit',
      'water-extractor', 'oil-extractor', 'mechanical-pump', 'rotary-pump', 'impulse-pump',
      'spore-press', 'cryofluid-mixer',
      'combustion-generator', 'thermal-generator', 'steam-generator', 'differential-generator',
      'rtg-generator', 'thorium-reactor', 'impact-reactor',
      'ground-factory', 'air-factory', 'naval-factory',
      'additive-reconstructor', 'multiplicative-reconstructor', 'exponential-reconstructor', 'tetrative-reconstructor',
      'payload-conveyor', 'payload-router', 'container', 'vault'
    ]);
    const BELT_BLOCKS = new Set(['conveyor', 'titanium-conveyor', 'armored-conveyor', 'plastanium-conveyor']);
    const reachNode = (nx, ny, b, range) => {
      const sz = b.size ?? 1, o = (sz - 1) / 2 - Math.floor((sz - 1) / 2), h = sz / 2;
      const dx = Math.max(0, Math.abs(nx - (b.x + o)) - h), dy = Math.max(0, Math.abs(ny - (b.y + o)) - h);
      return dx * dx + dy * dy <= range * range;
    };
    const neighborsSafe = ([x, y], u, v) => !dirs.some(([dx, dy]) => {
      const n = occ.get(key(x + dx, y + dy));
      if (!n || n === u || n === v) return false;
      if (PASSIVE_RELAY_NEIGHBORS.has(n.block)) return false;
      if ((n.block === SERPULO_BRIDGE || n.block === PHASE) && n.config?.point) return false;
      if (BELT_BLOCKS.has(n.block)) {
        const [bdx, bdy] = dirs[n.rot ?? 0];
        if (n.x + bdx !== x || n.y + bdy !== y) return false;
      }
      return true;
    });
    const safeCell = ([x, y], u, v, localOcc) => {
      const k = key(x, y);
      if (!inBounds([x, y]) || occ.has(k) || localOcc?.has(k) || reserved.has(k)) return false;
      return neighborsSafe([x, y], u, v);
    };
    const findPowerMove = (pn, compSet, localOcc, extraBlocked) => {
      const outTargets = [];
      for (const [ldx, ldy] of pn.config?.links ?? []) {
        const tgt = origin.get(key(pn.x + ldx, pn.y + ldy));
        if (tgt && !compSet.has(tgt)) outTargets.push(tgt);
      }
      const inNodes = [];
      for (const other of lay.tiles) {
        if (other === pn || (other.block !== 'power-node' && other.block !== 'power-node-large') || !other.config?.links) continue;
        if (other.config.links.some(([ldx, ldy]) => other.x + ldx === pn.x && other.y + ldy === pn.y)) inNodes.push(other);
      }
      let best = null, bestD = Infinity;
      for (let ry = Math.max(0, pn.y - RANGE); ry <= Math.min(height - 1, pn.y + RANGE); ry++) {
        for (let rx = Math.max(0, pn.x - RANGE); rx <= Math.min(width - 1, pn.x + RANGE); rx++) {
          const rk = key(rx, ry);
          if (occ.has(rk) || localOcc.has(rk) || reserved.has(rk) || extraBlocked?.has(rk)) continue;
          const d = Math.abs(rx - pn.x) + Math.abs(ry - pn.y);
          if (d >= bestD) continue;
          if (!outTargets.every(b => reachNode(rx, ry, b, RANGE))) continue;
          if (!inNodes.every(o => reachNode(o.x, o.y, { x: rx, y: ry, size: 1 }, o.block === 'power-node-large' ? 14.5 : RANGE))) continue;
          best = [rx, ry]; bestD = d;
        }
      }
      return best;
    };
    for (const seed of phases) {
      if (seen.has(seed)) continue;
      const comp = [seed]; seen.add(seed);
      for (let i = 0; i < comp.length; i++) {
        for (const nb of adj.get(comp[i]) ?? []) if (!seen.has(nb)) { seen.add(nb); comp.push(nb); }
      }
      let ok = true;
      const compSet = new Set(comp);
      const splits = [], localOcc = new Set(), nodeMoves = [];
      const movedNodes = new Set();
      for (const t of comp) {
        const r = bridgeRate.get(t);
        if (r != null) { if (r > BUS_MAX + 1e-9) { ok = false; break; } }
        else {
          const ip = itemPorts.get(t), op = outPorts.get(t);
          if (!ip && !op) { ok = false; break; }
          if (ip?.some(p => p.rate > BUS_MAX + 1e-9) || op?.some(p => p.rate > BUS_MAX + 1e-9)) { ok = false; break; }
        }
        for (const p of itemPorts.get(t) ?? []) {
          if (p.rate > maxPortRate + 1e-9) { ok = false; break; }
          const fd = sides.indexOf(p.from);
          const back1 = fd >= 0 ? step(p.at, fd) : null;
          if (!back1 || inBounds(back1)) { ok = false; break; }
        }
        if (!ok) break;
        for (const p of outPorts.get(t) ?? []) {
          if (p.isExcess && bridgeRate.get(t) == null) { ok = false; break; }
          if (!p.isExcess && p.rate > BUS_MAX + 1e-9) { ok = false; break; }
          const sd = sides.indexOf(p.side);
          const fwd1 = sd >= 0 ? step(p.at, sd) : null;
          if (!fwd1 || inBounds(fwd1)) { ok = false; break; }
        }
        if (!ok) break;
        if (t.config?.point) {
          const [dx, dy] = t.config.point, dist = Math.abs(dx) + Math.abs(dy);
          const v = origin.get(key(t.x + dx, t.y + dy));
          if (!v || v.block !== PHASE) { ok = false; break; }
          if (dist > 12) { ok = false; break; }
          if (dist > 4) {
            const sx = Math.sign(dx), sy = Math.sign(dy);
            let mids = null;
            if (dist <= 8) {
              for (let d = Math.max(1, dist - 4); d <= Math.min(4, dist - 1); d++) {
                const cand = [t.x + sx * d, t.y + sy * d];
                if (safeCell(cand, t, v, localOcc)) { mids = [cand]; break; }
              }
            }
            if (!mids) {
              outer: for (let d1 = Math.min(4, dist - 2); d1 >= 1; d1--) {
                const c1 = [t.x + sx * d1, t.y + sy * d1];
                if (!safeCell(c1, t, v, localOcc)) continue;
                for (let d2 = Math.max(d1 + 1, dist - 4); d2 <= Math.min(d1 + 4, dist - 1); d2++) {
                  const c2 = [t.x + sx * d2, t.y + sy * d2];
                  if (safeCell(c2, t, v, localOcc)) { mids = [c1, c2]; break outer; }
                }
              }
            }
            if (!mids) {
              // Bounded BFS (up to 4 relays, range 1..4) around obstacles.
              // Preserve arrival direction when v is an unconfigured terminal so its 3-side dump is unchanged.
              const keepDir = !v.config?.point;
              const q = [{ x: t.x, y: t.y, depth: 0, prev: null }];
              const vis = new Set([key(t.x, t.y)]);
              bfs: for (let qi = 0; qi < q.length; qi++) {
                const cur = q[qi];
                for (const [ddx, ddy] of dirs) {
                  for (let stepN = 4; stepN >= 1; stepN--) {
                    const nx = cur.x + ddx * stepN, ny = cur.y + ddy * stepN;
                    if (nx === v.x && ny === v.y) {
                      if (keepDir && (ddx !== sx || ddy !== sy)) continue;
                      const path = [];
                      for (let p = cur; p.prev; p = p.prev) path.push([p.x, p.y]);
                      mids = path.reverse();
                      break bfs;
                    }
                    if (cur.depth >= 6) continue;
                    const nk = key(nx, ny);
                    if (vis.has(nk) || !safeCell([nx, ny], t, v, localOcc)) continue;
                    vis.add(nk);
                    q.push({ x: nx, y: ny, depth: cur.depth + 1, prev: cur });
                  }
                }
              }
            }
            if (!mids) {
              // Last resort: check if a straight-line 1-relay or 2-relay split only needs a 1x1 power-node relocated.
              const tryCellWithMove = (cand, extraBlocked) => {
                if (safeCell(cand, t, v, localOcc)) return { ok: true, move: null };
                const ck = key(cand[0], cand[1]);
                if (!inBounds(cand) || localOcc.has(ck) || reserved.has(ck) || !neighborsSafe(cand, t, v)) return { ok: false };
                const o = occ.get(ck);
                if (!o || o.block !== 'power-node' || movedNodes.has(o)) return { ok: false };
                const dest = findPowerMove(o, compSet, localOcc, extraBlocked);
                return dest ? { ok: true, move: { pn: o, to: dest } } : { ok: false };
              };
              if (dist <= 8) {
                for (let d = Math.max(1, dist - 4); d <= Math.min(4, dist - 1); d++) {
                  const cand = [t.x + sx * d, t.y + sy * d];
                  const r = tryCellWithMove(cand, new Set([key(cand[0], cand[1])]));
                  if (r.ok) {
                    mids = [cand];
                    if (r.move) { nodeMoves.push(r.move); movedNodes.add(r.move.pn); localOcc.add(key(...r.move.to)); }
                    break;
                  }
                }
              }
              if (!mids) {
                outer2: for (let d1 = Math.min(4, dist - 2); d1 >= 1; d1--) {
                  const c1 = [t.x + sx * d1, t.y + sy * d1];
                  const r1 = tryCellWithMove(c1, new Set([key(c1[0], c1[1])]));
                  if (!r1.ok) continue;
                  const blk = new Set([key(c1[0], c1[1]), ...(r1.move ? [key(...r1.move.to)] : [])]);
                  if (r1.move) movedNodes.add(r1.move.pn);
                  for (let d2 = Math.max(d1 + 1, dist - 4); d2 <= Math.min(d1 + 4, dist - 1); d2++) {
                    const c2 = [t.x + sx * d2, t.y + sy * d2];
                    blk.add(key(c2[0], c2[1]));
                    const r2 = tryCellWithMove(c2, blk);
                    if (r2.ok) {
                      mids = [c1, c2];
                      if (r1.move) { nodeMoves.push(r1.move); localOcc.add(key(...r1.move.to)); }
                      if (r2.move) { nodeMoves.push(r2.move); movedNodes.add(r2.move.pn); localOcc.add(key(...r2.move.to)); }
                      break outer2;
                    }
                    blk.delete(key(c2[0], c2[1]));
                  }
                  if (r1.move) movedNodes.delete(r1.move.pn);
                }
              }
            }
            if (!mids) { ok = false; break; }
            for (const m of mids) localOcc.add(key(m[0], m[1]));
            splits.push({ u: t, v, mids, dx, dy });
          }
        }
      }
      if (!ok) continue;
      for (const { pn, to: [rx, ry] } of nodeMoves) {
        const oldX = pn.x, oldY = pn.y, oldK = key(oldX, oldY), newK = key(rx, ry);
        occ.delete(oldK); origin.delete(oldK);
        if (pn.config?.links) pn.config.links = pn.config.links.map(([ldx, ldy]) => [oldX + ldx - rx, oldY + ldy - ry]);
        for (const other of lay.tiles) {
          if (other === pn || (other.block !== 'power-node' && other.block !== 'power-node-large') || !other.config?.links) continue;
          other.config.links = other.config.links.map(([ldx, ldy]) =>
            other.x + ldx === oldX && other.y + ldy === oldY ? [rx - other.x, ry - other.y] : [ldx, ldy]);
        }
        pn.x = rx; pn.y = ry;
        occ.set(newK, pn); origin.set(newK, pn);
        if (ports.node && ports.node[0] === oldX && ports.node[1] === oldY) ports.node = [rx, ry];
      }
      for (const s of splits) {
        const pts = [...s.mids, [s.v.x, s.v.y]];
        s.u.config = { point: [pts[0][0] - s.u.x, pts[0][1] - s.u.y] };
        for (let i = 0; i < s.mids.length; i++) {
          const [mx, my] = s.mids[i], [nx, ny] = pts[i + 1];
          const rot = dirs.findIndex(([ddx, ddy]) => ddx === Math.sign(nx - mx) && ddy === Math.sign(ny - my));
          const relay = tagRate({ block: SERPULO_BRIDGE, x: mx, y: my, rot, config: { point: [nx - mx, ny - my] }, size: 1 }, bridgeRate.get(s.u));
          occ.set(key(mx, my), relay);
          addedRelays.push(relay);
        }
      }
      for (const t of comp) {
        t.block = SERPULO_BRIDGE;
        downgraded.add(key(t.x, t.y));
        for (const p of itemPorts.get(t) ?? []) p.block = SERPULO_BRIDGE;
      }
    }
    // Pass 2: Convert head-of-chain <= BUS_MAX phase-conveyors with a distance-1 link into belts.
    // Pass 3: Remove strictly redundant collinear pass-through phase-conveyors (u -> m -> v, dist <= 12).
    const removedTiles = new Set();
    let changedPass = true;
    while (changedPass) {
      changedPass = false;
      const inDeg = new Map(), inSrc = new Map();
      for (const t of lay.tiles) {
        if (t.block !== PHASE || removedTiles.has(t) || !t.config?.point) continue;
        const v = origin.get(key(t.x + t.config.point[0], t.y + t.config.point[1]));
        if (v && v.block === PHASE && !removedTiles.has(v)) {
          inDeg.set(v, (inDeg.get(v) ?? 0) + 1);
          inSrc.set(v, t);
        }
      }
      // Pass 2: head-of-chain dist-1 <= BUS_MAX -> beltFor(r)
      for (const t of lay.tiles) {
        if (t.block !== PHASE || removedTiles.has(t) || !t.config?.point) continue;
        if ((inDeg.get(t) ?? 0) > 0) continue;
        const r = bridgeRate.get(t);
        if (r == null || r > BUS_MAX + 1e-9) continue;
        const [dx, dy] = t.config.point;
        if (Math.abs(dx) + Math.abs(dy) !== 1) continue;
        const v = origin.get(key(t.x + dx, t.y + dy));
        if (!v || removedTiles.has(v)) continue;
        if (!((v.block === PHASE && v.config?.point) || BELT_BLOCKS.has(v.block))) continue;
        if (outPorts.has(t)) continue;
        const ips = itemPorts.get(t) ?? [];
        if (ips.length && maxPortRate < BUS_MAX - 1e-9) continue;
        if (ips.some(p => {
          if (p.rate > maxPortRate + 1e-9) return true;
          const fd = sides.indexOf(p.from), back1 = fd >= 0 ? step(p.at, fd) : null;
          return !back1 || inBounds(back1);
        })) continue;
        const rot = dirs.findIndex(([ddx, ddy]) => ddx === dx && ddy === dy);
        if (rot < 0) continue;
        // Make sure no neighbor on the front side or unwanted side breaks; belts only output forward into v.
        t.block = beltFor(r);
        t.rot = rot;
        t.config = null;
        downgraded.add(key(t.x, t.y));
        for (const p of ips) p.block = t.block;
        changedPass = true;
      }
      // Pass 3: collinear redundant pass-through phase-conveyor u -> m -> v (dist <= 12)
      for (const m of lay.tiles) {
        if (m.block !== PHASE || removedTiles.has(m) || !m.config?.point) continue;
        if (inDeg.get(m) !== 1) continue;
        if (itemPorts.has(m) || outPorts.has(m)) continue;
        if (ports.seeds?.some(sd => sd.at?.[0] === m.x && sd.at?.[1] === m.y)) continue;
        if (ports.overdrive?.feeds?.some(fs => fs.some(f => f[0] === m.x && f[1] === m.y))) continue;
        const u = inSrc.get(m);
        if (!u || removedTiles.has(u) || u.block !== PHASE) continue;
        const v = origin.get(key(m.x + m.config.point[0], m.y + m.config.point[1]));
        if (!v || removedTiles.has(v) || v.block !== PHASE || v === u) continue;
        const dx1 = m.x - u.x, dy1 = m.y - u.y;
        const dx2 = v.x - m.x, dy2 = v.y - m.y;
        if (Math.sign(dx1) !== Math.sign(dx2) || Math.sign(dy1) !== Math.sign(dy2)) continue;
        const totalDist = Math.abs(v.x - u.x) + Math.abs(v.y - u.y);
        if (totalDist > 12) continue;
        if (!neighborsSafe([m.x, m.y], u, v)) continue;
        u.config = { point: [v.x - u.x, v.y - u.y] };
        removedTiles.add(m);
        occ.delete(key(m.x, m.y));
        origin.delete(key(m.x, m.y));
        downgraded.add(key(m.x, m.y));
        changedPass = true;
        break;
      }
    }
    if (removedTiles.size) lay.tiles = lay.tiles.filter(t => !removedTiles.has(t));
    if (!downgraded.size) return lay;
    if (addedRelays.length) lay.tiles.push(...addedRelays);
    for (const t of lay.tiles) {
      if ((t.block === 'power-node' || t.block === 'power-node-large') && t.config?.links) {
        t.config.links = t.config.links.filter(([dx, dy]) => !downgraded.has(key(t.x + dx, t.y + dy)));
      }
    }
    if (ports.powered) ports.powered = ports.powered.filter(([x, y]) => !downgraded.has(key(x, y)));
    lay.phase = lay.tiles.some(t => t.block === PHASE);
    return lay;
  }

  const NN_FLOORPLAN = {
    w1: [-0.178,-0.777,0.085,0.496,0.317,-0.1,-0.218,-0.098,-0.068,0.206,-0.31,-0.089,0.548,-0.219,0.178,0.155,-0.174,0.263,-0.396,0.741,0.604,0.576,-0.313,0.244,0.062,-0.047,0.521,-0.501,-0.388,0.09,-0.207,-0.458,-0.147,0.173,0.071,0.288,-0.126,0.675,-0.079,-0.406,0.433,0.431,-0.177,0.463,0.344,-0.167,0.49,0.656,0,0.15,-0.269,0.151,-0.005,0.594,-0.033,0.06,-0.139,0.293,-0.156,0.385,0.25,0.167,0.241,-0.021,0.155,-0.247,0.108,0.062,0.139,-0.028,-0.199,-0.371,0.242,0.394,0.051,-0.063,-0.418,0.264,0.542,-0.046,0.337,0.001,-0.034,0.272,-0.317,0.38,0.033,0.142,0.128,-0.303,-0.05,-0.255,-0.451,-0.155,0.534,-0.275,-0.331,0.1,0.135,0.101,-0.304,-0.397,0.705,0.25,0.509,0.558,-0.32,0.04,0.355,-0.029,-0.304,0.466,0.165,0.025,0.089,0.492,0.421,-0.517,0.03,0.051,-0.426,-0.557,0.228,0.516,0.599,0.011,-0.457,0.355,0.482,-0.528,0.134,0.315,-0.303,-0.078,0.652,0.297,0.455,0.183,-0.027,-0.064,0.207,-0.008,0.168,0.089,-0.511,0.178,0.316,0.16,0.083,-0.268,-0.556,0.39,-0.022,0.038,0.094,0.264,-0.154,0.219,0.363,-0.218,-0.313,0.104,-0.238,-0.217,-0.406,0.358,-0.155,0.684,-0.087,-0.495,0.006,-0.509,-0.351,-0.038,-0.029,-0.387,-0.267,-0.102,-0.04,-0.259,-0.12,0.023,-0.088,-0.249,0.356,-0.433,0.026,-0.591,0.076,0.455,0.039,-0.203],
    b1: [0.066,0.136,0.2,0.111,-0.005,-0.001,0.089,-0.227,0.232,0.444,0.384,-0.272,-0.245,-0.248,0.242,0.362],
    w2: [-0.245,0.143,0.145,0.548,-0.082,-0.289,0.075,-0.046,-0.216,0.046,0.259,0.136,-0.196,-0.132,0.103,-0.346],
    b2: 0
  };

  // Neural-guided Simulated Annealing Hub (Vault/Container + Unloader + selective Bridge/Phase)
  // packer for Serpulo crafter factories. Keeps single-copy multi-inlet designs inside <= 64x64.
  function hubAnnealPack(fed, { erekir = false, overdrive = null, noExcess = false, combine = false } = {}) {
    if (erekir || !fed || fed.why) return null;
    const odInternal = new Set(overdrive ? keys(overdrive.internal ?? {}).filter(res => overdrive.fuel?.[res]) : []);
    const odFuels = overdrive ? Object.entries(overdrive.fuel ?? {}) : [];
    const rawStages = fed.stages ?? [];
    if (!rawStages.length || rawStages.some(s => s.generation || s.unit || s.lane || s.returnItems ||
        s.cyclic?.length || s.random || s.discardItems)) return null;
    if (keys(fed.liquids ?? {}).length) return null;
    // Separate optional internal wet water-extractor + pure-water item stage (e.g. cultivator)
    const wetExtr = rawStages.filter(s => s.block === 'water-extractor' && !keys(s.inputs).length && !keys(s.itemOutputs).length);
    const wetCons = rawStages.filter(s => keys(s.liquidInputs).length === 1 && s.liquidInputs.water > 0 &&
      !keys(s.inputs).length && !keys(s.liquidOutputs).length && keys(s.itemOutputs).length === 1);
    const stages = rawStages.filter(s => !wetExtr.includes(s) && !wetCons.includes(s));
    if (rawStages.some(s => stages.includes(s) && (keys(s.liquidInputs).length || keys(s.liquidOutputs).length))) return null;
    if ((wetExtr.length > 0) !== (wetCons.length > 0)) return null;
    if (wetCons.length > 1) return null; // single wet producer type (e.g. cultivator)
    if (!stages.length) return null;

    const products = Object.fromEntries(Object.entries(fed.products ?? {}).filter(([, p]) => (p?.rate ?? 0) > 1e-9));
    const wetOutRes = wetCons.length ? keys(wetCons[0].itemOutputs)[0] : null;
    if (wetOutRes && products[wetOutRes]) return null; // wet item must be consumed internally via Vault
    const wetOutRate = wetCons.length ? wetCons[0].itemOutputs[wetOutRes] * wetCons[0].count : 0;
    const rawAll = { ...(fed.raw ?? {}), ...(wetOutRes ? { [wetOutRes]: wetOutRate } : {}) };
    const prodKeys = new Set(keys(products));
    // Avoid mixing exported products with intermediates unless product stages don't feed Vault
    const intermStages = new Set(), finalStages = new Set(), vaultExportProds = new Set();
    const usedByStage = new Set(stages.flatMap(s => keys(s.inputs)));
    for (const s of stages) {
      const outs = keys(s.itemOutputs);
      if (outs.length !== 1) return null;
      const out = outs[0];
      const isExported = prodKeys.has(out);
      const isConsumed = usedByStage.has(out);
      const isOdFuel = odInternal.has(out);
      if (isExported && isConsumed) return null; // keep dual-use dedicated on bus
      if (isExported && isOdFuel) {
        if (products[out].rate > BUS_MAX + 1e-9) return null;
        intermStages.add(s);
        vaultExportProds.add(out);
      } else if (isExported) finalStages.add(s);
      else if (isConsumed || isOdFuel) intermStages.add(s);
      else return null;
    }
    if (overdrive && finalStages.size > 1) {
      const finArr = [...finalStages];
      const sharedInput = keys(rawAll).some(r => finArr.filter(s => r in s.inputs).length > 1);
      if (sharedInput && finArr.some(s => (s.run ?? s.count) < s.count - 1e-6)) return null;
    }
    const totalMachines = sum(stages.map(s => s.count));
    if (totalMachines < (stages.length >= 2 ? 2 : 3) || !keys(rawAll).length) return null;

    const mulberry32 = seed => {
      let a = seed >>> 0;
      return () => {
        a |= 0; a = (a + 0x6D2B79F5) | 0;
        let t = Math.imul(a ^ (a >>> 15), 1 | a);
        t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
        return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
      };
    };
    const lo = s => Math.floor((s - 1) / 2);
    const key = (x, y) => `${x},${y}`;
    const edgeOverlap = (a, b) => {
      const ox = Math.min(a.x0 + a.s, b.x0 + b.s) - Math.max(a.x0, b.x0);
      const oy = Math.min(a.y0 + a.s, b.y0 + b.s) - Math.max(a.y0, b.y0);
      if (ox > 0) { const gap = Math.max(a.y0 - (b.y0 + b.s), b.y0 - (a.y0 + a.s)); if (gap >= 0) return { gap, len: ox }; }
      if (oy > 0) { const gap = Math.max(a.x0 - (b.x0 + b.s), b.x0 - (a.x0 + a.s)); if (gap >= 0) return { gap, len: oy }; }
      return null;
    };
    const overlaps = (placed, x0, y0, s, ignore = null) => placed.some(p => {
      if (p === ignore) return false;
      const pad = (p.kind === 'od' && s > 1) ? 1 : 0;
      return x0 < p.x0 + p.s + pad && x0 + s > p.x0 - pad && y0 < p.y0 + p.s + pad && y0 + s > p.y0 - pad;
    });
    const bboxOf = placed => {
      let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      for (const p of placed) { x0 = Math.min(x0, p.x0); y0 = Math.min(y0, p.y0); x1 = Math.max(x1, p.x0 + p.s); y1 = Math.max(y1, p.y0 + p.s); }
      return { x0, y0, x1, y1, w: x1 - x0, h: y1 - y0, area: (x1 - x0) * (y1 - y0) };
    };
    const maxFlow = (N, src, snk, edges) => {
      const adj = Array.from({ length: N }, () => []);
      for (const [u, v, cap] of edges) { adj[u].push({ to: v, rev: adj[v].length, cap }); adj[v].push({ to: u, rev: adj[u].length - 1, cap: 0 }); }
      let flow = 0;
      for (;;) {
        const prev = Array(N).fill(null), q = [src];
        prev[src] = { u: -1, e: null };
        for (let i = 0; i < q.length && !prev[snk]; i++) {
          const u = q[i];
          for (const e of adj[u]) if (!prev[e.to] && e.cap > 1e-7) { prev[e.to] = { u, e }; q.push(e.to); }
        }
        if (!prev[snk]) break;
        let add = Infinity;
        for (let v = snk; v !== src; v = prev[v].u) add = Math.min(add, prev[v].e.cap);
        for (let v = snk; v !== src; v = prev[v].u) { const e = prev[v].e; e.cap -= add; adj[v][e.rev].cap += add; }
        flow += add;
      }
      return flow;
    };
    const evalNN = feats => {
      const { w1, b1, w2, b2 } = NN_FLOORPLAN;
      let out = b2;
      for (let h = 0; h < 16; h++) {
        let z = b1[h], off = h * 12;
        for (let i = 0; i < 12; i++) z += w1[off + i] * feats[i];
        out += w2[h] * Math.tanh(z);
      }
      return out;
    };
    const extractFeatures = (placed, cand, node, curBox, totalArea) => {
      const nx0 = Math.min(curBox.x0, cand.x0), ny0 = Math.min(curBox.y0, cand.y0);
      const nx1 = Math.max(curBox.x1, cand.x0 + cand.s), ny1 = Math.max(curBox.y1, cand.y0 + cand.s);
      const nw = nx1 - nx0, nh = ny1 - ny0, newArea = nw * nh;
      const dArea = (newArea - curBox.area) / Math.max(1, totalArea);
      const aspect = Math.abs(nw - nh) / Math.max(1, nw, nh);
      const fillRatio = (sum(placed.map(p => p.s * p.s)) + node.s * node.s) / Math.max(1, newArea);
      let hubGap1 = 0, hubGap0 = 0, sameGap1 = 0, sameGap0 = 0, otherGap1 = 0, otherGap0 = 0, distToHub = 100;
      const cx = cand.x0 + cand.s / 2, cy = cand.y0 + cand.s / 2;
      for (const p of placed) {
        const d = Math.abs(cx - (p.x0 + p.s / 2)) + Math.abs(cy - (p.y0 + p.s / 2));
        if (p.kind === 'hub') distToHub = Math.min(distToHub, d);
        const e = edgeOverlap(cand, p);
        if (!e) continue;
        if (e.gap === 1) { if (p.kind === 'hub') hubGap1 += e.len; else if (p.stageKey === node.stageKey) sameGap1 += e.len; else otherGap1 += e.len; }
        else if (e.gap === 0) { if (p.kind === 'hub') hubGap0 += e.len; else if (p.stageKey === node.stageKey) sameGap0 += e.len; else otherGap0 += e.len; }
      }
      const needSlots = Math.ceil(node.inRate / 11);
      return [Math.min(2, dArea), aspect, fillRatio, Math.min(2, hubGap1 / Math.max(1, needSlots)),
        Math.min(1, hubGap0 / Math.max(1, node.s)), Math.min(2, sameGap1 / Math.max(1, needSlots)),
        Math.min(1, sameGap0 / node.s), Math.min(1, otherGap1 / node.s), Math.min(1, otherGap0 / node.s),
        Math.min(1, (distToHub === 100 ? 15 : distToHub) / 15),
        (node.isInterm ? 1 : 0) * (hubGap0 > 0 ? 1 : -0.5),
        (node.isFinal ? 1 : 0) * (otherGap0 === 0 ? 0.5 : -0.2)];
    };

    const routeHubCandidate = (placed, clusterRaw, clusterProds) => {
      const tiles = new Map(), occupied = new Map(), reserved = new Set(), consumers = [];
      const put = (block, x0, y0, rot = 0, config = null, size = 1, rateHint = null) => {
        const t = { block, x: x0 + lo(size), y: y0 + lo(size), rot, config, size };
        for (let dx = 0; dx < size; dx++) for (let dy = 0; dy < size; dy++) if (occupied.has(key(x0 + dx, y0 + dy))) return null;
        for (let dx = 0; dx < size; dx++) for (let dy = 0; dy < size; dy++) occupied.set(key(x0 + dx, y0 + dy), t);
        tiles.set(key(t.x, t.y), t);
        if (rateHint != null) tagRate(t, rateHint);
        const owner = placed.find(p => p.block === block);
        if (block === PHASE || (owner && owner.kind !== 'hub' && owner.power !== false)) consumers.push({ x: t.x, y: t.y, sz: size, t });
        return t;
      };
      const buildingOfPlaced = new Map();
      for (const p of placed) {
        const t = put(p.block, p.x0, p.y0, 0, null, p.s);
        if (!t) return null;
        buildingOfPlaced.set(p, t);
      }
      const placedOfTile = new Map([...buildingOfPlaced].map(([p, t]) => [t, p]));
      const hubs = placed.filter(p => p.kind === 'hub');
      const ods = placed.filter(p => p.kind === 'od');
      const machines = placed.filter(p => p.kind !== 'hub' && p.kind !== 'od');
      const hubTiles = new Set(hubs.map(h => buildingOfPlaced.get(h)));
      const odTiles = new Set(ods.map(o => buildingOfPlaced.get(o)));
      const perim1 = p => {
        const res = [];
        for (let dx = 0; dx < p.s; dx++) res.push([p.x0 + dx, p.y0 - 1, 1], [p.x0 + dx, p.y0 + p.s, 3]);
        for (let dy = 0; dy < p.s; dy++) res.push([p.x0 - 1, p.y0 + dy, 0], [p.x0 + p.s, p.y0 + dy, 2]);
        return res;
      };
      const isFree = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y));

      const directHubTouch = new Set();
      for (const m of machines) if (m.isInterm) {
        for (const h of hubs) { const e = edgeOverlap(m, h); if (e && e.gap === 0 && e.len >= 1) { directHubTouch.add(m); break; } }
      }
      for (const m of machines) if (m.isFinal) {
        for (const h of hubs) { const e = edgeOverlap(m, h); if (e && e.gap === 0) return null; }
      }

      const cellAdj = new Map();
      for (const p of placed) {
        for (const [cx, cy] of perim1(p)) {
          const k = key(cx, cy);
          if (occupied.has(k)) continue;
          if (!cellAdj.has(k)) cellAdj.set(k, { x: cx, y: cy, ps: new Set() });
          cellAdj.get(k).ps.add(p);
        }
      }
      const rawPerim = [];
      for (const [res, rate] of Object.entries(clusterRaw).sort((a, b) => b[1] - a[1])) {
        let rem = rate;
        while (rem > 1e-9) { const take = Math.min(BUS_MAX_PHASE, rem); rawPerim.push({ res, rate: take }); rem -= take; }
      }
      const odSeamKeys = new Set();
      for (const o of ods) for (const [cx, cy] of perim1(o)) {
        if (odSeamKeys.size >= odInternal.size) break;
        if (!occupied.has(key(cx, cy)) && dirs.some(([dx, dy]) => hubTiles.has(occupied.get(key(cx + dx, cy + dy))))) odSeamKeys.add(key(cx, cy));
      }
      const hubPerimCells = [];
      for (const h of hubs) for (const [cx, cy, dir] of perim1(h)) {
        const k = key(cx, cy);
        if (!occupied.has(k) && !odSeamKeys.has(k)) hubPerimCells.push({ x: cx, y: cy, dir, hub: h, k, adjCount: cellAdj.get(k)?.ps.size ?? 1 });
      }
      hubPerimCells.sort((a, b) => a.adjCount - b.adjCount);
      if (hubPerimCells.length < rawPerim.length) return null;

      const reservedInletHubCells = new Set();
      for (const c of hubPerimCells) {
        if (reservedInletHubCells.size >= rawPerim.length + vaultExportProds.size) break;
        reservedInletHubCells.add(c.k);
      }

      const candSeam = [...cellAdj.values()].filter(c => {
        if (reservedInletHubCells.has(key(c.x, c.y))) return false;
        const arr = [...c.ps], hasHub = arr.some(p => p.kind === 'hub'), hasOd = arr.some(p => p.kind === 'od'), ms = arr.filter(p => p.kind !== 'hub' && p.kind !== 'od');
        if (hasOd) return false;
        if (hasHub && ms.length >= 1) return true;
        if (!hasHub && ms.length >= 2 && ms.some((m, i) => ms.some((n, j) => i !== j && m.stageKey === n.stageKey))) return true;
        return false;
      });
      candSeam.sort((a, b) => {
        const aH = [...a.ps].some(p => p.kind === 'hub') ? 0 : 1, bH = [...b.ps].some(p => p.kind === 'hub') ? 0 : 1;
        return aH - bH || a.ps.size - b.ps.size;
      });

      const intermByRes = new Map();
      for (const m of machines) if (m.isInterm && !directHubTouch.has(m)) append(intermByRes, m.itemOut, m);
      const totalInNeed = sum(machines.map(m => m.inRate));
      const checkFlow = subset => {
        const subKeys = new Set(subset.map(c => key(c.x, c.y)));
        let freeHub = 0;
        for (const c of hubPerimCells) if (!subKeys.has(c.k)) freeHub++;
        if (freeHub < rawPerim.length + intermByRes.size + vaultExportProds.size) return false;
        // Enforce <= 2 hops from hub (`hub -> M` hop 1, `M1 -> M2` hop 2 max) so long machine snakes never starve
        const hopDist = new Map();
        for (const u of subset) {
          const arr = [...u.ps];
          if (arr.some(p => p.kind === 'hub')) for (const m of arr) if (m.kind !== 'hub') hopDist.set(m, 1);
        }
        let prog = true;
        while (prog) {
          prog = false;
          for (const u of subset) {
            const arr = [...u.ps];
            if (arr.some(p => p.kind === 'hub')) continue;
            const ms = arr.filter(p => p.kind !== 'hub');
            const minH = Math.min(...ms.map(m => hopDist.get(m) ?? 99));
            if (minH < 2) for (const m of ms) if ((hopDist.get(m) ?? 99) > minH + 1 && ms.some(o => o !== m && o.stageKey === m.stageKey && (hopDist.get(o) ?? 99) === minH)) {
              hopDist.set(m, minH + 1); prog = true;
            }
          }
        }
        if (machines.some(m => (hopDist.get(m) ?? 99) > 2)) return false;
        const idx = new Map(); let N = 2;
        const id = x => { if (!idx.has(x)) idx.set(x, N++); return idx.get(x); };
        const edges = [];
        for (const h of hubs) edges.push([0, id(`h:${hubs.indexOf(h)}`), 1000]);
        for (const m of machines) {
          const mi = machines.indexOf(m);
          edges.push([id(`m:${mi}`), 1, m.inRate], [id(`m:${mi}`), id(`mr:${mi}`), 100]);
        }
        for (let ui = 0; ui < subset.length; ui++) {
          const c = subset[ui], uIn = id(`ui:${ui}`), uOut = id(`uo:${ui}`);
          const arr = [...c.ps], hs = arr.filter(p => p.kind === 'hub'), ms = arr.filter(p => p.kind !== 'hub');
          const cap = hs.length ? BUS_MAX : 5.0;
          edges.push([uIn, uOut, cap]);
          for (const h of hs) edges.push([id(`h:${hubs.indexOf(h)}`), uIn, BUS_MAX]);
          for (const m of ms) {
            const mi = machines.indexOf(m);
            edges.push([uOut, id(`m:${mi}`), cap]);
            if (!hs.length && ms.some(o => o !== m && o.stageKey === m.stageKey)) edges.push([id(`mr:${mi}`), uIn, cap]);
          }
        }
        return maxFlow(N, 0, 1, edges) >= totalInNeed - 1e-5;
      };
      if (!checkFlow(candSeam)) return null;

      const needOutput = machines.filter(m => m.isFinal || (m.isInterm && !directHubTouch.has(m)));
      const activeUnloaders = [...candSeam];
      const usedUnloader = new Set(activeUnloaders.map(c => key(c.x, c.y)));
      const isUnloaderAdj = (x, y) => dirs.some(([dx, dy]) => usedUnloader.has(key(x + dx, y + dy)));
      const hasSafeOutputCell = m => perim1(m).some(([cx, cy]) =>
        !occupied.has(key(cx, cy)) && !usedUnloader.has(key(cx, cy)) && !reservedInletHubCells.has(key(cx, cy)) && !isUnloaderAdj(cx, cy));
      const badSafeCount = () => needOutput.filter(m => !hasSafeOutputCell(m)).length;
      for (let i = 0; i < activeUnloaders.length; i++) {
        if ([...activeUnloaders[i].ps].some(p => p.kind === 'hub') && !needOutput.some(m => !hasSafeOutputCell(m))) continue;
        const test = activeUnloaders.filter((_, j) => j !== i);
        if (!checkFlow(test)) continue;
        const k = key(activeUnloaders[i].x, activeUnloaders[i].y);
        const beforeBad = badSafeCount();
        usedUnloader.delete(k);
        const afterBad = badSafeCount();
        if (![...activeUnloaders[i].ps].some(p => p.kind === 'hub') || afterBad < beforeBad) {
          activeUnloaders.splice(i, 1); i--;
        } else {
          usedUnloader.add(k);
        }
      }
      for (let i = activeUnloaders.length - 1; i >= 0; i--) {
        const test = activeUnloaders.filter((_, j) => j !== i);
        const beforeBad = badSafeCount();
        if (!checkFlow(test)) continue;
        const k = key(activeUnloaders[i].x, activeUnloaders[i].y);
        usedUnloader.delete(k);
        const afterBad = badSafeCount();
        if (afterBad < beforeBad || (afterBad <= beforeBad && activeUnloaders.length > Math.ceil(totalInNeed / 11))) {
          activeUnloaders.splice(i, 1);
        } else {
          usedUnloader.add(k);
        }
      }
      if (needOutput.some(m => !hasSafeOutputCell(m))) return null;
      usedUnloader.clear();
      for (const c of activeUnloaders) { put('unloader', c.x, c.y, 0, null, 1); usedUnloader.add(key(c.x, c.y)); }
      reservedInletHubCells.clear();
      for (const c of hubPerimCells) {
        if (reservedInletHubCells.size >= rawPerim.length) break;
        if (!usedUnloader.has(c.k)) reservedInletHubCells.add(c.k);
      }
      if (reservedInletHubCells.size < rawPerim.length) return null;

      const cleanCell = (x, y, allowHubTouch = false, targetItem = null, itemTag = null) => {
        const k = key(x, y);
        if (reserved.has(k) || occupied.has(k) || isUnloaderAdj(x, y)) return false;
        if (odTiles.size && dirs.some(([dx, dy]) => odTiles.has(occupied.get(key(x + dx, y + dy))))) return false;
        for (const [dx, dy] of dirs) {
          const b = occupied.get(key(x + dx, y + dy));
          if (!b) continue;
          if (itemTag && b._itemTag && b._itemTag !== itemTag) return false;
          if (!allowHubTouch && hubTiles.has(b)) return false;
          const pm = placedOfTile.get(b);
          if (targetItem && pm && pm.kind !== 'hub' && pm.itemOut !== targetItem) return false;
        }
        return true;
      };
      const curBox = bboxOf(placed);
      const minB = [curBox.x0 - 2, curBox.y0 - 2, curBox.x1 + 2, curBox.y1 + 2];

      function connectBridge(fromList, toGoals, rate) {
        const needPhase = rate > BUS_MAX + 1e-9;
        const bridgeBlock = needPhase ? PHASE : SERPULO_BRIDGE;
        const range = needPhase ? 12 : 4;
        const allowHubTouch = toGoals !== 'OUT';
        const targetItem = fromList[0]?.itemOut ?? null;
        const itemTag = (allowHubTouch ? 'in:' : 'out:') + (targetItem ?? '?');
        const allowCell = (x, y) => cleanCell(x, y, allowHubTouch, targetItem, itemTag) && !reservedInletHubCells.has(key(x, y));

        const grouped = new Map();
        for (const m of fromList) for (const [cx, cy] of perim1(m)) {
          const k = key(cx, cy);
          if (!allowCell(cx, cy)) continue;
          if (!grouped.has(k)) grouped.set(k, { x: cx, y: cy, ms: new Set() });
          grouped.get(k).ms.add(m);
        }
        const covered = new Set(), chosenCells = [], sorted = [...grouped.values()].sort((a, b) => b.ms.size - a.ms.size);
        while (covered.size < fromList.length) {
          let best = null, bestNew = 0;
          for (const g of sorted) {
            if (occupied.has(key(g.x, g.y))) continue;
            let cnt = 0;
            for (const m of g.ms) if (!covered.has(m)) cnt++;
            if (cnt > bestNew) { bestNew = cnt; best = g; }
          }
          if (!best) return null;
          for (const m of best.ms) covered.add(m);
          chosenCells.push(best);
        }
        const nodes = [];
        for (const g of chosenCells) {
          const t = put(bridgeBlock, g.x, g.y, 0, null, 1, rate);
          if (!t) return null;
          t._itemTag = itemTag;
          nodes.push(t);
        }
        const fromSet = new Set(fromList);
        const sideBlockedBySource = (tx, ty, r) => {
          const [dx, dy] = dirs[r];
          const pm = placedOfTile.get(occupied.get(key(tx + dx, ty + dy)));
          return pm && fromSet.has(pm);
        };
        const bfsToGoal = (startNode, goalTest, maxHops = 6) => {
          const q = [{ x: startNode.x, y: startNode.y, prev: null, hops: 0 }], seen = new Set([key(startNode.x, startNode.y)]);
          for (let i = 0; i < q.length; i++) {
            const cur = q[i];
            if (cur.hops >= maxHops) continue;
            for (let r = 0; r < 4; r++) {
              // ItemBridge.checkAccept rejects items entering from the bridge's outgoing link face!
              if (cur.hops === 0 && sideBlockedBySource(cur.x, cur.y, r)) continue;
              const [dx, dy] = dirs[r];
              for (let d = range; d >= 1; d--) {
                const nx = cur.x + dx * d, ny = cur.y + dy * d;
                if (nx < minB[0] || nx > minB[2] || ny < minB[1] || ny > minB[3]) continue;
                const gHit = goalTest(nx, ny, r);
                if (gHit) {
                  const path = [{ x: nx, y: ny, gHit, r }];
                  for (let p = cur; p; p = p.prev) path.push(p);
                  path.reverse();
                  let prevT = startNode;
                  for (let k = 1; k < path.length; k++) {
                    const step = path[k];
                    let nt = step.gHit?.existing;
                    if (!nt) { nt = put(bridgeBlock, step.x, step.y, step.r ?? 0, null, 1, rate); if (nt) nt._itemTag = itemTag; }
                    if (!nt) return null;
                    prevT.config = { point: [nt.x - prevT.x, nt.y - prevT.y] };
                    prevT = nt;
                  }
                  return { end: prevT, dir: path.at(-1).r, created: path.slice(1).map(s => s.gHit?.existing ?? occupied.get(key(s.x, s.y))).filter(Boolean) };
                }
                if (!allowCell(nx, ny) || seen.has(key(nx, ny))) continue;
                seen.add(key(nx, ny));
                q.push({ x: nx, y: ny, prev: cur, hops: cur.hops + 1 });
              }
            }
          }
          return null;
        };

        if (toGoals === 'OUT') {
          const curAll = [...tiles.values()];
          const bx0 = Math.min(...curAll.map(t => t.x - lo(t.size))), bx1 = Math.max(...curAll.map(t => t.x + t.size - 1 - lo(t.size)));
          const by0 = Math.min(...curAll.map(t => t.y - lo(t.size))), by1 = Math.max(...curAll.map(t => t.y + t.size - 1 - lo(t.size)));
          const noMachineTouch = (x, y) => !dirs.some(([dx, dy]) => { const pm = placedOfTile.get(occupied.get(key(x + dx, y + dy))); return pm && pm.kind !== 'hub'; });
          nodes.sort((a, b) => Math.min(a.x - bx0, bx1 - a.x, a.y - by0, by1 - a.y) - Math.min(b.x - bx0, bx1 - b.x, b.y - by0, by1 - b.y));
          const root = nodes[0];
          let outEnd = null, createdOut = [];
          for (let r = 0; r < 4; r++) {
            if (sideBlockedBySource(root.x, root.y, r)) continue;
            const [dx, dy] = dirs[r], ex = root.x + dx, ey = root.y + dy, ax = ex + dx, ay = ey + dy;
            if (!allowCell(ex, ey) || !noMachineTouch(ex, ey) || !cleanCell(ax, ay, false, targetItem, itemTag)) continue;
            if (ex <= bx0 || ex >= bx1 || ey <= by0 || ey >= by1 || ax < bx0 || ax > bx1 || ay < by0 || ay > by1) {
              outEnd = put(bridgeBlock, ex, ey, r, null, 1, rate);
              if (outEnd) { outEnd._itemTag = itemTag; root.config = { point: [ex - root.x, ey - root.y] }; reserved.add(key(ax, ay)); createdOut.push(outEnd); break; }
            }
          }
          if (!outEnd) {
            const res = bfsToGoal(root, (x, y, r) => {
              if (!allowCell(x, y) || !noMachineTouch(x, y)) return null;
              const ax = x + dirs[r][0], ay = y + dirs[r][1];
              if (!cleanCell(ax, ay, false, targetItem, itemTag)) return null;
              return (x <= bx0 || x >= bx1 || y <= by0 || y >= by1 || ax < bx0 || ax > bx1 || ay < by0 || ay > by1) ? { dir: r } : null;
            });
            if (!res) return null;
            res.end.rot = res.dir;
            reserved.add(key(res.end.x + dirs[res.dir][0], res.end.y + dirs[res.dir][1]));
            outEnd = res.end; createdOut = res.created;
          }
          const treeTiles = new Set([root, ...createdOut, outEnd]);
          for (const n of nodes.slice(1)) {
            if (treeTiles.has(n)) continue;
            const r2 = bfsToGoal(n, (x, y) => { const hit = occupied.get(key(x, y)); return hit && treeTiles.has(hit) ? { existing: hit } : null; });
            if (!r2) return null;
            treeTiles.add(n);
            for (const t of r2.created) treeTiles.add(t);
          }
          return { end: outEnd, side: sides[outEnd.rot], rate };
        } else {
          const hubFaceKeys = new Set();
          const allowHubDest = (x, y) => !occupied.has(key(x, y)) && !reserved.has(key(x, y)) && !reservedInletHubCells.has(key(x, y)) && !odSeamKeys.has(key(x, y)) && !(odTiles.size && dirs.some(([dx, dy]) => odTiles.has(occupied.get(key(x + dx, y + dy)))));
          for (const h of toGoals) for (const [cx, cy] of perim1(h)) if (allowHubDest(cx, cy)) hubFaceKeys.add(key(cx, cy));
          const treeTiles = new Set();
          for (const n of nodes) {
            if (treeTiles.has(n)) continue;
            const res = bfsToGoal(n, (x, y) => {
              const hit = occupied.get(key(x, y));
              if (hit && treeTiles.has(hit)) return { existing: hit };
              return hubFaceKeys.has(key(x, y)) && allowHubDest(x, y) ? {} : null;
            });
            if (!res) return null;
            treeTiles.add(n); treeTiles.add(res.end);
          }
          return { end: nodes[0] };
        }
      }

      for (const [, ms] of intermByRes) {
        const rate = sum(ms.map(m => m.outRate));
        if (!connectBridge(ms, hubs, rate)) return null;
      }

      const outPorts = {};
      const pendingVaultExports = [];
      for (const [prod, pSpec] of Object.entries(clusterProds)) {
        if (vaultExportProds.has(prod)) { pendingVaultExports.push([prod, pSpec]); continue; }
        const ms = machines.filter(m => m.isFinal && m.itemOut === prod);
        if (!ms.length) return null;
        const totalOut = pSpec.rate, chunks = [];
        if (totalOut <= BUS_MAX_PHASE + 1e-9) chunks.push({ ms, rate: totalOut });
        else {
          const perM = ms[0].outRate, capN = Math.max(1, Math.floor(BUS_MAX_PHASE / perM));
          for (let i = 0; i < ms.length; i += capN) {
            const sub = ms.slice(i, i + capN);
            chunks.push({ ms: sub, rate: Math.min(totalOut - i * perM, sub.length * perM) });
          }
        }
        const outs = [];
        for (const ch of chunks) {
          const res = connectBridge(ch.ms, 'OUT', ch.rate);
          if (!res) return null;
          outs.push({ at: [res.end.x, res.end.y], mark: [res.end.x, res.end.y], side: res.side, rate: ch.rate, kind: 'item', ...(pSpec.atLeast ? { atLeast: true } : {}) });
        }
        outPorts[prod] = outs.length === 1 ? outs[0] : { ...outs[0], rate: totalOut, outlets: outs };
      }

      const curAll0 = [...tiles.values()];
      let bx0 = Math.min(...curAll0.map(t => t.x - lo(t.size))), bx1 = Math.max(...curAll0.map(t => t.x + t.size - 1 - lo(t.size)));
      let by0 = Math.min(...curAll0.map(t => t.y - lo(t.size))), by1 = Math.max(...curAll0.map(t => t.y + t.size - 1 - lo(t.size)));
      const itemPorts = {}, openHubTargets = [];
      for (const h of hubs) for (const [cx, cy, inDir] of perim1(h)) {
        if (occupied.has(key(cx, cy)) || odSeamKeys.has(key(cx, cy))) continue;
        const [dx, dy] = dirs[inDir], backX = cx - dx, backY = cy - dy;
        const directOuter = !occupied.has(key(backX, backY)) && !reserved.has(key(backX, backY)) && (backX < bx0 || backX > bx1 || backY < by0 || backY > by1);
        openHubTargets.push({ cx, cy, inDir, hub: h, directOuter });
      }
      openHubTargets.sort((a, b) => Number(b.directOuter) - Number(a.directOuter));

      const placedEntrySet = new Set(), placedLandSet = new Set(), phaseRayClearSet = new Set();
      const isConv = b => b && (b.block === 'titanium-conveyor' || b.block === 'conveyor' || b.block === 'armored-conveyor');
      const inletIsolated = (x, y, rot, forConv = false) => {
        const [fx, fy] = dirs[rot];
        for (const [dx, dy] of dirs) {
          const nx = x + dx, ny = y + dy, nk = key(nx, ny);
          if (placedLandSet.has(nk) || phaseRayClearSet.has(nk)) return false;
          const b = occupied.get(nk);
          if (forConv && placedEntrySet.has(nk) && isConv(b) && b.rot === rot && (dx !== -fx || dy !== -fy) && (dx !== fx || dy !== fy)) continue;
          if (placedEntrySet.has(nk)) return false;
          if (dx === fx && dy === fy) continue;
          if (b && !hubTiles.has(b)) return false;
        }
        return true;
      };
      const backIsolated = (bx, by, tx, ty) => {
        for (const [dx, dy] of dirs) {
          const nx = bx + dx, ny = by + dy, nk = key(nx, ny);
          if (nx === tx && ny === ty) continue;
          if (placedEntrySet.has(nk) || placedLandSet.has(nk) || phaseRayClearSet.has(nk)) return false;
          const b = occupied.get(nk);
          if (b && !hubTiles.has(b)) return false;
        }
        return true;
      };
      const landSafe = (x, y) => {
        for (const [dx, dy] of dirs) {
          const nx = x + dx, ny = y + dy, nk = key(nx, ny);
          if (placedEntrySet.has(nk) || placedLandSet.has(nk) || phaseRayClearSet.has(nk)) return false;
          const b = occupied.get(nk);
          if (!b || hubTiles.has(b)) continue;
          return false;
        }
        return true;
      };
      const findPhaseRay = (x, y, rot) => {
        const [dx, dy] = dirs[rot];
        for (let d = 2; d <= 12; d++) {
          const sx = x - dx * d, sy = y - dy * d, fx = sx - dx, fy = sy - dy;
          if (!(sx < bx0 || sx > bx1 || sy < by0 || sy > by1)) continue;
          if (!isFree(sx, sy) || !isFree(fx, fy) || phaseRayClearSet.has(key(sx, sy)) || phaseRayClearSet.has(key(fx, fy))) continue;
          if (dirs.some(([ax, ay]) => occupied.has(key(sx + ax, sy + ay)) || placedEntrySet.has(key(sx + ax, sy + ay)) || phaseRayClearSet.has(key(sx + ax, sy + ay)))) continue;
          return [sx, sy, fx, fy];
        }
        return null;
      };
      const areaWith = pts => {
        let x0 = bx0, x1 = bx1, y0 = by0, y1 = by1;
        for (const [x, y] of pts) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); }
        return (x1 - x0 + 1) * (y1 - y0 + 1);
      };

      let odTile = ods.length ? buildingOfPlaced.get(ods[0]) : null, odFeedTiles = [];
      if (overdrive) {
        if (!ods.length || !odTile) return null;
        const odObj = ods[0], odSz = odObj.s, odRange = overdrive.range;
        const odCx = odObj.x0 + (odSz - 1) / 2, odCy = odObj.y0 + (odSz - 1) / 2;
        if (!machines.every(m => Math.hypot(odCx - (m.x0 + (m.s - 1) / 2), odCy - (m.y0 + (m.s - 1) / 2)) <= odRange - 0.25)) return null;
        const odPerim = perim1(odObj);
        for (const [px, py, inDir] of odPerim) {
          const b = occupied.get(key(px, py));
          if (!b || hubTiles.has(b) || odTiles.has(b)) continue;
          const pm = placedOfTile.get(b);
          if (pm || b.block === 'unloader' || ((b.block === SERPULO_BRIDGE || b.block === PHASE) && !b.config?.point) || /gate$|sorter$/.test(b.block) || (/conveyor$/.test(b.block) && b.rot === inDir)) return null;
        }
        const usedKeys = new Set();
        for (const [res, burn] of odFuels) {
          if (odInternal.has(res)) {
            const spot = odPerim.find(([fx, fy]) => {
              const fk = key(fx, fy);
              if (usedKeys.has(fk) || !isFree(fx, fy)) return false;
              let touchesHub = false;
              for (const [dx, dy] of dirs) {
                const b = occupied.get(key(fx + dx, fy + dy));
                if (!b || odTiles.has(b) || (b.block === 'unloader' && b.config?.item && usedKeys.has(key(fx + dx, fy + dy)))) continue;
                if (hubTiles.has(b)) touchesHub = true;
                else return false;
              }
              return touchesHub;
            });
            if (!spot) return null;
            usedKeys.add(key(spot[0], spot[1]));
            const u = put('unloader', spot[0], spot[1], 0, { item: res }, 1);
            if (!u) return null;
            odFeedTiles.push(u);
          } else {
            const spot = odPerim.find(([fx, fy, inDir]) => {
              const fk = key(fx, fy);
              if (usedKeys.has(fk) || !isFree(fx, fy) || !inletIsolated(fx, fy, inDir)) return false;
              const [dx, dy] = dirs[inDir], bx = fx - dx, by = fy - dy;
              if (!isFree(bx, by) || !backIsolated(bx, by, fx, fy)) return false;
              return bx < bx0 || bx > bx1 || by < by0 || by > by1;
            });
            if (!spot) return null;
            usedKeys.add(key(spot[0], spot[1]));
            const [fx, fy, inDir] = spot, [dx, dy] = dirs[inDir];
            const rate = burn * 1.1, blk = beltFor(rate);
            const c = put(blk, fx, fy, inDir, null, 1, rate);
            if (!c) return null;
            reserved.add(key(fx - dx, fy - dy));
            bx0 = Math.min(bx0, fx); bx1 = Math.max(bx1, fx); by0 = Math.min(by0, fy); by1 = Math.max(by1, fy);
            append(itemPorts, res, { at: [c.x, c.y], rate, from: sides[(inDir + 2) % 4], block: blk });
            odFeedTiles.push(c);
          }
        }
      }

      for (const [prod, pSpec] of pendingVaultExports) {
        let placedExp = null;
        for (const cand of openHubTargets) {
          if (cand.used || occupied.has(key(cand.cx, cand.cy)) || reserved.has(key(cand.cx, cand.cy))) continue;
          const outDir = (cand.inDir + 2) % 4;
          const [dx, dy] = dirs[outDir], ex = cand.cx + dx, ey = cand.cy + dy, ax = ex + dx, ay = ey + dy;
          // Unloader at (cand.cx, cand.cy) must only touch hub, and belt at (ex, ey) must be isolated & outside/on edge
          if (dirs.some(([qx, qy]) => { const b = occupied.get(key(cand.cx + qx, cand.cy + qy)); return b && !hubTiles.has(b); })) continue;
          if (!isFree(ex, ey) || !isFree(ax, ay)) continue;
          if (dirs.some(([qx, qy]) => { const nx = ex + qx, ny = ey + qy; if (nx === cand.cx && ny === cand.cy) return false; return occupied.has(key(nx, ny)); })) continue;
          if (!(ex <= bx0 || ex >= bx1 || ey <= by0 || ey >= by1 || ax < bx0 || ax > bx1 || ay < by0 || ay > by1)) continue;
          const u = put('unloader', cand.cx, cand.cy, 0, { item: prod }, 1);
          const blk = beltFor(pSpec.rate);
          const b = u && put(blk, ex, ey, outDir, null, 1, pSpec.rate);
          if (!u || !b) continue;
          cand.used = true;
          reserved.add(key(ax, ay));
          bx0 = Math.min(bx0, cand.cx, ex); bx1 = Math.max(bx1, cand.cx, ex);
          by0 = Math.min(by0, cand.cy, ey); by1 = Math.max(by1, cand.cy, ey);
          outPorts[prod] = { at: [b.x, b.y], mark: [b.x, b.y], side: sides[outDir], rate: pSpec.rate, kind: 'item', ...(pSpec.atLeast ? { atLeast: true } : {}) };
          placedExp = b;
          break;
        }
        if (!placedExp) {
          // Try unloader on Vault face -> SERPULO_BRIDGE -> 1-hop bridge to outer edge!
          for (const cand of openHubTargets) {
            if (cand.used || occupied.has(key(cand.cx, cand.cy)) || reserved.has(key(cand.cx, cand.cy))) continue;
            if (dirs.some(([qx, qy]) => { const b = occupied.get(key(cand.cx + qx, cand.cy + qy)); return b && !hubTiles.has(b); })) continue;
            const outDir = (cand.inDir + 2) % 4, [dx, dy] = dirs[outDir];
            const bx = cand.cx + dx, by = cand.cy + dy;
            if (!isFree(bx, by)) continue;
            if (dirs.some(([qx, qy]) => { const nx = bx + qx, ny = by + qy; if (nx === cand.cx && ny === cand.cy) return false; return occupied.has(key(nx, ny)); })) continue;
            let hopOk = null;
            for (let r = 0; r < 4 && !hopOk; r++) {
              if (r === cand.inDir) continue; // don't hop back into unloader
              const [hdx, hdy] = dirs[r];
              for (let d = 2; d <= 4 && !hopOk; d++) {
                const ex = bx + hdx * d, ey = by + hdy * d, ax = ex + hdx, ay = ey + hdy;
                if (!isFree(ex, ey) || !isFree(ax, ay)) continue;
                if (dirs.some(([qx, qy]) => occupied.has(key(ex + qx, ey + qy)))) continue;
                if (ex <= bx0 || ex >= bx1 || ey <= by0 || ey >= by1 || ax < bx0 || ax > bx1 || ay < by0 || ay > by1) {
                  hopOk = { ex, ey, ax, ay, r };
                }
              }
            }
            if (!hopOk) continue;
            const u = put('unloader', cand.cx, cand.cy, 0, { item: prod }, 1);
            const b1 = u && put(SERPULO_BRIDGE, bx, by, hopOk.r, { point: [hopOk.ex - bx, hopOk.ey - by] }, 1, pSpec.rate);
            const b2 = b1 && put(SERPULO_BRIDGE, hopOk.ex, hopOk.ey, hopOk.r, null, 1, pSpec.rate);
            if (!u || !b1 || !b2) continue;
            cand.used = true;
            reserved.add(key(hopOk.ax, hopOk.ay));
            bx0 = Math.min(bx0, cand.cx, bx, hopOk.ex); bx1 = Math.max(bx1, cand.cx, bx, hopOk.ex);
            by0 = Math.min(by0, cand.cy, by, hopOk.ey); by1 = Math.max(by1, cand.cy, by, hopOk.ey);
            outPorts[prod] = { at: [b2.x, b2.y], mark: [b2.x, b2.y], side: sides[hopOk.r], rate: pSpec.rate, kind: 'item', ...(pSpec.atLeast ? { atLeast: true } : {}) };
            placedExp = b2;
            break;
          }
        }
        if (!placedExp) return null;
      }

      for (const rSpec of rawPerim) {
        const needPhase = rSpec.rate > BUS_MAX + 1e-9;
        const directBlock = needPhase ? PHASE : beltFor(rSpec.rate);
        const hopBlock = needPhase ? PHASE : SERPULO_BRIDGE;
        const maxD = needPhase ? 12 : 4;
        const options = [];
        for (const cand of openHubTargets) {
          if (cand.used || occupied.has(key(cand.cx, cand.cy)) || reserved.has(key(cand.cx, cand.cy))) continue;
          const armoredSafe = (x, y, rot) => {
            const [fx, fy] = dirs[rot];
            if (phaseRayClearSet.has(key(x, y))) return false;
            for (const [dx, dy] of dirs) {
              if (dx === fx && dy === fy) continue;
              if (dx === -fx && dy === -fy) continue;
              const nx = x + dx, ny = y + dy, nk = key(nx, ny);
              if (phaseRayClearSet.has(nk)) return false;
              const b = occupied.get(nk);
              if (b && isConv(b) && dirs[b.rot][0] === -dx && dirs[b.rot][1] === -dy) return false;
            }
            return true;
          };
          const canDirect = inletIsolated(cand.cx, cand.cy, cand.inDir, !needPhase) && (!needPhase || landSafe(cand.cx, cand.cy));
          const canDirectArmored = !needPhase && !canDirect && armoredSafe(cand.cx, cand.cy, cand.inDir);
          const pray = needPhase ? findPhaseRay(cand.cx, cand.cy, cand.inDir) : null;
          if (cand.directOuter && (canDirect || canDirectArmored) && (!needPhase || pray)) {
            const [dx, dy] = dirs[cand.inDir], bx = cand.cx - dx, by = cand.cy - dy;
            if (isFree(bx, by) && backIsolated(bx, by, cand.cx, cand.cy)) options.push({ kind: 'direct', cand, block: canDirect ? directBlock : 'armored-conveyor', pray, area: areaWith([[cand.cx, cand.cy]]), hops: 0 });
          }
          // Try straight conveyor belt path of length 2..4 from free bbox outer edge into cand (<= 11/s, 0 phases!)
          if (!needPhase) {
            for (let len = 2; len <= 4; len++) {
              const [dx, dy] = dirs[cand.inDir];
              const path = Array.from({ length: len }, (_, s) => [cand.cx - dx * s, cand.cy - dy * s]);
              const ex = path.at(-1)[0], ey = path.at(-1)[1], bx = ex - dx, by = ey - dy;
              if (!(bx < bx0 || bx > bx1 || by < by0 || by > by1) || !isFree(bx, by) || !backIsolated(bx, by, ex, ey)) continue;
              if (!path.every(([px, py]) => isFree(px, py))) continue;
              const iso = path.every(([px, py]) => inletIsolated(px, py, cand.inDir, true));
              if (!iso && !path.every(([px, py]) => armoredSafe(px, py, cand.inDir))) continue;
              options.push({ kind: 'belt', cand, path, bx, by, block: iso ? directBlock : 'armored-conveyor', area: areaWith(path), hops: 0, d: len });
            }
          }
          if (landSafe(cand.cx, cand.cy)) {
            for (const [tryBlock, tryMaxD, pen] of [[hopBlock, maxD, 0], ...(needPhase ? [] : [[PHASE, 12, 5000]])]) {
              for (let r = 0; r < 4; r++) {
                const [dx, dy] = dirs[r];
                for (let d = 2; d <= tryMaxD; d++) {
                  const ex = cand.cx - dx * d, ey = cand.cy - dy * d;
                  if (!isFree(ex, ey) || !inletIsolated(ex, ey, r)) continue;
                  for (let fe = 0; fe < 4; fe++) {
                    if (fe === (r + 2) % 4) continue;
                    const [fdx, fdy] = dirs[fe], bx = ex - fdx, by = ey - fdy;
                    if (!isFree(bx, by) || !backIsolated(bx, by, ex, ey)) continue;
                    const hpray = tryBlock === PHASE ? findPhaseRay(ex, ey, fe) : null;
                    if (tryBlock === PHASE && !hpray) continue;
                    if (bx < bx0 || bx > bx1 || by < by0 || by > by1) {
                      options.push({ kind: 'hop', cand, r, fe, d, ex, ey, bx, by, block: tryBlock, pray: hpray, area: areaWith([[cand.cx, cand.cy], [ex, ey]]) + pen, hops: 1 });
                    }
                  }
                }
              }
            }
          }
          // 2-hop regular bridge escape from boxed-in hub faces (0 phase!)
          if (!needPhase && landSafe(cand.cx, cand.cy)) {
            for (let r1 = 0; r1 < 4; r1++) {
              const [dx1, dy1] = dirs[r1];
              for (let d1 = 2; d1 <= 4; d1++) {
                const mx = cand.cx - dx1 * d1, my = cand.cy - dy1 * d1;
                if (!isFree(mx, my) || !landSafe(mx, my)) continue;
                for (let r2 = 0; r2 < 4; r2++) {
                  const [dx2, dy2] = dirs[r2];
                  for (let d2 = 2; d2 <= 4; d2++) {
                    const ex = mx - dx2 * d2, ey = my - dy2 * d2;
                    if ((ex === cand.cx && ey === cand.cy) || !isFree(ex, ey) || !inletIsolated(ex, ey, r2)) continue;
                    for (let fe = 0; fe < 4; fe++) {
                      if (fe === (r2 + 2) % 4) continue;
                      const [fdx, fdy] = dirs[fe], bx = ex - fdx, by = ey - fdy;
                      if (!isFree(bx, by) || !backIsolated(bx, by, ex, ey) || (bx >= bx0 && bx <= bx1 && by >= by0 && by <= by1)) continue;
                      options.push({ kind: 'hop2', cand, r1, r2, mx, my, fe, ex, ey, bx, by, block: SERPULO_BRIDGE, area: areaWith([[cand.cx, cand.cy], [mx, my], [ex, ey]]), hops: 2 });
                    }
                  }
                }
              }
            }
          }
        }
        options.sort((a, b) => a.area - b.area || a.hops - b.hops || (a.d ?? 0) - (b.d ?? 0));
        let placedInlet = null;
        for (const opt of options) {
          if (opt.kind === 'direct') {
            const { cand, block, pray } = opt, [dx, dy] = dirs[cand.inDir];
            const t = put(block, cand.cx, cand.cy, cand.inDir, null, 1, rSpec.rate);
            if (!t) continue;
            cand.used = true;
            if (block === PHASE) { placedLandSet.add(key(cand.cx, cand.cy)); if (pray) { phaseRayClearSet.add(key(pray[0], pray[1])); phaseRayClearSet.add(key(pray[2], pray[3])); } }
            else placedEntrySet.add(key(cand.cx, cand.cy));
            reserved.add(key(cand.cx - dx, cand.cy - dy));
            bx0 = Math.min(bx0, cand.cx); bx1 = Math.max(bx1, cand.cx); by0 = Math.min(by0, cand.cy); by1 = Math.max(by1, cand.cy);
            placedInlet = { t, from: sides[(cand.inDir + 2) % 4], rate: rSpec.rate, block };
            break;
          } else if (opt.kind === 'belt') {
            const { cand, path, bx, by, block } = opt;
            const created = [];
            let okB = true;
            for (const [px, py] of path) {
              const t = put(block, px, py, cand.inDir, null, 1, rSpec.rate);
              if (!t) { okB = false; break; }
              created.push(t);
            }
            if (!okB) continue;
            cand.used = true;
            for (const t of created) placedEntrySet.add(key(t.x, t.y));
            reserved.add(key(bx, by));
            for (const [px, py] of path) { bx0 = Math.min(bx0, px); bx1 = Math.max(bx1, px); by0 = Math.min(by0, py); by1 = Math.max(by1, py); }
            placedInlet = { t: created.at(-1), from: sides[(cand.inDir + 2) % 4], rate: rSpec.rate, block };
            break;
          } else if (opt.kind === 'hop2') {
            const { cand, r1, r2, mx, my, fe, ex, ey, bx, by, block } = opt;
            const land = put(block, cand.cx, cand.cy, cand.inDir, null, 1, rSpec.rate);
            const mid = land && put(block, mx, my, r1, { point: [cand.cx - mx, cand.cy - my] }, 1, rSpec.rate);
            const entry = mid && put(block, ex, ey, r2, { point: [mx - ex, my - ey] }, 1, rSpec.rate);
            if (!land || !mid || !entry) continue;
            cand.used = true;
            placedLandSet.add(key(cand.cx, cand.cy)); placedLandSet.add(key(mx, my)); placedEntrySet.add(key(ex, ey));
            reserved.add(key(bx, by));
            bx0 = Math.min(bx0, cand.cx, mx, ex); bx1 = Math.max(bx1, cand.cx, mx, ex);
            by0 = Math.min(by0, cand.cy, my, ey); by1 = Math.max(by1, cand.cy, my, ey);
            placedInlet = { t: entry, from: sides[(fe + 2) % 4], rate: rSpec.rate, block };
            break;
          } else {
            const { cand, r, fe, ex, ey, bx, by, block, pray } = opt;
            const land = put(block, cand.cx, cand.cy, cand.inDir, null, 1, rSpec.rate);
            const entry = land && put(block, ex, ey, r, { point: [cand.cx - ex, cand.cy - ey] }, 1, rSpec.rate);
            if (!land || !entry) continue;
            cand.used = true;
            placedLandSet.add(key(cand.cx, cand.cy)); placedEntrySet.add(key(ex, ey));
            if (pray) { phaseRayClearSet.add(key(pray[0], pray[1])); phaseRayClearSet.add(key(pray[2], pray[3])); }
            reserved.add(key(bx, by));
            bx0 = Math.min(bx0, cand.cx, ex); bx1 = Math.max(bx1, cand.cx, ex); by0 = Math.min(by0, cand.cy, ey); by1 = Math.max(by1, cand.cy, ey);
            placedInlet = { t: entry, from: sides[(fe + 2) % 4], rate: rSpec.rate, block };
            break;
          }
        }
        if (!placedInlet) return null;
        append(itemPorts, rSpec.res, { at: [placedInlet.t.x, placedInlet.t.y], rate: placedInlet.rate, from: placedInlet.from, block: placedInlet.block });
      }

      if (consumers.length) {
        const allNow = [...tiles.values()];
        const minx = Math.min(...allNow.map(t => t.x - lo(t.size))), maxx = Math.max(...allNow.map(t => t.x + t.size - 1 - lo(t.size)));
        const miny = Math.min(...allNow.map(t => t.y - lo(t.size))), maxy = Math.max(...allNow.map(t => t.y + t.size - 1 - lo(t.size)));
        const curArea = (maxx - minx + 1) * (maxy - miny + 1), span = Math.max(maxx - minx + 1, maxy - miny + 1);
        let poweredDone = false;
        const placeSmall = (pad = 0) => {
          const uncov = new Set(consumers), placedNodes = [];
          for (let iter = 0; iter < 16 && uncov.size; iter++) {
            let best = null;
            for (let x = minx - pad; x <= maxx + pad; x++) for (let y = miny - pad; y <= maxy + pad; y++) {
              if (!isFree(x, y)) continue;
              const hits = [...uncov].filter(m => Math.hypot(m.x - x, m.y - y) <= 5.85);
              if (!hits.length) continue;
              const parent = placedNodes.length ? placedNodes.find(n => n.usedLinks < MAX_LINKS && Math.hypot(n.x - x, n.y - y) <= 5.85) : null;
              if (placedNodes.length && !parent) continue;
              const maxC = uncov.size > 8 ? 8 : 9;
              const taken = hits.slice(0, maxC);
              const nw = Math.max(maxx, x) - Math.min(minx, x) + 1, nh = Math.max(maxy, y) - Math.min(miny, y) + 1;
              const sc = taken.length * 100 - nw * nh;
              if (!best || sc > best.sc) best = { x, y, hits: taken, parent, sc };
            }
            if (!best && placedNodes.length) {
              for (let x = minx - pad - 1; x <= maxx + pad + 1; x++) for (let y = miny - pad - 1; y <= maxy + pad + 1; y++) {
                if (!isFree(x, y)) continue;
                const parent = placedNodes.find(n => n.usedLinks < MAX_LINKS && Math.hypot(n.x - x, n.y - y) <= 5.85);
                if (!parent) continue;
                const minUn = Math.min(...[...uncov].map(m => Math.hypot(m.x - x, m.y - y)));
                const sc = -minUn * 10 - (Math.max(maxx, x) - Math.min(minx, x) + 1) * (Math.max(maxy, y) - Math.min(miny, y) + 1);
                if (!best || sc > best.sc) best = { x, y, hits: [], parent, sc };
              }
            }
            if (!best) return false;
            const links = best.hits.map(h => [h.x - best.x, h.y - best.y]);
            for (const h of best.hits) uncov.delete(h);
            if (best.parent) {
              best.parent.config.links.push([best.x - best.parent.x, best.y - best.parent.y]);
              best.parent.usedLinks++;
              links.push([best.parent.x - best.x, best.parent.y - best.y]);
            }
            const nt = put('power-node', best.x, best.y, 0, { links }, 1);
            placedNodes.push({ x: best.x, y: best.y, usedLinks: links.length + (best.parent ? 0 : 1), t: nt, config: nt.config });
          }
          return !uncov.size;
        };
        if (consumers.length <= 14 && span <= 24) {
          const cands = [];
          for (let x = minx - 1; x <= maxx; x++) for (let y = miny - 1; y <= maxy; y++) {
            if (isFree(x, y) && isFree(x + 1, y) && isFree(x, y + 1) && isFree(x + 1, y + 1)) {
              const cx = x + 0.5, cy = y + 0.5;
              if (consumers.every(c => Math.hypot(c.x - cx, c.y - cy) <= 14.8)) {
                const nw = Math.max(maxx, x + 1) - Math.min(minx, x) + 1, nh = Math.max(maxy, y + 1) - Math.min(miny, y) + 1;
                cands.push({ x, y, area: nw * nh });
              }
            }
          }
          cands.sort((a, b) => a.area - b.area);
          if (cands.length && cands[0].area === curArea) {
            if (put('power-node-large', cands[0].x, cands[0].y, 0, { links: consumers.map(c => [c.x - cands[0].x, c.y - cands[0].y]) }, 2)) poweredDone = true;
          }
          if (!poweredDone && placeSmall(0)) poweredDone = true;
          if (!poweredDone && cands.length) {
            if (put('power-node-large', cands[0].x, cands[0].y, 0, { links: consumers.map(c => [c.x - cands[0].x, c.y - cands[0].y]) }, 2)) poweredDone = true;
          }
        }
        if (!poweredDone && placeSmall(0)) poweredDone = true;
        if (!poweredDone && placeSmall(1)) poweredDone = true;
        if (!poweredDone && placeSmall(2)) poweredDone = true;
        if (!poweredDone) return null;
      }

      const all = [...tiles.values()];
      const minX = Math.min(...all.map(t => t.x - lo(t.size))), minY = Math.min(...all.map(t => t.y - lo(t.size)));
      for (const t of all) { t.x -= minX; t.y -= minY; }
      const shiftPt = p => p && [p[0] - minX, p[1] - minY];
      for (const ps of Object.values(itemPorts)) for (const p of ps) p.at = shiftPt(p.at);
      for (const p of Object.values(outPorts)) {
        p.at = shiftPt(p.at); p.mark = shiftPt(p.mark);
        if (p.outlets) for (const o of p.outlets) { o.at = shiftPt(o.at); o.mark = shiftPt(o.mark); }
      }
      const width = Math.max(...all.map(t => t.x + t.size - lo(t.size))), height = Math.max(...all.map(t => t.y + t.size - lo(t.size)));
      if (Math.max(width, height) > SCHEM_MAX) return null;
      const pNode = all.find(t => t.block === 'power-node' || t.block === 'power-node-large');
      const phaseCount = all.filter(t => t.block === PHASE).length;
      return {
        tiles: all, width, height, phaseCount, phase: phaseCount > 0,
        ports: {
          items: itemPorts, products: outPorts, excess: null,
          node: pNode ? [pNode.x, pNode.y] : null,
          powered: consumers.map(c => [c.t.x, c.t.y]),
          ...(odTile ? { overdrive: { at: [[odTile.x, odTile.y]], feeds: [odFeedTiles.map(f => [f.x, f.y])], targets: machines.map(m => { const t = buildingOfPlaced.get(m); return [t.x, t.y]; }), mult: overdrive.mult, range: overdrive.range, ...(odInternal.size ? { internal: [...odInternal] } : {}) } } : {}),
          liquids: {}, byproducts: [], seeds: []
        }
      };
    };

    const solveCluster = (machines, clusterRaw, clusterProds, { rollouts = 6, saSteps = 120, seedBase = 1337 } = {}) => {
      const rnd = mulberry32(seedBase);
      const totalMachineArea = sum(machines.map(m => m.s * m.s));
      const totalIn = sum(machines.map(m => m.inRate));
      const rawPortsNeeded = sum(Object.values(clusterRaw).map(r => Math.ceil(r / BUS_MAX_PHASE))) + vaultExportProds.size + odInternal.size;
      const estPerim = Math.ceil(totalIn / 11) + rawPortsNeeded;
      const hasMultiIn = machines.some(m => m.inRate > 1.0 && m.s >= 3 && !stages.find(s => s.block === m.block && keys(s.inputs).length <= 1));
      const hubTypes = !odInternal.size && estPerim <= 7 && Object.values(clusterRaw).every(r => r <= 20) && !(hasMultiIn && machines.length >= 4) ? [['container', 2], ['vault', 3]] : [['vault', 3]];
      let globalBest = null;

      for (const [hubBlock, hubSz] of hubTypes) {
        const hubs = [{ id: 'hub0', kind: 'hub', block: hubBlock, s: hubSz, stageKey: hubBlock, inRate: 0, x0: 0, y0: 0 }];
        const initBase = () => overdrive
          ? [{ ...hubs[0], x0: 0, y0: 0 }, { id: 'od0', kind: 'od', block: overdrive.block, s: overdrive.size, stageKey: overdrive.block, inRate: 0, x0: 0, y0: odInternal.size ? hubSz + 1 : hubSz }]
          : [{ ...hubs[0], x0: 0, y0: 0 }];
        const fixedCount = overdrive ? 2 : 1;
        const radialSeed = () => {
          const placed = initBase();
          const stageGroups = [...new Set(machines.map(m => m.stageKey))].map(sk => machines.filter(m => m.stageKey === sk))
            .sort((a, b) => b.length * b[0].inRate - a.length * a[0].inRate);
          for (let gi = 0; gi < stageGroups.length; gi++) {
            const grp = stageGroups[gi], s = grp[0].s;
            if (gi === 0) {
              const extraRaw = Math.max(0, rawPortsNeeded - hubSz);
              const anchors = [
                [extraRaw > 0 ? 1 : 0, hubSz + 1],
                [extraRaw > 1 ? 1 : 0, -1 - s],
                [-1 - s, 0],
                [hubSz + 1, 0],
              ];
              for (let mi = 0; mi < grp.length; mi++) {
                const m = grp[mi];
                let cand = null;
                if (mi < 4 && !overlaps(placed, anchors[mi][0], anchors[mi][1], s)) {
                  cand = { x0: anchors[mi][0], y0: anchors[mi][1] };
                } else {
                  let bestC = null, bestSc = Infinity;
                  for (const q of placed.slice(0, 5)) {
                    for (let dx = -s; dx <= q.s; dx++) for (const y0 of [q.y0 - 1 - s, q.y0 + q.s + 1]) {
                      const x0 = q.x0 + dx;
                      if (overlaps(placed, x0, y0, s)) continue;
                      const b = bboxOf([...placed, { x0, y0, s }]);
                      const sc = b.area * 10 + Math.abs(x0) + Math.abs(y0);
                      if (sc < bestSc) { bestSc = sc; bestC = { x0, y0 }; }
                    }
                    for (let dy = -s; dy <= q.s; dy++) for (const x0 of [q.x0 - 1 - s, q.x0 + q.s + 1]) {
                      const y0 = q.y0 + dy;
                      if (overlaps(placed, x0, y0, s)) continue;
                      const b = bboxOf([...placed, { x0, y0, s }]);
                      const sc = b.area * 10 + Math.abs(x0) + Math.abs(y0);
                      if (sc < bestSc) { bestSc = sc; bestC = { x0, y0 }; }
                    }
                  }
                  if (bestC) cand = bestC;
                }
                if (cand) placed.push({ ...m, x0: cand.x0, y0: cand.y0 });
              }
            } else {
              const freeHubIf = testPlaced => {
                let f = 0;
                const h = placed[0];
                for (let dx = 0; dx < h.s; dx++) { if (!overlaps(testPlaced, h.x0 + dx, h.y0 - 1, 1)) f++; if (!overlaps(testPlaced, h.x0 + dx, h.y0 + h.s, 1)) f++; }
                for (let dy = 0; dy < h.s; dy++) { if (!overlaps(testPlaced, h.x0 - 1, h.y0 + dy, 1)) f++; if (!overlaps(testPlaced, h.x0 + h.s, h.y0 + dy, 1)) f++; }
                return f;
              };
              const seedAnchor = m => placed.filter(p => p.kind === 'hub' || p.stageKey === m.stageKey);
              for (const m of grp) {
                let best = null, bestScore = Infinity;
                const noSameGap0 = (x0, y0) => !placed.some(p => p.stageKey === m.stageKey && edgeOverlap({ x0, y0, s }, p)?.gap === 0);
                for (const q of seedAnchor(m)) {
                  for (const [dx, y0] of [...Array.from({ length: q.s + s + 1 }, (_, i) => [i - s, q.y0 - 1 - s]), ...Array.from({ length: q.s + s + 1 }, (_, i) => [i - s, q.y0 + q.s + 1])]) {
                    const x0 = q.x0 + dx;
                    if (overlaps(placed, x0, y0, s) || !noSameGap0(x0, y0)) continue;
                    const test = [...placed, { x0, y0, s }];
                    if (freeHubIf(test) < rawPortsNeeded + (m.isInterm ? 1 : 0)) continue;
                    const b = bboxOf(test);
                    const sc = b.area * 10 + Math.abs(x0 - (hubSz + 1)) + Math.abs(y0);
                    if (sc < bestScore) { bestScore = sc; best = { x0, y0 }; }
                  }
                  for (const [dy, x0] of [...Array.from({ length: q.s + s + 1 }, (_, i) => [i - s, q.x0 - 1 - s]), ...Array.from({ length: q.s + s + 1 }, (_, i) => [i - s, q.x0 + q.s + 1])]) {
                    const y0 = q.y0 + dy;
                    if (overlaps(placed, x0, y0, s) || !noSameGap0(x0, y0)) continue;
                    const test = [...placed, { x0, y0, s }];
                    if (freeHubIf(test) < rawPortsNeeded + (m.isInterm ? 1 : 0)) continue;
                    const b = bboxOf(test);
                    const sc = b.area * 10 + Math.abs(x0 - (hubSz + 1)) + Math.abs(y0);
                    if (sc < bestScore) { bestScore = sc; best = { x0, y0 }; }
                  }
                }
                if (best) placed.push({ ...m, x0: best.x0, y0: best.y0 });
              }
            }
          }
          return placed;
        };
        const colSeed = () => {
          const placed = initBase();
          const stageGroups = [...new Set(machines.map(m => m.stageKey))].map(sk => machines.filter(m => m.stageKey === sk))
            .sort((a, b) => b.length * b[0].inRate - a.length * a[0].inRate);
          for (let gi = 0; gi < stageGroups.length; gi++) {
            const grp = stageGroups[gi], s = grp[0].s;
            if (gi === 0) {
              const extraRaw = Math.max(0, rawPortsNeeded - hubSz);
              const cols = [[extraRaw > 0 ? 1 : 0, hubSz + 1, 1], [extraRaw > 1 ? 1 : 0, -1 - s, -1]];
              for (let mi = 0; mi < grp.length; mi++) {
                const m = grp[mi];
                let cand;
                if (mi < 4) {
                  const cIdx = mi % 2;
                  while (overlaps(placed, cols[cIdx][0], cols[cIdx][1], s)) cols[cIdx][1] += cols[cIdx][2];
                  cand = { x0: cols[cIdx][0], y0: cols[cIdx][1] };
                  cols[cIdx][1] += cols[cIdx][2] * (s + 1);
                } else {
                  const basePlaced = placed[Math.min(placed.length - 1, 1 + ((mi - 4) % 4))];
                  const stepDir = mi % 2 === 0 ? 1 : -1;
                  let tx = basePlaced.x0 + stepDir * (basePlaced.s + 1);
                  while (overlaps(placed, tx, basePlaced.y0, s)) tx += stepDir * (s + 1);
                  cand = { x0: tx, y0: basePlaced.y0 };
                }
                placed.push({ ...m, x0: cand.x0, y0: cand.y0 });
              }
            } else {
              const freeHubIf = testPlaced => {
                let f = 0;
                const h = placed[0];
                for (let dx = 0; dx < h.s; dx++) { if (!overlaps(testPlaced, h.x0 + dx, h.y0 - 1, 1)) f++; if (!overlaps(testPlaced, h.x0 + dx, h.y0 + h.s, 1)) f++; }
                for (let dy = 0; dy < h.s; dy++) { if (!overlaps(testPlaced, h.x0 - 1, h.y0 + dy, 1)) f++; if (!overlaps(testPlaced, h.x0 + h.s, h.y0 + dy, 1)) f++; }
                return f;
              };
              const seedAnchor = m => placed.filter(p => p.kind === 'hub' || p.stageKey === m.stageKey);
              for (const m of grp) {
                let best = null, bestScore = Infinity;
                const noSameGap0 = (x0, y0) => !placed.some(p => p.stageKey === m.stageKey && edgeOverlap({ x0, y0, s }, p)?.gap === 0);
                for (const q of seedAnchor(m)) {
                  for (const [dx, y0] of [...Array.from({ length: q.s + s + 1 }, (_, i) => [i - s, q.y0 - 1 - s]), ...Array.from({ length: q.s + s + 1 }, (_, i) => [i - s, q.y0 + q.s + 1])]) {
                    const x0 = q.x0 + dx;
                    if (overlaps(placed, x0, y0, s) || !noSameGap0(x0, y0)) continue;
                    const test = [...placed, { x0, y0, s }];
                    if (freeHubIf(test) < rawPortsNeeded + (m.isInterm ? 1 : 0)) continue;
                    const b = bboxOf(test);
                    const sc = b.area * 10 + Math.abs(x0 - (hubSz + 1)) + Math.abs(y0);
                    if (sc < bestScore) { bestScore = sc; best = { x0, y0 }; }
                  }
                  for (const [dy, x0] of [...Array.from({ length: q.s + s + 1 }, (_, i) => [i - s, q.x0 - 1 - s]), ...Array.from({ length: q.s + s + 1 }, (_, i) => [i - s, q.x0 + q.s + 1])]) {
                    const y0 = q.y0 + dy;
                    if (overlaps(placed, x0, y0, s) || !noSameGap0(x0, y0)) continue;
                    const test = [...placed, { x0, y0, s }];
                    if (freeHubIf(test) < rawPortsNeeded + (m.isInterm ? 1 : 0)) continue;
                    const b = bboxOf(test);
                    const sc = b.area * 10 + Math.abs(x0 - (hubSz + 1)) + Math.abs(y0);
                    if (sc < bestScore) { bestScore = sc; best = { x0, y0 }; }
                  }
                }
                if (best) placed.push({ ...m, x0: best.x0, y0: best.y0 });
              }
            }
          }
          return placed;
        };

        const seeds = [radialSeed(), colSeed()];
        const stageIn = new Map();
        for (const m of machines) stageIn.set(m.stageKey, (stageIn.get(m.stageKey) ?? 0) + m.inRate);
        const byStage = new Map();
        for (const m of machines) append(byStage, m.stageKey, m);
        const qs = [...byStage.values()].sort((a, b) => b.length - a.length), roundOrder = [];
        for (let i = 0; roundOrder.length < machines.length; i++) for (const q of qs) if (i < q.length) roundOrder.push(q[i]);

        for (let r = 0; r < rollouts; r++) {
          const placed = initBase();
          const freeHubFacesLeft = cand => {
            const test = [...placed, cand], h = placed[0];
            let free = 0;
            for (let dx = 0; dx < h.s; dx++) { if (!overlaps(test, h.x0 + dx, h.y0 - 1, 1)) free++; if (!overlaps(test, h.x0 + dx, h.y0 + h.s, 1)) free++; }
            for (let dy = 0; dy < h.s; dy++) { if (!overlaps(test, h.x0 - 1, h.y0 + dy, 1)) free++; if (!overlaps(test, h.x0 + h.s, h.y0 + dy, 1)) free++; }
            return free;
          };
          for (const m of roundOrder) {
            const curBox = bboxOf(placed);
            const remHubReserve = [...stageIn].filter(([sk]) => sk !== m.stageKey).reduce((acc, [sk, rt]) => {
              let cH = 0;
              for (const p of placed) if (p.stageKey === sk) { const e = edgeOverlap(p, placed[0]); if (e && e.gap === 1) cH += e.len; }
              return acc + Math.max(0, Math.ceil(rt / 11) - cH);
            }, 0);
            const cands = [], seen = new Set();
            for (const p of placed) {
              if (p.kind === 'od') continue;
              const gaps = (p.kind === 'hub' && !m.isInterm) ? [1] : (p.kind === 'hub' || p.stageKey === m.stageKey) ? [1, 0] : [0, 1];
              for (const gap of gaps) {
                for (let dx = -m.s; dx <= p.s; dx++) for (const y0 of [p.y0 - gap - m.s, p.y0 + p.s + gap]) {
                  const x0 = p.x0 + dx, k = `${x0},${y0}`;
                  if (!seen.has(k) && !overlaps(placed, x0, y0, m.s)) {
                    seen.add(k);
                    const cand = { x0, y0, s: m.s };
                    if (placed.some(q => (q.kind === 'hub' || q.stageKey === m.stageKey) && edgeOverlap(cand, q)?.gap === 1) &&
                        freeHubFacesLeft(cand) >= rawPortsNeeded + remHubReserve) cands.push(cand);
                  }
                }
                for (let dy = -m.s; dy <= p.s; dy++) for (const x0 of [p.x0 - gap - m.s, p.x0 + p.s + gap]) {
                  const y0 = p.y0 + dy, k = `${x0},${y0}`;
                  if (!seen.has(k) && !overlaps(placed, x0, y0, m.s)) {
                    seen.add(k);
                    const cand = { x0, y0, s: m.s };
                    if (placed.some(q => (q.kind === 'hub' || q.stageKey === m.stageKey) && edgeOverlap(cand, q)?.gap === 1) &&
                        freeHubFacesLeft(cand) >= rawPortsNeeded + remHubReserve) cands.push(cand);
                  }
                }
              }
            }
            if (!cands.length) break;
            const scored = cands.map(c => ({ c, score: evalNN(extractFeatures(placed, c, m, curBox, totalMachineArea)) + (r === 0 ? 0 : (rnd() - 0.5) * 0.6) }))
              .sort((a, b) => b.score - a.score);
            let pick = scored[0].c;
            if (r > 0 && scored.length > 1) {
              const top = scored.slice(0, Math.min(4, scored.length)), mx = top[0].score;
              const exps = top.map(x => Math.exp((x.score - mx) / 0.5)), sumE = sum(exps);
              let u = rnd() * sumE;
              for (let i = 0; i < top.length; i++) { u -= exps[i]; if (u <= 0) { pick = top[i].c; break; } }
            }
            placed.push({ ...m, x0: pick.x0, y0: pick.y0 });
          }
          seeds.push(placed);
        }

        const validSeeds = seeds.filter(s => s.length === fixedCount + machines.length);
        if (!validSeeds.length) continue;

        const energy = placed => {
          const box = bboxOf(placed), h = placed[0];
          const boxPerimOk = Math.max(0, h.s * 4 - odInternal.size - sum(placed.filter(q => q !== h && q.kind !== 'od' && edgeOverlap(q, h)?.gap === 0).map(q => edgeOverlap(q, h).len)));
          let unloaderCover = 0, intermBonus = 0, unconnected = 0;
          const hopOf = new Map(placed.map(p => [p, p === h ? 0 : 99])), capTo = new Map(placed.map(p => [p, p === h ? 999 : 0]));
          let changed = true;
          while (changed) {
            changed = false;
            for (const p of placed) if (p !== h && p.kind !== 'od') {
              let cap = 0, bestH = hopOf.get(p);
              for (const q of placed) if (q !== p && hopOf.get(q) < 2 && (q === h || q.stageKey === p.stageKey)) {
                const e = edgeOverlap(p, q);
                if (e && e.gap === 1) {
                  cap += e.len * (q === h ? BUS_MAX : 5.0);
                  bestH = Math.min(bestH, hopOf.get(q) + 1);
                }
              }
              if (bestH < hopOf.get(p) && bestH <= 2) { hopOf.set(p, bestH); changed = true; }
              capTo.set(p, cap);
            }
          }
          for (const p of placed) if (p !== h && p.kind !== 'od') {
            if (hopOf.get(p) > 2) unconnected++;
            unloaderCover += Math.min(1, capTo.get(p) / p.inRate);
            if (p.isInterm && edgeOverlap(p, h)?.gap === 0) intermBonus += 6;
          }
          const isFinalTouchHub = placed.some(p => p.isFinal && edgeOverlap(p, h)?.gap === 0);
          let trapped = 0;
          for (const p of placed) if (p !== h && (p.isFinal || (p.isInterm && edgeOverlap(p, h)?.gap !== 0))) {
            let hasFreeEdge = false;
            for (let dx = 0; dx < p.s && !hasFreeEdge; dx++) {
              if (!overlaps(placed, p.x0 + dx, p.y0 - 1, 1)) hasFreeEdge = true;
              if (!overlaps(placed, p.x0 + dx, p.y0 + p.s, 1)) hasFreeEdge = true;
            }
            for (let dy = 0; dy < p.s && !hasFreeEdge; dy++) {
              if (!overlaps(placed, p.x0 - 1, p.y0 + dy, 1)) hasFreeEdge = true;
              if (!overlaps(placed, p.x0 + p.s, p.y0 + dy, 1)) hasFreeEdge = true;
            }
            if (!hasFreeEdge) trapped++;
          }
          return box.area + (machines.length - unloaderCover + unconnected * 5) * 90 - intermBonus + Math.max(0, rawPortsNeeded - boxPerimOk) * 60 + (isFinalTouchHub ? 500 : 0) + trapped * 120;
        };

        const restSeeds = validSeeds.slice(1).sort((a, b) => energy(a) - energy(b));
        for (const seedPlaced of [validSeeds[0], ...restSeeds.slice(0, 2)]) {
          let cur = seedPlaced.map(p => ({ ...p })), curE = energy(cur), bestSA = cur.map(p => ({ ...p })), bestSAE = curE;
          for (let step = 0; step < saSteps; step++) {
            const T = 8.0 * Math.pow(0.05 / 8.0, step / saSteps);
            const node = cur[fixedCount + Math.floor(rnd() * machines.length)], ox = node.x0, oy = node.y0;
            if (rnd() < 0.72) {
              const tgt = cur[Math.floor(rnd() * cur.length)];
              if (tgt === node) continue;
              const nx = tgt.x0 + Math.floor(rnd() * (tgt.s + node.s + 3)) - node.s - 1;
              const ny = tgt.y0 + Math.floor(rnd() * (tgt.s + node.s + 3)) - node.s - 1;
              if (overlaps(cur, nx, ny, node.s, node)) continue;
              node.x0 = nx; node.y0 = ny;
              const newE = energy(cur);
              if (newE <= curE || rnd() < Math.exp((curE - newE) / T)) { curE = newE; if (curE < bestSAE) { bestSAE = curE; bestSA = cur.map(p => ({ ...p })); } }
              else { node.x0 = ox; node.y0 = oy; }
            } else {
              const same = cur.filter(p => p !== node && p.kind !== 'hub' && p.kind !== 'od' && p.s === node.s);
              if (!same.length) continue;
              const other = same[Math.floor(rnd() * same.length)];
              node.x0 = other.x0; node.y0 = other.y0; other.x0 = ox; other.y0 = oy;
              const newE = energy(cur);
              if (newE <= curE || rnd() < Math.exp((curE - newE) / T)) { curE = newE; if (curE < bestSAE) { bestSAE = curE; bestSA = cur.map(p => ({ ...p })); } }
              else { other.x0 = node.x0; other.y0 = node.y0; node.x0 = ox; node.y0 = oy; }
            }
            if (step % 40 === 39) {
              const routed = routeHubCandidate(cur, clusterRaw, clusterProds);
              if (routed) {
                const area = routed.width * routed.height;
                if (!globalBest || area < globalBest.area || (area === globalBest.area && routed.phaseCount < globalBest.phaseCount)) globalBest = { ...routed, area };
              }
            }
          }
          for (const cand of [seedPlaced, bestSA, cur]) {
            const routed = routeHubCandidate(cand, clusterRaw, clusterProds);
            if (routed) {
              const area = routed.width * routed.height;
              if (!globalBest || area < globalBest.area || (area === globalBest.area && routed.phaseCount < globalBest.phaseCount)) globalBest = { ...routed, area };
            }
          }
        }
      }
      return globalBest;
    };

    const linkPowerGrids = (allTiles, occ, pNodes, totalW, totalH) => {
      for (let i = 1; i < pNodes.length; i++) {
        const a = pNodes[i - 1], b = pNodes[i];
        const rA = a.block === 'power-node-large' ? 14.5 : 5.8, rB = b.block === 'power-node-large' ? 14.5 : 5.8;
        if (Math.hypot(a.x - b.x, a.y - b.y) <= Math.min(rA, rB) &&
            (a.config?.links?.length ?? 0) < (a.block === 'power-node-large' ? 14 : 9) &&
            (b.config?.links?.length ?? 0) < (b.block === 'power-node-large' ? 14 : 9)) {
          a.config.links.push([b.x - a.x, b.y - a.y]);
          b.config.links.push([a.x - b.x, a.y - b.y]);
        } else {
          const mx = Math.round((a.x + b.x) / 2), my = Math.round((a.y + b.y) / 2);
          let placedRelay = null;
          for (let rad = 0; rad <= 8 && !placedRelay; rad++) {
            for (let dx = -rad; dx <= rad && !placedRelay; dx++) for (let dy = -rad; dy <= rad && !placedRelay; dy++) {
              const rx = mx + dx, ry = my + dy;
              if (rx < 0 || ry < 0 || rx + 1 >= totalW || ry + 1 >= totalH) continue;
              if (occ.has(key(rx, ry)) || occ.has(key(rx + 1, ry)) || occ.has(key(rx, ry + 1)) || occ.has(key(rx + 1, ry + 1))) continue;
              const cx = rx + 0.5, cy = ry + 0.5;
              if (Math.hypot(a.x - cx, a.y - cy) <= 14.5 && Math.hypot(b.x - cx, b.y - cy) <= 14.5) {
                placedRelay = { block: 'power-node-large', x: rx, y: ry, rot: 0, config: { links: [[a.x - rx, a.y - ry], [b.x - rx, b.y - ry]] }, size: 2 };
                a.config.links.push([rx - a.x, ry - a.y]); b.config.links.push([rx - b.x, ry - b.y]);
                allTiles.push(placedRelay);
                occ.set(key(rx, ry), placedRelay); occ.set(key(rx + 1, ry), placedRelay); occ.set(key(rx, ry + 1), placedRelay); occ.set(key(rx + 1, ry + 1), placedRelay);
              }
            }
          }
          if (!placedRelay) return false;
        }
      }
      return true;
    };

    const buildMachinesFrom = (stageList, counts) => stageList.flatMap((s, si) => {
      const n = counts[si];
      const [itemOut] = keys(s.itemOutputs);
      const isFinal = finalStages.has(s), isInterm = intermStages.has(s);
      const fullIn = sum(Object.values(s.inputs));
      const scaledIn = fullIn * ((s.run ?? s.count) / s.count);
      return Array.from({ length: n }, (_, i) => ({
        id: `${si}_${i}`, stageKey: `${s.block}_${si}`, block: s.block, s: s.size,
        inRate: isInterm && finalStages.size ? fullIn : scaledIn, itemOut,
        outRate: s.itemOutputs[itemOut], isInterm, isFinal, power: s.power !== false
      }));
    });
    const buildMachines = counts => buildMachinesFrom(stages, counts);

    const clusterCounts = [];
    if (totalMachines <= 14) clusterCounts.push(1);
    if (!overdrive && combine && (totalMachines > 10 || keys(rawAll).some(k => rawAll[k] > BUS_MAX_PHASE) || sum(stages.map(s => sum(Object.values(s.inputs)) * s.count)) > 68)) {
      for (const k of [2, 3, 4]) if (k <= totalMachines && stages.every(s => s.count >= k)) clusterCounts.push(k);
    }

    // D4 symmetry transform for isotropic Serpulo hub sub-layouts (rot90 steps 0..3 + optional horizontal flip)
    const transformLayout = (lay, rot90 = 0, flipX = false) => {
      let w = lay.width, h = lay.height;
      const mapPt = ([x, y], sz = 1) => {
        let px = flipX ? (w - sz - (x - lo(sz)) + lo(sz)) : x;
        let py = y;
        let cw = w, ch = h;
        for (let r = 0; r < rot90; r++) {
          const lx = px - lo(sz), ly = py - lo(sz);
          const nx = ly + lo(sz), ny = (cw - sz - lx) + lo(sz); // 90 deg CW: (x, y) -> (y, W - s - x)
          px = nx; py = ny;
          const tmp = cw; cw = ch; ch = tmp;
        }
        return [px, py];
      };
      const mapVec = ([dx, dy]) => {
        let vx = flipX ? -dx : dx, vy = dy;
        for (let r = 0; r < rot90; r++) { const nx = vy, ny = -vx; vx = nx; vy = ny; }
        return [vx, vy];
      };
      const mapDir = d => {
        let [vx, vy] = mapVec(dirs[d]);
        return dirs.findIndex(([dx, dy]) => dx === vx && dy === vy);
      };
      const mapSide = s => sides[mapDir(sides.indexOf(s))];
      const nw = rot90 % 2 ? h : w, nh = rot90 % 2 ? w : h;
      const tileAtCell = new Map();
      for (const t of lay.tiles) { const off = lo(t.size ?? 1); for (let dx = 0; dx < (t.size ?? 1); dx++) for (let dy = 0; dy < (t.size ?? 1); dy++) tileAtCell.set(key(t.x + dx - off, t.y + dy - off), t); }
      const tiles = lay.tiles.map(t => {
        const [nx, ny] = mapPt([t.x, t.y], t.size ?? 1);
        let cfg = t.config;
        if (cfg?.point) cfg = { point: mapVec(cfg.point) };
        else if (cfg?.links) cfg = {
          links: cfg.links.map(([dx, dy]) => {
            const tgt = tileAtCell.get(key(t.x + dx, t.y + dy));
            const [tnx, tny] = mapPt(tgt ? [tgt.x, tgt.y] : [t.x + dx, t.y + dy], tgt?.size ?? 1);
            return [tnx - nx, tny - ny];
          })
        };
        return cloneTile(t, { x: nx, y: ny, rot: mapDir(t.rot ?? 0), config: cfg });
      });
      const mapPort = p => ({
        ...p,
        at: mapPt(p.at, 1),
        ...(p.mark ? { mark: mapPt(p.mark, 1) } : {}),
        ...(p.from ? { from: mapSide(p.from) } : {}),
        ...(p.side ? { side: mapSide(p.side) } : {})
      });
      const items = Object.fromEntries(Object.entries(lay.ports.items).map(([k, ps]) => [k, ps.map(mapPort)]));
      const productsT = Object.fromEntries(Object.entries(lay.ports.products).map(([k, p]) => [k, {
        ...mapPort(p), ...(p.outlets ? { outlets: p.outlets.map(mapPort) } : {})
      }]));
      const origNodeTile = lay.ports.node && lay.tiles.find(t => t.x === lay.ports.node[0] && t.y === lay.ports.node[1]);
      return {
        ...lay, tiles, width: nw, height: nh,
        ports: {
          ...lay.ports, items, products: productsT,
          node: lay.ports.node ? mapPt(lay.ports.node, origNodeTile?.size ?? 1) : null,
          powered: lay.ports.powered.map(p => {
            const origT = lay.tiles.find(t => t.x === p[0] && t.y === p[1]);
            return mapPt(p, origT?.size ?? 1);
          })
        }
      };
    };
    const phaseRaysValid = (tiles, items, productsT, totalW, totalH) => {
      const occ = new Map(), reservedP = new Set();
      for (const t of tiles) { const off = Math.floor((t.size - 1) / 2); for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) occ.set(key(t.x + dx - off, t.y + dy - off), t); }
      for (const ps of Object.values(items)) for (const p of ps) {
        const fd = sides.indexOf(p.from);
        if (fd < 0) continue;
        const ax = p.at[0] + dirs[fd][0], ay = p.at[1] + dirs[fd][1], ak = key(ax, ay);
        if (occ.has(ak) || reservedP.has(ak)) return false;
        for (const [dx, dy] of dirs) {
          const nx = ax + dx, ny = ay + dy, nk = key(nx, ny);
          if (nx === p.at[0] && ny === p.at[1]) continue;
          if (reservedP.has(nk)) return false;
          const b = occ.get(nk);
          if (b && !/^(power-node|power-node-large|vault|container)$/.test(b.block)) return false;
        }
        reservedP.add(ak);
      }
      for (const p of Object.values(productsT)) for (const o of p.outlets ?? [p]) {
        const sd = sides.indexOf(o.side);
        if (sd < 0) continue;
        const ax = o.at[0] + dirs[sd][0], ay = o.at[1] + dirs[sd][1], ak = key(ax, ay);
        if (occ.has(ak) || reservedP.has(ak)) return false;
        reservedP.add(ak);
      }
      for (const ps of Object.values(items)) for (const p of ps) if (p.rate > BUS_MAX + 1e-9) {
        const fd = sides.indexOf(p.from);
        if (fd < 0) return false;
        const [dx, dy] = dirs[fd];
        let found = false;
        for (let d = 2; d <= 12; d++) {
          const sx = p.at[0] + dx * d, sy = p.at[1] + dy * d, fx = sx + dx, fy = sy + dy;
          if (occ.has(key(sx, sy)) || reservedP.has(key(sx, sy)) || occ.has(key(fx, fy)) || reservedP.has(key(fx, fy))) continue;
          if (dirs.some(([ax, ay]) => occ.has(key(sx + ax, sy + ay)) || reservedP.has(key(sx + ax, sy + ay)))) continue;
          found = true;
          reservedP.add(key(sx, sy)); reservedP.add(key(fx, fy));
          break;
        }
        if (!found) return false;
      }
      return true;
    };

    let overallBest = null;
    const portCountOf = cand => sum(Object.values(cand.ports.items).map(ps => ps.length)) +
      sum(Object.values(cand.ports.products).map(p => (p.outlets ?? [p]).length));
    const considerCandidate = cand => {
      if (!cand) return;
      const area = cand.width * cand.height;
      const ph = cand.tiles.filter(t => t.block === PHASE).length;
      const pc = portCountOf(cand);
      if (!overallBest) { overallBest = { ...cand, phaseCount: ph, area, portCount: pc }; return; }
      const score = a => a.area + a.portCount * 35;
      if (score({ area, portCount: pc }) < score(overallBest) ||
          (score({ area, portCount: pc }) === score(overallBest) && (area < overallBest.area || area === overallBest.area && ph < overallBest.phaseCount))) {
        overallBest = { ...cand, phaseCount: ph, area, portCount: pc };
      }
    };

    for (const K of clusterCounts) {
      if (K === 1) {
        const ms = buildMachines(stages.map(s => s.count));
        considerCandidate(solveCluster(ms, rawAll, products, { rollouts: 6, saSteps: 130, seedBase: 1337 }));
      } else {
        if (!stages.every(s => s.count % K === 0)) continue;
        const subRaw = Object.fromEntries(Object.entries(rawAll).map(([r, v]) => [r, v / K]));
        const subProds = Object.fromEntries(Object.entries(products).map(([p, spec]) => [p, { ...spec, rate: spec.rate / K }]));
        const subMs = buildMachines(stages.map(s => s.count / K));
        if (subMs.length > 14) continue;
        const unit = solveCluster(subMs, subRaw, subProds, { rollouts: 5, saSteps: 100, seedBase: 4242 + K });
        if (!unit) continue;
        const usesWest = Object.values(unit.ports.items).some(ps => ps.some(p => p.from === 'west'));
        const usesEast = Object.values(unit.ports.items).some(ps => ps.some(p => p.from === 'east')) ||
          Object.values(unit.ports.products).some(p => (p.outlets ?? [p]).some(o => o.side === 'east'));
        const usesSouth = Object.values(unit.ports.items).some(ps => ps.some(p => p.from === 'south')) ||
          Object.values(unit.ports.products).some(p => (p.outlets ?? [p]).some(o => o.side === 'south'));
        const usesNorth = Object.values(unit.ports.items).some(ps => ps.some(p => p.from === 'north')) ||
          Object.values(unit.ports.products).some(p => (p.outlets ?? [p]).some(o => o.side === 'north'));
        const padXs = (usesWest || usesEast) ? [0, 1, 2] : [0];
        const padYs = (usesSouth || usesNorth) ? [0, 1, 2] : [0];
        for (const [cols, rows] of [[K, 1], [1, K], ...(K === 4 ? [[2, 2]] : [])]) {
          let tiledHit = false;
          for (const pxTry of (cols > 1 ? padXs : [0])) for (const pyTry of (rows > 1 ? padYs : [0])) {
            const px = cols > 1 ? pxTry : 0, py = rows > 1 ? pyTry : 0;
            const totalW = cols * unit.width + (cols - 1) * px, totalH = rows * unit.height + (rows - 1) * py;
            if (Math.max(totalW, totalH) > SCHEM_MAX) continue;
            const allTiles = [], allItems = {}, allOut = Object.fromEntries(keys(products).map(p => [p, []])), allPowered = [], pNodes = [];
            for (let idx = 0; idx < K; idx++) {
              const ox = (idx % cols) * (unit.width + px), oy = Math.floor(idx / cols) * (unit.height + py);
              let clusterRoot = null;
              for (const t of unit.tiles) {
                const copy = cloneTile(t, { x: t.x + ox, y: t.y + oy, copy: idx, config: t.config?.links ? { links: [...t.config.links] } : t.config });
                allTiles.push(copy);
                if (unit.ports.node && t.x === unit.ports.node[0] && t.y === unit.ports.node[1]) clusterRoot = copy;
              }
              if (clusterRoot) pNodes.push(clusterRoot);
              for (const [res, ps] of Object.entries(unit.ports.items)) for (const p of ps) append(allItems, res, { ...p, at: [p.at[0] + ox, p.at[1] + oy] });
              for (const [prod, p] of Object.entries(unit.ports.products)) for (const o of p.outlets ?? [p]) allOut[prod].push({ ...o, at: [o.at[0] + ox, o.at[1] + oy], mark: [o.mark[0] + ox, o.mark[1] + oy] });
              for (const [qpx, qpy] of unit.ports.powered) allPowered.push([qpx + ox, qpy + oy]);
            }
            const occ = new Map();
            for (const t of allTiles) { const off = Math.floor((t.size - 1) / 2); for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) occ.set(key(t.x + dx - off, t.y + dy - off), t); }
            let portBlocked = false;
            for (const ps of Object.values(allItems)) for (const p of ps) { const fd = sides.indexOf(p.from); if (fd >= 0 && occ.has(key(p.at[0] + dirs[fd][0], p.at[1] + dirs[fd][1]))) portBlocked = true; }
            for (const list of Object.values(allOut)) for (const o of list) { const sd = sides.indexOf(o.side); if (sd >= 0 && occ.has(key(o.at[0] + dirs[sd][0], o.at[1] + dirs[sd][1]))) portBlocked = true; }
            if (portBlocked) continue;
            const outObj = Object.fromEntries(keys(products).map(prod => {
              const list = allOut[prod];
              return [prod, list.length === 1 ? list[0] : { ...list[0], rate: products[prod].rate, outlets: list }];
            }));
            if (!phaseRaysValid(allTiles, allItems, outObj, totalW, totalH)) continue;
            if (!linkPowerGrids(allTiles, occ, pNodes, totalW, totalH)) continue;
            considerCandidate(consolidateHubPorts({
              tiles: allTiles, width: totalW, height: totalH, phase: allTiles.some(t => t.block === PHASE),
              ports: { items: allItems, products: outObj, excess: null, node: pNodes[0] ? [pNodes[0].x, pNodes[0].y] : null, powered: allPowered, liquids: {}, byproducts: [], seeds: [] }
            }));
            tiledHit = true;
            if (tiledHit) break;
          }
        }
      }
    }

    // Stage-Split Hubs: when 1-Hub fails or is large on multi-stage chains (e.g. surge-3.2, nx-surge-high, silicon-30/32, blast-3),
    // split producers (Vault0) and final consumers (Vault1), align via D4 orientation and connect intermediate output directly into Vault1!
    if (combine && (!overallBest || overallBest.area > 150) && intermStages.size >= 1 && finalStages.size >= 1) {
      const pSt = stages.filter(s => intermStages.has(s)), cSt = stages.filter(s => finalStages.has(s));
      const pCount = sum(pSt.map(s => s.count)), cCount = sum(cSt.map(s => s.count));
      if (pCount <= 14 && cCount <= 14) {
        const groupRaw = stList => {
          const m = {};
          for (const s of stList) for (const [r, per] of Object.entries(s.inputs)) m[r] = (m[r] ?? 0) + per * (s.run ?? s.count);
          return m;
        };
        const pRaw = groupRaw(pSt);
        const pProds = Object.fromEntries(pSt.map(s => {
          const [out] = keys(s.itemOutputs);
          const demand = sum(cSt.map(cs => (cs.inputs[out] ?? 0) * (cs.run ?? cs.count)));
          return [out, { rate: demand, atLeast: false, kind: 'item' }];
        }));
        const cRaw = groupRaw(cSt);
        const splitMachines = (stList, tag) => stList.flatMap((s, si) => Array.from({ length: s.count }, (_, i) => ({
          id: `${tag}_${si}_${i}`, stageKey: `${s.block}_${tag}${si}`, block: s.block, s: s.size,
          inRate: sum(Object.values(s.inputs)) * ((s.run ?? s.count) / s.count), itemOut: keys(s.itemOutputs)[0],
          outRate: s.itemOutputs[keys(s.itemOutputs)[0]], isInterm: false, isFinal: true, power: s.power !== false
        })));
        const pLay0 = solveCluster(splitMachines(pSt, 'p'), pRaw, pProds, { rollouts: 6, saSteps: 110, seedBase: 7771 });
        const cLay0 = solveCluster(splitMachines(cSt, 'c'), cRaw, products, { rollouts: 6, saSteps: 110, seedBase: 8882 });
        if (pLay0 && cLay0 && pSt.length === 1) {
          const d4 = (lay, r, f) => {
            const tl = transformLayout(lay, r, f);
            const nTile = tl.tiles.find(t => t.block === 'power-node' || t.block === 'power-node-large');
            if (nTile) tl.ports.node = [nTile.x, nTile.y];
            return tl;
          };
          const interRes = keys(pProds)[0], splitCands = [];
          // Try D4 transforms so pOut faces East and cIn faces West directly across!
          for (let pr = 0; pr < 4; pr++) for (const pf of [false, true]) {
            const pLay = d4(pLay0, pr, pf);
            const pOut = pLay.ports.products[interRes];
            if (!pOut || pOut.outlets || pOut.side !== 'east') continue;
            for (let cr = 0; cr < 4; cr++) for (const cf of [false, true]) {
              const cLay = d4(cLay0, cr, cf);
              const cIn = cLay.ports.items[interRes]?.[0];
              if (!cIn || cLay.ports.items[interRes].length !== 1 || cIn.from !== 'west') continue;
              const needPhase = cIn.rate > BUS_MAX + 1e-9, br = needPhase ? PHASE : SERPULO_BRIDGE, maxD = needPhase ? 12 : 4;
              for (const gapX of [0, 1, 2]) {
                const ox = pOut.at[0] + 1 + gapX - cIn.at[0], oy = pOut.at[1] - cIn.at[1];
                const minX = Math.min(0, ox), minY = Math.min(0, oy);
                const totalW = Math.max(pLay.width, ox + cLay.width) - minX, totalH = Math.max(pLay.height, oy + cLay.height) - minY;
                if (Math.max(totalW, totalH) > SCHEM_MAX) continue;
                if (ox < pLay.width && ox + cLay.width > 0 && oy < pLay.height && oy + cLay.height > 0) continue;
                const allTiles = [], occ = new Map(), pNodes = [];
                let pRoot = null, cRoot = null, pOutTile = null, cInTile = null;
                for (const t of pLay.tiles) {
                  const c = cloneTile(t, { x: t.x - minX, y: t.y - minY, config: t.config?.links ? { links: [...t.config.links] } : t.config });
                  allTiles.push(c);
                  if (pLay.ports.node && t.x === pLay.ports.node[0] && t.y === pLay.ports.node[1]) pRoot = c;
                  if (t.x === pOut.at[0] && t.y === pOut.at[1]) pOutTile = c;
                }
                for (const t of cLay.tiles) {
                  const c = cloneTile(t, { x: t.x + ox - minX, y: t.y + oy - minY, config: t.config?.links ? { links: [...t.config.links] } : t.config });
                  allTiles.push(c);
                  if (cLay.ports.node && t.x === cLay.ports.node[0] && t.y === cLay.ports.node[1]) cRoot = c;
                  if (t.x === cIn.at[0] && t.y === cIn.at[1]) cInTile = c;
                }
                if (!pOutTile || !cInTile) continue;
                const isBeltIn = cInTile.block === 'conveyor' || cInTile.block === 'titanium-conveyor';
                if (gapX === 0 && isBeltIn) {
                  // Flush 1-tile belt handoff
                } else {
                  if (isBeltIn) continue;
                  const dist = Math.abs(cInTile.x - pOutTile.x) + Math.abs(cInTile.y - pOutTile.y);
                  if (dist < 1 || dist > maxD) continue;
                  if (pOutTile.block !== cInTile.block) {
                    if (cInTile.config?.point || pOutTile.block !== br) continue;
                    cInTile.block = br;
                  }
                  pOutTile.config = { point: [cInTile.x - pOutTile.x, cInTile.y - pOutTile.y] };
                }
                for (const t of allTiles) { const off = Math.floor((t.size - 1) / 2); for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) occ.set(key(t.x + dx - off, t.y + dy - off), t); }
                if (pRoot) pNodes.push(pRoot); if (cRoot) pNodes.push(cRoot);
                if (!linkPowerGrids(allTiles, occ, pNodes, totalW, totalH)) continue;
                const itemsMerged = {};
                for (const [r, ps] of Object.entries(pLay.ports.items)) for (const p of ps) append(itemsMerged, r, { ...p, at: [p.at[0] - minX, p.at[1] - minY] });
                for (const [r, ps] of Object.entries(cLay.ports.items)) if (r !== interRes) for (const p of ps) append(itemsMerged, r, { ...p, at: [p.at[0] + ox - minX, p.at[1] + oy - minY] });
                const prodsMerged = Object.fromEntries(Object.entries(cLay.ports.products).map(([k, p]) => [k, {
                  ...p, at: [p.at[0] + ox - minX, p.at[1] + oy - minY], mark: [p.mark[0] + ox - minX, p.mark[1] + oy - minY],
                  ...(p.outlets ? { outlets: p.outlets.map(o => ({ ...o, at: [o.at[0] + ox - minX, o.at[1] + oy - minY], mark: [o.mark[0] + ox - minX, o.mark[1] + oy - minY] })) } : {})
                }]));
                if (!phaseRaysValid(allTiles, itemsMerged, prodsMerged, totalW, totalH)) continue;
                splitCands.push({
                  tiles: allTiles, width: totalW, height: totalH, phase: allTiles.some(t => t.block === PHASE),
                  ports: {
                    items: itemsMerged, products: prodsMerged, excess: null,
                    node: pNodes[0] ? [pNodes[0].x, pNodes[0].y] : null,
                    powered: [...pLay.ports.powered.map(([x, y]) => [x - minX, y - minY]), ...cLay.ports.powered.map(([x, y]) => [x + ox - minX, y + oy - minY])],
                    liquids: {}, byproducts: [], seeds: []
                  }
                });
              }
            }
          }
          splitCands.sort((a, b) => a.width * a.height - b.width * b.height);
          for (const sc of splitCands.slice(0, 6)) considerCandidate(consolidateHubPorts(sc));
        }
      }
    }

    if (!overallBest) return null;

    // If internal water-extractor + pure-water cultivator exist (`blast-3`, etc.), dock a compact
    // pulse-conduit wet panel flush alongside `overallBest` and bridge its output into Vault!
    if (wetCons.length && wetExtr.length) {
      const culStage = wetCons[0], extrStage = wetExtr[0];
      const nCul = culStage.count, nExtr = extrStage.count, wetBlocks = nCul + nExtr;
      const inPort = overallBest.ports.items[wetOutRes]?.[0];
      if (!inPort || overallBest.ports.items[wetOutRes].length !== 1) return null;
      const needPhaseW = wetOutRate > BUS_MAX + 1e-9;
      for (const tryPhaseBr of (needPhaseW ? [true] : [false, true])) {
        const wBridge = tryPhaseBr ? PHASE : SERPULO_BRIDGE, wMaxD = tryPhaseBr ? 12 : 4;
        // Put cultivators first along TOP row (`slots[0..colsW-1]`) evenly spaced so all cultivators sit at `y=6` (`SERPULO_BRIDGE` maxD=4)!
        const colsW = Math.ceil(wetBlocks / 2), twoRowW = wetBlocks > colsW;
        const kindList = Array(wetBlocks).fill(extrStage);
        if (nCul <= colsW) {
          const spanCols = twoRowW ? Math.max(nCul, wetBlocks - colsW) : colsW;
          for (let ci = 0; ci < nCul; ci++) kindList[Math.min(colsW - 1, Math.floor((ci + 0.5) * spanCols / nCul))] = culStage;
        } else {
          for (let ci = 0; ci < nCul; ci++) kindList[Math.min(wetBlocks - 1, Math.floor((ci + 0.5) * wetBlocks / nCul))] = culStage;
        }
        const needCorr = twoRowW && !tryPhaseBr && nCul > colsW;
        const panelW = colsW * 2 + (needCorr ? 1 : 0);
        const spineY = twoRowW ? 3 : 0;
        const wTiles = [], wConsumers = [], slots = [];
        for (let i = 0; i < colsW; i++) slots.push([i * 2, twoRowW ? 4 : 1]);
        if (twoRowW) for (let i = 0; i < wetBlocks - colsW; i++) slots.push([i * 2, 1]);
        const culCoords = [];
        kindList.forEach((st, idx) => {
          const [bx, by] = slots[idx];
          const t = { block: st.block, x: bx, y: by, rot: 0, config: null, size: 2 };
          wTiles.push(t);
          wConsumers.push(t);
          if (st === culStage) culCoords.push([bx, by]);
        });
        const minSpineX = Math.min(...slots.map(([sx]) => sx)), maxSpineX = Math.max(...slots.map(([sx]) => sx)) + 1;
        for (let sx = minSpineX; sx <= maxSpineX; sx++) {
          wTiles.push({ block: 'liquid-router', x: sx, y: spineY, rot: 0, config: null, size: 1 });
        }
        let panelH = twoRowW ? 7 : 4;
        const inTile = overallBest.tiles.find(t => t.x === inPort.at[0] && t.y === inPort.at[1]);
        if (!inTile) continue;
        const fDir = sides.indexOf(inPort.from), [fdx, fdy] = dirs[fDir];
        // Collect external dry port cells that must stay unobstructed when docking wet panel
        const dryExtCells = [];
        for (const [r, ps] of Object.entries(overallBest.ports.items)) if (r !== wetOutRes) {
          for (const p of ps) { const fd = sides.indexOf(p.from); if (fd >= 0) dryExtCells.push([p.at[0] + dirs[fd][0], p.at[1] + dirs[fd][1]]); }
        }
        for (const p of Object.values(overallBest.ports.products)) for (const o of p.outlets ?? [p]) {
          const sd = sides.indexOf(o.side); if (sd >= 0) dryExtCells.push([o.at[0] + dirs[sd][0], o.at[1] + dirs[sd][1]]);
        }
        const sideBlocked = (wx, wy, wSz, dockOx0, dockOy0) => {
          for (const [ex, ey] of dryExtCells) {
            if (ex >= dockOx0 + wx && ex < dockOx0 + wx + wSz && ey >= dockOy0 + wy && ey < dockOy0 + wy + wSz) return true;
          }
          return false;
        };
        const baseOx0 = fdx === -1 ? -panelW - 1 : fdx === 1 ? overallBest.width + 1 : 0;
        const baseOy0 = fdy === -1 ? -panelH - 1 : fdy === 1 ? overallBest.height + 1 : inPort.at[1] - 1;
        const allWNodes = [];
        let uncovW = [...wConsumers];
        if (panelW <= 14 && wConsumers.length <= 13 && !sideBlocked(panelW, 0, 2, baseOx0, baseOy0)) {
          const nd = { block: 'power-node-large', x: panelW, y: 0, rot: 0, config: { links: wConsumers.map(c => [c.x - panelW, c.y]) }, size: 2 };
          wTiles.push(nd); allWNodes.push(nd); uncovW = [];
        } else {
          const baseX = Math.max(0, Math.floor(panelW / 2) - (wConsumers.length > 11 ? 2 : 1));
          for (let pRound = 0; pRound < 3 && uncovW.length; pRound++) {
            const px = baseX + pRound * 2, py = panelH;
            const hits = uncovW.filter(c => Math.hypot(c.x + 0.5 - (px + 0.5), c.y + 0.5 - (py + 0.5)) <= 14.5).slice(0, 11);
            if (!hits.length) continue;
            const nd = { block: 'power-node-large', x: px, y: py, rot: 0, config: { links: hits.map(c => [c.x - px, c.y - py]) }, size: 2 };
            if (allWNodes.length) {
              const prev = allWNodes.at(-1);
              prev.config.links.push([px - prev.x, py - prev.y]);
              nd.config.links.push([prev.x - px, prev.y - py]);
            }
            wTiles.push(nd); allWNodes.push(nd);
            const hSet = new Set(hits);
            uncovW = uncovW.filter(c => !hSet.has(c));
          }
          if (allWNodes.length) panelH += 2;
        }
        if (uncovW.length || !allWNodes.length) continue;
        const wActualW = Math.max(...wTiles.map(t => t.x + (t.size ?? 1)), panelW);
        const dockOx = fdx === -1 ? -wActualW - 1 : fdx === 1 ? overallBest.width + 1 : 0;
        const dockOy = fdy === -1 ? -panelH - 1 : fdy === 1 ? overallBest.height + 1 : inPort.at[1] - 1;
        if (allWNodes.some(nd => sideBlocked(nd.x, nd.y, 2, dockOx, dockOy))) continue;
        const minX = Math.min(0, dockOx), minY = Math.min(0, dockOy);
        const totalW = Math.max(overallBest.width, dockOx + wActualW) - minX, totalH = Math.max(overallBest.height, dockOy + panelH) - minY;
        if (Math.max(totalW, totalH) > SCHEM_MAX) continue;
        const merged = [], occ = new Map(), pNodes = [], drySet = new Set();
        let inTarget = null, dryRoot = null;
        for (const t of overallBest.tiles) {
          const c = cloneTile(t, { x: t.x - minX, y: t.y - minY, config: t.config?.links ? { links: [...t.config.links] } : t.config });
          merged.push(c);
          if (t !== inTile && t.block !== 'vault' && t.block !== 'container' && !/power-node/.test(t.block)) drySet.add(c);
          if (t === inTile) inTarget = c;
          if (overallBest.ports.node && t.x === overallBest.ports.node[0] && t.y === overallBest.ports.node[1]) dryRoot = c;
        }
        for (const t of wTiles) {
          const c = cloneTile(t, { x: t.x + dockOx - minX, y: t.y + dockOy - minY, config: t.config?.links ? { links: [...t.config.links] } : t.config });
          merged.push(c);
          if (t === allWNodes[0]) pNodes.push(c);
        }
        if (dryRoot) pNodes.unshift(dryRoot);
        for (const t of merged) { const off = Math.floor((t.size - 1) / 2); for (let dx = 0; dx < t.size; dx++) for (let dy = 0; dy < t.size; dy++) occ.set(key(t.x + dx - off, t.y + dy - off), t); }
        const dryExtMergedSet = new Set(dryExtCells.map(([ex, ey]) => key(ex - minX, ey - minY)));
        const wetBridgeFree = (x, y) => {
          if (occ.has(key(x, y)) || dryExtMergedSet.has(key(x, y))) return false;
          // Do not place wet relay bridges adjacent to dry crafters/unloaders/bridges (prevents item contamination like blast-0.75)
          return !dirs.some(([dx, dy]) => drySet.has(occ.get(key(x + dx, y + dy))));
        };
        let okW = true;
        if (inTarget.block !== wBridge) {
          if (inTarget.block === 'conveyor' || inTarget.block === 'titanium-conveyor') {
            const touchVault = dirs.some(([dx, dy]) => { const b = occ.get(key(inTarget.x + dx, inTarget.y + dy)); return b && (b.block === 'vault' || b.block === 'container'); });
            if (!touchVault) okW = false;
            else inTarget.block = wBridge;
          } else if (inTarget.config?.point && wBridge === SERPULO_BRIDGE) okW = false;
          else inTarget.block = wBridge;
        }
        if (!okW) continue;
        let prevCol = null;
        for (const [cx, cy] of culCoords) {
          const ax = cx + dockOx - minX, ay = cy + dockOy - minY;
          const candY = ay >= spineY + dockOy - minY ? ay + 2 : ay - 1;
          if (candY < 0 || candY >= totalH || !wetBridgeFree(ax, candY)) { okW = false; break; }
          const bt = tagRate({ block: wBridge, x: ax, y: candY, rot: 0, config: null, size: 1 }, wetOutRate);
          occ.set(key(ax, candY), bt);
          merged.push(bt);
          if (bt.block === PHASE) allWNodes[0].config.links.push([bt.x - allWNodes[0].x, bt.y - allWNodes[0].y]);
          if (prevCol) {
            if (Math.abs(bt.x - prevCol.x) + Math.abs(bt.y - prevCol.y) <= wMaxD && (bt.x === prevCol.x || bt.y === prevCol.y)) {
              prevCol.config = { point: [bt.x - prevCol.x, bt.y - prevCol.y] };
            } else {
              const q = [{ x: prevCol.x, y: prevCol.y, prev: null, hops: 0 }], seenC = new Set([key(prevCol.x, prevCol.y)]);
              let path = null;
              for (let qi = 0; qi < q.length && !path; qi++) {
                const cur = q[qi];
                if (cur.hops >= 5) continue;
                for (const [dx, dy] of dirs) for (let d = wMaxD; d >= 1 && !path; d--) {
                  const nx = cur.x + dx * d, ny = cur.y + dy * d;
                  if (nx === bt.x && ny === bt.y) { path = []; for (let p = cur; p; p = p.prev) path.push(p); path.reverse(); break; }
                  if (nx < 0 || ny < 0 || nx >= totalW || ny >= totalH || !wetBridgeFree(nx, ny) || seenC.has(key(nx, ny))) continue;
                  seenC.add(key(nx, ny)); q.push({ x: nx, y: ny, prev: cur, hops: cur.hops + 1 });
                }
              }
              if (!path) { okW = false; break; }
              let pPrev = prevCol;
              for (const step of path.slice(1)) {
                const rt = tagRate({ block: wBridge, x: step.x, y: step.y, rot: 0, config: null, size: 1 }, wetOutRate);
                pPrev.config = { point: [rt.x - pPrev.x, rt.y - pPrev.y] };
                occ.set(key(rt.x, rt.y), rt); merged.push(rt); pPrev = rt;
              }
              pPrev.config = { point: [bt.x - pPrev.x, bt.y - pPrev.y] };
            }
          }
          prevCol = bt;
        }
        if (!okW) continue;
        if (prevCol) {
          const q = [{ x: prevCol.x, y: prevCol.y, prev: null, hops: 0 }], seenR = new Set([key(prevCol.x, prevCol.y)]);
          let path = null;
          for (let qi = 0; qi < q.length && !path; qi++) {
            const cur = q[qi];
            if (cur.hops >= 5) continue;
            for (const [dx, dy] of dirs) for (let d = wMaxD; d >= 1 && !path; d--) {
              const nx = cur.x + dx * d, ny = cur.y + dy * d;
              if (nx === inTarget.x && ny === inTarget.y) { path = []; for (let p = cur; p; p = p.prev) path.push(p); path.reverse(); break; }
              if (nx < 0 || ny < 0 || nx >= totalW || ny >= totalH || !wetBridgeFree(nx, ny) || seenR.has(key(nx, ny))) continue;
              seenR.add(key(nx, ny)); q.push({ x: nx, y: ny, prev: cur, hops: cur.hops + 1 });
            }
          }
          if (!path) continue;
          let pPrev = prevCol;
          for (const step of path.slice(1)) {
            const rt = tagRate({ block: wBridge, x: step.x, y: step.y, rot: 0, config: null, size: 1 }, wetOutRate);
            pPrev.config = { point: [rt.x - pPrev.x, rt.y - pPrev.y] };
            occ.set(key(rt.x, rt.y), rt); merged.push(rt); pPrev = rt;
          }
          pPrev.config = { point: [inTarget.x - pPrev.x, inTarget.y - pPrev.y] };
        }
        if (!linkPowerGrids(merged, occ, pNodes, totalW, totalH)) continue;
        // Connect any wet PHASE conveyor tiles (inTarget, bt, rt) to a power node within range with free capacity
        const wetPhases = merged.filter(t => t.block === PHASE && !merged.some(n => /power-node/.test(n.block) && n.config?.links?.some(([dx, dy]) => n.x + dx === t.x && n.y + dy === t.y)));
        let phPwrOk = true;
        for (const wp of wetPhases) {
          const allPNodes = merged.filter(n => /power-node/.test(n.block));
          const host = allPNodes.find(n => {
            const maxN = n.block === 'power-node-large' ? 14 : 9, rad = n.block === 'power-node-large' ? 14.8 : 5.8;
            return (n.config?.links?.length ?? 0) < maxN && Math.hypot(wp.x - n.x, wp.y - n.y) <= rad;
          });
          if (!host) { phPwrOk = false; break; }
          host.config.links.push([wp.x - host.x, wp.y - host.y]);
        }
        if (!phPwrOk) continue;
        const itemsW = {};
        for (const [r, ps] of Object.entries(overallBest.ports.items)) if (r !== wetOutRes) {
          for (const p of ps) append(itemsW, r, { ...p, at: [p.at[0] - minX, p.at[1] - minY] });
        }
        const prodsW = Object.fromEntries(Object.entries(overallBest.ports.products).map(([k, p]) => [k, {
          ...p, at: [p.at[0] - minX, p.at[1] - minY], mark: [p.mark[0] - minX, p.mark[1] - minY],
          ...(p.outlets ? { outlets: p.outlets.map(o => ({ ...o, at: [o.at[0] - minX, o.at[1] - minY], mark: [o.mark[0] - minX, o.mark[1] - minY] })) } : {})
        }]));
        if (!phaseRaysValid(merged, itemsW, prodsW, totalW, totalH)) continue;
        let odW = null;
        if (overallBest.ports.overdrive) {
          const odAt = overallBest.ports.overdrive.at.map(([x, y]) => [x - minX, y - minY]);
          const odOff = (overdrive.size - 1) / 2 - lo(overdrive.size);
          const wetPts = wConsumers.map(t => [t.x + dockOx - minX, t.y + dockOy - minY]);
          if (!wetPts.every(([wx, wy]) => odAt.some(([ox, oy]) => Math.hypot((ox + odOff) - (wx + 0.5), (oy + odOff) - (wy + 0.5)) <= overdrive.range - 0.25))) continue;
          odW = {
            ...overallBest.ports.overdrive,
            at: odAt,
            feeds: overallBest.ports.overdrive.feeds.map(fs => fs.map(([x, y]) => [x - minX, y - minY])),
            targets: [...overallBest.ports.overdrive.targets.map(([x, y]) => [x - minX, y - minY]), ...wetPts]
          };
        }
        return {
          tiles: merged, width: totalW, height: totalH, phase: merged.some(t => t.block === PHASE),
          ports: {
            items: itemsW, products: prodsW, excess: null,
            node: pNodes[0] ? [pNodes[0].x, pNodes[0].y] : null,
            powered: [...overallBest.ports.powered.map(([x, y]) => [x - minX, y - minY]), ...wConsumers.map(t => [t.x + dockOx - minX, t.y + dockOy - minY])],
            ...(odW ? { overdrive: odW } : {}),
            liquids: {}, byproducts: [], seeds: []
          }
        };
      }
      return null;
    }

    return overallBest;
  }

  // Stock Serpulo payload lanes. Build from the mouths back: all exits are
  // on an outside face, and every new branch starts with a full 3x3 throat.
  function unitTreePack(fed) {
    if (fed.why || keys(fed.products).length !== 1) return;
    const [res] = keys(fed.products), product = fed.products[res];
    const chain = fed.stages.at(-1)?.lane;
    if (!chain || product.kind !== 'unit' || fed.stages.some(s => s.needsErekir || s.generation || s.random)) return;
    // These panels assume the stock chain, including external oil and
    // cryofluid. Never substitute a bank for an imported intermediate.
    const upgrades = ['additive-reconstructor', 'multiplicative-reconstructor', 'exponential-reconstructor', 'tetrative-reconstructor'];
    if (!['ground-factory', 'air-factory', 'naval-factory'].includes(chain[0].block) ||
        chain.some((s, i) => s.needsErekir || i && s.block !== upgrades[i - 1])) return;
    const stock = fed.stages.slice(0, -1).map(s => s.block).sort().join();
    const count = s => Math.ceil(product.rate / unitCapacity(s) - 1e-9);
    const n = count(chain[0]);
    const tiles = [], occ = new Set(), powered = [], outlets = [];
    const items = {}, liquids = {};
    const xy = t => [t.x, t.y];
    const cell = (x, y) => x + y * SCHEM_MAX;
    let width = 0, height = 0, valid = true;
    // Coordinates here refer to the lower left, not the tile anchor.
    const put = (block, x, y, size = 1, rot = 0, config = null, power = false) => {
      for (let i = x; i < x + size; i++)
        for (let j = y; j < y + size; j++) {
          if (occ.has(cell(i, j)) || i < 0 || j < 0) valid = false;
          occ.add(cell(i, j));
        }
      width = Math.max(width, x + size);
      height = Math.max(height, y + size);
      const a = Math.floor((size - 1) / 2);
      const t = { block, x: x + a, y: y + a, size, rot, config };
      tiles.push(t);
      if (power) powered.push(t);
      return t;
    };
    const machine = (block, x, y) => put(block, x, y, block === 'surge-smelter' ? 3 : 2, 0, null, block !== 'graphite-press');
    const unload = (x, y, item) => put('unloader', x, y, 1, 0, item ? { item } : null);
    const unit = (i, x, y, rot = U) => {
      const s = chain[i], t = put(s.block, x, y, s.size, rot, s.unitConfig ? { unit: s.unitConfig } : null, true);
      if (i === chain.length - 1) {
        const a = (s.size - 1) / 2;
        outlets.push({ ...product, at: xy(t), side: sides[rot], mark: [t.x + a * dirs[rot][0], t.y + a * dirs[rot][1]] });
      }
      return t;
    };

    const inlet = (res, rate, x, y, rot = U) => {
      const t = put(beltFor(rate), x, y, 1, rot);
      append(items, res, { at: xy(t), rate, from: sides[(rot + 2) % 4], block: t.block });
    };
    const route = (points, speed = 0, raw) => {
      const phase =
        speed > BUS_MAX || points.some(([x, y], i) => i && Math.abs(x - points[i - 1][0]) + Math.abs(y - points[i - 1][1]) > 4);
      for (const [i, [x, y]] of points.entries()) {
        const p = points[i + 1], config = p ? { point: [p[0] - x, p[1] - y] } : null;
        const t = tagRate(put(phase ? PHASE : SERPULO_BRIDGE, x, y, 1, U, config, phase), speed);
        if (!i && raw) append(items, raw, { at: [x, y], rate: speed, from: 'south', block: t.block });
      }
    };

    if (chain.length === 1 && chain[0].unitConfig === 'dagger' && stock === 'silicon-smelter' && n <= 16) {
      // A single unloader between a pair compares the two inventories.
      // Independent unloaders would let the first factory take both feeds.
      for (let i = 0; i < n; i += 2) {
        const x = i * 4, share = Math.min(2, n - i) / n;
        unit(0, x, 0, 3);
        if (i + 1 < n) unit(0, x + 4, 0, 3);
        unload(x + 3, 2);
        put('container', x + 2, 3, 2);
        inlet('lead', fed.raw.lead * share, x + 2, 5, 3);
        machine('silicon-smelter', x + 4, 3);
        inlet('sand', fed.raw.sand * share, x + 4, 5, 3);
        inlet('coal', fed.raw.coal * share, x + 5, 5, 3);
      }
    } else if (chain.length === 2 && ['poly', 'horizon'].includes(res) && stock === 'graphite-press,silicon-smelter') {
      // The graphite presses flank the output store. Short bridges take
      // coal past the silicon smelters without collecting their output.
      if (res === 'poly') {
        // Reserve a 45 s batch window for Mono plus the handoff to Poly.
        // Mirror a second shelf around a two-tile inlet aisle if necessary.
        const lanes = Math.max(n, Math.ceil(product.rate * 45 - 1e-9));
        if (lanes > 20 || fed.stages.find(s => s.out === 'graphite').run > 2 * lanes + 1e-9) return;
        const columns = lanes > 10 ? Math.ceil(lanes / 2) : lanes;
        for (let i = 0; i < lanes; i++) {
          const x = (i % columns) * 6, flip = i >= columns;
          const y = (row, size = 1) => (flip ? 13 - row - size : row + (lanes > columns ? 15 : 0));
          const dir = flip ? 3 : U;
          put('container', x + 2, y(1, 2), 2);
          inlet('coal', fed.raw.coal / lanes, x + 2, y(0), dir);
          inlet('sand', fed.raw.sand / lanes, x + 3, y(0), dir);
          if (lanes > columns) for (const dx of [2, 3]) occ.add(cell(x + dx, y(-1)));
          for (const dx of [0, 5]) {
            const left = dx === 0;
            unload(x + (left ? 1 : 4), y(1), 'coal');
            route([[x + dx, y(1)], [x + dx, y(5)]]);
            machine('graphite-press', x + (left ? 0 : 4), y(6, 2));
            machine('silicon-smelter', x + (left ? 1 : 3), y(4, 2));
            unload(x + (left ? 2 : 3), y(3));
            unload(x + (left ? 2 : 3), y(8));
          }
          put('container', x + 2, y(6, 2), 2);
          unit(0, x, y(9, 3), R);
          unit(1, x + 3, y(9, 3), dir);
          inlet('lead', fed.raw.lead / lanes, x, y(12), flip ? U : 3);
        }
      } else {
        const lanes = Math.max(n, Math.ceil(fed.stages.find(s => s.out === 'silicon').run / 2 - 1e-9));
        if (lanes > 8 || fed.stages.find(s => s.out === 'graphite').run > 3 * lanes + 1e-9) return;
        for (let i = 0; i < lanes; i++) {
          const x = 8 * i;
          put('vault', x + 2, 1, 3);
          inlet('coal', fed.raw.coal / lanes, x + 2, 0);
          inlet('sand', fed.raw.sand / lanes, x + 4, 0);

          machine('silicon-smelter', x + 2, 5);
          machine('silicon-smelter', x + 4, 5);
          unload(x + 2, 4);
          unload(x + 4, 4);
          unload(x + 1, 2, 'coal');
          unload(x + 5, 2, 'coal');
          route([[x, 2], [x, 5]]);
          machine('graphite-press', x, 6);
          unload(x, 8, 'coal');
          machine('graphite-press', x, 9);
          route([[x + 6, 2], [x + 6, 6]]);
          machine('graphite-press', x + 5, 7);
          put('vault', x + 2, 7, 3);
          unload(x + 2, 10);
          unload(x + 3, 10);
          unit(0, x, 11, R);
          unit(1, x + 3, 11);
        }
      }
    } else if (
      chain.length === 3 &&
      res === 'fortress' &&
      count(chain[2]) === 2 && product.rate <= 1 / 30 + 1e-9 &&
      n === 1 &&
      stock === 'graphite-press,kiln,silicon-smelter'
    ) {
      // One starter chain supplies two outward-facing T3s. Their separate
      // titanium feeds meter the branches; allow the starter a batch reserve.
      const r = product.rate;
      unit(0, 7, 2);
      unit(1, 7, 5);
      put('payload-router', 7, 8, 3);
      put('vault', 3, 3, 3);
      unload(6, 4);
      unload(6, 5);
      inlet('lead', r * 12, 7, 1);
      for (const x of [2, 4]) {
        machine('silicon-smelter', x, 1);
        inlet('coal', r * 40, x, 0);
        inlet('sand', r * 80, x + 1, 0);
      }
      for (const y of [3, 5]) {
        machine('graphite-press', 1, y);
        inlet('coal', r * 40, 0, y, R);
      }
      for (const right of [false, true]) {
        unit(2, right ? 10 : 2, 7, right ? R : L);
        const x = right ? 12 : 1, k = right ? 10 : 5;
        machine('kiln', k, 12);
        inlet('sand', r * 20, k, 14, 3);
        inlet('lead', r * 20, k + 1, 14, 3);
        put('container', x + 1, 15, 2);
        for (const i of [0, 1]) {
          machine('silicon-smelter', x + 2 * i, 12);
          unload(x + 1 + i, 14);
        }
        inlet('coal', r * 65, x + 1, 17, 3);
        inlet('sand', r * 130, x + 2, 17, 3);
      }
      inlet('titanium', r * 40, 10, 6);
      route([[6, 0], [6, 6]], r * 40, 'titanium');
    } else {
      // Keep the narrow lower tiers separate from the five wide banks:
      // route their pickups first, then the raw feeds, then the collectors.
      const banks = [], starters = [], raws = [];
      let jobs = banks;
      const raw = (to, item, speed) => raws.push({ to, item, speed });
      const send = (from, to, item) => jobs.push({ from, to, item });
      const cold = (x, y, rot, rate, liquid) => {
        put('pulse-conduit', x, y, 1, rot);
        append(liquids, liquid, { at: [x, y], from: sides[(rot + 2) % 4], block: 'pulse-conduit', rate });
      };
      // One oil manifold serves both sides. Each titanium inlet feeds
      // the first compressor, then filtered unloaders balance its column.
      const compressors = (x, second) => {
        cold(x + 5, 0, U, 90, 'oil');
        for (let y = 1; y <= 7; y++) put('liquid-router', x + 5, y);
        return [3, second].map((n, i) => {
          const dx = x + (i ? 6 : 3);
          inlet('titanium', n * 2, dx, 0);
          return Array.from({length: n}, (_, k) => {
            const t = machine('plastanium-compressor', dx, 1 + k * 3);
            if (k) unload(dx, 3 * k, 'titanium');
            return t;
          });
        });
      };
      const trunk = (y, reach, tap) => {
        for (let i = -reach; i <= reach; i++) {
          const turn = i === 0 || Math.abs(i) === reach;
          put(tap(Math.abs(i)) ? 'payload-router' : 'payload-conveyor', 28 + 3 * i, y, 3, turn ? U : i < 0 ? L : R);
        }
      };
      if (
        chain.length === 5 &&
        count(chain[4]) === 5 &&
        Math.abs(product.rate * 60 - 1) < 1e-8 &&
        ['reign', 'corvus', 'toxopid', 'eclipse', 'oct', 'omura', 'navanax'].includes(res) &&
        stock === 'graphite-press,kiln,phase-weaver,plastanium-compressor,silicon-smelter,surge-smelter'
      ) {
        // Only these T4 payloads fit the router's three-tile limit. Use
        // two paired branches and a direct middle one. A third exponential
        // avoids starving the fifth output during the first 600 seconds.
        const split = ['scepter', 'arkyid', 'vela'].includes(chain[3].out);
        const branches = new Map();
        for (let j = 0; j < 5; j++) {
          const x = 12 * j;
          const shared = split && j !== 2;
          const tx = shared ? (j < 2 ? 11 : 47) : x + 5;
          const t5 = unit(4, x + 1, 54);
          if (!branches.has(tx)) {
            const t4 = unit(3, tx - 3, 47);
            branches.set(tx, t4);
            raw(t4, 'titanium', shared ? 7 : 5);
            if (shared) put('payload-router', tx - 1, 54, 3);
          }
          const t4 = branches.get(tx);
          const shortRiser = shared && (j === 0 || j === 3);
          cold(x + (shared ? 11 : 10), 62, 3, shortRiser ? 210 : 270, 'cryofluid');
          if (shared) put('liquid-router', x + 10, 61);
          for (let y = 61; y >= (shortRiser ? 58 : 53); y--) put('liquid-router', x + (shared ? 11 : 10), y);
          if (!shortRiser) {
            for (let dx = shared ? 10 : 9; dx >= (shared ? 3 : 9); dx--) put('liquid-router', x + dx, 53);
            if (!shared) put('liquid-router', x + 9, 52);
          }
          const [lower, upper] = compressors(x, 2);
          send(lower, t4, 'plastanium');
          send(upper, t5, 'plastanium');
          // Pair one surge bank and one phase-weaver bank per T5. Copper
          // and thorium limit the output to 500 and 350 per 300 s; the
          // other feeds include capacity to fill the initial buffers.
          const bank = put('vault', x + 4, 13, 3);
          const surge = put('vault', x + 4, 23, 3);
          const silicon = put('vault', x + 4, 29, 3);
          const smelt = [], weave = [], alloy = [];
          for (let d of [-1, 1]) {
            const a = x + (d < 0 ? 1 : 8), seam = x + 5 + d * 2;
            const si = [];
            for (const y of [12, 15]) {
              smelt.push(machine('silicon-smelter', a, y));
              unload(seam, y === 12 ? 13 : 15);
              si.push(machine('silicon-smelter', a, y + 16));
              unload(seam, y === 12 ? 29 : 31);
            }
            const col = x + (d < 0 ? 3 : 6);
            weave.push(machine('phase-weaver', col, 10));
            unload(col + (d < 0 ? 1 : 0), 12);
            if (d < 0) {
              weave.push(machine('phase-weaver', col, 17));
              unload(x + 4, 16);
            }
            si.push(machine('silicon-smelter', col, d < 0 ? 26 : 33));
            unload(col + (d < 0 ? 1 : 0), d < 0 ? 28 : 32);
            send(si, d < 0 ? t4 : t5, 'silicon');
            alloy.push(machine('surge-smelter', x + (d < 0 ? 0 : 8), 23));
            unload(seam, 23);
            unload(seam, 25);
          }
          alloy.push(machine('surge-smelter', x + 4, 19));
          unload(x + 4, 22);
          unload(x + 6, 22);
          send(smelt, surge, 'silicon');
          send(weave, t5, 'phase-fabric');
          send(alloy, t5, 'surge-alloy');
          raw(bank, 'coal', 6);
          raw(bank, 'thorium', 14 / 3);
          raw(bank, 'sand', 71 / 3);
          raw(surge, 'copper', 5);
          raw(surge, 'lead', 7);
          raw(surge, 'titanium', 3.5);
          raw(silicon, 'coal', 9);
          raw(silicon, 'sand', 18);
        }
        // A trunk with two lateral arms. Each tap has a conveyor between it
        // and the next router, so it cannot return a payload to its sender.
        jobs = starters;
        trunk(44, split ? 6 : 8, i => !i || !split && i === 4);
        unit(0, 20, 39, R);
        const u1 = unit(1, 23, 39, R), u2 = unit(2, 26, 39);
        const lower = put('vault', 16, 39, 3);
        unload(19, 40);
        const m0 = machine('silicon-smelter', 16, 37);
        raw(m0, 'coal', 1.5);
        raw(m0, 'sand', 3);
        for (const k of keys(chain[0].inputs)) if (k !== 'silicon' && k !== 'metaglass') raw(lower, k, chain[0].unitConfig === 'nova' ? 2 : 1);
        if (chain[0].unitConfig === 'nova') {
          const sm = machine('silicon-smelter', 14, 39);
          raw(sm, 'coal', 1.5);
          raw(sm, 'sand', 3);
        }
        const extra = put('vault', 35, 39, 3);
        raw(extra, 'coal', 9);
        raw(extra, 'sand', 13);
        raw(extra, 'lead', 2);
        const front = [];
        for (const dx of [32, 39]) {
          for (const y of [38, 41]) {
            front.push(machine('silicon-smelter', dx, y));
            unload(dx === 32 ? 34 : 38, y === 38 ? 39 : 41);
          }
        }
        const press = [];
        for (let k = 0; k < 2; k++) {
          press.push(machine('graphite-press', 12 + 2 * k, 36));
          raw(press[k], 'coal', 4 / 3);
        }
        send(press, u1, 'graphite');
        send([front.pop()], u1, 'silicon');
        send(front, u2, 'silicon');
        const kiln = machine('kiln', 35, 36);
        unload(35, 38);
        send([kiln], u2, 'metaglass');
        raw(u2, 'titanium', 2.7);
        // Risso's 45 s build is too slow to prime both arms alone.
        if (chain[0].inputs.metaglass) {
          const k = machine('kiln', 14, 39);
          raw(k, 'sand', 2);
          raw(k, 'lead', 2);
          unit(0, 23, 36);
          const more = machine('silicon-smelter', 21, 36), glass = machine('kiln', 24, 34);
          raw(more, 'sand', 3);
          raw(more, 'coal', 1.5);
          raw(glass, 'sand', 2);
          raw(glass, 'lead', 2);
        }
      } else if (
        chain.length === 4 &&
        count(chain[3]) === 5 &&
        Math.abs(product.rate * 90 - 4) < 1e-8 &&
        ['scepter', 'arkyid', 'antumbra', 'quad', 'vela', 'aegires', 'sei'].includes(res) &&
        stock === 'graphite-press,kiln,plastanium-compressor,silicon-smelter'
      ) {
        for (let i = 0; i < 5; i++) {
          const x = i * 12;
          const t4 = unit(3, x + 2, 32);
          cold(x + 9, 38, 3, 68, 'cryofluid');
          put('liquid-router', x + 9, 37);
          raw(t4, 'titanium', (product.rate * 750) / 5);
          send(compressors(x, 3).flat(), t4, 'plastanium');
          const si = [], hub = put('vault', x + 4, 12, 3);
          for (const d of [-1, 1]) {
            for (const y of [11, 14]) {
              si.push(machine('silicon-smelter', x + (d < 0 ? 1 : 8), y));
              unload(x + 5 + 2 * d, y === 11 ? 12 : 14);
            }
            si.push(machine('silicon-smelter', x + (d < 0 ? 3 : 6), d < 0 ? 9 : 16));
            unload(x + 5 + d, d < 0 ? 11 : 15);
          }
          send(si, t4, 'silicon');
          raw(hub, 'coal', 9);
          raw(hub, 'sand', 18);
        }
        jobs = starters;
        // Two multiplicatives flank the additive's router. Both arms of
        // the trunk can deliver into the middle exponential.
        trunk(29, 8, i => i === 4 || i === 1);
        // A single factory feeds the additive directly. Slower base units
        // need two or three faces of a common payload conveyor instead.
        const siliconFor = (x, y) => {
          const sm = machine('silicon-smelter', x, y);
          raw(sm, 'coal', 1.5);
          raw(sm, 'sand', 3);
        };
        if (n === 1) {
          unit(0, 28, 19);
          const lower = put('vault', 24, 19, 3);
          unload(27, 20);
          for (const k of keys(chain[0].inputs)) if (k !== 'silicon') raw(lower, k, 1);
          if (res === 'antumbra') siliconFor(24, 22);
          siliconFor(22, 19);
        } else {
          put('payload-conveyor', 28, 19, 3, U);
          const glassFor = (x, y) => {
            const k = machine('kiln', x, y);
            raw(k, 'lead', 2);
            raw(k, 'sand', 2);
            return k;
          };
          if (res === 'vela' || res === 'sei') {
            const extra = unit(0, 27, 16);
            siliconFor(25, 16);
            if (res === 'sei') send([glassFor(3, 19)], extra, 'metaglass');
            else {
              raw(extra, 'lead', 1);
              raw(extra, 'titanium', 1);
            }
          }
          for (const left of [true, false]) {
            unit(0, left ? 25 : 31, 19, left ? R : L);
            const hub = put('container', left ? 22 : 35, 19, 2);
            unload(left ? 24 : 34, 20);
            if (res === 'sei') glassFor(left ? 22 : 35, 21);
            else for (const k of keys(chain[0].inputs)) if (k !== 'silicon') raw(hub, k, 1);
            siliconFor(left ? 20 : 37, 19);
          }
        }
        const u1 = unit(1, 28, 22);
        put('payload-router', 28, 25, 3);
        const press = [], presses = res === 'scepter' || res === 'arkyid' ? 3 : 4;
        for (let k = 0; k < presses; k++) {
          press.push(machine('graphite-press', (n === 1 ? 31 : 6) + 2 * k, 19));
          raw(press[k], 'coal', 4 / 3);
        }
        send(press, u1, 'graphite');
        const addSi = [];
        for (const side of [-1, 1]) {
          const x = side < 0 ? 13 : 40;
          const u2 = unit(2, side < 0 ? 23 : 31, 24);
          const extra = put('vault', x + 3, 23, 3);
          raw(extra, 'coal', 8);
          raw(extra, 'sand', 16);
          raw(extra, 'lead', 2);
          const front = [];
          for (const dx of [0, 7])
            for (const y of [22, 25]) {
              front.push(machine('silicon-smelter', x + dx, y));
              unload(x + (dx ? 6 : 2), y === 22 ? 23 : 25);
            }
          addSi.push(front.pop());
          send(front, u2, 'silicon');
          const kiln = machine('kiln', x + 3, 20);
          unload(x + 3, 22);
          send([kiln], u2, 'metaglass');
          raw(u2, 'titanium', 2.7);
        }
        send(addSi, u1, 'silicon');
      } else return;
      if (!valid || !wireUnitBanks({ chain, fed, tiles, put, occ, cell, items, powered, starters, banks, raws })) return;
    }
    if (!outlets.length || !valid || width > SCHEM_MAX || height > SCHEM_MAX) return;
    for (const p of outlets) p.rate /= outlets.length;

    // Grow a single laser tree. Reserve two links on each node for neighbours.
    const nodes = [], left = new Set(powered);
    const dist = (a, b) => (a.x - b.x) ** 2 + (a.y - b.y) ** 2;
    while (left.size) {
      const t = left.values().next().value;
      let best, score = 0;
      for (let x = Math.max(0, t.x - RANGE); x <= Math.min(width - 1, t.x + RANGE); x++) {
        for (let y = Math.max(0, t.y - RANGE); y <= Math.min(height - 1, t.y + RANGE); y++) {
          if (occ.has(cell(x, y)) || dist(t, { x, y }) > RANGE ** 2) continue;
          const hits = [...left].filter(u => dist(u, { x, y }) <= RANGE ** 2).slice(0, MAX_LINKS - 2);
          const s = hits.length + 1 / (2 + dist({ x, y }, t));
          if (s > score) {
            score = s;
            best = { x, y, hits };
          }
        }
      }
      if (!best) return;
      const { x, y, hits } = best;
      nodes.push(put('power-node', x, y, 1, 0, { links: hits.map(u => [u.x - x, u.y - y]) }));
      for (const u of hits) left.delete(u);
    }
    nodes.sort((a, b) => a.y - b.y);
    const group = [nodes.shift()];
    const hasRoom = t => t.config.links.length < MAX_LINKS - (t === group[0] ? 1 : 0);
    while (nodes.length) {
      let best = Infinity, a, b;
      for (const u of group)
        if (hasRoom(u))
          for (const v of nodes)
            if (dist(u, v) < best) {
              a = u;
              b = v;
              best = dist(u, v);
            }
      if (!a) return;
      if (best > RANGE ** 2) {
        const queue = group.filter(hasRoom), seen = new Set();
        let mid;
        outer: for (let i = 0; i < queue.length; i++) {
          const t = queue[i];
          for (let x = Math.max(0, t.x - RANGE); x <= Math.min(width - 1, t.x + RANGE); x++)
            for (let y = Math.max(0, t.y - RANGE); y <= Math.min(height - 1, t.y + RANGE); y++) {
              if (occ.has(cell(x, y)) || seen.has(cell(x, y)) || dist(t, { x, y }) > RANGE ** 2) continue;
              seen.add(cell(x, y));
              const step = { x, y, first: t.first ?? { x, y, source: t } };
              if (nodes.some(n => dist(n, step) <= RANGE ** 2)) {
                mid = step.first;
                break outer;
              }
              queue.push(step);
            }
        }
        if (!mid) return;
        a = mid.source;
        b = put('power-node', mid.x, mid.y, 1, 0, { links: [] });
      } else nodes.splice(nodes.indexOf(b), 1);
      a.config.links.push([b.x - a.x, b.y - a.y]);
      b.config.links.push([a.x - b.x, a.y - b.y]);
      group.push(b);
    }
    return {
      tiles,
      width,
      height,
      phase: tiles.some(t => t.block === PHASE),
      ports: {
        items,
        liquids,
        products: { [res]: { ...outlets[0], rate: product.rate, outlets } },
        node: xy(group[0]),
        powered: powered.map(xy),
        excess: null,
        byproducts: [],
        seeds: []
      }
    };
  }

  function wireUnitBanks({ chain, fed, tiles, put, occ, cell, items, powered, starters, banks, raws }) {
    // Flat cell IDs keep the searches bounded by the board, independent
    // of recipe rate. Enumerate each receiver's perimeter only once.
    const W = 60, H = chain.length === 5 ? 63 : 39, N = W * H, stride = [1, W, -1, -W];
    const board = Array(N), locked = new Set();
    const id = (x, y) => x + y * W;
    const border = t => {
      const list = [], a = Math.floor((t.size - 1) / 2), x = t.x - a, y = t.y - a;
      for (let i = 0; i < t.size; i++) {
        if (x > 0) list.push(id(x - 1, y + i));
        if (y > 0) list.push(id(x + i, y - 1));
        if (x + t.size < W) list.push(id(x + t.size, y + i));
        if (y + t.size < H) list.push(id(x + i, y + t.size));
      }
      return list;
    };
    const mark = t => {
      const a = Math.floor((t.size - 1) / 2);
      for (let i = 0; i < t.size; i++)
        for (let j = 0; j < t.size; j++) {
          board[id(t.x - a + i, t.y - a + j)] = t;
        }
    };
    tiles.forEach(mark);
    const edge = [];
    for (let x = 0; x < W; x++) edge.push([x, U]);
    for (let y = 1; y < (chain.length === 5 ? 44 : 29); y++) edge.push([y * W, R], [y * W + W - 1, L]);
    const hazard = new Set(['unloader', ...fed.stages.filter(s => !s.unit).map(s => s.block)]);
    const adjacent = p => stride.map(d => board[p + d]).filter(Boolean);
    const order = [...starters, ...banks, ...raws];
    const sinks = new Set(order.map(j => j.to));
    // Keep at least one clear discharge face per demand before running
    // the first wire. A relay beside it could collect an unrelated item.
    const faces = new Map([...sinks].map(t => [t, border(t)]));
    for (const j of order) {
      const end = faces
        .get(j.to)
        .filter(p => !board[p] && !locked.has(p) && adjacent(p).every(t => !sinks.has(t) || t === j.to))
        .sort((a, b) => adjacent(a).length - adjacent(b).length || (j.from ? b - a : a - b))[0];
      if (end == null) return;
      locked.add(end);
    }
    // Each job is a directed bridge tree. Later sources may join an
    // existing segment but may not approach the outlet from its dump
    // side. Senders reject side-loads only on the face they point at.
    const wire = (job, cheap = false) => {
      const { from, to, item, speed } = job;
      const belts = [];
      const sources = new Set(from), goals = new Set();
      const terminals = faces
        .get(to)
        .filter(p => !board[p] && adjacent(p).every(t => !t.config?.point && (!sinks.has(t) || t === to)));
      if (!terminals.length) return false;
      const entry = new Map(edge.filter(([p]) => !board[p]));
      for (const src of from ?? [null]) {
        const prev = new Int16Array(N).fill(-1), q = [];
        const starts = src ? border(src) : entry.keys();
        const risky = p => locked.has(p) || terminals.includes(p) || (hazard.has(board[p]?.block) && !sources.has(board[p]));
        const can = p => !terminals.includes(p) && !locked.has(p) && stride.filter(k => risky(p + k)).length <= 1;
        for (const p of starts)
          if (!board[p] && can(p)) {
            prev[p] = p;
            q.push(p);
          }
        let finish = -1, end = -1;
        search: for (let i = 0; i < q.length; i++) {
          const p = q[i];
          for (const d of stride) {
            const max = d === 1 ? W - 1 - (p % W) : d === -1 ? p % W : d === W ? H - 1 - Math.floor(p / W) : Math.floor(p / W);
            if (stride.some(k => d !== k && risky(p + k))) continue;
            if (src && board[p + d] === src && prev[p] === p) continue;
            for (let j = Math.min(cheap ? 4 : 12, max); j >= 1; j--) {
              const next = p + d * j;
              if (
                (goals.has(next) && (board[next].config?.point || board[next - d] !== to)) ||
                (!goals.size && terminals.includes(next) && board[next - d] !== to)
              ) {
                finish = p;
                end = next;
                break search;
              }
              if (board[next] || prev[next] >= 0 || !can(next)) continue;
              prev[next] = p;
              q.push(next);
            }
          }
        }
        if (finish < 0) return false;
        const path = [end];
        for (let p = finish; ; p = prev[p]) {
          path.push(p);
          if (prev[p] === p) break;
        }
        path.reverse();
        for (let i = 0; i < path.length; i++) {
          const p = path[i];
          if (board[p]) break;
          const x = p % W, y = Math.floor(p / W), r = path[i + 1];
          const cfg = r == null ? null : { point: [(r % W) - x, Math.floor(r / W) - y] };
          const t = tagRate(put(cheap ? SERPULO_BRIDGE : PHASE, x, y, 1, entry.get(p) ?? U, cfg, !cheap), speed ?? BUS_MAX);
          board[p] = t;
          if (!cfg) locked.add(p);
          if (!src && !i) {
            const port = { rate: speed, block: t.block, at: [x, y], from: sides[(entry.get(p) + 2) % 4] };
            if (cheap) Object.assign(job.port, port);
            else {
              job.port = port;
              append(items, item, port);
            }
          }
          goals.add(p);
          belts.push(t);
        }
      }
      job.belts = belts;
      return true;
    };
    for (const job of [...starters, ...raws, ...banks]) if (!wire(job)) return;

    // Re-route whole low-rate trees with the shorter unpowered bridges.
    // Keep the first route unless every producer still reaches the sink.
    const removed = new Set();
    for (const job of order) {
      if (job.speed > BUS_MAX) continue;
      const before = job.belts, start = tiles.length;
      const clear = t => {
        board[id(t.x, t.y)] = null;
        occ.delete(cell(t.x, t.y));
      };
      before.forEach(clear);
      if (wire(job, true)) {
        for (const t of before) removed.add(t);
      } else {
        tiles.splice(start).forEach(clear);
        for (const t of before) {
          board[id(t.x, t.y)] = t;
          occ.add(cell(t.x, t.y));
        }
      }
    }
    for (const list of [tiles, powered]) for (let i = list.length - 1; i >= 0; i--) if (removed.has(list[i])) list.splice(i, 1);
    return true;
  }

  function factory(plan, { erekir = false, overdrive, noExcess = false, generation, gameVersion, combine = false, inputVault = false, wasmSeed = 0 } = {}) {
    const applyOptions = lay => {
      if (!lay) return lay;
      minimizePhases(lay, BUS_MAX);
      if (inputVault && !erekir) {
        const wrapped = attachInputVaults(lay);
        if (!wrapped) return null;
        return wrapped;
      }
      return lay;
    };
    const finalizeFactory = res => {
      if (!res || res.why) return res;
      if (res.lay) {
        if (res.copies === 1 || inputVault) {
          const next = applyOptions(res.lay);
          if (!next) return { why: 'input vault could not fit within the game\'s schematic size limit' };
          res.lay = next;
        } else {
          minimizePhases(res.lay, BUS_MAX / res.copies);
        }
        res.phase = res.lay.phase;
      }
      if (res.tileFallback?.lay) res.tileFallback.lay = applyOptions(res.tileFallback.lay) ?? res.tileFallback.lay;
      if (res.horizonTile) {
        const orig = res.horizonTile;
        res.horizonTile = () => {
          const r = orig();
          if (r?.lay) r.lay = applyOptions(r.lay) ?? r.lay;
          return r;
        };
      }
      return res;
    };
    return finalizeFactory(factoryCore(plan, { erekir, overdrive, noExcess, generation, gameVersion, combine, wasmSeed }));
  }

  function factoryCore(plan, { erekir = false, overdrive, noExcess = false, generation, gameVersion, combine = false, wasmSeed = 0 } = {}) {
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
    const internalLiquids = f => Object.entries(f.liquidRates).map(([k]) => {
      if (Object.hasOwn(f.liquids, k)) return [k, f.liquidOutputRates[k]];
      if (erekir) return [k, f.liquidInternalRates[k]];
      // On Serpulo, internal producer->consumer circuits above PIPE_MAX are split
      // into isolated <= PIPE_MAX sub-circuits during layout; only single-outlet
      // liquid exports and individual producer outputs remain capped at PIPE_MAX.
      return [k, Math.max(f.liquidExportRates[k] ?? 0, f.liquidMaxProducer[k] ?? 0)];
    });
    // External supplies and Serpulo internal producer->consumer networks can split
    // across isolated pipes during layout; only single-outlet exports and unsplittable
    // circuits limit the copy count.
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
      const mixed = stock === 'kiln,plastanium-compressor,silicon-arc-furnace';
      const ratio = plan.targets[lane.res] / lane.chain.at(-1).unitRate;
      let copies, profiles;
      if (tiers === four + ',tetrative-reconstructor' &&
          stock === 'graphite-press,kiln,phase-weaver,plastanium-compressor,silicon-smelter,surge-smelter' &&
          ['reign', 'toxopid', 'eclipse', 'corvus', 'oct', 'omura', 'navanax'].includes(lane.res)) {
        if (Math.abs(ratio - 1) < 1e-9) {
          copies = 2;
          profiles = [
            { fold: 21, unitTurn: 1, compactAcross: true },
            { fold: 24, unitTurn: 1, compactAcross: true },
            { fold: 26, unitTurn: 1, foldOrder: 1 },
            { fold: 28, unitTurn: 1, foldOrder: 2 },
            { fold: 35 }
          ];
        } else if (Math.abs(ratio - 4) < 1e-9) {
          copies = 5;
          profiles = [
            { fold: 21, unitTurn: 1, compactAcross: true },
            { fold: 24, unitTurn: 1, compactAcross: true },
            { fold: 25, unitTurn: 1, compactAcross: true },
            { fold: 26, unitTurn: 1, foldOrder: 1, compactAcross: true },
            { fold: 27, unitTurn: 1, foldOrder: 1, compactAcross: true },
            { fold: 28, unitTurn: 1, compactAcross: true },
            { fold: 30, unitTurn: 1, foldOrder: 1, compactAcross: true },
            { fold: 33, unitTurn: 1, compactAcross: true },
            { fold: 33, compactAcross: true }
          ];
        }
      } else if (tiers === four && (Math.abs(ratio - 4) < 1e-9 || Math.abs(ratio - (mixed ? 1.5 : 1)) < 1e-9) &&
          ['scepter', 'quad', 'vela', 'sei', 'antumbra', 'arkyid', 'aegires'].includes(lane.res) &&
          (mixed || stock === 'graphite-press,kiln,plastanium-compressor,silicon-smelter')) {
        copies = ratio < 2 ? 2 : 5;
        const width = mixed ? 24 : 27;
        profiles = [
          { fold: width, unitTurn: 1, foldOrder: 2, compactAcross: true },
          { fold: 19, unitTurn: 1, compactAcross: true },
          { fold: 20, unitTurn: 1, compactAcross: true },
          { fold: 22, unitTurn: 1, foldOrder: 1, compactAcross: true },
          { fold: 24, unitTurn: 1, foldOrder: 1, compactAcross: true },
          { fold: 27, unitTurn: 1 },
          { fold: 25 },
          { fold: 31 }
        ];
      }
      if (!profiles) return;
      if (tiers !== four) {
        const bay = { fold: 33, unitTurn: 1, compactAcross: true, bayFirst: true };
        profiles.unshift({ ...bay, splitBanks: true }, bay);
      }
      const fed = sized(copies);
      if (fed.why || !fed.unitFits || !pipesFit(fed) || fed.products[lane.res].atLeast ||
          keys(fed.liquids).sort().join() !== 'cryofluid,oil') return;
      // At lower mixed-rule rates keep an already viable two-copy bus:
      // its aligned west bank supports the shared, tiled export.
      if (mixed && copies === 2 && fed.stagedLoad <= BUS_MAX_PHASE + 1e-9) return;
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
        if (profile.bayFirst && profile.splitBanks && copies === 5) break;
        if (tiers === four && copies === 5 && lay.width * lay.height <= (mixed ? 575 : 675)) break;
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
      return { fed, lay, phase: true, copies, foldedFast: tiers !== four ||
        copies === 5 && (mixed || !['antumbra', 'aegires'].includes(lane.res)) };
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
      const profiles = [
        { fold: 33, unitTurn: 1, compactAcross: true, bayFirst: true, splitBanks: true },
        { fold: 33, unitTurn: 1, compactAcross: true, bayFirst: true },
        { fold: 36, unitTurn: 1, compactAcross: true, bayFirst: true, splitBanks: true },
        { fold: 38, unitTurn: 1, compactAcross: true, bayFirst: true, splitBanks: true },
        { fold: 40, unitTurn: 1, compactAcross: true, bayFirst: true, splitBanks: true },
        { fold: 30, unitTurn: 1, compactAcross: true, bayFirst: true, splitBanks: true },
        { fold: 28, unitTurn: 1, compactAcross: true, bayFirst: true, splitBanks: true },
        { fold: 26, unitTurn: 1, foldOrder: 1, compactAcross: true },
        { fold: 22, unitTurn: 1, compactAcross: true },
        { fold: 25, unitTurn: 1, compactAcross: true },
        { fold: 28, unitTurn: 1, foldOrder: 1, compactAcross: true },
        { fold: 32, unitTurn: 1, compactAcross: true },
        { fold: 36, unitTurn: 1, compactAcross: true },
        {}
      ];
      let lay;
      for (const profile of profiles) {
        let candidate;
        try {
          candidate = layout(fed.stages, { ...fed, overdrive, bankedLanes: true, compact: true, ...profile, credits: plan.credits });
        } catch (err) {
          if (!/^(no jam-free |no conduit route for |no room for |a power node cannot reach|power nodes could not be joined|invalid item bridge link|overdrive)/.test(err.message) &&
              !(overdrive && /within overdrive range/.test(err.message))) throw err;
          continue;
        }
        if (Math.max(candidate.width, candidate.height) > SCHEM_IMPORT_MAX) continue;
        const { items, liquids } = candidate.ports;
        const at = new Map(candidate.tiles.map(t => [`${t.x},${t.y}`, t]));
        let ok = !keys(fed.raw).some(res => !items[res]);
        for (const [res, ps] of Object.entries(items)) {
          if (!ok) break;
          if (sum(ps.map(p => p.rate)) + 1e-9 < (fed.raw[res] ?? 0) ||
              ps.filter(p => p.rate < BUS_MAX_PHASE - 1e-9).length > 1) { ok = false; break; }
          for (const p of ps) {
            if (!(p.rate > 0 && p.rate <= BUS_MAX_PHASE + 1e-9)) { ok = false; break; }
            if (p.rate < BUS_MAX_PHASE - 1e-9) continue;
            const t = at.get(p.at.join()), hop = t?.config?.point;
            if (t?.block !== PHASE || !hop || at.get(`${t.x + hop[0]},${t.y + hop[1]}`)?.block !== PHASE) { ok = false; break; }
          }
        }
        for (const [res, needed] of Object.entries(fed.liquids)) {
          if (!ok) break;
          const ps = liquids[res] ?? [];
          if (sum(ps.map(p => p.rate)) + 1e-9 < needed ||
              ps.some(p => !(p.rate > 0 && p.rate <= PIPE_MAX_EXTERNAL + 1e-9))) ok = false;
        }
        if (ok && (!lay || candidate.width * candidate.height < lay.width * lay.height)) lay = candidate;
      }
      if (!lay) return;
      return { fed, lay, phase: true, copies };
    };
    const fits = (f, max, load, raw) => !f.why && f.unitFits &&
      Math.max(load, f.productBelt, ...(raw ?? Object.values(f.raw))) <= max + 1e-9 && f.belt <= itemCap + 1e-9 && pipesFit(f);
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
    const foldCatch = /^(no jam-free |no conduit route for |no room for |a power node cannot reach|power nodes could not be joined|invalid item bridge link|overdrive|adjacent gates would narrow)/;
    const canFold = fed => !erekir && (!plan.tail.length ||
      plan.tail.every(k => !fed.stages.some(s => k in s.inputs))) && fed.stages.length >= 2 && fed.unitFits && pipesFit(fed) &&
      !plan.credits.size && !fed.stages.some(s => s.returnItems || s.cyclic?.length || s.random ||
        keys(s.itemOutputs).length > 1 || s.discardItems || keys(s.itemOutputs).some(k => k in s.inputs) ||
        !s.lane && keys(s.inputs).length > s.size + 1);
    const foldWidths = fed => {
      const tiers = fed.stages.find(s => s.lane)?.lane?.length ?? 0;
      return tiers >= 5 ? [21, 24, 28, 32] : tiers === 4 ? [19, 22, 26] : tiers === 3 ? [12, 16, 20, 25, 28] : [10, 12, 16, 20, 24, 26, 28, 30];
    };
    const tryLayout = (fed, copies, fuelNear = false) => {
      if (fed.why || !fed.unitFits) return;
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
            (copies <= 10 && fed.stages.length <= 10 && fed.stages.every(s => s.count <= (s.block === 'water-extractor' ? 24 : 12))) &&
            (!deepBank.length || deepBankTries < 10 &&
              deepBank.every(res => fed.products[res].rate <= 1 / 300 + 1e-9))) {
          if (deepBank.length) deepBankTries++;
          const tiers = fed.stages.find(s => s.lane)?.lane?.length ?? 0;
          const bay = tiers >= 4 ? [
            { bankedLanes: true, compact: true, fold: 33, unitTurn: 1, compactAcross: true, bayFirst: true },
            { bankedLanes: true, compact: true, fold: 33, unitTurn: 1, compactAcross: true, bayFirst: true, splitBanks: true }
          ] : [];
          const variants = [
            ...bay,
            { bankedLanes: true, compact: true },
            ...(canFold(fed) ? foldWidths(fed).map(fold => ({ bankedLanes: true, fold, unitTurn: 1, compact: true })) : [])
          ];
          for (const extraArgs of variants) {
            try {
              const args = { ...fed, overdrive, ...extraArgs, credits: plan.credits };
              const lay = layout(fed.stages, args);
              if (Math.max(lay.width, lay.height) <= SCHEM_MAX && !lay.ports.excess && inletsPacked(lay) &&
                  (!banked || lay.width * lay.height < banked.lay.width * banked.lay.height)) {
                banked = { fed, lay, phase: true, copies };
              }
            } catch (err) {
              if (!foldCatch.test(err.message)) throw err;
            }
          }
        }
        // Only layouts with a separate path for every item: nothing needs an EXCESS exit.
        if (!erekir && fed.unitFits) {
          let laneOpt;
          for (const lanePitch of [2, 3]) {
            try {
              const args = { ...fed, overdrive: fuelOd(fed), lanes: true, lanePitch, credits: plan.credits, fuelNear };
              const lay = layout(fed.stages, args);
              if (Math.max(lay.width, lay.height) <= SCHEM_MAX) {
                const option = packed({ fed, lay, phase: false, copies, args });
                if (option) laneOpt = option;
              } else why = `the jam-free wiring exceeds the game's ${SCHEM_MAX}-tile schematic size limit`;
              break;
            } catch (err) {
              if (!/^(no jam-free |no conduit route for |no room for a (?:bridge-conveyor|power-node) relay|a power node cannot reach|power nodes could not)/.test(err.message) &&
                  !(overdrive && /within overdrive range|overdrive fuel/.test(err.message))) throw err;
              why = err.message;
              if (!err.message.endsWith('relay')) break;
            }
          }
          if (canFold(fed) && fed.belt <= BUS_MAX + 1e-9) {
            for (const fold of foldWidths(fed)) {
              try {
                const args = { ...fed, lanes: true, lanePitch: 2, fold, unitTurn: 1, compact: true, credits: plan.credits };
                const lay = layout(fed.stages, args);
                if (Math.max(lay.width, lay.height) <= SCHEM_MAX && inletsPacked(lay)) {
                  const option = { fed, lay, phase: false, copies };
                  if (!laneOpt || option.lay.width * option.lay.height < laneOpt.lay.width * laneOpt.lay.height) laneOpt = option;
                }
              } catch (err) {
                if (!foldCatch.test(err.message)) throw err;
              }
            }
          }
          if (laneOpt) return banked && banked.lay.width * banked.lay.height < laneOpt.lay.width * laneOpt.lay.height ? banked : laneOpt;
          if (!banked && pipesFit(fed)) {
            // Fall back to phase-banked jam-free lanes (30 items/s per lane) whenever
            // 11/s bridge lanes cannot carry a stage (e.g. overdriven silicon crucibles)
            // or exceed the 64-tile limit (e.g. overdriven deep unit chains).
            const tiers = fed.stages.find(s => s.lane)?.lane?.length ?? 0;
            const variants = [
              ...(tiers >= 4 ? [
                { bankedLanes: true, compact: true, fold: 33, unitTurn: 1, compactAcross: true, bayFirst: true, allowSharedFuel: true },
                { bankedLanes: true, compact: true, fold: 33, unitTurn: 1, compactAcross: true, bayFirst: true, splitBanks: true, allowSharedFuel: true }
              ] : []),
              { bankedLanes: true, compact: true, allowSharedFuel: true },
              ...(canFold(fed) ? foldWidths(fed).map(fold => ({ bankedLanes: true, fold, unitTurn: 1, compact: true, compactAcross: true, allowSharedFuel: true })) : [])
            ];
            for (const extraArgs of variants) {
              try {
                const args = { ...fed, overdrive: fuelOd(fed), ...extraArgs, credits: plan.credits, fuelNear };
                const lay = layout(fed.stages, args);
                if (Math.max(lay.width, lay.height) <= SCHEM_MAX && !lay.ports.excess) {
                  const opt = inletsPacked(lay) ? { fed, lay, phase: true, copies } : packed({ fed, lay, phase: true, copies, args });
                  if (opt && (!banked || opt.lay.width * opt.lay.height < banked.lay.width * banked.lay.height)) banked = opt;
                } else if (Math.max(lay.width, lay.height) > SCHEM_MAX) {
                  why = `the jam-free wiring exceeds the game's ${SCHEM_MAX}-tile schematic size limit`;
                }
              } catch (err) {
                if (!foldCatch.test(err.message) && !(overdrive && /within overdrive range|overdrive fuel/.test(err.message))) throw err;
                why = err.message;
              }
            }
          }
        }
        // Parallel outlets would split the fuel tap's surplus unevenly.
        return banked || (fueled ? undefined : packed(tryDirect(true)));
      }
      // Several wirings can work. Keep the one with the smallest footprint
      // (the first of equal ones, in the order below).
      const options = [];
      const [single] = fed.stages;
      // Use independent trunks rather than forcing both ingredients and
      // the output through one snake. Split only at whole-machine bank
      // boundaries; a partial machine must not consume two banks' quotas.
      if (!erekir && !overdrive && !generator && fed.stages.length === 1 && !single.lane &&
          single.size === 2 && single.count % 2 === 0 && single.count <= 30 &&
          !keys(single.liquidInputs).length && !keys(single.liquidOutputs).length &&
          !single.random && !single.returnItems && !single.cyclic?.length && !single.guard &&
          keys(single.itemOutputs).length === 1 && single.direct && fed.productBelt <= BUS_MAX_PHASE + 1e-9 &&
          keys(fed.raw).length === 2 && keys(single.inputs).length === 2 && fed.load > BUS_MAX_PHASE &&
          keys(fed.raw).every(k => single.inputs[k] <= BUS_MAX && (fed.raw[k] <= BUS_MAX_PHASE ||
            fed.raw[k] <= 2 * BUS_MAX_PHASE && BUS_MAX_PHASE % (2 * single.inputs[k]) === 0))) {
        try {
          const args = { ...fed, splitRaw: true, flushPhase: true };
          const lay = layout(fed.stages, args);
          options.push({ fed, lay, phase: true, copies });
        } catch (err) {
          if (!foldCatch.test(err.message)) throw err;
        }
      }
      const shelves = fed.stages.filter(s => s.lane);
      const furnace = fed.stages.find(s => s.block === 'silicon-arc-furnace');
      const oxStages = fed.stages.filter(s => s.block === 'oxidation-chamber');
      const gasCount = sum(fed.stages.filter(s => s.block === 'electrolyzer').map(s => s.count));
      if (erekir && !overdrive && furnace?.size === 3 && furnace.count <= 2 &&
          plan.tail.every(k => k === 'oxide' && oxStages.length > 0 || k === 'silicon' && shelves.length === 1 && shelves[0].lane.length <= 2) &&
          shelves.length && shelves.length <= 2 && fits(fed, DUCT_MAX, fed.load) && gasCount <= 3 &&
          (!oxStages.length || shelves.length === 1 && furnace.count === 1 && oxStages.length === 1 && oxStages[0].count <= 2) &&
          fed.stages.every(s => s.lane ? ['3', '3,3', '3,3,5'].includes(s.lane.map(t => t.size).join()) &&
            !s.lane.some(t => t.naval) && (shelves.length === 1 || s.lane.length === 2) :
            s === furnace ||
            s.block === 'electrolyzer' && s.size === 3 && !keys(s.inputs).length ||
            s.block === 'oxidation-chamber' && s.size === 3) &&
          keys(fed.products).every(k => fed.products[k].kind === 'unit' || fed.products[k].kind === 'liquid' ||
            k === 'oxide' && oxStages.length > 0 || k === 'silicon' && shelves[0].lane.length <= 2)) {
        for (const unitShelf of shelves[0].lane.length === 3 ? [1, 2] : [1]) {
          try {
            const args = { ...fed, erekir, unitShelf };
            const lay = layout(fed.stages, args);
            if (Math.max(lay.width, lay.height) <= SCHEM_MAX) options.push({ fed, lay, phase: false, copies, args });
          } catch (err) {
            if (!/^(no conduit route for |no room for |no Erekir beam route)/.test(err.message)) throw err;
          }
        }
      }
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
      const foldOptions = () => {
        if (!canFold(fed)) return;
        const od = fuelOd(fed);
        if (fits(fed, BUS_MAX, 0)) {
          for (const fold of foldWidths(fed)) {
            try {
              const args = { ...fed, overdrive: od, fuelNear, bankedLanes: false, lanes: true, lanePitch: 2, fold, unitTurn: 1, compact: true, compactAcross: true, credits: plan.credits };
              const lay = layout(fed.stages, args);
              if (Math.max(lay.width, lay.height) <= SCHEM_MAX && !lay.ports.excess) options.push({ fed, lay, phase: false, copies });
            } catch (err) {
              if (!foldCatch.test(err.message) && !(overdrive && /within overdrive range|overdrive fuel/.test(err.message))) throw err;
            }
          }
        }
        const allowBankedFold = combine || overdrive || fed.stages.some(s => s.lane || keys(s.liquidInputs).length || keys(s.liquidOutputs).length);
        if (allowBankedFold && fits(fed, BUS_MAX_PHASE, 0) && fed.stages.length <= 10 && fed.stages.every(s => s.count <= (s.block === "water-extractor" ? 24 : 12))) {
          for (const fold of foldWidths(fed)) {
            try {
              const args = { ...fed, overdrive: od, fuelNear, bankedLanes: true, allowSharedFuel: true, fold, unitTurn: 1, compact: true, compactAcross: true, credits: plan.credits };
              const lay = layout(fed.stages, args);
              if (Math.max(lay.width, lay.height) <= SCHEM_MAX && !lay.ports.excess && inletsPacked(lay)) options.push({ fed, lay, phase: true, copies });
            } catch (err) {
              if (!foldCatch.test(err.message) && !(overdrive && /within overdrive range|overdrive fuel/.test(err.message))) throw err;
            }
          }
        }
      };
      for (const phase of hasBus && !erekir ? [false, true] : [false]) {
        // Phase conveyors cost phase fabric: only use them when needed.
        if (phase && options.length) {
          if (options.some(o => inletsPacked(o.lay))) break;
        }
        const max = phase ? BUS_MAX_PHASE : itemCap, attempted = new Set();
        for (const [staged, pack] of [false, true].flatMap(staged => [0, ...(erekir ? [] : [16, 24, 32, 48, 64])].map(w => [staged, w]))) {
          if (!fits(fed, max, staged ? fed.stagedLoad : fed.load) ||
              staged && !Object.values(fed.rawAt).some(row => row > 0)) continue;
          try {
            const args = { ...fed, phase, erekir, overdrive: fuelOd(fed), pack, fuelNear, inletRows: staged ? fed.rawAt : {},
              load: staged ? fed.stagedLoad : fed.load, busMax: max };
            const lay = layout(fed.stages, { ...args, attempted });
            if (!lay) continue;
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
              const lay = layout(fed.stages, { ...args, attempted });
              if (!lay) continue;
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
      // A shared early-tier ingredient can be swept to EXCESS before
      // the last tier starts accepting its next batch on a mixed chain.
      const mixedFlush = shelves.length === 1 && shelves[0].lane.length <= 3 &&
        (shelves[0].lane.length < 3 || !keys(shelves[0].lane[0].inputs).some(k => k !== 'silicon' && k in shelves[0].inputs));
      const flushEligible = !erekir && !fed.stages.some(s => s.returnItems || s.cyclic?.length || s.guard ||
          // Packed pipes haven't kept up with made-here liquids (spore pods
          // from extractor water ran 20% short), so liquids must come from outside.
          (s.lane ?? [s]).some(t => t.needsErekir && !(mixedFlush && t.block === 'silicon-arc-furnace') ||
            keys(t.liquidOutputs).length) ||
          // A crafter that waits for two made-here items lets the one that
          // arrives first pass by to EXCESS (seen in game for blast compound).
          !s.lane && keys(s.inputs).filter(k => !Object.hasOwn(fed.raw, k)).length > 1 ||
          keys(s.liquidDirs ?? {}).length) && shelves.length <= 1 &&
        keys(fed.raw).length > 0;
      const runFlush = (flushPhase, cap) => {
        const canFit = !fed.why && fed.unitFits && fed.belt <= itemCap + 1e-9 && pipesFit(fed) &&
          fed.productBelt <= cap + 1e-9 && Object.values(fed.raw).every(r => r <= (flushPhase ? 2 * cap : cap) + 1e-9);
        if (!flushEligible || !canFit) return;
        const attempted = new Set();
        const [unitLane] = shelves;
        const sharedNonSi = unitLane && unitLane.lane.slice(0, -1).some((t, i) =>
          keys(t.inputs).some(k => k !== 'silicon' && unitLane.lane.slice(i + 1).some(u => k in u.inputs)));
        const turnable = flushPhase && !fed.stages.every(s => s.lane) && !keys(fed.products).some(k => fed.products[k].kind === 'item') &&
          unitLane && ['3,3,5', '3,3,5,7', '3,3,5,7,9'].includes(unitLane.lane.map(t => t.size).join()) && !sharedNonSi;
        const widths = flushPhase ? [8, 12, 16, 20, 24] : [6, 8, 10, 12, 16, 20, 24, 32];
        const modes = turnable ? [0, 1, 2, 3, 4, 5] : [0, 1, 2, 3];
        for (const flush of widths) for (const flushMode of modes) {
          if (flushMode & 2 && !unitLane) continue;
          if (flushMode & 4 && flush < (unitLane.lane.length === 5 ? 21 : unitLane.lane.length === 4 ? 19 : 12)) continue;
          try {
            const args = { ...fed, erekir, overdrive: fuelOd(fed), flush, flushMode, flushPhase, fuelNear };
            const lay = layout(fed.stages, { ...args, attempted });
            if (lay && Math.max(lay.width, lay.height) <= SCHEM_MAX) options.push({ fed, lay, phase: flushPhase, copies, args });
          } catch (err) {
            // An optional wiring: any failure leaves the other options.
            if (!/^(no room for|no conduit route|flush |no flush |missing flush |a power node cannot reach|power nodes could not be joined|overdrive is not buildable)/.test(err.message) &&
                !(overdrive && /(?:within overdrive range|overdrive fuel)/.test(err.message))) throw err;
          }
        }
      };
      if (hasBus) foldOptions();
      runFlush(false, BUS_MAX);
      if (fueled || fed.stages.some(s => s.lane) || !options.some(o => inletsPacked(o.lay)) ||
          fed.stages.length === 1 && !options.some(o => !o.phase && inletsPacked(o.lay))) {
        runFlush(true, BUS_MAX_PHASE);
      }
      options.sort((a, b) => area(a) - area(b));
      let best;
      // Skip equivalent broken guesses quickly: the route search is
      // optional, but any layout we return must have valid inlets.
      let joins = 0;
      for (const o of options) {
        if (!inletsPacked(o.lay) && joins++ >= 6) continue;
        const candidate = packed(o);
        if (candidate && (!best || area(candidate) < area(best))) best = candidate;
        if (best && inletsPacked(o.lay)) break;
      }
      // Choose parallel feeds only if the packed result is actually smaller
      // or no shared wiring works.
      // Parallel outlets would split the fuel tap's surplus unevenly.
      const separate = fueled ? undefined : tryDirect(true);
      const parallel = separate && (!best || area(separate) < area(best)) ? packed(separate) : undefined;
      best = parallel && (!best || area(parallel) < area(best)) ? parallel : best;
      if (best && copies > 1 && !fueled && !noExcess && (best.args?.flush || best.phase || best.lay.foldedLanes) &&
          options.some(o => o.lay !== best.lay && !(o.args?.flushMode & 4) && o.lay.width * o.lay.height * copies <= SCHEM_MAX * SCHEM_MAX)) {
        const bestLay = best.lay;
        best = {
          ...best,
          tileFallback: () => {
            const seenKind = new Set();
            for (const o of options) {
              if (o.lay === bestLay || o.args?.flushMode & 4 || o.lay.width * o.lay.height * copies > SCHEM_MAX * SCHEM_MAX) continue;
              const kind = `${!!o.phase}|${!!o.args?.flush}|${!!o.lay.foldedLanes}`;
              if (o.args?.flush && seenKind.has(kind)) continue;
              seenKind.add(kind);
              const alt = packed(o);
              if (alt && alt.lay.width * alt.lay.height * copies <= SCHEM_MAX * SCHEM_MAX && tileCopies(alt.lay, copies)) {
                return { lay: alt.lay, copies };
              }
            }
          }
        };
      }
      return best;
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
        if (copies >= 2 && combine && !erekir && !generation && hasBus && fed.stages.length &&
            fed.stages.every(s => !s.lane && !s.generation) && !keys(fed.liquids ?? {}).length) {
          const hLay = hubAnnealPack(fed, { erekir, overdrive: fuelOd(fed), noExcess, combine });
          if (hLay && (!f || hLay.width * hLay.height < f.lay.width * f.lay.height)) {
            f = { lay: hLay, phase: hLay.phase, fed, copies };
          }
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
    const tree = combine && !erekir && !overdrive && !generation && (!gameVersion || String(gameVersion) === '160.8') &&
      plan.unitLanes.length === 1 && !plan.credits.size
      ? unitTreePack(first) : null;
    const combinedUnits = tree && { lay: tree, phase: tree.phase, copies: 1, fed: first };
    const preferTree = f => combinedUnits && (total(combinedUnits) < total(f) ||
      f.copies > 1 && total(combinedUnits) === total(f));
    const folded = tryVerifiedFolded();
    if (folded?.foldedFast) return preferTree(folded) ? combinedUnits : folded;
    const banked = folded ?? tryVerifiedBanked();
    const hubEligible = combine && !erekir && !generation && hasBus;
    const nnCombined = hubEligible && !overdrive ? runNnPacker(first, jamFree, wasmSeed) : null;
    const jsHub = hubEligible ? hubAnnealPack(first, { erekir, overdrive: fuelOd(first), noExcess, combine }) : null;
    if (banked && overdrive && banked.lay.foldedLanes && (!jsHub || total(banked) <= jsHub.width * jsHub.height)) return banked;
    const hubCombined = (() => {
      if (!nnCombined) return jsHub;
      if (!jsHub) return nnCombined;
      const pc = l => sum(Object.values(l.ports?.items ?? {}).map(ps => ps.length)) + sum(Object.values(l.ports?.products ?? {}).map(p => (p.outlets ?? [p]).length));
      const sc = l => l.width * l.height + pc(l) * 35;
      return sc(nnCombined) <= sc(jsHub) ? nnCombined : jsHub;
    })();
    for (let copies = 1; copies <= scan; copies++) {
      let f = tryFueled(copies === 1 ? first : sized(copies), copies);
      if (copies === 1 && hubCombined && (!f || hubCombined.width * hubCombined.height <= f.lay.width * f.lay.height)) {
        f = { lay: hubCombined, phase: hubCombined.phase, fed: first, copies: 1 };
      }
      if (!f) {
        if (copies === 1 && hubCombined) {
          // Wait to compare against best copies >= 2 below!
        }
        continue;
      }
      // A few more, smaller copies can take less room in total (each copy's
      // belt carries less). Take them only for a clear saving.
      const limit = total(f) * .88;
      let best = f;
      for (let more = copies + 1; more <= Math.min(scan, copies + 3); more++) {
        const g = tryFueled(sized(more), more);
        if (g && total(g) <= limit && total(g) < total(best)) best = g;
      }
      const winner0 = banked && total(banked) < total(best) ? banked : best;
      const winner = hubCombined && hubCombined.width * hubCombined.height < total(winner0)
        ? { lay: hubCombined, phase: hubCombined.phase, fed: first, copies: 1 }
        : winner0;
      if (preferTree(winner)) return combinedUnits;
      const tileFallback = (winner !== f && f.copies > 1 ? { lay: f.lay, copies: f.copies } : undefined) ??
        (winner === best ? best.tileFallback : best.tileFallback ?? (best.copies > 1 ? { lay: best.lay, copies: best.copies } : undefined));
      return tileFallback || plan.targets.horizon && winner.copies > 1 ? { ...winner, tileFallback, horizonTile } : winner;
    }
    if (hubCombined) return { lay: hubCombined, phase: hubCombined.phase, fed: first, copies: 1 };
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
      if (c?.point) {
        const [dx, dy] = c.point, target = origin.get(key(t.x + dx, t.y + dy));
        const range = { 'bridge-conveyor': 4, 'bridge-conduit': 4, 'phase-conveyor': 12, 'phase-conduit': 12 }[t.block];
        if (range && target?.block === t.block && (dx === 0) !== (dy === 0) && Math.abs(dx + dy) <= range) {
          add('bridge', t, target);
        }
      }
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

  const api = { plan, layout, feed, factory, tileCopies, encode, links, initWasm, BUS_MAX, BUS_MAX_PHASE, DUCT_MAX, PIPE_MAX, PIPE_MAX_EXTERNAL, SCHEM_MAX };
  if (typeof module !== 'undefined') module.exports = api; else root.Blueprint = api;
})(typeof window !== 'undefined' ? window : globalThis);
