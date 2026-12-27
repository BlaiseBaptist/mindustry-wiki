// Adapter for the raw JSON ABI in packages/blueprint/src/wasm.rs.
// Load and initialize once per worker; calls after initialization are synchronous.
(function (root) {
  async function createBlueprintWasm(input) {
    let instance;
    if (input instanceof WebAssembly.Module) {
      instance = new WebAssembly.Instance(input, {});
    } else {
      if (!input.ok) throw new Error(`Blueprint WASM: HTTP ${input.status}`);
      ({ instance } = await WebAssembly.instantiate(await input.arrayBuffer(), {}));
    }
    const w = instance.exports, encoder = new TextEncoder(), decoder = new TextDecoder();
    function call(name, input, binary = false) {
      const n = encoder.encode(name), data = encoder.encode(JSON.stringify(input ?? null));
      const np = w.bp_alloc(n.length), dp = w.bp_alloc(data.length);
      try {
        new Uint8Array(w.memory.buffer, np, n.length).set(n);
        new Uint8Array(w.memory.buffer, dp, data.length).set(data);
        const ok = w.bp_call(np, n.length, dp, data.length);
        const out = new Uint8Array(w.memory.buffer, w.bp_out_ptr(), w.bp_out_len()).slice();
        if (!ok) throw new Error(decoder.decode(out));
        return binary ? out : JSON.parse(decoder.decode(out));
      } finally { w.bp_dealloc(np, n.length); w.bp_dealloc(dp, data.length); }
    }
    const plainPlan = plan => ({ ...plan, source: Object.fromEntries(plan.source), credits: [...plan.credits] });
    const wrapHandle = value => {
      if (!value?.$handle) return value;
      const handle = value.$handle;
      const f = () => call('callHandle', { handle });
      f.release = () => call('releaseHandle', { handle });
      return f;
    };
    return {
      ...call('constants', null),
      plan(stages, targets, primary, credits = new Set()) {
        const p = call('plan', { stages, targets, primary: Object.fromEntries(primary), credits: [...credits] });
        if (!p.why) { p.source = new Map(Object.entries(p.source)); p.credits = new Set(p.credits); }
        return p;
      },
      feed: (plan, copies, opts) => call('feed', { plan: plainPlan(plan), copies, opts }),
      layout: (order, args) => call('layout', { order, args }),
      factory(plan, opts = {}) {
        const generation = opts.generation && { ...opts.generation,
          draw: opts.generation.draw.blocks ?? Object.fromEntries([...new Set(plan.lines.map(s => s.block))].map(b => [b, opts.generation.draw(b)])) };
        const result = call('factory', { plan: plainPlan(plan), opts: { ...opts, generation } });
        result.tileFallback = wrapHandle(result.tileFallback);
        result.horizonTile = wrapHandle(result.horizonTile);
        return result;
      },
      tileCopies: (lay, copies, opts) => call('tileCopies', { lay, copies, opts }),
      encode: async (lay, meta, ids) => call('encode', { lay, meta, ids }, true),
      links: (lay, powered) => call('links', { lay, powered: [...new Set(lay.tiles.map(t => t.block))].filter(powered) })
    };
  }
  root.createBlueprintWasm = createBlueprintWasm;
})(globalThis);
