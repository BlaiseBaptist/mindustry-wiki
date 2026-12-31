# The coal of two(), one block at a time, for Z3, and the lines that keep it. A coal is 40 steps, y_x = 40 coals - steps done (- 1 before the visit).
# Coal comes in at the gate: C first, then A and B by turns. U between a, c, d, f and V between b, c, e, g as for the sand.
# Sand may stop any smelter at any time while lag <= LS. Goal: a smelter lacks coal only while lag <= LC.
# least(): the smallest constants of the lines by iteration.
import sys,time,os
from z3 import *
from multiprocessing import Pool
N='abcdefg';F=['f'+x for x in N]+['fU','fV'];V=list(N)+['p'+x for x in N]+['r','w','ds','kU','mU','kV','mV','lag']+F
LS=int(os.environ.get('LS','1630'));LC=int(os.environ.get('LC','1400'));CAP=int(os.environ.get('CAP','200'))
def mx(*a):
  r=a[0]
  for x in a[1:]: r=If(r>=x,r,x)
  return r
def mn(*a):
  r=a[0]
  for x in a[1:]: r=If(r<=x,r,x)
  return r
S0={v:Int(v) for v in V};R=dict(r=(0,1),w=(0,5),ds=(0,39),kU=(1,11),mU=(0,4),kV=(1,11),mV=(0,4),lag=(0,LS+7))
for x in N:R[x]=(0,10);R['p'+x]=(0,39)
for f in F:R[f]=(0,1)
def rng(s): return [c for v,(a,b) in R.items() for c in (s[v]>=a,s[v]<=b)]+[Implies(s[x]<1,s['p'+x]==0) for x in N]+[Implies(s['w']==5,s['ds']==0)]
def up(s,**k): r=dict(s);r.update(k);return r
def parts(s):
  y={x:40*s[x]-s['p'+x]-(1-s['f'+x]) for x in N};un=Sum([1-s['f'+x] for x in N])
  return dict(y=y,S=Sum([y[x] for x in N]),lag=s['lag']-un,kU=s['kU']-1+s['fU'],kV=s['kV']-1+s['fV'],ds=s['ds']+40*s['w'],r=s['r'],**{'f'+x:s['f'+x] for x in N})
