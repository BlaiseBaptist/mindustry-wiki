INTERIM (searches still running). Name search-thin, branch claude/bend-search-thin, work in explore/search-thin/.

# Low boxes, every k, whole Distribution set (P9 to P12, R1 to R4)

A print of height h is read cell by cell; the set of prints that pass necessary conditions is a finite automaton.
Conditions: tiling; coal and sand get from the allowed inlets to k smelters; silicon of each gets to an outlet (each: of the k served);
no coal or sand through an outlet; a node near each. No rates, no timing.

## What k means here (checked after the note on size limits)
k = silicon made for ever / 1.5, rounded up. Every limit below reads: no print of this box makes k x 1.5 silicon/s. Prints
with more than k smelters are covered: at least k of them must be fed, have power and deliver, and the conditions are asked
of k only. Any other smelter (idle, unpowered or running slowly) is covered by four "mover" tiles, which take, hold and pass on
all that a smelter does, also to unloaders, and no condition counts against movers. Reason by the block rules (README), and
tested: about 650 random drawings with 1 to 3 unserved smelters, none lost. The filter never dropped a print for one unfed
smelter. So no number had to be redone, only the wording; certificates hold with this k.

## Exhaustively computed (Rust, not Bend)
CORRECTION. The model lacked one outlet: an underflow gate fed from behind, which hands coal and sand to its sides and silicon out.
Found by feeding static candidates of claude/bend-sat2 (9428f18) for 19x2, k = 7, to my automaton, which refused them all. The height 4 bound
24/5 k - 16/5 is WITHDRAWN (the run with the gate runs out of memory; 14/3 k - 8/3 holds). 19x2 for k = 7 was redone with the gate and is
excluded again, but only by power: P5 gives smelters power from nodes of the print alone, within 6 tiles, and one node can't reach 19 columns. Without
that condition 7 smelters pass; sat2's filter leaves it out, hence its candidates.
- No print of these boxes serves ANY rate above (k-1) x 1.5/s (every drawing tried, no automaton): k=1: 3x2; 2: 5x2; 3: 7x2, 8x2, 4x4;
  4: 9x2, 10x2, 5x4; 5: 11x2, 12x2, 6x4; 6: 13x2, 14x2, 7x4; 7: 15x2, 16x2, 8x4; 8: 17x2, 18x2, 9x4, 6x6.
- For every k and every rate w, k = w/1.5 rounded up, so also with k replaced by w/1.5 (certificate, checked by explore/search-thin/check,
  which shares no code): height 2: area >= 16/3 k - 4; height 3: area >= 6k; height 4: area >= 14/3 k - 8/3; height 5: area >= 5k.
  Heights 3 to 5 hold without any condition on power; height 2 uses the 6 tiles.

## Rates
Everything here is reachability only: k smelters that can be fed and can deliver. The one use of a rate is that an inlet above 11/s must be
a phase conveyor. I had asked that by k at full speed; it is now asked only where every rate above (k-1) x 1.5 needs it (sand from k = 5,
coal from k = 9), and never in the certificates. So every limit holds for every rate above (k-1) x 1.5. No largest rate R is given: no rates here.
The new 8x4 print for up to 7.95/s (claude/bend-small) passes, as it must.

11x2 for k=4 passes here, as expected: it needs timing.

## F1 to F3 (false assumptions in port_search.py)
None is assumed here, and nothing rests on port_search.py or explore/sat/small. F1: an unloader also takes from every
plastanium-like mover. F2: a bridge end may be an inlet at any rate. F3: a linked phase conveyor may be an inlet above 11/s.
Nothing had to be redone.
