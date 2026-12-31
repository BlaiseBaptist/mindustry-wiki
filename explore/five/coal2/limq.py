"""limq.py: for a line Q with given constants: the greatest LIM up to which Q and the count are kept by every event, and which events break first."""
import sys,itertools,rules as r
ARG=sys.argv[1:]; sys.argv=['x','1600','1704']
import set4 as S
from z3 import *
from multiprocessing import Pool
mn,mx=r.mn,r.mx; N=20
def Q(s,p):
    C,m0,k8,k6=p[:4]; ex=p[4] if len(p)>4 else 0
    return N*s['n']<=N*(int(C)+s['ya']+mn(s['yr'],int(m0))+mn(s['ye'],int(m0)))-int(round(k8*N))*s['x8']-int(round(k6*N))*s['x6']-N*(2-s['vl']-s['vh'])
EV=None
def ask(a):
    p,ev=a; s,t=r.st(''),r.st('_'); O=SolverFor('QF_LIA'); O.set('timeout',6000); E=r.events(s,t)[ev]
    F=[g for n,g in S.inv(s) if n[0]!='D' and n not in('Ll','stopl','lim')]
    O.add(r.rng(s),r.rng(t),E,*F,Q(s,p),Or(Not(Q(t,p)),t['n']>r.T(t)-S.loss(t))); lo,hi=0,2300; w=''
    while hi-lo>8:   # least t.n of a break
        mid=(lo+hi)//2; O.push(); O.add(t['n']<=mid); q=O.check()
        if q==sat: hi=O.model().eval(t['n']).as_long(); w=r.say(O.model(),s)
        else: lo=mid
        O.pop()
    return p,ev,hi if w else 9999,w
EVS=[e for e in r.events(r.st(''),r.st('_')) if not(e[:4]=='tick' and e[4] not in '05') and e[:4]!='work' and e[:4]!='wait']
def many(P,pool,show=0):
    R=pool.map(ask,[(p,e) for p in P for e in EVS],chunksize=2); D={}
    for p,e,v,w in R: D.setdefault(p,[]).append((v,e,w))
    for p in P:
        d=sorted(D[p]); print(p,'LIM',d[0][0]-1,' '.join('%s:%d'%(e,v) for v,e,w in d[:7]),flush=True)
        for v,e,w in d[:show]: print('    ',e,v,w)
    return D
if __name__=='__main__':
    P=list(itertools.product(*[eval(x) for x in ARG[:4]]))
    with Pool(4) as pool: many(P,pool,int(ARG[4]))
