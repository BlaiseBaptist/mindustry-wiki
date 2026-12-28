#!/bin/bash
# relay.sh NAME K W H ROUNDS SECONDS: reheats the best of relay/NAME.txt round by round until accepted.
cd "$(dirname "$0")"; f=relay/$1.txt; heats=(0.006 0.002 0.01 0.003)
for ((i=0;i<$5;i++)); do rm -f $f.r $f.r.best
  HEAT=${heats[$((i%4))]} FROM=$f ./one.sh $f.r $2 $3 $4 $6 $((RANDOM)) >> relay/log
  if [ -s $f.r ]; then mv $f.r relay/$1.found; exit; fi; [ -s $f.r.best ] && mv $f.r.best $f; done
