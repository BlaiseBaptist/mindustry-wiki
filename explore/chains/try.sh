#!/bin/sh
# sh explore/chains/try.sh DESIGNS SECONDS SEEDS [FIRST SEED]; FLAGS can hold -Dall=true, -Dquick=true, -Dcfg=DIR (one a process).
set -e
jar=vendor/server-release.jar; out=build/chainclasses; mkdir -p $out
[ $out/Try.class -nt explore/chains/Try.java ] || javac -nowarn -cp $jar -d $out explore/chains/Try.java 2>&1 | grep -v '^Note\|^Picked' >&2 || true
exec java --enable-native-access=ALL-UNNAMED $FLAGS -cp "$out:$jar" Try "$@" 2>&1 | grep -v '^Picked'
