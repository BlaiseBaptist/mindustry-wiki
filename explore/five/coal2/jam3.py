"""jam3.py [IN..] [P..] [K..] [G..] show: backlog, graded. q = R + vk; Zz = W + 8 max(q,8) + (5 if q<=8, 3 if q=9): never rises while the belt runs.
Zz <= IN or yl+yh+40m+W + P(u6+u8) >= K + G (Zz - IN)"""
import sys,itertools,facts as f,back as bk,rules as r
from z3 import *
from multiprocessing import Pool
def sg(s): return r.mx(0,s['W']+5*(r.mx(s['R']+s['vk'],8)-8)-200)   # what can still be thrown away until the next coal goes on
def Zz(s): q=s['R']+s['vk']; return 3*s['W']-3*sg(s)+24*r.mx(q,8)+r.mn(20,r.mx(0,4*(13-q)))   # in thirds: at least 5 less each tick while the belt runs
def due2(s): return Or(s['W']<40,s['R']+s['vk']>=8,s['m']==3,s['vk']==1,And(s['m']==0,s['vk']==1))
def fact(s,IN,P,K,G):
    N=15; z=Zz(s); g=int(round(G*N/3)); return Or(z<=3*IN,N*(s['yl']+s['yh']+40*s['m']+s['W']-sg(s)+P*(s['u6']+s['u8']))>=N*K+g*(z-3*IN))
def ask(a):
    s,t=r.st(''),r.st('_'); S=SolverFor('QF_LIA'); S.set('timeout',10000); S.add(r.rng(s),r.rng(t),f.rest(s),bk.due(s),fact(s,*a),Not(fact(t,*a))); bad=[]
    for n,e in r.events(s,t).items():
        if n[:4]=='tick' and n[4] not in '05': continue
        S.push(); S.add(e); q=S.check()
        if q!=unsat: bad.append((n,str(q),'%s %s > %s'%(S.model().eval(Zz(s)),r.say(S.model(),s),S.model().eval(Zz(t))) if q==sat else ''))
        S.pop()
        if len(bad)>5: break
    return a,bad
if __name__=='__main__':
    W=list(itertools.product(*[eval(x) for x in sys.argv[1:5]])); sh=int(sys.argv[5])
    with Pool(4) as p:
        for a,b in p.imap(ask,W): print(a,'KEPT' if not b else ' '.join(x[0] for x in b)); [print('     ',x[0],x[2][:260]) for x in b[:sh]]
