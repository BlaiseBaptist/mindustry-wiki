#!/bin/bash
# probe.sh SECONDS 'name' 'expression' ['name' 'expression' ...]: runs probe.cpp for each, four at a time
T=$1; shift; W=${WORK:-/tmp/claude-0/s/884342284361/scratchpad/lines}; i=0; D=$(dirname $0)
while [ $# -gt 0 ]; do n=$1; e=$2; shift 2; i=$((i+1)); ( g++ -O3 -march=native -pthread -DOBJ="$e" -o $W/pr$i.$$ $D/probe.cpp && echo "$n: $($W/pr$i.$$ $T $i)"; rm -f $W/pr$i.$$ ) & if [ $((i%4)) = 0 ]; then wait; fi; done; wait
