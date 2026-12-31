# The sand of six(), one block at a time, for Z3. After explore/seven/sand/model.py of claude/bend2-seven dec9f5b.
# Smelters a..f, each with n sand and p steps done of its craft; coal may stop any smelter while lag <= LC.
# O: the conveyor outside with o items, ws waiting, ds of the next one due; it sends to Q every second visit. Q gives to d, e, f in turn t.
# S between a, b, d and T between c, f, both set to sand: a step 5 or 6 visits after the last; a stuck one tries again each visit.
from z3 import *
import itertools
N='abcdef'; F=['f'+x for x in N]+['fS','fT','fQ','fO']
V=list(N)+['p'+x for x in N]+['o','ws','ds','bo','q','t','kS','uS','kT','uT','lag']+F
GR={'S':'abd','T':'cf'}
def mx(*a):
  r=a[0]
  for x in a[1:]: r=If(r>=x,r,x)
  return r
def mn(*a):
  r=a[0]
  for x in a[1:]: r=If(r<=x,r,x)
  return r
def state(t=''): return {v:Int(v+t) for v in V}
R=dict(o=(0,10),ws=(0,5),ds=(0,19),bo=(0,1),q=(0,10),t=(0,2),kS=(1,6),uS=(0,4),kT=(1,6),uT=(0,4))
for x in N: R[x]=(0,10);R['p'+x]=(0,39)
for f in F: R[f]=(0,1)
def rng(s): return [c for v,(a,b) in R.items() for c in (s[v]>=a,s[v]<=b)]+[s['lag']>=0,Implies(s['e']<2,s['pe']==0)]+[s['k'+u]>s['u'+u] for u in 'ST']+[Implies(s['ws']==5,s['ds']==0),Implies(s['ws']>=1,Or(s['o']==10,And(s['o']==9,s['fO']==1)))]
def up(s,**k): r=dict(s);r.update(k);return r
def events(s,LC,order=('d','e','f')):
  I=IntVal;g=lambda k:s[k];ev={};one=I(1)
  lam=Int('lam');due=g('ds')+lam>=20;z={f:I(0) for f in F}
  for k,(w,d) in enumerate([(If(due,g('ws')+1,g('ws')),If(due,g('ds')+lam-20,g('ds')+lam)),(g('ws')+1,If(due,g('ds')+lam-20,0))]):
    kk=mn(w,10-g('o'));w2=w-kk
    ev['tick%d'%k]=(And([g(f)==1 for f in F]+[lam>=0,lam<=6]),up(s,o=g('o')+kk,ws=mn(I(5),w2),ds=If(w2>=5,0,d),lag=g('lag')+lam,**z))
  for x in N:
    nd=g('f'+x)==0;f={'f'+x:one};fin=g('p'+x)==39
    ev['work_'+x]=(And(nd,g(x)>=2),up(s,**f,**{x:If(fin,g(x)-2,g(x)),'p'+x:If(fin,0,g('p'+x)+1)},lag=g('lag')-1))
    ev['coal_'+x]=(And(nd,g(x)>=2,g('lag')<=LC),up(s,**f)); ev['lack_'+x]=(And(nd,g(x)<2),up(s,**f))
  for u,W in GR.items():
    nd=g('f'+u)==0;t={'f'+u:one};K=g('k'+u);M=g('u'+u);k='k'+u;m='u'+u
    hi=mx(*[g(x) for x in W]);lo=mn(*[g(x) for x in W])
    ev[u+'rest']=(And(nd,K>1),up(s,**t,**{k:K-1,m:mx(I(0),M-1)}))
    ev[u+'stuck']=(And(nd,M==0,hi==lo),up(s,**t,**{k:one,m:I(0)}))
    for x in W:
      for y in W:
        if x!=y: ev[u+'_'+x+y]=(And(nd,M==0,g(x)>g(y),g(x)==hi,g(y)==lo),up(s,**t,**{k:I(6),m:I(4),x:g(x)-1,y:g(y)+1}))
  nd=g('fQ')==0;P=g('q');room=[g(x)<10 for x in order]
  ev['Qno']=(And(nd,Or(P==0,Not(Or(room)))),up(s,fQ=one))
  for i,x in enumerate(order):
    fst=Or([And(g('t')==t,room[i],*[Not(room[(t+j)%3]) for j in range((i-t)%3)]) for t in range(3)])
    ev['Q_'+x]=(And(nd,P>=1,fst),up(s,fQ=one,q=P-1,t=I((i+1)%3),**{x:g(x)+1}))
  nd=g('fO')==0;mv=And(g('bo')==1,g('o')>=1,P<10)
  ev['Osend']=(And(nd,mv),up(s,fO=one,bo=1-g('bo'),o=g('o')-1,q=P+1));ev['Owait']=(And(nd,Not(mv)),up(s,fO=one,bo=1-g('bo')))
  return ev
