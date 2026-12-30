S=/tmp/claude-0/s/093269218101/scratchpad; . /opt/t/env.sh
until grep -q MEASURED $S/measure.txt; do sleep 10; done
cd $S/all2
for f in RuleLeak RuleCertain5 RuleClosed; do python3 $S/m.py closed.$f bend model/$f.bend --verdict; echo "$f $(tail -c 600 $S/out.closed.$f)"; done; echo CLOSED
