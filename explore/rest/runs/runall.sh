#!/bin/bash
# usage: runall.sh PART PARTS CHUNKS
S=/tmp/claude-0/s/087581583121/scratchpad; cd $S/wt; export PATH=$S/shim:/opt/t/bend/bin:$PATH
N=$(wc -l < $S/near.txt); C=60
for ((c=$1; c*C<N; c+=3)); do sed -n "$((c*C+1)),$(((c+1)*C))p" $S/near.txt > $S/lo/in$c; python3 explore/left/cases.py $S/lo/in$c 0 1 $C $S/lo/n$c || echo "bad $c"; done
echo finished $1
