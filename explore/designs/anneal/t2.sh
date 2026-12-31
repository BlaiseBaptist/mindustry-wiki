#!/bin/bash
# short: traps first (cheap teeth), then ten.sh
source env.sh
(for a in 14.9 14.5 14.0; do ./traps 41 400 $a rows/k10-10x6b.json; done) > out/b-traps.txt 2>&1 &
./ten.sh k10-9x7 14.8 14.7 14.5 > out/ten-9x7-b.txt 2>&1 &
./ten.sh k10-10x6b 14.9 14.5 14.2 > out/ten-10x6b.txt 2>&1 &
wait
