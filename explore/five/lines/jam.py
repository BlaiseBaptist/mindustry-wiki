"""jam.py '[(a,b,mu),..]': coal waits much only when L and H are, or just were, full: w <= a or L + H >= 800 - mu (b - w), w = waiting + debt + 6 (late - belt still to come in this tick). Z3: kept by each event?"""
import sys,json,model as m,feats as F,cert,roomz3 as Z
from z3 import *
from multiprocessing import Pool
def w(s): return 40*s['wc']+s['dc']+6*(m.late(s)-(1-s['fk']))
def lh(s): return 40*(s['cl']+s['ch'])-s['pl']-s['ph']-(1-s['fl'])-(1-s['fh'])
def fact(s,a,b,mu): return Or(w(s)<=a,lh(s)>=800-78-mu*(b-w(s)))
def q(z):
    a,b,mu,ev,lam=z; s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',30000); T=dict(F.terms(s)); S.add(m.rng(s),m.events(s,t,lam)[ev],fact(s,a,b,mu))
    for d in json.load(open(Z.FACTS))['facts'].values(): S.add(cert.linear(d,T)[0]>=0)
    S.add(Not(fact(t,a,b,mu))); r=S.check(); x=''
    if r==sat: M=S.model(); v=lambda z:F.say([M.eval(z[k],model_completion=True).as_long() for k in m.VARS]); x='w %s>%s LH %s>%s '%tuple(M.eval(g) for g in (w(s),w(t),lh(s),lh(t)))+v(s)
    return z,str(r),x
if __name__=='__main__':
    ev=[e for e in m.events(m.st(''),m.st("'")) if e not in 'PO']
    with Pool(2) as p:
        for a in eval(sys.argv[1]):
            R=[r for r in p.map(q,[(*a,e,5) for e in ev]) if r[1]!='unsat']; print(a,'KEPT' if not R else [r[0][3] for r in R],flush=True); [print('   ',r[0][3],r[2]) for r in R[:3]]
