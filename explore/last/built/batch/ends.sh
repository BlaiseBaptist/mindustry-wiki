# FRAME GROUP: runs, plans and final laws of 8 designs in frame F and its quarter turn, one real check for all
cd /home/user/mindustry-wiki; export PATH=/opt/tools/bend/bin:/opt/tools/lean-4.34.0-linux/bin:$PATH BEND=/opt/tools/bend/bin/bend
f=$1; g=$(printf %02d $2); r=LastTwo${f}_$g; a=LastEnd${f}_$g; b=LastEnd$((3-f))_$g; ids=$(seq $((8*10#$g)) $((8*10#$g+7))); s=$(date +%s)
grep -q "^$b ALL" /opt/tw/ends.log 2>/dev/null && exit 0
[ -f model/$r.bend ] || python3 explore/last/built/runs.py $f model/$r.bend $ids > /opt/tw/out/$r.gen 2>&1 || { echo "$r GENERATOR FAILED" >> /opt/tw/ends.log; exit 0; }
python3 explore/last/built/plans.py $f $r model/$a.bend $ids && python3 explore/last/built/plans.py $((3-f)) $r model/$b.bend $ids || { echo "$b PLANS FAILED" >> /opt/tw/ends.log; exit 0; }
bend model/$b.bend --verdict > /opt/tw/out/$b.log 2>&1; r=$(head -1 /opt/tw/out/$b.log | cut -c1-80)
echo "$b $r $(( $(date +%s)-s ))s" >> /opt/tw/ends.log
