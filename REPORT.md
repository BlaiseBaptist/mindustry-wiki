PAUSED: the 6x4 for four smelters without an unloader (cost 277, model/SixByFour.bend). Branch claude/bend-more.
The goal is NOT reached: neither Behind.Steady nor Runs(4, q) is proved for this print. Stopped on request; k = 5 not begun.

## Proved in Bend for the 6x4, no assumption left open unless named here
- SixByFour.bend `good() -> X.Good(4n, four())`: the row checks.
- SixByFourPlant.bend `init_is(+t, l, +coal, +sand)`: the start state, for every timing, luck and supply.
- SixByFourBelts.bend: the belts' speeds and when they are open.
- SixByFourOrder.bend `visit_k, sleep_k, wake_k, due_k`: the update list. Open: h, the list's facts (Ord) before the step.
- SixByFourState.bend `turned(.., fl)`: only the gates' flip bits change. Open: fl, Moves.Flipped.
- SixByFourCalm.bend `visit_12 .. visit_15(e, n, z, rest, g, h)`: 4 of 13 visits keep all facts. Open: g (Gear), h (Facts).
- SixByFourCoal, SixByFourSand (line_*, sand_*: the supply lines) and SixByFourHalf (side_*, back_*: silicon stops no smelter):
  laws on numbers only. Open: that the print's counts obey their arguments (Going, Rest, Half); no visit of a smelter shows it yet.
Nothing above says that the print keeps up; the facts in SixByFourState are a plan that 9 visits still have to confirm.

## Unfinished: go on in model/SixByFourRoads.bend (not on the branch, its draft does not check: explore/more/gen/roads.py)
Missing: the visits of belts 1, 6, 9, smelters 0, 3, 7, 8 and bridge ends 2, 11; a whole tick; the first tick; Steady; Runs by
claude/bend-keep's row_run. Steps and traps: explore/more/SIXBYFOUR.md. Not begun: tests/model/sixbyfour.bend, 28 tiles for k = 5.

## Only tested (Rust), not proved
It keeps up in 13,986 runs (any request, close rates above the use, both timings, all orders), at most 1,225 smelter-ticks behind;
the machine equals the compiled B.step on it for 72,000 ticks.

## Verdicts of the files
- --verdict seen to pass: SixByFour, Plant, Coal, Sand, Half, Calm. SixByFourBelts and SixByFourState were changed a little after
  their last --verdict; since then only the plain check of these two passed. SixByFourOrder has had only the plain check.
- A run of --verdict over all 119 .bend files was stopped at 39. 36 passed. Not: LAWS.bend (8 TODOs), Serving.bend (1 TODO),
  explore/fable-floor/small/hand.bend (its imports are not there). None is of this task. The other 80 were not run again.

# The task before: the prints with unloaders, 6x4 and 7x4. Runs is NOT proved for them.
## Proved in Bend: model/FourUp.bend (--verdict prints ALL PROOFS CHECK, 15 s)
For every plant, luck, neighbour order and state whose gates hold flip bits (Moves.Valves). No other assumption.
- turn_comes(+last, +i, +ps, +parts, +cells, +me, +e: M.Yes(can(ps, parts, cells, me, i))) ->
  Served(last, i, ps, parts, cells, me, B.choose(None{}, last, ps, parts, cells, me))
  An unset unloader takes i, or an item after which i has fewer items before it. So i waits at most two turns.
- pull_is(+ps, +parts, +t, +me, +item, +w, +now, +full, +v, +e: M.Yes(can(..item))) -> Pulled(.., B.sorted_move(..))
  The item goes from a neighbour q that gives it to a p that takes it. p stands before all others that take it, q behind all
  others that give it. It lands beyond p (Moves.Landing, through gates), q has one less, the neighbours stay the same set; or q
  takes it too and is as full as p, and nothing moves.
- lifter_is(+set, +unit, +full, +timer, +last, +ps, +parts, +t, +me, +w, +v) -> Lifted(.., B.lifter(..))
  The whole update, set or unset: too few neighbours, the timer runs, nothing can move, or a step as in pull_is.
- fore_key(+a, +b, +h: Fore(a, b)) -> T.Le(key_of(a), key_of(b))
  What standing before means: a gate counts 0, a smelter that gives and takes 31 + 3 an item, one that only gives 93 + 3 an item.
tests/model/fourup.bend (ALL PROOFS CHECK): steps on a small plant, the laws used on it, and two false laws refuted ("an item
goes at once", "any order"). Two spoilt copies of the file fail.

## Only tested, and missing (explore/more/INVARIANT.md)
- Machine = compiled B.step for 88,000 ticks per print. 6x4 and 7x4 keep up in every run (7,748 and 6,371, and 26,854 at close
  rates), most behind 1,212 and 1,602 smelter-ticks. With unloaders at 4 a second they fall behind for ever.
- Missing: an invariant that one tick keeps, with the unloader's timer, last item and counters; then Steady. No file begun.
