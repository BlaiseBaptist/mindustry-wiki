"""cert.py SET.json [SECONDS per query] [LAM..]: Z3 on the lines and facts of a set: for each event and each line, is there a state in the model's range in
which all lines and facts hold and after which this one doesn't? Prints the breaks, and writes the states to BREAKS (npy) for fit.py."""
import sys, os, time, json, math, feats as F, model as m, numpy as np
from fractions import Fraction
from z3 import *
from multiprocessing import Pool
def load(f):
    d=json.load(open(f)); return d['lines'],d['facts'],d.get('lack',[None,None])
def linear(d,T):  # the line times a common denominator, as an integer term; the timers in elevenths
    c={k:Fraction(v).limit_denominator(10000)/(11 if F.SCALE[F.IX[k]]!=1 else 1) for k,v in d.items()}; q=1
    for v in c.values(): q=q*v.denominator//math.gcd(q,v.denominator)
    return Sum([IntVal(int(v*q))*T[k] for k,v in c.items()]),q
def query(a):
    f,ev,name,secs,lam=a; L,G,lack=load(f); s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',int(secs*1000)); t0=time.time()
    Ts,Tt=dict(F.terms(s)),dict(F.terms(t)); rel=m.events(s,t,lam)[ev]
    S.add(m.rng(s),rel); 
    for d in L.values(): e,q=linear(d,Ts); S.add(q*s['L']<=e)
    for d in G.values(): e,q=linear(d,Ts); S.add(e>=0)
    dl=t['L']-s['L']
    x=ev[0]
    if ev[-1]=='-' and x in 'hare' and SANDFREE: dl=If(And(s['c'+x]>=1),dl-1,dl)   # idle for sand counts as work
    if ev=='l-' and SANDFREE: S.add(Implies(And(s['cl']>=1,s['sl']<2),s['L']<=LSMAX))
    if ev[-1]=='-' and lack[0] is not None and x in 'hare' and not SANDFREE: S.add(Implies(s['s'+x]<2,s['L']<=lack[0]))
    after=s['L']+dl
    if name in L: e,q=linear(L[name],Tt); S.add(q*after>e)
    else: e,q=linear(G[name],Tt); S.add(e<0)
    r=S.check(); x=None
    if r==sat: M=S.model(); x=[M.eval(s[k],model_completion=True).as_long() for k in m.VARS]
    return ev,name,lam,str(r),time.time()-t0,x
LSMAX=int(os.environ.get('LSMAX','1290'))
SANDFREE=bool(os.environ.get('SANDFREE'))
if __name__=='__main__':
    f=sys.argv[1]; secs=float(sys.argv[2]) if len(sys.argv)>2 else 20; lams=[int(x) for x in sys.argv[3:]] or [5]; L,G,_=load(f); s,t=m.st(''),m.st("'")
    W=[(f,e,n,secs,l) for l in lams for e in m.events(s,t) for n in list(L)+list(G) if e=='tick' or l==lams[0]]; t0=time.time(); X=[]; cnt={}
    with Pool(4) as p:
        for ev,n,lam,r,dt,x in p.imap_unordered(query,W):
            cnt[r]=cnt.get(r,0)+1
            if r!='unsat' or dt>10: print('%-5s %-4s lam %d %s %.1fs %s'%(ev,n,lam,r,dt,F.say(x) if x else ''),flush=True)
            if x: X.append(x)
    np.save(os.environ.get('BREAKS','/tmp/claude-0/s/884342284361/scratchpad/lines/breaks.npy'),np.array(X,int)); print(cnt,'%.0fs'%(time.time()-t0))
