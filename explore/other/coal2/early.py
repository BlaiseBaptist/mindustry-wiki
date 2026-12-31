"""early.py LIM RICH SECONDS: is there Phi = sum c_i f_i (terms of early.cpp) with: slack T - n >= max(0, Phi) is kept by every event, Phi = 0 or less in the empty print, and coal is only lost under LIM when Phi pays for it?
LP against a climbing attacker. If the LP has no answer, it prints the steps that contradict each other."""
import sys,time,ctypes,numpy as np,os
from scipy.optimize import linprog
from scipy.sparse import csr_matrix
from multiprocessing import Pool
SP='/tmp/claude-0/s/762423458474/scratchpad/'; lib=ctypes.CDLL(SP+'early.so'); d=np.ctypeslib.ndpointer(np.float64,flags='C'); I=np.ctypeslib.ndpointer(np.int32,flags='C'); NV=26
lib.attack.argtypes=[d,ctypes.c_uint64,ctypes.c_int,ctypes.c_int,ctypes.c_double,d,d,I,I,ctypes.c_int]
def job(a):
    st,c,seed,tries,steps,eps=a; lib.setup(*st); nf=lib.nfeat(); cap=tries; r=np.zeros((cap,nf)); h=np.zeros(cap); f=np.zeros(cap,np.int32); s=np.zeros((cap,2*NV),np.int32); n=lib.attack(c,seed,tries,steps,eps,r,h,f,s,cap); return r[:n],h[:n],f[:n],s[:n]
def say(x): return 'l%d h%d a%d r%d e%d'%tuple(x[5:10])+' v'+''.join(map(str,x[10:18]))+' m%d R%d W%d x6 %d x8 %d u6 %d u8 %d b%d'%tuple(x[18:26])
if __name__=='__main__':
    lim,rich,secs=int(sys.argv[1]),int(sys.argv[2]),float(sys.argv[3]); st=(lim,rich,200); lib.setup(*st); nf=lib.nfeat(); A=np.zeros((0,nf)); b=np.zeros(0); K=np.zeros(0,int); X=np.zeros((0,2*NV),int); c=np.zeros(nf); t0=time.time(); seed=1; rd=0; heavy=1; tot=0
    z0=np.zeros(NV,np.int32); f0=np.zeros(nf); lib.feat.argtypes=[I,d]; lib.feat(z0,f0)
    with Pool(4) as p:
        while time.time()-t0<secs:
            R=p.map(job,[(st,c,seed+j,250,250*heavy,.5) for j in range(8)]); seed+=8; rd+=1; r,h,k,s=[np.concatenate([x[i] for x in R]) for i in range(4)]
            if rd%10==1: print('%3.0fs round %d rows %d broken %d heavy %d'%(time.time()-t0,rd,len(A),len(r),heavy),flush=True)
            if not len(r):
                if heavy<32: heavy*=2; continue
                print('%3.0fs NO BREAK FOUND, %d rows'%(time.time()-t0,len(A)),[(j,round(float(v),3)) for j,v in enumerate(c) if abs(v)>1e-4]); break
            tot+=len(r)
            A=np.concatenate([A,r]); b=np.concatenate([b,h]); K=np.concatenate([K,k]); X=np.concatenate([X,s]); n=len(A)
            M=np.hstack([np.vstack([A,f0[None]]),-np.vstack([A,f0[None]]),np.r_[-np.ones(n),0][:,None]])
            z=linprog(np.r_[np.full(2*nf,1e-3),1],csr_matrix(M),np.r_[b,0],bounds=[(0,2000)]+[(0,20)]*(nf-1)+[(0,2000)]+[(0,20)]*(nf-1)+[(0,None)],method='highs',options={'time_limit':40})
            if z.x is None: print('LP',z.message); break
            c=np.ascontiguousarray(z.x[:nf]-z.x[nf:2*nf])
            if z.x[-1]>.3:
                y=-z.ineqlin.marginals; print('%3.0fs NO SUCH PHI: worst break at least %.2f, %d rows'%(time.time()-t0,z.x[-1],n))
                for j in np.argsort(-y[:n])[:12]:
                    if y[j]>1e-5: print('  %.3f ev %d rhs %d'%(y[j],K[j],b[j]),say(X[j][:NV]),'\n        ->',say(X[j][NV:]))
                break
            if n>12000: sl=b-A@c; q=np.argsort(sl)[:8000]; A,b,K,X=A[q],b[q],K[q],X[q]
    np.savez(SP+'early-%d-%d.npz'%(lim,rich),c=c,rows=A,rhs=b,X=X,K=K)
