#!/bin/bash
# start.sh K N TICKS THREADS SEED: tries N random fillings, leaves the best as relay/rK-1.txt and rK-2.txt
cd "$(dirname "$0")"; d=$(mktemp -d); python3 pattern.py $1 $2 $d $5 $6
ls $d/*.txt | xargs -P$4 -I{} sh -c 'echo $(./target/release/prints idle {} '$3' | grep "^exact" | tail -1 | sed "s/.*idle \[//;s/\]//" | tr -d "," | awk "{s=0;for(i=1;i<=NF;i++)s+=\$i;print s}") {}' | sort -n > $d/rank
head -3 $d/rank; for i in 1 2; do cp $(sed -n ${i}p $d/rank | cut -d' ' -f2) relay/r$1-$i.txt; done; rm -r $d
