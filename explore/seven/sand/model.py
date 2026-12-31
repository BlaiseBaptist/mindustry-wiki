# The sand of two(), one block at a time, for Z3. After keeps2.py of claude/bend2-other 3c545d1.
# Smelters a..g, n sand and p steps done of the craft; coal may stop any smelter while `lag` is at most LC.
# o: the conveyor outside with ws items waiting and ds of the next one due; P (turn t) gives to d, a, L; L sends to Q; Q gives e, then b.
# U between a, c, d, f and V between b, c, e, g: a turn for sand at least every 11 visits (FiveTurns), rest 4 after a move.
from z3 import *
N='abcdefg'; F=['f'+x for x in N]+['fU','fV','fP','fO','fL','fQ']
V=list(N)+['p'+x for x in N]+['o','ws','ds','bo','P','t','L','bl','Q','kU','mU','kV','mV','lag']+F
def mx(*a):
  r=a[0]
  for x in a[1:]: r=If(r>=x,r,x)
  return r
def mn(*a):
  r=a[0]
  for x in a[1:]: r=If(r<=x,r,x)
  return r
def state(t=''): return {v:Int(v+t) for v in V}
R=dict(o=(0,10),ws=(0,5),ds=(0,19),bo=(0,1),P=(0,10),t=(0,2),L=(0,10),bl=(0,1),Q=(0,10),kU=(1,11),mU=(0,4),kV=(1,11),mV=(0,4))
for x in N: R[x]=(0,10);R['p'+x]=(0,39)
for f in F: R[f]=(0,1)
def rng(s): return [c for v,(a,b) in R.items() for c in (s[v]>=a,s[v]<=b)]+[Implies(s[x]<2,s['p'+x]==0) for x in N]+[Implies(s['ws']==5,s['ds']==0),Implies(s['ws']>=1,Or(s['o']==10,And(s['o']==9,s['fO']==1)))]
def up(s,**k): r=dict(s);r.update(k);return r
RATE=7
def events(s,LC,order=('d','a','L')):
  I=IntVal;g=lambda k:s[k];ev={};one=I(1)
  lam=Int('lam');due=g('ds')+lam>=20;z={f:I(0) for f in F}
  for k,(w,d) in enumerate([(If(due,g('ws')+1,g('ws')),If(due,g('ds')+lam-20,g('ds')+lam)),(g('ws')+1,If(due,g('ds')+lam-20,0))]):
    kk=mn(w,10-g('o'));w2=w-kk
    ev['tick%d'%k]=(And([g(f)==1 for f in F]+[lam>=0,lam<=RATE]),up(s,o=g('o')+kk,ws=mn(I(5),w2),ds=If(w2>=5,0,d),lag=g('lag')+lam,**z))
  for x in N:
    nd=g('f'+x)==0;f={'f'+x:one};fin=g('p'+x)==39
    ev['work_'+x]=(And(nd,g(x)>=2),up(s,**f,**{x:If(fin,g(x)-2,g(x)),'p'+x:If(fin,0,g('p'+x)+1)},lag=g('lag')-1))
    ev['coal_'+x]=(And(nd,g(x)>=2,g('lag')<=LC),up(s,**f)); ev['lack_'+x]=(And(nd,g(x)<2),up(s,**f))
  for u,W in(('U','acdf'),('V','bceg')):
    nd=g('f'+u)==0;t={'f'+u:one};K=g('k'+u);M=g('m'+u);k='k'+u;m='m'+u
    hi=mx(*[g(x) for x in W]);lo=mn(*[g(x) for x in W]);can=Or([And(g(x)>=1,g(y)<10) for x in W for y in W if x!=y]);none=Or(Not(can),hi==lo)
    ev[u+'rest']=(And(nd,K>1),up(s,**t,**{k:K-1,m:mx(I(0),M-1)}));ev[u+'other']=(And(nd,K>1,M==0),up(s,**t,**{k:K-1,m:I(4)}))
    ev[u+'none']=(And(nd,M==0,none),up(s,**t,**{k:I(11),m:I(4)}));ev[u+'none0']=(And(nd,M==0,none),up(s,**t,**{k:I(11),m:I(0)}))
    ev[u+'cant']=(And(nd,M>0,Not(can)),up(s,**t,**{k:I(11),m:M-1}))
    for x in W:
      for y in W:
        if x!=y: ev[u+'_'+x+y]=(And(nd,M==0,can,Not(none),g(x)==hi,g(y)==lo),up(s,**t,**{k:I(11),m:I(4),x:g(x)-1,y:g(y)+1}))
  # P: the first with room after the one served last; t is the place in `order` that is next
  nd=g('fP')==0;P=g('P');room=[g(x)<10 for x in order]
  ev['Pno']=(And(nd,Or(P==0,Not(Or(room)))),up(s,fP=one))
  for i,x in enumerate(order):
    fst=Or([And(g('t')==t,room[i],*[Not(room[(t+j)%3]) for j in range((i-t)%3)]) for t in range(3)])
    ev['P_'+x]=(And(nd,P>=1,fst),up(s,fP=one,P=P-1,t=I((i+1)%3),**{x:g(x)+1}))
  Q=g('Q');nd=g('fQ')==0
  ev['Q_e']=(And(nd,Q>=1,g('e')<10),up(s,fQ=one,Q=Q-1,e=g('e')+1));ev['Q_b']=(And(nd,Q>=1,g('e')==10,g('b')<10),up(s,fQ=one,Q=Q-1,b=g('b')+1))
  ev['Qno']=(And(nd,Or(Q==0,And(g('e')==10,g('b')==10))),up(s,fQ=one))
  for n,b,frm,to in(('O','bo','o','P'),('L','bl','L','Q')):
    nd=g('f'+n)==0;mv=And(g(b)==1,g(frm)>=1,g(to)<10)
    ev[n+'send']=(And(nd,mv),up(s,**{'f'+n:one,b:1-g(b),frm:g(frm)-1,to:g(to)+1}));ev[n+'wait']=(And(nd,Not(mv)),up(s,**{'f'+n:one,b:1-g(b)}))
  return ev
