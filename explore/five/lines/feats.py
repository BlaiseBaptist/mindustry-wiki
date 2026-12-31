"""feats.py: the features a line may use, by name and as Z3 terms, in the order of core.cpp, and core.cpp itself."""
import ctypes, os, numpy as np, model as m
from z3 import If, And, IntVal
X=m.X
def belt2(s):  # the two parts of belt: from the items on it, and from all of it with what comes after
    n=s['n']; x=1-s['fk']; one=lambda e: m.mx(1,e); w=m.mx(m.late(s)-6-x,If(n==3,one(s['e1'])+1-x,1),1); k=40*n-5*(w+12); t=40*n+s['dc']-105
    a=[If(n>=i,40*(i-1)-5*(one(s['e%d'%i])-x),1000) for i in (1,2,3)]; r=a[0]
    for y in a[1:]: r=If(y<r,y,r)
    return r,If(And(s['wc']==0,t<k),t,k)
def belt(s):  # as Pb in core.cpp
    n=s['n']; x=1-s['fk']; one=lambda e: m.mx(1,e); w=m.mx(m.late(s)-6-x,If(n==3,one(s['e1'])+1-x,1),1); k=40*n-5*(w+12); t=40*n+s['dc']-105
    a=[If(And(s['wc']==0,t<k),t,k)]+[If(n>=i,40*(i-1)-5*(one(s['e%d'%i])-x),1000) for i in (1,2,3)]; r=a[0]
    for y in a[1:]: r=If(y<r,y,r)
    return r
