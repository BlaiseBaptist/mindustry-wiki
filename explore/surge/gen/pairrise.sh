#!/bin/sh
# Writes model/SurgePairRise.bend: PyraRise.bend of claude/bend2-pyratite 317eaa3c about
# SurgePairExit in the place of PyraPairExit. Run from the top of the repository.
git show 317eaa3c:model/PyraRise.bend | sed 's|\./PyraPairExit\.bend|./SurgePairExit.bend|; s|^# Written by explore/pyratite/gen_rise.py.|# PyraRise.bend of claude/bend2-pyratite 317eaa3c, about SurgePairExit (explore/surge/gen/pairrise.sh).|' > model/SurgePairRise.bend
