# Second form, after FiveSand: open or full. Lines (all: lag <= constant + ...):
#   N  count: S + 20 q + what O holds.   A  S + 20 q + phase of O.   O  (only while not full) S + what Q can give in two visits.
#   sets of a, b, c (fed by unloaders only): sum of y - clocks.     full: d, e, f are high (constants CD, CE, CF).
from model import *
ORD=('d','e','f')
SETS=['','a','b','ab','c','ac','bc','abc','N','A','O']
can=lambda w: {'b':'a','bc':'ac'}.get(w,w)
OPT=dict(LC=700,s=12,CD=145,CF=145,CE=158,gd=5,gf=5,ge=1,ud=4,uf=4)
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
  for W in SETS[:8]:
    e=4*q['lag']-4*Sum([y[x] for x in W]+[IntVal(0)])
    if 'a' in W or 'b' in W: e=e+OPT['s']*k['S']
    if 'c' in W: e=e+OPT['s']*k['T']
    r[W]=(e,BoolVal(True))
  T=4*(q['lag']-q['S'])
  r['N']=(T-80*g('q')-4*q['pi'],BoolVal(True)); r['A']=(T-80*g('q')-4*q['ph'],BoolVal(True)); r['O']=(T-4*q['v'],Not(full(s,q)))
  return r,q
def caps(s,q): return IntVal(100000)
