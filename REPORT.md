FINISHED - branch claude/bend2-one. The 4x2 for one smelter is proved to keep up for every arrival pattern, with no argument left open.

## Proved: model/OneAny.bend
    law one_any: AnyUp.AnyUp(Tb.chosen(1n), Tb.rate(Tb.units_at(1n)))
At every rate r up to 1.5 silicon a second, for all rates the inlets are connected for and all rates they guarantee that are enough
for r and that the belts carry, for every neighbour order (Luck) and for every arrival pattern that keeps the guarantee: one constant
bounds the silicon that is missing under Nominal, and one the smelter's work that is missing under Float. With r = a / (1 + p) the
constants are 225 (1 + p) and 4260 (1 + p), in units of 1 / (60 (1 + p)) of an item and of a smelter-tick: 3.75 silicon and 71 ticks.
The arguments of the law are those of AnyUp and nothing else. No @unsafe, no hole, no assumed lemma.

The steps underneath, all in the same file:
- feed40, feed20: an inlet that brings one item or none keeps the schedule of its belt.
- keep: one tick keeps the invariant Inv, for both timings and every update order.
- beh, sel: the same over all ticks of an arrival pattern, by induction on the pattern.
- after_eq, gain_work, gain_sil: the short machine of FourRuns is Blocks.step with these arrivals (AnySupply.gained).
- owes_fair: AnySupply.Fair says that neither inlet ever owes a whole item.

## How it works, for the other prints
FourRuns needs one thing of a steady supply: the backlog, in units of 1 / D of an item, grows by at least the guarantee in each tick.
For uneven arrivals count `level * D + owed` instead of the backlog (`hold` in the file): whole items at hand plus what the inlet
owes, D being the guarantee's denominator.
- It grows by at least the guarantee in every tick, whether an item came or not (`grows`).
- A release takes D off it (`let_go`).
- A full inlet may drop its debt, since five items cover more than a tick needs (`k_five`, `own40`).
- With no item at hand it is below D, so the next item isn't due yet (`Low`, `low1`, `low2`).
Every other clause of the steady invariant stays as it is. A steady proof with a clause like K40 should carry over the same way.
AnySupply.Fair can be used only once in a proof; `both_settle` reads both inlets' counts off one use.
I didn't use model/BehindAny.bend of claude/bend2-core; it wasn't there.

## Tested, not proved
explore/one/ghost_any.py: the invariant on 240 random runs of 6,000 ticks with uneven arrivals (rushes, gaps, full inlets): no violation.

## Verdicts seen (Bend 2.0.41, Lean 4.34.0), each exactly ALL PROOFS CHECK
- model/OneAny.bend (68 s)
- tests/model/one_any.bend (73 s): the law in full, and at 1.5 and 0.1 silicon a second
- unchanged files: model/FourRuns.bend, model/AnyUp.bend, model/KeepUp.bend

## Missing
- Nothing of this task. Not part of it, and not done: Rule.works for one smelter. It needs one_any for the table's number of copies
  (a row_run for AnyUp in place of KeepUp.row_run) and the legal part, which Certain.bend has.

## To regenerate
`python3 explore/one/gen.py` at the repository root writes model/OneAny.bend; explore/one/README.md says what is in which part.
No existing file was changed. The test is tests/model/one_any.bend.
