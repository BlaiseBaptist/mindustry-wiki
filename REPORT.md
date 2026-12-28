FINISHED (branch claude/bend-sat2, work in explore/sat/ only; continues claude/bend-sat)

# Exclusions under model/Law.bend (c997560), box by box
The law asks for the request's rate, not for full speed, and a request needs k smelters as soon as it is above 1.5(k - 1) silicon/s.
STATIC, ANY RATE: the filter alone leaves no candidate for any request above 1.5(k - 1)/s; no simulation. Rerun with the inlet rules of the lowest such rate.
FULL SPEED ONLY: static candidates remain, and each failed when ALL k smelters had to run at full speed. This does NOT exclude the box:
nothing follows for requests above 1.5(k - 1) and below 1.5k. NO RATES WERE MEASURED there, so I have no highest rate to give.
| k | static, any rate | full speed only (candidates) | not searched to the end | best at full speed |
| --- | --- | --- | --- | --- |
| 1 | 3x2 | | | 8 |
| 2 | 5x2 | | | 12 |
| 3 | 7x2, 8x2, 4x4 | | | 18 |
| 4 | 9x2, 10x2, 5x4 | 11x2, but MEASURED: highest rate 0, see below | | 24 |
| 5 | 11x2, 12x2, 6x4, 13x2 | | | 28 |
| 6 | 13x2, 14x2, 7x4, 15x2, 6x5, 16x2 | 8x4 = 32 (582947 + 244550); claude/bend-small has a print there for up to 7.95/s, 8.0/s in sim2 | 17x2 = 34 | 35 |
| 7 | 15x2, 16x2, 8x4, 17x2, 18x2 | 9x4 (9390), 6x6 (9048), 19x2 (55814 + 408) | | 40 |
| 8 | 17x2, 18x2, 9x4, 6x6, 19x2, 20x2, 10x4, 8x5, 21x2 | 7x6 = 42 (11262900; old port rule, one order, short warm-up: weak) | 22x2, 11x4 = 44 | 45 |

- So as least areas for EVERY request that needs k smelters: 8, 12, 18, 24, 28 for k = 1..5 stand. k = 6: at least 32, reached up to 7.95/s.
  k = 7: at least 36; 40 only at full speed. k = 8: at least 42. Earlier versions of this file said more than that for k = 6 and 7; that was wrong.
- 11x2 for k = 4: all candidates (1680 for requests above 4.5/s, 172 at 6/s) with every choice of outlets, full inlets, 60000 ticks, 3 placement
  orders: each lets coal or sand out or ends up making no silicon in at least one order. Highest rate for ever found: 0. Sampled orders.
- "Full speed only" means full inlets, 3 placement orders. In 8x4 and 19x2 the first count is the old port rule with titanium belts behind the outlets, the
  second is what that rule left out. Numbers: explore/sat/results/new/law-boxes.txt and floor-boxes.txt.
- Boxes not listed can't hold k smelters, and none listed as static has room for k + 1 that all touch a moving block.
- The filter did not assume the three false things (unloaders and plastanium, bridge ends as inlets, linked phase conveyors as inlets). It did assume
  that coal inlet, sand inlet and outlet are different blocks; that was wrong and is fixed.
- Assumptions: explore/sat/README.md, 1 to 7. NOT covered: a print with an extra smelter that never works but stores items for an unloader. All
  static rows hold without the rule `leaks`. The program is not kernel-checked; its block rules were read from the source.
- The k = 5 print is explore/sat/prints/new-k5-4x7.json (cost 492). `sim2 drift` of claude/bend-blocks, 10^10 ticks, all 73728 neighbour
  orders, 5 supplies x direct/belt: no order open, none with pauses that come back (results/new/k5-4x7.txt). Not run in the real game.
- The k = 6 print 7x5 has a useless unlinked bridge at (15,10): same speed without it in sim2, cost 505 instead of 517.
- FIXED BUG, also in the copy on t3/bend-laws-snapshot: the filter forgot that an open tile may become a plastanium conveyor that an
  unloader empties, so it could lose prints.
- Check: the filter accepts all nine prints in tests/fixtures/banks/tricks (k = 6 without that bridge).
- Reproduce: `cd explore/sat/small && cargo build --release && RATE=9.01 STATIC=1 target/release/small 7 2 18`; without STATIC it simulates at full speed,
  with MEASURE=1 it measures rates.

# Old block list (P1-P8), finished: explore/sat/OLD-BLOCKS.md
- Exact supply: 8 14 22 28 36 42 48 56 64 70. Ample supply: 8 14 21 27 35 42 48 54 63 69 (k = 1..10).
- Lower bounds: DRAT proofs of a static encoding, checked. Exceptions: exact k=5 rests on sampling for one print, and
  ample k=10 is best found (68 open). Witnesses in explore/sat/prints: simulated, not run in the game.
- These also ask for full speed of every smelter; not looked at again for lower rates.

# Setup
- Bend 2.0.41 and Lean 4.34.0, both sha256 as given. `$BEND model/Runs.bend --verdict` -> ALL PROOFS CHECK. No Bend code written.
- Game source v160.9 was fetched with git before the note asking for curl arrived; kept outside the repo.
