#!/bin/bash
# one.sh OUT K W H SECONDS SEED: one thread; writes OUT when found, else OUT.best (a new start)
r=$(./target/release/hunt $2 $3 $4 $5 1 $6 $ALPHA 2>&1); echo "$FROM -> $(head -1 <<<"$r")"
if grep -q FOUND <<<"$r"; then grep -v '^#' <<<"$r" > $1; else grep '^#  ' <<<"$r" | sed 's/^#   //' > $1.best; fi
