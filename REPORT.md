INTERIM: `explore/sim2/` is ready to use for every allowed block except the mass driver.

Build: `cd explore/sim2 && cargo build --release` (no dependencies). Then `target/release/sim2`:

- `run print.json...` measures like `tests/model-banks.mjs` (1200 s, second half); `--supply 1.2` for P11,
  `--via belt` for a real supply belt, `--neighbors reversed|N` for another neighbor order, `--json`.
- `forever print.json...` finds the repeating state with Nominal timing, so its answer holds for ever there.
- Library: `Print::parse`, `Print::measure`, `Print::forever`, `Print::world`, `World::tick`.

Compared with the real v160.9 game (the official server-release.jar), whole state on every tick, no difference:
2,000 random prints (3.5 million ticks) and all 35 fixtures of tests/fixtures/banks for 20 minutes each.
It also gives the 21 traces of silicon.json bit for bit, and the measured verdict for every fixture.

Speed: 28 million ticks/s for the 4x2, 6.8 million for unloader/chain3.

Ports follow the corrected rule: an inlet or outlet on a smelter or node is refused.
From the source: a mass driver costs 375 items (125 titanium, 75 silicon, 125 lead, 50 thorium), not 425.

Still to come: mass driver, model/BLOCKS.md (exact rules), checks of supply methods.
