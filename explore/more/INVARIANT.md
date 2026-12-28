# The 6x4 (k = 4), the 7x4 (k = 5) and what is known of the 8x5 (k = 7)

Nothing on this page is proved; the unloader's laws are, in model/FourUp.bend. It is measured with explore/more/sim, a Rust machine that loads the plant the
compiled model builds and equals the compiled B.step in the whole state (88,000 ticks for each print).

## Totals
C = 40 (coal in smelters, stacks, belts and the feed's backlog) - (ticks of craft done in the crafts under way), S = 20 (the
same for sand) - (the same ticks). A tick of work lowers both by 1, supply at or above the use raises both by the request's
work unless the backlog is at its cap of 5. So for model/Behind.bend `counted` two things are left:
1. while a feed's backlog is at its cap, C (S) is at least a mark;
2. while a smelter doesn't work, C or S is under its mark.

Most and least found by hill climbing (`hunt`: supply changing at any time from nothing to all the block carries, both
timings, any neighbour orders, unloader counters and update orders; 2 to 4 seeds a figure):

| print | coal at its cap: C at least | sand at its cap: S at least | marks | a smelter idle: both over the marks by |
|---|---|---|---|---|
| 6x4 | 1487 | 1154 | 1400, 1080 | -108 (never) |
| 7x4 | 1994 | 1247 | 1870, 1120 | -208 (never) |
| 8x5 | 2676 | 1309 | 2660, 1300 | +253 (happens) |
| 6x4, unloader at 4 instead of 11 a second | 1031 | | 1400, 1080 | +118 (happens) |

An earlier version of this page had marks 1500 and 1160 for the 6x4; a later seed refused coal at 1487. The figures are what
climbing found, not bounds.

So for the 6x4 and 7x4 the plain totals look enough for the counting. With slow unloaders both prints fall behind for ever.

## Why it is not proved: point 1 is a race at the unloader
Parts of the 6x4: smelters A 0, D 3, B 4, C 5, unloader 2. The belt brings coal to B, then C. A and D get theirs only from the
unloader, out of B. A takes through a sorter, which counts as empty, so A comes before D unless D is empty too. D's sand comes
from the phase conveyor, A's only from the unloader, D's silicon leaves only by it. Coal and sand never share a belt; coal, sand
and silicon share the unloader's turns, and silicon the gates 1, 8, 9.
Reached states (`map`, `most elsewhere` for each stock of A and D):
- D >= 2 only with A >= 9;
- with D <= 1, the coal in B, C and outside is at most 2 A + 9.
With coal at its cap (8 outside, B and C nearly full) this makes A nearly full, which is point 1.
These two lines are NOT an invariant: `jump` starts from made-up states that satisfy them, and one tick breaks the first in
2,514 and the second in 1,200 of 513,364. Missing: the unloader's timer, last item and counters, how far A's craft is, and that
B and C don't sit on coal for want of sand while A works. Point 2 is nearly a matter of the stocks alone: 18 of the 513,364 break
it. The 7x4 is harder: two unloaders feed smelters 1, 4 and 7.

## What is used of the supply
The counting uses one fact: at least what is asked arrives, unless the backlog is at its cap. Point 1 also needs an upper bound,
since belts must not fill faster than the unloader works: tested with at most 11 coal and 30 sand a second.

## For the session that does the 8x5
- It keeps up in every run: 240 runs of 600,000 ticks and 3,965 of 40,000, any request, steady supply at or above the use. At
  most 1,767 smelter-ticks behind, never more in the second half of the long runs. No failing case is known.
- Plain totals are NOT enough. Smelter 1 of the plant (part 1) can wait for its second sand while every other smelter is
  full of both (coal 10,10,10,10,10,9,10, sand 10,2,10,10,10,10,10 just after it came) and S is 253 over its mark. The
  invariant needs a bound on that wait, for one smelter at least, or a smaller weight for the sand of the others.
- Most behind, silicon held back: work - 40 silicon sold is at most 459; no smelter ever held more than 2 silicon.
- `more PLANTS hunt 7 SEED 25 4` finds such states in seconds; `trace.mjs drive.mjs plant 7 0` prints the plant.

## To run
Compile sim/drive.bend with -o to a .mjs file, write the plants with `node sim/trace.mjs DRIVE.mjs plant K FLOAT > PLANTS/K-FLOAT`,
build sim with cargo; the commands are listed at the top of sim/src/main.rs.
