#!/bin/bash
# independent.sh SIM2 PRINT...: each print through the adversary of explore/sim2 of claude/bend2-sims, both timings, for the print's own rate
sim=$1; shift
for f in "$@"; do
  want=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['want'])" "$f")
  for t in nominal float; do
    echo "$(basename "$f") $t: $(timeout 600 "$sim" adversary --timing $t --count 16 --stages 1 --ask "$want" "$f" 2>&1 | tail -1 | sed 's/.*json: //' | cut -c1-160)"
  done
done
