# Which silicon blueprint is best, and what is proved

**The official law is `Rule.works` in `model/Rule.bend`** (decided on 28 December 2026): a print must keep its request however unevenly
coal and sand arrive, as long as they don't fall behind the guaranteed rate. **The proofs have not been updated to it.** Everything below
that is called proved is about the earlier law, `Law.works`, which asks for steady supplies only. `Rule.works` implies `Law.works`
(`works_steady`), so the size limits hold for the new law too. What has to be proved again is that each print runs, also for the 4x2 and
the 2x6. Until then no answer is proved under the new law. By an exact computer check the 4x2 and the 2x6 do meet its supply rule; the
6x3 of cost 185, the 6x4 of cost 277 and all prints for six and more smelters haven't been checked (claude/bend-blocks 7906655,
`explore/sim2/irregular/README.md`).

`model/Law.bend` and `model/Blocks.bend` hold the earlier law and the game's rules.

The question: for a calculator request (silicon a second, and the coal and sand it may use), which blueprint, in how many copies, has the
lowest score: width x height x copies x 1.2^(copies - 1)? `model/Law.bend` says what "works" means. "Proved" below means that
`bend FILE --verdict` printed exactly `ALL PROOFS CHECK`.

## The result

- **Up to 3 silicon a second the answer is proved under `Law.works`, with nothing left to assume.** Up to 1.5 it is the 4x2 (8 tiles), above that the 2x6
  (12 tiles). For every such request whose coal and sand suffice, the print works, and no design in any number of copies has a lower
  score, or the same score with fewer copies. That this print is also the cheapest of its score is not proved.
- **Above 3 the theorem has two kinds of open arguments** (`Top.top` in `model/Top.bend`): `Run(q)`, that the chosen print runs, and
  `Rooms(q)`, that nothing smaller works where the proved size limit is too low. The prints are tested, not proved.

| silicon a second | print | tiles | proved lower limit, one copy | runs |
| --- | --- | --- | --- | --- |
| up to 1.5 | 4x2 | 8 | 8 | proved |
| up to 3 | 2x6 | 12 | 12 | proved |
| up to 4.5 | 6x3 | 18 | 15 | tested |
| up to 6 | 6x4 | 24 | 19 | tested |
| up to 7.5 | 7x4 | 28 | 24 | tested |
| up to 7.95 | 8x4 | 32 | 28 | tested |
| up to 9 | 7x5 | 35 | 28 | tested |
| up to 10.5 | 8x5 | 40 | 33 | tested |
| up to 12 | 9x5 | 45 | 37 | tested |
| up to 13.5 | 10x5 | 50 | 41 | tested, some long runs open |
| up to 15 | two 7x4 | 2 x 28 | 46 | tested |

Larger requests get the best row and number of copies from the same table.

## The last changes

**One and two smelters.** `model/FourRuns.bend` proves that the 4x2 runs for every request, supply and neighbour order (from
claude/bend-fable-whole c0b9ef0, where its generator is, `explore/fable-whole/fourruns`; only the last step is changed).
`model/Certain.bend` has `certain_one` and `certain_two`, the result for one and for two smelters. New: `tests/model/certain.bend`.

**Any supply pattern.** `model/AnySupply.bend` (claude/bend-timing 0573b34, unchanged; it also refutes the print of cost 126): a second, stricter law beside `Law.keeps`, for
supply that comes in any pattern with a guaranteed rate. Proved: for a legal design it implies `Law.keeps` and `Law.runs`, and it can be
decided for every design. `Home.best_by_rule`, the search over all designs, needs four facts about such a rule. This closes the decision.
Two are not proved for it: that it carries over to a design that runs the same (`same`), and that it survives settling the inlet rates
(`settles`).

**Reader's report.** `explore/reader`: a report by someone who read the law without having written it, with examples. A note at its top
says what has changed since.

**Table.**
- The unit of rate is now 0.05 silicon a second (it was 0.15), so 30 units are a smelter. From claude/bend-rooms 93f44f8, joined with
  `KeepUp`, `RowRuns`, `SevenRuns` and `Certain`.
- `Top.bend` uses the better size limit of `model/Slope.bend`.
- Place 11: k6-8x4-eight, up to 7.95 a second, in place of an earlier 8x4. It makes 8.0 in the game in both build orders. But at exactly
  8.0 with the game's rounding, runs of 400 million ticks fall behind without end, so `Run` would be false there and the row stops at 7.95.
  That it runs up to 7.95 is tested only; just below 8.0 (7.99 and 7.999) no failure was seen.
- Row 9: the 10x5 of 50 tiles, cost 870, for the 9x6 of 54. It passed 8 of 8 real-game runs and 9 of 14 long simulator runs; the five at
  1.02, 1.05 and 1.2 times the supply had not ended. A form with a sorter for the overflow gate costs 868 and is untested.
- Row 10 is out: the pauses of the 10x6 come back for ever in the long simulator runs of claude/bend-tricks (c9d2f94); our own run to
  confirm it did not finish. Its file stays as a fixture.
- `k9-9x6.json` is removed and `p_k9_9x6` is replaced by `p_k9_10x5` everywhere. `explore/law/prints.py` reads a print's own rate.

## Verdicts

Every file under `model/` and `tests/model/` is checked by `tests/general-proofs.mjs`. Each file takes up to a few minutes;
four at a time is safe with 32 GB of memory.

## Open problem in the tests

