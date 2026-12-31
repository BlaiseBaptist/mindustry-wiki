"""poslp.py ROWS.npz OUT.npz SECONDS: the room max(0, P), P one sum of terms. A row may be met against P before the event or against 0; the easier one is chosen each round, then it is an LP."""
import sys,time,os,numpy as np,roomfind as R,maxlp as M
from scipy.optimize import linprog
from scipy.sparse import csr_matrix,hstack,eye
CAP=118.
def lack(c,GS,GT,An,k):   # what is missing in each row
    s,t=GS@c,GT@c; a=np.where(k<9,np.maximum(t,0)-np.maximum(s,0)+An,np.where(k==9,s-CAP,-t)); return np.maximum(a,0)
def rows(c,GS,GT,An,k,off=0.):
    s,t=GS@c,GT@c; zero=(k<9)&(An<=0)&(s<=off)     # against 0
    D=np.where((k<9)[:,None],np.where(zero[:,None],-GT,GS-GT),np.where((k==9)[:,None],-GS,GT)); return D,An,zero
def solve(D,need,c0,reg,tl=150):
    n,m=D.shape; A=csr_matrix(D); q=linprog(np.r_[np.full(2*m,reg),np.ones(n)],A_ub=hstack([-A,A,-eye(n)]).tocsr(),b_ub=-(need-D@c0),bounds=[(0,30)]*(2*m)+[(0,None)]*n,method='highs-ipm',options={'time_limit':tl}); return None if q.x is None else c0+q.x[:m]-q.x[m:2*m]
if __name__=='__main__':
    AS,An,GS,GT,k=M.data(sys.argv[1]); t0=time.time(); reg=float(os.environ.get('REG','.02')); c=np.zeros(R.G); 
    for n in ('z1<8+11','z2<8+22','z3<8+33','a<6+17','l<e+20'): c[R.N.index(n)]=1
    if len(sys.argv)>4: z=np.load(sys.argv[4]); c=z['c']
    last=1e9; it=0
    while time.time()-t0<float(sys.argv[3]):
        v=lack(c,GS,GT,An,k); print('%4.0fs left %.1f most %.2f, %d rows; |c| %.1f, %d weights, below 0: %d'%(time.time()-t0,v.sum(),v.max(),(v>.01).sum(),abs(c).sum(),(abs(c)>1e-4).sum(),((GS@c)<=0).sum()),flush=True); np.savez(sys.argv[2],c=c)
        if v.sum()<.01: break
        off=0 if it%2 else float(os.environ.get('OFF','0')); D,need,zero=rows(c,GS,GT,An,k,off); d=solve(D,need,np.zeros(R.G),reg); it+=1
        if d is None: print('no answer'); break
        c=d
    print(R.show(c)); v=lack(c,GS,GT,An,k)
    for r in np.argsort(-v)[:8]: print('%.1f'%v[r],R.K[k[r]],'V %.0f>%.0f'%(GS[r]@c,GT[r]@c),R.say(AS[r][:R.NV]))
