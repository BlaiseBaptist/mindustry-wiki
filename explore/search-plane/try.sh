#!/bin/sh
# try.sh "w h last secs seed steps" "HOT SKIP TM MUL"...: one thread each
T=${T:-/tmp}; a=$1; shift; i=0
for c in "$@"; do set -- $c; i=$((i+1)); HOT=$1 LIFT=$2 MUL=$3 TH=1 ./target/release/hunt $a > $T/try$i.txt & done; wait
i=0; while [ -f $T/try$((i+1)).txt ]; do i=$((i+1)); echo "$i: $(grep -E 'after|FOUND' $T/try$i.txt | tail -3 | cut -c1-42 | tr '\n' ';')"; done
