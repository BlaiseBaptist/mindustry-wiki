NOT FINISHED: the update loop of the 4x3 passes the quick check only, and the laws from there to the whole claim aren't ported yet.

# The 4x3 of 12 tiles and cost 126, from 30/19 to 2 silicon a second

Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the text in this branch):

- `model/GatePrint.bend`: `ports : KeepUp.TwoPorts(two())`, `core : Tb.Core(40n, 2n, two())`, `not_good : Tb.Good(2n, two()) -> Empty`, and the statement to prove, `AnyFrom(p, low, top)`: every rate from low to top.
- `model/GateStock.bend`: the stock of coal and sand with tighter deadlines.
- `model/GateBelt.bend`, `model/GateDoor.bend`: gaps on a belt, the age of its last item, what comes in from the side.

Only quick-checked (`--check-only`), so not proved: the whole update loop (`loop_is`), which `explore/gate/tools/run.sh` writes to `model/zzg.bend` from the generators in `explore/gate/gen`. The strict check passes the first half and then runs out of fuel in `b_sent` (m.py). Nothing after it has a strict verdict.

Only tested: the invariant, on random hostile supplies (`explore/gate/src`), in a slightly older wording.

Next step: make `b_sent` lighter (in g.py, `far` of ANew and BNew needs only 10, not 16 and 29), then `python3 explore/gate/tools/verdicts.py model/zzg.bend`. When it passes, save it as `model/GateRuns.bend`. Then port enter, enters, docks, dawn, pour, dusk, tick, ride (still the text for three smelters) and write GateAny with `AnyFrom(two(), least(), most())`.
