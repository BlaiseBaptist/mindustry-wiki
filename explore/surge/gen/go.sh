#!/bin/sh
# go.sh GENERATOR NAME...: runs a generator, fills its templates and quick-checks them side by side.
cd "$(dirname "$0")/../../.." && . "${TOOLS:-$HOME/tools/env.sh}"; g=$1; shift
(cd explore/surge/gen && python3 $g.py && python3 fill.py "$@") || exit 1
for n; do ( s=$(date +%s); o=$(timeout ${LIMIT:-110} bend model/$n.bend --check-only 2>&1); r=$?; echo "== $n exit $r, $(( $(date +%s) - s )) s"; [ $r = 0 ] || echo "$o" | sed '/^Context:/,/^Location/{/^Location/!d}' | cut -c1-${W:-700} | head -${H:-30} ) & done; wait
