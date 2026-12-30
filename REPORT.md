NOT FINISHED: the update loop of one tick is proved, but the laws from there to the whole claim aren't ported yet.

# The 4x3 of 12 tiles and cost 126, from 30/19 to 2 silicon a second

Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the text in this branch):

- `model/GatePrint.bend`: `ports : KeepUp.TwoPorts(two())`, `core : Tb.Core(40n, 2n, two())`, `not_good : Tb.Good(2n, two()) -> Empty`, and the statement to prove, `AnyFrom(p, low, top)`: every rate from low to top.
- `model/GateStock.bend`: the stock of coal and sand with tighter deadlines.
- `model/GateBelt.bend`, `model/GateDoor.bend`: gaps on a belt, the age of its last item, what comes in from the side.

- `model/GateRuns.bend`: `loop_is`: from the facts after the feeds to the facts at the end of a tick's update loop (`Holds(e, fuel, w) -> Over(e, B.run(..))`), for every timing and luck. Written by `explore/gate/tools/run.sh`.

- `model/GateStart.bend`: the print compiles to the plant and the first state that GateRuns works with, for every timing, luck and supply.

Only tested: the invariant, on random hostile supplies (`explore/gate/src`), in a slightly older wording.

Next step: port enter, enters, docks, dawn, pour, dusk, tick, ride in `explore/gate/gen` (still the text for three smelters) and write GateAny with `AnyFrom(two(), least(), most())`.
