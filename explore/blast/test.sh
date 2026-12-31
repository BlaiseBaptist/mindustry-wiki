#!/bin/sh
# Tests the prints of tests/fixtures/banks/blast: sh test.sh [k1-4x2 ...]. Several at a time are fine.
# With JAR=server-release.jar the same cases run in the real game and are compared after every tick.
here=$(cd "$(dirname "$0")" && pwd); f=${DIR:-$here/../../tests/fixtures/banks/blast}; s=$here/../sim2/target/release/sim2
[ -x "$s" ] || (cd "$here/../sim2" && cargo build --release 2>/dev/null)
bad=0; dir=$(mktemp -d); [ $# = 0 ] && set -- $(ls "$f" | grep json | sed 's/.json$//')
for k; do p=$f/$k.json; c=$dir/$k.txt
  "$s" run "$p" || bad=1
  "$s" lumps --count ${COUNT:-60} "$p" || bad=1
  "$s" orders --limit 200 --count 300 "$p" || bad=1
  for o in placed reversed 7; do for t in float nominal; do
    "$s" adversary --timing $t --count ${BEAMS:-8} --stages 3 --tiles $o "$p" || bad=1
  done; done
  for a in "placed placed" "reversed reversed" "3 5" "11 7"; do
    "$s" cases --ticks 6000 --neighbors ${a% *} --tiles ${a#* } --counters 3 "$p" >> "$c"
  done
  "$s" cases --ticks 6000 --via belt --supply 1.5 --neighbors 9 --tiles 9 "$p" >> "$c"
  for n in 1 2 3; do "$s" cases --ticks 6000 --feed exact --supply 0.7 --counters $n --neighbors $n --tiles $n "$p" >> "$c"; done
  [ "$JAR" ] && { r=$(sh "$here/../sim2/game/run.sh" "$c" 2>/dev/null | grep TOTAL); echo "$k in the real game: $r"; case $r in *" 0 differ"*) ;; *) bad=1 ;; esac; }
done
rm -r "$dir"; [ $bad = 0 ] && echo "all passed"; exit $bad
