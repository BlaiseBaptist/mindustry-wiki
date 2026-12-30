NOT FINISHED: the second task (five smelters) is in work. The first task, three smelters, is FINISHED; its report follows below.

## Five smelters, FiveBelt.five(), 7x4, cost 440 (in work)
- Aim: AnyUp.AnyUp(FiveBelt.five(), Tb.rate(150n)) in model/FiveAny.bend. Not there yet, and neither is model/FiveLines.bend of claude/bend2-five.
- ALL PROOFS CHECK seen: print and start (FiveBelt, FiveBoard, FiveStart), turns of 6 and 8 (FiveTurns), silicon on numbers (FiveSilicon), and the visits
  of the smelters (FiveOven), silicon belts (FiveShip), coal belt (FiveCoal), phase end (FiveEnd), outside conveyor (FiveLink), and unloader 6
  (FivePull, FiveLift, FiveSix, FiveSixOre, FiveSixGo, FiveSixSi). For unloader 8 only its neighbours (FiveEight).
- NOT CHECKED: model/FiveEightGo.bend, what 8 does with an ore. It is written by explore/three/gen/eight5.py; the last run stopped at a bracket in `lowest`.
- Next: get FiveEightGo through; join the parts to one law for a visit of 6 and one of 8; the empty belts 17 and 18 and the sinks 19 to 21; the belt right
  of the node, so that R never holds silicon; the feeds; then the tick and the join with FiveLines. Details in explore/three/FIVE.md.
- Tools: explore/three/tools (v.sh prints a verdict, bis.py and bis2.py find the law that fails); their paths are those of the machine used.

# Three smelters

FINISHED: the 18-tile print with three smelters keeps up at every rate up to 4.5 silicon a second, for every arrival pattern, with no open argument.

Branch claude/bend2-three, from t3/finish-bend-proof bbeffe1. The print is ThreeGood.three(): the 6x3 of cost 192 of claude/bend-three
6d2e02e. It can take row 3 of the table; the row there now (cost 185) has no proof. No file that was there before is changed.

## Proved in Bend (each verdict seen on the final text: ALL PROOFS CHECK)
- model/ThreeAny.bend, law three_any: AnyUp.AnyUp(ThreeGood.three(), Tb.rate(90n)). For every rate r up to 90/20 = 4.5 a second,
  every pair of connected rates and of guaranteed rates that hold what r uses, every luck: silicon under Nominal and the smelters'
  work under Float are never behind by more than a fixed amount, for every arrival pattern that keeps the guarantee.
  No argument is open and nothing is assumed.
- model/ThreeGood.bend: good() : Tb.Good(3n, three()), core() : Tb.Core(90n, 3n, three()), ports() : KeepUp.TwoPorts(three()).
- tests/model/threeany.bend, tests/model/threegood.bend: the laws in use, at exactly 4.5 a second and at their edges.

## How the proof is built, in the order of the files
- ThreeFeed: the two belt speeds satisfy Drift.Speed and Drift.Wide, and 7 steps of the fast belt and a gap fit on it.
- ThreeIn: what the coal feed and the sand feed leave (coal_fills, sand_fills), for any number of waiting items.
- ThreeDebt.credit_on: the new law's supply as an Arrive.Arrival: one item or none comes, and the debt (AnySupply.owed) stays
  below one item. Waiting items and debt together cover the credit that the steady invariant counts with. Independent of the print.
- ThreeDawn: the state between two ticks (Dawn), and from it ThreeRuns' invariant after the feeds (fed_facts, gear_dawn).
- ThreePour: the machine's own tick (Blocks.tick) is these feeds, ThreeRuns.loop_is and the end of the tick.
- ThreeDusk: after the last update the print is again in Dawn (dusk_dawn), and the tick's books: line_coal, line_sand, reason_end,
  work_shown, work_nom, work_paid.
- ThreeTick.day: one tick with any arrivals, with all of this. ThreeRide.ride: the same as a step of a run with its arrivals.
- ThreeAny: all ticks (Behind.counted_by, sells_by), the start, and the law. At most 9 silicon are in the print between two ticks.
Session core's BehindAny.bend was not needed.

## Taken from other branches
- Unchanged from claude/bend-three 6d2e02e: model/Arrive, Craft, Drift, Enter, Luck, Moves, Order, Oven, Stock, ThreeRuns.bend and
  explore/three/ (INVARIANT.md, sim, the first generators). Their verdicts were seen again on this branch.
- Ride, made_gained, come_owes, both_settled, silicon_least, labour_least follow model/TwoAny.bend of claude/bend2-two f83dfab.

## Only computed, not used in any proof
- The exact search of claude/bend-three that says this print holds for every arrival pattern (see its REPORT.md). It was not run
  again here; the proof now says the same.

## Not done here
- The table still has the 6x3 of cost 185 in row 3. Putting three() there means a change to model/Table.bend, which was off limits.
  What the row then needs is in ThreeGood (good, core, ports) and ThreeAny (three_any).
- Nothing is said here about smaller or cheaper prints for this rate.

## For who changes these files
- Large parts of ThreeIn, ThreeDusk, ThreeDawn, ThreePour, ThreeTick and ThreeRide were written with scripts in explore/three/gen.
  The .bend files are what counts.
- `bend FILE --verdict` takes 20 to 75 seconds for each file.
- Speeds must stay variables until the last step (ThreeAny.three_by): the kernel overflows when it compares them as numbers.
