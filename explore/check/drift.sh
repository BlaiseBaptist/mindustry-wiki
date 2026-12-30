#!/bin/sh
# sh explore/check/drift.sh OUTDIR TICKS [LIMIT]: the five settings of the 10x5 that were still open, over all orders, one after the other.
F=tests/fixtures/banks/tricks/k9-10x5.json
mkdir -p "$1"
for a in "belt 1.2" "belt 1.05" "belt 1.02" "direct 1.05" "direct 1.02"; do
  set -- "$1" "$2" "${3:-100000}" $a
  "${SIM:-explore/sim2/target/release/sim2}" drift --via $4 --supply $5 --ticks "$2" --limit "$3" $F > "$1/$4-$5-$2.txt" 2>&1
  set -- "$1" "$2" "$3"
done
