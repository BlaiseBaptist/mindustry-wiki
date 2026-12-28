#!/bin/bash
# boxes.sh SECONDS THREADS SEED "K W H" ...: hunt each box, keep what is found.
cd "$(dirname "$0")"; s=$1 t=$2 seed=$3; shift 3
for b in "$@"; do set -- $b; out=$(./target/release/hunt $1 $2 $3 $s $t $seed); echo "$out"
  grep -q FOUND <<<"$out" && grep -v '^# none\|^# impossible' <<<"$out" > found/k$(printf %02d $1)-$2x$3.txt; done
