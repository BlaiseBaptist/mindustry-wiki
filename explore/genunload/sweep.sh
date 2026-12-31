#!/bin/sh
# sweep.sh SECONDS "print item [NAME=VALUE...]" ...   four at a time; results in $OUT (default /tmp/genunload)
cd "$(dirname "$0")"; sec=$1; shift; OUT=${OUT:-/tmp/genunload}; export OUT; mkdir -p $OUT
printf '%s\n' "$@" | CPUS=1 SEC=$sec xargs -P 4 -I{} sh -c 'set -- {}; n=$(echo $* | tr "/ " __); p=$1; i=$2; shift 2; env $* timeout '$((sec+20))' python3 ${PROG:-lines.py} -v $p $i > $OUT/$n.txt 2>&1'
