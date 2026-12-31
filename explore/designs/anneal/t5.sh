#!/bin/bash
(for a in 14.7 14.5; do ./again2 71 1200 2000000 rows/k10-9x7.json $a; done) > out/d-again-9x7.txt 2>&1 &
(for a in 14.5 14; do ./again2 72 1200 2000000 rows/k10-10x6b.json $a; done) > out/d-again-10x6b.txt 2>&1 &
(for a in 14.2 14.1 14; do ./again2 73 1000 2000000 rows/ten.json $a; done) > out/d-again-ten.txt 2>&1 &
wait
