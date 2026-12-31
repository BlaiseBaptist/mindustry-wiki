#!/bin/bash
cd /home/user/mindustry-wiki; export PATH=/opt/t/lean-4.34.0-linux/bin:/opt/t/bend/bin:$PATH
P=explore/graphite/proof
python3 $P/clock.py > model/PressClock.bend
python3 $P/turns.py > $P/turns.src
python3 $P/share.py > $P/share.src
python3 $P/pair.py > $P/pair.src
python3 $P/oven.py > $P/oven.src
python3 $P/made2.py > $P/made2.src
python3 $P/lone.py > $P/lone.src
python3 $P/dear.py > $P/dear.src
python3 $P/rank.py > $P/rank.src
python3 $P/pick.py > $P/pick.src
python3 $P/tries.py > $P/tries.src
python3 $P/hoist.py > $P/hoist.src
python3 $P/lift.py > $P/lift.src
python3 $P/drain.py > $P/drain.src
python3 $P/offers.py > $P/offers.src
python3 $P/flow.py > $P/flow.src
python3 $P/bake.py > $P/bake.src
python3 $P/front3.py > $P/front3.src
python3 $P/cheap.py > $P/cheap.src
python3 $P/feed2.py > $P/feed2.src
python3 $P/sums3.py bend

python3 $P/size.py > model/PressSize.bend
python3 $P/aim.py > model/PressAim.bend
for p in $P/*.src; do b=$(basename $p .src); [ $b = share_laws ] && continue; python3 $P/pre.py $p > /tmp/pre.out && { cmp -s /tmp/pre.out model/Press${b^}.bend || cp /tmp/pre.out model/Press${b^}.bend; } || { echo "NOT WRITTEN: Press${b^}.bend is older than its source"; bad=1; }; done
[ -n "$bad" ] && exit 1
[ "$1" = gen ] && exit
s=$(date +%s); timeout ${T:-900} bend model/$1.bend ${2:---verdict} 2>&1 | cut -c1-${W:-900} | tail -${N:-32}; echo "$(( $(date +%s)-s ))s"
