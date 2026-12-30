FINISHED: the 2x6 of cost 127 keeps up for every arrival pattern, with no open argument (branch claude/bend2-two)

Started from t3/finish-bend-proof bbeffe1. New files: model/TwoAny.bend, tests/model/twoany.bend, this report. Nothing else is changed.

## Proved in Bend: model/TwoAny.bend

    law two_any: Up.AnyUp(Tb.chosen(2n), Tb.rate(Tb.units_at(2n)))

Tb.rate(Tb.units_at(2n)) is 60 units of 0.05, 3 silicon a second. In words: for every request r up to 3 a second, every pair of rates the
print is connected for, every pair of rates that is guaranteed (both hold what r uses), every luck, and all arrivals that keep the
guarantee, one constant bounds the missing silicon (Nominal) and one the missing smelter work (Float).
Open arguments: none. No @unsafe, no holes, no assumed lemma.

The law it comes from says the same without the table:

    def steady_any(l, r, gc, gd, c, s, top: r <= 3, hc: r <= gc, hd: 2 r <= gd, oc: gc <= 30, od: gd <= 30) ->
      Up.SteadyAny(live0(Nominal, l, c, s), live0(Float, l, c, s), r, [per_tick(gc), per_tick(gd)])

## How: no new fact about the shared belt was needed

Say an inlet guarantees n / d of an item a tick, w items wait and it owes g (AnySupply.owed). Count its backlog as d w + g.
- In every tick this count grows by n or more, by more only if an early item wipes out a debt.
- So one tick with any arrivals is one tick of a steady supply k / d with k >= n, a new k for each tick (`Pick`, `pick`, `meets`).
- The old invariant (TwoRuns.State) uses only the denominator of the supply and that it is enough. So it moves from n / d to k / d and
  back (`aimed_rates`), and the old tick TwoRuns.go_ok is used unchanged.
- One case has to be ruled out: a late item that is forgiven because the inlet is full. A full inlet owes nothing (`Full`), and its
  backlog doesn't grow without an arrival (`grown`), so nothing was due.
- The arrivals are part of the state of a machine `Ride`. So Behind.counted_by and sells_by apply as they are, and `made_gained` turns
  their count into AnySupply.gained. model/BehindAny.bend of session core wasn't needed; it wasn't on the remote when I looked.

I didn't test the invariant on random runs first: the tick is a case of one that was already proved.

## For the other prints

The method needs three things from a print's steady proof: a one-tick law for a state whose backlogs are any numbers, an invariant that
uses the supply only as "at least so much" and through its denominator, and two feeds with rates below one item a tick.
Free of the print: `Ride`, `next`, `now`, `made_gained`, `Pick`, `pick`, `come_owes`, `Kept`, `kept_line`, `Grown`, `grown_took`,
`silicon_least`, `labour_least`, `both_settled`, `under_one`.
Tied to this print, but only by the names TwoRuns.parts, feeds2, U, Aim and Far: the rest. For another print replace these names and keep
the text. `meets` and `fed_is` need two feeds, coal first.

## Verdicts seen on the final text (`bend FILE --verdict`)

- model/TwoAny.bend: ALL PROOFS CHECK
- tests/model/twoany.bend: ALL PROOFS CHECK

tests/model/twoany.bend uses the law at exactly 3 a second with 3 coal and 6 sand guaranteed while connected for 11 and 11. It checks that
less coal is refused, and that at 3 a second 19 empty ticks keep the guarantee and 20 don't.

## Only computed, and missing

- Only computed: nothing new here.
- Not part of this task: Rule.works itself for one and two smelters. It needs the step from AnyUp to Rule.works and the 4x2.
