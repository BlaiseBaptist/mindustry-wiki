# Constants of the main lines (C, F, G, FG, pairs, triples, all three = S3), fitted to counterexamples: fitm.py SECONDS SEED OUT S3 [START]
# Assumed at a turn of U: its sources a, d hold at least 121 each and not both are at 7 items or less. V is the mirror image (f <-> g).
import sys,random,time,json,os
import numpy as np
from inv import *
import inv as I
B0=int(os.environ.get('B0','1666'));Z0=int(os.environ.get('Z0','1690'))
S0=state();EV={n:e for n,e in events(S0,1280).items() if n[:2] in('U_','Un') or n in('tick0','lack_c','lack_f','Urest','Uother','Ucant')}
def mk(p):
  L={};k={};B0=p['B0']
  L['F']=((0,40,0),40,0);k['F']=B0;L['G']=((0,0,40),0,40);k['G']=B0;L['C']=((40,0,0),p['Ck'],p['Ck2']);k['C']=B0-p['u']
  L['FG']=((0,40,40),p['q1'],p['q1']);k['FG']=B0-p['q'];L['S3']=((40,40,40),p['s1'],p['s1']);k['S3']=p['S3']
  L['UP']=((40,40,p['pe']),p['px'],p['pz']);L['VP']=((40,p['pe'],40),p['pz'],p['px']);k['UP']=k['VP']=B0-p['pt']
  L['UT']=((p['tm'],p['tm'],p['te']),p['tx'],p['tz']);L['VT']=((p['tm'],p['te'],p['tm']),p['tz'],p['tx']);k['UT']=k['VT']=B0-p['tt']
  return L,k
P0=dict(B0=1620,Ck=40,Ck2=0,u=4,q1=40,q=50,s1=72,S3=1495,pe=10,px=72,pz=18,pt=101,tm=120,te=41,tx=210,tz=74,tt=247,H=148,h=63)
def linez(q,p):
  y=q['y'];o=[q['lag']<=Z0];r=[(q['lag']-Z0)*40];L,k=mk(p)
  for n,(w,al,be) in L.items(): r.append(40*q['lag']-sum(wi*(y[x] if wi>=30 else mn(y[x],y['c']+p['h'],p['H'])) for wi,x in zip(w,'cfg') if wi)+al*q['kU']+be*q['kV']+wait(w,y,q)-40*k[n])
  return r
def linen(X,p): # X: lag,c,f,g,kU,kV
  l,c,f,g,ku,kv=X.T;L,k=mk(p);r=[40*(l-Z0)]
  for n,(w,al,be) in L.items():
    e=40*l+al*ku+be*kv-40*k[n]
    for wi,x,kk in zip(w,(c,f,g),(None,ku,kv)):
      if wi>=30:e=e-wi*x
      elif wi: e=e-wi*np.minimum(np.minimum(x,c+p['h']),p['H'])+(40-wi)*np.maximum(0,kk-x+20)
    r.append(e)
  return np.array(r)
FE=lambda q:[q['lag'],q['y']['c'],q['y']['f'],q['y']['g'],q['kU'],q['kV']]
def job(a):
  n,p,sd=a
  if n=='open':
    q=parts(S0);y=q['y'];s=Solver();s.add(rng(S0)+[q['lag']<=1067+y['c']+y['f']+y['g'],q['lag']<=Z0]);g=mx(*linez(q,p));s.add(g>0)
    if s.check()!=sat:return n,0,None
    m=s.model();lo=m.eval(g).as_long()
    for k in range(5):
      s.push();s.add(g>=2*lo+40)
      if s.check()!=sat: s.pop();break
      m=s.model();lo=m.eval(g).as_long();s.pop()
    v=[m.eval(e,model_completion=True).as_long() for e in FE(q)];return n,lo,([-9999,0,0,0,0,0],v,'')
  c,t=EV[n];q=parts(S0);qt=parts(t);s=Solver();s.set('timeout',15000);s.set('random_seed',sd);y={x:20*S0[x]-S0['p'+x] for x in 'ad'}
  s.add(rng(S0)+[c]+[e<=0 for e in linez(q,p)])
  if n[:2] in('U_','Un','Uc'): s.add([y['a']>=121,y['d']>=121,Or(S0['a']>=8,S0['d']>=8)])
  g=mx(*linez(qt,p));s.push();s.add(g>0);r=s.check()
  if r!=sat: return n,0 if r==unsat else -1,None
  m=s.model();lo=m.eval(g).as_long();s.pop();hi=8000;k=0
  while hi-lo>20 and k<6:
    mid=min((lo+hi)//2,2*lo+40);k+=1;s.push();s.add(g>=mid);r=s.check()
    if r==sat:m=s.model();lo=max(lo+1,m.eval(g).as_long())
    else:hi=mid
    s.pop()
  v=lambda q:[m.eval(e,model_completion=True).as_long() for e in FE(q)]
  return n,lo,(v(q),v(qt),' '.join('%s=%s/%s'%(x,m.eval(S0[x]),m.eval(S0['p'+x])) for x in 'acdfg'))
def score(A,B,p): return np.maximum(0,np.minimum((-linen(A,p)).min(0)+1,linen(B,p).max(0))).sum()
FIX=set(os.environ.get('FIX','S3').split())
BOX=dict(B0=(1590,1670),Ck=(36,42),Ck2=(0,10),u=(0,15),q1=(36,42),q=(20,105),s1=(68,75),pe=(0,29),px=(60,85),pz=(0,40),pt=(70,135),tm=(70,160),te=(30,70),tx=(110,300),tz=(40,140),tt=(200,560),H=(60,250),h=(0,200))
def improve(A,B,p,R,T):
  t0=time.time();cur=score(A,B,p);b=(cur,p);temp=max(20,cur/20)
  while time.time()-t0<T and b[0]>0:
    u=dict(p)
    for _ in range(R.choice([1,1,2,2,3,4])):
      k=R.choice([k for k in u if k not in FIX]);u[k]=max(0,u[k]+R.choice([-1,1])*R.choice([1,1,2,3,5,10]))
    if any(not(a<=u[k]<=b) for k,(a,b) in BOX.items()): continue
    c=score(A,B,u)
    if c<=cur or R.random()<np.exp((cur-c)/temp):p,cur=u,c
    if c<b[0]:b=(c,u)
    temp=max(3,temp*.9995)
  return b
if __name__=='__main__':
  from multiprocessing import Pool
  T,sd,out=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3];p=dict(P0,S3=int(sys.argv[4]));R=random.Random(sd);A=[];B=[];t0=time.time();it=0
  if len(sys.argv)>5:p=dict(json.load(open(sys.argv[5])),S3=int(sys.argv[4]))
  with Pool(2) as pool:
    while time.time()-t0<T:
      it+=1;r=[x for x in pool.map(job,[(n,p,it) for n in ['open']+list(EV)],chunksize=1) if x[1]]
      if not r: print('FOUND',it,'%.0fs'%(time.time()-t0),p,flush=True);json.dump(p,open(out,'w'));break
      for x in r:
        if x[2]:A.append(x[2][0]);B.append(x[2][1])
      if it%5==1 or time.time()-t0>T-10: print(it,'%.0fs'%(time.time()-t0),len(r),'sum %.1f'%(sum(x[1] for x in r)/40),len(A),[(x[0],round(x[1]/40,1)) for x in r][:6],p,flush=True)
      b=improve(np.array(A,float),np.array(B,float),p,R,min(8,2+it/8));p=b[1]
