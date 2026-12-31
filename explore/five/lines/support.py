"""support.py SET.json G: do the lines without flags (C2 CI JL JB) hold for the true lag, when the others are only known up to G ticks? Sand idling costs a tick here."""
import sys,cert,json,feats as F,model as m
from z3 import *
from multiprocessing import Pool
U=['C2','CI','JL','JB']
def q(a):
    f,G,ev,n=a; L,_,_=cert.load(f); s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',15000); Ts,Tt=dict(F.terms(s)),dict(F.terms(t)); S.add(m.rng(s),m.events(s,t,5)[ev])
    for k,d in L.items(): e,c=cert.linear(d,Ts); S.add(c*(s['L']-(0 if k in U else G))<=e)
    e,c=cert.linear(L[n],Tt); gap=c*t['L']-e; lo=0; S.add(gap>0); r=S.check(); x=''
    if r==sat:
        M=S.model(); lo=M.eval(gap).as_long(); hi=200*c
        while hi-lo>c//2:
            mid=(lo+hi)//2; S.push(); S.add(gap>=mid); 
            if S.check()==sat: M=S.model(); lo=M.eval(gap).as_long()
            else: hi=mid
            S.pop()
        x=F.say([M.eval(s[k],model_completion=True).as_long() for k in m.VARS])
    return ev,n,str(r),round(lo/c,2),x
if __name__=='__main__':
    ev=list(m.events(m.st(''),m.st("'")))
    with Pool(4) as p:
        for g in sys.argv[2:]:
            print('G',g)
            for r in p.map(q,[(sys.argv[1],int(g),e,n) for e in ev for n in U],chunksize=1):
                if r[2]!='unsat': print(*r)
