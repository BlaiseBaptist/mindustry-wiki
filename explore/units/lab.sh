#!/bin/sh
# Runs unit prints in the real game: sh explore/units/lab.sh [-Dticks=.. -Dseeds=.. -Dmore=.. -Dquick=true -Ddebug=1] FILE...
# The jar is Mindustry v160.9's server-release.jar (JAR, or vendor/ of this repository).
here=$(cd "$(dirname "$0")" && pwd)
jar=${JAR:-$here/../../vendor/server-release.jar}
out=$here/../../build/lab
mkdir -p "$out"
for f in UnitLab UnitRules UnitTrace; do [ "$out/$f.class" -nt "$here/$f.java" ] || old=1; done
[ -z "$old" ] || javac -nowarn -cp "$jar" -d "$out" "$here"/*.java 2>&1 | grep -v '^Note\|^Picked' >&2
exec java --enable-native-access=ALL-UNNAMED -cp "$out:$jar" $(for a in "$@"; do case $a in -D*) echo "$a";; esac; done) ${MAIN:-UnitLab} $(for a in "$@"; do case $a in -D*) ;; *) echo "$a";; esac; done)
