# Porting gen/blueprint.js to Rust (packages/blueprint)

The calculator runs the Rust generator in a one-shot Web Worker. The JS generator remains
the reference for fixtures and supplies the encoder used by drill plans. Before changing the
search, the Rust port matched 1,994 layout calls and all 99 factory results. The factory search
now intentionally differs; compare final footprints rather than expecting factory parity.

## Footprint benchmark

After `./build.sh`, run both backends with the same game data:

```sh
node tests/measure-blueprints.mjs --legacy build/legacy
node tests/measure-blueprints.mjs build/optimized
```

Each run writes `metrics.json`. For each request we score the total footprint of the required
copies multiplied by 1.2 for each placement after the first:

```text
placement score = width × height × copies × 1.2^(copies − 1)
```

Lower is better. Two copies of a 40-tile layout score 96 and beat a 100-tile single layout;
two 50-tile copies score 120 and lose. Ties favor fewer placements. We sum the scores of
the 99 individual requests, not the penalty on their combined copy count. We report physical
area and copies separately. Optional tiled exports and external distribution are excluded.

Mindustry v160.8, same 99 requests:

| Generator | Placements | Tiles | Placement score |
| --- | ---: | ---: | ---: |
| JavaScript reference | 160 | 23,082 | 31,771.16 |
| Rust, area only | 262 | 20,685 | 2,065,553,641.78 |
| Rust, placement penalty | 148 | 21,883 | 27,273.84 |

The area-only score is dominated by high-rate silicon (83 separate copies). We now stack
the smelter rows into one 42×39 factory with five outlets totaling 123.75/s. The Reign
factory still needs two copies, but each is 38×31 rather than 38×37.

## Fixtures

`tests/port/capture.mjs` ran the real calculator on every case in `tests/blueprint-sim-cases.txt`
and recorded the first 25 calls per case of each internal function. They live (outside git) in
`$PORT_FIXTURES` (default `~/.cache/mindustry-port-fixtures`), one `<case>.jsonl.gz` per case.
Each line: `{fn, depth, n, input, after, output | error}`.

- `input`: the argument list before the call; `after`: the same arguments after it (for functions
  that mutate, e.g. `minimizePhases(lay)` returns undefined and changes `lay`); `output`: the return
  value; `error`: the thrown message instead.
- Encoding: plain JSON, plus `{"$u":1}` = undefined, `{"$n":"Infinity"}` = non-finite number,
  `{"$fn":1}` = a function value (closures such as `tileFallback`), `{"$map":[[k,v],...]}` = Map,
  `{"$set":[...]}` = Set, `{"$id":N,"$v":...}` = an object referenced again later as `{"$ref":N}`
  (identity/sharing, e.g. stage objects), and `"$rate": r` on a tile = the hidden belt rate the JS
  keeps in the `bridgeRate` WeakMap (see below).

Re-capture after changing the JS: `CASE_INDEX=i node tests/port/capture.mjs <dir> 25` per case
(all 99 in parallel: `seq 0 98 | xargs -P 8 -I{} sh -c 'CASE_INDEX={} node tests/port/capture.mjs <dir> 25'`,
about 20 s). Fixtures recorded before 2026-12-19 are wrong: Maps and Sets came out as `{}` (the
generator runs in a vm context, so `instanceof Map` failed) and the nn_packer WASM never loaded
(the fetch mock was not a `Response`), so `runNnPacker` always returned null. Re-capture if yours
have no `$map`.

## Checking

`cargo run --release --bin port-check -- <fn> [--case <substring>] [--show N]` (in
`packages/blueprint`) runs the Rust version of `<fn>` on every recorded call and compares. A port
of a function is done when it passes every recorded call. Comparison: floats equal within 1e-9
(absolute or relative); object key order ignored; missing ≡ undefined ≡ null; arrays ordered;
`$fn` values ignored; `$id/$ref` resolved structurally; `$rate` compared.

Where the Rust generator was changed on purpose, `packages/blueprint/tests/ported-changes.jsonl.gz`
holds the result now expected, keyed by function, case and call, with a hash of the JS result it
replaces (a re-capture drops the match). After reviewing every difference, record them with
`cargo run --release --bin port-check -- --accept <fn>`.

## Faithfulness rules

- Same iteration order. JS object keys iterate in insertion order (integer-like keys first, but our
  keys are resource names and "x,y" strings) and Maps/Sets in insertion order: use `IndexMap`/`IndexSet`
  wherever the JS iterates a Map/Set/object; plain `HashMap` only for pure lookups.
