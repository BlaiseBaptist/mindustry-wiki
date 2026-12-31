# Third form. As sets5, and: supply that O and Q hold counts by thirds for the D, E, F of the set (Q hands it out in turn), with the
# place in Q's round. '!W': the same line with its own constant, only while full. All in twelfths.
from model import *
rng0=rng
def balance(s,X=70):
  q=parts(s);y,k=q['y'],q['k']
  return [y[p]+1-s['f'+p]-y[r]+k[u]<=X for p,r,u in (('c','f','T'),('a','b','S'),('b','a','S'),('a','d','S'),('b','d','S'))]
def rng(s): return rng0(s)+balance(s)
ORD=('d','e','f');SC=12
import os,itertools
ALL=[''.join(x) for n in range(7) for x in itertools.combinations('abcdef',n)]
SUB=ALL if os.environ.get('MORE','all')=='all' else ['']+os.environ['MORE'].split()
FUL=['!'+w.replace('-','') for w in os.environ.get('FUL','').split()]
SETS=SUB+FUL+['N','A','O']
can=lambda w: w.replace('b','a') if 'b' in w and 'a' not in w else w
OPT=dict(LC=550,s=9,CD=145,CF=145,CE=156,gd=5,gf=5,ge=1,ud=4,uf=4,aq=5,ap=1,w3=0)
def parts(s):
  g=lambda k:s[k]; y={x:20*g(x)-g('p'+x)-(1-g('f'+x)) for x in N}
  k={u:g('k'+u)-1+g('f'+u) for u in 'ST'};U={u:g('u'+u)+g('f'+u) for u in 'ST'}
  ph=If(g('fO')==1,If(g('bo')==1,10,0),If(g('bo')==1,If(g('o')>=1,20,0),10))
  lag=g('lag')-Sum([1-g('f'+x) for x in N])
  v=mn(20*g('q')+ph,If(g('fQ')==1,20,40))
  j={x:If(g('t')==i,1,If((g('t')+1)%3==i,2,3))-1+g('fQ') for i,x in enumerate(ORD)}
  return dict(y=y,S=Sum([y[x] for x in N]),lag=lag,k=k,U=U,ph=ph,v=v,j=j,pi=20*(g('o')+g('ws'))+g('ds'))
def full(s,q):
  y,U,j=q['y'],q['U'],q['j'];o=OPT
  short=20-mn(q['v'],20)
  return And([y['d']+o['ud']*U['S']-o['gd']*j['d']-short>=o['CD'],y['f']+o['uf']*U['T']-o['gf']*j['f']-short>=o['CF'],y['e']-o['ge']*j['e']-short>=o['CE']])
def excess(s):
  q=parts(s);y,k=q['y'],q['k'];g=lambda k:s[k];r={};o=OPT;fl=full(s,q);P=20*g('q')+q['pi']
  # what the turns since the last full round have cost a set, by the smelter whose turn is next
  def turn(H):
    n=len(H)
    if n in(0,3): return IntVal(0)
    v=[]
    for t in range(3): # gifts still to come before the round is back at its lowest point: walk from every start, take the least prefix
      best=c=0
      for i in range(3):
        c+=20*n*4-(240 if ORD[(t+i)%3] in H else 0);best=min(best,c)
      v.append(best)
    return If(g('t')==0,v[0],If(g('t')==1,v[1],v[2])) # <= 0: what comes back
  for W in SUB+FUL:
    w=W.replace('!','');H=[x for x in w if x in 'def']
    e=12*q['lag']-12*Sum([y[x] for x in w]+[IntVal(0)])-4*len(H)*P+turn(H)
    n1=len([x for x in w if x in 'abd']);n2=len([x for x in w if x in 'cf'])
    if n1 in(1,2): e=e+3*o['s']*k['S']
    if n2==1: e=e+3*o['s']*k['T']
    if n1==3: e=e+3*o['w3']*k['S']
    if n2==2: e=e+3*o['w3']*k['T']
    r[W]=(e,fl if W[:1]=='!' else BoolVal(True))
  T=12*(q['lag']-q['S'])
  r['N']=(T-240*g('q')-12*q['pi'],BoolVal(True)); r['A']=(T-(240+12*o['aq'])*g('q')-(12+3*o['ap'])*q['ph']+12*o['aq']*(1-g('fQ')),BoolVal(True)); r['O']=(T-12*q['v'],Not(fl))
  return r,q
def caps(s,q):
  if 'ASSUME' not in os.environ: return IntVal(100000)
  o=OPT;u=q['lag']-s['lag'];u=q['S']-u
  A=u+20*s['q']+q['ph']+30
  return mn(u+20*s['q']+q['pi']+6,A,If(full(s,q),1000000,u+q['v']+32))
