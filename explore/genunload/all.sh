#!/bin/sh
# all.sh SECONDS FILE   every "print item..." of FILE by itself, each item alone; four at a time; results in $OUT
cd "$(dirname "$0")"; mkdir -p $OUT; while read p its; do for i in $its; do echo $p $i; done; done < $2 |
CPUS=1 SEC=$1 HOP=.95 xargs -P 4 -L 1 sh -c 'timeout '$(($1+40))' python3 least.py -v $0 $1 > $OUT/$(echo $0-$1 | tr / _).txt 2>&1'
