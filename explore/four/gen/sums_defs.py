# FourSums.bend's definitions for lia.py, under the name Su
import re, lia
from lia import *
M0,N0,L0=set(MAC),set(NUM),len(OUT)
import sums
own=(set(MAC)-M0)|(set(NUM)-N0)
del OUT[L0:]
fix=lambda t: re.sub(r'(?<![\w.])(\w+)(?=\()',lambda m:'Su.'+m.group(1) if m.group(1) in own else m.group(1),t)
for D in (MAC,NUM):
    for k in list(D):
        if k in own:
            v=D[k]; w=[]
            for x in v: w.append({a:fix(b) for a,b in x.items()} if isinstance(x,dict) else fix(x) if isinstance(x,str) else x)
            D['Su.'+k]=tuple(w)
