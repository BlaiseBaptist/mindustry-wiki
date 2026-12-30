#!/bin/sh
# Tests every print with the programs of build.sh: sh test.sh DIR PRINT.json...   (DIR: the folder of build.sh)
# JAR=server-release.jar also runs them in the real game.
s=$1/sim2/target/release/sim2; g=$1/sim2/game; shift
for f in "$@"; do
  echo "== $(basename "$f" .json)"
  echo "every neighbour order (at most 5,000 of them, at random), Nominal"
  $s orders --count 5000 --limit 5000 --seconds 300 "$f" | cut -c1-200
  for via in direct belt; do for supply in "1" "1.01" "1.5"; do
    echo "Float, all orders, supply $supply, $via"
    $s drift --ticks 100000000 --limit 300 --supply $supply --via $via "$f" | tail -n +2 | cut -c1-200
  done; done
  echo "one item more than enough: twice the lead, then twice the sand"
  $s drift --ticks 100000000 --limit 300 --lead 2 "$f" | tail -n +2 | cut -c1-200
  $s drift --ticks 100000000 --limit 300 --sand 2 "$f" | tail -n +2 | cut -c1-200
  echo "uneven arrivals, random orders, both timings"
  $s uneven --ticks 200000 --count 300 "$f" | sed 's/^.*: \(ok\|FAILS\)/\1/'
  $s uneven --ticks 200000 --count 300 --timing nominal "$f" | sed 's/^.*: \(ok\|FAILS\)/\1/'
  if [ "$JAR" ]; then
    echo "the real game, block by block on every tick: even feeds, then uneven ones"
    c=$(mktemp)
    { $s cases --ticks 20000 "$f"; $s cases --ticks 20000 --supply 1.5 --neighbors 7 "$f"
      for n in 1 2 3 4 5 6; do $s cases --ticks 20000 --feed $n --neighbors $n "$f"; done; } > "$c"
    sh "$g/run.sh" "$c" 2>&1 | grep TOTAL
    rm "$c"
  fi
done
