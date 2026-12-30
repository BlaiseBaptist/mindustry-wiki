cd /root/tools/wt-finder/explore/finder
export THREADS=2 SHOW=0 SECONDS=900
for a in "6 25 32"; do target/release/finder sweep pyratite $a > /root/tools/out/floor_$(echo $a | tr ' ' _).txt 2>&1; done
