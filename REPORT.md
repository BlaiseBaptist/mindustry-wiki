INTERIM: Runs for a 6x4 for four smelters without an unloader (cost 277, model/SixByFour.bend).
- Proved in Bend: its row checks, `good() -> X.Good(4n, four())`. Runs is not proved yet. --verdict of each file: ALL PROOFS CHECK.
- Proved, parts of Runs: SixByFourPlant (the start state for every timing, luck and supply), SixByFourCoal and SixByFourSand (the
  two supply lines, any request to the full rate), SixByFourHalf (a smelter beside and one behind a silicon belt: neither is
  stopped by its silicon), SixByFourBelts (the belts' speeds and when they are open).
- Missing: what each block's visit does to these, one tick, and then Behind.Steady (for claude/bend-keep's row_run).
- Tested, not proved: it keeps up in 13,986 runs (any request, close rates above the use, both timings, all orders), at most
  1,225 smelter-ticks behind; the machine equals the compiled B.step on it for 72,000 ticks. Invariant: explore/more/SIXBYFOUR.md.

# Report of the task before

Runs(k, q) is NOT proved for k = 4 (6x4) nor k = 5 (7x4). Proved: what an unloader does, for every plant.
No failing luck, supply or request was found for either print.

Branch claude/bend-more: t3/bend-laws-snapshot 79cf0ec with claude/bend-swap and claude/bend-three (fe25914).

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

## Tested, not proved (explore/more/sim, Rust; details in explore/more/INVARIANT.md)
- The machine equals the compiled B.step in the whole state: 88,000 ticks for each of the three prints, random cases.
- Runs, any request, supply at or above the use, both timings, all orders: 6x4 452 and 7x4 365 of 600,000 ticks, 7,296 and 6,006
  of 40,000. Most behind: 1,212 and 1,602 smelter-ticks; none grew in the second half of the long runs.
- Close rates, up to 6 % above the use, with 1,000 to 10,000 steps: 26,854 runs of 30,000 ticks, no jam.
- Counting coal and sand in the whole print (Behind.counted) looks enough for both: marks 1400 and 1080, 1870 and 1120.
- Broken variants fail: with unloaders at 4 a second both prints fall behind for ever, and the 6x4's counting breaks.

## Missing for k = 4 and 5
1. An invariant that one tick keeps. Two lines on the coal of the 6x4 hold in all reached states, but one tick breaks them from
   some made-up states. It has to follow the unloader's timer, last item and counters.
2. No law here on the counters: which of two equally full takers goes first after a step.
3. Then Steady and Frugal for the print, and runs_behind, keeps_behind.

## Notes
- Supply: the counting needs only that at least what is asked arrives. "Coal is refused only when the print is nearly full" also
  needs an upper bound (tested: 11 coal, 30 sand a second), or belts could fill faster than the unloader works.
- quick_runs_runs (claude/bend-timing) takes one request at a time, so it can't cover every request of a row. Not tried.
- k = 7 (8x5) went to session calm. It keeps up in every run, but plain totals are not enough: explore/more/INVARIANT.md. Its four
  unloaders are covered by the laws above.
