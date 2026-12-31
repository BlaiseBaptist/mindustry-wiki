"""inlet.py: the steps that wait before the belt, Z = W + 8 max(R + vk, 8), are few unless L and H are, or just were, full. Z3, all events, for a grid of constants:
Z <= IN  or  yl + yh + 40 m + W + P (u6 + u8) >= K + G (Z - IN)"""
import sys,itertools,facts as f,rules as r
from z3 import *
from multiprocessing import Pool
def Z(s): return s['W']+8*r.mx(s['R']+s['vk'],8)
def due(s): return Or(s['W']<40,s['R']+s['vk']>=8,s['m']==3,s['m']==0,And(s['vk']==1,s['yl']+s['yh']+8*(s['u6']+s['u8'])>=720))   # what waits goes on the belt once its last item is 5 updates on
def fact(s,IN,P,K,G): return Or(Z(s)<=IN,s['yl']+s['yh']+40*s['m']+s['W']+P*(s['u6']+s['u8'])>=K+G*(Z(s)-IN))
def ask(a):
    s,t=r.st(''),r.st('_'); S=SolverFor('QF_LIA'); S.set('timeout',10000); S.add(r.rng(s),r.rng(t),f.rest(s),due(s),fact(s,*a),Or(Not(fact(t,*a)),Not(due(t)))); bad=[]
    for n,e in r.events(s,t).items():
        if n[:4]=='tick' and n[4] not in '05': continue
        S.push(); S.add(e); q=S.check()
        if q!=unsat: bad.append((n,str(q),Z(s) is not None and '%s %s > %s %s'%(S.model().eval(Z(s)),r.say(S.model(),s),S.model().eval(Z(t)),'') if q==sat else ''))
        S.pop()
        if len(bad)>3: break
    return a,bad
if __name__=='__main__':
    W=list(itertools.product(*[eval(x) for x in sys.argv[1:5]]))
    with Pool(4) as p:
        for a,b in p.imap(ask,W): print(a,'KEPT' if not b else ' '.join(x[0] for x in b)); [print('     ',x[0],x[2][:230]) for x in b[:int(sys.argv[5]) if len(sys.argv)>5 else 0]]
