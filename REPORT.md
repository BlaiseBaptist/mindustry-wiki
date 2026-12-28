FINISHED (paused on request, the goal is not reached)
The 7x4 for k = 5 is NOT proved to keep up. The race at its unloaders is open. model/FiveRuns.bend and its test were not written.

Branch claude/bend-five: t3/bend-laws-snapshot b1cb308 with claude/bend-more 5e2f5d4 and claude/bend-two ace3864 merged.
Law.bend, Blocks.bend and Table.bend are the snapshot's.

## Proved in Bend
- Nothing new for k = 5.
- From the merged branches: model/TwoRuns.bend (two_keep_up: Behind.Steady for the k = 2 print, no open argument) and
  model/FourUp.bend (turn_comes, pull_is, lifter_is, fore_key: what an unloader does in any plant whose gates hold flip bits).

## Bend files this branch adds to the snapshot
`--verdict` printed ALL PROOFS CHECK in this last round for: model/Arrive, Behind, Drift, FourUp, Moves, Oven, Quad, Stock, TwoRuns;
tests/model/fourup; explore/more/sim/drive, explore/three/sim/drive, explore/two/show.
- tests/model/tworuns.bend: ALL PROOFS CHECK in this last round too.
- explore/two/head.bend does NOT check by itself: it is the head of a generated file, a part for explore/two/gen.py.
The files that come from the snapshot unchanged were not checked again here.

## Computed or tested only (explore/five, explore/five/INVARIANT.md)
- No failing luck, supply or timing was found: 2,349 runs of 40,000 ticks and 278 of 600,000, at most 1,594 smelter-ticks behind.
- Coal and sand need separate marks. Coal is refused only from 1,994 held, a smelter lacks it only up to 1,725; sand 1,247 and 732.
- A backlog of coal was only seen when 1, 4, 6 and 7 lack at most 6.8 together.
- One-tick tests from made-up states: the clauses `queue` and `nine` are nearly kept (they miss by 0.7 and 0.06 at most); `fill`,
  `four`, `over` and the two balance clauses are not kept.
All figures are what hill climbing found, not bounds.

## Unfinished: go on in explore/five/INVARIANT.md and explore/five/sim/src/inv.rs
- The case left: coal is jammed and smelter 6 is not strictly the fullest neighbour of an unloader, so a turn takes nothing from 6.
  Missing is a bound on how many such turns pass before the backlog is full.
- The marks force this: 9 is served last, so a refusal must mean that at most about 14 coal are missing. Known clauses give about 20.
- No clause for sand was tried. No Bend was begun.
- A 28-tile print without unloaders would avoid the race; none was known when this stopped.
