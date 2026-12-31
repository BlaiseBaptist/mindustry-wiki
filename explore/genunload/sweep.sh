#!/bin/sh
# sweep.sh SECONDS "print item [gap [cnt]]" ...   four at a time; results in $OUT (default /tmp/genunload)
cd "$(dirname "$0")"; sec=$1; shift; OUT=${OUT:-/tmp/genunload}; export OUT; mkdir -p $OUT
printf '%s\n' "$@" | CPUS=1 SEC=$sec xargs -P 4 -I{} sh -c 'set -- {}; export GAP=${3:--2} CNT=${4:-2}; timeout '$((sec+20))' python3 lines.py -v $1 $2 2>&1 | grep -v Highs > $OUT/$(echo $1-$2-$GAP-$CNT | tr / _).txt'
