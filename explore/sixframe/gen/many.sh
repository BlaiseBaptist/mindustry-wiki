#!/bin/bash
# many.sh NAMES: check several files, three at a time
S=/tmp/claude-0/s/432977924524/scratchpad
printf '%s\n' "$@" | xargs -P 3 -I{} sh -c "$S/v.sh {} 900 170 >/dev/null 2>&1; echo \"{}: \$(head -c 60 $S/o.{} | head -1)\""
