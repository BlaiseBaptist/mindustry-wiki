# Lines for the sources of an unloader in a full print, fitted to counterexamples: fit.py ad|be SECONDS SEED OUT [START]
# ad: a and d behind P (turn d, a, L).  be: b and e behind Q (e first), behind L, behind P.
# Three lines (weights x-30/30+x, 30/30, 30+x/30-x), each with its own caps, clock weight, phase table and constant.
# Z3 looks for the state that breaks them; numbers are changed until all states found so far are kept; again.
import sys,random,time,json,os
import numpy as np
from inv import *
S0=state();EV0=events(S0,9999)
SETS=dict(ad=dict(p=('a','d'),u='U',ev=['tick0','tick1','work_a','work_d','P_d','P_a','P_L','Pno','Osend','Owait','U_ac','U_dc','U_ad','U_da','U_ca','U_cd','Urest','Uother','Unone','Unone0']),
          be=dict(p=('b','e'),u='V',ev=['tick0','tick1','work_b','work_e','P_d','P_a','P_L','Pno','Osend','Owait','Lsend','Lwait','Q_e','Q_b','Qno','V_bc','V_ec','V_be','V_eb','V_cb','V_ce','Vrest','Vother','Vnone','Vnone0','work_a','work_d','U_ac','U_dc']))
NW=['wa','ca','wd','cd','wv','wu','wq','wl','C']+['f%d'%i for i in range(12)]
CP,CL=30,2
def feat_z3(s,which):
  q=parts(s);y=q['y'];a,d=SETS[which]['p'];ph=4*s['t']+2*If(s['a']==10,1,0)+If(s['d']==10,1,0)
  return dict(a=y[a],d=y[d],v=mn(q['v'],If(s['fP']==1,20,CP)),u=q[SETS[which]['u']],q=mn(q['vq'],If(s['fQ']==1,20,CP)),l=mn(s['L'],CL),ph=ph)
def line_z3(f,w,which):
  r=w['wa']*mn(f['a'],w['ca'])+w['wd']*mn(f['d'],w['cd'])+w['wv']*f['v']+w['wu']*f['u']-w['C']
  if which=='be': r=r+w['wq']*f['q']+w['wl']*f['l']
  t=IntVal(w['f11'])
  for i in range(11): t=If(f['ph']==i,w['f%d'%i],t)
  return r+t
FK=['a','d','v','u','q','l','ph']
def line_np(F,w,which):
  r=w['wa']*np.minimum(F[:,0],w['ca'])+w['wd']*np.minimum(F[:,1],w['cd'])+w['wv']*F[:,2]+w['wu']*F[:,3]-w['C']+np.array([w['f%d'%i] for i in range(12)])[F[:,6].astype(int)]
  if which=='be': r=r+w['wq']*F[:,4]+w['wl']*F[:,5]
  return r
def need(s,which):
  y={x:20*s[x]-s['p'+x] for x in N};a,d=SETS[which]['p'];u=SETS[which]['u'];e=mx(121-y[a],121-y[d],If(And(s[a]<=7,s[d]<=7),281-y[a]-y[d],0))
  return And(s['m'+u]==0,s['f'+u]==0),30*e
def starts(which): # entries to `full`
  s=S0;q=parts(s)
  if which=='ad': return And(s['a']+s['d']>=19,s['L']==10,s['P']>=1)
  return And(s['a']+s['d']>=19,s['L']==10,s['P']>=1,s['Q']==10,q['y']['b']+q['y']['e']+4*q['V']>=304)
