# Search for a print with seven smelters

- `net.cpp`: static search for a net that brings coal and sand to all smelters.
  Build: `g++ -O2 -pthread -o netf net.cpp`. Run: `./netf W H SMELTERS SECONDS SHOW OPTIONS`.
  Options: b belts, l phase links, s sorters, u silicon unloaders as outlets, digit: most unloaders
  for coal or sand, a: also unset ones. Environment: CAPA (most items a second an unset unloader may
  carry), FAR (most smelters fed only through unloaders), FS, FC (the same per unset unloader).
  It checks who can reach whom, not timing, and doesn't check the node's range or large nodes.
  It finds the proved 6x3 and 6x4 prints again, and nothing else on those boxes.
- `queue.sh`, `queue2.sh`: the runs in progress. `results/`: what finished. "N of N tilings done" = complete.
- `draw.py`: drawing to design file for sim2; `bend_print.py`: design file to model/SevenPrint.bend.
- `k7-8x5-three.*`: a 40-tile print with three unset unloaders, found by hand from results/x-8x5-blu3a.txt.
