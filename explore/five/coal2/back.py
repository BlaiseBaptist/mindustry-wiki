"""back.py: a backlog before the belt (Z = W + B max(R + vk, 8) > IN) comes only from L and H being full, and while it lasts L stays full and H never falls far below R:
6 and 8 take from H only while R has no more.   Z <= IN or (L full or yl >= KL + 3 - m + time to the next coal, and yl + yh + 40 m - B max(R + vk, 8) >= yr - vr + K).   Z3, all events, for a grid IN B K KL"""
import sys,itertools,facts as f,rules as r
from z3 import *
from multiprocessing import Pool
def Z(s,B=7): return s['W']+B*r.mx(s['R']+s['vk'],8)
def due(s): return Or(s['W']<40,s['R']+s['vk']>=8,s['m']==3,s['m']==0,And(s['vk']==1,s['yl']>=361,s['yh']+40*(s['v6']+s['v8'])>=361))   # what waits goes on the belt once its last item is 5 updates on
def nxt(s): return If(s['m']==0,14,s['R']+s['vk']-5*(s['m']-1))   # updates until the next coal is at the end
def fact(s,IN,B,K,KL):
    q=s['yl']+s['yh']+40*s['m']-B*r.mx(s['R']+s['vk'],8)
    return Or(Z(s,B)<=IN,And(Or(s['cl']==10,s['yl']>=KL+nxt(s)+3-s['m']),q>=s['yr']-s['vr']+K))
def ask(a):
    s,t=r.st(''),r.st('_'); S=SolverFor('QF_LIA'); S.set('timeout',10000); S.add(r.rng(s),r.rng(t),f.rest(s),due(s),fact(s,*a),Or(Not(fact(t,*a)),Not(due(t)))); bad=[]
    for n,e in r.events(s,t).items():
        S.push(); S.add(e); q=S.check()
        if q!=unsat: bad.append((n,str(q),'%s %s > %s'%(S.model().eval(Z(s,a[1])),r.say(S.model(),s),S.model().eval(Z(t,a[1]))) if q==sat else ''))
        S.pop()
        if len(bad)>3: break
    return a,bad
if __name__=='__main__':
    W=list(itertools.product(*[eval(x) for x in sys.argv[1:5]]))
    with Pool(4) as p:
        for a,b in p.imap(ask,W): print(a,'KEPT' if not b else ' '.join(x[0] for x in b)); [print('     ',x[0],x[2][:230]) for x in b[:int(sys.argv[5]) if len(sys.argv)>5 else 0]]
