#!/bin/bash
# chk.sh NAME [FLAG]: writes the model/Plast*.bend files from their sources here, then checks model/NAME.bend
# (--verdict unless FLAG says otherwise). NAME gen: only writes them. BEND: folder of the bend program. T: seconds.
here=$(cd "$(dirname "$0")" && pwd); cd "$here/../../.."; export PATH=${LEAN:-/opt/t/lean-4.34.0-linux/bin}:${BEND:-/opt/t/bend/bin}:$PATH
tmp=$(mktemp); trap 'rm -f $tmp' EXIT
if [ -z "$NOGEN" ]; then  # NOGEN=1: only check, for several at a time
write() { cmp -s $tmp model/$1.bend || cp $tmp model/$1.bend; }
python3 $here/clock.py > $tmp && write PlastClock
[ -f $here/turns.py ] && python3 $here/turns.py > $here/turns.src
for p in $here/*.src; do b=$(basename $p .src); [ $b = clock ] && continue; python3 $here/pre.py $p > $tmp && write Plast${b^}; done
fi
[ "$1" = gen ] && exit
s=$(date +%s); timeout ${T:-900} bend model/$1.bend ${2:---verdict} 2>&1 | cut -c1-${W:-900} | tail -${N:-32}; echo "$1: $(( $(date +%s)-s ))s"
