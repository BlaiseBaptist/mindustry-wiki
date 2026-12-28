#!/bin/bash
# Rule R1: a print must work at every supply from its need up to what the inlet blocks carry.
# supply-range.sh SIM2 PRINT.json drift        every neighbour order, 10^10 ticks
# supply-range.sh SIM2 PRINT.json sample N     N random orders, 600 s each ("paused" includes the start)
# 30 settings: both items, coal alone and sand alone at 1.01, 1.02, 1.05, 1.1 and full, direct and by belt.
S=$1; p=$2; mode=$3
read ck sk <<<$(python3 - $p <<'P'
import json,sys
d=json.load(open(sys.argv[1])); tot={'coal':0,'sand':0}; k=sum(t['block']=='silicon-smelter' for t in d['tiles'])
port={}
for t in d['tiles']: port[(t['x'],t['y'])]=t['block']
def cap(i):
    b=port.get((i['x'],i['y']))
    return 30 if 'phase' in b or i['rate']>11 else 11
c={'coal':0,'sand':0}
for i in d['inlets']: tot[i['item']]+=i['rate']; c[i['item']]+=cap(i)
print(round(max(1,c['coal']/tot['coal']),3),round(max(1,c['sand']/tot['sand']),3))
P
)
for via in direct belt; do for o in "--supply 1.01" "--supply 1.02" "--supply 1.05" "--supply 1.1" "--coal 1.01" "--coal 1.02" "--coal 1.05" "--coal 1.1" "--sand 1.01" "--sand 1.02" "--sand 1.05" "--sand 1.1" "--coal $ck --sand $sk" "--coal $ck" "--sand $sk"; do
if [ $mode = drift ]; then r=$($S drift --ticks 10000000000 --limit 20000 --via $via $o $p 2>&1 | sed '1s|.*json: ||;1s|supply.*||' | tr '\n' ' ' | cut -c1-260)
else r=$($S orders --count $4 --seconds 600 --via $via $o $p 2>&1 | tail -n 3 | tr '\n' ' '| cut -c1-300); fi
echo "$(basename $p .json) $via $o: $r"; done; done
