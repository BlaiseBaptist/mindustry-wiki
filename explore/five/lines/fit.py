#!/usr/bin/env python3
"""fit.py: looks for lines. The most lag allowed in a state is the least of the lines. Each event must keep: least(after) >= least(before) + gain of L.
Rounds: core.attack finds states that break the lines; an LP then changes all coefficients of the free lines so that the states seen are kept,
with the line that is least before an event held fixed for that round. State in a .npz file, to go on later."""
import feats as F, numpy as np, sys, time, os, scipy.sparse as sp
from scipy.optimize import linprog
from multiprocessing import Pool
of=F.of
def fixed(K):
    Vc={('C'+x):1 for x in F.X}; Vc.update(belt=1,waitC=1,debtC=1)
    Vs={('S'+x):1 for x in F.X}; Vs.update(O=1,P=1,waitS=1,debtS=1)
    top={'~f'+x:1 for x in F.X}; top['1']=K
    return np.array([of(Vc),of(Vs),of(top)])
def go(a): return F.attack(*a)
def least(A,f): y=f@A.T; return y.min(1),y.argmin(1)
class Fit:
    def __init__(z,K,free,seeds=None):
        z.fix=fixed(K); z.free=np.array(free); z.rows={}; z.K=K; z.FS=np.zeros((0,F.NF)); z.FT=np.zeros((0,F.NF)); z.g=np.zeros(0); z.X=np.zeros((0,2*F.V+2),int); z.age=np.zeros(0)
        z.starts=np.array([F.feat(s) for s in start_states()])
    def all(z): return np.vstack([z.fix,z.free])
    def add(z,out):
        new=[]
        for r in out:
            k=r.tobytes()
            if k not in z.rows: z.rows[k]=1; new.append(r)
        if not new: return 0
        new=np.array(new); fs=np.array([F.feat(r[:F.V]) for r in new]); ft=np.array([F.feat(r[F.V:2*F.V]) for r in new])
        z.FS=np.vstack([z.FS,fs]); z.FT=np.vstack([z.FT,ft]); z.g=np.r_[z.g,new[:,2*F.V+1]]; z.X=np.vstack([z.X,new]); z.age=np.r_[z.age,np.zeros(len(new))]
        return len(new)
    def viol(z):
        A=z.all(); return least(A,z.FS)[0]+z.g-least(A,z.FT)[0]
    def lp(z,cmax,reg,step=None,near=60,cap=9000,margin=0.0):
        A=z.all(); nf=F.NF; nx=len(z.fix); nj=len(z.free); p,arg=least(A,z.FS); yt=z.FT@A.T; rows=[]  # rows: (sample, line after), those not far from tight
        gap=yt-(p+z.g)[:,None]; I,J=np.nonzero(gap<near)
        if len(I)>cap: k=np.argsort(gap[I,J])[:cap]; I,J=I[k],J[k]
        n=len(I); a=arg[I]; R=[];C=[];D=[]; rhs=z.g[I].astype(float)+margin
        # -(a_j.f(t)) + a_i.f(s) - slack <= -gain
        def put(rowidx,line,feat,sign):
            m_=line>=nx; r=rowidx[m_]; B=feat[m_]*sign; q=np.nonzero(B); R.append(r[q[0]]); C.append((line[m_][q[0]]-nx)*nf+q[1]); D.append(B[q])
        idx=np.arange(n); put(idx,J,z.FT[I],-1.); put(idx,a,z.FS[I],1.)
        b=-rhs.copy(); m1=J<nx; b[m1]+=np.einsum('ij,ij->i',z.FT[I][m1],A[J[m1]]); m2=a<nx; b[m2]-=np.einsum('ij,ij->i',z.FS[I][m2],A[a[m2]])
        # starts: a_j.f >= 0
        ns=len(z.starts); r0=n
        for j in range(nj):
            q=np.nonzero(z.starts); R.append(r0+j*ns+q[0]); C.append(j*nf+q[1]); D.append(-z.starts[q])
        nr=n+nj*ns; b=np.r_[b,np.zeros(nj*ns)]; nv=nj*nf
        # variables: coefficients, slack of each row, |coef - now|
        R.append(idx); C.append(nv+idx); D.append(-np.ones(n))
        M=sp.csr_matrix((np.concatenate(D),(np.concatenate(R),np.concatenate(C))),shape=(nr,nv+n+nv))
        E=sp.eye(nv,format='csr'); O=sp.csr_matrix((nv,n)); M=sp.vstack([M,sp.hstack([E,O,-E]),sp.hstack([-E,O,-E])]).tocsr(); now=z.free.ravel()*0
        b=np.r_[b,now,-now]; w=np.tile(REG,nj)*reg; c=np.r_[np.zeros(nv),np.ones(n),w]
        lo=np.tile(-CM,nj)*cmax; hi=np.tile(CM,nj)*cmax; lo[np.tile(F.IX['1']==np.arange(nf),nj)]=-3000; hi[np.tile(F.IX['1']==np.arange(nf),nj)]=6000
        if step is not None: lo=np.maximum(lo,z.free.ravel()-step*np.tile(CM,nj)-(np.tile(np.arange(nf)==F.IX['1'],nj)*200)); hi=np.minimum(hi,z.free.ravel()+step*np.tile(CM,nj)+(np.tile(np.arange(nf)==F.IX['1'],nj)*200))
        r=linprog(c,M,b,bounds=np.vstack([np.c_[lo,hi],np.c_[np.zeros(n),np.full(n,np.inf)],np.c_[np.zeros(nv),np.full(nv,np.inf)]]),method='highs-ipm' if n>4000 else 'highs',options=dict(time_limit=60))
        if r.x is None: return None
        z.free=r.x[:nv].reshape(nj,nf); return r.x[nv:nv+n].sum(),n
