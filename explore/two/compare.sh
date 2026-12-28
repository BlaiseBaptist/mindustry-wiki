#!/bin/sh
# Compares mini.py with model/Blocks.bend tick for tick. Usage: compare.sh BEND TEMPDIR
here=$(cd "$(dirname "$0")" && pwd)
"$1" "$here/show.bend" -o "$2/show.mjs" && python3 "$here/compare.py" "$2"
