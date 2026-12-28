INTERIM

# A better slope than 4 1/14 (claude/bend-slope)

Base: t3/bend-laws-snapshot at 5e0e27d. Files: model/Slope.bend, tests/model/slope.bend, explore/slope/.

## State

**Proved in Bend** (model/Slope.bend), for every q, d, n:

    area_law(q, d, n, w: L.works(q, d, n), m: Yes(Nat.is_lt(0n, usable(d)))) -> Yes(Nat.is_le(limit(usable(d)), O.area(d)))
    fits_legal(d, q, m: Yes(Nat.is_lt(0n, usable(d))), y: Yes(B.legal(d, q))) -> the same, from B.legal alone
    limit(u) = 4u + ceil(4u/9) + ceil((u+1)/14)          slope 569/126 = 4.5159

`usable(d)` counts smelters with power that raw items can reach and whose silicon can leave. It replaces
`powered(d)`, for which this limit is false (`idle_lit` below). No rates are used.

| Claim | State |
| --- | --- |
| The area law above | proved in Bend, no open argument |
| A design that works has enough usable smelters, so that the law can go into Final.answer (`Yield(usable)`) | open, next: the marks of Slope.bend have to satisfy `Handover.certifies`. Tested on 180 random placed designs, no failure |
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
