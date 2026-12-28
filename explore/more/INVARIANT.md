# The 6x4 (k = 4), the 7x4 (k = 5) and what is known of the 8x5 (k = 7)

Nothing on this page is proved. It is measured with explore/more/sim, a Rust machine that loads the plant the
compiled model builds and equals the compiled B.step in the whole state (88,000 ticks for each print).

## Totals
C = 40 (coal in smelters, stacks, belts and the feed's backlog) - (ticks of craft done in the crafts under way), S = 20 (the
same for sand) - (the same ticks). A tick of work lowers both by 1, supply at or above the use raises both by the request's
work unless the backlog is at its cap of 5. So for model/Behind.bend `counted` two things are left:
1. while a feed's backlog is at its cap, C (S) is at least a mark;
2. while a smelter doesn't work, C or S is under its mark.

Most and least found by hill climbing (`hunt`: supply changing at any time from nothing to all the block carries, both
timings, any neighbour orders, unloader counters and update orders):

| print | coal at its cap: C at least | sand at its cap: S at least | marks tried | a smelter idle: both over the marks by |
|---|---|---|---|---|
| 6x4 | 1511 | 1173 | 1500, 1160 | -205 (never) |
| 7x4 | 1999 | 1256 | 1990, 1240 | -319 (never) |
| 8x5 | 2676 | 1309 | 2660, 1300 | +253 (happens) |

So for the 6x4 and 7x4 the plain totals look enough: no deadline and no ghost. A smelter is idle only with little in the
whole print, although unset unloaders feed some smelters.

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
