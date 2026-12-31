"""grow.py LIM0 STEP RICH SECONDS: the early coal Phi a state must have had (early.cpp), kept as max(0, Phi). Starts from the jam line, which Z3 has shown kept, and raises LIM step by step.
Which form a row takes depends on Phi itself (Phi(t) <= Phi(s) + gain, or Phi(t) <= gain where Phi(s) < 0), so the forms are chosen anew from the current Phi in every round."""
import sys,time,numpy as np,early as E
from scipy.optimize import linprog
from scipy.sparse import csr_matrix
from multiprocessing import Pool
lib=E.lib; NV=26; lim,step,rich,secs=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),float(sys.argv[4]); lib.setup(lim,rich,200); nf=lib.nfeat(); lib.feat.argtypes=[E.I,E.d]
def feat(X): F=np.zeros((len(X),nf)); [lib.feat(np.ascontiguousarray(x,np.int32),F[i]) for i,x in enumerate(X)]; return F
c=np.zeros(nf); c[0],c[2],c[6],c[7],c[4],c[5],c[9]=-520,1,1,1,-1,-1,7; c[15+1]=-1   # h + 40 m + W - r - e - 520 + 7 x8 - vh
if len(sys.argv)>5: z=np.load(sys.argv[5]); c=z['c']
f0=feat(np.zeros((1,NV)))[0]
def Tot(X): return X[:,5:10].sum(1)+40*X[:,18]+X[:,20]
def solve(c,S,T,Fs,Ft,gain,loss,lim):
    p=Fs@c; Tt=Tot(T); A=np.zeros_like(Fs); b=np.zeros(len(S)); hi=(loss>0)&(Tt>=lim); lo=(loss>0)&~hi; a0=(loss==0)&(p>=0); a1=(loss==0)&~a0; w=Ft@c; h3=hi&(w+loss-p<w-(Tt-lim)); hi=hi&~h3
    A[a0]=Ft[a0]-Fs[a0]; b[a0]=gain[a0]; A[a1]=Ft[a1]; b[a1]=gain[a1]; A[hi]=Ft[hi]; b[hi]=(Tt-lim)[hi]; l2=lo&(w<=0); l3=(lo&(w>0))|h3; A[l2]=-Fs[l2]; b[l2]=-loss[l2]; A[l3]=Ft[l3]-Fs[l3]; b[l3]=-loss[l3]
    A=np.vstack([A,f0]); b=np.r_[b,0]; n=len(b); M=np.hstack([A,-A,-np.ones((n,1))]); r=linprog(np.r_[np.full(2*nf,3e-3),1],csr_matrix(M),b-A@c,bounds=[(0,300)]+[(0,4)]*(nf-1)+[(0,300)]+[(0,4)]*(nf-1)+[(0,None)],method='highs',options={'time_limit':30})
    return (c+r.x[:nf]-r.x[nf:2*nf],r.x[-1]) if r.x is not None else (None,None)
if __name__=='__main__':
    t0=time.time(); S=np.zeros((0,NV),np.int32); T=S.copy(); Fs=np.zeros((0,nf)); Ft=Fs.copy(); seed=1; heavy=1; bad=0; rd=0; hist=[]
    with Pool(4) as p:
        while time.time()-t0<secs:
            R=p.map(E.job,[((lim,rich,200),np.ascontiguousarray(c),seed+j,250,250*heavy,.5) for j in range(8)]); seed+=8; s=np.concatenate([x[3] for x in R]); rd+=1
            if not len(s):
                if heavy<8: heavy*=2; continue
                print('%3.0fs LIM %d: no break found (%d steps kept)'%(time.time()-t0,lim,len(S)),flush=True); np.savez(E.SP+'phi-%d.npz'%rich,c=c,lim=lim); lim+=step; heavy=1; bad=0; continue
            ns,nt=s[:,:NV],s[:,NV:]; S=np.vstack([S,ns]); T=np.vstack([T,nt]); Fs=np.vstack([Fs,feat(ns)]); Ft=np.vstack([Ft,feat(nt)])
            allv=(S[:,10:18].sum(1)==8); lost=np.where(allv,np.maximum(0,Tot(S)-Tot(T)-5+5,),0)  # T(s) - 5 + lam - loss = T(t), lam unknown: from W
            d=Tot(T)-Tot(S); k=T[:,18]-S[:,18]; # tick: T' = T - 5 + lam - loss (or + gain)
            loss=np.where(allv&(S[:,20]>=195)&(k==0)&(T[:,20]==200),np.clip(S[:,20]+5-200,0,5),0.); gain=np.where(allv&(d>0),d,0.)   # the worst rate, 5
            for _ in range(3): c2,v=solve(c,S,T,Fs,Ft,gain,loss,lim); c=c2 if c2 is not None else c
            hist.append(v); bad=bad+1 if v is None or v>.3 else 0
            if rd%12==0: print('%3.0fs LIM %d round %d: %d broken, %d steps, left %.2f'%(time.time()-t0,lim,rd,len(s),len(S),v if v is not None else -1),flush=True)
            if bad>25: print('stuck at LIM %d, left %.2f'%(lim,v)); break
            if len(S)>9000: q=np.random.default_rng(rd).choice(len(S),6000,replace=False); S,T,Fs,Ft=S[q],T[q],Fs[q],Ft[q]
    print([(j,round(float(v),2)) for j,v in enumerate(c) if abs(v)>1e-3])
