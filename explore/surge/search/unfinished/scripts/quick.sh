#!/bin/bash
# quick.sh NAME...: quick checks one after the other, into quick.log
source ~/tools/env.sh; cd /home/user/mindustry-wiki; S=/tmp/claude-0/s/327491400682/scratchpad
for n; do s=$(date +%s); nice timeout 1200 bend model/$n.bend --check-only > $S/q_$n.txt 2>&1; echo "$n $? $(( $(date +%s)-s ))s" >> $S/quick.log; done; echo END >> $S/quick.log
