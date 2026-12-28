INTERIM - search-plane (boxes higher than two strips, up to 128 x 128), branch claude/bend-search-plane, folder explore/search-plane

No print accepted yet. So far:
- Pattern: 2x2 smelters and single tiles in the pinwheel lattice (1 tile and 1 smelter per 5 tiles). In a quick simulator of
  my own, 20 smelters with 2 sand ends, 1 coal end, 5 silicon starts, 3 nodes and 9 unloaders run at full speed: 5.0 tiles a
  smelter before ports and relays (`lattice`). An idea, not a print. Now cut to boxes 21 to 23 high with real ports (`hunt`).
- Ports (exact count, `edge`): with an edge tile for each port and 30 silicon/s an outlet, 128x128 serves at most 2540
  smelters; the ports only matter below 6.45 tiles a smelter. With R2 (60 items/s a tile) they never are the limit.
- Lines (sim2, `lines`): phase 30.0/s over any number of hops, bridge 11.06, titanium 11.25, junctions 13.3, plastanium 20.0,
  one phase end hands out up to 60/s. A phase end shares 30/s evenly over 2 starts but as 13.3 + 13.3 + 3.3 over 3.
