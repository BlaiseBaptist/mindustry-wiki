INTERIM. Session shared: size limits when one block may be several ports.

- Computed, not proved (explore/shared/shared_search.py): with shared ports allowed there is no footprint for
  k = 3 under 18 tiles, for k = 5 under 28, and for k = 4 in 20, 21 or 23 tiles. 11x2 (22 tiles, k = 4) leaves four
  footprints that need a closer look. The search accepts all 15 filed prints it was tried on (accepts.py).
- k = 1 and 2: 7 and 11 are prime and no smelter fits a box one tile wide, so floor_shared gives 8 and 12.
- Nothing in Bend yet.
