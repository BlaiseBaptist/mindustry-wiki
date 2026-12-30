#!/bin/sh
# mid.sh SECS SEED ASK K boxes...: row symmetry, inlets at both ends of the middle row, no unloaders
secs=$1 seed=$2 ask=$3 k=$4; shift 4
for b; do w=${b%x*} h=${b#*x}; m=2$(printf '?%.0s' $(seq 3 $w))1
MID=$m PAL=${PAL-1} NODES=2 THREADS=1 STEPS=${STEPS:-15000} ./target/release/anneal $w $h $k $ask row 0 $secs $seed out/m$k-$b-$seed 2>&1; done
