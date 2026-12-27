INTERIM (not finished) — claude/bend-pattern

Rust tick simulator in explore/pattern (a transcription of `step` in model/Machine.bend,
generalised to many inlets and sinks). `cargo run --release -- validate` checks it against
tests/fixtures/traces/silicon.json: 17/18 traces match every tick bit for bit; the 18th is
"powered by the source", which model/MACHINE.md lists as a known model/trial difference.
Pattern search: in progress.
