NOT FINISHED: `sound` is proved and gives the 4x2, 2x6 and both 6x3; a print with four or more smelters (step 4) is still missing.

The head of this branch is work in progress on the phase conveyor link and does not compile as a whole; the finished, checked version is commit 3ce3e8d5. New, each with its full verdict seen: an item enters a link (AutoPhase), a link's own update (AutoHop, `hop_is`), its end's (AutoExit, `exit_is`), both inside a tick (AutoVisit, `visit_link`, `visit_tail`, AutoTurn, AutoWork). Quick check only: AutoKin, AutoThru (`fell_is`: an inlet straight into a link), AutoMorn and AutoTie for both kinds of line. PhaseEnd and PhaseLink are copied from d1bc99ce.

# Auto: one proved check that a print keeps up

## Proved, nothing open
- **Auto.sound**: for every print p and certificate (ks, outs, jc, qc, js, qs, k, top),
  `Yes(ok(p, ks, outs, jc, qc, js, qs, k, top)) -> AnyUp.AnyUp(p, Tb.rate(30 k))`.
  So p keeps up at every rate up to 1.5 silicon a second for each of its k smelters, for every
  neighbour order, both timings, and all arrivals that keep the guarantee. `ok` is a Bool the kernel
  works out. ks says what each block is for, outs are the outlets' belts, jc and js the first belt of
  coal and of sand, qc and qs whether they are fast, top the number of blocks that update less one.
- **AutoPrints.auto_one, auto_two, auto_three, auto_best3**: AnyUp for the 4x2 (up to 1.5), the 2x6 (3),
  the 6x3 of cost 185 (4.5) and the 6x3 of cost 192 (4.5), each from its certificate alone, by `{==}`.
  For the 6x3 of cost 185 there was no AnyUp law on this branch before.

The class: smelters, belts, sorters and gates, nodes, sinks; one coal and one sand inlet; every item of
the first belt of a line can only end in a smelter and reaches every smelter; every smelter gives its silicon to one
outlet belt in front of a sink. A linked phase conveyor, junction, router, bridge or unloader makes `ok` False.
Only small nodes: Blocks has no large one yet. Nodes stand still in this class.

## The steps (model/Auto*.bend)
- Groundwork: AutoSums, Line, Door, Spot, List, Tally, Outlet, Plan, Entry, Gear, Land, State, Put, Step, Fuel,
  Fire, Drop, Board, Count.
- One update of a line's head, an outlet, a smelter, an idle block: AutoGoes, Head, End, Full, Flow, Run, Roll,
  Sell, Doze, Stow, Open, Sold, Books, Melt, Meal, Cooks, Rolls, Caps, Tall, Gauge, Scene, Level, Visit.
- A whole tick with its feeds: AutoTurn, Fill, Feed, Paid, Wake, Night, Work, Tie, Morn, Inlet, Fed, Day (day_is).
- All ticks: AutoRide (ride), AutoAny (steady_by).
- From the print to the first tick: AutoPorts (the site doesn't depend on the rates), AutoDress, AutoSites (what is
  checked of the bare print holds for every order and timing), AutoStart (morn_new), AutoKeep (keep_new), Auto (sound).

## Verdicts seen
`--verdict` said ALL PROOFS CHECK on the final text of AutoPrints and Auto, and of each file above but AutoFill.
- AutoFill's own verdict fails by design: its law is a template that is only used in AutoFeed, whose verdict passes.
- Files whose imports changed later (AutoSpot, for the sinks) are being run once more.
- tests/model/auto.bend: `ok` is False for wrong certificates (quick check).

## Only computed
- explore/auto/check.py: the invariants on random runs, see check.txt. explore/auto/cert.py writes a certificate.

## Missing
1. A line that starts at a linked phase conveyor, then a print with four smelters. Without it k = 4 can't pass `ok`:
   the sand on one fast belt is 20 steps of work short in the count of stock (Pl.line_ok), and 12 sand a second
   is more than a fast belt carries anyway. With the link the margin is 8 (DESIGN.md, check.py).
2. The recipe is still coal and sand to silicon: worth, need, craft time and capacity are in AutoSpot and AutoPlan.

Helper scripts: explore/auto/tools (generators in gen/; paths in them point to /tmp).