- Same arithmetic in the same order (f64 everywhere the JS uses numbers unless provably integral).
  `Math.round` = `js::round`; `Math.max()` of nothing = -Infinity (`js::max_of`); `x | 0`, `>>> 0`
  truncate to i32/u32; `toFixed` as JS (`js::to_fixed`); `+x.toFixed(2)` prints like JS numbers
  (`js::num_str`). `Math.hypot`/`exp`/`tanh`: `js::hypot`/`js::exp`/`js::tanh` (bit-exact with
  node; Rust's std versions are not).
- Sorting: JS `sort` is stable — use `js::sort_by` with the same numeric comparator (or `sort_by`
  for a comparator that is a total order); never `sort_unstable*`.
- Errors: where the JS `throw new Error(msg)`, return `Err(msg)` with the identical message;
  callers match message prefixes (regexes in `factoryCore`).
- The hidden belt rate: `tagRate(t, r)` keeps max(rate) per tile object; `cloneTile(t, patch)`
  copies it; a plain spread `{...t}` does NOT. In Rust it is `Tile.rate: Option<f64>`; use
  `Tile::spread()` (clears it) vs `clone_tile()` (keeps it) to mirror the JS exactly.
- `_itemTag` is an ordinary (enumerable) tile property: a spread keeps it.
- Identity: where the JS compares objects by identity (`===`, `indexOf`, `Set`/`Map` keyed by
  objects), keep identity explicit (indices or `Rc` + `Rc::ptr_eq`), as `types.rs` documents.
- Randomness: only the seeded `mulberry32` in `hubAnnealPack`; port it bit-exactly.
- Don't "fix" or simplify behavior in stage 1, even if it looks wrong. Note it in a comment
  `// JS quirk:` and keep it.

## Layout

`packages/blueprint/src/`: `types.rs` (shared data), `js.rs` (JS-compat helpers), `consts.rs`,
`shared.rs` (needs, rate, output, payloadTicks, externalPipes, unitCapacity, append, tagRate,
beltFor), `fixtures.rs` + `registry.rs` + `bin/port-check.rs` (checking), and one module per JS area:
`plan.rs` (plan, feed, directPorts), `layout/` (layout), `pack_inlets.rs` (inletsPacked,
packInlets), `tile_copies.rs`, `minimize_phases.rs`, `hub_ports.rs` (routeOrthogonalBridge,
attachPowerTiles, shiftLayoutAndPorts, consolidateHubPorts, attachInputVaults, runNnPacker),
`hub_anneal.rs`, `unit_tree.rs` (unitTreePack, wireUnitBanks), `factory.rs` (factory,
factoryCore), `encode.rs`, `links.rs`, `wasm.rs` (browser API).

## Types

`types.rs` holds every shape that crosses a function boundary; its field lists come from the JS
and from a scan of every key at every path in the fixtures. `port-check --roundtrip all` decodes
and re-encodes every recorded argument and result through these types (all pass): run it after
changing a type. Main types: `Stage`, `Plan`, `UnitLane`, `Fed` (+ `FedProduct`, `Distributed`,
`RawInlet`), `FeedOpts`, `Dedicated`, `LayoutArgs`, `Lay`, `LayRow`, `Tile`, `Config`, `Ports`,
`Port`, `ProductPort`, `Byproduct`, `Seed`, `OverdrivePorts`, `InputVault`, `Overdrive`,
`Generation`, `FactoryOpts`, `HubOpts`, `TileCopiesOpts`, `TiledLay`; factory results are in
`factory.rs` (`FactoryOut`, `TileFallback`, `HorizonTile`).

Module signatures: `plan(&[Stage], &Rates, &IndexMap<String,
String>, &IndexSet<String>) -> Result<Plan, String>`; `feed(&Plan, f64, &FeedOpts) -> Fed`;
`direct_ports(&[Stage], &Rates, &IndexMap<String, FedProduct>, bool, bool) -> Option<Dedicated>`;
`layout(&[Stage], &LayoutArgs) -> Result<Option<Lay>, String>`; `inlets_packed(&Lay) -> bool`;
`pack_inlets(&Lay, bool, &Rates) -> Option<Lay>`; `tile_copies(&Lay, f64, &TileCopiesOpts) ->
Option<Lay>`; `minimize_phases(&mut Lay, f64)`; `consolidate_hub_ports(&mut Lay) -> Lay`;
`attach_input_vaults(&Lay) -> Option<Lay>`; `run_nn_packer(&Fed, bool, f64) -> Option<Lay>`;
`hub_anneal_pack(&Fed, &HubOpts) -> Option<Lay>`; `unit_tree_pack(&Fed) -> Option<Lay>`;
`factory`/`factory_core(&Plan, &FactoryOpts) -> Result<FactoryOut, String>`;
`encode_raw`/`encode`, `links`.

**Identity.** Everything is plain owned data (`Clone`); there is no `Rc<RefCell<_>>` except the
shared `attempted` set. Stages are copied (`{...s}`) at every step that changes them and nothing
mutates a stage after sharing it, so a function that compares stages by `===`/`indexOf`/Map key
does it with indices into its own local list. Tiles belong to `lay.tiles`: refer to them by index
and keep occupancy maps as cell key (`js::key`) → index; "mutating through the map" becomes
`tiles[i].field = ...`. A JS function that can return its own argument returns a clone.

**undefined/null.** Both are `None`; no field passed between functions distinguishes them.
Fields the JS sometimes omits are `Option` even when absent means false (`returnItems`, `guard`,
`foldedLanes`, `atLeast`, ...), because an encoded `false` where the JS has no key would not
match; read them with `js::Truthy` (`s.return_items.truthy()`). Remember `[]`/`{}` are truthy:
`Some(vec![])` is truthy. `Infinity` fields (`stagedLoad`, `busMax`) use `#[serde(with =
"js_f64")]`. Grid quantities (x, y, size, rot, width, height, port cells) are `i32`; cast to f64
before any `/` the JS does (`js::floor_div` for `Math.floor(a / b)`).

**Adding a check.** Every recorded function already has its adapter (`check_<name>` next to the
function in its module) and its line in `src/registry.rs`, so normally you only fill in bodies.
To check another function: record it (add it to `WRAP` in capture.mjs, re-capture), write a
`check_<name>` adapter (decode with `fixtures::arg`/`arg_or_default`/`arg_truthy`, encode with
`fixtures::encode`; report mutated arguments with `Outcome::with_after`), and add ONE line to the
`match` in `registry.rs`, in alphabetical order. When a port passes, add it to `tests/ported.rs`. Run `cargo fmt`
(`rustfmt.toml`: width 120) and `cargo clippy` before committing, so parallel branches don't
reformat each other's files.

**Gotchas found so far.**
- `layout` returns `undefined` (`Ok(None)`) when `attempted` already holds its signature, and
  adds signatures to that shared set (port-check compares `after[1].attempted`).
- Flags can be numbers: factoryCore's `jamFree = noExcess && hasBus` is `plan.tail.length` (a
  number) when truthy, and is passed on as `noExcess`. Adapters read flags with `arg_truthy`.
