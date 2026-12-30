"""see.py: the worst breaks of a set of lines, by event and by the line that is too low"""
import feats as F,numpy as np
def go(a): return F.attack(*a)
def see(D,G,pool,tries=4000,steps=400,show=8,lam=5):
    A=np.array([F.of(d) for d in D.values()]); G=np.array([F.of(g) for g in G]) if len(G) else np.zeros((0,F.NF)); nm=list(D)
    r=pool.map(go,[(A,G,np.random.randint(1<<30),tries//8,steps,.05,np.zeros((0,F.V),int),lam) for _ in range(8)]); out=np.vstack([x[0] for x in r]); am=np.concatenate([x[1] for x in r]); seen={}
    print('%d of %d climbs break, most %.1f'%(len(am),tries,am.max() if len(am) else 0))
    for i in np.argsort(-am):
        s,t=F.feat(out[i][:F.V]),F.feat(out[i][F.V:2*F.V]); a,b=A@s,A@t; k=(F.KINDS[out[i][-2]],nm[b.argmin()]); seen.setdefault(k,[]).append((am[i],out[i],a,b,nm[a.argmin()]))
    for k,v in sorted(seen.items(),key=lambda z:-z[1][0][0])[:show]:
        w,o,a,b,n=v[0]; f=lambda y:' '.join('%s %.0f'%(q,z) for q,z in zip(nm,y)); print('%6.1f x%-4d %-7s %s -> %s   %s\n        before %s\n        after  %s'%(w,len(v),k[0],n,k[1],F.say(o[:F.V]),f(a),f(b)))
    return len(am)
