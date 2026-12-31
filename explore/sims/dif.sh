#!/bin/bash
# dif.sh CASES [n]: first n differing cases, game against simulator
. /tmp/claude-0/s/344460857052/scratchpad/env.sh
sh game/run.sh $1 2>&1 | grep -v Picked > $S/r/dif
grep "^DIFFER\|^TOTAL\|xception" $S/r/dif | sed 's/ tick.*//' | sort | uniq -c | tail -3
for c in $(grep "^DIFFER" $S/r/dif | head -${2:-3} | awk '{print $2":"$5}'); do n=${c%:*}; t=${c#*:}; echo "== $n tick $t"
 awk -v n=$n '/^DIFFER/{on=($2==n)} on&&/^  /{print}' $S/r/dif > $S/r/g; $SIM show $1 $n $t | grep "^  " > $S/r/m; diff -Z $S/r/g $S/r/m | head -${3:-14}; done
