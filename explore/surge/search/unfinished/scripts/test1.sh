#!/bin/sh
# usage: test1.sh PRINT OUTDIR
cd /home/user/mindustry-wiki; p=$1; o=$2; mkdir -p $o; s=explore/sim2/target/release/sim2
( $s run $p; $s orders --limit 200 --count 300 $p; $s forever $p; $s lumps --count 60 $p ) > $o/basic.txt 2>&1 &
( for t in float nominal; do for a in placed reversed 7; do echo "== $t tiles $a"; $s adversary --timing $t --tiles $a --count 8 --stages 3 $p; done; done ) > $o/adv.txt 2>&1 &
( for a in "placed placed" "reversed reversed" "3 7" "3 8" "placed reversed" "reversed placed"; do $s cases --ticks 14400 --neighbors ${a% *} --tiles ${a#* } --counters 3 $p; done
$s cases --ticks 14400 --via belt --supply 1.3 --neighbors 9 --tiles 9 $p ) > $o/cases.txt 2>$o/cases.err
JAR=$PWD/vendor/server-release.jar sh explore/sim2/game/run.sh $o/cases.txt > $o/game.txt 2>&1
wait; echo done >> $o/basic.txt
