"""factfit.py IN.json OUT.json SECONDS: facts without lag (each >= 0 in every reachable state). Z3 finds breaks, an LP repairs. "ffree": fact -> features that may change."""
import sys,json,time,random,cert,feats as F,model as m,numpy as np,idleloop as I
from z3 import *
from multiprocessing import Pool
CAP=30.; NN=int(__import__('os').environ.get('NN','6'))
def ask(a):
    G,ev,n,N,seed=a; r=random.Random(seed); s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',8000); Ts,Tt=dict(F.terms(s)),dict(F.terms(t)); S.add(m.rng(s),m.events(s,t,5)[ev],s['L']==0)
    for d in G.values(): e,c=cert.linear(d,Ts); S.add(e>=0)
    e,c=cert.linear(G[n],Tt); out=[]; S.push(); S.add(e<0); R=S.check()
    if R!=sat: return ev,n,str(R),0,out
    def take(): M=S.model(); out.append([M.eval(s[k],model_completion=True).as_long() for k in m.VARS]); return M.eval(-e).as_long()
    lo=take(); S.pop(); hi=500*c
    for _ in range(6):
        if hi-lo<=c//2: break
        mid=(lo+hi)//2; S.push(); S.add(-e>=mid)
        if S.check()==sat: lo=max(mid,take())
        else: hi=mid
        S.pop()
    for _ in range(N):
        S.push(); S.add(-e>=max(1,int(lo*r.random())))
        for k in r.sample([k for k in m.VARS if k not in ('L','wc','ws','n')],4): v=r.choice(out)[m.VARS.index(k)]; S.add(r.choice([s[k]!=v,s[k]>v,s[k]<v]))
        if S.check()==sat: take()
        S.pop()
    return ev,n,'sat',lo/c,out
class LP(I.LP):
    def ok(z,f): return True
    def add(z,X): super().add(X); z.g[:]=0; z.abs[:]=False
    def gap(z): b=z.S@z.A.T; base=b.min(1); live=base>=-.01; need=np.minimum(base,CAP); return np.where(live[:,None],need[:,None]-z.T@z.A.T,-1e6),b.argmin(1)
def run(G,free,secs,out,pool,start=None,log=True):
    z=LP(G,free,'l','c',0); ev=[e for e in m.events(m.st(''),m.st("'"))]; t0=time.time(); r=0
    while time.time()-t0<secs:
        L=z.lines(); json.dump(dict(facts=L,ffree=free),open(out,'w'),indent=1); R=pool.map(ask,[(L,e,n,NN,random.randrange(1<<30)) for e in ev for n in L],chunksize=1); bad=sorted([(w,e,n) for e,n,s,w,_ in R if s=='sat'],reverse=True); un=[q[:2] for q in R if q[2]=='unknown']
        if log: print('%3.0fs %d: %d broken %s| %s'%(time.time()-t0,r,len(bad),un or '',' '.join('%s/%s:%.1f'%(e,n,w) for w,e,n in bad[:12])),flush=True)
        if not bad: return not un,z
        X=[x for q in R for x in q[4]]; z.add(X); X=[y for q in pool.map(I.walk,[(x,random.randrange(1<<30),25) for x in random.sample(X,min(len(X),60))]) for y in q]; z.add(X); st=.5; k=0
        while st>.02 and k<14:
            k+=1
            if not z.lp(st): st/=3
            elif z.score()==0: break
        g=z.gap()[0].max(1); r+=1
        if log: print('      %d rows, after LP most %.2f sum %.0f'%(len(z.g),g.max(),g[g>.01].sum()),flush=True)
    return False,z
if __name__=='__main__':
    d=json.load(open(sys.argv[1]))
    with Pool(4) as p:
        ok,z=run(d['facts'],d['ffree'],float(sys.argv[3]),sys.argv[2],p); print('FOUND' if ok else 'not found')
        for k,a in zip(z.names,z.A): print('%-3s'%k,F.show(a,.004))
