#!/bin/bash
# Full kernel checks: verdict.sh [-j N] NAME... writes one line a file to results/verdicts.txt (time, verdict, sha256 of the text checked).
cd "$(dirname "$0")/../.."; . ~/tools/env.sh; J=2; [ "$1" = -j ] && { J=$2; shift 2; }
mkdir -p explore/phase/results; O=${TMPDIR:-/tmp}/weaver_verdict; mkdir -p $O
one() { f=$1; a=$(date +%s); h=$(sha256sum < model/$f.bend | cut -c1-12); bend model/$f.bend --verdict > $O/$f 2>&1; r=$(tail -1 $O/$f); grep -q '^SOME PROOFS FAIL' $O/$f && r="FAILS $(grep -A1 '^In ' $O/$f | tr '\n' ' ')"
  [ -s model/$f.bend ] || r=EMPTY; echo "$f $h $(( $(date +%s)-a ))s: $r" | cut -c1-200 >> explore/phase/results/verdicts.txt; tail -1 explore/phase/results/verdicts.txt; }
export -f one; export O; printf '%s\n' "$@" | xargs -P $J -I{} bash -c 'one {}'
