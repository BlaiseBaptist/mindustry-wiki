#!/bin/bash
# Writes the files of all ticks and checks the two sums, both at once.
D="$(dirname "$0")"; cd "$D"; python3 all.py || exit 1; python3 bal.py ManySync.src ManySold.src ManyToil.src > /dev/null
for n in ${@:-PulvManySold PulvManyToil}; do bash try.sh $n & done; wait
