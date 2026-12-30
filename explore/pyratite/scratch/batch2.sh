cd /root/tools/wt-finder/explore/finder
export THREADS=2 SHOW=3 SECONDS=1500
for a in "3 13 17" "4 17 23" "5 21 27"; do target/release/finder sweep pyratite $a > /root/tools/out/floor_$(echo $a | tr ' ' _).txt 2>&1; done
