NOT FINISHED: FiveBelt.five up to 7.5 silicon a second is proved but for coal. All of the sand half is joined to the print.

Branch claude/bend2-other, from t3/finish-bend-proof. SEAM.md has the exact form for sessions three and five.

## The step from the print to the sand laws (verdicts seen, but for Ride and Any)
- model/FiveSandGlueAny.bend: `five_with_coal : (Coal, room, dd, cs, cv, ct) -> AnyUp(FiveBelt.five(), rate(150n))`. The three open arguments:
  `cs : CoalStart`, `cv : CoalVisit`, `ct : CoalTurn` (model/FiveSandGlueJoin.bend), what coal keeps at the start, in a visit, at a turn. Coal and
  room are free to choose. Nothing about sand, silicon, orders, timings or arrivals is open besides these.
- For every order, both timings, every luck: each visit of FiveState is one of FiveSand's events (`FiveSandGlueVisit.visit`), the invariant with the lag
  in parts is kept by each visit (`FiveSandGlueSand.sand_visits`) and by each turn with its feeds (`FiveSandGlueTurn.sand_turns`), holds in the
  empty print (`FiveSandGlueStart.sand_starts`), and bounds the lag by 1230 ticks (`bounds`).
- `FiveSandGlueRide.ride`: three's ride over all ticks with the sand half put in, for any dd (ticks that sand leaves to coal on top of 1025).
- Verdict ALL PROOFS CHECK for all of these but FiveSandGlueRide and FiveSandGlueAny: they pass --check-only, but the kernel wants their arguments used once, and that needs a true coal half.
- 59 files are session three's, unchanged, from claude/bend2-three up to d214d5c2; FiveAny and FiveFar from 4580f40b.

## The numbers under it (verdicts seen: ALL PROOFS CHECK)
- model/FiveSand.bend and FiveSandIdle, Tick, More, Six, Eight, End: `Inv`, the empty print, and one law for each event. c, coal's room, is at most 120.
- FiveSandGlueClock (the unloaders' timers for sand), Held, Cook, Low, Lift, Arms, Fine (the events on the print), Room, Night, Book (choosing n, c, w anew).
- Written by explore/other/bend/*.py, which find the case trees and weights. gen.py can do the same for coal lines.
- model/PentaPrint.bend, from the older task: `not_good : Tb.Good(5n, penta()) -> Empty`, `ports : KeepUp.TwoPorts(penta())`.

## Computed or tested only
- The books of lag, sand and room at a visit and a turn were tested with Z3 for several m and dd before the proof. FiveSand's invariant: after each of
  36.6 million ticks in sim2 (explore/other/replay).
- No second print of 28 tiles was found that is easier; that every one shares the difficulty is not shown (explore/other/survey, 7x4 not complete).

## What is missing: coal (computed, not proved)
- dd is free, so the lag may go far above the last stop for coal, and coal needs no room function. Z3 (explore/other/coal2/settle.py, own rules): with a lag bound
  of 1854 every event keeps all lines that say that no smelter stands still for coal above 1750 (988 of 988 questions unsat).
- Open: the count, lag <= all coal in the print, up to 1854: how much coal must lie in the print before some is thrown away. The hostile game breaks it first at a lag of about 2009
  (three runs of 50 s, 2009 to 2037); a search can miss worse cases. The facts found so far allow a break at 982 in states that may not be reachable.
- Then the lines must be written in Bend (gen.py can do the case trees) and put into `five_with_coal`.

## Also tested
FiveBelt under supply that comes in lumps with long pauses, each inlet by itself, tiles in any building order: explore/other/lumps, 1542 runs, all recover.
sim2 adversary, 300 beams, 300 of 6912 orders, both timings: no failure, at most 1002 smelter-ticks lost.
