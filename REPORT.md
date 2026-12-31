NOT FINISHED: one press (score, copies and cost) and two presses (score and copies) are proved the best; for 3 to 6 presses the size limit is proved, but that the prints keep up is only tested.

PAUSED on 2026-12-31 at Blaise's wish, for three days.
Proved: one press (score, copies, cost) and two presses (score, copies) are the best; for three presses, that the turns of
presses A, B and C keep the whole invariant (PressFront3.turn_a, turn_b, PressTail3.turn_c). All with their verdict seen.
Running: nothing; no search or check was cut off.
Next: the turns of belts 4, 7, 8 and 9, the sinks and the unloader keep PressState3.Good (from PressDrain, PressFlow, PressLift and
the laws of PressSums3Belt, Lift and Held); then the tick, all ticks, and that the compiled 8x2 is this plant. The proof has
graphite sorters, the fixture k3-8x2.json inverted coal sorters: one of the two has to change.

Session bend2-graphite: the smallest prints for 1 to 6 graphite presses, Serpulo, v160.9.

## Proved (`--verdict` printed ALL PROOFS CHECK on the present text of every file in explore/graphite/verify.txt)
No open argument in any of these.
- PressLeast.best_one_cost: for every request above 0 and up to 2/3 graphite a second with enough coal, one copy of the 3x2 (6 tiles,
  cost 107) meets it for all arrivals that keep the guarantee, every order of neighbours, both timings; and whatever else meets it, in any
  number of copies, scores higher, or the same with more copies, or the same with as many and a total cost no lower.
- PressBest2.best_two: for every request above 2/3 and up to 4/3 a second with enough coal, `GenBest.Best` holds for the 5x2 (10 tiles,
  cost 215) in one copy: it meets the request, and nothing that does scores lower, or the same with fewer copies.
- PressFirst.one_press : `GenUp.AnyUp(Rs.graphite(), PressMade.print(), R.Rate{2n, 2n})` and
  PressFirst2.two_presses : `GenUp.AnyUp(Rs.graphite(), PressMade2.print(), R.Rate{4n, 2n})`: the prints keep up at every rate up to
  2/3 and 4/3 a second. With r = rn / (1 + rp) one press is never behind by more than 4 graphite, two by no more than 12.
- PressSize.six: a legal print for graphite has 6 tiles or more. PressCheap.dearest: a print that works costs 107 or more.
- FloorGraphite.graphite_size, graphite_floor (session floor): m presses' work needs 6, 10, 16, 20, 24, 30, 36 tiles for m = 1 to 7. Our
  prints for 1 to 6 have exactly these sizes. So for 3 to 6 presses only `AnyUp` of the print is missing for `GenBest.best_for`.
Useful for others: PressAim.busy_handed (any recipe with one kind of machine: the machines that may work are at most those that a block
other than a belt touches or a belt points at), PressMade2.permute_four and four_by (a block with four neighbours in any order),
PressClock (a craft of 90 ticks never takes longer).
Steps for two presses: PressShare (what each press gets of the supply), PressSort (the sorter), PressTwin (state and invariant), PressOven,
PressAway, PressBring, PressLoop2 (turns of the blocks), PressFeed2, PressTick2 (a tick), PressAny2 (all ticks), PressMade2 (the
compiled print is that plant for every order), PressUp2 (fractions).

Copied unchanged: GenBlocks, GenLaw, GenRecipes, GenUp, GenCopies, GenBest, GEN.md and tests/model/gen.bend from claude/bend2-recipe
bdcfb3e; KilnSize from claude/bend2-metaglass 82b6d96; 28 files Floor*.bend and tests/model/floorgraphite.bend from
claude/bend2-floor 16ff6b50 (their verdicts seen here too).

## Found and tested, not proved: tests/fixtures/banks/graphite/README.md
3x2, 5x2, 8x2, 5x4, 6x4, 5x6 (6, 10, 16, 20, 24, 30 tiles; costs 107, 215, 379, 431, 594, 650). Smaller than what the calculator makes for 2
to 6 presses. All orders of neighbours, lumpy supply with pauses, three building orders, both timings, and 468 cases in the real game.
The costs are the least for these sizes by two separate searches (explore/graphite/sim and claude/bend2-finder a7fe78f).
Two earlier prints were dropped because they jam for good: k3 when supply pauses (found by bend2-overdrive), k5 even under supply the law
allows. The patterns are in explore/graphite/sim/cases.

## Missing, and where to pick it up
1. AnyUp for the 8x2 (three presses), then 5x4, 6x4, 5x6. Begun in Bend: PressLift.lifter_turn says, for every order of
   neighbours, all that the unloader can do in one turn and when (steps: PressRank, PressPick, PressTrio, PressDrop, PressTries, PressHoist).
   Computed: with up to 200 of cost besides the presses, every 16-tile print without an unloader jams (8 in 4x4, none in 8x2), so the unloader is needed. The three presses' lag must be counted together:
   below full speed press A works ahead. The sums are done: the laws of PressSums3Tick, Press, Belt, Lift and Held say that each of 69 steps (supply, a
   press, the coal belt with its sorter, the unloader) keeps the 56 bounds of PressSums3, so the lag stays under 1403 ticks of work
   (explore/graphite/proof/sums3.py finds the certificates, PressSift.keeps proves the check right; both work for any such system).
   The first list of steps lacked ticks in which two coal enter the belt at once (BLOCKS.md, belts: minitem is stale). Now trial3_ghost.py follows
   random runs of a Python model turn by turn: in 120000 ticks every turn was one of the steps. That model wasn't compared with the simulator.
   PressState3.Coming has clauses for those ticks; the same runs keep them.
   What each turn of the three belts does is proved too, whatever the state (PressDrain.turn4 and turn8, PressFlow.turn7 with the first sorter),
   and how a press hands out graphite for every order of its neighbours (PressOffers.laid0, laid1, refused0 to refused2), and all a press can do in its turn (PressBake). PressState3 states the whole
   invariant, and PressFront3.turn_a, turn_b and PressTail3.turn_c prove that the turns of the three presses keep it. (Commit edd570b7 claimed turn_c, but its
   file lacked it; put right in the next commit.) Missing: the same for the belts and the unloader, that graphite never piles
   up to 10, the tick, and that the compiled print is this plant. claude/bend2-auto's checked certificates would do all
   larger prints at once, but take silicon only and no unloader, junction or router. With AnyUp, best_for and graphite_size give
   the best answer at once, as in PressBest2.
2. Least cost for two presses: exclude 210 to 214, two presses with at most two blocks of 4 together: conveyor (1), titanium, armored or
   plastanium conveyor, junction, router (3), sorter (4). PressAim and PressDear are the pattern.
Two copies side by side don't help: the law allows one inlet for coal (GenLaw.enough, P10), so 10x2 out of two 5x2 isn't legal.

Scripts: explore/graphite/proof/chk.sh NAME writes the model/Press*.bend files from their sources and checks one. The sources use
the shorthands of pre.py. explore/graphite/sim: `press-search jams RUNS print.json` for lumpy supply, `sh game/prints.sh print.json` for the game.
