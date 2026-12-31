#!/bin/sh
# Prints of belts, gates and junctions only, for the proofs: three and four mixers.
cd "$(dirname "$0")/.."
for a in "6 3 3" "9 2 3" "7 3 3" "6 4 4" "8 3 4" "5 4 3" "5 5 4"; do set -- $a
  nice -n 19 target/release/pyratite find $1 $2 $3 --plain --seconds ${S:-150} --seed ${SEED:-5} > results/plain_$1_$2_$3.txt 2>&1
done
