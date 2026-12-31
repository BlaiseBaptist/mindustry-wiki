#!/bin/bash
# test.sh PRINT.json...: every test in explore/sim2 but the game (game.sh), four at a time. One line a print and test;
# a line with FAILS, "lost for good" or "fails" is a fault. BEAMS, LUMPS, STAGES: how much.
here=$(cd "$(dirname "$0")" && pwd)
sim=$here/../sim2/target/release/sim2
for f in "$@"; do
  for t in float nominal; do
    for o in placed reversed 3 4; do
      echo "$f run --timing $t --tiles $o --neighbors $o --seconds 1200"
      echo "$f adversary --timing $t --tiles $o --count ${BEAMS:-16} --stages ${STAGES:-2}"
    done
    echo "$f orders --timing $t --seconds 200 --ticks 200000 --limit 600 --count 600"
    echo "$f lumps --timing $t --count ${LUMPS:-60}"
  done
done | SIM=$sim xargs -P 4 -d '\n' -n 1 bash -c 'read -r f args <<<"$0"; out=$($SIM $args "$f" 2>&1)
  case $args in
    run*) echo "$out" | grep -q ": ok," && r=ok || r="FAILS: $(echo "$out" | head -1)";;
    orders*) r=$(echo "$out" | tail -1);;
    *) r=$(echo "$out" | head -1 | cut -d: -f2-);;
  esac
  echo "$(basename "$f" .json) ${args%% *} $(echo "$args" | grep -oE "(float|nominal)|--tiles [a-z0-9]+" | tr "\n" " "): $r" | cut -c1-230' | sort