def solve_job(a):
  which,n,W,sd=a;s=Solver();s.set('timeout',20000);s.set('random_seed',sd);f=feat_z3(S0,which);q=parts(S0);s.add(rng(S0)+[q['pi']>=40]);pre=[line_z3(f,w,which)>=0 for w in W]
  ex=[q['y'][x]>=60 for x in SETS[which]['p']]
  if n=='need': c,e=need(S0,which);s.add(pre+ex+[c]);g=e;t=None
  elif n=='start': s.add(starts(which));t=S0
  else: c,t=EV0[n];s.add(pre+ex+[c])
  if t is not None: ft=feat_z3(t,which);g=-mn(*[line_z3(ft,w,which) for w in W])
  s.push();s.add(g>0);r=s.check()
  if r!=sat: return n,(0 if r==unsat else -1),None
  m=s.model();lo=m.eval(g).as_long();s.pop();hi=20000;k=0
  while hi-lo>10 and k<7: # a large break teaches more
    mid=min((lo+hi)//2,lo*2+20);k+=1;s.push();s.add(g>=mid);r=s.check()
    if r==sat: m=s.model();lo=max(lo+1,m.eval(g).as_long())
    else: hi=mid
    s.pop()
  val=lambda f:[m.eval(f[x],model_completion=True).as_long() for x in FK]
  return n,lo,(None if n=='start' else val(f),val(ft) if t is not None else None,lo if n=='need' else 0,' '.join('%s=%s'%(v,m.eval(S0[v],model_completion=True)) for v in V if v[0]!='f' or v=='f')+' unv:'+''.join(v[1] for v in F if m.eval(S0[v],model_completion=True).as_long()==0))
class Pool_:
  def __init__(s): s.A=[];s.B=[];s.n=[]
  def add(s,c): s.A.append(c[0] or [0]*7);s.B.append(c[1] or [0]*7);s.n.append((c[0] is not None,c[1] is not None,c[2]))
  def fix(s): s.a=np.array(s.A,float);s.b=np.array(s.B,float);s.hp=np.array([x[0] for x in s.n]);s.hb=np.array([x[1] for x in s.n]);s.nd=np.array([x[2] for x in s.n],float)
  def score(s,W,which):
    pre=np.min([line_np(s.a,w,which) for w in W],axis=0)+1;pre=np.where(s.hp,pre,1e9)
    post=np.max([-line_np(s.b,w,which) for w in W],axis=0);post=np.where(s.hb,post,s.nd)
    return np.maximum(0,np.minimum(pre,post)).sum()
LIM=dict(ca=205,cd=205,wv=60,wu=300,wq=60,wl=1200,C=99999)
STEP=dict(ca=(1,2,5,10),cd=(1,2,5,10),wv=(1,2,5),wu=(1,2,5,10),wq=(1,2,5),wl=(10,50,100),C=(5,10,20,50,100))
def improve(P,W,which,R,T):
  t0=time.time();cur=P.score(W,which);best=(cur,W);temp=max(5,cur/20)
  while time.time()-t0<T and best[0]>0:
    U=[dict(w) for w in W]
    for _ in range(R.choice([1,1,2,3,4])):
      w=R.choice(U);k=R.choice(NW)
      if which=='ad' and k in('wq','wl'): continue
      if k in('wa','wd'):
        d=R.choice([-1,1]);w['wa']+=d;w['wd']-=d
        if min(w['wa'],w['wd'])<0: w['wa']-=d;w['wd']+=d
      else:
        w[k]+=R.choice([-1,1])*R.choice(STEP.get(k,(5,10,20,50,100)))
        if R.random()<.3 and k[0]=='f':
          for j in range(12):
            if R.random()<.4: w['f%d'%j]+=R.choice([-20,20])
        if w[k]<0 or w[k]>LIM.get(k,3000):w[k]=max(0,min(w[k],LIM.get(k,3000)))
    c=P.score(U,which)
    if c<=cur or R.random()<np.exp((cur-c)/temp): W,cur=U,c
    if c<best[0]:best=(c,U)
    temp=max(.5,temp*.9997)
  return best
def init(which):
  def L(x,phi): return dict(wa=30-x,ca=190,wd=30+x,cd=190,wv=20,wu=120+abs(x)*4,wq=30 if which=='be' else 0,wl=200 if which=='be' else 0,C=9600 if which=='ad' else 10200,**{'f%d'%i:phi[i//4] for i in range(12)})
  return [L(-5,(400,300,0)),L(0,(400,200,0)),L(5,(400,100,0))]
def main(which,T,sd,out,start=None):
  from multiprocessing import Pool
  R=random.Random(sd);W=json.load(open(start))['W'] if start else init(which);P=Pool_();t0=time.time();it=0;EV=['need','start']+SETS[which]['ev']
  if os.path.exists(out+'.pool'):
    for c in json.load(open(out+'.pool')): P.add(c)
  raw=json.load(open(out+'.pool')) if os.path.exists(out+'.pool') else []
  with Pool(2) as pool:
    while time.time()-t0<T:
      it+=1;r=pool.map(solve_job,[(which,n,W,it) for n in EV],chunksize=1);bad=[x for x in r if x[1]]
      if not bad:
        print('FOUND',it,'%.0fs'%(time.time()-t0),json.dumps(W),flush=True);json.dump(dict(W=W),open(out,'w'));return
      for x in bad:
        if x[2]: P.add(x[2]);raw.append(x[2])
      P.fix();s0=P.score(W,which);b=improve(P,W,which,R,min(20,3+len(raw)/40))
      if it%5==0: print(it,'%.0fs'%(time.time()-t0),'breaks',len(bad),'sum %.1f'%(sum(x[1] for x in bad)/30),'pool',len(raw),'fit %.1f'%(b[0]/30),flush=True)
      W=b[1]
      json.dump(dict(W=W),open(out+'.last','w'));json.dump(raw,open(out+'.pool','w'))
if __name__=='__main__': main(sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4],*(sys.argv[5:6]))
