D=/tmp/claude-0/s/022086466667/scratchpad
for p in 1 2 3 4 5 6 7 8 9 10 11; do
 PART=1 MIN=5300 nice -n 10 $D/small/explore/small/search/target/release/small 6 17 2 2 $p/12 1500 $D/out17 > $D/s17_$p.txt 2> $D/s17_$p.err
done
