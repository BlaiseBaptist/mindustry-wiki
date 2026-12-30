#!/bin/bash
# tools/one.sh NAME: writes model/NAME.bend's text by its generator (docks, dawn, ..) and checks it quickly.
cd "$(dirname "$0")/../gen" || exit 1
python3 $1.py || exit 1; cd ../../..; bend model/$2.bend --check-only 2>&1 | cut -c1-1500 | head -${3:-40}
