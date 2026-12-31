# Finds one line w.f >= C on the levels of A and D (small whole weights) that holds in the states src3.cpp reaches, is kept by every event
# of a full print, and gives at U's turn: both at least 121, together (cut at 159) at least 281. Z3 breaks, an integer program repairs.
import sys,itertools,time,random
import numpy as np
from scipy.optimize import milp,LinearConstraint,Bounds
from inv import *
from multiprocessing import Pool
S0=state();EV={n:e for n,e in events(S0,9999).items() if n.startswith('tick') or n in('work_a','work_d','coal_a','coal_d','Pno','P_d','P_a','P_L','Osend','Owait','Urest','Uother','Unone','Unone0') or n in('U_ac','U_dc','U_ad','U_da','U_ca','U_cd')}
CUTS=[121,141,159,180]
def feats(s):
  q=parts(s);y=q['y'];o=[]
  for x in 'ad': o+=[mn(y[x],c) for c in CUTS]+[y[x]]
  o+=[mn(q['v'],10),mn(q['v'],20),q['v'],q['U'],mn(q['U'],2)]
  o+=[If(And(s['t']==t,(s['a']==10)==bool(a),(s['d']==10)==bool(d)),1,0) for t in range(3) for a in(0,1) for d in(0,1)]
  o+=[mn(20*s['P'],60)] if 0 else []
  return o
NF=2*(len(CUTS)+1)+5+12
def F(s,w): return Sum([int(wi)*f for wi,f in zip(w,feats(s)) if wi])
def pre(s): q=parts(s);y=q['y'];return [*rng(s),q['pi']>=40,y['a']>=60,y['d']>=60]
def val(m,s): return [m.eval(f if not isinstance(f,int) else IntVal(f),model_completion=True).as_long() for f in feats(s)]
def cex(a):
  n,w,C,sd=a;s=Solver();s.set('random_seed',sd);s.set('timeout',20000);S=S0
  if n=='need':
    y=parts(S)['y'];y={x:20*S[x]-S['p'+x] for x in 'ad'};s.add(pre(S)+[S['mU']==0,S['fU']==0,F(S,w)>=C,Or(y['a']<121,y['d']<121,And(S['a']<=7,S['d']<=7))]);r=s.check()
    return n,(val(s.model(),S0) if r==sat else None if r==unsat else 'x'),None
  c,t=EV[n];s.add(pre(S)+[c,F(S,w)>=C]);
  for d in(20,5,0):
    s.push();s.add(F(t,w)<C-d);r=s.check()
    if r==sat: m=s.model();return n,val(m,S0),val(m,t)
    s.pop()
  return n,None if r==unsat else 'x',None
def reach():
  R=[]
  for l in open('/opt/w/reach.txt'):
    a,pa,d,pd,P,t,m,b,f=map(int,l.split());R.append((a,pa,d,pd,P,t,m,b,f))
  o=[]
  for a,pa,d,pd,P,t,m,b,f in R:
    ya=20*a-pa-(1-(f&1));yd=20*d-pd-(1-(f>>1&1));ph=(10 if b else 0) if f&16 else (20 if b else 10);v=min(20*P+ph,20 if f&4 else 40);U=m+(f>>3&1)
    r=[]
    for y in(ya,yd): r+=[min(y,c) for c in CUTS]+[y]
    r+=[min(v,10),min(v,20),v,U,min(U,2)];r+=[int((t,a==10,d==10)==(T,A,D)) for T in range(3) for A in(False,True) for D in(False,True)]
    o.append(r)
  return np.array(o,float)
def main(T,sd):
  R=np.unique(reach(),axis=0);print('reached',len(R));hard=[];soft=[];t0=time.time();it=0
  WM=np.array([6]*(2*(len(CUTS)+1))+[6,6,6,30,30]+[90]*12);BIG=6000
  with Pool(4) as pool:
    while time.time()-t0<T:
      it+=1;K=len(soft);nv=NF+1+K;A=[];lo=[];hi=[]
      # R w - C >= 0
      A0=np.zeros((len(R),nv));A0[:,:NF]=R;A0[:,NF]=-1;A.append(A0);lo+=[0]*len(R);hi+=[np.inf]*len(R)
      for h in hard: r=np.zeros((1,nv));r[0,:NF]=h;r[0,NF]=-1;A.append(r);lo.append(-np.inf);hi.append(-1)
      for i,(p,q) in enumerate(soft):
        r=np.zeros((1,nv));r[0,:NF]=p;r[0,NF]=-1;r[0,NF+1+i]=-BIG;A.append(r);lo.append(-np.inf);hi.append(-1)   # z=1: nothing; z=0: p excluded
        r=np.zeros((1,nv));r[0,:NF]=q;r[0,NF]=-1;r[0,NF+1+i]=-BIG;A.append(r);lo.append(-BIG);hi.append(np.inf)   # z=1: q holds
      c=np.concatenate([np.array([3]*(2*(len(CUTS)+1))+[2]*5+[.3]*12),[0],np.zeros(K)])
      res=milp(c,constraints=LinearConstraint(np.vstack(A),lo,hi),integrality=np.ones(nv),bounds=Bounds(np.zeros(nv),np.concatenate([WM,[5000],np.ones(K)])),options=dict(time_limit=60,mip_rel_gap=.3))
      if res.x is None: print('no line of this kind',res.message,'after',it,len(soft));return
      w=np.round(res.x[:NF]).astype(int);C=int(round(res.x[NF]));new=0
      for n,p,q in pool.imap_unordered(cex,[(n,w,C,it) for n in ['need']+list(EV)]):
        if p is None: continue
        if p=='x': print('unknown',n);continue
        new+=1
        if q is None: hard.append(p)
        else: soft.append((p,q))
      if it%10==0 or not new: print(it,'%.0fs'%(time.time()-t0),'new',new,'w',w.tolist(),C,flush=True)
      if not new: print('FOUND');return
if __name__=='__main__': main(int(sys.argv[1]),0)
