# The limit is for what a print makes, not for how many smelters it has

Let a print make 1.5 k silicon/s for ever, with n >= k smelters of which some may idle, run slower or only pass items on.
Smelter i makes 1.5 r_i with 0 <= r_i <= 1 and the r_i add up to k. The program has the rows of make.py with
this k, and the area is 4n + the other tiles >= 4k + the other tiles. Every row holds:

- **coal, sand.** Smelter i burns 1.5 r_i and 3 r_i. Contacts and unloaders bring it in, so summed over i the needs are
  1.5 k and 3 k. One contact brings a smelter at most what it burns at full speed (`coal-*`, `sand-*`). Only contacts of smelters
  that make something are counted. What an idle smelter passes on goes by an unloader, which is counted where it enters a working one.
- **silicon.** The unknowns g count a smelter's silicon contact by its share r_i, so they add up to k and need not be whole. They only
  stand on the small side of the rows for sides, and with 3/2 g in the unloader rates, where r_i is the right weight.
- **nodes.** At least k smelters have r_i > 0 and need power.
- **inlets.** P10 and R4 count them by k. **heads, clusters, sides, other rates** don't mention k, and a smelter gives coal and
  sand to nothing but an unloader, idle or not.

Whole numbers (`--table`): with n = k all r_i are 1, and the g are whole. With n > k they need not be, so that case is computed apart
(`--table 40 --spare`: g free, 4 tiles more). It gives more tiles than n = k for every k up to 40, so the table stands.

Plain counting (4k + ceil(k/10) + ceil((k+1)/14)) and the rounding to a box with room for k smelters use only n >= k.
