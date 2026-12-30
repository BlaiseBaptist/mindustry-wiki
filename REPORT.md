FINISHED: a 24-tile print with four smelters keeps up at every rate up to 6 silicon a second, for every arrival pattern; proved with no argument left open.

# Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text)

model/FourSmelters.bend:

    law four_any:    Up.AnyUp(Pr.four(), Tb.rate(120n))
    law four_good:   Tb.Good(4n, Pr.four())
    law four_ports:  K.TwoPorts(Pr.four())

Open arguments: none. No @unsafe, no holes.

`Pr.four()` is in model/FourPrint.bend: 6 wide, 4 high, 24 tiles, cost 310. Coal
and sand each enter the end of a phase conveyor in the middle of the bottom edge;
above each end is an underflow gate; four smelters stand around them; the silicon
leaves on one titanium belt left and one right. No unloader, and coal and sand
share no belt. The table's own 6x4 costs 277: I chose this one because it is easier
to prove, as the task allows. A table that lists cost 277 needs its own proof, or
has to take this print.

The claim is not empty at the top rate: tests/model/foursmelters.bend uses it at
exactly 6 a second with 6 coal and 12 sand, and below it with uneven supply.

# How the proof goes

- FourBoard, FourStart: what the print compiles to for every neighbour order, and its start.
- FourFacts: what holds inside a tick, whatever the order of the updates.
- FourCook*, FourEnds, FourLinks, FourRoll, FourRun: each update keeps it; so does the loop.
- FourFeed, FourNight, FourDawn, FourDusk: the inlets and the step to the next tick.
- FourBooks, FourPour, FourTick (law `day`): one tick with any arrivals, and its books.
- FourRide, FourSmelters: all ticks, then the law.

Idea: if a smelter cannot work, the coal (or sand) in the print is low, and then the
supply is behind; if the print is full, every smelter has enough. The counts of
Behind.bend turn that into one constant for all patterns.

# Copied unchanged

- Moves, Order, Luck, Craft, Oven, Arrive, Enter, Drift, Stock: claude/bend2-three 189ca39.
- ThreeDebt, ThreeFeed: claude/bend2-three 5a1cb2b.
- FourBooks, FourDusk, FourPour, FourTick, FourRide, FourSmelters adapt text of that branch.

# Only computed or tested

- `sim2 adversary` on this print and on the table's 6x4 of cost 277: no failure found
  (explore/four/adversary.txt has this print's runs). So 277 may hold too; not proved.
- That simulator needed a fix in my scratch copy (not in the branch): it adds the
  outside phase conveyor only above 11 items a second, so a print whose inlet is an
  unlinked phase conveyor jammed at low rates. The Bend model always adds it.
  In explore/sim2/src/print.rs of claude/bend-blocks 7906655, line 178, I added
  `|| tile.to.is_none()`.
- explore/four/invariant.py: the facts on 453 random runs, about 804,000 ticks: all held.

# Verdicts seen

ALL PROOFS CHECK from `--verdict` for every model/Four*.bend named here, FourPrint,
FourMoves, FourBelt, FourSums, FourOrder, PhaseEnd, PhaseLink, the copied files and
tests/model/foursmelters.bend. Tools: bend 2.0.41 and lean 4.34.0, both sums checked.

# Missing

Nothing of the task. Not done: a proof for the cheaper print of cost 277, and
putting this print into Table or Final, which this task may not change.
