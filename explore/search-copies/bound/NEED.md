# The limits are for a rate, not for a number of smelters

A print serves w = 1.5 u silicon/s for ever, with n >= k = ceil(u) smelters, of which some may idle, run slower or only pass
items on. Smelter i makes 1.5 r_i with 0 <= r_i <= 1, and the r_i add up to u, any real number.

**slope** (model/Slope.bend of claude/bend-slope, checked by the kernel): 4 s + ceil(4 s/9) + ceil((s + 1)/14) tiles for s smelters that
have power, can be reached by raw items and can get rid of silicon. No rate occurs in it. At least k smelters make something,
so s >= k (that step is not in Bend yet; bend-slope tested it on 180 designs). An idle smelter that isn't one of the s takes 4
tiles more.

**lp** (make.py, shared.cert). Take the rows with u for k, and let smelters cost 4 each. Every row holds for real u:

- **coal, sand.** Smelter i burns 1.5 r_i and 3 r_i, in all 1.5 u and 3 u. One contact brings a smelter at most what it burns at full
  speed (`coal-*`, `sand-*`). Only contacts of smelters that make something are counted; what an idle one passes on goes by an unloader,
  which is counted where it enters a working one.
- **silicon.** The unknowns g count a smelter's silicon contact by its share r_i. They stand only on the small side of the rows for sides, and with
  3/2 g in the unloader rates, where r_i is the right weight.
- **nodes.** At least u smelters work and need power.
- **inlets.** ceil(w/30) = ceil(u/20) coal and ceil(u/10) sand, all but one of each full. More supply than that never adds a need.
- **heads, clusters, sides, other rates** don't mention k.

So the tiles besides smelters are at least (p - 4) u - q, and the area is at least 4 k + (p - 4) u - q. In the step
1.5 (k - 1) < w <= 1.5 k the program takes u = k - 1, so its limit holds for the whole step.

Changed against claude/bend-window2: one block may be two inlets (R2), and row `in-DB` is weaker (bend-slope found it false:
an unset unloader can hand ore and silicon through one side). 4.6722 became 4.6074.

**Extra smelters and the exhaustive searches.** bend-sat2 looks at exactly k smelters. With k that work and one more that doesn't, `slope` asks for
10 14 19 23 28 32 37 41 tiles (k = 1..8), never fewer than the 8 12 18 22 28 32 36 41 taken from there, so extra smelters break none of them.
