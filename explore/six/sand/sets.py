# One line for each set W of smelters that can wait together: lag <= K[W] + sum of y over W - clocks. least.py finds the least K.
from model import *
import itertools
ORD=('d','e','f')
SETS=[''.join(c) for n in range(7) for c in itertools.combinations('abcdef',n)]
can=lambda w: w.replace('b','a') if 'b' in w and 'a' not in w else w   # a and b are alike
OPT=dict(w1=24,w2=12,w3=8,s1=12,s2=12,late=0,LC=700,arm=310,armp=5,c0=20)
def parts(s):
  g=lambda k:s[k]; y={x:20*g(x)-g('p'+x)-(1-g('f'+x)) for x in N}
  k={u:g('k'+u)-1+g('f'+u) for u in 'ST'}
  ph=If(g('fO')==1,If(g('bo')==1,1,2),If(g('bo')==1,0,1))
  lag=g('lag')-Sum([1-g('f'+x) for x in N])
  return dict(y=y,S=Sum([y[x] for x in N]),lag=lag,k=k,ph=ph,pi=20*(g('o')+g('ws'))+g('ds'))
def gift(s,q,i):  # in quarter ticks: how long until Q serves ORD[i] for sure
  g=lambda k:s[k]; j=If(g('t')==i,1,If((g('t')+1)%3==i,2,3)); n=j-g('q')
  t=If(n<=0,j-1+g('fQ'),q['ph']+2*(n-1)+1)
  return t,mx(IntVal(0),20*(n-g('o')-g('ws'))-g('ds'))
def excess(s):  # for each set: 4 * (what lag is above sum y - clocks), and when the line counts
  q=parts(s);y,k=q['y'],q['k'];g=lambda k:s[k];G={x:gift(s,q,i) for i,x in enumerate(ORD)};r={}
  for W in SETS:
    e=4*q['lag']-4*Sum([y[x] for x in W]+[IntVal(0)]); on=[]
    a=[x for x in W if x in 'abd'];c=[x for x in W if x in 'cf']
    src=(len(a)==3)+(len(c)==2)+('e' in W); w=OPT['w%d'%src] if src else 0
    if len(a)==3: e=e+w*G['d'][0]+G['d'][1]*OPT['late']; on.append(g('d')<10)
    elif a: e=e+OPT['s%d'%len(a)]*k['S']
    if len(c)==2: e=e+w*G['f'][0]+G['f'][1]*OPT['late']; on.append(g('f')<10)
    elif c: e=e+OPT['s1']*k['T']
    if 'e' in W: e=e+w*G['e'][0]+G['e'][1]*OPT['late']; on.append(g('e')<10)
    r[W]=(e,And(on) if on else BoolVal(True))
  return r,q
def caps(s,q): # the lag that count and arm allow, for the lag in s
  g=lambda k:s[k];c=q['S']+20*g('q');u=g('lag')-q['lag']  # u: smelters not visited yet
  a=c+q['pi']+OPT['c0']+u
  return mn(a,If(g('q')==10,a,c+OPT['arm']-OPT['armp']*q['ph']+u))
def base(s,q):
  return {'caps':s['lag']<=caps(s,q)}
