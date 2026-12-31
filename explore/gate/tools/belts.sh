#!/bin/bash
# tools/belts.sh: writes model/GateBelt.bend and model/GateDoor.bend.
cd "$(dirname "$0")/../gen" || exit 1
for i in 1 2 3; do python3 groll$i.py; done; cat roll?.bend > ../../../model/GateBelt.bend
python3 gdoor.py; cp gdoor.bend ../../../model/GateDoor.bend
