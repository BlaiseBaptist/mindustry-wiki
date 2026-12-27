# Making Serpulo factory blueprints smaller

The wiki's calculator turns a request ("30 silicon/s") into a Mindustry schematic. The generator is Rust compiled to
WASM in `packages/blueprint`: `src/factory.rs` picks a copy count and a layout, `src/layout/*` places machines and belts,
`src/factory/*`, `src/unit_tree/*` and `src/unit_modules.*` hold purpose-built modules. We want fewer tiles:
bounding rectangle × copies, over the fixed requests in `tests/blueprint-size-cases.mjs`.

## The inlet rule comes first
Whoever builds a blueprint connects every inlet by hand. So each item enters a copy through **at most one part-full
inlet**; full 30 items/s phase inlets may repeat. Share the item inside the schematic. `inlets_packed()` in
`pack_inlets.rs` is the test and `single_inlets()` guards every purpose-built module. Never bypass or weaken them.
Good examples of sharing from one inlet: `layout/mixers.rs` (unloaders pass raw items from machine to machine),
`layout/paired.rs` (two rows share a feed row), `layout/pods.rs`, and `unit_tree/domed_t4.rs`.

## Rules
- Never change the benchmark, the requested rates, the recipes, or what a request says is supplied from outside. Never
  relabel a port or import an intermediate to save space.
- A layout must really work in the game: labelled output at the labelled feeds, nothing unpowered, mixed or jammed. Prove
  it with `lab/sim.sh`. Never loosen a check in `dumper/Sim.java`.
- A new layout replaces the current one only if area × copies falls and `placement_score` isn't worse. Don't change
  `placement_score`. No request in your family may become larger than it is now or than on main, or lose its combined
  ("tiled") export while it still needs several copies.
- Serpulo only: don't change Erekir results, and don't edit the legacy `gen/blueprint.js`.
- Prefer a new module plus a small hook, since others work on other families in the same crate. Don't reformat code you
  don't change. Don't add more than a second or two of generation time to a request.
- Fix a machine's contacts exactly: a smelter that touches a neighbour's consumer feeds it too, and output falls short.

## Tools
```sh
lab/setup.sh                                   # once: game, Java, npm, first build
lab/build.sh                                   # after each Rust change
lab/measure.sh lab/work/a '^stress-graphite-'  # sizes and schematics for your family
SUITE=--original lab/measure.sh lab/work/b '^size-graphite-'
node lab/inlets.mjs lab/work/a lab/ref/main-stress 40    # against main: tiles, inlets, and requests breaking the rule
node lab/density.mjs lab/work/a stress-graphite-120      # machine, transport and empty share of one layout
lab/sim.sh lab/work/a                          # the real game, headless; read the .log of a failure
```
Measure your family before you change anything and keep that as your "before". Simulations run 14,400 game seconds; the
second half is measured, and one item over or under is allowed. Slow units may need 28,800: edit the `.seconds` files.
Machine sizes and recipes are in `lab/site/calc/data.json`; transport limits are in `tests/blueprint-measurements.md`.

## When you're done
Run `cargo test --release --manifest-path packages/blueprint/Cargo.toml` and `npm test`. Some tests for other families may
already fail at your starting commit; say which. Add a focused test for what you built, including the inlet rule.
Commit as you go and push to the branch your task names, and only there. No pull request. Leave `lab/` unchanged except
for your report, `lab/REPORT.md`: tiles before, now and on main per family; every changed export and its simulation
result; requests that grew (should be none); tests run; what you tried that didn't work; what is left. Report misses plainly.
Push working steps early, in case the session ends.
