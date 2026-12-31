#!/bin/sh
# Every test of a print, about a minute on 4 processors: sh explore/multi/test.sh design.json...
# One line a test; the last says how many cases of the real game (vendor/server-release.jar) agree tick by tick.
here=$(cd "$(dirname "$0")" && pwd); sim=${SIM:-$here/../sim2/target/release/sim2}
out=$(mktemp -d); i=0
for p in "$@"; do
  want=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("want", ""))' "$p")
  ask=${want:+--ask $want}
  echo "$sim run --seconds 600 $p | head -1"
  echo "echo orders \$($sim orders --limit 200 --count 60 --seconds 300 $p)"
  for t in float nominal; do
    echo "$sim lumps --timing $t --count 20 $p"
    for o in placed reversed 7; do echo "echo $t $o \$($sim adversary $ask --count 6 --stages 2 --timing $t --tiles $o $p)"; done
  done
done > "$out/jobs"
tr '\n' '\0' < "$out/jobs" | xargs -0 -P 4 -I{} sh -c '{}'
for feed in "--supply 1 --feed exact" "--supply 1.03 --feed exact" "--supply 1.3 --feed exact" "--feed 1" "--feed 2" "--feed 1099511627776" "--feed 1099511627779" "--feed 4398046511104"; do
  for via in direct belt; do for order in placed 7 8; do
    i=$((i + 1)); "$sim" cases --ticks 7200 $feed --via $via --neighbors $order --tiles $order "$@" > "$out/$i.txt" || exit 1
  done; done
done
sh "$here/../sim2/game/run.sh" "$out"/*.txt 2>/dev/null | tail -3
rm -r "$out"
