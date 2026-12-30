S=/tmp/claude-0/s/093269218101/scratchpad; . /opt/t/env.sh
until grep -q CLOSED $S/after.txt; do sleep 10; done
cd $S/fast; python3 $S/m.py closedfast.RuleClosed bend model/RuleClosed.bend --verdict; tail -c 300 $S/out.closedfast.RuleClosed
for d in all2 fast; do cd $S/$d; PROF_OUT=$S/emit.$d.txt python3 $S/m.py emit.$d.RuleClosed bun $S/js/prof2.js model/RuleClosed.bend -o $S/bt/$d.RuleClosed.bendtt; done; echo THIRD
