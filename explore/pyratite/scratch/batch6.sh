#!/bin/sh
# Longer: three mixers with belts, gates and junctions only.
cd "$(dirname "$0")/.."
while pgrep -f batch5.sh >/dev/null; do sleep 5; done
for s in 21 22; do for a in "6 3 3" "7 3 3" "9 2 3"; do set -- $a
  nice -n 19 target/release/pyratite find $1 $2 $3 --plain --seconds 500 --seed $s > results/plain_$1_$2_$3_s$s.txt 2>&1
done; done
