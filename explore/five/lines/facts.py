"""facts.py FACTS.json: Z3 on facts alone (no lag, no lines): is each >= 0 after every event, given all of them before? Any smelter may pause ('w': has coal, doesn't work)."""
import sys,json,cert,feats as F,model as m
from z3 import *
from multiprocessing import Pool
def q(a):
    G,ev,n=a; s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',20000); Ts,Tt=dict(F.terms(s)),dict(F.terms(t)); S.add(m.rng(s),m.events(s,t,5)[ev])
    for d in G.values(): e,c=cert.linear(d,Ts); S.add(e>=0)
    e,c=cert.linear(G[n],Tt); lo=0; S.add(e<0); r=S.check(); x=y=''
    if r==sat:
        def take(): 
            M=S.model(); v=lambda z:F.say([M.eval(z[k],model_completion=True).as_long() for k in m.VARS]); return M.eval(-e).as_long(),v(s),v(t)
        lo,x,y=take(); hi=500*c
        while hi-lo>c//2:
            mid=(lo+hi)//2; S.push(); S.add(-e>=mid)
            if S.check()==sat: lo,x,y=take()
            else: hi=mid
            S.pop()
    return ev,n,str(r),round(lo/c,2),x,y
def check(G,show=True):
    ev=list(m.events(m.st(''),m.st("'")))
    with Pool(4) as p: R=p.map(q,[(G,e,n) for e in ev for n in G],chunksize=1)
    bad=[r for r in R if r[2]!='unsat']
    if show:
        for r in sorted(bad,key=lambda r:-r[3]): print(*r[:4]); print('  ',r[4],'\n  ',r[5]) if show!=1 else 0
        print('ALL KEPT' if not bad else '%d open'%len(bad))
    return bad
if __name__=='__main__': check(json.load(open(sys.argv[1]))['facts'],2)
