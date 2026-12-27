#!/bin/bash
# measure.sh <out dir> [name regex]: sizes, plus schematics for sim.sh. SUITE=--original picks the low-rate suite.
cd "$(dirname "$0")/.."; mkdir -p "$1"; L=tests/.measure-$$.mjs
sed -e "s/: sizeCases(suite);/: sizeCases(suite); if (process.env.ONLY) { const re = new RegExp(process.env.ONLY); cases.splice(0, cases.length, ...cases.filter(c => re.test(c.name))); } for (const c of cases) c.seconds ??= '14400';/" \
 -e "s/const row = { name,/const row = { ms: Math.round(performance.now()), name,/" tests/measure-blueprints.mjs > $L
SITE=lab/site ONLY="$2" node $L $SUITE "$1"; rc=$?; rm -f $L; exit $rc
