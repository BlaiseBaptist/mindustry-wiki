#!/bin/sh
# Uneven supply on the 4x3 of cost 126 by `sim2 adversary` (explore/sim2 of t3/finish-bend-proof ae4d038).
#   SIM=path/to/sim2 sh explore/gate/adversary/run.sh > explore/gate/adversary/results.txt
cd "$(dirname "$0")" || exit 1
for ask in 1.5 1.57 1.579 1.62 1.7 1.8 1.9 2; do for tiles in placed reversed 1 2 3; do for timing in nominal float; do
  printf 'tiles %s: ' $tiles
  "${SIM:-sim2}" adversary --timing $timing --ask $ask --count ${BEAMS:-100} --stages 4 --tiles $tiles gate.json
done; done; done
