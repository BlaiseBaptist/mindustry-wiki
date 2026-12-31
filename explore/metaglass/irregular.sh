#!/bin/sh
# Can any supply the law allows put a print behind for good? sh irregular.sh DIR   (DIR: the folder of build.sh)
# split decides it exactly for every supply, update order, neighbour order and both timings, one item at a time; it
# can't do unloaders, so not the 7x4 and says so. adversary searches for such a supply. The words are sim2's: "coal"
# is the lead, "smelter" the kiln, "silicon" the metaglass. The five kilns take about half an hour, the rest some minutes.
s=$1/sim2/target/release/sim2; p=$(cd "$(dirname "$0")" && pwd)/../../tests/fixtures/banks/metaglass
for f in "$p"/*.json; do $s split "$f" 2>&1 | grep "json:"; done | sed 's/^.*metaglass.//'
for f in "$p"/*.json; do for t in nominal float; do $s adversary --timing $t --count ${BEAMS:-600} --stages 12 "$f"; done; done | sed 's/^.*metaglass.//'
