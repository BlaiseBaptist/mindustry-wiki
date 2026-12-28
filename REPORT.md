INTERIM - search-plane (boxes higher than two strips, up to 128 x 128), branch claude/bend-search-plane, folder explore/search-plane

## So far
- PIECE B: a closed 10x12 box, 20 smelters, one coal and two sand inlets and two outlets, all on the lower side (6.0 tiles a
  smelter; explore/search-plane/modules/B-10x12.json). Its three inlets need exactly the 30/s they can carry, so its supply
  has one value only. Sampled orders in sim2: pauses stop and no supply is ever refused (10^7 ticks, 3 orders). More to come.
- FAMILY: B side by side, every second one mirrored, and a mirrored upper half: k = 20 n, 10n x 12 or 5n x 24, exactly 6k tiles.
  At each seam a tile faces its own mirror image, so nothing crosses but power. prints/: k = 40, 80, 480 (120x24 = 2880).
- Ports (exact count, `edge`): with an edge tile for each port and 30 silicon/s an outlet, 128x128 serves at most 2540
  smelters; the ports only matter below 6.45 tiles a smelter. With R2 (60 items/s a tile) they never are the limit.
- Lines (sim2, `lines`): phase 30.0/s over any number of hops, bridge 11.06, titanium 11.25, junctions 13.3, plastanium 20.0,
  one phase end hands out up to 60/s. A phase end shares 30/s evenly over 2 starts but as 13.3 + 13.3 + 3.3 over 3.
No drift verdict for anything yet: too slow for a piece with 9 or more unloaders.
