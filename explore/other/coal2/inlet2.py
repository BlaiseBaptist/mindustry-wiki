"""inlet2.py: coal waits before the belt (Z > IN) only while L and H are near full. H gives 40 per 17 and per 11 visits (P per visit of rest that is left after a move), the belt brings 8 a tick and only 5 come in.
Z = W + 8 max(R + vk, 8): Z <= IN or yl + yh + 40 m + P (u6 + u8) >= min(X, K + S (Z - 280)).   grid: IN K S P X"""
import sys,itertools,facts as f,rules as r,back as bk
from z3 import *
from multiprocessing import Pool
def Z8(s): return s['W']+8*r.mx(s['R']+s['vk'],8)
def fact(s,IN,K,S,P,X):   # X: the most that is asked
    z=Z8(s); return Or(z<=IN,s['yl']+s['yh']+40*s['m']+P*(s['u6']+s['u8'])>=r.mn(K+S*(z-280),X))
def ask(a):
    s,t=r.st(''),r.st('_'); S=SolverFor('QF_LIA'); S.set('timeout',5000); S.add(r.rng(s),r.rng(t),f.rest(s),bk.due(s),bk.fact(s,180,7,200,338),fact(s,*a),Not(fact(t,*a))); bad=[]
    for n,e in r.events(s,t).items():
        S.push(); S.add(e); q=S.check()
        if q!=unsat: bad.append((n,str(q),r.say(S.model(),s)+' > '+r.say(S.model(),t) if q==sat else ''))
        S.pop()
        if len(bad)>5: break
    return a,bad
if __name__=='__main__':
    W=list(itertools.product(*[eval(x) for x in sys.argv[1:6]]))
    with Pool(4) as p:
        for a,b in p.imap(ask,W): print(a,'KEPT' if not b else ' '.join(x[0] for x in b),flush=True); [print('     ',x[0],x[2][:420]) for x in b[:int(sys.argv[6]) if len(sys.argv)>6 else 0]]