- `LayoutArgs` flattens a `Fed` (callers spread `...fed` into the options); `load` etc. come from
  `args.fed`. Inner `layout` calls (the `preferBridge` retry) pass no fed fields: defaults apply.
- `generation.draw` is a closure (`B[block].power`); here it is the `Generation.draw` table,
  which port-check fills from `$SITE/calc/data.json`.
- `tileFallback`/`horizonTile` closures are data (`TileFallback::Deferred`, `HorizonTile`) that
  `factory.rs` evaluates on demand; fixtures record them as `$fn` (ignored). The JS runs the
  deferred `tileFallback` after `factory` applied `minimizePhases` to the winner, whose tiles may
  be shared with the captured options: decide deliberately whether to mirror that.
- `config.links` is mutated in place (`push`), but the JS copies the array whenever it clones a
  node, so per-tile ownership is faithful. `{...t}` drops the hidden belt rate, `cloneTile`
  keeps it (`Tile::spread` vs `Tile::clone_tile`); `_itemTag` survives both.
- V8 math: `Math.hypot` is Kahan-summed and `Math.exp`/`Math.tanh` are fdlibm ports that the
  arm64 node build compiles with FMA contraction; `js::*` reproduces both bit for bit (checked on
  300,000 inputs each). Fixtures recorded on x86 node could differ in the last bit.
- nn_packer picked different random moves natively than in WASM (`gen_range` did
  `(u64 as usize) % n`, which truncates to 32 bits only on wasm32). It now truncates explicitly,
  so the native call matches the recorded WASM floorplans on all 16 recorded packs.
- `plan` keeps `source.has(k)` true for a primary key whose stage is missing (unreachable from
  calc.js); `Plan.source` drops such keys.
- `encode` returns raw bytes; `deflate` is the caller's (zlib).
