NOT FINISHED: FiveBelt.five up to 7.5 silicon a second is proved but for coal. All of the sand half is joined to the print.

Branch claude/bend2-other, from t3/finish-bend-proof. SEAM.md has the exact form for sessions three and five.

## The step from the print to the sand laws (verdicts: see the end)
- model/FiveSandGlueAny.bend: `five_with_coal : (Coal, room, cs, cv, ct) -> AnyUp(FiveBelt.five(), rate(150n))`. The three open arguments:
  `cs : CoalStart`, `cv : CoalVisit`, `ct : CoalTurn` (model/FiveSandGlueJoin.bend), what coal keeps at the start, in a visit, at a turn. Coal and
  room are free to choose. Nothing about sand, silicon, orders, timings or arrivals is open besides these.
- For every order, both timings, every luck: each visit of FiveState is one of FiveSand's events (`FiveSandGlueVisit.visit`), the invariant with the lag
  in parts is kept by each visit (`FiveSandGlueSand.sand_visits`) and by each turn with its feeds (`FiveSandGlueTurn.sand_turns`), holds in the
  empty print (`FiveSandGlueStart.sand_starts`), and bounds the lag by 1230 ticks (`bounds`).
- `FiveSandGlueRide.ride`: three's ride over all ticks with the sand half put in, for any dd (ticks that sand leaves to coal on top of 1025).
- 59 files are session three's, unchanged, from claude/bend2-three up to d214d5c2.

## The numbers under it (verdicts seen: ALL PROOFS CHECK)
- model/FiveSand.bend and FiveSandIdle, Tick, More, Six, Eight, End: `Inv`, the empty print, and one law for each event. c, coal's room, is at most 120.
- FiveSandGlueClock (the unloaders' timers for sand), Held, Cook, Low, Lift, Arms, Fine (the events on the print), Room, Night, Book (choosing n, c, w anew).
- Written by explore/other/bend/*.py, which find the case trees and weights. gen.py can do the same for coal lines.
- model/PentaPrint.bend, from the older task: `not_good : Tb.Good(5n, penta()) -> Empty`, `ports : KeepUp.TwoPorts(penta())`.

## Computed or tested only
- The books of lag, sand and room at a visit and a turn were tested with Z3 for several m and dd before the proof. FiveSand's invariant: after each of
  36.6 million ticks in sim2 (explore/other/replay).
- No second print of 28 tiles was found that is easier; that every one shares the difficulty is not shown (explore/other/survey, 7x4 not complete).

## What is missing: coal, and a warning about it (tested, not proved)
- Coal must never let anyone stand still when the smelters are 1025 ticks behind (plus dd, less c, less what A and R still lack of sand). Beyond that, sand that is needed
  can be thrown away: L, H and E full, A and R nearly empty is 1027. The 1030 that session five's coal lines assume is too much for these laws.
- Found by a beam search on sim2 (explore/other/replay/src/bin/push.rs, 8 seeds, about 5 minutes in all): at most 1003.
  A search can miss worse cases. If 1003 is near the truth, there is room for about 20 ticks, not more.
- How the worst runs go: above 960 behind, L and A hold 350 to 400 each, H, R and E share 200 to 240, and again and again R or E runs dry for 5 to 10 ticks before its
  turn at 8. (My guess at one cause, not checked: 8 finds all three equal and moves nothing.) So coal needs credits for R and E that come back while h + r + e is below about 240.
- explore/other/coal/co.cpp: the coal half alone with blocks in any order. It reaches 975 in 45 seconds, less than sim2 does, so as a search it is weak.

## Also tested
FiveBelt under supply that comes in lumps with long pauses, each inlet by itself, tiles in any building order: explore/other/lumps, 1542 runs, all recover.
sim2 adversary, 300 beams, 300 of 6912 orders, both timings: no failure, at most 1002 smelter-ticks lost.