CM=np.ones(F.NF); REG=np.ones(F.NF)
for a,i in F.IX.items():
    if a[0]=='R': CM[i]=12; REG[i]=.05
    if a in('late','lead'): CM[i]=8; REG[i]=.1
    if a[0]=='~' or a in('u','v'): CM[i]=60; REG[i]=.02
    if a=='b': CM[i]=30; REG[i]=.02
    if a=='1': REG[i]=0.0005
def start_states():
    o=[]; ix={k:i for i,k in enumerate(F.m.VARS)}
    for i6 in range(3):
        for i8 in range(3):
            for b in (0,1):
                for u in (0,1): x=np.zeros(F.V,np.int32); x[len(F.m.STATE):]=1; x[ix['i6']]=i6; x[ix['i8']]=i8; x[ix['b']]=b; x[ix['u']]=u; o.append(x)
    return o
def run(z,secs,tries,steps,pool,cmax=4,reg=.02,step=1.0,log=True,save=None,seeds=None):
    t0=time.time(); k=0; best=None
    while time.time()-t0<secs:
        A=z.all(); sd=z.X[-6000:,:F.V] if len(z.X) else np.zeros((0,F.V),int)
        if seeds is not None: sd=np.vstack([sd,seeds]) if len(sd) else seeds
        res=pool.map(go,[(A,[],np.random.randint(1<<30),tries,steps,.5,sd) for _ in range(4)])
        out=np.vstack([r[0] for r in res]); am=np.concatenate([r[1] for r in res]); 
        if len(out)>1500: q=np.argsort(-am)[:300]; q=np.r_[q,np.random.choice(len(am),1200,replace=False)]; out=out[q]
        new=z.add(out)
        if log: print('%4.0fs round %d: %d of %d climbs break, most %.1f, median %.1f; %d samples'%(time.time()-t0,k,len(am),4*tries,am.max() if len(am) else 0,np.median(am) if len(am) else 0,len(z.X)),end=' ',flush=True)
        if not len(am): print('NONE'); return True
        prev=None
        for _ in range(3):
            r=z.lp(cmax,reg,step); v=z.viol(); s=v[v>.01].sum()
            if prev is not None and s>prev*.98: break
            prev=s
        if log: print('| after LP %.0f over %d samples, most %.1f'%(s,(v>.01).sum(),v.max()),flush=True)
        if save: np.savez(save,free=z.free,X=z.X,K=z.K)
        k+=1
    return False
def first():
    k8=lambda c:{'R8c':-c,'~f8':c}
    far={'Ca':1,'Cr':1,'Ce':1}
    L=[]
    L.append({**far,'R6c':-2.3,'R8c':-3.5,'~f6':2,'~f8':3,'1':1020})      # JB
    L.append({'Ca':4,'R6c':-9,'~f6':9,'~fa':-3,'1':1200})                   # JA
    L.append({'Ch<40':1,'Cr<40':1,'Ce<40':1,'R8c':-3,'~f8':3,'~fl':1,'~fa':1,'1':1140}) # JC
    L.append({'Cl':1,'Ch':1,'Ca':1,'Cr':1,'Ce':1,'late':-5,'~fk':5,'1':275}) # JS
    L.append({'Cl':1,'belt':1,'waitC':1,'debtC':1,'1':890})                  # JL
    L.append({'Cl':1,'late':-5,'~fk':5,'1':1120})                            # J2
    L.append({'Sa':1,'Sr':1,'R6s':-1.2,'R8s':-1.8,'~f6':1.2,'~f8':1.8,'1':950})
    L.append({'Sh':1,'Se':1,'Sl':1,'Sa':1,'Sr':1,'P':1,'O':1,'1':200})
    L.append({'Sa':2,'R6s':-3,'~f6':3,'1':1100})
    L.append({'Sr':2,'R8s':-4,'~f8':4,'1':1100})
    L.append({'Sl':1,'1':900}); L.append({'Se':1,'1':900})
    return [of(d) for d in L]
if __name__=='__main__':
    secs=float(sys.argv[1]); save=sys.argv[2]; K=float(sys.argv[3]) if len(sys.argv)>3 else 1250
    if os.path.exists(save): d=np.load(save); z=Fit(K,d['free']); z.add(d['X'])
    else: z=Fit(K,first())
    with Pool(4) as pool: run(z,secs,1500,300,pool,save=save)
    for a in z.free: print(F.show(a,.01))
