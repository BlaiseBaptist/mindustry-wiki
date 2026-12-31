#!/bin/bash
# orders.sh PRINT SEEDS...: hostile runs with the tiles in reversed and random building order
f=$1; shift
for s; do for t in nominal float; do timeout 900 ${SIM:-explore/sim2/target/release/sim2} adversary --count 40 --stages 2 --seed ${s/reversed/9} --tiles $s --timing $t $f 2>&1 | sed "s/^/tiles $s: /" | cut -c1-260; done; done
