import sys; sys.path.insert(0,'.')
from climb import *
import hunt
D={n:d for _,n,d in load(['graphite/k6-5x6'])}
def stall(d,seed,nom,ps,T,feed='rich'):
    p=Print(d); p.flow(); rng=random.Random(seed); sim=Free(p,nom,rng if seed%4>1 else None); off={}
    for i,a,l in ps:
        for t in range(a,a+l): off.setdefault(t,set()).add(i)
    first=last=None; tot=0; idles={}
    for t in range(T):
        sim.begin()
        if 0 not in off.get(t,()): sim.feed(0,6)
        sim.run()
        for k in p.makers:
            if sim.cells[k]['made']+sim.count>sim.C: idles.setdefault(k,[]).append(t)
    return {k:(v[0],v[-1],len(v)) for k,v in idles.items()},sim.sold
def job(a): return a,stall(D['graphite/k6-5x6'],*a)
if __name__=='__main__':
    ps=[(0,757,17),(0,1728,16),(0,465,270),(0,1128,12)]
    print(job((3,False,ps,20000)),job((3,True,ps,20000)))
    rng=random.Random(5); J=[]
    for _ in range(1300):
        q=[(i,max(0,a+rng.randrange(-8,9)*rng.choice([0,1])),max(1,l+rng.randrange(-8,9)*rng.choice([0,1]))) for i,a,l in ps]; J.append((3,rng.random()<.6,q,4500))
    with mp.Pool(3) as pool: R=pool.map(job,J,chunksize=8)
    R=[(max(v[2] for v in r[0].values()),a,r) for a,r in R if r[0]]; R.sort(key=lambda x:-x[0]); print(len(R),'of',len(J),'stall'); [print(x) for x in R[:4]]; print([x for x in R if x[1][1]][:3])
