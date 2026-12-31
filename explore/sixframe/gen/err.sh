#!/bin/bash
# loop, then errors without the context
$(dirname $0)/loop.sh "$@" >/dev/null; f=$(dirname $0)/o.$2
awk '/^Context/{s=1} /^Location/{s=0} !s' $f | cut -c1-900 | head -c 3000
