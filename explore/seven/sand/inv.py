# First form of the invariant for the sand of two(); see INVARIANT.md. All constants in K.
from model import *
import zeta
ZT={}
for k,v in zeta.z.items(): ZT[k[1:]]=max(v,ZT.get(k[1:],0))
K=dict(X=34,LC=1280,z0=1640,MU=0,MV=0,F=1620,C=1620,G=1620,CF=1546,CG=1546,FG=1546,LU=1341,LV=1341,AD=961,BE=321,W=5200,H=80,h=39)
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
  return IntVal(0)
def tau(t,i,step=20): # i in order d=0,a=1,L=2: `step` for each gift that comes before i's turn, counted down
  return If(t==i,2*step,If((t+1)%3==i,step,0))
def inv(s,K=K):
  q=parts(s);y,S,lag,v,vq,pi=[q[k] for k in('y','S','lag','v','vq','pi')];g=lambda k:s[k];c={x:mn(y[x],cap) for x in N};t=g('t');r={}
  T=S+20*(g('L')+g('Q'))
  pl=If(g('L')==10,0,If(g('L')==9,1,2)); ze=IntVal(0)
  for (l,b,f,h),v_ in ZT.items():
    if v_: ze=If(And(pl==l,g('bl')==b,g('fL')==f,g('fP')==h),v_,ze)
  op=If(pi<40,lag<=T+pi,lag<=T+v+K['X']+ze)
  full={}
  full['pi']=pi>=40
  full['AD']=3*(c['a']+c['d'])+2*v+If(t==0,40,If(t==1,20,0))-0+12*q['U']>=K['AD']
  full['BE']=c['b']+c['e']+vq+4*q['V']>=K['BE']
  far=y['c']+y['f']+y['g']
  full['W']=5*(y['a']+y['d']+y['b']+y['e']+20*g('L')+20*g('Q')+v)+2*far+12*(q['U']+q['V'])>=K['W']
  r['op']=op; r['full']=full
  main={'z0':lag<=K['z0']}
  for I,(w,al,be) in LINES.items(): main['m'+I]=40*lag-sum(wi*(y[x] if wi>=30 else mn(y[x],y['c']+K['h'],K['H'])) for wi,x in zip(w,'cfg') if wi)+al*q['kU']+be*q['kV']+wait(w,y,q)<=40*K[I]
  r['main']=main
  r['count']=And(lag<=T+pi)
  return r
def conj(r): return And(Or(r['op'],And(list(r['full'].values()))),*r['main'].values(),r['count'])
