# The 4x3 of cost 126 (model/Gate*.bend)

- `gen/`: Python that writes the long model files: `docks` GateIn, `dawn` GateDawn, `dusk` GateDusk, `pour` GatePour, `tick` GateTick, `ride` GateRide, `feed` GateFeed.
  `tools/run.sh` writes GateRuns. GateAny and the rest are written by hand. `tools/one.sh GEN MODEL` writes one file and checks it quickly;
  what counts is `bend FILE --verdict`.
- `src/main.rs`: the proof's invariant on random hostile supply, after every visit: `cargo run --release -- 30 20000`.
- `src/bin/pause.rs`: supply that stops and comes back: `cargo run --release --bin pause`. Results: `adversary/pauses.txt`.
- `adversary/`: the print for `sim2` (explore/sim2 of t3/finish-bend-proof ae4d038). `run.sh` runs its search for bad supply (`results.txt`).
  `pause.rs` repeats the pauses in sim2, which shares no code with `src/sim.rs` (`pauses-sim2.txt`).
