INTERIM (branch claude/bend-sat2, work in explore/sat/ only; continues claude/bend-sat)

# Exact minimum areas, new block list (P1-P12, corrected ports)
| k | minimum area | status |
| --- | --- | --- |
| 1 | 8 | counting floor 4k + 4; 4x2 |
| 2 | 12 | counting floor; 6x2 and 4x3 (real game) |
| 3 | 18 | 16 is EXCLUDED STATICALLY (8x2, 4x4), 17 is prime; 9x2 and 6x3 run in the real game |
| 4 | 24 | 20 (10x2, 5x4), 21 (7x3) EXCLUDED STATICALLY; 22 (11x2) by static filter + simulation; 23 is prime; 6x4 in the real game |
| 5 | at least 28 | 24 (12x2, 8x3, 6x4), 25 (5x5), 26 (13x2), 27 (9x3) EXCLUDED STATICALLY |
| 6 | at least 32 | 28 (14x2, 7x4) and 30 (15x2, 6x5) EXCLUDED STATICALLY, 29 and 31 are prime; best known 35 (7x5, real game) |

- "Excluded statically": a program went through every tiling, port choice, block type and setting, and in each case
  some smelter can't get coal or sand or can't get rid of its silicon. No timing, no placement or neighbour order,
  no unloader counters are involved, so P8, P11 and P12 play no part. 7x3, 5x5 and 9x3 can't hold the smelters at all.
- 11x2 for k = 4: 136 static candidates, all with smelters at x = 0, 3, 6, 9, all fail with both inlets flooded (P11), each in
  720 random placement orders with warm-ups up to 40000 ticks. Placement orders are SAMPLED, so this one is computed, not proved.
- What each result assumes: explore/sat/README.md, "New blocks", 1 to 6. Main ones: one item type per inlet block, the
  sand inlet is a phase conveyor from k = 4, distributors only excluded by an argument on paper.
- Checks: the filter accepts all six real-game prints in tests/fixtures/banks/tricks, and the search finds
  k = 2 at 12 again. Not kernel-checked: this is a Rust program, and the block rules were read from the source.
- Reproduce: `cd explore/sat/small && cargo build --release && target/release/small 4 2 11` (LIST=1 prints the candidates,
  SHUFFLES=720 samples placement orders, ALL=1 takes every one).

# Old block list (P1-P8), finished: explore/sat/OLD-BLOCKS.md
- Exact supply: 8 14 22 28 36 42 48 56 64 70. Ample supply: 8 14 21 27 35 42 48 54 63 69 (k = 1..10).
- Lower bounds: DRAT proofs of a static encoding, checked. Exceptions: exact k=5 rests on sampling for one print, and
  ample k=10 is best found (68 open). Witnesses in explore/sat/prints: simulated, not run in the game.

# Setup
- Bend 2.0.41 and Lean 4.34.0, both sha256 as given. `$BEND model/Runs.bend --verdict` -> ALL PROOFS CHECK. No Bend code written.
- Game source v160.9 was fetched with git before the note asking for curl arrived; kept outside the repo.
