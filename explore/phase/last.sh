#!/bin/bash
# The verdicts of the last files. REST: a copy of model/ whose WeaverPairAny takes the two table checks as arguments; it is done sooner, and
# only says whether it is worth starting the files after it. Then names every file of verify.txt without a verdict on its present text.
cd "$(dirname "$0")/../.."; . ~/tools/env.sh; export TMPDIR=${TMPDIR:-/tmp}
explore/phase/verdict.sh -j 2 WeaverEven WeaverPairAny &
(cd "$REST" && bend model/WeaverPairAny.bend --verdict > out.txt 2>&1); echo "the rest alone: $(head -c 300 "$REST/out.txt" | tr '\n' ' ')"
grep -qx "ALL PROOFS CHECK" "$REST/out.txt" || { wait; exit 1; }
t() { h=$(sha256sum < tests/model/weaver.bend | cut -c1-12); a=$(date +%s); bend tests/model/weaver.bend --verdict > /tmp/weaver_verdict/weaver 2>&1; echo "weaver $h $(( $(date +%s)-a ))s: $(tail -1 /tmp/weaver_verdict/weaver)" | cut -c1-200 >> explore/phase/results/verdicts.txt; }
explore/phase/verdict.sh -j 1 WeaverPairBest WeaverFile & wait; t
for f in $(cat explore/phase/verify.txt); do n=$(basename $f .bend); grep -q "^$n $(sha256sum < $f | cut -c1-12) .*ALL PROOFS" explore/phase/results/verdicts.txt || echo "no verdict: $n"; done
