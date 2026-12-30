#!/bin/bash
# run.sh "recipe k w h quarters" ...: side by side, one thread each
for b in "$@"; do set -- $b; (QUARTERS=$5 timeout $((LIMIT+8)) target/release/finder box $1 $2 $3 $4 2>&1 | cut -c1-700) & done; wait
