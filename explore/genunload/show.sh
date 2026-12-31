#!/bin/sh
# show.sh FILE...   the end of each search, and how it went
for f in "$@"; do echo "== $(basename $f)"; grep round $f | sed -n '1p;3p;6p;12p;$p' | cut -c1-${W:-420};  grep -A16 -E "KEPT|not kept" $f | grep -v round | cut -c1-${W:-260}; done
