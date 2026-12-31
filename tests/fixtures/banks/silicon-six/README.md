# Prints for six silicon smelters

- `k6-8x4-cost492.json`: 32 tiles, cost 492 (the table's `tricks/k6-8x4-eight.json`: 32 tiles, cost 497). Tested, not proved. In the real game (v160.9,
  explore/sizes/game/RunSix.java) with the tiles as placed, reversed and in 3 random orders: 7.95 a second and exactly 8.0 with just the supply for it, and 8.0
  with twice that. In explore/sim2: no failure under uneven supply at 7.99 a second (60 beams, both timings, the same 5 orders) and with lumps and long pauses;
  at exactly 8.0 with steady supply it never falls behind for good in runs of a billion ticks (explore/sizes/exact8). It has no spare time at 8.0. In the first
  minutes it can be slightly slower. explore/game-runs/RunPrint.java shows less than 7.95 with just the supply for it, because it drops what an inlet can't take at once.
  Uneven supply at 7.55, 7.75, 7.95 and 8.0: no failure in the real game (stops of up to 4,000 ticks, 5 orders; 5 hours at 8.0) or in sim2, but for one case at 7.55 that is still open. See REPORT.md.
