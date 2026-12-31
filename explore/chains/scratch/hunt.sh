#!/bin/bash
# hunt.sh "chain k p W H rate" SECS WANT OPTS → search on 1 core, then trial
cd "$(dirname "$0")/../../.."; t=$(mktemp); ${FIND:-explore/chains/find/target/release/find} $1 $2 ${5:-1} $3 $4 > $t; sh_out=$(FLAGS="-Dquick=true -Dcfg=$t.cfg" sh explore/chains/try.sh $t 60 6)
echo "== $1 : $(echo "$sh_out" | grep -c '^OK') ok of $(grep -c ^design $t)"; echo "$sh_out" | grep '^OK' | awk '{n=split($2,a,"-c"); print a[n], $0}' | sort -n | head -3; mkdir -p build/hunt; for n in $(echo "$sh_out" | grep '^OK' | awk '{print $2}'); do awk -v n=$n '/^design/{f=($2==n)} f' $t; done >> build/hunt/ok.txt
