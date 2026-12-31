#!/usr/bin/env python3
"""fit.py: finds lines. The most lag allowed in a state is the least of the lines; each event must keep least(after) >= least(before) + change of L.
A line is given as {feature: start value} (kept), or (value, step) or a list of features it may use. Rounds: core.attack climbs to states that break the
lines; each state seen goes in with all its successors; an LP moves the free coefficients by small steps so that all states seen are kept, with
the line that is least before the event held fixed for that LP."""
import feats as F, numpy as np, time, scipy.sparse as sp
from scipy.optimize import linprog
from multiprocessing import Pool
def go(a): return F.attack(*a)
def go1(a): F.only(a[0]); F.assume(*LACK); return F.attack(*a[1:])
LSMAX=1e9   # L stands idle for sand only while the lag is at most this
LACK=(1e9,1e9)   # above so much L no smelter lacks (sand, coal)
TC=float(__import__('os').environ.get('TC') or -1e9)
def pairs(X):
    o=[]
    for x in X: o+=[np.r_[x,y] for y in F.succs(x)]
    return np.array(o)
def matf(X): return np.array([F.feat(x) for x in X])
def _pf(X): p=pairs(X); return p,matf(p[:,:F.V]),matf(p[:,F.V:2*F.V])
def limits(P): # the most L at which the event of a pair can happen
    o=np.full(len(P),1e9); k=P[:,-2]; x=np.nonzero((k>=1)&(k<=5)&(P[:,-1]==0))[0]; j=k[x]-1; o[x]=np.maximum(np.where(P[x,5+j]<2,np.where(j==0,LSMAX,LACK[0]),-1e9),np.where(P[x,j]<1,LACK[1],-1e9)); return o
