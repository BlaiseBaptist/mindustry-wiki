#!/bin/sh
# chk.sh NAME...: quick-checks model files side by side (LIMIT seconds, W characters a line, H lines).
cd "$(dirname "$0")/../../.." && . "${TOOLS:-$HOME/tools/env.sh}"
for n; do ( s=$(date +%s); o=$(timeout ${LIMIT:-110} bend model/$n.bend --check-only 2>&1); r=$?; echo "== $n exit $r, $(( $(date +%s) - s )) s"; [ $r = 0 ] || echo "$o" | sed '/^Context:/,/^Location/{/^Location/!d}' | cut -c1-${W:-700} | head -${H:-30} ) & done; wait
