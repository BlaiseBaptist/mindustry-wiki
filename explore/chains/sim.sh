#!/bin/sh
# sh explore/chains/sim.sh SECONDS: every fixture of tests/fixtures/chains in dumper/Sim.java (steady supply at the labelled rates).
# Sim looks for foreign items in each inlet block; a sorter or gate as inlet has no store and made it crash. So this runs a copy
# that leaves out that one check for blocks without a store. Everything else is Sim as it is.
set -e
d=build/simcopy; mkdir -p $d
sed 's/if (!vaultFeed\[j\] && entries\[j\]\.items\.total()/if (!vaultFeed[j] \&\& entries[j].items != null \&\& entries[j].items.total()/' dumper/Sim.java > $d/Sim.java
[ "$(diff dumper/Sim.java $d/Sim.java | grep -c '^>')" = 1 ]
javac -nowarn -cp vendor/server-release.jar -d $d $d/Sim.java 2>&1 | grep -v '^Note\|^Picked' || true
for b in tests/fixtures/chains/*.b64; do n=${b%.b64}
  echo "$(basename $n): $(java --enable-native-access=ALL-UNNAMED -Dverify=true -DplayerPlans=true -cp $d:vendor/server-release.jar Sim $b $n.json $1 2>&1 | grep -v '^Picked\|WARNING' | tr '\n' '|' | cut -c1-420)"; done
