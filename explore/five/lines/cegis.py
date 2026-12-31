"""cegis.py IN.json OUT.json SECONDS: Z3 finds states that break a line (several for each event and line), the LP of fit.py moves the free coefficients, and
round again. The file may hold "free": line -> features the LP may change. SANDFREE=1: a smelter other than L that stands idle for sand counts as working."""
import sys, os, time, json, random, feats as F, model as m, numpy as np, fit, cert
from z3 import *
from multiprocessing import Pool
def broken(a,S):
    f,ev,name,secs,lam=a[:5]; L,G,lack=cert.load(f); s,t=m.st(''),m.st("'"); Ts,Tt=dict(F.terms(s)),dict(F.terms(t)); S.add(m.rng(s),m.events(s,t,lam)[ev])
    for d in L.values(): e,q=cert.linear(d,Ts); S.add(q*s['L']<=e)
    for d in G.values(): e,q=cert.linear(d,Ts); S.add(e>=0)
    if cert.TC is not None: S.add(cert.stock(s)>=cert.TC)
    dl=t['L']-s['L']
    if ev[-1]=='-' and cert.SANDFREE: dl=If(s['s'+ev[0]]<2,dl-1,dl)   # idle without 2 sand counts as work
    e,q=cert.linear(L.get(name) or G[name],Tt); return s,(q*(s['L']+dl)-e if name in L else -e),q
def many(a):  # like cert.query, but up to N states, spread by random demands
    f,ev,name,secs,lam,N,seed=a; r=random.Random(seed); S=SolverFor('QF_LIA'); S.set('timeout',int(secs*1000))
    if ev[:3]=='cap': s,gap,q=cert.capped(a,S)
    else: s,gap,q=broken(a,S)
    S.push(); S.add(gap>0); R=S.check(); out=[]; worst=0
    if R==unsat: return ev,name,'unsat',0,out
    if R==unknown: return ev,name,'unknown',0,out
    def take():
        M=S.model(); out.append([M.eval(s[k],model_completion=True).as_long() for k in m.VARS]); return M.eval(gap).as_long()
    lo=take(); S.pop(); hi=60*q; S.set('timeout',int(secs*400))
    for _ in range(5):   # the largest break, about
        if hi-lo<=max(1,q//20): break
        mid=(lo+hi)//2; S.push(); S.add(gap>=mid); R=S.check()
        if R==sat: lo=max(mid,take())
        else: hi=mid
        S.pop()
    worst=lo/q; V=[k for k in m.VARS if k not in ('L','n','wc','ws')]
    for _ in range(N):
        S.push(); S.add(gap>=max(1,int(lo*r.random())))
        for k in r.sample(V,4):
            v=r.choice(out)[m.VARS.index(k)]; S.add(r.choice([s[k]!=v,s[k]>v,s[k]<v]))
        if S.check()==sat: take()
        S.pop()
    return ev,name,'sat',worst,out
def left(z):   # what the LP could not repair: by event and line how many states, the worst one with its lines
    g=z.gap()[0]; I,J=np.nonzero(g>.05); w={}
    for i,j in zip(I,J): k=(F.KINDS[z.P[i,-2]]+('+' if z.P[i,-1]==-1 else ''),z.names[j]); a=w.setdefault(k,[0,0,0]); a[0]+=1; a[1:]=[g[i,j],i] if g[i,j]>a[1] else a[1:]
    print('        left:',' '.join('%s/%s:%d(%.1f)'%(*k,v[0],v[1]) for k,v in sorted(w.items(),key=lambda q:-q[1][1])))
    if w: i=max(w.values(),key=lambda v:v[1])[2]; b=z.S[i]@z.A.T; a=z.T[i]@z.A.T; print('          ',F.say(z.P[i,:F.V]),'\n          ',' '.join('%s=%.0f>%.0f'%(n,x,y) for n,x,y in zip(z.names,b,a)),flush=True)
def save(z,d,f): d=dict(d); d['lines']={k:{n:round(float(v),4) for n,v in zip(F.NAMES,a) if abs(v)>1e-4} for k,a in zip(z.names,z.A)}; json.dump(d,open(f,'w'),indent=1)
if __name__=='__main__':
    src,dst,secs=sys.argv[1],sys.argv[2],float(sys.argv[3]); d=json.load(open(src)); s,t=m.st(''),m.st("'"); EV=list(m.events(s,t)); t0=time.time()
    fit.LSMAX=cert.LSMAX if cert.SANDFREE else 1e9; fit.LACK=(-1e9,1e9) if cert.SANDFREE else tuple(1e9 if x is None else x for x in d['lack']); G=list(d['facts'].values())
    may={k:v for k,v in d['free'].items()}; rnd=0; best=None
    with Pool(4) as p:
        z=fit.Fit(d['lines'],may,G=G,reg=float(os.environ.get('REG','.3')),box={'R6c':(-12,0),'R8c':(-8,-2),'T6':(-6,0),'R6s':(-30,0),'R8s':(-30,0)}); z.first=float(os.environ.get('STEP','.2'))
        if os.environ.get('PRE'): z.preload(p,int(os.environ['PRE']),eps=-8); z.preload(p,int(os.environ['PRE']),eps=-25,steps=40); print(len(z.P),'pairs at the start',flush=True)
        save(z,d,dst)
        while time.time()-t0<secs:
            hot=set((e,n) for _,e,n in bad) if rnd else set(); W=[(dst,e,n,8,5,12 if (e,n) in hot else 3,random.randrange(1<<30)) for e,n in [(e,n) for e in EV for n in z.names+[g for g in d['facts'] if g!='FX']]+cert.caps(z.names) for _ in range(4 if (e,n) in hot and len(hot)<5 else 1)]; random.shuffle(W)
            R=p.map(many,W,chunksize=1); bad=sorted({(e,n):(w,e,n) for e,n,r,w,_ in sorted(R,key=lambda q:q[3]) if r=='sat'}.values(),reverse=True); un=[(e,n) for e,n,r,_,_ in R if r=='unknown']
            print('%4.0fs %d: %d broken, most %.1f; unknown %s | %s'%(time.time()-t0,rnd,len(bad),bad[0][0] if bad else 0,un,' '.join('%s/%s:%.1f'%(e,n,w) for w,e,n in bad)),flush=True)
            if not bad: print('NOTHING BREAKS' if not un else 'only unknown left'); break
            z.add([np.array(x) for r in R if r[0][:3]!='cap' for x in r[4]],p); z.caps([np.array(x) for r in R if r[0][:3]=='cap' for x in r[4]],cert.CAP); z.step=z.first; k=0
            while z.step>.02 and k<12:
                k+=1
                if not z.lp(z.step): z.step/=3
                elif z.score()==0: break
            g=z.gap()[0].max(1); print('        %d pairs, after LP most %.2f, sum %.0f'%(len(z.P),g.max(),g[g>.01].sum()),flush=True); left(z); save(z,d,dst); rnd+=1
        z.show()
