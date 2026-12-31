"""hinge.py THETA NEG SECONDS: is there U = sum c_i hinge_i that falls with every coal stop and rises with nothing (but a slower supply), for all states with T >= THETA,
and how small can its greatest value be? An LP (HiGHS) against hostile climbs (sep.cpp). A lower bound for these hinges until no break is found."""
import sys,time,ctypes,numpy as np,os,json
from scipy.optimize import linprog
from scipy.sparse import csr_matrix
from concurrent.futures import ThreadPoolExecutor
SP=os.environ.get('SEP','/tmp/claude-0/s/884342284361/scratchpad/c2/sep.so'); lib=ctypes.CDLL(SP)
d=np.ctypeslib.ndpointer(np.float64,flags='C'); i=np.ctypeslib.ndpointer(np.int32,flags='C')
lib.attack.argtypes=[d,ctypes.c_double,ctypes.c_uint64,ctypes.c_int,ctypes.c_int,ctypes.c_double,d,d,i,i,ctypes.c_int]; NF=lib.nfeat(); NV=26
def attack(c,B,seed,tries,steps,eps,cap=400):
    # each process its own copy: the library keeps its lists in globals
    r=np.zeros((cap,NF)); h=np.zeros(cap); f=np.zeros(cap,np.int32); s=np.zeros((cap,2*NV),np.int32); n=lib.attack(c,B,seed,tries,steps,eps,r,h,f,s,cap); return r[:n],h[:n],f[:n],s[:n]
def say(x): return ' '.join('%s%d'%(q,v) for q,v in zip(['l','h','a','r','e'],x[5:10]))+' v'+''.join(map(str,x[10:18]))+' m%d R%d W%d x6 %d x8 %d u6 %d u8 %d b%d'%tuple(x[18:26])
def job(a): lib.setup(*a[0]); return attack(*a[1:])
if __name__=='__main__':
    from multiprocessing import Pool
    th,neg,secs=int(sys.argv[1]),int(sys.argv[2]),float(sys.argv[3]); wm=int(os.environ.get('WMAX','200')); A=np.zeros((0,NF)); b=np.zeros(0); K=np.zeros(0,int); X=np.zeros((0,2*NV),int); c=np.zeros(NF); B=0; t0=time.time(); seed=1; rd=0
    with Pool(3) as p:
        while time.time()-t0<secs:
            R=p.map(job,[((th,neg,wm),c,B,seed+j,250,300,0.05) for j in range(6)]); seed+=6; rd+=1
            r=np.concatenate([x[0] for x in R]); h=np.concatenate([x[1] for x in R]); k=np.concatenate([x[2] for x in R]); s=np.concatenate([x[3] for x in R])
            if rd%8==0 or not len(r): print('round %d rows %d bound %.1f broken %d %.0fs'%(rd,len(A),B,len(r),time.time()-t0),flush=True)
            if not len(r): break
            A=np.concatenate([A,r]); b=np.concatenate([b,h]); K=np.concatenate([K,k]); X=np.concatenate([X,s])
            # decrease rows: a.c >= cost ; bound rows: a.c <= B
            M=np.where(K[:,None]==99,A,-A); ub=np.where(K>=98,0,-b); M=np.hstack([M,np.where(K==99,-1.,0.)[:,None]])
            z=linprog(np.r_[np.zeros(NF),1],csr_matrix(M),ub,bounds=[(-60,60)]*NF+[(0,2000)],method='highs')
            if z.status:
                # which steps contradict each other: the dual of the LP with slack
                n=len(A); w=linprog(np.r_[np.zeros(NF),1e-3,np.ones(n)],csr_matrix(np.hstack([M,-np.eye(n)])),ub,bounds=[(-60,60)]*NF+[(0,2000)]+[(0,None)]*n,method='highs'); y=w.x[NF+1:]; print('no such U; steps that contradict:',z.message)
                for j in np.argsort(-y)[:14]:
                    if y[j]>1e-6: print('%.2f ev %d cost %d'%(y[j],K[j],b[j]),say(X[j][:NV]),'->',say(X[j][NV:]))
                break
            c=np.ascontiguousarray(z.x[:-1]); B=z.x[-1]
            if len(A)>9000: sl=ub-M@z.x; keep=sl<np.sort(sl)[6000]; A,b,K,X=A[keep],b[keep],K[keep],X[keep]
    print('THETA %d: bound %.1f, %d rows'%(th,B,len(A)),[(j,round(v,2)) for j,v in enumerate(c) if abs(v)>1e-4][:60]); np.savez('/tmp/claude-0/s/884342284361/scratchpad/c2/hinge-%d-%d.npz'%(th,neg),c=c,B=B,X=X,K=K)
