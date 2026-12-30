FINISHED: the four parts are proved, and up to 3 silicon a second the answer is certain under the official law with no open argument.

# From uneven supply to the certain answer (branch claude/bend2-core, issue #75)

The official law is `Rule.works`: a print keeps its request for every arrival pattern of coal and sand that doesn't fall behind the
guaranteed rate. `RuleTop.official` is that law and nothing else.

## Proved

**model/RuleCertain.bend**, nothing assumed. For every request q that wants something, with enough coal and sand (`Supply.Fits`):
- `certain_one`: q needs one smelter (up to 1.5/s): `Final.Certain(official, q)`. The 4x2 of 8 tiles meets the official law, and no
  design in any number of copies that meets it scores lower, or as low with fewer copies.
- `certain_two`: the same for two smelters (above 1.5 and up to 3/s), the 2x6 of 12 tiles.
- `files_one`, `files_two`: the same about blueprint files, `Files.Certain(m, official, q)`.
As before, this is about score and copies. It doesn't say that no print of the same size costs less.

**model/RuleTop.bend**: `sure`, `top`, `plain`, `sure_files`, `top_files`, `plain_files`: Top.bend with the official law. Open arguments:
- `run : Run(q)`: the claim `AnyUp` for the print the table picks for q.
- `rooms : Rooms(q)` (not in `plain`, `plain_files`): the size limits that are still open. `rooms_over` gives it from `Top.Rooms(q)`,
  so each limit proved for the older law counts.
- `steady_once(q, d, n, w)`: `Rule.works` implies `Law.works`, with the fact asked for once (`Rule.works_steady` wants it twice).
  `AnySupply.any_decided` gives the second copy. So no limit had to be stated anew.

**model/AnyRuns.bend**: from `claim : AnyUp(p, top)`, asked for once:
- `copies_any`: `AnySupply.keeps_any` for every request and every number of copies that brings a copy's share down to top or less,
  for all rates connected (rs) and all guarantees (gs) that `Law.offers` allows, each inlet on its own.
- `core_any`, `row_many`, `row_any`: `Rule.works(q, design, n)`; `row_any` is for row k in the number of copies the table takes.

**model/BehindAny.bend**: from facts about each tick to `AnyUp`: `lag_by`, `lag_items` (work held), `sells_any` (silicon), `up_by`. The
debt of each inlet is part of the invariant; a proof sees only whether an item comes and that no inlet owes a whole one.
How to use it: explore/core/INTERFACE.md. Neither print needed it in the end; it is there for the larger ones.

**Copied unchanged**: model/OneAny.bend (`one_any`, claude/bend2-one ea58cde), model/TwoAny.bend (`two_any`, claude/bend2-two f83dfab).

## Only computed

Nothing here rests on a search or a simulator run.

## Missing, and where to pick it up

- 4.5/s: `AnyUp(Table.chosen(3n), Table.rate(Table.units_at(3n)))` and `Top.Rooms(q)` for three smelters. With both,
  `RuleTop.sure` gives the answer as in RuleCertain.bend. The same for 6 and 7.5/s with rows 4 and 5.
- `BehindAny.lag_items` was used only on a plant without blocks (tests/model/behindany.bend), not yet on a real print.
- model/STATUS.md and the comment in model/Rule.bend still say that no print is proved for the official law. I left existing files alone.

## Verdicts seen

`bend FILE --verdict` printed exactly ALL PROOFS CHECK on the final text of each:
- model: BehindAny (62 s), AnyRuns, OneAny, TwoAny, RuleTop (106 s), RuleCertain (182 s)
- tests/model: behindany (53 s), anyruns (61 s), ruletop (81 s), rulecertain (164 s)

For whoever writes tests: with a fixed request the kernel can run out of fuel, since it unfolds a whole print. Keep the request a variable.
