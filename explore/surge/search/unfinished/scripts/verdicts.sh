#!/bin/bash
# verdicts.sh LOG LIMIT NAME...: full verdict of model files one after the other
source ~/tools/env.sh; cd /home/user/mindustry-wiki; L=$1; T=$2; shift 2
for n; do h=$(sha256sum model/$n.bend | cut -c1-12); s=$(date +%s); o=$(timeout $T bend model/$n.bend --verdict 2>&1 | tail -2 | tr '\n' ' ' | cut -c1-200); echo "$n $h $(( $(date +%s)-s ))s $o" >> $L; done
echo END >> $L
