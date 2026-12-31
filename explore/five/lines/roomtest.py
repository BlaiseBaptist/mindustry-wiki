"""roomtest.py: the terms of roomz3.py against those of roomlib.h on random states."""
import roomfind as R,roomz3 as Z,model as m,numpy as np,random,ctypes as C
from z3 import *
bad=0
for i in range(25):
    r=random.Random(i); s={k:0 for k in m.VARS}
    for x in m.X: s['c'+x]=r.choice([0,1,2,r.randrange(11),10]); s['s'+x]=r.randrange(11); s['p'+x]=r.choice([0,r.randrange(40)])
    s['n']=r.randrange(4); e=r.randrange(6)
    for j in range(1,s['n']+1): e=min(23-5*(s['n']-j),e+5+r.randrange(4)) if j>1 else e; s['e%d'%j]=e
    s['wc']=r.randrange(6); s['dc']=0 if s['wc']==5 else r.randrange(40); s['T6'],s['T8']=r.randrange(61),r.randrange(61); s['i6'],s['i8'],s['v']=r.randrange(3),r.randrange(3),r.randrange(2)
    for f in m.FLAG: s[f]=r.randrange(2)
    x=np.array([s[k] for k in m.VARS],np.int32); g=np.zeros(400); R.L.evalv(x.ctypes.data_as(C.c_void_p),g.ctypes.data_as(C.c_void_p)); z={k:IntVal(v) for k,v in s.items()}; q=Z.base(z)
    for n,v in zip(R.N,g):
        w=simplify(Z.term(n,q,z)).as_long()/11
        if abs(w-v)>1e-6: bad+=1; print(n,v,w) if bad<8 else 0
print('differences',bad)
