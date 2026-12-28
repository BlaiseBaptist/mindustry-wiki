#!/bin/sh
# The same as run.sh in long sessions: the game's clock has stood at 2^24, 2^25 ... 2^29 ticks for a while and
# is that coarse. Exact and +20% supply.   sh clock.sh print.json...   (TICKS, LIMIT, OPTIONS as in run.sh)
cd "$(dirname "$0")/../.."
for f in "$@"; do for c in 16777216 33554432 67108864 134217728 268435456 536870912; do for x in "" "--supply 1.2"; do
  explore/sim2/target/release/sim2 drift --ticks ${TICKS:-200000000} --limit ${LIMIT:-2000} --clock $c $x $OPTIONS "$f"
done; done; done
