#!/bin/sh
# Builds a copy of explore/sim2 outside the repository, with two changes, and prints its path.
# 1. A phase conveyor inlet without a link gets one outside at any rate, as in the law.
# 2. With FASTOUT=1 a titanium belt stands behind an outlet that is no belt, not a plain one.
#   S=$(sh explore/audit/sim.sh) && $S drift explore/audit/prints/k1-2x3-outside-node.json
set -e
top=$(cd "$(dirname "$0")/../.." && pwd); dir=${AUDIT_SIM:-/tmp/audit-sim2}
mkdir -p "$dir" && cp -r "$top/explore/sim2/." "$dir"
python3 - "$dir/src/print.rs" <<'P'
import sys
f = sys.argv[1]; s = open(f).read()
for a, b in [('|| options.rate(i.item, i.rate) > 11.0)', '|| options.rate(i.item, i.rate) > 11.0 || tile.to.is_none())'),
             ('Place::new(Block::Conveyor, p.0, p.1, o.side)', 'Place::new(if std::env::var("FASTOUT").is_ok() { Block::Titanium } else { Block::Conveyor }, p.0, p.1, o.side)')]:
    assert s.count(a) == 1, a
    s = s.replace(a, b)
open(f, 'w').write(s)
P
cargo build --release --offline --manifest-path "$dir/Cargo.toml" >&2
echo "$dir/target/release/sim2"
