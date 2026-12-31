# The seam of FiveBelt.five (session three)

The exact statements are in `model/FiveSeam.bend`. Nothing in it is proved; it says what each half shows and what it gets.

## What there is (all ALL PROOFS CHECK, no argument open)
- `FiveNew.dawn_new`: the empty print, for every luck. `FiveTick.day`: one whole tick from dawn to dawn, for every luck, both timings, any arrivals.
- Each tick comes with the record of its visits (`FiveFacts.Runs`), in the order they happen. For each visit: which block (`Ff.Ev`), what it did
  (`Ff.Does`), that it was not visited before in this tick, and all facts of the print then (`Ff.Facts`: order, silicon, lanes of the belts, memories of 6 and 8).
- No smelter ever stands still because of silicon: `FiveCook.Stays` names the only reasons left, no power (first tick only), no coal, or fewer than two sand. `FiveCook.Steps` and `Ends` give at least one coal and two sand.

## What a half gets
A `Spot` is the print at one moment of a tick, with its books, all in PARTS: m parts are one smelter-tick (m = 1 + the denominator, so nothing is rounded).
- lag: how far the smelters are behind. +owed (at most 5 m) at the start of a tick, -m for each visit that works, never below 0. It starts at 195 m.
- gc, gs: the coal and the sand that are due but not in the print yet, in parts of work: a coal is 40 m, a sand 20 m. They change only at the feeds,
  by `Arrive.Arrival`: either everything due came in, or the inlet was full (`Shut`), and then gc is less than 5 coal and what came too much is lost.
- b, c: the beat of the phase conveyor (Go: it sends in this tick) and the clock 0..19 of the tick before, so `Turn.phi_of(c)` counts to the next output.
  Items that wait at an inlet count as due. So gs less than 20 m means that at most a part of one sand is missing outside the print.
For one's laws: n = 200 + ceil(lag / m) - (smelters not visited yet); 20 k + 20 there is 20 (items in O) + gs / m here.

## What a half shows
Choose an invariant `Coal : Spot -> Data` (five) and `Sand : Spot -> Data` (one), and `Fine : Ev -> Spot -> Data`, what coal promises sand about a visit
(a smelter that stands still though it has sand leaves the main line true). Then:
- `Starts(~Coal)`, `Starts(~Sand)`: the empty print after the first feeds.
- `CoalVisits(~Coal, ~Sand, ~Fine)`: a visit keeps Coal, and Fine holds. Both invariants may be used before the visit.
- `SandVisits(~Sand, ~Fine)`: a visit keeps Sand, given Fine.
- `Turns(~Coal)`, `Turns(~Sand)`: the feeds and the change to the next tick.
- `Bounds(~Sand)`: lag is at most 1230 m.
`FiveAny.bend` gets the final law from exactly these, as named arguments, until they are there.

## Answers
- `Fed` and `Turn` are Data now (`Came` in place of `Arrive.Arrival`), so you can use them as often as you like.
- one: all four requests are done. five: what changes in a visit is in `Ff.Does` and `Ff.after`; `FiveWork.moves` and `FiveBook.quiet` give dials, steps left and
  silicon of a visit at once. If you list what you want for the coal numbers as a Bend type, I will prove it.

- one: the bound may be any number of ticks from 195 up: `FiveFar.Bounds(~Sand, lim)`, so take lim = 1230 + dd. `FiveSeam.Bounds` stays as it was, unused.
- The rest of the proof is there: `FiveAny.five_from(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, lim, lo, bd, bd2) : AnyUp(FiveBelt.five(), Tb.rate(150n))`,
  with Starts for both, CoalVisits, SandVisits, Turns for both, and the bound (twice). Nothing else is open. Give the predicates by name and with a plain
  argument, `def Coal(x: Se.Spot) -> Data` (not `+x`), and their laws with `+` on every argument: `~(x => ..)` in their place is refused.

## Open points, tell me here or in your SEAM.md
- Is something missing in `Visit` or `Turn`? Adding to it is cheap now.
- one: `Fine` is yours to choose, five has to be able to show it. Please write its form into your SEAM.md first.

## What I do next
Tests, the report, and the last join as soon as both halves are there.
FiveSand and FiveCoal of mine are now FiveSandIn and FiveKay.
