#!/bin/sh
# The settings of the 10x5 that were still open, over all orders, one after the other.
#   sh explore/check/drift.sh OUTDIR TICKS [belt-1.2 belt-1.05 belt-1.02 direct-1.05 direct-1.02]
out=$1 ticks=$2
shift 2
[ $# -gt 0 ] || set -- belt-1.2 belt-1.05 belt-1.02 direct-1.05 direct-1.02
mkdir -p "$out"
for a; do
  "${SIM:-explore/sim2/target/release/sim2}" drift --via "${a%-*}" --supply "${a#*-}" --ticks "$ticks" --limit 100000 \
    tests/fixtures/banks/tricks/k9-10x5.json > "$out/$a-$ticks.txt" 2>&1
done
