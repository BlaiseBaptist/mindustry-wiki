#!/bin/sh
# Do pauses keep coming back? Every print given, all neighbor orders, five supplies, direct and by belt.
#   sh run.sh print.json...      TICKS (default 1e10), LIMIT: runs a case (default 20000), OPTIONS: more for sim2
cd "$(dirname "$0")/../.."
for f in "$@"; do for v in direct belt; do for x in "" "--supply 1.2" "--supply 1.5" "--coal 3" "--sand 1.8"; do
  explore/sim2/target/release/sim2 drift --ticks ${TICKS:-10000000000} --limit ${LIMIT:-20000} --via $v $x $OPTIONS "$f"
done; done; done
