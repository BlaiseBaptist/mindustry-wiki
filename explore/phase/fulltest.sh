#!/bin/bash
# The whole test of every print, two at a time; output in results/test-NAME.txt.
cd "$(dirname "$0")/../.."; mkdir -p explore/phase/results
ls tests/fixtures/banks/phase | sed -n 's/.json$//p' | xargs -P 2 -I{} sh -c 'JAR=vendor/server-release.jar nice -n 10 sh explore/phase/test.sh {} | sed "s/.*\/\(k[0-9]*-[0-9x]*\.json\)/\1/" > explore/phase/results/test-{}.txt'
grep -h "passed\|FAILED" explore/phase/results/test-*.txt
