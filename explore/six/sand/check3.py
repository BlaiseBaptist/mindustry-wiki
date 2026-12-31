# Direct Z3 check of form 3 (sets13), apart from lfp3.py: with N 6, A 30, O 32 and the least constants of the other lines,
# which visits break N, A or O? Then: how low must both lines of {A,B,C} be before no visit breaks A?
import os,z3
os.environ.update(MORE='e ab abd cf cef abde abcdef a c ac ce ae',FUL='- abc abcdef abcde abcdf abcef abcd abce abcf ab a c ac')
from sets13 import *
OPT.update(LC=550,ce=0)
K={(k if k!='-' else ''):int(v) for k,v in (x.rsplit(':',1) for x in "-:1092 e:947 ab:935 abd:725 cf:840 cef:639 abde:470 abcdef:6 a:1046 c:1026 ac:980 ce:844 ae:832 !:1092 !abc:869 !abcdef:298 !abcde:512 !abcdf:497 !abcef:509 !abcd:708 !abce:685 !abcf:708 !ab:935 !a:1046 !c:1026 !ac:980 N:6 A:30 O:32".split())}
S0=state();EV=events(S0,550,ORD);E0,_=excess(S0)
def ask(n,w,K):
  s=z3.Solver();s.set('timeout',40000);s.add(rng(S0)+[z3.Implies(on,e<=12*K[can(x)]) for x,(e,on) in E0.items() if can(x) in K]+[EV[n][0]])
  e,on=excess(EV[n][1])[0][w];s.add(on,e>12*K[w]);r=s.check();return r,(s.model() if r==z3.sat else None)
bad=[]
for w in 'NAO':
  for n in EV:
    r,m=ask(n,w,K)
    if r!=z3.unsat: bad.append((w,n));print(w,'broken by',n,r,' '.join('%s=%s'%(v,m.eval(S0[v],model_completion=True)) for v in S0) if m else '',flush=True)
print('broken:',bad,flush=True)
for c in range(860,600,-20):
  r=[n for w,n in bad if w=='A' and ask(n,w,{**K,'abc':1000,'!abc':c})[0]!=z3.unsat]
  print('!abc',c,'A broken by',r,flush=True)
  if not r: break
