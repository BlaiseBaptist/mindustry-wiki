#!/bin/bash
# The full check of one print: check.sh print.json [ORDERS]. Needs vendor/ for the real game.
# Real game: 1200 s, 4 supplies, tiles in both orders. sim2: random orders, 1500 s, 5 supplies.
cd "$(dirname "$0")"; t=$(mktemp -d); b=$(basename "$1" .json); python3 supplies.py "$1" "$t"
for i in 0 1 2 3; do python3 - "$t/$b-$i.json" <<'P'
import json, sys
d = json.load(open(sys.argv[1])); d['tiles'].reverse(); d['name'] += ' reversed'
json.dump(d, open(sys.argv[1][:-5] + 'r.json', 'w'))
P
done
SECONDS=1200 JOBS=4 node real.mjs "$t/$b"-[0-3].json "$t/$b"-[0-3]r.json 2>&1 | cut -c1-160
${DENSE:-target/release/dense} test "${2:-400}" 500 "$1"
rm -r "$t"
