#!/bin/sh
# The two automata (model.rs, cell.rs) must give the same exact lengths, k <= 13.
# Compares fresh runs of `lengths` with results/exact_w*.txt (made by `exact`).
W=./target/release/window; T=$(mktemp -d)
one() { # width, variant, maxlen
  f=""; [ $2 = noleak ] && f=--noleak
  $W lengths $1 $3 --nopower $f | sort > $T/n$1$2
  grep '^w=' results/exact_w$1_$2.txt | awk -v L=$3 '{split($2,k,"=");split($3,q,"="); if(q[2]<=L && k[2]<=13) print $1,$2,$3}' | sort > $T/o$1$2
  cmp $T/n$1$2 $T/o$1$2 && echo "w=$1 $2 len<=$3: same, $(wc -l < $T/n$1$2) values"
}
for v in leak noleak; do one 2 $v 30 & one 3 $v 30 & one 4 $v ${L4:-22} & one 5 $v ${L5:-14} & done; wait
