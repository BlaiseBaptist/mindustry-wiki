. /opt/t/env.sh; S=/tmp/claude-0/s/093269218101/scratchpad; cd /home/user/mindustry-wiki
export LEAN_STACK_SIZE_KB=4194304
own=/root/.bend/bendtt/6691443555349822/bendtt; par=$(node explore/ci/kernel/make.mjs)
t() { local n=$1; shift; local a=$(date +%s.%N); local r=$(/usr/bin/env python3 $S/m.py "$n" "$@" 2>&1 | tail -3 | tr '\n' ' '); echo "$n $(echo "$(date +%s.%N)-$a" | bc) $r"; }
for f in model_FloorSmall.bend N.tests_model_edges.bend F.model_RuleNamed.bend; do for k in par own; do t kern.$k.$f ${!k} $S/bt/$f.bendtt; tail -1 $S/out.kern.$k.$f 2>/dev/null; done; done
for f in explore/ci/faster/RowPick explore/ci/faster/RuleCertain explore/ci/faster/RuleNamed model/RuleNamed explore/ci/faster/RuleCertain3 model/RuleCertain3; do t verdict.${f//\//_} bend $f.bend --verdict; tail -2 $S/out.verdict.${f//\//_}; done
BENDTT=$par t verdictpar.RuleCertain3 bend explore/ci/faster/RuleCertain3.bend --verdict; tail -2 $S/out.verdictpar.RuleCertain3
echo MEASURED
