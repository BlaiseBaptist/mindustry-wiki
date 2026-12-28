#!/bin/bash
# rests.sh ROUNDS K..: relays the starts rK-1, rK-2 one after the other; found ones go to modules/.
cd "$(dirname "$0")"; n=$1; shift
for k in "$@"; do w=$((k+k%2)); f=modules/k$(printf %02d $k)-${w}x6.txt; [ -s $f ] && continue
  for i in 1 2; do ./relay.sh r$k-$i $k $w 6 $n 40; [ -s relay/r$k-$i.found ] && { cp relay/r$k-$i.found $f; break; }; done; done
