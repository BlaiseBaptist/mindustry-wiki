PAUSED - search-strip: a family for every k in one strip (branch claude/bend-search-strip, folder explore/search-strip)

**No print is accepted, and the family isn't finished.** There is one promising module of 20 smelters in 23x5 = 115 tiles (5.75 a smelter)
that runs close to full speed in most orders. `explore/search-strip/WHY.md` has the argument for every k as numbered statements with their status.

## The module and the strip
- Half: 12x5, 10 smelters. Module: the half and its mirror image with the last column (one coal inlet) in common. One coal and two sand inlets,
  all full phase conveyors on the north side; silicon leaves north and south, so two such strips can't stand back to back.
- Nothing but power crosses a seam between modules: smelter on smelter and node on node, which touch. No laser needed.
- Strip of n modules: k = 20n, n <= 5, 23n x 5, area 115n = 5.75k, cost 2106n. `cargo run --release -- make K` prints the JSON (K = 20, 40, .. 100).
- Other remainders of k: a design only (WHY.md, last section). `make` fails for them, no end piece was searched.

| File in explore/search-strip/prints | Area | Cost | Status |
|---|---|---|---|
| k20-23x5-a.json | 115 | 2200 | sampled, 100 orders: 29.6 silicon/s at least (want 30) |
| k20-23x5-b.json | 115 | 1998 | sampled, 100 orders: 29.50 at least |
| k20-23x5-c.json | 115 | 2107 | sampled, 40 orders: 29.88 at least |
| strip-k20 to strip-k100 | 115n | 2106n | version a with nodes at the edges; 20, 40 and 100 only started for 2 s, rate not tested |

All these runs: Float timing, supply exactly full (coal 30/s, sand 2 x 30/s), fed directly, 900 or 2400 s; numbers in results/module-tests.txt.
NOT done for any of them: drift, all orders, supply by belt, a partial last inlet (coal 28.5 to 30, sand 27 to 30), the real game.
So no rate w below 30 is shown to be served either: its supply range begins lower than what was run.

## What kind of claim
- **Proved:** nothing. No Bend code here.
- **Computer-checked:** by `glue`, that no tile pair on a seam can pass an item, by a hand-written table after model/BLOCKS.md; and for the printed
  files size, cost, links a node (at most 4) and that the k = 20, 40 and 100 files load in sim2.
- **Sampled only:** the rates above. In most orders the loss dies away (under 20 of 720,000 smelter ticks in the last 600 s of 2400 s). In the
  worst orders it doesn't: 0.27 smelter for ever as far as seen. Such a loss counts n times in a strip (WHY.md S11).
- **Argued only:** the induction (WHY.md S3 to S5, S10).
- **Failed / not found:** halves of 10x6, 11x6, 11x5, 8x7, 7x9 and 15x4: annealing found none that runs. That excludes nothing, as it was sampling.
  14x4 and 7x8 were never tried. No limit (lower bound) was computed here.

## Unfinished
- **Was running when paused:** annealing the 12x5 half, judged in mirrored pairs by the share of orders that lose more than 1 tick in 2000. Best
  so far candidates/refined-73.txt: 11 % of 120 orders bad (72: 17 %, 74: 26 %). These three have no longer test than that.
- **Next step:** go on from it, from explore/search-strip after `cargo build --release`:
  `PAIR=1 ./target/release/strip search half 12 5 10 ns 1500 81 1 candidates/refined-73.txt`, then `strip pair FILE > p.json`, `strip long 40 2400 p.json`,
  the partial inlets, by belt, and `sim2 drift`. After that search the caps E_1 to E_9 of WHY.md (needs a new mode in src/main.rs).
- Not begun: other modules with fewer tiles a smelter, ports on one long side only, two strips back to back.

## RULE QUESTIONS
1. **Update order.** When a conveyor anywhere on the map falls asleep (60 ticks empty), the game puts the LAST building of the update list in its
   place (world.rs `belt`, `swap_remove`). So a belt outside, or in one module, changes the update order inside another. P12 names neighbour
   orders and counters only. Must a print work for every update order too? I took it as wanted and sampled 8 placement orders;
   'drift' covers only the order of the file. No numbers under both readings yet.
2. **Several modules at a rate below full.** I read P10 so that one coal and one sand inlet get the rest, anywhere in the strip, and all others are full.
