FINISHED: irregular supply. No filed print of k=1 to 5 was found to fall behind for good; for 4x2, all three of k=2 and k3-6x3 that is exact.

Rule: per tick an inlet brings 0 or 1 item, each inlet on its own, but at least floor(r t) in every stretch of t ticks in which its
backlog (at most 5) isn't full; r is the use. Method, its reasons and its tests: `explore/sim2/irregular/README.md`.
**Nothing here is proved in Bend.** "Exact" is exhaustive computing with the rules of model/BLOCKS.md; "searched" is no proof.

| k | print | falls behind for good? | kind | size |
|---|---|---|---|---|
| 1 | 4x2 | never | exact | 8.9 million states for coal, 5.1 for sand |
| 2 | k2-2x6-cost127 | never | exact | 45 and 21 million |
| 2 | k2-4x3 | never | exact | 23 and 108 million |
| 2 | k2-6x2 | never | exact | 193 and 21 million |
| 3 | k3-6x3 | never | exact | 122 and 42 million |
| 3 | k3-9x2 | no failure found | searched | 600 beams in each timing, 2.2 billion ticks, all 96 orders |
| 4 | k4-6x4 | no failure found | searched | 600 beams in each timing, 2.9 billion ticks, all 288 orders |
| 5 | k5-7x4 | no failure found | searched | 300 beams in each timing, 1.5 billion ticks, 300 random ones of 110,592 orders |
| 6 to 10 | k6-7x5, k7-8x5, k8-9x5, k9-9x6, k10-10x6 | **not run** | | |
| 2 | explore/law/k2-cost126 | **FAILS**, both timings | exact repeat | and in the server jar, 20,000 of 20,000 ticks equal |

1. **"Exact" covers** both timings, every placement order, every neighbor order and every start of the counters, from an empty print on, with
   supply r. Only a bounded number of smelter-ticks is lost and nothing but silicon leaves. It follows coal, sand and silicon one at a time and
   allows more than can happen, so a pass holds for the real print. A larger supply is a special case of r.
2. **k2-cost126 fails**: coal in each of the first 13 ticks, then both inlets bring the least they may (3 and 6 a second). Smelter A's
   silicon gets onto the coal belt where coal is thin and stands before the gate, which nobody can take it from. No silicon from tick 1037 on.
   Pattern: `explore/sim2/irregular/k2-cost126.case.txt`. It still fails with 5.25% more than r; from 5.5% on none was found (300 beams, `Nominal`).
3. **Searches**: each beam plays 20 legs of up to 4,000 ticks and repeats what hurt most; then new searches start from the state that lost the most.
   They lose work at the start, then at most 19 more smelter-ticks, then nothing. In k=4 and 5 up to 85 smelter-ticks were lost after tick 6,000, but no loss
   could be repeated. The placement order was the file's. All output: `explore/sim2/irregular/search.txt`, `exact.txt`.
4. **For the rule**: these results give no reason against it for k=1 to 5, and it tells k2-cost126 from the others, which random arrivals did not.
   For k=4 and 5 that rests on search, and k=6 to 10 are open.

**What kind of claim**
- Proved in Bend: nothing.
- Computed only: the table. That following one item at a time is enough is argued at the top of `src/split.rs`, not proved. Tested: every tick of 144
  random runs (6 prints, 60,000 ticks, shuffled orders, both timings) is a step it allows; with 4% less than r it finds 4x2 failing.
- Computed only, earlier task: pauses (P8 for k=1 to 7) stop with a constant supply, and no 22-tile print for k=4 among 136
  candidates works. `explore/pauses/README.md`; k=8 (the old 8x6) isn't settled there.
- The rules: 0 differences with the server jar over 4,900 random prints and 10 million ticks, and the failing pattern above.

**Unfinished, and where to pick it up**
- k3-9x2 exact: the check is written (an unloader moves coal and sand between two smelters) and its steps are tested against real runs. The
  coal part didn't end in 70 processor minutes, when I stopped it; sand hasn't been started. Pick up: `sh explore/sim2/irregular/run.sh exact tests/fixtures/banks/tricks/k3-9x2.json`.
- k=4 and 5 exact: `World::apart` refuses their phase conveyors, and the counts of 4 smelters (11^4) times a line's states are too many for
  the bit sets of `src/split.rs`. Missing: a bridge as part of a supply line, and a way to leave a smelter out. A counting law as in
  `model/Behind.bend` (branch claude/bend-three) for this supply would do without.
- k=6 to 10: `sh explore/sim2/irregular/run.sh search PRINT...` (minutes each, `BEAMS=200` for less).
- A Bend proof for the supply rule itself: not started here.

**Use** (`cd explore/sim2 && cargo build --release`; `target/release/sim2` lists every option)
- `sim2 split p.json`: exact. `sim2 adversary [--count N] [--stages N] [--supply F] p.json`: search; `--ticks N` writes a failure for `game/run.sh`.
- `adversary::search(impl Fn(u64) -> World + Sync, Effort, seed: u64) -> Found`; `shorten(&World, &Failure) -> Failure`
- `adversary::chase(&World, Effort, stages: usize, seed: u64) -> (Vec<u64>, Option<Failure>, u64)`
- `split::Line::new(&World, item: u8, limit: usize) -> Result<Line, String>`; `split::decide(&Line, Option<[usize; 2]>) -> Verdict`
- `split::vent(&World, &[(usize, usize, u8)], limit: usize) -> Result<Vec<Vent>, String>`
- `World::apart(&self) -> Result<Vec<(usize, usize, u8)>, String>`; `World::bring(&mut self, feed: usize, item: bool)`
