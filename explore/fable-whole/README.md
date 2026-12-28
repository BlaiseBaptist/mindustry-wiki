# explore/fable-whole

Rust programs and results for the whole-problem task. Build: `cargo build --release`.

- NEWRULES.md: the analysis under rules P9-P12 (all Distribution blocks).
- src/sim.rs: tick simulator, a transcription of model/Machine.bend (smelter, conveyor, titanium
  conveyor, node only). `validate` replays tests/fixtures/traces/silicon.json.
- src/sat.rs + bin/scan, search, dirty, tricks, strip, grow: SAT search over static conditions for
  the old block list, each candidate simulated. `floatcheck`: Float timing to an exact repeat.
- bin/newfloor: the counting floor for the new rules.
- results/: outputs quoted in REPORT.md. prints/: prints in the exact text form (`run`, `floatcheck`).
