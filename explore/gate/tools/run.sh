#!/bin/bash
# tools/run.sh: builds model/zzg.bend (the future GateRuns.bend) from the generators and checks it quickly.
cd "$(dirname "$0")/../gen" || exit 1
python3 ghead.py || exit 1
f=ghead.bend; for p in ${@:-c d f g k p m v x w y t}; do python3 $p.py || exit 1; f="$f $p.bend"; done
cat $f > ../../../model/zzg.bend; cd ../../..; bend model/zzg.bend --check-only 2>&1 | cut -c1-1500 | tail -45
