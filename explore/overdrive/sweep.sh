#!/bin/sh
# sh sweep.sh SPEC MINAREA MAXAREA SECONDS [SEED]: smallest boxes first, stops at the first area that works.
cd "$(dirname "$0")"
for a in $(seq $2 $3); do
  hit=0
  for h in 2 3 4 5 6 7; do
    w=$((a / h)); [ $((w * h)) -eq $a ] && [ $w -ge $h ] || continue
    if r=$(./target/release/overdrive search "$1" ${w}x$h 1 $4 $5); then hit=1; echo "$r"; else echo "$r" | head -1; fi
  done
  [ $hit = 1 ] && break
done
