INTERIM (branch claude/bend-sat2, work in explore/sat/ only; continues claude/bend-sat)

# Exclusions under model/Law.bend (c997560), box by box
My filter did NOT assume the three false things: unloaders empty plastanium conveyors (fixed yesterday), an inlet up to 11/s may be a
bridge end, and an inlet above 11/s may be a phase conveyor with or without a link. It DID assume that coal inlet, sand inlet and
outlet are three different blocks. That is wrong too, so every box from 4k + 2 tiles up is redone. Silicon over an inlet block was
always allowed. The simulation now builds the outside as Blocks.bend does (it had titanium belts behind the outlets).
STATIC = no candidate is left at all, no simulation needed. SIM = every candidate fails with full inlets in 3 placement orders.
| k | stands under the law | open or running | best |
| --- | --- | --- | --- |
| 1 | STATIC 3x2 | | 8 |
| 2 | STATIC 5x2 | | 12 |
| 3 | STATIC 7x2, 8x2, 4x4 | | 18 |
| 4 | STATIC 9x2, 10x2, 5x4; SIM 11x2 (24 candidates, 200 random orders) | | 24 |
| 5 | STATIC 11x2, 12x2, 6x4, 13x2 | | 28: 7x4 |
| 6 | STATIC 13x2, 14x2, 7x4, 15x2, 6x5, 16x2 | 8x4 = 32, 17x2 = 34 | 35 |
| 7 | STATIC 15x2, 16x2, 8x4, 17x2, 18x2 | 9x4, 6x6 = 36, 19x2 = 38 | 40 |
| 8 | STATIC 17x2, 18x2, 9x4, 6x6, 19x2, 20x2, 10x4, 8x5 | 21x2, 7x6 = 42, 22x2, 11x4 = 44 | 45 |

- Boxes not listed can't hold k smelters. Open ones were empty under the old port rule: 8x4 (582947 candidates), 9x4, 6x6, 19x2 in 3 orders, 21x2
  STATIC, 7x6 (11262900 candidates, one order, short warm-up). Only the shared inlets are missing.
- Assumptions: explore/sat/README.md, 1 to 6. The rule that finds sure leaks (`leaks`) assumes that silicon alone never keeps
  a block full for ever. All STATIC rows but 21x2 hold without it (`NOLEAK=1`). The program and its block rules are not kernel-checked.
- The k = 5 print is explore/sat/prints/new-k5-4x7.json (cost 492). `sim2 drift` of claude/bend-blocks, 10^10 ticks, all 73728 neighbour
  orders, 5 supplies x direct/belt: no order open, none with pauses that come back (results/new/k5-4x7.txt). Not run in the real game.
- The k = 6 print 7x5 has a useless unlinked bridge at (15,10): same speed without it in sim2, cost 505 instead of 517.
- FIXED BUG, also in the copy on t3/bend-laws-snapshot: the filter forgot that an open tile may become a plastanium conveyor that an
  unloader empties, so it could lose prints.
- Check: the filter accepts all nine prints in tests/fixtures/banks/tricks (k = 6 without that bridge).
- Reproduce: `cd explore/sat/small && cargo build --release && STATIC=1 target/release/small 7 2 18`; without STATIC it simulates.

# Old block list (P1-P8), finished: explore/sat/OLD-BLOCKS.md
- Exact supply: 8 14 22 28 36 42 48 56 64 70. Ample supply: 8 14 21 27 35 42 48 54 63 69 (k = 1..10).
- Lower bounds: DRAT proofs of a static encoding, checked. Exceptions: exact k=5 rests on sampling for one print, and
  ample k=10 is best found (68 open). Witnesses in explore/sat/prints: simulated, not run in the game.

# Setup
- Bend 2.0.41 and Lean 4.34.0, both sha256 as given. `$BEND model/Runs.bend --verdict` -> ALL PROOFS CHECK. No Bend code written.
- Game source v160.9 was fetched with git before the note asking for curl arrived; kept outside the repo.
