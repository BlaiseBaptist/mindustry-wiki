#!/bin/bash
# The verdicts of the last files: those that rest on WeaverRise. Then names every file of verify.txt without a verdict on its present text.
cd "$(dirname "$0")/../.."; . ~/tools/env.sh; explore/phase/verdict.sh -j 2 WeaverRise WeaverPairAny
grep -q "^WeaverPairAny $(sha256sum < model/WeaverPairAny.bend | cut -c1-12) .*ALL PROOFS" explore/phase/results/verdicts.txt || { echo "WeaverPairAny has no verdict"; exit 1; }
t() { h=$(sha256sum < tests/model/weaver.bend | cut -c1-12); a=$(date +%s); bend tests/model/weaver.bend --verdict > /tmp/weaver_verdict/weaver 2>&1; echo "weaver $h $(( $(date +%s)-a ))s: $(tail -1 /tmp/weaver_verdict/weaver)" | cut -c1-200 >> explore/phase/results/verdicts.txt; }
t & explore/phase/verdict.sh -j 2 WeaverPairBest WeaverFile; wait
for f in $(cat explore/phase/verify.txt); do n=$(basename $f .bend); grep -q "^$n $(sha256sum < $f | cut -c1-12) .*ALL PROOFS" explore/phase/results/verdicts.txt || echo "no verdict: $n"; done
