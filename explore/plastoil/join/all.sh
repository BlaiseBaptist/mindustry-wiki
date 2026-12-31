#!/bin/sh
# Writes every file of the joint proof again, into model/PlastOil*.bend.
cd "$(dirname "$0")" || exit 1
python3 clock.py > clock.src && ./mk.sh clock Clock
./mk.sh turns Turns
python3 join.py
for f in loop:Loop tick:Tick any:Any up:Up made:Made first:First; do
  [ -f "${f%%:*}.top" ] || [ -f "${f%%:*}.src" ] && ./mk.sh "${f%%:*}" "${f##*:}"
done
