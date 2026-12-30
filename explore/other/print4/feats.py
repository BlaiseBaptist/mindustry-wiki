"""feats.py: names of the features of core3.cpp, for one item (KIND in the environment: coal or sand)."""
import ctypes,os,numpy as np
KIND=os.environ.get('KIND','coal'); X='abcde'; CUT=[0,40,80,120,160,200,240,320]
lib=ctypes.CDLL('/tmp/claude-0/s/762423458474/scratchpad/w/%s3.so'%KIND); V,NF=lib.nvar(),lib.nfeat()
NAMES=['y'+x for x in X]+['y%s<%d'%(x,c) for c in CUT for x in X]+['%s%d<%d'%(g,k,c) for g,n in(('ab',2),('bcd',3),('cde',3)) for k in range(1,n+1) for c in CUT[:5]]+['all%d<%d'%(k,c) for k in range(1,5) for c in CUT[:5]]+['p'+x for x in X]+['Q','Q<60','Q<120','lead','lead<6']+(['late','Pb','__'] if KIND=='coal' else ['Pb','half','u'])+['k1','k2','k3','m1','m2','m3']+['~'+x for x in X]+(['~K'] if KIND=='coal' else ['~P','~O'])+['~1','~2','~3','1']
assert len(NAMES)==NF,(len(NAMES),NF); IX={a:i for i,a in enumerate(NAMES)}
VN=['c'+x for x in X]+['p'+x for x in X]+(['n','e1','e2','e3','w','d'] if KIND=='coal' else ['o','q','half','u','w','d'])+['k1','k2','k3','m1','m2','m3']+['~'+x for x in X]+(['~K'] if KIND=='coal' else ['~P','~O'])+['~1','~2','~3']; assert len(VN)==V
_i=np.ctypeslib.ndpointer(np.int32,flags='C'); _d=np.ctypeslib.ndpointer(np.float64,flags='C')
lib.feat.argtypes=[_i,_d]; lib.succs.argtypes=[_i,ctypes.c_int,_i,ctypes.c_int]; lib.attack.argtypes=[_d,ctypes.c_int,ctypes.c_int,_d,ctypes.c_int,ctypes.c_uint64,ctypes.c_int,ctypes.c_int,ctypes.c_double,_i,ctypes.c_int,ctypes.c_int,_i,_d,ctypes.c_int]
KINDS=['tick']+['+'+x for x in X]+['-'+x for x in X]+['idle '+x for x in X]+['feed','outside','u1','u2','u3']
def feat(x): f=np.zeros(NF); lib.feat(np.ascontiguousarray(x,np.int32),f); return f
def succs(x,lam=5): o=np.zeros((100,V+2),np.int32); k=lib.succs(np.ascontiguousarray(x,np.int32),lam,o,100); return o[:k]
def of(d): a=np.zeros(NF); [a.__setitem__(IX[k],v) for k,v in d.items()]; return a
def attack(A,G,seed,tries,steps,eps,seeds,lam=5,cap=4000):
    out=np.zeros((cap,2*V+2),np.int32); am=np.zeros(cap); A=np.ascontiguousarray(A,float); ng=len(G); G=np.ascontiguousarray(G if ng else np.zeros((1,NF)),float); sd=np.ascontiguousarray(seeds if len(seeds) else np.zeros((1,V)),np.int32)
    k=lib.attack(A,len(A),NF,G,ng,seed,tries,steps,eps,sd,len(seeds),lam,out,am,cap); return out[:k],am[:k]
def show(a,eps=.004): return ' '.join('%s%g*%s'%('+' if c>0 else '-',abs(round(c,3)),n) for n,c in zip(NAMES,a) if abs(c)>eps)
def say(x):
    d=dict(zip(VN,x)); return ' '.join('%s%d/%d'%(a,d['c'+a],d['p'+a]) for a in X)+' | '+' '.join('%s=%d'%(k,d[k]) for k in VN if k[0] not in '~cp')+' to do:'+''.join(k[1] for k in VN if k[0]=='~' and d[k]==0)
