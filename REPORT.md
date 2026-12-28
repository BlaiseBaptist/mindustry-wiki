FINISHED
# A better slope than 4 1/14 (claude/bend-slope)

Base: t3/bend-laws-snapshot at 5e0e27d, with claude/bend-final at 59d4425 merged. Files: model/Slope.bend, tests/model/slope.bend, explore/slope/.

## Result: slope 569/126 = 4.5159, with no open argument

    best_limit(u) = 4u + max(2, ceil(4u/9)) + ceil((u+1)/14)

`usable(d)` counts the smelters with power that raw items can reach and whose silicon can leave. It takes the
place of `powered(d)`, for which this limit is false: `idle_lit` is legal, has 8 powered smelters, 1 usable and area 36; the limit at 8 is 37. No rates are used.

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
    rate_law(+q, +d, +n, +want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n)) -> Yes(Nat.is_le(rate_limit(share_rate(q, n)), Fin.area(d)))
    rate_rises(+r: Rate.Rate, +s: Rate.Rate, h: Yes(Rate.is_le(r, s))) -> Yes(Nat.is_le(rate_limit(r), rate_limit(s)))
    pass_most(+vs: +List<Visit>, +set, +unit, +full, +parts, +me, +c: B.Cell, +s: Yes(sane_lift(unit, full)), +old: T.Below(timer_of(c), full))
      -> T.Le(Nat.mul(T.val(full), pass_count(vs, set, unit, full, parts, me, c)), Nat.add(T.val(timer_of(c)), Nat.mul(T.val(unit), visits(vs))))
    eleven(+vs, +set, +parts, +me, +c, +e: {T.val(timer_of(c)) == 0n : Nat}) -> T.Le(Nat.mul(pass_count(vs, set, 11, 60, parts, me, c), 60n), Nat.mul(visits(vs), 11n))

- `top_limit` is the larger of `best_limit` and `Fin.tight`: 8 12 15 19 24 28 33 37 41 46 for 1 to 10 smelters.
- `best_usable` is Final.answer with size_top, for Law.works itself. It still takes the table of prints.
- `rate_limit(r) = top_limit(ceil(r / 1.5))`, r in silicon a second; `share_rate(q, n)` is what one of n copies is asked for. Kernel checks: 19 at 6, 24 at 7.5, 28 at 7.95, 41 at 13.5. The known prints there have 24, 28, 32 and 50 tiles.
- `eleven_float` is `pass_most` with the Float constants, 2097152 and 11439011, for any first timer up to full.

## The unloader
`pass_most` holds for any list of updates of one unloader, set or not, with any plant state at each of them. It uses no lemma of FourUp.bend: those need the gates' state, this doesn't. It counts an update that changes any block's contents as one pass. Tested: the unloader of k3-9x2 makes 660 in 3600 updates on states of that print, exactly 11 a second.
Not proved: that a block has one update a tick, that other updates leave its timer alone, that a pass is one item.

**Not done: the rate row for whole prints**, so the slope is still 4.5159. Computed, area by the program for k smelters' work:

| k | 1-8 | 9 | 10 | 12 | 16 | 20 | 50 | 100 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| best_limit | - | 41 | 46 | 55 | 74 | 91 | 227 | 453 |
| with the unloader row | no higher | 42 | 46 | 56 | 75 | 93 | 231 | 463 |

It gives nothing at 6, 7.5 and 7.95 a second, and 1 tile at 13.5. Missing for it:
1. a ledger over B.step for the whole plant: the coal and sand that smelters get from unloaders, plus the silicon unloaders take, is at most the sum of their passes plus a constant (the size of Handover.bend);
2. a new count of tiles in which an unloader pays by what it passes, and smelters by work done. By hand this looks like 1/2 for the 4/9, slope 4.5714 (argued, not proved).

## Verdicts seen
- `model/Slope.bend --verdict`: `ALL PROOFS CHECK`
- `tests/model/slope.bend --verdict`: `ALL PROOFS CHECK`. Kernel checks: the limits above, `best_limit` for 1 to 14, `idle_lit` and `double_port` legal, `one_side` refused, k2-4x3 has 2 usable smelters on 12 tiles.
- Its main (tests, not proof): `idle_lit` makes 90 of 90 silicon in 3600 ticks at all four supplies in both timings; the unloader run above.

explore/slope/AUDIT.md: audit of the window2 rows: `in-DB` and k = `powered` fail, `inlets-*` fail as counts of blocks.
