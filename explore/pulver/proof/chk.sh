#!/bin/bash
# Writes model/Pulv*.bend from the sources beside this script and checks the files named:
#   explore/pulver/proof/chk.sh [gen | NAME...]     C=--check-only for a quick pass
cd "$(dirname "$0")/../../.." || exit
export PATH=$PATH:~/tools/bend/bin:~/tools/lean-4.34.0-linux/bin
P=explore/pulver/proof
O=$(mktemp)
python3 $P/clock.py > "$O" && { cmp -s "$O" model/PulvClock.bend || cp "$O" model/PulvClock.bend; }
python3 $P/turns.py > $P/turns.src
python3 $P/lift.py > $P/triLift.src
python3 $P/triturns.py > $P/triTurns.src
python3 $P/tribooks.py > $P/triBooks.src
for i in 0 1 2; do python3 $P/trimills.py $i > $P/triMove$i.src; done
python3 $P/tribelts.py > $P/triSand.src
python3 $P/triloop.py
python3 $P/trifeed.py > $P/triFeed.src
python3 $P/tritick.py
python3 $P/triall.py
python3 $P/crew.py > $P/crew.src
python3 $P/feed2.py > $P/feed2.src
python3 $P/goal2.py sold > $P/sold2.src
python3 $P/goal2.py toil > $P/toil2.src
for p in $P/*.src; do
  [ -f "$p" ] || continue
  b=$(basename "$p" .src)
  python3 $P/pre.py "$p" > "$O" && { cmp -s "$O" "model/Pulv${b^}.bend" || cp "$O" "model/Pulv${b^}.bend"; }
done
[ "$1" = gen ] && exit
one() {
  s=$(date +%s); r=$(timeout "${T:-900}" bend "model/$1.bend" "${C:---verdict}" 2>&1 | grep -vP '^- (?!expected|observed|message)[a-z0-9_]* *: ' | cut -c1-"${W:-1500}" | tail -"${N:-40}"); echo "$r"; echo "$1 $(($(date +%s) - s))s"
}
export -f one
printf '%s\n' "$@" | xargs -P "${J:-3}" -I{} bash -c 'one {}'
