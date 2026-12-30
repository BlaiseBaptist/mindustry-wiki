"""lackmax.py SET.json c|s : the most L (least line) that a state allows in which a smelter lacks coal (or sand), by climbing"""
import sys,setof,feats as F,numpy as np
D,G=setof.load(sys.argv[1]); A=setof.mat(D); G=setof.mat({i:g for i,g in enumerate(G)}) if G else None; it='cs'.index(sys.argv[2]); rng=np.random.default_rng(1)
NS=len(F.m.STATE)
def val(x): f=F.feat(x); g=0 if G is None else min(0,(G@f).min()); return (A@f).min()+20*g
for k in range(5):
    best=(-1e9,None)
    for t in range(12):
        x=F.rand(int(rng.integers(1<<30))).astype(np.int32); x[5*it+k]=rng.integers(0,1+it); v=val(x)
        x[NS+k]=0
        for i in range(2500):
            y=x.copy()
            for _ in range(rng.integers(1,4)): j=rng.integers(0,F.V); y[j]+=rng.choice([-10,-3,-1,1,3,10])
            y[5*it+k]=min(it,max(0,y[5*it+k]))
            y[:10]=np.clip(y[:10],0,10); y[10:15]=np.clip(y[10:15],0,39)
            q=dict(zip(F.m.VARS,range(F.V)))
            for n,hi in(('n',3),('wc',5),('ws',5),('o',10),('q',10),('dc',39),('ds',19),('b',1),('u',1),('T6',60),('T8',60),('i6',2),('i8',2),('v',1)): y[q[n]]=min(hi,max(0,y[q[n]]))
            y[NS:]=np.clip(y[NS:],0,1); y[NS+k]=0; N=y[q['n']]; e=0
            for j in(1,2,3):
                z=q['e%d'%j]; y[z]=min(23-5*(N-j),max(5*(j-1),y[z],e+5 if j>1 else 0)) if j<=N else 0; e=y[z]
            w=val(y)
            if w>=v: x,v=y,w
        if v>best[0]: best=(v,x)
    print('lharE'.lower()[k],round(best[0],1),F.say(best[1]),dict(zip(D,(A@F.feat(best[1])).round())),'facts',(G@F.feat(best[1])).round() if G is not None else '',flush=True)
