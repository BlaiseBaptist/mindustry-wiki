# Banks of smelters: exploration report (interim)

Work in progress. Done so far:
- explore/src/sim.rs: Rust transcription of model/Machine.bend's tick, generalised to many feeds and sinks.
- explore/validate.mjs: replays tests/fixtures/traces/silicon.json; the simulator matches 17 of 18 traces
  bit for bit on every tick (the 18th, "powered by the source", differs as the Bend model does).
Next: exhaustive search for k = 1..4, repeating patterns, lower bound.
