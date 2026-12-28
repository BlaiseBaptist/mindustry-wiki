INTERIM: the end is restated for the new Final.answer (below) and checks. Next: a limit by the rate, and the unloader's rate.

# A better slope than 4 1/14 (claude/bend-slope)

Base: t3/bend-laws-snapshot at 5e0e27d, with claude/bend-final at 59d4425 merged. Files: model/Slope.bend, tests/model/slope.bend, explore/slope/.

## Result: slope 569/126 = 4.5159, with no open argument

    best_limit(u) = 4u + max(2, ceil(4u/9)) + ceil((u+1)/14)

`usable(d)` counts the smelters with power that raw items can reach and whose silicon can leave. It takes the
place of `powered(d)`, for which this limit is false: `idle_lit` is legal, has 8 powered smelters, 1 usable and
area 36; the limit at 8 is 37. No rates are used.

**Proved in Bend** (model/Slope.bend; Yes(b) is {b == True{} : Bool}, O is PortFacts, Fin is Final):

    best_law(+q, +d, +n, w: L.works(q, d, n), +m: Yes(Nat.is_lt(0n, usable(d)))) -> Yes(Nat.is_le(best_limit(usable(d)), O.area(d)))
    best_legal(+d, +q, +m: Yes(Nat.is_lt(0n, usable(d))), +y: Yes(B.legal(d, q))) -> Yes(Nat.is_le(best_limit(usable(d)), O.area(d)))
    certified(+d, +q, +y: Yes(B.legal(d, q))) -> Yes(H.certifies(B.init(B.job(d)), marks(d)))
    usable_ample(+q, +d, +n, w: L.works(q, d, n)) -> Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, usable(d)))
    share_usable(+q, +d, +n, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n)) -> Yes(Nat.is_le(Fin.share_needs(q, n), usable(d)))
    limit_rises(m: Nat) -> Yes(Nat.is_le(best_limit(m), best_limit(1n+m)))
    size_share() -> Fin.Size(Fin.loose, best_limit)
    top_rises(m: Nat) -> Yes(Nat.is_le(top_limit(m), top_limit(1n+m)))
    size_top() -> Fin.Size(Fin.loose, top_limit)
    best_usable(+q, +rows: +List<Fin.Row>, serve: Y.Wants(q) -> Supply.Fits(q) -> Fin.Serves(Fin.loose, q, rows)) -> Fin.Verdict(Fin.loose, q)

`top_limit` is the larger of `best_limit` and `Fin.tight`: 8 12 15 19 24 28 33 37 41 46 for 1 to 10 smelters.
`best_usable` is Final.answer with size_top, for Law.works itself. What it still takes is the table of prints.

## The points of the task

| Point | State |
| --- | --- |
| 1. Rows of the window2 program | audited by reading, explore/slope/AUDIT.md. `in-DB` fails. `inlets-*` fail as counts of blocks (at most 4 tiles). k = `powered` fails. Without them: 4.6415 k - 1.04, less at most 4 (certificate computed and checked with fractions, rows not proved) |
| 2. A slope proved for every d | done, 4.5159, for `usable` in place of `powered` |
| 3. What a block passes on in n ticks | **not done**. The proved slope needs no such bound. The program needs them to get above 4.4548 |

Next step, not started: the unloader's 11 items a second. That row alone brings the program from 4.4548 to 4.6214
(computed). It needs a count of work done instead of usable smelters.

## Verdicts seen

- `model/Slope.bend --verdict`: `ALL PROOFS CHECK` (24 s)
- `tests/model/slope.bend --verdict`: `ALL PROOFS CHECK`. Kernel checks of single prints: `idle_lit` and
  `double_port` (one block, two inlets) are legal, `one_side` is refused, k2-4x3 has 2 usable smelters on 12
  tiles, and the limits for 1 to 14: 7 11 15 19 24 28 33 37 41 46 50 55 59 65.
- Its main (a test, not proof): `idle_lit` makes 90 of 90 silicon in 3600 ticks at all four supplies, both timings.
