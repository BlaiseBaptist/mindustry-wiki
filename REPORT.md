INTERIM (branch claude/bend-sat2, work in explore/sat/ only; continues claude/bend-sat)

# Exact minimum areas, new block list (P1-P12, corrected ports)
| k | minimum area | status |
| --- | --- | --- |
| 1 | 8 | counting floor 4k + 4; 4x2 |
| 2 | 12 | counting floor; 6x2 and 4x3 (real game) |
| 3 | 18 | 16 is EXCLUDED STATICALLY (8x2, 4x4), 17 is prime; 9x2 and 6x3 run in the real game |
| 4 | 24 | 20 (10x2, 5x4), 21 (7x3) EXCLUDED STATICALLY; 22 (11x2) by static filter + simulation, all orders on claude/bend-blocks; 23 is prime; 6x4 in the real game |
| 5 | 28 | 24 (12x2, 8x3, 6x4), 25 (5x5), 26 (13x2), 27 (9x3) EXCLUDED STATICALLY; NEW print 4x7, cost 492, SIMULATED ONLY |
| 6 | at least 34 | 28 (14x2, 7x4), 30 (15x2, 6x5), 16x2 = 32 EXCLUDED STATICALLY; 8x4 = 32 by filter + simulation (582947 static candidates, all fail in 3 placement orders); 11x3 = 33 holds five smelters; 17x2 = 34 running; best 35 |
| 7 | 40 | 32 (16x2, 8x4), 34 (17x2), 18x2 = 36 EXCLUDED STATICALLY; 9x4, 6x6 = 36 and 19x2 = 38 by filter + simulation (every static candidate fails in 3 placement orders); 11x3, 7x5, 12x3, 13x3 can't hold seven; 8x5 works (coordinator's print) |
| 8 | at least 42 | 36 (18x2, 9x4, 6x6), 38 (19x2), 40 (20x2, 10x4, 8x5) and 21x2 = 42 EXCLUDED STATICALLY, 13x3 = 39 can't hold eight; 7x6 = 42 running; best 45 (9x5) |

- FIXED BUG in explore/sat/small, also in the copy on t3/bend-laws-snapshot: the filter forgot that an open tile may become a plastanium conveyor
  that an unloader empties, so it could lose prints. All exclusions above were rerun with the fix and none changed.
- The k = 5 print is explore/sat/prints/new-k5-4x7.json (cost 492). `sim2 drift` of claude/bend-blocks, 10^10 ticks, all 73728 neighbour
  orders, 5 supplies x direct/belt: no order open, none with pauses that come back (results/new/k5-4x7.txt). Not run in the real game.
- The k = 6 print 7x5 has a useless unlinked bridge at (15,10): same speed without it in sim2, cost 505 instead of 517.
- "Excluded statically": a program went through every tiling, port choice, block type and setting, and in each case
  some smelter can't get coal or sand or can't get rid of its silicon. No timing, no placement or neighbour order,
  no unloader counters are involved, so P8, P11 and P12 play no part. 7x3, 5x5 and 9x3 can't hold the smelters at all.
- 11x2 for k = 4: 136 static candidates, all with smelters at x = 0, 3, 6, 9 (16 under the sharper leak rule), all fail with both inlets
  flooded (P11), each in 720 random placement orders with warm-ups up to 40000 ticks. claude/bend-blocks tried every neighbour order.
- "Filter + simulation" for k = 6 and 7: a candidate counts as failing after 10000 ticks of warm-up with both inlets flooded, in 3 placement orders.
- What each result assumes: explore/sat/README.md, "New blocks", 1 to 6. Main ones: one item type per inlet block, the
  sand inlet is a phase conveyor from k = 4, mass drivers don't fit. Distributors are now in the search.
- Checks: the filter accepts all six real-game prints in tests/fixtures/banks/tricks (k = 6 without that bridge), and the search finds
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
