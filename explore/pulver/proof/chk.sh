#!/bin/bash
# Writes model/Pulv*.bend from the sources beside this script and checks the files named:
#   explore/pulver/proof/chk.sh [gen | NAME...]     C=--check-only for a quick pass
cd "$(dirname "$0")/../../.." || exit
export PATH=$PATH:~/tools/bend/bin:~/tools/lean-4.34.0-linux/bin
P=explore/pulver/proof
python3 $P/clock.py > /tmp/pulv.out && { cmp -s /tmp/pulv.out model/PulvClock.bend || cp /tmp/pulv.out model/PulvClock.bend; }
for p in $P/*.src; do
  [ -f "$p" ] || continue
  b=$(basename "$p" .src)
  python3 $P/pre.py "$p" > /tmp/pulv.out && { cmp -s /tmp/pulv.out "model/Pulv${b^}.bend" || cp /tmp/pulv.out "model/Pulv${b^}.bend"; }
done
[ "$1" = gen ] && exit
for n in "$@"; do
  s=$(date +%s); timeout "${T:-900}" bend "model/$n.bend" "${C:---verdict}" 2>&1 | cut -c1-"${W:-1500}" | tail -"${N:-40}"; echo "$n $(($(date +%s) - s))s"
done
