#!/bin/sh
# accept.sh LOG SECONDS print.json...: sim2 drift --ticks 1e10 --limit 20000 at each supply, direct and by belt; a run that
# takes longer than SECONDS is stopped and noted. One line a run in LOG; runs already in LOG are skipped.
log=$1; lim=$2; shift 2; touch "$log"; D=${SIM2:-../sim2/target/release/sim2}
for f in "$@"; do n=$(basename "$f" .json)
full=$(mktemp); jq '.inlets |= map(.rate=40)' "$f" > "$full"
for via in direct belt; do for s in "" "--supply 1.01" "--supply 1.02" "--supply 1.05" "--supply 1.1" "--supply 1.2" "--supply 1.5" "--coal 3" "--sand 1.8" full \
"--coal 1.01" "--coal 1.02" "--coal 1.05" "--coal 1.1" "--coal 1.2" "--coal 1.5" "--sand 1.01" "--sand 1.02" "--sand 1.05" "--sand 1.1" "--sand 1.2" "--sand 1.5"; do
key="$n $via ${s:-exact}:"; grep -qF "$key" "$log" && continue
g=$f; o=$s; [ "$s" = full ] && { g=$full; o=; }
r=$(timeout "$lim" "$D" drift --ticks 10000000000 --limit 20000 --via $via $o "$g" | tail -n +2 | cut -c1-230 | tr '\n' '|')
echo "$key ${r:-no verdict in $lim s}" >> "$log"
done; done; rm "$full"; done
