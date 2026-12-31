#!/bin/bash
# Quick checks of model/NAME.bend for each NAME, at once, with short output.
cd "$(dirname "$0")/../.."; . ~/tools/env.sh; O=${TMPDIR:-/tmp}/weaver_try; mkdir -p $O
for f in "$@"; do [ -f explore/phase/src_bend/$f.bend ] && { python3 explore/phase/fill.py $f || rm -f model/$f.bend; }; (timeout ${LIMIT:-100} bend model/$f.bend --check-only > $O/$f 2>&1; echo "exit $?" >> $O/$f) & done; wait
for f in "$@"; do echo "== $f"; if [ -s model/$f.bend ] && grep -q "ALL PROOFS CHECK" $O/$f; then echo ok; else grep -A2 "expected\|observed" $O/$f | cut -c1-${WIDE:-900}; grep -A9 "^Location" $O/$f | cut -c1-500; tail -1 $O/$f; fi; done
