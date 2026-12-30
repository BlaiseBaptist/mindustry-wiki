"""look.py: what breaks a set of lines, by event and line, with the worst state of each."""
import feats as F, fit, numpy as np, sys
from multiprocessing import Pool
def report(A,names,G=[],seeds=np.zeros((0,F.V),int),tries=3000,steps=400,pool=None,show=12,rounds=1,eps=.5,lam=5,only=None):
    best={}; bits=sum(1<<j for j,n in enumerate(names) if only is None or n in only)
    for r in range(rounds):
        res=pool.map(fit.go1,[(bits,A,G,np.random.randint(1<<30),tries,steps,eps,seeds,lam) for _ in range(4)])
        for out,am in res:
            for x,a in zip(out,am):
                f,g=F.feat(x[:F.V]),F.feat(x[F.V:2*F.V]); yt=A@g; p=(A@f).min()+x[-1]
                for j in np.nonzero(yt<p-eps)[0]:
                    if not bits>>j&1: continue
                    k=(F.KINDS[x[-2]]+('+' if x[-1]==-1 else '-' if 1<=x[-2]<=5 else ''),names[j]); d=p-yt[j]
                    if k not in best or d>best[k][0]: best[k]=(d,x,(A@f))
    for k,(d,x,y) in sorted(best.items(),key=lambda z:-z[1][0])[:show]:
        print('%6.1f %s breaks %s\n        %s\n        lines %s'%(d,k[0],k[1],F.say(x),' '.join('%s=%.0f'%(n,v) for n,v in zip(names,y) if v<y.min()+150)))
    print(len(best),'kinds:',' '.join('%s/%s:%.0f'%(k[0],k[1],v[0]) for k,v in sorted(best.items(),key=lambda z:-z[1][0])))
    return best
