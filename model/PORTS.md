# The tick model under the port rules

[Ports.bend](Ports.bend) steps a print under the port rules P1 to P7, one game
tick at a time. Everything about belts, smelters, unloading, update order,
rounding and the update loop is [Machine.bend](Machine.bend)'s, imported, not
copied (see [MACHINE.md](MACHINE.md)). What is new is what the old trial fixed:
where items come in and leave, at what rates, and how power reaches smelters.

## A design

`Design{layout, inlets, outlets, grid}`:

- `Inlet{x, y, from, item, rate}`: the belt at `x, y` (layout coordinates) is
  fed `item` from outside at exactly `rate` items per second. `from` is the
  direction the items travel as they enter, so the feeder stands just outside
  the box, on the tile before `x, y` in that direction. Entering the belt from
  behind or from the side follows Machine's rules (`M.meet`); head-on is
  refused, and `legal` rejects it.
- `Outlet{x, y, dir}`: the belt at `x, y` facing `dir` is a sink. An item that
  reaches its end leaves the print; anything but silicon is a fault.
- `grid`: the nodes (by position) the outside grid links to.

A `Job` is a design and a timing; `runs` uses `Nominal`.

## The machine

`compile(job)` gives a `Plant`: the parts (as Machine's `Part`) and one `Feed`
per inlet (belt index, side entry, item, rate per tick). A `State` is Machine's
state with one backlog per feed in place of the coal and sand counters.

One tick (`tick`), in this order, exactly as Machine's for the old ports:

1. Each feed in inlet order, as the trial fed coal then sand: add its rate to
   its backlog, place up to three items on its belt (Machine's rule, but from
   the side when the inlet is fed from the side), cap the backlog at five items.
2. The update loop (`M.run`) with Machine's update order, sleeping and waking.
3. Faults: the loop's own (never, `M.never_lost`), a wrong item at an outlet
   (`M.ship`), an inlet belt holding an item other than its own (`pure_all`).
   The last one is deliberate: a smelter offers silicon to every adjacent belt
   that accepts it (P6), an inlet belt included, and P3 says an inlet carries
   one item type, so such a print fails. A fault never clears and pays nothing.

The counters: `silicon` is what the outlets deliver in the coming tick, `coal`
and `sand` what all inlets of that item place in it.

The parts list is the tiles, then one feeder belt per inlet and one fixed sink
per outlet, standing for the trial's two feeders and its sink. They matter
only through the update order (a feeder falls asleep after 60 ticks and moves
the last entry of the order). For the old ports this is the trial's list.

## Power (P5)

Each node is a `Pole`: its place, its configured links, the smelters those
links reach (Machine's `link_all`: in range, at most ten, a repeated entry
toggles), and whether the grid links to it.

- Two nodes share a network if they touch (side by side), if a laser link
  joins them, or if both power one smelter (the smelter bridges them).
- A laser link between nodes is decided in tile order, as the game configures
  them: an earlier node e and a later node l are linked when l names e, or
  when e names l and l has no link list at all (a configured list replaces the
  links others made to it). Both must be within 6 tiles (centre to edge).
- The grid powers a node it names if the node has a free slot: its laser links
  to nodes plus its smelter links are fewer than 10.
- Power then spreads through the networks (as many rounds as nodes). A smelter
  runs if a powered node touches it or links to it.

With one node this is exactly Machine's rule. Measurements in the real game
(another agent, a few prints) agree with each rule above, but only `legal`
designs are claimed: when links exceed the limits the model's order of
refusals is not the game's.

## Legality (`legal(design, share)`)

The layout is placeable (`Place.placeable`: no overlap, at most 128 by 128),
has a smelter, at least one coal inlet, one sand inlet, one outlet and one grid
node; no inlet carries silicon. Every inlet and outlet is a conveyor or
titanium conveyor on the edge of the tight box (`bounds`); an inlet's feeder
is across that edge and not at the belt's front; an outlet faces out across
its edge. No two ports share a cell. Each inlet's rate is at most what its
belt carries as the game displays it (5/s, titanium 10/s); per item the rates
add up to at most the share. Grid entries name nodes. Each node lists
distinct targets, each a smelter in range or another node in range that lists
it back, and its links plus the grid link are at most 10.

## Runs

`runs(q, design, n)`: `legal(design, split(q, n - 1))`, and n copies, each fed
by its own inlets, serve q for ever (`Service.serves`: silicon at q's rate,
coal and sand within q's budgets, up to a constant).

## What is proved

All in Ports.bend, checked by `bend model/Ports.bend --verdict` (ALL PROOFS CHECK):

- For Repeat: `same_live` is equality (`live_sound`, `live_complete`); every
  reachable state is `Safe` (`init_safe`, `step_safe`: each cell's counters,
  each inlet backlog and the parts list stay within bounds fixed by the job);
  `code` maps safe states below `2^bits(j)` (`coded`) and injectively
  (`code_inj`). So `repeat(j)` finds the first repeated state of any job.
- For Service: `beats` (one beat is the three counters and one step). So
  `serves_decide` and `decide(q, d, n)` decide `runs` for every design.
- Old prints: `lift` embeds Machine's states; one tick commutes with it
  (`tick_lift`, `step_lift`), counters agree (`silicon_lift` ...), and the
  first state of `old_design(l, share)` is the lift of Machine's first state
  when `M.trial(l)` (`init_same`). Hence `keeps_service`: a print the old rule
  accepts and that runs under `Runs.runs(q, l, n)` serves q with its old
  ports, and `loses_nothing` gives the converse.

Not proved: that `old_design(l, share)` is `legal`. It need not be: the old
rule fed coal and sand at the full share, which can exceed what one belt
carries (5/s). Only the service is carried over.
