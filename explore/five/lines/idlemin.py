"""idlemin.py SET.json: for each smelter x that stands still with 2 sand and no coal, and each line: the least value the line can have, less K."""
import sys,cert,feats as F,model as m
from z3 import *
from multiprocessing import Pool
f=sys.argv[1]; L,FA,_=cert.load(f); K=int(L['K']['1'])
def q(a):
    x,k=a; s=m.st(''); T=dict(F.terms(s)); S=SolverFor('QF_LIA'); S.set('timeout',15000); S.add(m.rng(s),s['f'+x]==0,s['c'+x]==0,s['s'+x]>=2)
    for d in FA.values(): S.add(cert.linear(d,T)[0]>=0)
    e,c=cert.linear(L[k],T); lo,hi=-1500,600; y=''   # value - K in (lo,hi]
    while hi-lo>2:
        mid=(lo+hi)//2; S.push(); S.add(e<=c*(K+mid)); r=S.check()
        if r==sat: hi=mid; M=S.model(); y=F.say([M.eval(s[v],model_completion=True).as_long() for v in m.VARS])
        else: lo=mid
        S.pop()
    return x,k,hi,y
if __name__=='__main__':
    W=[(x,k) for x in 'lhare' for k in L if k not in('K','C2','CI')]
    with Pool(4) as p: R=p.map(q,W,chunksize=1)
    for x in 'lhare': print(x,' '.join('%s:%d'%(k,v) for a,k,v,y in R if a==x))
    for r in R:
        if r[2]<-120: print(*r)