def events(s):
  g=lambda k:s[k];ev={};one=IntVal(1);z={f:IntVal(0) for f in F};lam=Int('lam');full=And(g('a')==10,g('b')==10,g('c')==10)
  # a tick: the credit grows by lam; an item comes when it is due (or earlier); then what waits goes in, one after another (ev 'gate_')
  done=And([g(f)==1 for f in F]+[lam>=0,lam<=7,Or(g('w')==0,full)])
  due=g('ds')+lam>=40;w1=mn(IntVal(5),g('w')+1)
  ev['tick0']=(And(done,g('w')<5),up(s,w=If(due,w1,g('w')),ds=If(And(due,w1>=5),0,If(due,g('ds')+lam-40,g('ds')+lam)),lag=g('lag')+lam,**z))
  ev['tick1']=(done,up(s,w=w1,ds=If(w1>=5,0,If(due,g('ds')+lam-40,0)),lag=g('lag')+lam,**z))
  ev['tick5']=(And(done,g('w')==5),up(s,ds=IntVal(0),lag=g('lag')+lam,**z))
  # r: 1 if A is next where both have room; it turns whenever both had room
  ev['gate_c']=(And(g('w')>=1,g('c')<10),up(s,w=g('w')-1,c=g('c')+1))
  ev['gate_a']=(And(g('w')>=1,g('c')==10,g('a')<10,Or(g('b')==10,g('r')==1)),up(s,w=g('w')-1,a=g('a')+1,r=If(g('b')<10,IntVal(0),g('r'))))
  ev['gate_b']=(And(g('w')>=1,g('c')==10,g('b')<10,Or(g('a')==10,g('r')==0)),up(s,w=g('w')-1,b=g('b')+1,r=If(g('a')<10,IntVal(1),g('r'))))
  for x in N:
    nd=And(g('f'+x)==0,Or(g('w')==0,full));f={'f'+x:one};fin=g('p'+x)==39
    ev['work_'+x]=(And(nd,g(x)>=1),up(s,**f,**{x:If(fin,g(x)-1,g(x)),'p'+x:If(fin,0,g('p'+x)+1)},lag=g('lag')-1))
    ev['sand_'+x]=(And(nd,g(x)>=1,g('lag')<=LS),up(s,**f));ev['lack_'+x]=(And(nd,g(x)<1),up(s,**f))
  for u,W in(('U','acdf'),('V','bceg')):
    nd=And(g('f'+u)==0,Or(g('w')==0,full));t={'f'+u:one};K=g('k'+u);M=g('m'+u);k='k'+u;m='m'+u
    hi=mx(*[g(x) for x in W]);lo=mn(*[g(x) for x in W]);can=Or([And(g(x)>=1,g(y)<10) for x in W for y in W if x!=y]);none=Or(Not(can),hi==lo)
    ev[u+'rest']=(And(nd,K>1),up(s,**t,**{k:K-1,m:mx(IntVal(0),M-1)}));ev[u+'other']=(And(nd,K>1,M==0),up(s,**t,**{k:K-1,m:IntVal(4)}))
    ev[u+'none']=(And(nd,M==0,none),up(s,**t,**{k:IntVal(11),m:IntVal(4)}));ev[u+'none0']=(And(nd,M==0,none),up(s,**t,**{k:IntVal(11),m:IntVal(0)}))
    ev[u+'cant']=(And(nd,M>0,Not(can)),up(s,**t,**{k:IntVal(11),m:M-1}))
    for x in W:
      for y in W:
        if x!=y: ev[u+'_'+x+y]=(And(nd,M==0,can,Not(none),g(x)==hi,g(y)==lo),up(s,**t,**{k:IntVal(11),m:IntVal(4),x:g(x)-1,y:g(y)+1}))
  return ev
EV=events(S0)
# name: ((a, b, c, d, e, f, g), clock of U, clock of V); lag - sum w y (cut at CAP) + clocks <= constant. Mirrors (U <-> V) are added.
CC=int(os.environ.get('CC','360'))
# weights and clocks in quarters; h: how much of the credit at the gate counts (2 all, 1 half and the turn of the gate, 0 none)
LINES=eval(os.environ.get('LINES','{}')) or {'ACDFEG':((10,0,10,10,10,10,10),0,36,1),'ACDFBE':((10,10,10,10,10,10,0),0,36,2),'ACDFE':((12,0,12,12,12,12,0),0,42,1),'ACDFB':((12,12,12,12,0,12,0),0,42,2),'ACDF':((16,0,16,16,0,16,0),0,54,1),'ADF':((28,0,0,28,0,28,0),100,0,0),'DF':((0,0,0,16,0,16,0),56,0,0),'AD':((16,0,0,16,0,0,0),56,0,0),'D':((0,0,0,12,0,0,0),40,0,0),'A':((12,0,0,0,0,0,0),40,0,0),'C':((0,0,12,0,0,0,0),4,4,2)}
SW=dict(D='F',AD='AF',CD='CF')
CP=eval(os.environ.get('CP','{}'))
def allof(L):
  o={}
  for n,(w,p,q,h) in L.items():
    a,b,c,d,e,f,g=w
    for k,(ww,pp,qq,m) in {n:(w,p,q,0),n+'v':((b,a,c,e,d,g,f),q,p,1),n+'x':((a,b,c,f,g,d,e),p,q,0),n+'xv':((b,a,c,g,f,e,d),q,p,1)}.items():
      if all(v[:3]!=(ww,pp,qq) for v in o.values()): o[k]=(ww,pp,qq,n,h,m)
  return o
