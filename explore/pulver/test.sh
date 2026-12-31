#!/bin/bash
# test.sh PRINT.json...: every print through explore/sim2 (built) and, tick by tick, the real game (vendor/server-release.jar or JAR).
# A line for each kind of test: how many passed, and in full every test that didn't. Four prints at a time. ALL=1 shows all lines.
cd "$(dirname "$0")/../.." || exit 1
export S=explore/sim2/target/release/sim2
one() {
  f=$1; n=$(basename "$f" .json); t=$(mktemp -d)
  want=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['want'])" "$f")
  say() { echo "$n | $1 | $(tail -1 | sed 's/^.*json: //' | cut -c1-170)"; }
  for time in nominal float; do for tiles in placed reversed 7; do
    timeout 100 $S orders --timing $time --tiles $tiles --count 300 --limit 300 --seconds 120 "$f" 2>&1 | say "neighbour orders, $time, tiles $tiles"
  done; done
  for part in 1 0.75 0.5 0.25; do
    for time in nominal float; do for tiles in placed reversed 7; do
      timeout 100 $S adversary --timing $time --tiles $tiles --count 2 --stages 1 --ask "$(python3 -c "print($want*$part)")" "$f" 2>&1 | say "hostile supply at $part, $time, tiles $tiles"
    done; done
  done
  timeout 200 $S lumps --count ${LUMPS:-30} "$f" 2>&1 | say "lumps and pauses"
  for tiles in placed reversed 7 8; do
    $S cases --ticks 6000 --tiles $tiles "$f"; $S cases --ticks 6000 --tiles $tiles --supply 1.4 --via belt --neighbors 5 "$f"
    for k in 1 2 3 4; do $S cases --ticks 6000 --tiles $tiles --feed $k --neighbors $k "$f"; done
  done > "$t/cases.txt"
  sh explore/sim2/game/run.sh "$t/cases.txt" 2>&1 | grep TOTAL | say "real game"
  rm -r "$t"
}
export -f one
mkdir -p explore/sim2/target/game; : > /tmp/none.$$; sh explore/sim2/game/run.sh /tmp/none.$$ >/dev/null 2>&1; rm /tmp/none.$$
printf '%s\n' "$@" | xargs -P 4 -I{} bash -c 'one {}' | sort | python3 -c '
import sys, os, re, collections
good = re.compile(r"no failure found|always back at full speed|ok: \d+, first|full speed for ever: \d+, first|, 0 differ")
seen = collections.OrderedDict()
for l in sys.stdin:
    n, what, said = [x.strip() for x in l.split("|", 2)]
    k = (n, what.split(",")[0].split(" at ")[0]); seen.setdefault(k, [0, 0]); seen[k][1] += 1
    ok = bool(good.search(said)) and "short" not in said and "FAIL" not in said
    seen[k][0] += ok
    if not ok or os.environ.get("ALL"): print(l.strip())
for (n, what), (a, b) in seen.items(): print(f"{n}: {what}: {a} of {b} ok")'
