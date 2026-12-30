#!/bin/sh
# Uneven supply: `sim2 adversary` on many prints, one line a result.
#   sh explore/check/search.sh OUT < jobs     jobs: print file, silicon a second asked, beams, placement order
# Runs both timings of a job. SIM names the program (default explore/sim2/target/release/sim2).
out=$1
sim=${SIM:-explore/sim2/target/release/sim2}
while read -r print ask beams tiles; do
  [ -n "$print" ] || continue
  for timing in nominal float; do
    printf 'tiles %s: ' "$tiles" >> "$out"
    "$sim" adversary --timing $timing --ask "$ask" --count "$beams" --stages 6 --tiles "$tiles" "$print" >> "$out"
  done
done
