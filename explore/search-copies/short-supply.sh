#!/bin/sh
# What the known prints make when the supply is short: `short-supply.sh SIM2 print.json...`
# For k smelters: supply (k-1)/k (one smelter too many) and just above it, in five neighbour orders, 4800 s.
sim=$1; shift
one() {
  k=$(grep -c '"silicon-smelter"' "$2")
  for part in 0 1 50; do
    [ "$k" = 1 ] && [ $part = 0 ] && continue
    s=$(awk "BEGIN{printf \"%.4f\", (($k - 1) + $part / 100) / $k}")
    for n in placed reversed 1 2 3; do
      r=$("$1" run --seconds 4800 --supply "$s" --neighbors $n "$2" | sed -n '1s/.*, \([0-9.]*\) silicon.*(want \([0-9.]*\)).*/\1 \2/p')
      echo "$k $s $n $r" | awk '{printf "k=%d supply %.4f order %s: %.4f silicon/s, %.4f of what the supply allows\n", $1, $2, $3, $4, $4 / ($2 * $5)}'
    done
  done
}
for p in "$@"; do one "$sim" "$p" & done; wait
