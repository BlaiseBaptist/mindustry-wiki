FINISHED. Name search-thin, branch claude/bend-search-thin, work in explore/search-thin/.

# Low boxes, every k, whole Distribution set (P9 to P12, R1 to R4)
A box of height h is read cell by cell; the prints that pass necessary conditions form a finite automaton, the least length for k is a shortest path.
Conditions: tiling; coal and sand get from the allowed inlets to k smelters; silicon of each gets to an outlet; no coal or sand through an
outlet; a node within 6 tiles of each. Reachability only: no capacity, no timing. Details and what each relaxation loses: README.md there.

## What a limit says
k = silicon wanted / 1.5, rounded up. "No print of this box serves ANY rate above (k-1) x 1.5/s", so every limit holds for every such rate.
- More than k smelters are covered: k of them must be fed, powered and deliver; any other is four "mover" tiles, which do all a smelter does,
  also for unloaders. Reason by the block rules; about 9000 random drawings with unserved smelters: none lost.
- Rates come in once: an inlet above 11/s is a phase conveyor. Asked only where every rate above (k-1) x 1.5 needs it (sand k >= 5, coal k >= 9).
- I give no largest rate R for any box: nothing here computes rates.

## Proved in Bend: nothing.

## Exhaustively computed (Rust): least length L the conditions allow (a floor, not a print)
| height | k=1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | 4 | 6 | 9 | 11 | 14 | 17 | 20 | 22 | 25 | 26 to 28 |
| 3 | 3 | 4 | 6 | 8 | 10 to 16 | 12 to 16 | 14 to 16 | 16 to 18 | 18 to 20 | 20 to 21 |
| 4 | 2 | 3 | 5 | 6 | 7 | 8 | 9 to 10 | 10 to 11 | 10 to 12 | 11 to 14 |
"a to b": below a excluded, at b the conditions have a witness (witnesses.txt), between open. k = 11..20: height 2 from (8k - 6)/3 rounded up,
witnesses at 31 34 37 40 43 45 48 51 54 56; heights 3 and 4 only from the bounds below.
New against the other branches as far as I saw them: 24x2 for k = 9 is excluded; 19x2 for k = 7 is excluded, but only by power (P5: one node can't
reach 19 columns; without that condition 7 smelters pass). 22x2 for k = 8 stays open.

For every k, and for real w with k replaced by w/1.5; certificates in certs/, checked by explore/search-thin/check (shares no code):
| height | area at least | certificate |
| --- | --- | --- |
| 2 | 16/3 k - 4 | 3046 states, uses the 6 tiles of power |
| 3 | 6 k | 8 states, no condition on power |
| 4 | 14/3 k - 8/3 | 272 states, no condition on power |
| 5 | 5 k | 13 states, no condition on power |

Without the automaton, every drawing by a second reading (brute.rs), none passes: k=1: 3x2; 2: 5x2; 3: 7x2, 8x2, 4x4; 4: 9x2, 10x2, 5x4;
5: 11x2, 12x2, 6x4; 6: 13x2, 14x2, 7x4; 7: 15x2, 16x2, 8x4; 8: 17x2, 18x2, 9x4, 6x6.

## Assumptions
- A block that hands items out in turn (router, distributor, bridge end, unloader) and is an outlet can't also carry coal or sand: it would leak. Argued,
  not proved. Without it (OPEN=1) the limits are much weaker: even 3x2 passes for k = 1.
- Linked mass driver pairs are not covered. The programs are not kernel-checked; block rules were read from the v160.9 source.

## Checked
- All known exclusions agree (k=3: 8x2; k=4: 10x2, 7x3; k=5: 12x2, 8x3, 13x2, 9x3; k=6: 14x2, 7x4, 15x2, 16x2; k=7: 16x2, 8x4, 17x2, 18x2). 11x2 for k=4 needs timing.
- Every print on the branches with the inlets of R4 passes, the 8x4 for up to 7.95/s too. Automaton against brute.rs on random drawings: no disagreement.
- F1 to F3: none assumed. Nothing rests on port_search.py or explore/sat/small (old or new).

## Withdrawn on the way
- The bounds of 430abcc (no inlets were offered; the checker found it), and height 4: 24/5 k - 16/5: the model lacked an underflow gate fed from behind as
  an outlet. Found by feeding candidates of claude/bend-sat2 (9428f18) to my automaton. Everything above was redone with it.

## Only sampled, or failed
- Witnesses below the best areas (17x2 k=6; 22x2, 11x4 k=8; 12x4 k=9; 28x2, 14x4 k=10) as real blocks in sim2 (explore/search-thin/try, annealing, 3.9 million
  runs) at (k-1) x 1.5 + 0.05 silicon/s: no print, at most 29 % of the rate (score with crafts). This says little: the control 7x4, k = 5, where a print
  exists, wasn't found either (74 %). No new print; there is no prints folder.
- Slopes 24/5 and 52/11 at height 4 with the gate: out of memory. Height 5 beyond 5k, height 6: too many states. Rates as a count per line: not done.
## RULE QUESTIONS: none open.
