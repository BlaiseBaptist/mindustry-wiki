#!/bin/bash
# settings.sh SIM2 FILE...: every supply setting of the rules with the original sim2 drift; prints what isn't proved.
# coal alone, sand alone and both at each factor, and the inlets' full supply, direct and by belt.
S=$1; shift
for f in "$@"; do
  full=$(python3 - "$f" <<'P'
import json,sys
d=json.load(open(sys.argv[1])); k=d["want"]/1.5
b={(t["x"],t["y"]):t["block"] for t in d["tiles"]}
r={i["item"]:(30 if b[i["x"],i["y"]]=="phase-conveyor" else 4 if b[i["x"],i["y"]]=="conveyor" else 11)/i["rate"] for i in d["inlets"]}
print(r["coal"],r["sand"])
P
)
  read -r C D <<<"$full"; n=0; ok=0
  for via in direct belt; do
    for a in "1 1" "1.01 1" "1.02 1" "1.05 1" "1.1 1" "1.2 1" "1.5 1" "1 1.01" "1 1.02" "1 1.05" "1 1.1" "1 1.2" "1 1.5" "1 1.8" "1.01 1.01" "1.02 1.02" "1.05 1.05" "1.1 1.1" "1.2 1.2" "$C 1" "1 $D" "$C $D"; do
      set -- $a; c=$1; s=$2
      # not above what the inlet carries
      read -r c s <<<"$(python3 -c "print(min($c,$C),min($s,$D))")"
      r=$(timeout 300 "$S" drift --ticks 10000000000 --limit 20000 --via $via --coal $c --sand $s "$f" 2>&1); n=$((n+1))
      if echo "$r" | head -1 | grep -q " 0 left open" && ! echo "$r" | tail -n +2 | grep -v "^  proved\|^  note\|^ *$" | grep -q .; then ok=$((ok+1)); else echo "$(basename "$f") $via coal $c sand $s: $(echo "$r" | tail -n +2 | cut -c1-200 | head -3)"; fi
    done
  done
  echo "$(basename "$f"): $ok of $n settings proved in every order"
done
