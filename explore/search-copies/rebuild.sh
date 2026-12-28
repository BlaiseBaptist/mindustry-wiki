#!/bin/sh
# Reads all branches claude/bend-* again and rebuilds table.txt and results/. Prints that evidence.txt doesn't
# know are listed at the end of the first step, not used.
set -e
cd "$(dirname "$0")"
cargo build --release
bin=${CARGO_TARGET_DIR:-target}/release/copies
"$bin" collect --fetch > results/collect.txt
cat results/collect.txt
"$bin" win > results/winners.txt &
"$bin" single > results/single.txt &
"$bin" mixed --upto 100 > results/mixed.txt &
"$bin" win --exact --upto 40 > results/exact-multiples.txt &
wait
{
  "$bin" limit
  for a in "--set 9=50" "--set 9=52" "--set 9=54" "--strip 11=540" "--strip 11=550" "--strip 11=600" "--strip 11=650" "--strip 11=600 --floor 5=500"; do
    echo; echo "copies win $a"
    # shellcheck disable=SC2086
    "$bin" win $a | grep "K = "
  done
} > results/suppose.txt
cargo test --release
tail -n 4 results/winners.txt
