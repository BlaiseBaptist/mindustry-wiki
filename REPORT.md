IN PROGRESS: monotonicity route for Best.Seed() (branch claude/bend-mono)

Interim. Setup checked: bend 2.0.41 and lean 4.34.0 checksums match;
`bend model/Runs.bend --verdict` prints ALL PROOFS CHECK.

Plan: model/Mono.bend runs the machine on arbitrary arrival schedules
(uncapped outside queue per inlet); tests/model/mono.bend tests, compiled,
that earlier arrivals never lower cumulative silicon, before any proof.
Nothing proved yet.
