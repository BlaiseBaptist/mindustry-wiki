"""roomcegis.py OUT.json SECONDS [IN.json]: LP for the weights (roomfind.lp), Z3 for the states that break them (roomz3), and round again until Z3 finds none. Env N: states an event; ALLOW: names of terms, by regular expression."""
import sys,json,time,os,random,re,numpy as np,roomfind as R,roomz3 as Z,model as m,feats as F,cert
from z3 import *
from multiprocessing import Pool
EV=[e for e in m.events(m.st(''),m.st("'")) if e not in 'PO']; N=int(os.environ.get('N','8')); KI={e:R.K.index(e[0]) if e!='tick' else 0 for e in EV}
def some(a):
    c,ev,lam,seed=a; r=random.Random(seed); Q=11*Z.den(c); s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',int(os.environ.get('ZT','8000'))); S.add(m.rng(s),m.events(s,t,lam)[ev]); T=dict(F.terms(s)); mx,mn=Z.mx,Z.mn
    for d in json.load(open(Z.FACTS))['facts'].values(): S.add(cert.linear(d,T)[0]>=0)
    V0,V1=Z.room(c,s),Z.room(c,t); r0=mn(mx(V0,0),120*Q); r1=mn(mx(V1,0),120*Q); S.add(Q*cert.stock(t)+r1>Z.TB*Q); out=[]; res='unsat'
    if ev=='tick': parts=[(KI[ev],lam-5,r1-r0-(5-lam)*Q)]
    elif ev[-1]=='-': parts=[(KI[ev],1,If(s['s'+ev[0]]>=2,r1-r0+Q,-1)),(9,-118,If(s['s'+ev[0]]>=2,V0-118*Q,-1)),(10,0,If(s['s'+ev[0]]>=2,-V1,-1)),(KI[ev],0,If(s['s'+ev[0]]<2,r1-r0,-1))]
    else: parts=[(KI[ev],0,r1-r0)]
    worst=0
    for k,g,b in parts:
        S.push(); S.add(b>0); q=S.check()
        if q!=unsat: res=str(q)
        lo=0; tries=0
        while q==sat and tries<N:
            M=S.model(); v=lambda z:[M.eval(z[x],model_completion=True).as_long() for x in m.VARS]; w=M.eval(b).as_long(); worst=max(worst,w/Q); out.append((v(s)+v(t)+[k],g)); tries+=1; lo=max(lo,w); S.pop(); S.push()
            if tries<4: S.add(b>=min(2*lo,lo+20*Q))
            else:
                S.add(b>=max(1,int(lo*r.random())))
                for x in r.sample(m.VARS[:33],3): u=M.eval(s[x],model_completion=True).as_long(); S.add(r.choice([s[x]!=u,s[x]>u,s[x]<u]))
            q=S.check()
            if q==unsat and tries<4: S.pop(); S.push(); S.add(b>=lo//2+1,Or(*[s[x]!=M.eval(s[x],model_completion=True) for x in m.VARS[:5]])); q=S.check(); tries=max(tries,4)
        S.pop()
    return ev,lam,res,worst,out
if __name__=='__main__':
    out,secs=sys.argv[1],float(sys.argv[2]); AS=np.zeros((0,2*R.NV+1),int); An=np.zeros(0); RF=out+'.npz'; t0=time.time(); r=0; AL=os.environ.get('ALLOW')
    if os.path.exists(RF): z=np.load(RF); AS,An=z['AS'],z['An']
    AD=R.rows(AS,R.G) if len(AS) else np.zeros((0,R.G)); keep=np.array([not AL or bool(re.fullmatch(AL,n)) for n in R.N]); c=json.load(open(sys.argv[3])) if len(sys.argv)>3 else {'z1<8+0':1,'z2<8+11':1,'z3<8+22':1,'a<6+0':1,'l<e+6':1}
    PRI=json.loads(os.environ.get('PRIOR','{"z1<8+11":1,"z2<8+22":1,"z3<8+33":1,"a<6+17":1,"l<e+20":1}')); c0=np.array([PRI.get(n,0.) for n in R.N]); full=np.array([c.get(n,0.) for n in R.N]); ATT=float(os.environ.get('ATT','4')); rng=np.random.default_rng(1)
    with Pool(4) as p:
        while time.time()-t0<secs:
            t1=time.time(); D,need,vi,k,st,w=R.attack(full,ATT,r+random.randrange(1<<20)); pick=[]
            for e in range(11):
                I=np.nonzero(k==e)[0]
                if len(I): pick+=list(I[np.argsort(-vi[I])[:70]])+list(rng.choice(I,min(len(I),200),replace=False))
            pick=sorted(set(pick)); how='climb %d'%len(vi); say=' '.join('%s:%.1f'%(a,b) for a,b in zip(R.K,w) if b>R.EPS)
            if len(pick)<int(os.environ.get('FEW','12')):
                W=[(c,e,l,random.randrange(1<<30)) for e in EV for l in ((5,random.randrange(5)) if e=='tick' else (5,))]; A=p.map(some,W,chunksize=1); bad=[a for a in A if a[2]!='unsat']; X=[x for a in A for x in a[4]]
                how+=' Z3 %d'%len(X); say+=' | '+(' '.join('%s%s:%.1f%s'%(a[0],a[1] if a[1]<5 else '',a[3],'' if a[2]=='sat' else '?') for a in bad) or 'NOTHING BREAKS')
                if X: ns=np.array([x[0] for x in X]); AS=np.vstack([AS,ns]); An=np.concatenate([An,[x[1] for x in X]]); AD=np.vstack([AD,R.rows(ns,R.G)])
                elif not len(pick): print('%4.0fs %d: %s | %s'%(time.time()-t0,r,how,say)); break
            print('%4.0fs %d: %.0fs %s | %s'%(time.time()-t0,r,time.time()-t1,how,say),flush=True)
            if len(pick): AS=np.vstack([AS,np.hstack([st[pick],k[pick][:,None]])]); An=np.concatenate([An,need[pick]]); AD=np.vstack([AD,D[pick]])
            _,u=np.unique(np.round(np.hstack([AD,An[:,None]]),4),axis=0,return_index=True); AD,An,AS=AD[u],An[u],AS[u]; np.savez(RF,AS=AS,An=An); t1=time.time()
            x,s=R.lp(AD[:,keep],An,c0[keep])
            if x is None: print('no LP answer'); break
            full=np.zeros(R.G); full[keep]=np.round(x,4); c={n:float(v) for n,v in zip(R.N,full) if abs(v)>1e-3}; json.dump(c,open(out,'w')); r+=1
            print('      LP %.0fs, %d rows, left %.2f (most %.2f), weights %d, off %.1f'%(time.time()-t1,len(An),s.sum(),s.max(),len(c),abs(full-c0).sum()),flush=True)
            for i in np.argsort(-s)[:2]:
                if s[i]>.05: print('        stuck %.2f'%s[i],R.K[AS[i][-1]],R.say(AS[i][:R.NV]),'\n                  >',R.say(AS[i][R.NV:-1]))
    print(R.show(np.array([c.get(n,0) for n in R.N])))
