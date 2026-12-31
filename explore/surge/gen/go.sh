#!/bin/sh
# go.sh GENERATOR NAME...: runs a generator, fills its templates and quick-checks them side by side.
cd "$(dirname "$0")" && g=$1 && shift && python3 $g.py && python3 fill.py "$@" && exec sh chk.sh "$@"
