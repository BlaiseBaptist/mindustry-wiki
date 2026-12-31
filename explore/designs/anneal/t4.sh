#!/bin/bash
while pgrep -f t3.sh >/dev/null; do sleep 20; done
(for s in 0 1 2 5; do ./late $s 20 rows/k10-9x7-147.json; done) > out/c-late.txt 2>&1 &
(for p in eight nine k8-6x9; do for s in 0 1 2; do ./late $s 20 rows/$p.json; done; done) > out/c-late-old.txt 2>&1 &
wait
