# First form of the invariant for the sand of two(); see INVARIANT.md. All constants in K.
from model import *
import os
for k_,v_ in dict(FORM='1',SHIFT='60',CAP='22',FL='114 276 86 265',SKIP='>AD >BE').items(): os.environ.setdefault(k_,v_) # the form that holds; see NOTES.md
import zeta,stock_table
N2=[int(x) for x in os.environ.get('N2','345 1650 20 2').split()] # X0, constant of the stock line, its cap, L counted up to
FT=int(os.environ.get('FT','900'))
zN=stock_table.z5(3,N2[3],N2[2],0)
# the tables as decision trees with shared branches
def grow(z):
  memo={}
  def go(items):
    vals={v for k,v in items}
    if len(vals)==1: return vals.pop()
    key=frozenset(items)
    if key in memo: return memo[key]
    best=None
    for c in range(len(items[0][0])):
      parts_={}
      for k,v in items: parts_.setdefault(k[c],[]).append((k[:c]+(0,)+k[c+1:],v))
      if len(parts_)<2: continue
      cost=sum(len({v for k,v in p})*len({k for k,v in p})**.5 for p in {frozenset(p) for p in parts_.values()})
      if best is None or cost<best[0]: best=(cost,c,parts_)
    _,c,ps=best;r=(c,tuple((a,go(sorted(p))) for a,p in sorted(ps.items())));memo[key]=r;return r
  return go(sorted(z.items())),memo
TREE={}
for z_ in (zeta.z1,zeta.z2,zeta.z3,zN): TREE[id(z_)],m_=grow(z_)
def tree_expr(t,ks,memo=None):
  memo={} if memo is None else memo
  if type(t) is int: return IntVal(t)
  if t in memo: return memo[t]
  c,br=t;e=tree_expr(br[-1][1],ks,memo)
  for a,b in br[:-1]:
    x=tree_expr(b,ks,memo)
    if not x.eq(e): e=If(ks[c]==a,x,e)
  memo[t]=e;return e
K=dict(src=1620,X=36,LC=int(os.environ.get('LC','1280')),z0=1640,MU=0,MV=0,F=1620,C=1620,G=1620,CF=1546,CG=1546,FG=1546,LU=1341,LV=1341,AD=961,BE=311,W=5270,SH=3960,SE=110,CN=5000,SB=317,X2=242,da=0,db=0,LO=1400,SC=270,H=80,h=39)
# 40 * lag - (weights of c, f, g) + (weights of the clocks of U and V) <= 40 * constant
LINES={'F':((0,40,0),40,0),'C':((40,0,0),40,0),'G':((0,0,40),0,40),'FG':((0,40,40),40,40),'CF':((40,40,10),72,18),'CG':((40,10,40),18,72),'LU':((80,80,40),136,64),'LV':((80,40,80),64,136)}
cap=159
def parts(s):
  I=IntVal;g=lambda k:s[k];y={x:20*g(x)-g('p'+x)-(1-g('f'+x)) for x in N};S=Sum([y[x] for x in N]);lag=g('lag')-Sum([1-g('f'+x) for x in N])
  phO=If(g('fO')==1,If(g('bo')==1,10,0),If(g('bo')==1,If(g('o')>=1,20,0),10)); phL=If(g('fL')==1,If(g('bl')==1,10,0),If(g('bl')==1,If(g('L')>=1,20,0),10))
  v=mn(20*g('P')+phO,If(g('fP')==1,20,40)); vq=mn(20*g('Q')+phL,If(g('fQ')==1,20,40)); W=20*(g('o')+g('ws'))+g('ds'); pi=W+20*g('P')
  kU=g('kU')-1+g('fU');kV=g('kV')-1+g('fV');U=g('mU')+g('fU');VV=g('mV')+g('fV')
  return dict(y=y,S=S,lag=lag,phO=phO,phL=phL,v=v,vq=vq,pi=pi,kU=kU,kV=kV,U=U,V=VV,W=W)
def wait(w,y,q): # the third smelter of a pair line may still have to wait until its unloader's next turn
  for wi,x,k in((w[1],'f','kU'),(w[2],'g','kV')):
    if 0<wi<30: return (40-wi)*mx(IntVal(0),q[k]-y[x]+20)
  if 0<w[0]<30: return (40-w[0])*mx(IntVal(0),mn(q['kU'],q['kV'])-y['c']+20)
  return IntVal(0)
def tau(t,i,step=20): # i in order d=0,a=1,L=2: `step` for each gift that comes before i's turn, counted down
  return If(t==i,2*step,If((t+1)%3==i,step,0))
