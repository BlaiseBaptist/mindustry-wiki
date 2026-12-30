#!/usr/bin/env python3
# tune.py: tries constants for the lines of coal.py at random and by small steps, and prints the sets that break least.
import random, sys, time, coal
from z3 import *
from multiprocessing import Pool
KEYS=dict(br=(0,40),cap=(37,41),c8=(3,3),GC=(1110,1140),Lmax=(1235,1262),GS=(270,284),GB=(925,970),GA=(1000,1130),GL=(888,900),G2=(1050,1160),BE=(200,320),BR=(80,160))
def bad(c):
    coal.C.update(c); s,t=coal.st(''),coal.st("'"); q=coal.lines(t); pre=coal.inv(s); out=[]
    for n,ev in coal.events(s,t).items():
        for ln,g in ([('most',True)] if n[:4]=='idle' else [(ln,t['L']>v) for ln,v in q.items()]+[(k,Not(v)) for k,v in coal.facts(t).items()]):
            S=Solver(); S.set('timeout',4000); S.add(pre,ev,g)
            if S.check()!=unsat: out.append(n+'/'+ln)
    return out
def run(seed):
    r=random.Random(seed); end=time.time()+float(sys.argv[1]); c={k:coal.C[k] for k in KEYS}
    if seed>1: c={k:r.randint(*v) for k,v in KEYS.items()}
    b=bad(c); best=(len(b),c,b)
    while time.time()<end:
        d=dict(best[1])
        for k in r.sample(list(KEYS),r.choice([1,1,2,3])): lo,hi=KEYS[k]; d[k]=min(hi,max(lo,d[k]+r.choice([-20,-8,-3,-1,1,3,8,20])))
        x=bad(d)
        if len(x)<=best[0]: best=(len(x),d,x)
        if not x: break
    return best
if __name__=='__main__':
    pass
    with Pool(4) as P:
        for x in sorted(P.map(run,range(4)),key=lambda x:x[0]): print(x)
