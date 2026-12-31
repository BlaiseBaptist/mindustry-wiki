#!/bin/sh
# Supply in lumps: an inlet runs ahead of its rate, then nothing comes for a while, but it is never behind since the
# start. sh lumps.sh DIR   (DIR: the folder of build.sh). JAR=server-release.jar also runs the cases in the real game.
# The kept prints must keep up. jam/k2-3x4.json must stop for good: its lead belt takes a metaglass from the kiln
# next to it during a pause, and nothing takes it off again. Ends with status 1 if either is not so.
here=$(cd "$(dirname "$0")" && pwd); keep=$here/../../tests/fixtures/banks/metaglass
s=$1/sim2/target/release/sim2; g=$1/sim2/game; bad=0; c=$(mktemp)
L=4000000000   # seeds from here on: lumps (Source::lump in world.rs)
for f in "$keep"/*.json; do
  for t in float nominal; do for x in "1 direct" "1 belt" "1.03 direct" "1.5 direct"; do set -- $x
    r=$($s uneven --seed $L --count 240 --ticks 40000 --timing $t --supply $1 --via $2 "$f" | grep -o ': \(ok\|FAILS\)')
    [ "$r" = ": ok" ] || bad=1; echo "$(basename "$f" .json) $t supply $1 $2$r"
  done; done
  for o in reversed 1 2 3; do for t in float nominal; do   # the tiles built in another order
    r=$($s uneven --seed $L --count 64 --ticks 20000 --timing $t --tiles $o "$f" | grep -o ': \(ok\|FAILS\)')
    [ "$r" = ": ok" ] || bad=1; echo "$(basename "$f" .json) $t tiles $o$r"
  done; done
  for n in 0 2 3 4 10 12 18 20; do $s cases --ticks 12000 --feed $((L + n)) --neighbors $n "$f"; done >> "$c"
done
for n in 1 2 3 4 17 18; do for o in placed reversed; do   # 1: only the lead, 4 items ahead
  one=$(mktemp); $s cases --ticks 8000 --feed $((L + n)) --neighbors $o "$here/jam/k2-3x4.json" > "$one"
  name=$(head -1 "$one" | cut -f2)
  at() { $s show "$one" "$name" $1 | grep item-void; }
  [ "$(at 5000)" = "$(at 8000)" ] && r="stopped for good" || { r="did NOT stop"; bad=1; }
  echo "jam/k2-3x4 lump $n, $o: $r ($(at 8000 | sed 's/.*: //') out)"; cat "$one" >> "$c"; rm "$one"
done; done
if [ "$JAR" ]; then
  r=$(sh "$g/run.sh" "$c" 2>/dev/null | grep TOTAL); echo "the real game: $r"
  case $r in *" 0 differ"*) ;; *) bad=1 ;; esac
fi
rm "$c"; exit $bad
