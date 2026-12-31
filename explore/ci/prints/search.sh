#!/bin/sh
# The five prints of PROVED.md under supply that comes in lumps with long pauses, each inlet on its own
# (`sim2 adversary`), with the blocks built in the file's, the reversed and six random orders, in both timings,
# at full rate and just above what fewer smelters could make. Writes search.txt.
#   JOBS=4 BEAMS=100 sh explore/ci/prints/search.sh
cd "$(dirname "$0")/../../.." || exit 1
here=explore/ci/prints
sim=${SIM:-explore/sim2/target/release/sim2}
for p in "5-7x4 7.5 6.75 6.05" "4-6x4 6 5.25 4.55" "3-6x3 4.5 3.75 3.05" "2-2x6 3 2.25 1.55" "1-4x2 1.5 0.75 0.1"; do
  set -- $p
  f=$1; shift
  for ask in $1 $2 $3; do for tiles in placed reversed 1 2 3 4 5 6; do for t in nominal float; do
    echo "$f $ask $tiles $t"
  done; done; done
done | xargs -P "${JOBS:-2}" -L 1 sh -c 'printf "built %s: %s\n" "$2" "$('"$sim"' adversary --timing $3 --ask $1 --count ${BEAMS:-100} --stages 8 --tiles $2 '$here'/$0.json 2>&1)" >> '$here/search.txt
