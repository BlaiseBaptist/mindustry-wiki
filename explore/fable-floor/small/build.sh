#!/bin/sh
# Rebuilds model/FloorSmall.bend from its parts: head.txt (the comment at the
# top), hand.bend (written by hand), and three scripts that write the
# repetitive lemmas. Run it in this directory: sh build.sh 3 4 5
set -e
python3 routes.py
python3 box.py
python3 loops.py "$@"
cat head.txt hand.bend routes.bend box.bend loops.bend > ../../../model/FloorSmall.bend
rm routes.bend box.bend loops.bend
