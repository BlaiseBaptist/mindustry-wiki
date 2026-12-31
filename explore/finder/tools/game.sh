#!/bin/bash
# game.sh SIM2 PRINT...: 6000 ticks of each print in the real game (JAR) and in explore/sim2 of claude/bend2-sims, compared tick by
# tick, in the order of placing and reversed; and what comes out. SIM2: that folder, built.
sim=$1; shift; t=$(mktemp -d)
for f in "$@"; do for o in placed reversed; do
  "$sim/target/release/sim2" cases --ticks 6000 --tiles $o "$f" > "$t/case.txt"
  echo "$(basename "$f" .json) $o: $(sh "$sim/game/run.sh" "$t/case.txt" 2>&1 | grep TOTAL); $("$sim/target/release/sim2" run --tiles $o --seconds 300 "$f" | head -1 | sed 's/.*json: //' | cut -c1-120)"
done; done
rm -r "$t"