`tests/model-blockfile.mjs` does not finish: it keeps one core busy without completing a test, and was stopped after an hour. The cause isn't
known. It passed earlier with the same `model/BlockFile.bend`. The proofs about that file are not affected. The trace tests share
`build/tmpconfig`: run `model-traces` and `block-traces` one after the other, and delete `settings.bin` there if a run was interrupted.

## What the paste test found

`tests/model-paste.mjs` pastes files into the real game and compares what stands with `BlockPlace.built`. It is unfinished work: of 100 files,
16 differ. All 16 are made-up edge cases: the game links power nodes that name no valid link by itself, drops bad, repeated or surplus
node links, and keeps one diagonal bridge link that can't work. Every silicon print in that run came out as `built` says. The prints
filed later (2x6, the cheaper 6x3 and 6x4, 8x4, 10x5) were not in it. Next step: give `built` the game's own node linking, or limit it
to files that list all links.

## Unfinished work, by branch

Each branch has a REPORT.md with details. The branches are not merged; they are drafts by cloud sessions.

**Running proofs.** The aim is always `KeepUp(print, largest rate)` of `model/KeepUp.bend`; `row_run` then gives `Table.Runs`, as
`model/RowRuns.bend` does for two smelters. Then add a law like `certain_two`, once the size limit is closed too.

| smelters | branch, commit | state | next step |
| --- | --- | --- | --- |
| 3, the table's 6x3 (cost 185) | claude/bend-keep 240a90c | invariant tested, nothing proved about this print | write `model/ThreeCheap.bend` after `ThreeRuns.bend`, with `SixByFourHalf.bend` for the outlets |
| 3, another 6x3 (cost 192) | claude/bend-three 6d2e02e | the update loop of one tick is proved (`ThreeRuns.loop_is`) | the feeds, the end of a tick, then `Behind.counted_by`. The nearest to done; the table would then take this print |
| 4, the 6x4 (cost 277) | claude/bend-more 05a896b | start state and supply lines proved, 4 of 13 block visits | the other nine visits; steps in `explore/more/SIXBYFOUR.md` |
| 5, the 7x4 | claude/bend-five 908dd2a | nothing proved; the race between its unloaders is open | a bound on the turns that pass smelter 6 by, `explore/five/INVARIANT.md`; or a 28-tile print without unloaders |
| 6, the 8x4 | claude/bend-eight 99edff7 | its row checks are proved; falls behind at exactly 8.0 | an invariant for 7.95; `explore/eight` |
| 7, the 8x5 | claude/bend-seven ac26ad8 | all but one tested claim proved (`SevenRuns.AllKeepUp`) | prove that claim |
| 8 and 9 | none | not started | |

**Size limits.**

| topic | branch, commit | state | next step |
| --- | --- | --- | --- |
| 18, 24, 28 tiles for 3, 4, 5 smelters (`touches`, the flow fact) | claude/bend-flow 083804a | `touches` in `model/SharedSize.bend` is not the right form; the report has the corrected one. 24 is proved from three open facts (`NoLeak`, `NoCross`, `Last`); designs with spare smelters are proved outright | repair the end of `model/Flow.bend` from `explore/shared/flow-next.txt`, then prove `NoLeak` and `NoCross` |
| no crossed inlets (`crossed`) | claude/bend-crossed 843de7e | reported proved for every legal design: item paths, a mover at each smelter for coal, sand and silicon, enough makers | use `contacts` and `all_needed` in `Flow.bend` |
| `Last`: four smelters in 11x2 (`strips`) | claude/bend-strips d46f484 | the step from one bad run to "never works" is proved, 28 designs refuted; the other candidates fail by computation | a law for other build orders and one for mirror images, then the remaining designs, about 90 core hours |
| 32 tiles for 6, 36 for 7 (`SmallSize`) | claude/bend-small c30de83 | does not pass: `small_six` and `small_seven` run out of kernel fuel. Computed | put the last step into a law over variables, as `box_first` and `clean_from` do for the scans |
| 26, 30, 36, 40 tiles for 5 to 8 without the flow fact (`scan`) | claude/bend-scan 9282bb9 | written, no verdict seen | run `--verdict` on `ScanSize.bend` and `ScanEight.bend`, one at a time |
| the limits for 3 to 6 joined to `Top` | claude/bend-rooms 93f44f8 | `Needs.bend` and `Five.bend`, left out here: they rest on `touches` as it stands | restate them with the corrected fact |
| 42 tiles for 8 | claude/bend-sat2 9428f18 | computed only | |
| 8x4 above 8.0, and 17x2 | claude/bend-small c30de83 | searches stopped part way, nothing found | needed to know whether 35 is right for 8 to 9 a second |

## What to do first

0. Prove `AnySupply.keeps_any` for the 4x2 and the 2x6, and state `Certain` and `Top` with `Rule.works`.
1. Finish `model/ThreeRuns.bend` (claude/bend-three) and `model/Flow.bend` (claude/bend-flow). Together they would settle 3 to 4.5 silicon a
   second, the next range.
2. Look at the open long runs of the 10x5. If one fails, take row 9 out as row 10 was.
3. Find a print for ten smelters. The size limit is 46 tiles.

`model/Chain.bend` on claude/bend-flow imports names from `Final` that are now in `Yield`; take the snapshot's `Chain.bend` when you go on.
The branches count rates in the old unit of 0.15; only claude/bend-rooms has the new one.
