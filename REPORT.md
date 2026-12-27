IN PROGRESS — interim report

Setup: both checksums matched (bend 2.0.41 dd76436b..., lean 4.34.0 caaa9835...);
`$BEND model/Runs.bend --verdict` printed ALL PROOFS CHECK.

Done so far: model/Supply.bend proves conservation (laws `step_ledger`, `ledger`,
`init_empty`, `silicon_le_coal`, `silicon_le_sand`); `$BEND model/Supply.bend --verdict`
prints ALL PROOFS CHECK. Still to do: the rate laws on `Runs.runs`, the decision
`possible`, and tests/model/supply.bend.
