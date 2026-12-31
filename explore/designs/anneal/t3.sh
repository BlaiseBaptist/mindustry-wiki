#!/bin/bash
(for a in 14 13.8 13.55; do ./traps 51 500 $a rows/ten.json; done) > out/c-ten.txt 2>&1 &
./traps 52 1500 14.7 rows/k10-9x7.json > out/c-9x7.txt 2>&1 &
(for o in 8 9 10 11; do for t in nominal float; do timeout 1500 ./sim2 adversary --count 20 --stages 2 --seed 5 --ask 14.7 --tiles $o --timing $t rows/k10-9x7.json 2>&1 | sed "s/^/tiles $o: /" | cut -c1-330; done; done) > out/c-orders.txt 2>&1 &
wait
