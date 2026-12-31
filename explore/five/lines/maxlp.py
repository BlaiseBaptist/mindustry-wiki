"""maxlp.py ROWS.npz OUT.npz J SECONDS: the room as a maximum of J sums. With the piece that is highest at each state before the event held fixed the weights are an LP, and no round can be worse than the one before."""
import sys,time,os,numpy as np,roomfind as R
from scipy.optimize import linprog
from scipy.sparse import csr_matrix,coo_matrix,hstack,eye,vstack
CAP=118.
def data(f):
    z=np.load(f); AS,An=z['AS'],z['An']; n=len(An); GS=np.array([R.g_of(a[:R.NV]) for a in AS]); GT=np.array([R.g_of(a[R.NV:-1]) for a in AS]); return AS,An,GS,GT,AS[:,-1]
def viol(c,GS,GT,An,k):
    vs,vt=np.maximum((GS@c.T).max(1),0),(GT@c.T).max(1); v=np.where(k<9,np.maximum(vt,0)-vs+An,np.where(k==9,vs-CAP,-vt)); return np.maximum(v,0)
def step(c,GS,GT,An,k,keep,reg,tr=None,near=25,tl=100):
    J=len(c); n=len(An); m=len(keep); GSk,GTk=GS[:,keep],GT[:,keep]; VS,VT=GS@c.T,GT@c.T; i=VS.argmax(1); it=VT.argmax(1); v0=viol(c,GS,GT,An,k); R_,C_,D_,b,own=[],[],[],[],[]; r=0; rows=[]
    for j in range(J):
        a=np.nonzero((k<9)&(VT[:,j]>VT.max(1)-near))[0]   # c_j.g(t) - c_i.g(s) <= -need + slack
        M=[csr_matrix((len(a),m)) for _ in range(J)]
        L=[]
        for q in range(J):
            A=np.zeros((len(a),m)); w=i[a]==q; A[w]-=GSk[a[w]]
            if q==j: A+=GTk[a]
            L.append(csr_matrix(A))
        rows.append(hstack(L)); b.append(-An[a]); own.append(a)
        a=np.nonzero((k==9)&(VS[:,j]>VS.max(1)-near))[0]; L=[csr_matrix(GSk[a]) if q==j else csr_matrix((len(a),m)) for q in range(J)]; rows.append(hstack(L)); b.append(np.full(len(a),CAP)); own.append(a)
        a=np.nonzero((k==10)&(it==j))[0]; L=[csr_matrix(-GTk[a]) if q==j else csr_matrix((len(a),m)) for q in range(J)]; rows.append(hstack(L)); b.append(np.zeros(len(a))); own.append(a)
    A=vstack(rows).tocsr(); b=np.concatenate(b); own=np.concatenate(own); N=len(b); SL=coo_matrix((-np.ones(N),(np.arange(N),own)),shape=(N,n)).tocsr(); x0=c[:,keep].ravel()
    b=b-A@x0; T=30 if tr is None else tr; M=hstack([A,-A,SL]).tocsr(); r=linprog(np.r_[np.full(2*J*m,reg),np.ones(n)],A_ub=M,b_ub=b,bounds=[(0,T)]*(2*J*m)+[(0,None)]*n,method='highs-ipm',options={'time_limit':tl})
    if r.x is None: return None
    c=c.copy(); c[:,keep]=(x0+r.x[:J*m]-r.x[J*m:2*J*m]).reshape(J,m); return c
if __name__=='__main__':
    AS,An,GS,GT,k=data(sys.argv[1]); J=int(sys.argv[3]); secs=float(sys.argv[4]); t0=time.time(); rng=np.random.default_rng(int(os.environ.get('SEED','0'))); n=len(An)
    x,s=R.lp(np.where((k<9)[:,None],GS-GT,np.where((k==9)[:,None],-GS,GT)),An); o=np.argsort(-abs(x)*(GS.std(0)+GT.std(0))); keep=o[:int(os.environ.get('M','130'))]; print('one sum: %.1f'%s.sum(),flush=True)
    SUB=int(os.environ.get('SUB','4000')); best=1e9
    c=np.tile(x,(max(J,1),1)); 
    for j in range(1,J): q=rng.choice(keep,4,replace=False); c[j][q]+=rng.normal(size=4)*2/(GS[:,q].std(0)+.1); c[j]-=0; c[j][R.N.index('1')]-=(GS@(c[j]-x)).mean()
    if os.environ.get('INIT')=='old':   # the lines of l5.json, as K - line, in the terms of roomlib.h
        P=[{'l<e+6':1},{'1':-12-116,'6':6.9,'a<40':2.9},{'1':70.9-55.5-40-.4*70+3,'8':2.9,'z1<40':1.487,'z2<40':1,'z1<60':-.06,'z2<80':.4},
           {'1':394,'A':-1.19,'6':2.35,'8':3.07,'R':-1.03,'E':-1.03,'r<200':-.3,'e<280':-.8},{'1':97,'A':-.97,'6':2.04},{'1':98,'8':3.29,'R':-1.04,'E':-1.11,'r<200':-1.04,'e<200':-.5}]
        c=np.zeros((len(P)+1,R.G)); J=len(P)+1; c[-1]=x; c[-1][R.N.index('1')]-=5
        for j,p_ in enumerate(P):
            for a_,b_ in p_.items(): c[j][R.N.index(a_)]=b_
        keep=np.array(sorted(set(keep)|{R.N.index(a_) for p_ in P for a_ in p_}))
    if os.environ.get('INIT','').endswith('.npz'): c=np.load(os.environ['INIT'])['c']; J=len(c); keep=np.array(sorted(set(keep)|set(np.nonzero(abs(c).max(0)>1e-6)[0])))
    while time.time()-t0<secs:
        v=viol(c,GS,GT,An,k); p=v+.05; I=np.arange(n) if n<=SUB else np.unique(np.concatenate([np.argsort(-v)[:SUB//2],rng.choice(n,SUB//2,replace=False,p=p/p.sum())])); print('%4.0fs left %.1f most %.2f, %d rows broken; pieces used %s'%(time.time()-t0,v.sum(),v.max(),(v>.01).sum(),np.bincount((GS@c.T).argmax(1),minlength=J)),flush=True)
        if v.sum()<best: best=v.sum(); np.savez(sys.argv[2],c=c)
        if v.sum()<.01: break
        d=step(c,GS[I],GT[I],An[I],k[I],keep,float(os.environ.get('REG','.001')),float(os.environ.get('TR','.5')))
        if d is None: print('no answer'); break
        for f in (1,.5,.2,.05):
            e=c+f*(d-c)
            if viol(e,GS,GT,An,k).sum()<v.sum()*1.0: c=e; break
        else: SUB=min(n,SUB*2); print('   no gain, now %d rows'%SUB)
