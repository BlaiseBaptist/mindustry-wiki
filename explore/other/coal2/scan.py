"""scan.py THETA LIM NAMES VAR=v1,v2,... [VAR=...]: which events break the named lines of settle.py, for each choice of constants (all other lines are assumed before the event)"""
import sys,os,itertools,subprocess
from concurrent.futures import ThreadPoolExecutor
th,lim,names=sys.argv[1:4]; V=[(a.split('=')[0],a.split('=')[1].split(',')) for a in sys.argv[4:]]
CODE='''
import sys; sys.argv=['settle.py',%r,%r]
import settle as S,rules as r
from z3 import *
s,t=r.st(''),r.st('_'); I=S.inv(s); J=dict(S.inv(t)); Q=SolverFor('QF_LIA'); Q.set('timeout',4000); Q.add(r.rng(s),r.rng(t),*[g for _,g in I]); ev=r.events(s,t); out=[]
for n in %r.split(','):
    Q.push(); Q.add(Not(J[n])); b=[]
    for e,g in ev.items():
        Q.push(); Q.add(g); q=Q.check(); b+=[e+('?' if q!=unsat else '')[:q==unknown]] if q!=unsat else []; Q.pop()
    Q.pop(); out.append(n+': '+(' '.join(b) or 'KEPT'))
print(' | '.join(out))
'''
def go(c):
    e=dict(os.environ,**{k:v for (k,_),v in zip(V,c)}); p=subprocess.run([sys.executable,'-c',CODE%(th,lim,names)],env=e,capture_output=True,text=True); return ' '.join('%s=%s'%(k,v) for (k,_),v in zip(V,c))+'  '+(p.stdout.strip() or p.stderr[-300:])
with ThreadPoolExecutor(4) as p:
    for x in p.map(go,itertools.product(*[v for _,v in V])): print(x,flush=True)
