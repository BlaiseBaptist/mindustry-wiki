#!/bin/bash
# Writes model/PulvMany*.bend from the sources beside this script and checks the files named: chk.sh [gen | NAME...]
# C=--check-only for a quick pass. Bend and Lean must be on the PATH.
cd "$(dirname "$0")/../../../.." || exit
P=explore/pulver/many/proof; O=$(mktemp)
for p in $P/*.src; do b=$(basename "$p" .src); python3 $P/pre.py "$p" > "$O" && { cmp -s "$O" "model/Pulv$b.bend" || cp "$O" "model/Pulv$b.bend"; }; done
rm "$O"; [ "$1" = gen ] && exit
one() { grep -q '^def\|^law' "model/$1.bend" || { echo "$1 IS EMPTY"; return; }; s=$(date +%s); timeout "${T:-900}" bend "model/$1.bend" "${C:---verdict}" 2>&1 | cut -c1-"${W:-1200}" | tail -"${N:-40}"; echo "$1 $(($(date +%s) - s))s"; }
export -f one
printf '%s\n' "$@" | xargs -P "${J:-2}" -I{} bash -c 'one {}'
