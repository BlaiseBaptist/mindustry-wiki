FINISHED: `Auto.sound` is proved and gives AnyUp for the 4x2, 2x6, 4x3, 6x2, both 6x3 and two 6x4 with four smelters; nothing is open.

# Auto: one proved check that a print keeps up

## Proved, nothing open
- **Auto.sound**: for every print p and certificate (ks, outs, jc, qc, js, qs, k, top),
  `Yes(ok(p, ks, outs, jc, qc, js, qs, k, top)) -> AnyUp.AnyUp(p, Tb.rate(30 k))`.
  So p keeps up at every rate up to 1.5 silicon a second for each of its k smelters, for every
  neighbour order, both timings, and all arrivals that keep the guarantee. `ok` is a Bool the kernel
  works out. ks says what each block is for, outs are the outlets' belts, jc and js the block the coal's and
  the sand's feed fills, qc and qs its kind (`Onto{fast}` a belt, `Thru{far}` a phase conveyor linked to the
  block far), top the number of blocks that update less one.
- **AutoPrints**, each from its certificate alone, by `{==}`:
  - auto_one (4x2, up to 1.5 a second), auto_two (2x6, 3), auto_three (6x3 of cost 185, 4.5), auto_best3 (6x3 of cost 192, 4.5)
  - auto_two_4x3 (4x3 of cost 130, 3) and auto_two_6x2 (6x2 of cost 129, 3), both from tests/fixtures/banks/tricks; their costs too (cost_..)
  - **auto_four: AnyUp(Table.four(), rate(120))**, the 6x4 of cost 277, up to 6 silicon a second
  - **auto_four2: AnyUp(FourPrint.four(), rate(120))**, the 6x4 of cost 310, up to 6 silicon a second

The class: smelters, belts, sorters and gates, nodes, sinks; one coal and one sand inlet, each onto a belt or into a
phase conveyor without a link of its own (the plant puts a linked one outside); every item of an inlet can only end in a
smelter and reaches every smelter; every smelter gives its silicon to one outlet belt in front of a sink. A junction,
router, bridge or unloader makes `ok` False.
- **What else passes** (computed with cert.py and bank.py): of model/Table.bend nothing but one, two, three and four; from the 7x4 on an unloader
  feeds a smelter or passes silicon on. Of the silicon banks 4x2, k2-2x6-cost127, k2-4x3, k2-6x2, both k3-6x3 and k4-6x4-cost277. Not:
  source-touch (its own node isn't linked to the smelter), side/* (coal passes two belts in a row), k3-9x2, k6-8x4 and the others from k4 on
  (unloader), pair-*, stacked-*, unlinked-nodes (four inlets or more).
- Large nodes: Blocks on this branch has none, so a print with one can't be stated here. `ok` doesn't ask for a power node inside the print; both 6x4 have one of their own.
- AnyUp is about every neighbour order for the tiles in the order given. The building order isn't part of it (tested below).

## The steps (model/Auto*.bend)
- Groundwork: AutoSums, Line, Door, Spot, Ties, List, Tally, Outlet, Plan, Entry, Gear, Land, State, Put, Step, Fuel,
  Fire, Drop, Board, Count.
- One update of a line's head, an outlet, a smelter, an idle block: AutoGoes, Head, End, Full, Flow, Run, Roll,
  Sell, Doze, Stow, Open, Sold, Books, Melt, Meal, Cooks, Rolls, Caps, Tall, Gauge, Scene, Level, Visit.
- A phase conveyor: AutoPhase (an item enters), AutoHop (`hop_is`, the link's update), AutoExit (`exit_is`, its end's).
- A whole tick with its feeds: AutoTurn, Fill, Feed, Paid, Wake, Night, Work, Tie, Kin, Morn, Inlet, Thru (`fell_is`, a feed
  into a phase conveyor), Intake (`intake_is`, one inlet of either kind), Fed (both inlets), Day (`day_is`).
- All ticks: AutoRide (ride), AutoAny (steady_by).
- From the print to the first tick: AutoPorts (the site doesn't depend on the rates), AutoDress, AutoSites (what is
  checked of the bare print holds for every order and timing), AutoStart (morn_new), AutoKeep (keep_new), Auto (sound).
- Copied unchanged from d1bc99ce: PhaseEnd, PhaseLink, FourPrint.

## Verdicts seen
`bend FILE --verdict` printed ALL PROOFS CHECK, seen on this text, for 69 of the 70 model/Auto*.bend, PhaseEnd, PhaseLink, FourPrint and
tests/model/auto.bend. The one left out is AutoFill: its only law takes another law as a `~` argument, and the kernel says "out of scope: no
model" when it is checked alone. AutoFeed uses that law, and its verdict passes, so the kernel has checked it as it is used.

## Only tested
- Both 6x4 (cost 277 and 310) with explore/sim2 of t3 (9bb36629), both timings: `lumps` (lumps and pauses of up to 4000 ticks, each
  inlet by itself, then both), tiles as placed, reversed and in 40 random orders: always back at full speed. `adversary`:
  no failure found (100 beams each).
- 4x3 and 6x2 (t3's banks): the same `lumps`; `adversary` with 30 beams each in Float: no failure.
- With this branch's Auto*.bend in place of its own, t3 at 9bb36629 passes the quick check of AutoPrints and tests/model/auto.bend.
- explore/auto/check.py: the invariants on random runs, see check.txt. explore/auto/cert.py writes a certificate, bank.py and addbank.py turn a bank's JSON into a print with one.

## Where to go on
1. Unloaders, for the 7x4 with five smelters and beyond: a new kind of spot, and a line that may pass through smelters.
2. The recipe is still coal and sand to silicon: worth, need, craft time and capacity are in AutoSpot and AutoPlan.
3. t3 has the earlier version of these files (d462a671, from 3ce3e8d5). It takes belts at the inlets only, though its message says phase
   conveyors too. Taking over the head of this branch replaces it; every file it had is still there. Scripts that wrote the longer proofs: explore/auto/tools.
