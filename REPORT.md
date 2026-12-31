NOT FINISHED, paused: the frame for six smelters (branch claude/bend2-sixframe). Below this block is the older report on five and three.
- Proved (ALL PROOFS CHECK seen on the final text), for any print: every visit of a smelter, phase end, phase conveyor outside, unloader and outlet belt (NetOven, NetFlow, NetLink, NetArm, NetLift, NetShip).
- Proved: the silicon numbers of each group stay in bounds through every such visit (NetSums, NetFlows, NetTie, NetBake, NetMoor), for at most two smelters per outlet belt and belts entered from behind.
- Proved: what the coal and sand halves see of a state (NetNums). Their statements are in NetSeam, SixSeam and SEAM.md.
- Not checked: NetRead.bend, each visit as a visit of NetSeam. The part up to the smelter's visit checked; the parts on ends and links are new, and their check was stopped by the pause.
- Next: check NetRead, add the ore unloaders to it; then visits of empty belts and sinks, the visiting order and the loop (Order.run_is), feeds, the end of a tick, all ticks.
- Then the plan of the print and SixAny.six_from, which is not stated yet. The coal and sand halves stay open arguments of it.
- The generators of the Net files are in explore/sixframe/gen; the .bend files are what counts.

---

NOT FINISHED: for five smelters all is proved but the coal half and the sand half of the invariant, which are open arguments of the last law.

# Five smelters: FiveBelt.five(), 7x4, 28 tiles, cost 440 (second task)

## The last law
model/FiveAny.bend, five_from(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, lim, lo, bd, bd2) : AnyUp.AnyUp(FiveBelt.five(), Tb.rate(150n)).
So: up to 7.5 silicon a second, any pair of rates, any luck, any arrival pattern that keeps the guarantee, given these OPEN arguments:
- Coal, Sand, Fine: predicates on FiveSeam.Spot (the print at one moment, and how far the smelters are behind).
- cs, ss : Starts, ct, st : Turns, cv : CoalVisits, sv : SandVisits (FiveSeam): both hold at the start, over the turn of a tick and over each visit.
- bd, bd2 : FiveFar.Bounds(~Sand, lim), the same twice: with Sand the smelters are at most lim ticks behind; lim is any number from 195 up.
Session five makes the coal half (claude/bend2-five). Session one reports the sand half done and put into this law, with coal left open
(claude/bend2-other 8c66f335, FiveSandGlueAny.five_with_coal); I have not checked that myself. SEAM.md says how the halves fit.

## Proved (ALL PROOFS CHECK seen on the final text of every file)
- Print, start, order: FiveBelt (Good, Core, TwoPorts), FiveBoard, FiveStart, FiveNew, FiveOrder.
- One visit of each block: FiveOven, FiveCook, FiveShip, FiveKay, FiveEnd, FiveLink, FiveHoist, FiveQuiet with their parts; turns of 6 and 8: FiveTurns.
- Silicon: no smelter ever stands still because it is full of silicon (FiveSilicon, FiveSilica, FiveSilicaMore, FiveCooks). R never holds any.
- A whole tick with any items at the inlets: FiveTick.day (from FiveRun, FiveIn, FiveSandIn, FivePour, FiveDusk). It gives the list of visits.
- The join: FiveWalk (both halves through the visits of a tick, the lag, the dials), FiveBook and FiveWork (work against silicon), FiveDays, FiveBooks and
  FiveOpened (one tick with its supply, debt included), FiveRide (all ticks), FiveFar (at any time at most lim ticks behind; at most 857 steps of
  work are in silicon that is still in the print), FiveAny (the claim).

## About the check of laws with ~ arguments
The kernel looks at them only where they are used. So the join is used once with halves that say nothing (FiveRide.plain, FiveAny.five_plain). Then only
the bound is left to ask for, which is false for them: five_plain proves nothing about the print, it only shows the join to the kernel.

## Only tested, not proved
- Silicon and the belt c on random runs before their proofs; supply in lumps with long pauses, and other building orders, in sim2: no failure
  (explore/three/FIVE.md).

## What is missing, and where to pick it up
- On this branch both halves; with session one's branch only coal. Then one law of no arguments: five_from with them put in. Predicates by name with a plain argument (`def Coal(x: Se.Spot) -> Data`).
- `bend model/FiveAny.bend --verdict` takes three minutes and 6 GB; run it alone.
- The generators are in explore/three/gen (ride5.py, far5.py, work5.py and others). The .bend files are what counts.
- For the game: the phase end (4,3) must be stored as "linked to nowhere".

# Three smelters (first task)

FINISHED, nothing open. model/ThreeAny.bend, law three_any: AnyUp.AnyUp(ThreeGood.three(), Tb.rate(90n)): the 6x3 of 18 tiles and cost 192 keeps up at
every rate up to 4.5 silicon a second, for every arrival pattern. ThreeGood: good (Tb.Good(3n)), core (Tb.Core(90n, 3n)), ports (KeepUp.TwoPorts).
The full report is in commit c57c2e7 of t3/finish-bend-proof. The table still has the 6x3 of cost 185 in row 3; model/Table.bend was off limits.
