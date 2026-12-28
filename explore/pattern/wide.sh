#!/bin/bash
# wide.sh K W H PREFIX COUNT: three rounds for every start, then ten for the four best.
cd "$(dirname "$0")"; k=$1 w=$2 h=$3 p=$4 n=$5
seq $n | xargs -P4 -I{} ./relay.sh $p{} $k $w $h 3 40
best=$(grep "relay/$p" relay/log | sed 's/^relay\/\([a-z0-9-]*\).*best score \(.*\)/\2 \1/' | sort -rn | awk '!s[$2]++{print $2}' | head -4)
echo "best: $best" >> relay/log
echo "$best" | xargs -P4 -I{} ./relay.sh {} $k $w $h 12 80
