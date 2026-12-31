# uneven supply, lumps with long pauses, at a rate R, with the tiles built in several orders
D=/tmp/claude-0/s/022086466667/scratchpad; S=$D/sims/explore/sim2; P=$D/small/explore/small/prints; f=$1; ask=$2; n=$3
for t in float nominal; do for o in placed reversed 1 2 3; do
 timeout 900 nice -n 5 $S/target/release/sim2 adversary --timing $t --tiles $o --ask $ask --count $n --stages 6 $P/k6-8x4-$f.json 2>&1 | sed "s#$P/##; s/^/tiles $o: /" | cut -c1-500 >> $D/adv/lumps-$f-$ask.txt
done; done; echo finished >> $D/adv/lumps-$f-$ask.txt
