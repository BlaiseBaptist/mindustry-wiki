#!/bin/bash
# Writes the last files and checks NAME..., all at once.
D="$(dirname "$0")"; cd "$D"; python3 up.py ${OLD:-~/ref/pulver/explore/pulver/proof} || exit 1; python3 bal.py ManyNums.src ManyUp.src ManyFirst.src > /dev/null
for n in "$@"; do bash try.sh $n | cut -c1-1200 & done; wait
