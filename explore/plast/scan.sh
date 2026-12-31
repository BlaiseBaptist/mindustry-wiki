#!/bin/bash
# scan.sh K FROM TO: all boxes of FROM to TO tiles for K compressors, smallest first, until one has a print that
# keeps every rate and gets over lumps. Rows into results/kK.tsv, prints into results/prints. LIMIT: seconds a search.
here=$(cd "$(dirname "$0")" && pwd); cd $here/finder
mkdir -p ../results/prints
for ((a=$2; a<=$3; a++)); do
  hit=0
  for ((h=2; h*h<=a; h++)); do
    [ $((a % h)) = 0 ] || continue
    r=$(HARDY=1 LOAD=$((20*$1)) OUT=../results/prints LIMIT=${LIMIT:-600} THREADS=${THREADS:-2} target/release/finder box plastanium $1 $((a/h)) $h 2>&1)
    echo "$r" >> ../results/k$1.tsv
    echo "$r" | grep -q "cheapest [0-9]" && hit=1
  done
  [ $hit = 1 ] && break
done
echo "# done $*" >> ../results/k$1.tsv
