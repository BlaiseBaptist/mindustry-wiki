NOT FINISHED: one smelter is fully proved. For two, "127 is the lowest cost" is false by all tests from 30/19 (1.579) to 2 silicon a second: a print of cost 126 holds there. That it holds isn't proved.

# The last tie-break: cost (branch claude/bend2-cost, issue #75)

## First: a cheaper print for two smelters (tested, not proved)

4x3, 12 tiles, cost 126, one copy; `Edges.print(gate, Sand, Coal, r, t)`. Smelters at (0,0) and (1,2), a conveyor north at (2,0) with the sand
from the south, an **overflow or underflow gate at (2,1) with the coal from the east**, the outlet conveyor west at (0,2), the node at (0,3).

| silicon a second | this print | cheapest of 12 tiles |
| --- | --- | --- |
| above 3/2, up to 11/7 | fails, proved (`coal_low`) | 127, by search |
| above 11/7, below 30/19 | fails, tested at 1.57 and 1.578 | 127, by search |
| 30/19 to 2 | no hostile run breaks it | **126**, tested |
| above 2, up to 3 | not legal, proved (`coal_high`): a plain conveyor carries 4 sand | 127, by search |

Why: silicon jams the sand belt only if it can join from the side, 20 ticks after the last sand. Above 30/19 a sand comes every 19 ticks or
the belt is backed up. With sand at the gate and coal on the conveyor (the older `cost126_refuted`) it fails at every rate.

## Proved

**model/Cramped.bend**, `cramped`: a design whose blocks cost 65 or less, that needs at most 30 coal and 30 sand a second per copy, never keeps
a request for silicon under any arrivals. Any area, any number of copies. (Its argument `Closed()` is filled in Cheapest.bend.)

**model/Cheapest.bend**
- `least_cost`: `Rule.works(q, d, n)` gives `66 <= F.cost(d)`, for every q of more than 0 and at most 15 silicon a second, every d and n. Nothing open.
- `cheapest_one`: `F.Cheapest(official, F.ask(a, p, c, s), 8n, 1n, 66n)` if `F.needed == 1`: all requests up to 1.5 a second.
- `best_one`: for the same requests, every design e in k copies that meets Rule.works: `Obj.no_worse(8n, 1n, 66n, area(e), k, k * cost(e))`: score, then
  copies, then cost. Nothing open. The fact Rule.works(q, e, k) is asked for twice (it can be used once only; the size limit needs it twice).
  With the 4x2 proved to meet the law (`RuleCertain.certain_one`, claude/bend2-core) the answer for one smelter is complete.
- `best_two`: the same for `F.needed == 2` and any print d of 12 tiles. **Open argument** `cheap : F.Cheapest(official, q, F.area(d), 1n, F.cost(d))`:
  no design of 12 tiles in one copy that meets the law costs less than d. For the 2x6 don't assume it from 30/19 to 2.

**model/Edges.bend**, for the print above with either gate, whatever rates r, t it is connected for; nothing open:
- `coal_low`: coal at the gate, 0 < request <= 11/7: `Rule.works -> Empty`. `coal_high`: `Rule.works` gives request <= 2.
- `sand_all`: sand at the gate, 0 < request <= 3: `Rule.works -> Empty`.
These are about this placement and tile order; its turned and mirrored copies and other gate rotations are only searched.
**Underneath**: Loads.bend and LoadsClosed.bend (what one conveyor to a smelter can hold), Choked.bend (two items on it: only one gets in).
Crossed.bend is copied unchanged from claude/bend-crossed 843de7e. Nothing here uses @unsafe, a hole or an assumed lemma.

## Only computed (explore/cost)

- One smelter, total cost up to 65, 4x2 and 2x4, all tile orders: none is left. This agrees with the proof.
- Two smelters, total cost up to 126, 6x2 and 4x3: 12,290,400 designs; 72 run in a flood, all of cost 126. With guarantees for 1.55, 1.65, 2, 2.2 and 2.6 a
  second 32 are left, all this print turned or mirrored, so none is legal above 2. At 3 a second none is left, in any tile order.
- The print at 30/19, 1.6, 1.8 and 2: 240 hostile runs each, both gates, both timings, mixed neighbour orders: none short. `sim2 adversary` (claude/bend2-check
  05d5781), written apart from this simulator: fails at 1.57; at 1.579, 1.7, 1.8, 2 about 100 to 250 million ticks each without a failure (`adversary.txt`).

## Missing, and where to pick it up

1. That the print of cost 126 meets Rule.works from 30/19 to 2. It needs what TwoRuns.bend and TwoAny.bend do for the 2x6: a short machine for its plant, then
   an invariant. The new part: the last item on the sand belt is less than 20 ticks from its start, so silicon never gets on it.
   There is slack: at 2 a second the smelters work two thirds of the time. Then `best_two` with d = this print needs point 2 only.
2. `cheap` for two smelters: no 12-tile design below 126 at any rate, and none of cost 126 but this one. Of the designs that fail, nearly all have no item path;
   9,592 need a run. `Cramped` gives only 66 here.
3. The gap from 11/7 to 30/19: a run at a guarantee closer to 30/19 needs larger denominators than the kernel takes in unary.
The table's 2x6 stays right in score and copies. Whether to name the 126 print from 30/19 to 2 is a decision for the owner of the table.
## Verdicts seen on the final text (`bend FILE --verdict`), each exactly ALL PROOFS CHECK

model: LoadsClosed, Choked, Crossed, Cramped (41 s), Cheapest (1m54), Edges (8m47). tests/model: cheapest (1m34), edges (full verdict still running; an earlier text of this test ran out of fuel).
