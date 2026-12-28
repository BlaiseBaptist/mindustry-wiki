#!/bin/sh
# Reads all branches claude/bend-* again and rebuilds table.txt and results/. Prints that evidence.txt doesn't
# know are listed at the end of the first step, not used.
set -e
cd "$(dirname "$0")"
cargo build --release
bin=${CARGO_TARGET_DIR:-target}/release/copies
"$bin" collect --fetch > results/collect.txt
cat results/collect.txt
"$bin" collect --accepted --out results/table-accepted.txt > /dev/null
"$bin" win > results/winners.txt &
"$bin" win --table results/table-accepted.txt > results/winners-accepted.txt &
"$bin" win --unconfirmed --upto 120 > results/winners-unconfirmed.txt &
"$bin" single > results/single.txt &
"$bin" mixed > results/mixed.txt &
"$bin" compare > results/unconfirmed.txt &
wait
{
  "$bin" limit
  for a in "" "--print 13.5=48" "--print 13.5=49" "--strip 11=540" "--strip 11=550" "--strip 11=600" "--strip 11=650" "--strip 11=600 --floor 5=500"; do
    echo; echo "copies win --upto 5334 $a"
    # shellcheck disable=SC2086
    "$bin" win --upto 5334 $a | grep "w = "
  done
} > results/suppose.txt
cargo test --release
tail -n 4 results/winners.txt
