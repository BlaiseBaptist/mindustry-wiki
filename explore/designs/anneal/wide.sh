#!/bin/bash
# open.sh SEED SECS WxH:K:ASK:NODES:SYM ...: one thread, with unloaders
seed=$1 secs=$2; shift 2
for j; do IFS=: read b k ask n s <<< "$j"
THREADS=1 NODES=$n STEPS=${STEPS:-20000} ./target/release/anneal ${b%x*} ${b#*x} $k $ask $s 12 $secs $seed out/wide/$k-$b-$s-$n-$seed 2>&1; done
