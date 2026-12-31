# Direct Z3 check, apart from lfp.py: with N 6, A 30, O 32 and the least constants of the other lines (sets5, J left out),
# which visits break N, A or O?  Then: how low must the line of {A,B,C} be before no visit breaks A?
import os,sys,z3
os.environ.update(MORE='e')
from sets5 import *
OPT.update(LC=550,cj=59,xj=0,s=9,we=2,bf=1)
K={'':1075,'a':1029,'ab':918,'c':1009,'ac':963,'abc':852,'e':1055,'N':6,'A':30,'O':32}
S0=state();EV=events(S0,550,ORD);E0,_=excess(S0)
def ask(n,w,K):
  s=z3.Solver();s.set('timeout',60000);s.add(rng(S0)+[z3.Implies(on,e<=4*K[can(x)]) for x,(e,on) in E0.items() if x!='J']+[EV[n][0]])
  e,on=excess(EV[n][1])[0][w];s.add(on,e>4*K[w]);r=s.check();return r,(s.model() if r==z3.sat else None)
bad=[]
for w in 'NAO':
  for n in EV:
    r,m=ask(n,w,K)
    if r!=z3.unsat: bad.append((w,n));print(w,'broken by',n,r,' '.join('%s=%s'%(v,m.eval(S0[v],model_completion=True)) for v in S0) if m else '',flush=True)
print('broken:',bad)
for c in range(840,560,-20):
  k=dict(K,abc=c);r=[n for w,n in bad if w=='A' and ask(n,w,k)[0]!=z3.unsat]
  print('abc',c,'A broken by',r,flush=True)
  if not r: break
