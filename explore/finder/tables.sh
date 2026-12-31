#!/bin/bash
# tables.sh RECIPE K FROM TO...: one table after the other, in results/RECIPE-kK.tsv, prints in results/prints/
# They are written in work/ and moved when complete.
cd "$(dirname "$0")" && mkdir -p results/prints work
while [ $# -ge 4 ]; do
  n=$1-k$2; rm -rf work/$n; mkdir -p work/$n/prints
  (target/release/finder head; OUT=work/$n/prints target/release/finder table $1 $2 $3 $4) > work/$n/$n.tsv 2> work/$n/$n.log
  [ -s work/$n/$n.log ] && cat work/$n/$n.log >&2
  mv work/$n/$n.tsv results/; mv work/$n/prints/*.json results/prints/ 2>/dev/null; rm -rf work/$n
  shift 4
done
