#!/bin/bash
# sim.sh <dir from measure.sh> [name regex]: runs each schematic in the real game, 4 at a time; prints PASS or FAIL and leaves .log files.
cd "$(dirname "$0")/.."; export W=lab/work
one() { f=${1%.b64}; n=${f##*/}
  R=$PWD; cd "$W" && "$R/$W/jdk/bin/java" --enable-native-access=ALL-UNNAMED -Xmx1500m -XX:ActiveProcessorCount=2 -Dfeed=1.0 -Dverify=true -DplayerPlans=true $SIMFLAGS -cp "classes:vendor/server-release.jar" Sim "$R/$f.b64" "$R/$f.json" "$(cat "$R/$f.seconds")" > "$R/$f.log" 2>&1; rc=$?; cd "$R"
  if [ $rc = 0 ]; then echo "PASS $n"; else echo "FAIL $n: $(grep -hE 'RESULT|IllegalState' "$f.log" | sort -u | head -1 | cut -c1-200)"; fi; }
export -f one; for f in "$1"/*.b64; do n=${f##*/}; [[ ${n%.b64} =~ ${2:-.} ]] && echo "$f"; done | xargs -P 4 -I{} bash -c 'one {}'