def f_m1(ys,s): a,b,c=[ys[x]-1+s['f'+x] for x in 'hre']; mn=lambda a,b:If(a<b,a,b); return mn(a,mn(b,c))
def f_m2(ys,s): a,b,c=[ys[x]-1+s['f'+x] for x in 'hre']; return a+b+c-f_m1(ys,s)-m.mx(a,b,c)
def lo2(s,k,W): a,b,c=[W*s[k+x]-s['p'+x]-1+s['f'+x] for x in 'hre']; l=If(a<b,a,b); l=If(c<l,c,l); return l,a+b+c-l-m.mx(a,b,c)   # lowest and second lowest of h r e after this tick's work
def terms(s):
    f=[]; mn=lambda a,b:If(a<b,a,b)
    yc={x:40*s['c'+x]-s['p'+x] for x in X}; ys={x:20*s['s'+x]-s['p'+x] for x in X}
    f+=[('C'+x,yc[x]) for x in X]+[('S'+x,ys[x]) for x in X]
    f+=[('C%s<%d'%(x,40*c),mn(yc[x],40*c)) for c in (1,2,3) for x in X]+[('S%s<%d'%(x,40*c),mn(ys[x],40*c)) for c in (1,2,3) for x in X]
    f+=[('belt',40*s['n']),('waitC',40*s['wc']),('debtC',s['dc']),('late',m.late(s)),('lead',If(s['n']>=1,s['e1'],13))]
    f+=[('O',20*s['o']),('P',20*s['q']),('waitS',20*s['ws']),('debtS',s['ds']),('b',s['b']),('u',s['u'])]
    i,T=s['i6'],s['T6']; f+=[('R6c',61*If(i==0,1,If(i==2,2,3))-1-T),('R6s',61*If(i==2,1,If(i==1,2,3))-1-T)]
    i,T=s['i8'],s['T8']; f+=[('R8c',61*If(i==0,1,2)-1-T),('R8s',61*If(i==0,2,1)-1-T),('v',s['v'])]+[('Pb',belt(s))]
    f+=[('C%s<360'%x,mn(yc[x],360)) for x in X]+[('C%s<200'%x,mn(yc[x],200)) for x in X]+[('S%s<160'%x,mn(ys[x],160)) for x in X]+[('S%s<20'%x,mn(ys[x],20)) for x in X]
    for k,W,y in (('c',40,yc),('s',20,ys)):
        a,b,c=[y[x]-1+s['f'+x] for x in 'hre']; lo=mn(a,mn(b,c)); hi=m.mx(a,b,c); mid=a+b+c-lo-hi
        f+=[('m1'+k,lo)]+[('m1%s<%d'%(k,W*i),mn(lo,W*i)) for i in (1,2,3)]+[('m2'+k,mid)]+[('m2%s<%d'%(k,W*i),mn(mid,W*i)) for i in (1,2,3,4)]+[('m2%s<0'%k,mn(mid,0)),('e-hr'+k,c-m.mx(a,b))]
    f+=[('fullac',If(s['ca']==10,1,0)),('fullas',If(s['sa']==10,1,0)),('T6',s['T6']),('T8',s['T8']),('gap',If(s['n']>=1,mn(s['e1'],5),5))]+[('p'+x,s['p'+x]) for x in X]+[('P<60',mn(20*s['q'],60)),('out<280',mn(20*s['o']+20*s['ws']+s['ds'],280))]+[('C%s<%d'%(x,c),mn(yc[x],c)) for c in (240,280,320) for x in X]
    f+=[('P<20',mn(20*s['q'],20)),('O<20',mn(20*s['o'],20)),('he',mn(ys['h']+ys['e'],400)),('he<200',mn(ys['h']+ys['e'],200)),('he<300',mn(ys['h']+ys['e'],300))]+[('m1s<80',mn(f_m1(ys,s),80)),('m2s<120',mn(f_m2(ys,s),120)),('m1s<30',mn(f_m1(ys,s),30)),('Sa<30',mn(ys['a'],30)),('Sa<60',mn(ys['a'],60))]
    f+=[('m1c<%d'%c,mn(lo2(s,'c',40)[0],c)) for c in (20,30,60)]+[('m2c<%d'%c,mn(lo2(s,'c',40)[1],c)) for c in (20,60,70,100)]
    f+=[('PbI',belt2(s)[0]),('PbK',belt2(s)[1])]
    # debts of waiting, in elevenths: A until 6 comes with coal, and the lowest, second, third of h r e until 8 comes once, twice, three times (turns 11 visits apart)
    v6=61*If(s['i6']==0,1,If(s['i6']==2,2,3))-1-s['T6']-11*(1-s['f6']); v8=61*If(s['i8']==0,1,2)-1-s['T8']-11*(1-s['f8']); lo,mid=lo2(s,'c',40); hi=m.mx(*[yc[x]-1+s['f'+x] for x in 'hre'])
    f+=[('RdA',mn(11*(yc['a']-1+s['fa'])-v6,0)),('Rd1',mn(11*lo-v8,0)),('Rd2',mn(11*mid-v8-121,0)),('Rd3',mn(11*hi-v8-242,0))]
    t3=lo+mid+hi; w=yc['a']-1+s['fa']; f+=[('hre<%d'%c,mn(t3,c)) for c in (40,80,120,160,200,280,400,600)]+[('hrea<%d'%c,mn(t3+w,c)) for c in (200,300,400,500,600,800)]
    # X: coal of h r e and what is on the belt for H (all but the places that L has)
    x=t3+40*m.mx(0,s['n']-(10-s['cl'])); f+=[('X',x)]+[('X<%d'%c,mn(x,c)) for c in (80,120,160,200,240,300,360,440)]
    # RdE: Rd1 + Rd2 + Rd3 for the worst order that 8 may take (by number of coal; ties in any order)
    y3={k:yc[k]-1+s['f'+k] for k in 'hre'}; q=IntVal(0)
    for a,b,c in ('hre','her','rhe','reh','ehr','erh'): z=mn(11*y3[a]-v8,0)+mn(11*y3[b]-v8-121,0)+mn(11*y3[c]-v8-242,0); q=If(And(s['c'+a]<=s['c'+b],s['c'+b]<=s['c'+c],z<q),z,q)
    hr=y3['h']+y3['r']; f+=[('RdE',q),('hr',hr)]+[('hr<%d'%c,mn(hr,c)) for c in (40,80,120,160,240,320)]+[('hra<%d'%c,mn(hr+w,c)) for c in (200,300,360,400,440,480,560,640)]
    ba=40*m.mx(0,s['n']-(10-s['cl'])); f+=[('xra<%d'%c,mn(hr+w+ba,c)) for c in (120,200,280,360,440,520,640,800)]+[('xr<%d'%c,mn(hr+ba,c)) for c in (40,80,120,160,240,320,400)]
    f+=[('~'+k,1-s[k]) for k in m.FLAG]+[('1',IntVal(1))]
    return f
_s=m.st(''); NAMES=[a for a,_ in terms(_s)]; NF=len(NAMES); IX={a:i for i,a in enumerate(NAMES)}
SCALE=np.array([1/11. if a[0]=='R' or a in ('T6','T8') else 1. for a in NAMES])   # core.cpp gives R.. in ticks, terms() in elevenths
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
def only(k): lib.only(ctypes.c_uint(k))
def assume(sand,coal=1e9): lib.assume(ctypes.c_double(sand),ctypes.c_double(coal))
def line(**kw): a=np.zeros(NF); [a.__setitem__(IX[k],v) for k,v in kw.items()]; return a
def of(d): a=np.zeros(NF); [a.__setitem__(IX[k],v) for k,v in d.items()]; return a
def show(a,eps=1e-6): return ' '.join('%s%g*%s'%('+' if c>0 else '-',abs(round(c,3)),n) for n,c in zip(NAMES,a) if abs(c)>eps)
KINDS=['tick']+['l','h','a','r','e']+['6','8','k','P','O']+['?']*9+['cap']
def say(x): return ' '.join('%s=%d'%(k,v) for k,v in zip(m.STATE,x))+' to do:'+''.join(k[1] for k,v in zip(m.FLAG,x[len(m.STATE):]) if not v)
