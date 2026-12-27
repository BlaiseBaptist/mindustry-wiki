INTERIM (work in progress, branch claude/bend-sat)

# SAT search for minimum-area silicon prints under the port rules P1-P7

- Setup: Bend 2.0.41, Lean 4.34.0 (sha256 matched). `$BEND model/Runs.bend --verdict` -> ALL PROOFS CHECK
- Solvers: CaDiCaL 1.7.3 (Ubuntu cadical 1.7.4-1), drat-trim (git 2e3b2dc0), python-sat 1.9.dev27.
- Simulator explore/sat/sim.py reproduces all 18 kernel-checked Float states of the 4x2
  print in tests/model/machine.bend exactly (check_trace.py).

So far:
- k=2: every box of area < 14 refuted by SAT, DRAT proofs verified by drat-trim.
  2x7 (=7x2) has 12 static solutions; one runs in simulation:
  `vv / ss / Ss / <N / ss / Ss / ^^` (rows top first), 3.0 silicon/s, works for 8 of 8 tile orders.
- k=3: areas < 21 refuted (DRAT verified); 3x7 prints pass Nominal simulation; robustness checks running.
- k=4: areas < 27 refuted (DRAT verified); 3x9 being simulated.
