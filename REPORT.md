NOT FINISHED: there is a better print with seven smelters, but that it keeps up is tested, not proved.

# Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text; no open arguments)

- model/SevenTwo.bend: `good : Tb.Good(7n, two())` and `ports : K.TwoPorts(two())`. The new print:
  8x5, 40 tiles, cost 627 (the table's 8x5: 667), two unloaders (the table's: three).
- model/SevenPrint.bend: the same two for `seven()`, another 8x5 of cost 730 with three unloaders. Superseded.
- model/SevenShare.bend: laws about numbers for a print whose supply is a tree of two phase conveyor ends,
  one with 3 smelters and a link, one with 4. Each kind of update keeps `Share`; `short_near` and
  `short_far`: a smelter with at most one sand means the print holds at most 1953 of 2000 steps of sand.
  No print of that shape was found, so these laws have no use yet.

Not proved for any print: `AnyUp(p, r)`, at any rate r.

# Tested: two() (explore/seven/k7-8x5-two.json, sim2 of t3/finish-bend-proof ae4d038)

- `sim2 adversary` at 10.5 a second: lumps, pauses, each inlet by itself; tiles placed, reversed and seven
  shuffled orders; both timings. No failure. At most 922 smelter-ticks lost (1766 for the table's print).
- The same at 9.05, 9.6 and 10.2 a second: no failure.
- `sim2 drift`, 100 million ticks, 40 runs each for six supplies: no pause in the second half. About half
  of the orders are left open. Files: results/two-adversary.txt, results/two-drift.txt.
- Not run in the real game. (0,1) and (7,0) are phase conveyors without a link: an exported file
  must store "linked to nowhere" for them.

# Table.seven() under uneven supply

`sim2 adversary` found no failure in the runs of claude/bend2-check a51e78f; I did not repeat them.

# Computed: other prints (explore/seven/net.cpp, small node only, large nodes not searched)

- One arrangement of the smelters on 8x5 works with at most two unloaders, that of two(); with at
  most one, none was found (237 of 240 arrangements finished). On 10x4 none. At most 3 phase links.
- No unloader for coal or sand (gates, belts, phase links): none on 8x5, 10x4, 20x2, 7x6, 14x3, all searched
  in full. None on 11x4 (at most 4 links) and 9x5 (at most 2). 8x6, 7x7, 12x4: none found, not finished.
- Unloaders set to one item only: none on 10x4 (at most 4) and 7x6 (at most 3); 8x5 (at most 4) not finished.

# Missing, and where to pick it up

AnyUp(two(), 210n). explore/seven/INVARIANT.md has the plan. two.cpp measures it: for coal, losing
guaranteed items and waiting for coal are far apart in total stock, so the way of model/Four*.bend should
do. For sand the total isn't enough, because C, F and G live on the two unloaders alone; a second
quantity is needed, and the step between the two cases is unsolved. The laws on unloaders it would
use are model/FourUp.bend and FiveTurns.bend of claude/bend2-three 6927806. A guess: two to three times
the size of the proof for four smelters, and it may fail at that step.

# Verdicts seen

ALL PROOFS CHECK: model/SevenTwo.bend, SevenPrint.bend, SevenShare.bend. No others were run.
