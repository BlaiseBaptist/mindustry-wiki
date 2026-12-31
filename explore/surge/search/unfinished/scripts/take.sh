#!/bin/bash
# take.sh SEARCHFILE NAME: cheapest find as $S/NAME.json with round rates
S=/tmp/claude-0/s/327491400682/scratchpad; python3 $S/pick.py $1 $S/$2.json; python3 - $S/$2.json <<'P'
import re,sys
f=sys.argv[1]; t=open(f).read(); open(f,'w').write(re.sub(r'\d+\.\d{8,}',lambda m:'%g'%round(float(m.group(0)),6),t))
P
