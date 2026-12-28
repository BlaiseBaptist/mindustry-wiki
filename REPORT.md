INTERIM: irregular supply (new task). k=1, 2 (cost 127) and k2-4x3 never fall behind for good, exact; k2-cost126 jams, also in the server jar. Below: the task before.

Causes tick by tick, scripts and all results: `explore/pauses/README.md`.

**Do pauses keep coming back?** Every neighbor order and counter start; exact supply, +20%, +50%, coal x3, sand x1.8; direct and by belt.

| k | print | orders | with an exact clock | last pause (tick), most ticks lost after 100 s |
|---|---|---|---|---|
| 1, 2, 2, 3 | 4x2, k2-4x3, k2-6x2, k3-6x3 | 1, 4, 2, 96 | no: state repeats exactly, no pauses | 720, 0 |
| 3 | k3-9x2 | 96 | no, repeats exactly | 22.9 million, 24 |
| 4 | k4-6x4 (24 tiles) | 288 | no, repeats exactly | 5.6 million, 20 |
| 5 | k5-7x4 | 110,592 | no, repeats exactly | 22.4 million, 75 |
| 6 | k6-7x5 | 15,925,248 | no, repeats exactly; 3 of 356 runs only followed for 10 billion ticks | 14 million, 33 |
| 7 | k7-8x5 | 382,205,952 | no, repeats exactly | 14 million, 45 |
| 8 | k8-8x6 | 1.17 x 10^12 | none seen later within 150 million ticks (one case 400); **not settled**: no exact repeat | 53.2 million, 92 |

1. **With an exact clock P8 holds for k=1 to 5 and 7**, and for k=6 but for those 3 runs. Late pauses (also those reported before for `chain2`
   and `chain3`) happen once: the smelters shift apart and stay apart. So k=4 at 24 and k=3 at 18 (6x3 and 9x2) need no other print.
2. **With the game's 32-bit clock pauses return in long sessions**: `k7-8x5` from 12.9 days (2^26 ticks), `k4-6x4` from 25.9 days (at +20%
   72 of 288 orders). One plain outlet belt must take 4.4 to 4.5 silicon/s, but a smelter offers stored silicon only when the clock moves,
   then every 8 or 16 ticks, and misses the gaps: 3.75/s get out. Both seen in the server jar with the clock from 2^27. **Titanium conveyors for the silicon outside
   cure it**: k=1 to 7 then have no returning pause up to 51.8 days. After that `k7-8x5` loses about a tick in a million in 1/8 of its orders.
3. **None of the 136 candidates for k=4 in 22 tiles works**: every order of every choice of outlets (312 prints) fails. Each has a state that
   repeats exactly: in 216 coal or sand leaves for ever, 96 jam. `explore/pauses/results/k4-2x11.txt` names order, supply and state.
4. Server jar: k=5 to 8 match on every tick (16 cases, 3.2 million ticks; the first time for k=7), and all 312 prints of 3 for 6,000 ticks.
5. A bridge carries 7.5/s after 12.9 days in one session and 3.75/s after 26. "For ever" with bridges or junctions needs an ideal clock.
6. P11: `side/` prints `conveyor-1.5` and `titanium-conveyor-4.5` let silicon onto the belt with supply 1.2. Armored ones never do.
7. A mass driver costs 375, not 425 as in DISTRIBUTION.md.

**Use** (`cd explore/sim2 && cargo build --release`; without arguments `target/release/sim2` lists every option)
- `run p.json` measures, `drift p.json` settles P8 for all orders at once, `orders` tries them one by one, `forever` uses Nominal timing.
  `cases` or `fuzz` with `game/run.sh` compare with the server jar. `--order N,N,..` replays an order that `drift` names.
- `Print::parse(&str) -> Result<Print, String>`; `Print::measure(&self, &Options, seconds: u64) -> Result<Report, String>`
- `Print::forever(&self, &Options, limit: u64) -> Result<Forever, String>`; `Print::site(&self, &Options) -> Result<(Site, Vec<String>), String>`
- `World::new(&Site, &Options) -> Result<World, String>`; `World::tick(&mut self)`; `World::key(&self, &mut Vec<u32>)`
- `Orders::new(&Site, &Options) -> Result<Orders, String>`; `count(&self) -> u128`; `world(u128) -> World`; `sample(u64) -> World`
- `drift(World, limit: u64, budget: u64, past_leaks: bool) -> Drift`
- `sweep(&Orders, limit: u64, budget: u64, runs: usize, past_leaks: bool) -> Result<(Vec<(Part, Drift)>, Vec<Part>), String>` (done, left open)

**What kind of claim**
- Proved in Bend: nothing here. `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK` when I ran it; it isn't my work.
- Exhaustively computed: "repeats exactly", and 3; for ever and for every order, given the rules in model/BLOCKS.md. That skipping rounds
  and covering orders change nothing is argued in the code and tested against plain simulation (`tests/drift.rs`), not proved.
- Only seen: k=8, the 3 runs of k=6, and most runs with a coarse clock (100 million ticks; for k=8 only 12 runs a case).
- The rules: 0 differences with the server jar over 4,900 random prints and 10 million ticks, plus runs up to 36.4 million ticks.

**Gaps**
- Placement order as in the file (22 tiles: also reversed and one shuffled order). A loaded save may change it (`--tiles`).
- That the 136 candidates are all there are is the claim of explore/sat, not checked here.
- From source only: which orders and counters really occur. Left out: counters that wrap (over a year), frame rates other than 60,
  short power, damage. Mass drivers were compared at one map position.
