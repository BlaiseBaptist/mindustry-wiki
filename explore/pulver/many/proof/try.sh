#!/bin/bash
# The first error of each file, short: expected, observed, place, and the marked line.
C=${C---check-only} W=6000 N=400 bash "$(dirname "$0")/chk.sh" "$@" | awk '/^Context/{c=1} /^Location/{c=0} !c' | grep -v '^[ 0-9]*|' | cut -c1-${W:-900}
