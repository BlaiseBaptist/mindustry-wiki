"""join.py SET.json: can the coal lines serve as the credit c = K - M of the sand laws (M: least coal line)? T = coal in the print, on the belt, waiting, due.
E0: the least T - M right after coal is thrown away (so count: lag - D <= T - E0 - (K-1025)). Then the most T - M where M < K - 130. Needed: most + 109 <= E0."""
import sys,cert,feats as F,model as m
from z3 import *
f=sys.argv[1]; L,FA,_=cert.load(f); K=int(L['K']['1']); s,t=m.st(''),m.st("'")
def tot(s): return Sum([40*s['c'+x]-s['p'+x] for x in m.X])+40*s['n']+40*s['wc']+s['dc']
def opt(cons,M,obj,big,name,show,tm=25):   # M <= every line; M integer
    o=Solver(); o.set('timeout',tm*1000); o.add(*cons); lo=None; hi=big; at=None
    base=-3000
    while hi-base>1:
        mid=(hi+base)//2; o.push(); o.add(obj>=mid); r=o.check()
        if r==sat: mo=o.model(); at=mo; base=mo.eval(obj).as_long()
        elif r==unsat: hi=mid
        else: print('unknown',mid); hi=mid
        o.pop()
    print(name,base); 
    if at is not None: print('  ',F.say([at.eval(show[k],model_completion=True).as_long() for k in m.VARS]),'M',at.eval(M)); T=dict(F.terms(show)); print('  ',' '.join('%s=%.0f'%(k,at.eval(cert.linear(d,T)[0]).as_long()/cert.linear(d,T)[1]) for k,d in L.items()))
M=Int('M')
def facts(s): T=dict(F.terms(s)); return [cert.linear(d,T)[0]>=0 for d in FA.values()]
def least(M,s):   # M = floor of the least line
    T=dict(F.terms(s)); c=[]; e=[]
    for d in L.values(): a,q=cert.linear(d,T); c.append(q*M<=a); e.append(q*(M+1)>a)
    return c+[Or(e)]
# loss: a tick in which the coal that comes doesn't stay: total after < total before + 5
if __name__=='__main__':
    opt(facts(s)+[m.rng(s),m.rng(t),m.events(s,t,5)['tick'],tot(t)<tot(s)+5]+least(M,t),M,M-tot(t),3000,'most M - T right after coal is lost (E0 = minus this)',t)
    opt(facts(s)+[m.rng(s)]+least(M,s)+[M<K-130],M,tot(s)-M,3000,'most T - M where M < K - 130',s)
    for k in [k for k in L if k!='K']:
        T=dict(F.terms(s)); a,q=cert.linear(L[k],T)
        opt(facts(s)+[m.rng(s)]+least(M,s)+[M<K-130,q*(M+1)>a],M,tot(s)-M,3000,'  with '+k+' least:',s)