def inv(s,K=K):
  q=parts(s);y,S,lag,v,vq,pi=[q[k] for k in('y','S','lag','v','vq','pi')];g=lambda k:s[k];c={x:mn(y[x],cap) for x in N};t=g('t');r={}
  T=S+20*(g('L')+g('Q'))
  low=lambda x,j:mn(IntVal(j),x)
  q_=If(g('Q')==10,If(And(g('b')==10,g('e')==10),2,1),0);u_=mn(IntVal(2),q['U']);r_=low(20-g('a')-g('d'),zeta.RM);l_=low(10-g('L'),2);p_=low(10-g('P'),2)
  table=lambda z,ks: tree_expr(TREE[id(z)],ks)
  op={'op':If(pi<zeta.TH,lag<=T+pi,lag<=T+table(zeta.z1,(u_,q_,g('fQ'),r_,l_,g('bl'),g('fL'),g('fP'),low(g('P'),4),g('bo'),g('fO'))))}
  down=mx(IntVal(0),K['LO']-lag)  # the lines of `full` may be lower while the lag is lower
  r['always']={'sb':Or(g('Q')==0,And(g('Q')==1,Or(And(g('bl')==0,g('fL')==1),And(g('fQ')==0,g('bl')==g('fL')))),y['b']+y['e']+4*mx(IntVal(0),mn(q['V'],q['kV']-6))>=K['SB']-If(g('fQ')==1,0,6))}
  full={}
  full['pi']=pi>=zeta.TH
  full['AD']=3*(c['a']+c['d'])+2*v+If(t==0,40,If(t==1,20,0))-0+12*q['U']>=K['AD']-K['da']*down
  vq3=mn(vq,If(g('fQ')==1,20,30));full['BE']=c['b']+c['e']+vq3+4*q['V']>=K['BE']-K['db']*down
  full['W']=lag<=T+20*g('P')+q['phO']+K['X2']+table(zeta.z2,(u_,q_,g('fQ'),r_,l_,g('bl'),g('fL'),g('fP'),p_,g('bo'),g('fO')))
  tk=(u_,q_,g('fQ'),r_,l_,g('bl'),g('fL'),g('fP'),low(g('P'),2),g('bo'),g('fO'))
  full['N']=5*(y['a']+y['d']+y['b']+y['e']+20*g('L')+20*g('Q'))+2*(y['c']+y['f']+y['g'])+12*(q['U']+q['V'])>=K['CN']-5*table(zeta.z3,tk)
  if 'LOW' in os.environ: # instead of the lines for the sources: each holds at least LOW
    full.pop('AD');full.pop('BE');l,m=[int(x) for x in os.environ['LOW'].split()]
    full['AD']=And(y['a']>=l,y['d']>=l,y['a']+y['d']>=m);full['BE']=And(y['b']>=l,y['e']>=l,y['b']+y['e']>=m)
  if 'FORM' in os.environ: # the sources: promised at their unloader's turn only; see sources_ad.cpp and sources_be.cpp for the sets behind it
    full.pop('N');nb,ne,na,nd=[g(x) for x in 'bead'];far=y['a']+y['d']+y['c']+y['f']+y['g']
    fl=[int(x) for x in os.environ.get('FL','80 200 60 200').split()];full['AD']=And(y['a']>=fl[0],y['d']>=fl[0],y['a']+y['d']>=fl[1],Implies(q['U']==0,And(na>=7,nd>=7,na+nd>=15)))
    full['BE']=And(y['b']>=fl[2],y['e']>=fl[2],y['b']+y['e']>=fl[3],Implies(q['V']==0,And(Or(nb>=8,ne>=8),nb>=5,ne>=5,Or(And(nb>=7,ne>=7),far>FT))))
    tb=table(zN,(t,If(na==10,1,0),If(nd==10,1,0),low(10-g('L'),N2[3]),If(g('Q')==10,1,0),g('bl'),g('fL'),g('fP'),low(g('P'),3),g('bo'),g('fO')))
    full['N2']=2*(y['b']+y['e']+20*(g('L')+g('Q')))+far+4*q['V']>=N2[1]-tb
    okf=lambda e,u: Or(And(y['b']>=e,y['e']>=e),And(q['V']>=u,y['b']>=e-20,y['e']>=e-20,y['b']+y['e']>=2*e-20))
    ok=If(g('fQ')==1,okf(160,5),okf(159,4)) # Q still full after its visit: b and e were full
    r['always']['BF']=Implies(And(g('Q')==10,Or(And(g('bl')==1,g('fL')==0),And(g('fQ')==1,g('bl')==g('fL')))),ok)
    r['enter']={'eAD':And(na+nd>=19,g('P')>=3),'eBE':And(g('Q')>=2,g('L')>=7,okf(159,4))}
  r['op']=op; r['full']=full
  main={'z0':lag<=K['z0']}
  for I,(w,al,be) in LINES.items(): main['m'+I]=40*lag-sum(wi*(y[x] if wi>=30 else mn(y[x],y['c']+K['h'],K['H'])) for wi,x in zip(w,'cfg') if wi)+al*q['kU']+be*q['kV']+wait(w,y,q)<=int(40*K[I])
  for x,k in(('a','kU'),('d','kU'),('b','kV'),('e','kV')): main['m'+x]=lag-y[x]+q[k]<=K['src']  # a source is never the only empty one: its unloader fills it
  r['main']=main
  r['count']=And(lag<=T+pi,*r['always'].values())
  return r
def conj(r): return And(Or(And(list(r['op'].values())),And(list(r['full'].values()))),*r['main'].values(),r['count'])
