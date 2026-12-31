#!/bin/sh
# Tests prints of tests/fixtures/banks/phase with explore/sim2, the prints side by side. sh test.sh [k1-4x2 ...]
# JAR=server-release.jar also compares every block with the real game after every tick. BEAMS, LUMPS, ORDERS: how much.
here=$(cd "$(dirname "$0")" && pwd); f=${PRINTS:-$here/../../tests/fixtures/banks/phase}; s=$here/../sim2/target/release/sim2
[ -x "$s" ] || (cd "$here/../sim2" && cargo build --release 2>/dev/null)
dir=$(mktemp -d); [ $# = 0 ] && set -- $(ls "$f" | sed -n 's/.json$//p')
sh "$here/../sim2/game/run.sh" /dev/null > /dev/null 2>&1   # compiles Compare.java once
one() {
  k=$1; p=$f/$k.json; bad=0
  "$s" run --seconds 600 "$p" || bad=1
  "$s" lumps --count "${LUMPS:-60}" "$p" || bad=1
  "$s" orders --limit 3000 --count "${ORDERS:-300}" --seconds 300 "$p" || bad=1
  for t in float nominal; do for o in placed reversed 7; do "$s" adversary --timing $t --tiles $o --count "${BEAMS:-16}" "$p" || bad=1; done; done
  if [ "$JAR" ]; then
    c=$dir/$k.txt; : > "$c"
    for a in "placed placed" "reversed reversed" "3 5" "11 7"; do
      "$s" cases --ticks 6000 --neighbors "${a% *}" --tiles "${a#* }" --counters 3 "$p" >> "$c"
      for n in 1 4000000001 4000000002 4000000003; do "$s" cases --ticks 6000 --feed $n --neighbors "${a% *}" --tiles "${a#* }" "$p" >> "$c"; done
    done
    "$s" cases --ticks 6000 --via belt --supply 1.5 --neighbors 9 --tiles 9 "$p" >> "$c"
    r=$(sh "$here/../sim2/game/run.sh" "$c" 2>/dev/null | grep TOTAL); echo "$k in the real game: $r"
    case $r in *" 0 differ"*) ;; *) bad=1 ;; esac
  fi
  [ $bad = 0 ] && echo "$k: all passed" || echo "$k: FAILED"
}
for k; do one "$k" > "$dir/$k.out" 2>&1 & done; wait
for k; do cut -c1-260 "$dir/$k.out"; done
! grep -q FAILED "$dir"/*.out; bad=$?; rm -r "$dir"; exit $bad
