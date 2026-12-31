#!/bin/bash
# Runs --verdict on the files named, three at a time; results in $OUT (default /tmp/floor-verdicts).
cd "$(dirname "$0")/../../model"; . /opt/tools/env.sh
OUT=${OUT:-/tmp/floor-verdicts}; mkdir -p $OUT; export OUT
printf '%s\n' "$@" | xargs -P 4 -I{} sh -c 's=$(date +%s); bend {}.bend --verdict > $OUT/{}.txt 2>&1; echo "{} $(head -c 200 $OUT/{}.txt | head -1) $(( $(date +%s)-s ))s"'
