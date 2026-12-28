INTERIM: P8 as a block-independent definition and a quick condition that implies it are proved (model/Timing.bend). Not yet shown: that the 4x2 and the 7x2 meet the condition.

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

The quick condition (it replaces the belts-only proof pushed before):
- `on_time_or_late`: under Float a craft takes 40 ticks, or 41 and is then followed by up to 1,023 crafts of 40.
- `cover_tireless`: for any machine in which a craft clock is read only to see whether a craft ends. Follow the print
  from each of a list of states through one craft on time and through one late craft. If all of that is full work and leads
  back into the list, no smelter ever waits. No belt, gate or sorter is mentioned, so new blocks need no new theorem, only
  the four small laws (swap, read, again, whole) for the new tick.
- `ports_swap`, `ports_read`, `ports_again`, `ports_whole`: Ports.bend is such a machine.
- `quick_runs8(q, d, n, w, c)`: `P.runs`, `within_reach` and the computable `quick(d, w, c)` give `runs8(q, d, n)`.

Next: covers for the 4x2 and the 7x2, then the same laws for model/Blocks.bend.
