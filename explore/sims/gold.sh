#!/bin/bash
# gold.sh BIN OUT
B=$1; O=$2; cd /home/user/mindustry-wiki/tests/fixtures/banks; mkdir -p $O
P=$(find . -name '*.json' | sort)
( $B run --seconds 300 $P > $O/run 2>&1 ) &
( $B run --json --via belt --neighbors 5 --counters 3 --seconds 200 $P > $O/json 2>&1; $B forever --ticks 300000 $P > $O/forever 2>&1 ) &
( $B fuzz --count 300 --ticks 600 | md5sum > $O/fuzz; $B fuzz --count 200 --wide --mix --ticks 600 | md5sum > $O/fuzzw; $B fuzz --count 40 > $O/fuzzcases ) &
( $B orders --count 20 --limit 50 --seconds 60 tricks/k3*.json 4x2.json > $O/orders 2>&1 ) &
wait
$B adversary --count 6 --stages 2 --timing nominal 4x2.json tricks/k2-2x6-cost127.json tricks/k4-6x4-cost277.json > $O/adv 2>&1 
$B split 4x2.json tricks/k2-2x6-cost127.json > $O/split 2>&1
$B adversary --count 40 --ticks 2000 ../../../explore/law/k2-cost126.json > $O/advcase 2>&1
$B drift --ticks 3000000 --limit 6 4x2.json tricks/k3-6x3.json tricks/k3-9x2.json > $O/drift 2>&1
