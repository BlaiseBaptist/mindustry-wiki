NOT FINISHED: one compressor is complete (proved); two are written out and wait for the last kernel runs; three and more have tested prints, but no proof that they keep up.

# Plastanium (session bend2-plast, issue #75)

## Prints (tests/fixtures/banks/plast)
| compressors | print | tiles | cost | keeps up | smaller one | calculator: score, cost |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 2x4 | 8 | 346 | proved | none, proved | 9, 348 |
| 2 | 4x3 | 12 | 694 | proved | none, proved | 15, 729 |
| 3 | 5x4 | 20 | 1054 | tested | none found; at least 16 proved | 36, 1458 |
| 4 | 5x5 | 25 | 1397 | tested | none found; at least 20 proved | 36, 1458 |
| 5 | 6x5 | 30 | 1788 | tested | none found; at least 26 proved | 48, 2011 |
| 6 | 6x6 | 36 | 2216 | tested | none found; at least 30 proved | 60, 2479 |

Kernel runs still open: PlastRise, PlastSecond, PlastTop, tests/model/plast.bend. Until then two is only quick-checked.

## Proved (kernel said ALL PROOFS CHECK, seen on the final text, but for those above; files in explore/plast/verify.txt)
- PlastFirst.one_compressor, PlastSecond.two_compressors: `GenUp.AnyUp` up to 1 and up to 2 plastanium a second. Any
  arrivals that keep the guarantee, every neighbour order, both timings. No open argument.
- PlastSize.plast_floor: with 1 to 8 compressors at least 8, 12, 16, 20, 26, 30, 31, 35 tiles. Large power nodes,
  pipes and every block of GenBlocks count.
- PlastBest.one_best (not zero, up to 1 a second), PlastTop.two_best (over 1, up to 2): one copy of the print is `Wet.Best`,
  so it works and nothing scores lower, or the same with fewer copies. Both used on plain numbers in tests/model/plast.bend.
- Under the game's floats the law counts the compressors' work (60 ticks a plastanium), as GEN.md defines it, since a
  craft now and then takes 61 ticks.

## Not proved
- The least cost (346, 694, ...) is what the search found. For one compressor I only see room for a print of 345
  (one conveyor as inlet and outlet at once); no proof excludes it.
- Prints for three and more: only computed and tested.
- `best` takes as arguments that the supply has enough titanium and oil (`fit`, `oil`); nothing else is assumed.

## Tested (explore/plast/test.sh, game.sh, both timings)
- Uneven supply, neighbour orders, tiles as placed, reversed and in random orders, lumps with long pauses, each inlet by
  itself: k1 to k6 passed. Real game, 54 cases each: k1, k2, k3, k5 of 7200 ticks, k4, k6 of 3600; no tick differs.
- k4, nominal timing: 768 of 1152 neighbour orders repeat at full speed for ever; the other 384 show no repeat, but no
  pause in 1,000,000 ticks. k6: of 600 random orders 312 repeat at full speed, 288 no repeat, no pause in 200,000.
- Found and thrown out: a 5x5 for four of cost 1392 (jams), a 6x6 for six of cost 2211 (titanium leaks out).

## Searched (computed, explore/plast/finder and scan.sh, results/)
- None smaller for 1 and 2; for 3 none below 20 tiles, for 4 none in 17 to 24, for 5 none in 25 to 28, for 6 none in 30 to 35.
  The search leaves out prints that its quick tests reject, so "none found" is no proof.

## Files not mine
- model/GenLiquids.bend replaced by the one of claude/bend2-recipe ab3fac92 (as the coordinating session said).
- PressOrder, PressRound (claude/bend2-graphite fb20c37a), PressSeats, PressTurns (b6e99382): unchanged.
- FloorDoors, Fine, Flood, Flow, Ground, Hand, Kind, Lift, Limit, Made, Need, Pass, Print, Rim, Room, Rows, Site, Slope,
  Still, Sums, Table, Take, Tick, Touch, Work, KilnSize (claude/bend2-floor e92e5fc3): unchanged.
- PlastPlan holds a copy of the "four neighbours" lemmas of PressMade2 (claude/bend2-graphite).
- explore/sim2: added `write_lumpy`, `--lumpy SEED`, and `orders` now says whether an order without a repeat pauses.
- The Plast*.bend files are written by explore/plast/proof (`chk.sh NAME` writes and checks). One kernel run takes up
  to 11 GB, so run them one at a time.
