#!/bin/sh
# sh mkresults.sh BASELINE_RESULTS_JSON: writes RESULTS.md from the fixtures. Text by hand, all numbers in tables by script.
{ sed '/^@GEN/,$d' results.in; python3 table.py "$1"; sed '1,/^@GEN/d;/^@CMP/,$d' results.in; python3 compare.py; sed '1,/^@CMP/d' results.in; } > RESULTS.md
