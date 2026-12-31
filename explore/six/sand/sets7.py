# Second form, after FiveSand: open or full. Lines (all: lag <= constant + ...):
#   N  count: S + 20 q + what O holds.   A  S + 20 q + phase of O.   O  (only while not full) S + what Q can give in two visits.
#   sets of a, b, c (fed by unloaders only): sum of y - clocks.     full: d, e, f are high (constants CD, CE, CF).
from model import *
rng0=rng
def balance(s,X=70): # kept by every visit, bal.py
  q=parts(s);y,k=q['y'],q['k']
  return [y[p]+1-s['f'+p]-y[r]+k[u]<=X for p,r,u in (('c','f','T'),('a','b','S'),('b','a','S'),('a','d','S'),('b','d','S'))]
def rng(s): return rng0(s)+balance(s)
ORD=('d','e','f')
import os
MORE=os.environ.get('MORE','e').split()
SUB=['','a','b','ab','c','ac','bc','abc']+MORE
SETS=SUB+['N','A','O','J']
WL_=dict(Xc=(dict(a=4,b=4,d=4,e=4,c=8),0,24,0,0),E6=(dict(e=24),0,0,24,5),E3=(dict(e=12),0,0,12,2),AB=(dict(a=6,b=6),18,0,0,0),C2=(dict(c=8),0,24,0,0),Xa=(dict(c=4,e=4,f=4,a=9,b=9),27,0,0,0))
WL={n:WL_[n] for n in os.environ.get('WL','').split()}
SETS=SETS+list(WL)
if 'ASSUME' in os.environ: SETS=SUB+list(WL)
if 'ALONE' in os.environ: SUB=[];SETS=['J','N','A','O']
can=lambda w: w.replace('b','a') if w in SUB and 'b' in w and 'a' not in w else w
OPT=dict(LC=700,s=12,CD=145,CF=145,CE=156,gd=5,gf=5,ge=1,ud=4,uf=4,aq=5,ap=1,cj=39,we=4,be=1,wf=0,bf=0,wd=0,bd=0,wj=12,xj=6,js=6,jt=6,jm=7)
def parts(s):
  g=lambda k:s[k]; y={x:20*g(x)-g('p'+x)-(1-g('f'+x)) for x in N}
  k={u:g('k'+u)-1+g('f'+u) for u in 'ST'};U={u:g('u'+u)+g('f'+u) for u in 'ST'}
  ph=If(g('fO')==1,If(g('bo')==1,10,0),If(g('bo')==1,If(g('o')>=1,20,0),10))
  lag=g('lag')-Sum([1-g('f'+x) for x in N])
  v=mn(20*g('q')+ph,If(g('fQ')==1,20,40))
  j={x:If(g('t')==i,1,If((g('t')+1)%3==i,2,3))-1+g('fQ') for i,x in enumerate(ORD)} # ticks after this one until Q's gift is there, at the latest
  return dict(y=y,S=Sum([y[x] for x in N]),lag=lag,k=k,U=U,ph=ph,v=v,j=j,pi=20*(g('o')+g('ws'))+g('ds'))
def full(s,q):
  y,U,j=q['y'],q['U'],q['j'];o=OPT
  short=20-mn(q['v'],20)  # Q cannot give this or the next visit
  return And([y['d']+o['ud']*U['S']-o['gd']*j['d']-short>=o['CD'],y['f']+o['uf']*U['T']-o['gf']*j['f']-short>=o['CF'],y['e']-o['ge']*j['e']-short>=o['CE']])
def excess(s):
  q=parts(s);y,k=q['y'],q['k'];g=lambda k:s[k];r={}
  def due(x): # until Q has given to x: ticks if O and Q hold enough, and supply that O still lacks
    n=q['j'][x]+1-g('fQ')-g('q')
    lack=20*(n-g('o')-g('ws'))-g('ds')
    return mx(q['j'][x],If(n<=0,0,If(lack>0,2*n+1,If(g('fO')==1,If(g('bo')==1,1,2),If(g('bo')==1,0,1))+2*n-1))),mx(IntVal(0),lack)
  D={x:due(x) for x in ORD}
  for W in SUB:
    e=4*q['lag']-4*Sum([y[x] for x in W]+[IntVal(0)]);o=OPT
    n1=len([x for x in W if x in 'abd']);n2=len([x for x in W if x in 'cf'])
    if n1 in(1,2): e=e+o['s']*k['S']
    if n1==3: e=e+o['wd']*D['d'][0]+o['bd']*D['d'][1]
    if n2==1: e=e+o['s']*k['T']
    if n2==2: e=e+o['wf']*D['f'][0]+o['bf']*D['f'][1]
    if 'e' in W: e=e+o['we']*D['e'][0]+o['be']*D['e'][1]
    r[W]=(e,BoolVal(True))
  for n,(w,cs,ct,te,se) in WL.items(): # weighted lines, all in quarters
    r[n]=(4*q['lag']-Sum([v*y[x] for x,v in w.items()])+cs*k['S']+ct*k['T']+te*D['e'][0]+se*D['e'][1],BoolVal(True))
  T=4*(q['lag']-q['S'])
  r['N']=(T-80*g('q')-4*q['pi'],BoolVal(True)); r['A']=(T-(80+4*OPT['aq'])*g('q')-(4*q['ph']*(20+OPT['aq']))/20 if False else T-(80+4*OPT['aq'])*g('q')-(4+OPT['ap'])*q['ph']+4*OPT['aq']*(1-g('fQ')),BoolVal(True)); r['O']=(T-4*q['v'],Not(full(s,q)))
  # J: a, b, c and what D, E, F hold, cut at full. It stands still but for 3 a tick, and a step of S or T brings a gift of Q
  z=lambda x:mn(IntVal(200),y[x]+OPT['cj'])
  aS=mn(g('a'),g('b'))<=OPT['js'];aT=g('c')<=OPT['jt'];tS=k['S']+OPT['xj']*mx(IntVal(0),mx(g('a'),g('b'))-OPT['jm'])
  cr=OPT['wj']*(If(aS,tS,0)+If(aT,k['T'],0))
  r['J']=(4*q['lag']-4*Sum([y['a'],y['b'],y['c'],z('d'),z('e'),z('f')])+cr,BoolVal(True))
  if 'ASSUME' in os.environ:
    for x in 'NAOJ': r.pop(x)
  return r,q
def caps(s,q):
  if 'ASSUME' not in os.environ: return IntVal(int(os.environ.get('ALONE','100000')))
  g=lambda k:s[k];u=g('lag')-q['lag']+q['S'];o=OPT;ka,ko=30,int(os.environ['ASSUME'])  # N, A and O taken as given
  A=u+(80+4*o['aq'])*g('q')/4+q['ph']+(o['ap']*q['ph'])/4-o['aq']*(1-g('fQ'))+ka
  return mn(u+20*g('q')+q['pi']+6,A,If(full(s,q),1000000,u+q['v']+ko))
