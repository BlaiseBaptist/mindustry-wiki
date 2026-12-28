#!/bin/sh
# accept.sh PRINT.json [LIMIT]: the ten drift settings (five supplies, direct and by belt), each to results/drift/.
# A setting that is already there is skipped, so a restart goes on where it stopped.
cd "$(dirname "$0")"; mkdir -p results/drift
p=$1; n=$(basename "$p" .json); lim=${2:-20000}
for via in direct belt; do
  for s in "" "--supply 1.2" "--supply 1.5" "--coal 3" "--sand 1.8"; do
    f=results/drift/$n-$via$(echo "$s" | tr -d ' -').txt
    [ -s "$f" ] && continue
    ../sim2/target/release/sim2 drift --ticks 10000000000 --limit "$lim" --via $via $s "$p" > "$f.tmp" 2>&1
    mv "$f.tmp" "$f"
    # one failure decides
    grep -qE "RETURN|LEAK|error" "$f" && { echo "$n FAILS $via $s"; exit 1; }
  done
done
echo "$n done"
