#!/bin/sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
jar=${JAR:-$here/../../../vendor/server-release.jar}
classes=${CLASSES:-$here/build}
mkdir -p "$classes"
if [ ! -f "$classes/RunPrint.class" ] || [ "$here/RunPrint.java" -nt "$classes/RunPrint.class" ]; then
  javac -nowarn -cp "$jar" -d "$classes" "$here/RunPrint.java"
fi
exec java -Xmx1500m --enable-native-access=ALL-UNNAMED ${JAVA_FLAGS:-} -cp "$classes:$jar" RunPrint "$@"
