#!/bin/bash
# ann.sh K SECONDS WxH...: annealing search, one box after the other, 2 threads
S=/tmp/claude-0/s/327491400682/scratchpad; mkdir -p $S/ann; k=$1; t=$2; shift 2
for b; do THREADS=2 $S/${BIN:-surge} find ${b%x*} ${b#*x} $k --seconds $t --seed ${SEED:-1} $L > $S/ann/k$k-$b-${SEED:-1}$L.txt 2>&1; tail -1 $S/ann/k$k-$b-${SEED:-1}$L.txt >> $S/ann/log; done; echo "END $k" >> $S/ann/log
