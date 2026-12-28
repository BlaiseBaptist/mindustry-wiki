INTERIM (branch claude/bend-sat2, work in explore/sat/ only; continues claude/bend-sat)

- Setup: Bend 2.0.41 and Lean 4.34.0, both sha256 as given. `$BEND model/Runs.bend --verdict` -> ALL PROOFS CHECK.
- OLD BLOCK LIST (P1-P8, finished; explore/sat/OLD-BLOCKS.md): minimum areas for k = 1..10
  exact supply: 8 14 22 28 36 42 48 56 64 70. Ample supply: 8 14 21 27 35 42 48 54 63 69.
  Lower bounds: DRAT-checked for a static encoding. Exceptions: exact k=5 (one print excluded by sampling
  only) and ample k=10 (68 still open). Witnesses: explore/sat/prints, simulated, not run in the game.
- NEW BLOCK LIST (P9-P12, new ports): started. Target 4k + 3 + ceil((k+1)/14).
