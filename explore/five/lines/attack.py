"""attack.py SET.json SECONDS [EPS]: climbs from random states to breaks of the lines and facts of a set, also for smaller rates."""
import sys, time, setof, feats as F, fit, numpy as np
from multiprocessing import Pool
class c: D,G=setof.load(sys.argv[1]); mat=staticmethod(setof.mat)
 secs=float(sys.argv[2]); eps=float(sys.argv[3]) if len(sys.argv)>3 else .05
A=c.mat(c.D); G=c.mat({i:g for i,g in enumerate(c.G)}); t0=time.time(); n=0; best={}
with Pool(4) as p:
    while time.time()-t0<secs:
        for out,am in p.map(fit.go1,[(~0&0xffffffff,A,G,np.random.randint(1<<30),1500,st,eps,np.zeros((0,F.V),int),lam) for st,lam in ((800,5),(800,5),(2000,5),(800,int(np.random.randint(0,6))))]):
            n+=1500
            for x,a in zip(out,am):
                k=F.KINDS[x[-2]]
                if a>best.get(k,(0,))[0]: best[k]=(a,x)
print(n,'climbs;',len(best),'breaks')
for k,(a,x) in best.items():
    y=A@F.feat(x[F.V:2*F.V]); b=A@F.feat(x[:F.V]); g=G@F.feat(x[F.V:2*F.V]) if len(G) else np.zeros(1)
    print('%.2f %s'%(a,k),F.say(x[:F.V]),'\n   before',dict(zip(c.D,b.round(1))),'\n   after',dict(zip(c.D,y.round(1))),'facts after',g.round(1))
