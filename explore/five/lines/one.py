"""one.py SET.json EVENT LINE [N]: the worst states of one event and line, with all lines before and after."""
import sys, cegis, cert, feats as F, numpy as np, json
f,ev,n=sys.argv[1:4]; r=cegis.many((f,ev,n,20,5,int(sys.argv[4]) if len(sys.argv)>4 else 2,1)); print(r[:4]); L=json.load(open(f))['lines']
def gap(x):
    x=np.array(x,np.int32); f0=F.feat(x); b={k:F.of(v)@f0 for k,v in L.items()}; p=min(b.values()); best=None
    for y in F.succs(x):
        if F.KINDS[y[F.V]]!=ev.rstrip('+-'): continue
        a={k:F.of(v)@F.feat(y[:F.V]) for k,v in L.items()}; d=p+y[-1]-a[n]
        if best is None or d>best[0]: best=(d,a,y)
    return best,b
for x in sorted(r[4],key=lambda x:-gap(x)[0][0])[:int(sys.argv[4]) if len(sys.argv)>4 else 2]:
    (d,a,y),b=gap(x); q=lambda z:' '.join('%s=%.0f'%(k,v) for k,v in z.items()); print('%.1f %s\n   -> %s\n   %s\n   %s'%(d,F.say(x),F.say(y[:F.V]),q(b),q(a)))
