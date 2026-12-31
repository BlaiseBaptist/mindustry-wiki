"""flow.py: Z3 = 3 W + 20 max(R + vk, 8) falls by 5 in every tick in which the belt is not blocked (a launch at the latest every 6 updates). It only rises while L and H are full.
Over IN there must have been such a block, and since then only so much went out:   (all x 5)
  g3: l + h + r + e + 40 m + W + 8 u6 >= K3 - (7/5)(800 - Z3)          A gets at most 8 a tick
  g2: l + h + 40 m + W + 8 u6 + 8 u8 >= K2 - (13/5)(800 - Z3)          6 and 8 take at most 8 each
flow.py IN K2 K3 [show]"""
import sys,itertools,facts as f,rules as r,back as bk
from z3 import *
from multiprocessing import Pool
def Z3(s): return 3*s['W']+20*r.mx(s['R']+s['vk'],8)
def g2(s,IN,K): return Or(Z3(s)<=IN,5*(s['yl']+s['yh']+40*s['m']+s['W']+8*s['u6']+8*s['u8'])>=5*K-13*(800-Z3(s)))
def g3(s,IN,K): return Or(Z3(s)<=IN,5*(s['yl']+s['yh']+s['yr']+s['ye']+40*s['m']+s['W']+8*s['u6'])>=5*K-7*(800-Z3(s)))
def ask(a):
    w,IN,K=a; g=[g2,g3][w-2]; s,t=r.st(''),r.st('_'); S=SolverFor('QF_LIA'); S.set('timeout',5000); S.add(r.rng(s),r.rng(t),f.rest(s),bk.due(s),bk.fact(s,180,7,200,338),s['W']+8*r.mx(s['R']+s['vk'],8)<=288,g(s,IN,K),Not(g(t,IN,K))); bad=[]
    for n,e in r.events(s,t).items():
        S.push(); S.add(e); q=S.check()
        if q!=unsat: bad.append((n,str(q),r.say(S.model(),s)+' Z %s > '%S.model().eval(Z3(s))+r.say(S.model(),t)+' Z %s'%S.model().eval(Z3(t)) if q==sat else ''))
        S.pop()
        if len(bad)>5: break
    return a,bad
if __name__=='__main__':
    IN,K2,K3=[eval(x) for x in sys.argv[1:4]]; W=[(2,i,k) for i in IN for k in K2]+[(3,i,k) for i in IN for k in K3]
    with Pool(4) as p:
        for a,b in p.imap(ask,W): print(a,'KEPT' if not b else ' '.join(x[0] for x in b),flush=True); [print('     ',x[0],x[2][:460]) for x in b[:int(sys.argv[4]) if len(sys.argv)>4 else 0]]
