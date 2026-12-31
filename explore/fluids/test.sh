#!/bin/sh
# test.sh PRINT.json...: every test of a print in explore/sim2 but the game (game.sh). One line a print and test.
here=$(cd "$(dirname "$0")" && pwd)
sim=$here/../sim2/target/release/sim2
one() {
  f=$1; n=$(basename $f .json)
  for t in float nominal; do
    for o in placed reversed 3 4; do
      $sim run --timing $t --tiles $o --neighbors $o --seconds 1200 $f | grep -q ': ok,' || echo "$n run $t $o FAILS"
      $sim adversary --timing $t --tiles $o --count ${BEAMS:-40} --stages 2 $f | grep -v 'no failure found'
    done
    $sim orders --timing $t --seconds 200 --ticks 200000 --limit 600 --count 600 $f | tail -1 | cut -c1-150
    $sim lumps --timing $t --count ${LUMPS:-30} $f | cut -c1-200
  done
}
for f in "$@"; do one $f; done
