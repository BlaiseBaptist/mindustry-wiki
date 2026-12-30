#!/bin/bash
# tables.sh RECIPE K FROM TO...: one table after the other, in results/RECIPE-kK.tsv, prints in results/prints/
cd "$(dirname "$0")" && mkdir -p results
while [ $# -ge 4 ]; do
  (target/release/finder head; OUT=results/prints target/release/finder table $1 $2 $3 $4) > results/$1-k$2.tsv 2> results/$1-k$2.log
  [ -s results/$1-k$2.log ] || rm results/$1-k$2.log
  shift 4
done