AL=allof(LINES)
def line(q,n):
  w,p,r,_,h,m=AL[n];W=max(w);t=q['r'] if not m else 1-q['r']
  return 4*q['lag']+4*Sum([1-q['f'+x] for k,x in zip(w,N) if not k])-Sum([k*(mn(q['y'][x],IntVal(CP[n[:-1] if 0 else AL[n][3]])) if AL[n][3] in CP and x!='c' else q['y'][x]) for k,x in zip(w,N) if k])+p*q['kU']+r*q['kV']-(W*q['ds'] if h==2 else W//2*(q['ds']+40*t) if h==1 else 0)
def count(s,q): return q['lag']<=q['S']+40*s['w']+s['ds']
def pre(k):
  q=parts(S0);return rng(S0)+[q['lag']<=LS,count(S0,q)]+[line(q,n)<=k[AL[n][3]] for n in AL]
def top(a):
  n,l,k=a;s=Solver();s.set('timeout',40000);c,t=EV[n];s.add(pre(k)+[c]);qt=parts(t)
  if l=='count': s.add(qt['lag']<=LS,Not(count(t,qt)));r=s.check();return l,None if r==unsat else 1,n,'' if r==unsat else show(s.model())
  if l=='lack': s.add(S0['lag']>LC);r=s.check();return l,None if r==unsat else 1,n,'' if r==unsat else show(s.model())
  s.add(qt['lag']<=LS);e=line(qt,l);b=k[AL[l][3]];s.push();s.add(e>b);r=s.check()
  if r!=sat: return l,b,n,'' if r==unsat else '?'
  m=s.model();lo=m.eval(e).as_long();s.pop();st=32;hi=None
  while hi is None or hi>lo:
    mid=lo+st if hi is None else (lo+hi+1)//2;s.push();s.add(e>=mid);r=s.check()
    if r==sat: m=s.model();lo=m.eval(e).as_long();st*=2
    else: hi=mid-1
    s.pop()
  return l,hi,n,show(m)
def show(m): return ' '.join('%s%s/%s%s'%(x,m.eval(S0[x]),m.eval(S0['p'+x]),'' if m.eval(S0['f'+x]).as_long() else '*') for x in N)+' '+' '.join('%s%s'%(v,m.eval(S0[v])) for v in('r','w','ds','kU','mU','kV','mV','lag','fU','fV'))
if __name__=='__main__':
  verb=int(os.environ.get('VERB','0'));k={n:int(os.environ.get('K0','0')) for n in LINES};
  for n,(w,p,q,h) in LINES.items(): k[n]=max(k[n],11*(p+q))
  t0=time.time();last={};lim=float(os.environ.get('STOP','7200'))
  with Pool(4) as pool:
    for it in range(60):
      new=dict(k)
      for l,v,n,x in pool.imap_unordered(top,[(n,l,k) for n in EV for l in AL if AL[l][3]==l],chunksize=2):
        if x=='?': print('unknown',n,l)
        if v>new[l]: new[l]=v;last[l]=(n,x)
      if it>14: new={l:v+3*(v-k[l]) if 0<v-k[l]<48 else v for l,v in new.items()} # small steps in a row: jump
      if verb: print(it,'%.0fs'%(time.time()-t0),{l:v//4 for l,v in new.items()},flush=True)
      if new==k or max(new.values())>lim or time.time()-t0>float(os.environ.get('MAXT','100')): break
      k=new
    ok=new==k;k=new;print('closed' if ok else 'NOT closed',{l:v/4 for l,v in k.items()})
    if os.environ.get('WHY'):
      for l,x in last.items(): print('  ',l,*x)
    if ok:
      for l,v,n,x in pool.imap_unordered(top,[(n,'count',k) for n in EV]+[(n,'lack',k) for n in EV if n[:4]=='lack']):
        if v: print('  fails',l,n,x)
