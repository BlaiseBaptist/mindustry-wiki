INTERIM (branch claude/bend-sat2, work in explore/sat/ only; continues claude/bend-sat)

# Minimum-area silicon prints under P1-P8, k = 1..10: work in progress
- Setup: Bend 2.0.41 and Lean 4.34.0, both sha256 as given. `$BEND model/Runs.bend --verdict` -> ALL PROOFS CHECK.
- Static lower bounds 8 14 21 27 35 42 48 54 62 68 (claude/bend-sat, DRAT) do not depend on timing, so they stay valid under P8.
- New Rust simulator explore/sat/fast: same state as sim.py after every tick (85 configs, 3 timings, 1000 ticks), and under
  Float it gives the real-game verdict on all 18 fixtures of tests/fixtures/banks/side and the 7x2 and 14x2 prints.
- Complete static lists: k=3 3x7: 258, k=4 3x9: 70, k=5 5x7: 1598, k=8 6x9: 0. Next: run them all under P8.
