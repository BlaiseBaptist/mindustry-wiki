INTERIM - search-strip: a family for every k in one strip (branch claude/bend-search-strip, folder explore/search-strip)

Design: end piece for k mod 20 smelters + n modules of 20. A module has all inlets it is entitled to (one coal, two sand, all
full at 30/s), so its supply has exactly one value and nothing but one power link crosses a seam. A module is a half of 10 and
its mirror image, which share the coal inlet in the middle column. First candidate, NOT accepted: 23x5 = 115 tiles
for 20 smelters (5.75 a smelter; candidates/, `strip pair FILE` gives the JSON). In 120 random orders of 900 s at exact supply it makes
29.50 to 30.00 silicon/s, but some smelters keep pausing. Being refined.

Tools: `strip search`, `strip make K` (glues pieces after checking that no seam can pass an item).

## RULE QUESTIONS
1. **Update order.** When a conveyor anywhere on the map falls asleep (60 ticks empty), the game puts the LAST building of the
   update list in its place (world.rs `belt`, `swap_remove`; Conveyor.java). So a belt outside or in one module changes the
   update order inside another. P12 names neighbour orders and counters only. Must a print work for every update order too?
   I take it as wanted and test shuffled orders, but 'drift' covers only the order of the file.
