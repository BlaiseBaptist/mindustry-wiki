#!/bin/sh
# Compares the simulator with the real game.
#   JAR=server-release.jar sh game/run.sh cases.txt...
# JAR is Mindustry v160.9's server-release.jar from its GitHub releases (default: vendor/ of this
# repository). JAVA_FLAGS can hold -Deach=true (name every matching case), -Dbefore=true (also show
# the tick before a difference) or -Dpower=first.
set -e
here=$(cd "$(dirname "$0")" && pwd)
jar=${JAR:-$here/../../../vendor/server-release.jar}
classes=$here/../target/game
mkdir -p "$classes"
[ "$classes/Compare.class" -nt "$here/Compare.java" ] || javac -nowarn -cp "$jar" -d "$classes" "$here/Compare.java"
exec java --enable-native-access=ALL-UNNAMED $JAVA_FLAGS -cp "$classes:$jar" Compare "$@"
