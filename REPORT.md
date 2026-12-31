FINISHED: the 4x3 keeps up from 30/19 to 2 silicon a second for every supply that keeps the guarantee. But a pause in the sand stops it for good, so I advise against it in the table.

# The 4x3 of 12 tiles and cost 126 for two smelters

The print is `Edges.print(Underflow, Sand, Coal, ..)` of claude/bend2-cost ca560b8: coal from the east into an underflow gate, sand from the south.

## Proved
`bend FILE --verdict` printed ALL PROOFS CHECK for each of the 14 `model/Gate*.bend` and for `tests/model/gateany.bend`, on the text of this branch. No argument is open.

- **`GateAny.gate_any : AnyFrom(two(), least(), most())`**, least 30/19 and most 2 silicon a second.
  `GatePrint.AnyFrom(p, low, top)` is `AnyUp.AnyUp(p, top)` with one more premise, `R.Le(low, r)`. So: for every rate r from low to top, every supply the inlets can carry,
  every guarantee of at least r coal and 2 r sand, every pattern of arrivals that keeps it (each inlet by itself), every luck (neighbor orders) and both timings,
  the silicon falls behind r by at most a fixed amount (`Up.SteadyAny`: silicon under Nominal, work done under Float).
- `GatePrint.ports : KeepUp.TwoPorts(two())`.
- `GatePrint.not_good : Tb.Good(2n, two()) -> Empty`. `Good(2n, _)` asks the sand inlet for 6 a second, and a plain conveyor doesn't carry that.
  In its place `GatePrint.core : Tb.Core(40n, 2n, two())`: area, cost, placement, power and carrying for requests up to 40/20 = 2 a second.
- The way there: GateStock, GateBelt, GateDoor (belts), GateRuns (the updates of a tick), GateStart (the first state), GateIn, GatePour (the feeds), GateDawn, GateDusk (what holds
  between two ticks), GateTick (one tick), GateRide (all ticks), GateFeed (the numbers).

## Tested, not proved
- **A pause in the sand kills it** (`explore/gate/adversary/pauses.txt`, and again in `sim2`: `pauses-sim2.txt`; the two agree in all 60 cases they share). Feeds at exactly what r uses, then one stops, then it comes back,
  72 runs a case: 12 orders (tiles as written, reversed, 10 random), both timings, 3 start times. Runs that make no silicon any more:

  | sand stops for (ticks) | 20 | 60 | 200 | 600 and more |
  |---|---|---|---|---|
  | at 2 a second | 0 | 48 | 72 | 72 |
  | at 9/5 | 0 | 0 | 72 | 72 |
  | at 30/19 | 0 | 0 | 0 | 72 |

  More sand afterwards doesn't help. A pause of both kills 48 of 72 at 2 a second from 60 ticks on, none at the other two rates. A pause of coal kills none; at 30/19 it leaves the print about 3 percent below the rate.
  The overflow gate is worse: 12 to 48 of 72 die after 20 ticks without sand, all after 60.
  This doesn't contradict the law: such a pause breaks the guarantee. The 2x6 of cost 127 (`TwoAny.two_any`) came back in all of these runs.
- Search for bad supply within the guarantee (`sim2 adversary`, `explore/gate/adversary/results.txt`): 60 beams, both timings, tiles as written, reversed and 3 random orders. No failure at 1.579, 1.62, 1.7, 1.8, 1.9 and 2 (60 searches). All 20 searches at 1.5 and 1.57 fail, which is below the claim.
- Before the proof, its invariant held on random hostile supply after every visit (`explore/gate/src/main.rs`).

## Not known
- Rates between 11/7 (fails up to there: Edges.bend of ca560b8) and 30/19: a gap of 0.0075 a second.
- The overflow gate: tested only (the task asked for one of the two).
- That nothing of 12 tiles is cheaper: claude/bend2-cheap.

## If you use it
All files are new: `model/Gate*.bend`, `tests/model/gateany.bend`, `explore/gate/`. They merge into t3/finish-bend-proof ae4d038 without conflicts (`git merge-tree`).
The proof says the print is good for a steady guarantee. For a table that should survive a supply that runs dry, keep the 2x6 of cost 127.
`explore/gate/README.md` says which script writes which file.
