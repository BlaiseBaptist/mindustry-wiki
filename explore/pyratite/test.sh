#!/bin/sh
# Tests the prints of tests/fixtures/banks/pyratite. sh test.sh [k1-4x2 ...]; JAR=server-release.jar also compares with the real game.
here=$(cd "$(dirname "$0")" && pwd); f=$here/../../tests/fixtures/banks/pyratite; s=$here/../sim2/target/release/sim2
(cd "$here/../sim2" && cargo build --release 2>/dev/null); (cd "$here" && cargo build --release 2>/dev/null)
bad=0; dir=$(mktemp -d); [ $# = 0 ] && set -- $(ls "$f" | sed 's/.json$//')
for k; do p=$f/$k.json
  "$s" lumps --count 60 "$p" || bad=1
  "$s" orders --limit 200 --count 300 "$p" || bad=1
  for t in float nominal; do "$s" adversary --timing $t --count ${BEAMS:-24} "$p" || bad=1; done
  for a in "placed placed" "reversed reversed" "3 5" "11 7"; do
    "$s" cases --ticks 6000 --neighbors ${a% *} --tiles ${a#* } --counters 3 "$p" >> "$dir/$k.txt"
  done
  "$s" cases --ticks 6000 --via belt --supply 1.5 --neighbors 9 --tiles 9 "$p" >> "$dir/$k.txt"
  "$here/target/release/pyratite" lumps "$p" 8 6000 >> "$dir/$k.txt"
  [ "$JAR" ] && { r=$(sh "$here/../sim2/game/run.sh" "$dir/$k.txt" 2>/dev/null | grep TOTAL); echo "$k in the real game: $r"; case $r in *" 0 differ"*) ;; *) bad=1 ;; esac; }
done
[ $bad = 0 ] && echo "all passed"; exit $bad
