#!/bin/bash
# Writes model/Pulv*.bend from the sources beside this script and checks the files named:
#   explore/pulver/proof/chk.sh [gen | NAME...]     C=--check-only for a quick pass
cd "$(dirname "$0")/../../.." || exit
export PATH=$PATH:~/tools/bend/bin:~/tools/lean-4.34.0-linux/bin
P=explore/pulver/proof
python3 $P/clock.py > /tmp/pulv.out && { cmp -s /tmp/pulv.out model/PulvClock.bend || cp /tmp/pulv.out model/PulvClock.bend; }
python3 $P/turns.py > $P/turns.src
for p in $P/*.src; do
  [ -f "$p" ] || continue
  b=$(basename "$p" .src)
  python3 $P/pre.py "$p" > /tmp/pulv.out && { cmp -s /tmp/pulv.out "model/Pulv${b^}.bend" || cp /tmp/pulv.out "model/Pulv${b^}.bend"; }
done
[ "$1" = gen ] && exit
one() {
  s=$(date +%s); r=$(timeout "${T:-900}" bend "model/$1.bend" "${C:---verdict}" 2>&1 | grep -vP '^- (?!expected|observed|message)[a-z0-9_]* *: ' | cut -c1-"${W:-1500}" | tail -"${N:-40}"); echo "$r"; echo "$1 $(($(date +%s) - s))s"
}
export -f one
printf '%s\n' "$@" | xargs -P "${J:-3}" -I{} bash -c 'one {}'
