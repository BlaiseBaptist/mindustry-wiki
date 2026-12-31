#!/bin/sh
# Builds a print block by block in the real game while its belts run, for many random schedules.
#   JAR=server-release.jar sh explore/audit/stagger.sh CASE SECONDS TICKS FIRST LAST
# CASE: from `sim2 cases`. TICKS: the time the building takes. FIRST LAST: seeds. Prints one line a seed.
here=$(cd "$(dirname "$0")" && pwd); classes=${CLASSES:-/tmp/audit-classes}; mkdir -p "$classes"
[ "$classes/Run.class" -nt "$here/Run.java" ] || javac -nowarn -cp "$JAR" -d "$classes" "$here/Run.java" 2>/dev/null
seq "$4" "$5" | xargs -P "${JOBS:-2}" -I{} sh -c 'echo "{} $(java -cp "$0:$1" Run "$2" "$3" stagger={},"$4" 2>/dev/null)"' "$classes" "$JAR" "$1" "$2" "$3"
