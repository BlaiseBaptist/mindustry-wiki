#!/bin/bash
# cheap.sh "chain k p W H rate" SECS SEED OPTS: many layouts, only the 12 cheapest go in the game
cd "$(dirname "$0")/../../.."; t=$(mktemp); ${FIND:-explore/chains/find/target/release/find} $1 $2 $3 100000 $4 > $t 2>/dev/null; n=$(grep -c ^design $t)
grep ^design $t | awk '{k=split($2,a,"-c"); print a[k], $2}' | sort -n | head -12 | awk '{print $2}' > $t.n; awk 'NR==FNR{w[$1]=1;next} /^design/{f=($2 in w)} f' $t.n $t > $t.c
o=$(FLAGS="-Dquick=true -Dcfg=$t.cfg" sh explore/chains/try.sh $t.c 90 8)
echo "== $1 seed $3: $n found; $(echo "$o" | grep '^OK' | awk '{k=split($2,a,"-c"); print a[k], $0}' | sort -n | head -2 | cut -c1-110 | tr '\n' ';')"
mkdir -p build/hunt; for d in $(echo "$o" | grep '^OK' | awk '{print $2}'); do awk -v n=$d '/^design/{f=($2==n)} f' $t.c; done >> build/hunt/ok.txt
