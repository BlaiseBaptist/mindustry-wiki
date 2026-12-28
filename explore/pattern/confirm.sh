#!/bin/bash
# confirm.sh FILE..: long simulated runs, JSON for four supplies, then the real game (SECONDS).
cd "$(dirname "$0")"; mkdir -p json
for f in "$@"; do ./target/release/prints show $f; done
js=(); for f in "$@"; do ./target/release/prints json json $f; b=$(basename $f .txt); js+=(explore/pattern/json/$b-*.json); done
cd ../..; SECONDS=${SECS:-600} JOBS=${JOBS:-3} node explore/pattern/real.mjs $(ls ${js[@]}) | tee -a explore/pattern/results/real.txt
