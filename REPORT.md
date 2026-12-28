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
Least length the conditions allow for k x 1.5 silicon/s (a floor, not a print):
| height | k=1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | 4 | 6 | 9 | 11 | 14 | 17 | 20 |
| 3 | 3 | 4 | 6 | 8 or more | | | |
| 4 | 2 | 3 | 5 | 6 | 7 | 8 | 9 or more |

For every k, checked by the separate program explore/search-thin/check (it shares no code): height 2: area >= 16/3 k - 4;
height 3: area >= 6k; height 4: area >= 24/5 k - 16/5; height 5: area >= 5k. WITHDRAWN: the every-k bounds of commit 430abcc. That run had
offered no inlets after the first cut; the checker found it. (5.3333 k at height 2 holds again after the fix, now with - 4.)

All known exclusions agree (k=3: 8x2; k=4: 10x2, 7x3; k=5: 12x2, 13x2; k=6: 14x2 to 16x2, 7x4; k=7: 16x2 to 18x2, 8x4).
11x2 for k=4 passes here, as expected: it needs timing.

## F1 to F3 (false assumptions in port_search.py)
None is assumed here, and nothing rests on port_search.py or explore/sat/small. F1: an unloader also takes from every
plastanium-like mover. F2: a bridge end may be an inlet at any rate. F3: a linked phase conveyor may be an inlet above 11/s.
Nothing had to be redone.
