"""jam2.py [IN..] [B..] [P..] [K..] [G..] show: Z = W + B max(R+vk,8). Z<=IN or yl+yh+40m - vl - vh + P(u6+u8) >= K + G(Z-IN)"""
import sys,itertools,facts as f,back as bk,rules as r
from z3 import *
from multiprocessing import Pool
def fact(s,IN,B,P,K,G):
    z=bk.Z(s,B); return Or(z<=IN,s['yl']+s['yh']+40*s['m']+P*(s['u6']+s['u8'])>=K+G*(z-IN))
def ask(a):
    s,t=r.st(''),r.st('_'); S=SolverFor('QF_LIA'); S.set('timeout',10000); S.add(r.rng(s),r.rng(t),f.rest(s),bk.due(s),bk.fact(s,180,7,200,338),fact(s,*a),Not(fact(t,*a))); bad=[]
    for n,e in r.events(s,t).items():
        if n[:4]=='tick' and n[4] not in '05': continue
        S.push(); S.add(e); q=S.check()
        if q!=unsat: bad.append((n,str(q),'%s %s > %s'%(S.model().eval(bk.Z(s,a[1])),r.say(S.model(),s),S.model().eval(bk.Z(t,a[1]))) if q==sat else ''))
        S.pop()
        if len(bad)>5: break
    return a,bad
if __name__=='__main__':
    W=list(itertools.product(*[eval(x) for x in sys.argv[1:6]])); sh=int(sys.argv[6])
    with Pool(4) as p:
        for a,b in p.imap(ask,W): print(a,'KEPT' if not b else ' '.join(x[0] for x in b)); [print('     ',x[0],x[2][:260]) for x in b[:sh]]
