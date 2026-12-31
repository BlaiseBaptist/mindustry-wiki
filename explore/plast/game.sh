#!/bin/bash
# game.sh PRINT.json...: the prints in the real game (vendor/server-release.jar) beside the simulator, whole state after
# every tick: exact and too much supply and lumps of random size, handed in or from a belt, three building orders.
here=$(cd "$(dirname "$0")" && pwd)
sim=$here/../sim2
out=$(mktemp -d); i=0
for feed in "--supply 1 --feed exact" "--supply 1.03 --feed exact" "--supply 1.3 --feed exact" "--lumpy 1" "--lumpy 2" "--lumpy 3" "--lumpy 4" "--lumpy 5" "--lumpy 6"; do
  for via in direct belt; do for order in placed 7 8; do
    i=$((i + 1))
    $sim/target/release/sim2 cases --ticks ${TICKS:-7200} $feed --via $via --neighbors $order --tiles $order "$@" > "$out/$i.txt" || exit 1
  done; done
done
sh $sim/game/run.sh "$out"/1.txt | tail -1   # compiles once
seq 0 3 | xargs -P 4 -I{} bash -c "sh $sim/game/run.sh \$(ls $out/*.txt | awk 'NR%4=={}') | tail -\${LINES_:-1}"
rm -r "$out"
