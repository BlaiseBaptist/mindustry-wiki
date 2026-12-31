# finder

Finds the cheapest print of a box for any recipe with items, or shows that the box has none. The recipe is data
(`recipes.txt`: size, cost, capacity, craft time, power, items; each row names its line in Blocks.java, v160.9).

    cargo build --release
    target/release/finder table RECIPE K FROM TO    every box of FROM to TO tiles, smallest first, for K machines' worth
    LOAD=30 UPTO=1 target/release/finder box RECIPE K W H    one box; LOAD in twentieths of a machine
    ./tables.sh RECIPE K FROM TO ...                the same as `table`, into results/
    VERIFY=10 CHEAP=0 target/release/finder box RECIPE K W H    self-check, see below
    cargo test --release                            the simulator against explore/sim2

Settings are environment variables: LIMIT (seconds for one search), THREADS (4), HARD (12 rough supplies at the start),
QUICK (6) and BEAMS (200) for the adversary, SHOW, OUT (folder for prints), BELOW (only cheaper prints), ORDER.

## How it searches

1. **Placements.** All places for the machines and distributors, once up to turning and mirroring; then all places for the inlets
   (one an item) on blocks that carry the rate.
2. **Reach.** Every other tile starts as "any type". A placement goes on only while, for enough machines, all items can still reach them
   and the product can still get out, and there is room for a power node if anything needs power.
3. **Flood.** The print runs with one item a tick on every inlet, a supply that the law allows. Open tiles are divided only when the
   run asks something that their types answer differently, and the run starts again. A run that delivers a wrong item, or that comes
   back to an earlier state having made too little, rules out everything the open tiles could still be.
4. **Hostile supplies.** What is left has to pass more runs, dividing tiles in the same way: all inlets as late as allowed, one early
   and the rest late and the reverse, rough patterns, other orders of placing and of neighbours, the unloaders' counters, and both timings
   (exact, and the game's rounding).
5. **Adversary.** The cheapest print so far runs with simple supplies in hundreds of orders of placing and of neighbours, and is attacked by a beam search.
   For `hardy` rows also by lumps with long pauses, on each inlet by itself and on all, in the order of placing, reversed and at random. A supply that breaks it becomes one more run that all prints
   of the box have to pass, and the search goes on. The winner of the box is attacked for longer.

## What the tables say

`needs`: K machines. `load`: `any` is every request that needs K machines (above K-1), `to L` a print for every request up to L machines'
worth, `at L` for that request alone, `hardy L` as `to L`, and lumps don't stop it for good: until tick 12,000 items
run ahead of the rate by up to 40 and then nothing comes until the rate has caught up. The law doesn't ask that. `rate`: product a second at that load. `result`: `none` means the box was searched
completely and has no such print; `complete` that it was searched completely and `cheapest` is the lowest cost; `cut at x` that time ran out.
`slow`, `leak`: parts ruled out by an exact run. `behind`: ruled out by a long run that didn't repeat. `far`: no small node, no two small ones and no large one that would fit
reaches everything that needs power. `open`: parts below the cheapest cost that nothing
decided; with a number there `cheapest` is only the cheapest known.
`seconds`: with 4 threads on 4 cores.

**All of this is computed, not proved.** What a row leaves out:
- A tile or outlet that nothing ever uses in a run counts as not there. (An unused conveyor still falls asleep after 60 ticks, which changes the
  order in which the game updates the others. So a print that only works because of such a tile isn't found.)
- Containers, vaults, mass drivers and liquids aren't tried.
- Power: one small node, two joined small ones, or a large one (2x2, cost 18), whichever is cheapest. A large node carries no items, so
  `none` holds with large nodes too. Three or more small nodes aren't tried; where they might help the part counts as `open`.
- One inlet an item. At most `m` machines where they fit; more than K machines are tried too.
- `cheapest` prints passed every attack. That is a test, not a proof that no supply breaks them.
- Rows `at` and `to` are for the loads named; other loads may have another winner.

## Checks

- 3000 random silicon prints, both timings, against explore/sim2: the same items delivered, crafts and items taken every 50 ticks (`tests/sim2.rs`).
- `VERIFY=n`: for every part that a run rules out or passes, n finished prints that it stands for are run and must end the same way;
  for every part that reach rules out, n finished prints are run and must fail. (Belts don't fall asleep in this mode.)
- Silicon: no print below 8 tiles for one and below 12 for two smelters; 4x2 costs 66 and 6x2 costs 127 for all loads; the 4x3 of cost 126 is found
  at 1.8 a second, and at 3 a second its false twin (`cost126_refuted`) is broken. See results/.
