"""The same for larger groups, at random: python3 docks_random.py SEED SECONDS N W H. Prints the first that depends on the order."""
import random, sys, time, itertools
from docks import replay, D
seed,secs,n,w,h=map(int,sys.argv[1:]); R=random.Random(seed); end=time.time()+secs; tried=0; hits=0
while time.time()<end:
    cells=R.sample([(x,y) for y in range(h) for x in range(w)],n); pl=[c+(R.randrange(4),) for c in cells]
    near=[[(j,d) for j in range(n) for d in range(4) if (cells[i][0]+D[d][0],cells[i][1]+D[d][1])==cells[j]] for i in range(n)]
    got={}
    for _ in range(30):
        o=R.sample(range(n),n); rg=[R.sample(x,len(x)) for x in near]; got.setdefault(replay(pl,o,rg),(o,rg))
    tried+=1
    if len(got)>1:
        hits+=1
        if hits==1: print(pl,{k:v[0] for k,v in got.items()})
print(n,w,h,'tried',tried,'differ',hits)
