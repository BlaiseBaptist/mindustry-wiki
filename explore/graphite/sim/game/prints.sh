#!/bin/sh
# Runs prints in the real game, tick by tick beside the simulator: exact, over, uneven and lumpy supply, items handed
# in or from a belt, and two orders of the tiles and the neighbours.
#   sh game/prints.sh design.json...
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d)
i=0
for feed in "--supply 1 --feed exact" "--supply 1.03 --feed exact" "--supply 1.3 --feed exact" "--feed 1" "--feed 2" "--feed 3" "--feed 4" "--feed 1099511627776" "--feed 1099511627779" "--feed 2199023255552" "--feed 2199023255555" "--feed 4398046511104" "--feed 4398046511107"; do
  for via in direct belt; do
    for order in placed 7 8; do
      i=$((i + 1))
      "$here/../target/release/press" cases --ticks 14400 $feed --via $via --neighbors $order --tiles $order "$@" > "$out/$i.txt" || exit 1
    done
  done
done
sh "$here/run.sh" "$out"/*.txt