class Fit:
    """D: name -> dict of the line now; may: name -> features the LP may change; box: feature -> (low, high)"""
    def __init__(z,D,may,box={},reg=.02,G=[],only=None):
        z.G=np.array([F.of(g) for g in G]) if len(G) else []; z.bits=sum(1<<j for j,k in enumerate(D) if only is None or k in only)
        z.names=list(D); z.A=np.array([F.of(D[k]) for k in z.names]); z.may=np.array([[ (f in may.get(k,())) for f in F.NAMES] for k in z.names]); z.lo=np.full(F.NF,-60.); z.hi=np.full(F.NF,60.)
        z.lo[-1],z.hi[-1]=-3000,3000
        for f,(a,b) in box.items(): z.lo[F.IX[f]]=a; z.hi[F.IX[f]]=b
        z.seen=set(); z.P=np.zeros((0,2*F.V+2),int); z.S=np.zeros((0,F.NF)); z.T=np.zeros((0,F.NF)); z.lim=np.zeros(0); z.reg=reg
    def add(z,X,pool):
        X=[x for x in X if x.tobytes() not in z.seen]; z.seen.update(x.tobytes() for x in X)
        if not X: return
        for p,s,t in pool.map(_pf,[X[i::4] for i in range(4) if X[i::4]]): z.P=np.vstack([z.P,p]); z.S=np.vstack([z.S,s]); z.T=np.vstack([z.T,t]); z.lim=np.r_[z.lim,limits(p)]
    def caps(z,X,CAP):   # smelters that stand still for coal: every line at least K - CAP. As a pair: S is so high that only lim counts
        X=[x for x in X if x.tobytes()+b'c' not in z.seen]; z.seen.update(x.tobytes()+b'c' for x in X)
        if not X: return
        T=matf(X); K=z.A[z.names.index('K'),-1]; S=np.zeros_like(T); S[:,-1]=1e4; fl=[len(F.m.STATE)+i for i in range(5)]; P=np.array([np.r_[x,x,20,0] for x in X])
        z.P=np.vstack([z.P,P]); z.S=np.vstack([z.S,S]); z.T=np.vstack([z.T,T]); z.lim=np.r_[z.lim,[K-CAP+sum(1-x[i] for i in fl) for x in X]]
    def keep(z): ok=(z.S@z.G.T).min(1)>=0; z.P,z.S,z.T,z.lim=z.P[ok],z.S[ok],z.T[ok],z.lim[ok]
    def gap(z,A=None): # of each pair and line: how far below what is needed
        A=z.A if A is None else A; b=z.S@A.T; g=np.minimum(b.min(1),z.lim)[:,None]+z.P[:,-1:]-z.T@A.T
        return g, np.where(b.min(1)<=z.lim,b.argmin(1),-1)
    def lp(z,step,near=80,cap=14000,big=30.):
        g,arg=z.gap(); I,J=np.nonzero(g>-near)
        if len(I)>cap: k=np.argsort(-g[I,J])[:cap//2]; r=np.random.choice(len(I),cap-cap//2,replace=False); k=np.unique(np.r_[k,r]); I,J=I[k],J[k]
        var=np.argwhere(z.may); vi=-np.ones(z.may.shape,int); vi[z.may]=np.arange(len(var)); nv=len(var); n=len(I); a=arg[I]; rhs=g[I,J].copy(); free=z.may.any(1)
        stuck=(rhs>0)&~free[J]&(a>=0)&~free[a]; k=np.nonzero(stuck)[0]   # a fixed line that breaks: another, free line must be the least before
        if len(k): b=z.S[I[k]]@z.A.T; b[:,~free]=1e9; a[k]=b.argmin(1); rhs[k]=b.min(1)+z.P[I[k],-1]-np.einsum('ij,ij->i',z.T[I[k]],z.A[J[k]])
        # needed: (T_i.A_j) - (S_i.A_a) >= gain ; variables d = change of coefficients
        R=[];C=[];D=[]
        for M,l,sg in ((z.T[I],J,-1.),(z.S[I],a,1.)):
            for q in range(len(z.names)):
                cols=np.nonzero(z.may[q])[0]; m=np.nonzero(l==q)[0]
                if len(cols) and len(m): B=sg*M[np.ix_(m,cols)]; r,c=np.nonzero(B); R.append(m[r]); C.append(vi[q,cols[c]]); D.append(B[r,c])
        G=sp.csr_matrix((np.concatenate(D),(np.concatenate(R),np.concatenate(C))),shape=(n,nv))
        now=z.A[z.may]; sc=np.array([200. if f==F.NF-1 else SC[f] for _,f in var])*step; lo=np.maximum(-sc,z.lo[var[:,1]]-now); hi=np.minimum(sc,z.hi[var[:,1]]-now); lo=np.minimum(lo,0); hi=np.maximum(hi,0)
        # d, slack, |d|, most
        E=sp.eye(nv,format='csr'); O=sp.csr_matrix((nv,n)); o1=sp.csr_matrix((nv,1))
        M=sp.vstack([sp.hstack([G,-sp.eye(n),sp.csr_matrix((n,nv)),sp.csr_matrix((n,1))]),sp.hstack([sp.csr_matrix((n,nv)),sp.eye(n),sp.csr_matrix((n,nv)),-np.ones((n,1))]),sp.hstack([E,O,-E,o1]),sp.hstack([-E,O,-E,o1])]).tocsr()
        b=np.r_[-rhs-MARGIN,np.zeros(n+2*nv)]; c=np.r_[np.zeros(nv),np.ones(n),z.reg/sc*step*n*.01,big]
        r=linprog(c,M,b,bounds=np.vstack([np.c_[lo,hi],np.c_[np.zeros(n+nv+1),np.full(n+nv+1,np.inf)]]),method='highs',options=dict(time_limit=20))
        if r.x is None: return False
        old=z.score(); A=z.A.copy(); d=r.x[:nv]
        for h in (1,.5,.25,.1):
            z.A=A.copy(); z.A[z.may]+=h*d
            if z.score()<old-1e-6: return True
        z.A=A; return False
    first=1.
    def preload(z,pool,n,eps=-6,steps=250): # states whose worst event nearly breaks a line, so that the LP does not spoil what holds
        r=pool.map(go1,[(z.bits,z.A,z.G,np.random.randint(1<<30),n//4,steps,eps,np.zeros((0,F.V),int)) for _ in range(4)]); z.add([x[:F.V].copy() for o,_ in r for x in o],pool)
    def score(z): g=z.gap()[0].max(1); g=g[g>.01]; return g.sum()+30*g.max() if len(g) else 0
    def run(z,secs,pool,tries=600,steps=300,lam=5,log=True,seeds=None,cap=250):
        t0=time.time(); r=0; clean=0
        while time.time()-t0<secs:
            sd=z.P[np.random.choice(len(z.P),min(len(z.P),4000),replace=False),:F.V] if len(z.P) else np.zeros((0,F.V),int)
            if seeds is not None: sd=np.vstack([sd,seeds])
            res=pool.map(go1,[(z.bits,z.A,z.G,np.random.randint(1<<30),tries*(8 if clean else 1),steps,.5,sd,lam) for _ in range(4)]); out=np.vstack([x[0] for x in res]); am=np.concatenate([x[1] for x in res])
            if not len(am):
                clean+=1
                if clean==3: print('clean three times'); return True
                continue
            clean=0; k=np.argsort(-am)[:cap//2]; k=np.unique(np.r_[k,np.random.choice(len(am),min(len(am),cap//2),replace=False)])
            z.add([x[:F.V].copy() for x in out[k]],pool); z.step=z.first
            while z.step>.05:
                if not z.lp(z.step): z.step/=3
                elif z.score()==0: break
                if time.time()-t0>secs: break
            if log: g=z.gap()[0].max(1); print('%3.0fs %d: %d of %d climbs break, most %.0f | %d pairs, after LP most %.1f sum %.0f'%(time.time()-t0,r,len(am),4*tries,am.max(),len(z.P),g.max(),g[g>.01].sum()),flush=True)
            r+=1
        return False
    def show(z,eps=.004):
        for k,a in zip(z.names,z.A): print('%-3s'%k,F.show(a,eps))
import os
MARGIN=float(os.environ.get('MARGIN','.05'))
SC=np.ones(F.NF)*.5
for a,i in F.IX.items():
    if a[0]=='R': SC[i]=1.
    if a[0]=='~' or a in 'uvb': SC[i]=8.
