#!/bin/bash
# loop.sh GEN NAME : regenerate, check, show the first error
S=/tmp/claude-0/s/432977924524/scratchpad; cd /home/user/mindustry-wiki
[ "$1" != - ] && python3 $S/$1.py
timeout ${3:-110} $S/v.sh $2 1600 ${3:-100} >/dev/null 2>&1
head -c 1800 $S/o.$2; echo
