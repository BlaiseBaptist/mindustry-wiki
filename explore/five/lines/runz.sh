#!/bin/sh
# runz.sh NAME SECONDS: roomcegis again after a crash (it keeps its rows)
export SANDFREE=1 WEAK=pg MARGIN=0
t=$(date +%s); while [ $(( $(date +%s) - t )) -lt $2 ]; do python3 -u roomcegis.py $1.json $2 > $1.log.now 2>&1; cat $1.log.now >> $1.log; grep -q "NOTHING BREAKS\|no LP\|^    .*:" $1.log.now && ! grep -q Fatal $1.log.now && break; done
echo DONE >> $1.log
