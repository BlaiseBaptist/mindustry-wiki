#!/bin/sh
# sh explore/chains/sim.sh SECONDS: every fixture of tests/fixtures/chains in dumper/Sim.java (steady supply at the labelled rates)
for b in tests/fixtures/chains/*.b64; do n=${b%.b64}
  echo "$(basename $n): $(java --enable-native-access=ALL-UNNAMED -Dverify=true -DplayerPlans=true -cp build/classes:vendor/server-release.jar Sim $b $n.json $1 2>&1 | grep -v '^Picked\|WARNING' | tail -${2:-3} | tr '\n' '|' | cut -c1-300)"; done
