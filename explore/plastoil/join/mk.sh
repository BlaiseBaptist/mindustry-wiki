#!/bin/sh
# mk.sh NAME [MODEL]: one source of the joint proof, to model/PlastOilMODEL.bend
cd "$(dirname "$0")" || exit 1
[ -f "$1.py" ] && [ "$1" != join ] && [ "$1" != pre ] && python3 "$1.py" > "$1.src"
python3 pre.py "$1.src" > "../../../model/PlastOil$2.bend"
