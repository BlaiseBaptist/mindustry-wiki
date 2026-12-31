#!/bin/bash
# hard.sh "chain k p W H rate" SECS SEED: the 40 cheapest layouts found, first 4 build orders of 120 s, then 60 of 400 s; prints the survivors
cd "$(dirname "$0")/../../.."; t=$(mktemp); ${FIND:-explore/chains/find/target/release/find} $1 $2 $3 4000 $4 > $t 2>/dev/null
pick() { awk 'NR==FNR{w[$1]=1;next} /^design/{f=($2 in w)} f' $1 $t; }
grep ^design $t | awk '{k=split($2,a,"-c"); print a[k], $2}' | sort -n | head -40 | awk '{print $2}' > $t.n; pick $t.n > $t.c
FLAGS="-Dquick=true -Dcfg=$t.cfg" sh explore/chains/try.sh $t.c 120 4 | awk '/^OK/{print $2}' | head -16 > $t.n; pick $t.n > $t.c
FLAGS="-Dquick=true -Dcfg=$t.cfg" sh explore/chains/try.sh $t.c 400 60 4 | awk '/^OK/{print $2}' > $t.n
echo "== $1: $(grep -c ^design $t) found, $(grep -c ^design $t.c) long tests, $(wc -l < $t.n) left: $(head -3 $t.n | tr '\n' ' ')"; mkdir -p build/hunt; pick $t.n >> build/hunt/hard.txt
