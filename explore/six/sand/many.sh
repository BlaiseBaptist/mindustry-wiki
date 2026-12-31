#!/bin/bash
# many.sh MOD "ARGS" LIM TOP... -- "SET1" "SET2" ... : runs all pairs, four at a time, prints the first two lines of each
mod=$1;args=$2;lim=$3;shift 3;tops=();while [ "$1" != "--" ];do tops+=($1);shift;done;shift
rm -f r/m*;i=0;for o in "$@";do for t in "${tops[@]}";do i=$((i+1));while [ $(jobs -r|wc -l) -ge 4 ];do wait -n;done
( MOD=$mod NP=1 NAME="#$i T$t" TOP=$t LIM=$lim SET="$o" timeout 118 python3 lfp.py $args > r/m$i 2>&1 )& done;done;wait
for((k=1;k<=i;k++));do head -n2 r/m$k;done
