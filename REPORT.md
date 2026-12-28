INTERIM (k=8 by belt still running): P8 settled for the best prints of k=1 to 8 (k=8 without an exact repeat), 24 tiles hold for k=4, 22 don't.

Details, tick-by-tick causes and all results: `explore/pauses/README.md`.

**Do pauses keep coming back?** Every neighbor order and counter start; exact supply, +20%, +50%, coal x3, sand x1.8; direct and by belt.

| k | print | orders | with an exact clock | last pause, most ticks lost after 100 s |
|---|---|---|---|---|
| 1, 2, 2, 3 | 4x2, k2-4x3, k2-6x2, k3-6x3 | 1, 4, 2, 96 | no: state repeats exactly without pauses | tick 720, 0 |
| 3 | k3-9x2 | 96 | no, exactly | 22.9 million, 24 |
| 4 | k4-6x4 (24 tiles) | 288 | no, exactly | 5.6 million, 20 |
| 5 | k5-7x4 | 110,592 | no, exactly | 22.4 million, 75 |
| 6 | k6-7x5 | 15,925,248 | no, exactly; 3 of 356 runs only seen for 10 billion ticks | 14 million, 33 |
| 7 | k7-8x5 | 382,205,952 | no, exactly | 14 million, 45 |
| 8 | k8-8x6 | 1.17 x 10^12 | none seen after @LAST@, up to 150 million ticks or more; no exact repeat | @LAST@, @LOST@ |

1. **P8 holds for all of these with an exact clock.** The late pauses reported before (`chain2`, `chain3`, `k4-6x4`, `k6-7x5`) happen
   once: the smelters shift apart and stay apart. So k=4 at 24 and k=3 at 18 (6x3 and 9x2) need no other print.
2. **With the game's clock pauses do return, in sessions over 12.9 days (2^26 ticks), for `k7-8x5` and from 25.9 days `k4-6x4`** (72 of 288
   orders, +20%). One plain outlet belt must take 4.4 to 4.5 silicon/s, but smelters offer stored silicon only when the clock moves,
   every 8 or 16 ticks then, and miss the gaps: 3.75/s get out. Both seen in the server jar.
   **Use titanium conveyors for silicon outside**: then none of k=1 to 7 pauses again up to 51.8 days. After that `k7-8x5` loses
   about 1 tick in a million in an eighth of its orders.
3. **22 tiles for k=4 are impossible with the 136 candidates**: every order of every choice of outlets (312 prints) fails. Each has a state
   that repeats exactly: in 216 coal or sand leaves for ever, 96 jam. `results/k4-2x11.txt` names order, supply and state.
4. Real game: k=5 to 8 match on every tick (16 cases, 3.2 million ticks), so k=7 now ran there too. So do all 312 prints of 3.

Build: `cd explore/sim2 && cargo build --release` (no dependencies). `target/release/sim2` without arguments lists all.
- `run p.json...` measures like `tests/model-banks.mjs`. It also prints every tick a smelter paused after tick 6000.
  `--seconds N`, `--supply 1.2` (P11), `--via belt` (real supply belts), `--clock T`, `--tiles N` (placement order), `--json`.
- `drift p.json...` settles P8: Float timing for `--ticks` (default 1e9), all orders at once, until the state comes back exactly.
  `--coal F`, `--sand F`, `--fast` (titanium outside), `--clock T`, `--past-leaks`; `--order N,N,..` replays one order in `run`/`cases`.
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
- `drift(World, limit: u64, budget: u64, past_leaks: bool) -> Drift`; `Drift.{pauses, leak, repeat: Option<Repeat>, ...}`;
  `sweep(&Orders, limit, budget, runs: usize, past_leaks) -> Result<(Vec<(Part, Drift)>, Vec<Part>), String>` (done, left open)

**Compared with the v160.9 server jar** (whole state after every tick, 0 differences): 4,900 random prints, 10 million
ticks, including shuffled neighbors, stale and wrapping counters, clocks past 2^26 and mass drivers; all prints in
tests/fixtures/banks; three long runs of 2.8, 16.8 and 36.4 million ticks. Deliberate errors in the rules are noticed.
`cargo test --release` passes: 21 traces of silicon.json, all fields of all 46 of blocks.json, every measured fixture.

**Older findings**
5. P12, 20 minutes each: all orders are ok for `4x2` (1), `k2-6x2` (2), `k2-4x3` (4), `chain2` (16), `k3-6x3` and `k3-9x2` (96),
   `chain3` and `chain3-extra` (256), `k4-6x4` (288).
6. P11: four `side/` prints that are ok at their exact rate let silicon onto the belt with supply 1.2: `conveyor-1.5` and
   `titanium-conveyor-4.5`, belt first and smelter first. Armored ones stay ok at every rate, as do plain ones from 3/s and titanium at 9/s.
7. The game's clock is a 32-bit float. After 12.9 days in one session a bridge carries 7.5/s, after 26 days 3.75/s.
   Junctions and the smelter's dump timer get coarser too. "For ever" with bridges or junctions needs an ideal clock.
8. A mass driver costs 375, not 425 as in DISTRIBUTION.md. In blocks.json `dumpTimer` and `acceptTimer` are ticks *since*
   the timer fired, not the tick it fired as the comment in tests/block-traces.mjs says.

**What kind of claim**
- Proved in Bend: nothing. `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK` (not my work).
- Exhaustively computed: "exactly" in the table, and 3. Every order is covered, for ever, given the rules in model/BLOCKS.md.
  That skipping and covering change nothing is argued in src/drift.rs and orders.rs, and tested (`tests/drift.rs`).
- Seen, not settled: k=8 (every order, but a limited time), the 3 runs of k=6, and most coarse-clock runs (100 million ticks each;
  k=8 only 12 runs a case).

**Assumes / gaps**
- Placement order as in the file (22 tiles: also reversed and shuffled). A loaded save may change it (`--tiles`).
- 136 candidates is the list in explore/sat/results/new/k4-2x11.txt; that it is complete is that search's claim.
- Read from source only: which neighbor orders and counters really occur. Counters that wrap (over a year) are left out of `orders`.
- Not modelled: frame rates other than 60, short power, damage, other items.
- Mass driver angles round by map position; compared at one position. `tests/model-banks.mjs` can't test drivers at all.
- A port must be a distribution block of the print facing out of its box. Tiles with `"outside": true` are supply and don't count.
