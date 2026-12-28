INTERIM

# A better slope than 4 1/14 (claude/bend-slope)

Base: t3/bend-laws-snapshot at 5e0e27d. Files: model/Slope.bend, tests/model/slope.bend, explore/slope/.

## State

**No slope above 4 1/14 is proved yet.** What is there is its main counting step.

Goal: area >= 4u + ceil(4u/9) + ceil((u+1)/14), slope 569/126 = 4.5159, for u = `usable(d)`: smelters with
power that raw items can reach and whose silicon can leave. No rates are needed for it. It can't be proved
for `powered(d)`: see `idle_lit` below.

| Claim | State |
| --- | --- |
| A block of m tiles that moves items serves at most 9m/4 smelters, summed over the site: 4 * (smelters reached by raw items that also reach a sink) <= 9 * (tiles of movers) (`four_nine`) | proved in Bend |
| The two searches (raw items forward, silicon backward) are closed and well founded (`ranks_ok`, `forest`, `grows`) | proved in Bend |
| Blocks outside the print carry no part of the count (`all_bare`, `outer_lone`) | proved in Bend |
| From these to the area of a design | open, next |
| Works and `usable` too small contradict each other (the marks satisfy `Handover.certifies`) | open; tested on 180 random placed designs, no failure |
| Rows of the window2 program under the present law | audited by reading, explore/slope/AUDIT.md |
| Slope left in that program: 4.6415 k - 1.04, less at most 4 | certificate computed and checked; rows not proved |

## The audit in short

- Fails: `in-DB` (an unset unloader brings ore and silicon through one side). Weakened, 4.6722 becomes 4.6415.
- Fails as a count of blocks: `inlets-coal`, `inlets-sand` (one block may be two ports). Costs at most 4 tiles.
- Fails for `powered`: a lit smelter need not work.
- The rest holds as far as reading shows. The rate rows have no Bend proof.

## Verdicts seen

- `model/Slope.bend --verdict`: `ALL PROOFS CHECK`
- `tests/model/slope.bend --verdict`: `ALL PROOFS CHECK`. Kernel checks: `idle_lit` is legal with 8 powered,
  1 usable, area 36 (the limit at 8 would be 37); `double_port` is legal; `one_side` is refused.
- Its main (a test): `idle_lit` makes 90 of 90 silicon in 3600 ticks at all four supplies tried, both timings.
