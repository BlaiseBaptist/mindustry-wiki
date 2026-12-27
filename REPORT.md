# Compose (claude/bend-compose) - interim

Status: work in progress. `$BEND model/Compose.bend --verdict` prints
`ALL PROOFS CHECK` (about 4 s) at commit "the update loop of a closed, fairly
ordered print is its groups' loops".

Proved (kernel-checked, no holes, no assumed lemmas):

    run_rel(fuel, fa, fb, parts, fire, g, w, a, b,
      rel: Rel(g, w, a, b), fair: Yes(fair_run(fuel, parts, fire, g, w)),
      la: Yes(le(fuel, fa)), lb: Yes(le(fuel, fb)),
      ct: Yes(closed(g, True, parts)), cf: Yes(closed(g, False, parts)))
      -> Rel(g, M.run(fuel, parts, fire, w), M.run(fa, parts, fire, a), M.run(fb, parts, fire, b))

A group is a mask g with a side (index i is on side bit i of g). Rel: each
side has the whole's cells where it is, the whole's entries of the order and
of the done list that are its own, in order, and sold / wrong / lost add up
(sum, or, or). closed: no belt or smelter of a side hands an item to (or reads
the cell of) the other side. fair_run is computed on the whole run alone:
every time a belt falls asleep, the swap of the last entry keeps each side's
own order (`keep(g, p, swap T) == swap(keep(g, p, T))` for the sleeper's side,
`keep(g, not p, swap T) == keep(g, not p, T)` for the other), and the loop
ends before its fuel. Machine's loop is the same `M.run` that `Ports.tick` uses.

The unconditional claim is false: the shared order matters. A 4x2 print plus
one lone belt never fed (5 parts), with order [4,1,0,2,3]: at tick 134 the
whole's counters differ from the sum of the groups' (computed natively over
all 120 orders: 24 differ, all with the lone belt in the first two places).
To come: the tick theorem for Ports.tick, the counterexample in
tests/model/compose.bend, final report.
