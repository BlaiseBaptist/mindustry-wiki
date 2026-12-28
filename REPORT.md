INTERIM: P8 as a block-independent definition (model/Timing.bend). The quick condition for belt prints is not there yet.

`$BEND model/Timing.bend --verdict` printed: ALL PROOFS CHECK

Proved so far, for any machine given as (state S, step, dial) where dial reads the fault flag and the smelters' craft clocks:
- `busy_on(~S, ~step, ~dial, s, q, n)`: under Float the smelters work 40 full-speed ticks per silicon asked, for ever, within a constant.
- `busy_on_decide`: decidable for every machine that comes with a repeated state.
- `tireless_busy`, `busy_tireless`: at 1.5/s per smelter it says exactly that only a bounded number of smelter-ticks is lost.
- `steady_tireless`: a bounded potential that pays for every lost tick proves it without following the millions of ticks.
For Ports.bend: `runs8(q, d, n) = P.runs(q, d, n) & busy(float(d), q, n)`, `runs8_decide`, `runs8_runs`.

Scouting with a C++ copy of the model (not in the repo, not a proof): under Float every real-game result listed in the
task for tests/fixtures/banks/side is reproduced over 72,000 ticks. Followed for ever (until the state repeats), plain
conveyor passing a smelter at 1.5 coal/s does jam, after 44,739,299 ticks (about 207 hours): 20 minutes cannot show it.

Next: a quick structural condition for belt prints that implies runs8, also with extra supply (P11), and the 4x2 and 7x2 meeting it.
