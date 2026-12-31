#!/bin/bash
# ten.sh PRINT ASKS...: hostile runs below the full rate, in three building orders
f=$1; shift
for a; do for t in nominal float; do for o in placed reversed 7; do timeout 1500 ./sim2 adversary --count 30 --stages 2 --seed 3 --ask $a --tiles $o --timing $t rows/$f.json 2>&1 | sed "s/^/tiles $o: /" | cut -c1-330; done; done; ./traps 31 120 $a rows/$f.json; done
