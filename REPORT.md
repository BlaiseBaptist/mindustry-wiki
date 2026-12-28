INTERIM: settling which prints run for ever (P8), and 22 tiles for k=4. What follows is the finished simulator report.

Build: `cd explore/sim2 && cargo build --release` (no dependencies). `target/release/sim2` without arguments lists all.
- `run p.json...` measures like `tests/model-banks.mjs`. It also prints every tick a smelter paused after tick 6000.
  `--seconds N`, `--supply 1.2` (P11), `--via belt` (real supply belts), `--clock T`, `--tiles N` (placement order), `--json`.
- `orders p.json...` is for P12: every neighbor order and every start of the unloader counters that can matter, or
  `--count N` random ones if there are more than `--limit` (20,000). `--timing nominal` looks for a cycle in each.
- `forever p.json...` finds the repeating state under Nominal timing. `cases`/`fuzz` + `game/run.sh` compare with the game.

Signatures (crate `sim2`):
- `Print::parse(&str) -> Result<Print, String>`, `Print::{size() -> (i32, i32), cost() -> u32, smelters() -> usize}`
- `Print::measure(&self, &Options, seconds: u64) -> Result<Report, String>`; `Report.{status, rate, idle, pauses, problems, ...}`
- `Print::forever(&self, &Options, limit: u64) -> Result<Forever, String>`; `Forever::full(&self) -> bool`
- `Print::site(&self, &Options) -> Result<(Site, Vec<String>), String>`; `World::new(&Site, &Options) -> Result<World, String>`;
  `World::tick(&mut self)`, `World::key(&self, &mut Vec<u32>)` (equal keys have equal futures under Nominal timing)
- `Orders::new(&Site, &Options) -> Result<Orders, String>`, `count() -> u128`, `world(u128) -> World`, `sample(u64) -> World`

**Compared with the v160.9 server jar** (whole state after every tick, 0 differences): 4,900 random prints, 10 million
ticks, including shuffled neighbors, stale and wrapping counters, clocks past 2^26 and mass drivers; all prints in
tests/fixtures/banks; three long runs of 2.8, 16.8 and 36.4 million ticks. Deliberate errors in the rules are noticed.
`cargo test --release` passes: 21 traces of silicon.json, all fields of all 46 of blocks.json, every measured fixture.

**Findings other agents need**
1. Full speed for 20 minutes is not full speed for ever (P8). A craft loses a tick to rounding about every 2.8 million
   ticks, so phases drift. With exactly the supply they use, `unloader/chain3` pauses from tick 2,796,258 and `chain2`
   from 16,777,260 (both seen in the game). `tricks/k4-6x4` (placed order, supply 1.2 over belts) pauses at 36,352,343 (also in the game).
   In 3 million ticks over belts at exact supply, 6 of 24 random orders of `k4-6x4` and 2 of 24 of `k6-7x5` pause; none at 1.2.
   Pauses are short and the average rate hardly changes, but "never stops" is false for them.
2. No pause found in 36 million ticks, placed order, supply 1 and 1.2, direct and by belt: `4x2`, `tricks/k2-4x3`,
   `k2-6x2`, `k3-6x3`, `k3-9x2`, `k6-7x5`.
3. P12, 20 minutes each: all orders are ok for `4x2` (1), `k2-6x2` (2), `k2-4x3` (4), `chain2` (16), `k3-6x3` and `k3-9x2` (96),
   `chain3` and `chain3-extra` (256), `k4-6x4` (288). `k6-7x5` has 15,925,248: 3,000 random ones are ok for 200 s.
4. P11: four `side/` prints that are ok at their exact rate let silicon onto the belt with supply 1.2: `conveyor-1.5` and
   `titanium-conveyor-4.5`, belt first and smelter first. Armored ones stay ok at every rate, as do plain ones from 3/s and titanium at 9/s.
5. The game's clock is a 32-bit float. After 12.9 days in one session a bridge carries 7.5/s, after 26 days 3.75/s.
   Junctions and the smelter's dump timer get coarser too. "For ever" with bridges or junctions needs an ideal clock.
6. A mass driver costs 375, not 425 as in DISTRIBUTION.md. In blocks.json `dumpTimer` and `acceptTimer` are ticks *since*
   the timer fired, not the tick it fired as the comment in tests/block-traces.mjs says.

**What kind of claim**
- Proved: nothing here; I wrote no Bend. `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK`.
- Exhaustively computed: the orders in 3 (for 20 minutes). Under Nominal timing, all orders of the prints in 3
  except `k6-7x5` reach a cycle at full speed, so for ever there; finding 1 shows that Nominal doesn't imply Float.
  That only the listed orders matter is argued in src/orders.rs and tested on 1,500 random prints, not proved.
- Tested only: everything else, including 2 and all random orders.

**Gaps**
- Read from source only: which neighbor orders and counters really occur. Counters that wrap (over a year) are left out of `orders`.
- Not modelled: frame rates other than 60, short power, damage, other items. A loaded save may change the update order (`--tiles`).
- Mass driver angles round by map position; compared at one position. `tests/model-banks.mjs` can't test drivers at all.
- A port must be a distribution block of the print facing out of its box. Tiles with `"outside": true` are supply and don't count.
- In `run`, "ok" allows 2 items and the rounding loss. For P8 also require `pauses` to be empty.
