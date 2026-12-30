NOT FINISHED: up to 3 silicon a second all is proved, with the print named. For 3 to 4.5 a second only the size limit is open: NoLeak and NoCross.

# From uneven supply to the certain answer (branch claude/bend2-core, issue #75)

The official law is `Rule.works`: a print keeps its request for every arrival pattern of coal and sand that doesn't fall behind the
guaranteed rate. `RuleTop.official` is that law and nothing else.

## Proved

**model/RuleNamed.bend**, nothing assumed: the answers with the print written out. `Best(q, d, a, n)` says: d in n copies meets
`Rule.works` for q, `F.area(d) == a`, and no design in any number of copies that meets it beats a tiles in n copies (`Final.Floor`).
For a request of w silicon with c coal and s sand a second, `R.Le(w, c)` and `R.Le(2 w, s)`:
- `best_one`: 0 < w <= 3/2 gives `Best(q, four_by_two(w), 8n, 1n)`. `best_two`: 3/2 < w <= 3 gives `Best(q, two_by_six(w), 12n, 1n)`.
- `design_one`, `design_two`: these are `Table.design(1n, q, 1n)` and `Table.design(2n, q, 1n)`. `named_one`, `named_two`: the same
  results from `needed(q) == 1n` or `2n`. `best_row`: for any q, the row the table picks in its number of copies, from `Run(q)`, `Rooms(q)`.

**model/RuleCertain3.bend**: 3 < w <= 9/2, one copy, 18 tiles. **Two arguments are open:** `leak : Flow.NoLeak()`, `cross : Flow.NoCross()`.
- `best_6x3`: `Best(q, six_by_three(w), 18n, 1n)` for the 6x3 of cost 192, written out. The part that it meets the law uses neither argument.
- `best_three`: for any print p of 18 tiles with `Good(3n, p)`, `TwoPorts(p)` and `claim : AnyUp(p, Table.rate(90n))`.
- `floor_three`: that nothing beats 18 tiles in one copy, from `leak` and `cross`.

**model/RuleCertain.bend**, nothing assumed. For every request q that wants something, with enough coal and sand (`Supply.Fits`):
- `certain_one`: q needs one smelter (up to 1.5/s): `Final.Certain(official, q)`. The 4x2 of 8 tiles meets the official law, and no
  design in any number of copies that meets it scores lower, or as low with fewer copies.
- `certain_two`: the same for two smelters (above 1.5 and up to 3/s), the 2x6 of 12 tiles.
- `files_one`, `files_two`: the same about blueprint files, `Files.Certain(m, official, q)`.
As before, this is about score and copies. It doesn't say that no print of the same size costs less.

**model/RuleTop.bend**: `sure`, `top`, `plain`, `sure_files`, `top_files`, `plain_files`: Top.bend with the official law. Open arguments:
- `run : Run(q)`: the claim `AnyUp` for the print the table picks for q.
- `rooms : Rooms(q)` (not in `plain`, `plain_files`): the size limits that are still open. `rooms_over` gives it from `Top.Rooms(q)`,
  so each limit proved for the older law counts: `steady_once` gives `Law.works` from `Rule.works`, asked for once.

**model/AnyRuns.bend**: from `claim : AnyUp(p, top)`, asked for once:
- `copies_any`: `AnySupply.keeps_any` for every request and every number of copies that brings a copy's share down to top or less,
  for all rates connected (rs) and all guarantees (gs) that `Law.offers` allows, each inlet on its own.
- `core_any`, `row_many`, `row_any`: `Rule.works(q, design, n)`; `row_any` is for row k in the number of copies the table takes.

**model/BehindAny.bend**: from facts about each tick to `AnyUp`: `lag_by`, `lag_items` (work held), `sells_any` (silicon), `up_by`. The
debt of each inlet is part of the invariant; a proof sees only whether an item comes and that no inlet owes a whole one.
How to use it: explore/core/INTERFACE.md. Neither print needed it in the end; it is there for the larger ones.

**Copied unchanged**: OneAny (claude/bend2-one ea58cde), TwoAny (claude/bend2-two f83dfab), Flow and Rooms3 (claude/bend2-cross 1c33d83),
ThreeAny, ThreeGood and the 18 files they need (claude/bend2-three 5a1cb2b).

## Only computed

Nothing: no search and no simulator run is used.

## Missing, and where to pick it up

- 4.5/s: `NoLeak` (claude/bend2-leak works on it) and `NoCross`, which was not in the task; I found no branch that proves it.
- 6 and 7.5/s: the same steps with `Rooms3.rooms_four` (it also needs `Flow.Last`) and `rooms_five`.
- `BehindAny.lag_items` was used only on a plant without blocks (its test). STATUS.md and Rule.bend's comment are out of date.

## Verdicts seen

`bend FILE --verdict` printed exactly ALL PROOFS CHECK on the final text of each. Run heavy ones one at a time: three at once ran out of memory.
- model: BehindAny, AnyRuns, OneAny, TwoAny, RuleTop, RuleCertain, Rooms3 (with Flow), RuleNamed, ThreeAny, RuleCertain3
- tests/model: behindany, anyruns, ruletop, rulecertain, rulenamed, rulecertain3
