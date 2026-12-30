"""feats.py: the features a line may use, by name and as Z3 terms, in the order of core.cpp, and core.cpp itself."""
import ctypes, os, numpy as np, model as m
from z3 import If, And, IntVal
X=m.X
def belt(s):  # as Pb in core.cpp
    n=s['n']; one=lambda e: m.mx(1,e); w=m.mx(m.late(s)-6,If(n==3,one(s['e1'])+1,1)); k=40*n-5*(w+12); t=40*n+s['dc']-105
    a=[If(And(s['wc']==0,t<k),t,k)]+[If(n>=i,40*(i-1)-5*one(s['e%d'%i]),1000) for i in (1,2,3)]; r=a[0]
    for x in a[1:]: r=If(x<r,x,r)
    return r
def terms(s):
    f=[]; mn=lambda a,b:If(a<b,a,b)
    yc={x:40*s['c'+x]-s['p'+x] for x in X}; ys={x:20*s['s'+x]-s['p'+x] for x in X}
    f+=[('C'+x,yc[x]) for x in X]+[('S'+x,ys[x]) for x in X]
    f+=[('C%s<%d'%(x,40*c),mn(yc[x],40*c)) for c in (1,2,3) for x in X]+[('S%s<%d'%(x,40*c),mn(ys[x],40*c)) for c in (1,2,3) for x in X]
    f+=[('belt',40*s['n']),('waitC',40*s['wc']),('debtC',s['dc']),('late',m.late(s)),('lead',If(s['n']>=1,s['e1'],13))]
    f+=[('O',20*s['o']),('P',20*s['q']),('waitS',20*s['ws']),('debtS',s['ds']),('b',s['b']),('u',s['u'])]
    i,T=s['i6'],s['T6']; f+=[('R6c',60*If(i==0,1,If(i==2,2,3))-T),('R6s',60*If(i==2,1,If(i==1,2,3))-T)]
    i,T=s['i8'],s['T8']; f+=[('R8c',60*If(i==0,1,2)-T),('R8s',60*If(i==0,2,1)-T),('v',s['v'])]+[('Pb',belt(s))]
    f+=[('C%s<360'%x,mn(yc[x],360)) for x in X]+[('S%s<160'%x,mn(ys[x],160)) for x in X]+[('S%s<20'%x,mn(ys[x],20)) for x in X]
    f+=[('~'+k,1-s[k]) for k in m.FLAG]+[('1',IntVal(1))]
    return f
_s=m.st(''); NAMES=[a for a,_ in terms(_s)]; NF=len(NAMES); IX={a:i for i,a in enumerate(NAMES)}
SCALE=np.array([1/11. if a[0]=='R' else 1. for a in NAMES])   # core.cpp gives R.. in ticks, terms() in elevenths
V=len(m.VARS)
lib=ctypes.CDLL(os.environ.get('CORE','/tmp/claude-0/s/884342284361/scratchpad/lines/core.so')); assert lib.nfeat()==NF
_i=np.ctypeslib.ndpointer(np.int32,flags='C'); _d=np.ctypeslib.ndpointer(np.float64,flags='C')
lib.feat.argtypes=[_i,_d]; lib.succs.argtypes=[_i,ctypes.c_int,_i,ctypes.c_int]; lib.random_state.argtypes=[ctypes.c_uint64,_i]
lib.attack.argtypes=[_d,ctypes.c_int,ctypes.c_int,_d,ctypes.c_int,ctypes.c_uint64,ctypes.c_int,ctypes.c_int,ctypes.c_double,_i,ctypes.c_int,ctypes.c_int,_i,_d,ctypes.c_int]
def feat(x): f=np.zeros(NF); lib.feat(np.ascontiguousarray(x,np.int32),f); return f
def succs(x,lam=5): o=np.zeros((400,V+2),np.int32); k=lib.succs(np.ascontiguousarray(x,np.int32),lam,o,400); return o[:k]
def rand(seed): x=np.zeros(V,np.int32); lib.random_state(seed,x); return x
def attack(A,G,seed,tries,steps,eps,seeds,lam=5,cap=4000):
    out=np.zeros((cap,2*V+2),np.int32); am=np.zeros(cap); A=np.ascontiguousarray(A,float); G=np.ascontiguousarray(G if len(G) else np.zeros((1,NF)),float)
    sd=np.ascontiguousarray(seeds if len(seeds) else np.zeros((1,V)),np.int32)
    k=lib.attack(A,len(A),NF,G,0 if not np.any(G) else len(G),seed,tries,steps,eps,sd,len(seeds),lam,out,am,cap); return out[:k],am[:k]
def line(**kw): a=np.zeros(NF); [a.__setitem__(IX[k],v) for k,v in kw.items()]; return a
def of(d): a=np.zeros(NF); [a.__setitem__(IX[k],v) for k,v in d.items()]; return a
def show(a,eps=1e-6): return ' '.join('%s%g*%s'%('+' if c>0 else '-',abs(round(c,3)),n) for n,c in zip(NAMES,a) if abs(c)>eps)
KINDS=['tick']+['l','h','a','r','e']+['6','8','k','P','O']
def say(x): return ' '.join('%s=%d'%(k,v) for k,v in zip(m.STATE,x))+' to do:'+''.join(k[1] for k,v in zip(m.FLAG,x[len(m.STATE):]) if not v)
