# Exhaustive search for k = 9 (task search-lim9)

`small/` holds the programs, `sim2/` a copy of explore/sim2 with one more block, `results/` what they printed, `prints/` the prints.

- `small/src/main.rs`: the search of claude/bend-sat2 unchanged, the uncut program.
- `lim K W H [threads] [seconds] [folder]`: the new search. The folder gets one line per finished block of jobs, so a run can be stopped
  and continued. `CUTS` (bits, default 15) switches cuts, `PLACE` picks the placement order, `SHARED=0` keeps the inlets on two blocks.
- `COMPARE=1 lim K W H`: every print of the uncut filter and every choice of outlets, each simulated alone, against the new search.
- `ABOVE=1`: any rate above (m - 1) x 1.5 will do, m = smelters - `SPARE`. `DARK=i`: smelter i has no power. `BRUTE=N`: random whole prints
  simulated without the filter; each that works must pass it. `LAZY=0 STATIC=1 MONO=1`: opening tiles again must never turn yes into no.
- `lim one DRAWING CJ CS SJ SS`: one tiling with its inlets. `follow`: `sim2 drift`, but it can be continued. `touch.py`: how many smelters can be fed at all.

## The search
A node is a set of prints: the blocks each open tile may still hold, and for each outer side whether an outlet stands there.
sim2 runs it with open tiles as `Block::Unknown`. If coal or sand leaves, or smelters stand still for ever, before anything asked an open tile,
the same happens in every print of the set, and the set is out. If the run asks an open tile ("would you take this item?"), the
set splits by the answer. A set that passes 14 scenes (neighbour order x supply) with no open tile left is a survivor.

A run counts as failed if (a) coal or sand gets out, (b) the state repeats exactly and too little silicon is made in the period, or
(c) there is no exact repeat, and the second half misses 1 % of one smelter in a million ticks, or 10 % in 300,000; with `ABOVE`, the second
half of 300,000 ticks or more isn't 0.0075 silicon/s better than one smelter fewer would be. (c) is a measurement, not a proof; it is counted apart ("stops without exact repeat").

## Cuts, each with its reason
| bit | cut | reason |
| --- | --- | --- |
| 1 | throughput | An unloader moves at most 11 items/s, a bridge 11.36, a phase conveyor 30, a plain conveyor's speed gives under 6 (13 for the titanium and armoured ones). For any weights on such blocks, demand x cheapest way must be at most the sum of cap x weight (LP duality), with 1.5 coal, 3 sand and 1.5 silicon a smelter and second. |
| 2 | same action | Sorters, gates and unloaders that treat every item from every side it can come from alike are counted once. |
| 4 | power | A smelter that touches no node must be in laser range of a tile that can hold one. A node has 10 links (maxNodes, PowerNode); with one node tile, smelters and sending phase conveyors that don't touch it need one each, and the grid one, unless the grid's node may stand beside it. |
| 8 | corners | A linked-to phase end takes its items from the link: which of its two outer sides the inlet is on changes nothing. |

Rules without a switch: a plastanium conveyor with none in front or behind never loads and accepts nothing (StackConveyor.java 226, 382), so
it is the print with an inert tile there; a bridge that is linked to must be of the same kind; an outlet nothing asked is left open.

## Changes to the copy of sim2
- `Block::Unknown`, `Place.hint` (what it may take or lift) and `World::trap` (the first question that reached one).
- `Unknown` tiles come first in the update order, so that a belt falling asleep never pulls one into its place. For each
  choice of blocks the run is that of some placement order: untouched blocks that never sleep first, untouched belts last; those are empty
  from the start and fall asleep in the same tick, handing the free place on to the last block that was asked.
- `drift_to` stops at a trap and, if asked, in the tick of the first leak. An unloader beside an `Unknown` stops early if nobody gives.
- The four test files of explore/sim2 pass.

## Fixed here, also wrong in explore/sat/small
`ends`: an unlinked bridge end hands nothing to a side a bridge links from. While tiles are open, one in line may become such a bridge, so
that side can't be counted as an outlet for coal or sand. Before the fix the filter refused `Span(1,99) Belt(1,1) Wild` but not
`Span(1,99) Belt(1,1) Span(1,0)` (4x3, two smelters, `SPARE=1`).

With smelters to spare, an unloader is a sure source of coal or sand only if it touches more smelters than there are to spare.

## Mass drivers
Left out: 9 tiles, and one alone accepts nothing (`MassDriver.acceptItem` asks for a valid link, so a second one, 18 tiles). The boxes here have
at most 13 tiles besides the smelters. One linked to a driver outside the print could be an outlet. It hands nothing to its neighbours, so coal and sand reach smelters only from
the other tiles, and an inlet tile, with one side outside, touches at most 3 smelters.
- 12 tiles besides the smelters (all boxes but 7x7): driver and node leave two. Two inlets: at most 3 smelters touch both. One block for
  both: it reaches 3, and the other tile, which must get its items from the first or from one of those smelters, 3 more. 6 are too few.
- 7x7, 13 tiles: three are left. Two inlets and one tile: at most 3 + 4 = 7 smelters. One inlet for both reaches 3 and each of the other two at
  most 3 more, if both are unloaders beside a fed smelter; a tile that the inlet feeds directly costs the inlet a side (8 in all). For more
  than 12/s the six smelters behind the unloaders must do the work of more than 5: over 22.5 coal and sand/s, and two unloaders carry 22.
