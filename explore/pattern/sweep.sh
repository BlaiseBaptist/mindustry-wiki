#!/bin/bash
# sweep.sh KMIN KMAX SECONDS THREADS SEED: boxes by growing area until a print is found.
cd "$(dirname "$0")"
for k in $(seq $1 $2); do
  max=$(ls found | sed -n "s/^k0*$k-\([0-9]*\)x\([0-9]*\).txt/\1 \2/p" | awk '{print $1*$2}' | sort -n | head -1)
  a=$((4*k+4)); hit=
  while [ -z "$hit" ] && [ $a -lt ${max:-999} ]; do
    for h in 2 4 5 6 7 8 9 10; do
      w=$((a/h)); [ $((w*h)) = $a ] && [ $w -ge $h ] && [ $(((w/2)*(h/2))) -ge $k ] || continue
      out=$(./target/release/hunt $k $w $h $3 $4 $5); echo "$out"
      if grep -q FOUND <<<"$out"; then grep -v '^# none\|^# impossible' <<<"$out" > found/k$(printf %02d $k)-${w}x$h.txt; hit=1; break; fi
    done; a=$((a+1))
  done
done
