#!/bin/sh
# Irregular supply: every print of tests/fixtures/banks. Writes exact.txt and search.txt here; about an hour on 4 cores.
#   sh explore/sim2/irregular/run.sh [exact|search] [prints...]
set -e
cd "$(dirname "$0")/../../.."
here=explore/sim2/irregular
sim=${SIM:-explore/sim2/target/release/sim2}
what=$1; shift
case $what in
exact) for f in "$@"; do $sim split "$f" >> $here/exact.txt || true; done ;;
search) for f in "$@"; do for t in nominal float; do
    $sim adversary --timing $t --count ${BEAMS:-600} --stages 12 "$f" >> $here/search.txt || true
done; done ;;
esac
