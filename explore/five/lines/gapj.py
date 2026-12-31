"""gapj.py SET.json Y..: suppose coal waits (wc >= 2) only when l h >= 9 and a, r, e hold at least Y (steps) each. Prints E0 and, for each line that can be least below K - 130, the most T - M."""
import sys,json; import join as J, model as m, feats as F, cert
from z3 import *
L,K,s,t,M,tot,least,facts,opt=J.L,J.K,J.s,J.t,J.M,J.tot,J.least,J.facts,J.opt
import io,contextlib
def val(*a):
    b=io.StringIO()
    with contextlib.redirect_stdout(b): opt(*a)
    q=b.getvalue().split('\n'); return q[0].split()[-1],q[1:3]
for Y in map(int,sys.argv[2:]):
    jam=lambda s:Implies(s['wc']>=2,And(s['n']==3,s['cl']>=9,s['ch']>=9,*[40*s['c'+x]-s['p'+x]>=Y for x in 'are']))
    e0=-int(val(facts(s)+[jam(s),jam(t),s['wc']==5,m.rng(s),m.rng(t),m.events(s,t,5)['tick'],tot(t)<tot(s)+5]+least(M,t),M,M-tot(t),3000,'',t)[0]); print('Y',Y,'E0',e0)
    for k in [k for k in L if k!='K']:
        T=dict(F.terms(s)); a,q=cert.linear(L[k],T); v,st=val(facts(s)+[jam(s),m.rng(s)]+least(M,s)+[M<K-130,q*(M+1)>a],M,tot(s)-M,3000,'',s); print('   %-3s %s'%(k,v),st[0][:215] if int(v)>-3000 else '')
