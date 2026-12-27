INTERIM (work in progress, branch claude/bend-floor)

# Area floor for a print with k running smelters

Plan: count tiles. Each running smelter needs its own 2x2 body, its own coal
inlet and its own sand inlet (a belt has one exit, so an inlet's items reach
one smelter), a share of a silicon belt (one belt touches at most 3 smelters
without facing one) and a share of a node (at most 4 touched + 10 linked).
So area >= 6k + ceil(k/3) + ceil(k/14). Inlets also sit on the box edge.

Toolchain: bend 2.0.41 and lean 4.34.0, checksums matched;
`bend model/Runs.bend --verdict` printed ALL PROOFS CHECK.

Nothing proved yet; model/Floor.bend is being written.
