INTERIM: P8 as a definition (model/Timing.bend). The quick condition is not there yet.

`$BEND model/Timing.bend --verdict` printed: ALL PROOFS CHECK

Proved so far:
- `runs8(q, d, n) = P.runs(q, d, n) & busy(float(d), q, n)`: runs under Nominal, and under
  Float the smelters keep up 40 ticks of work per silicon asked, for ever, within a constant.
- `runs8_decide`: decidable for every design. `runs8_runs`: runs8 implies P.runs.

Scouting with a C++ copy of the model (not in the repo, not a proof): under Float every
real-game result listed in the task for tests/fixtures/banks/side is reproduced over 72,000
ticks. Nominal gets titanium at 3 coal/s wrong. The for-ever answers are being computed.

Next: a quick structural condition that implies runs8, and the 4x2 and 7x2 meeting it.
