#!/bin/sh
# Longer annealing for five and six mixers; what it finds goes to explore/pyratite/results.
cd "$(dirname "$0")/.."
for a in "7 4 5" "8 4 6" "7 4 5 --large" "6 5 6" "7 5 6" "8 4 6 --large"; do set -- $a
  target/release/pyratite find $1 $2 $3 $4 --seconds ${S:-400} --seed ${SEED:-11} > results/find_$1_$2_$3$4.txt 2>&1
done
