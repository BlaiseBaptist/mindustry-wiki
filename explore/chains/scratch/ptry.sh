#!/bin/bash
# ptry.sh FILE SECS SEEDS : one process per design, 4 at a time
cd "$(dirname "$0")/../../.."; d=$(mktemp -d); awk -v d=$d '/^design/{n++; f=d"/"n".txt"} f{print > f}' $1
ls $d/*.txt | sort -V | xargs -P4 -I{} sh -c 'FLAGS="$FLAGS -Dcfg={}.cfg" sh explore/chains/try.sh {} '$2' '$3' '${4:-0}
