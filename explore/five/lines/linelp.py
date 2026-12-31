"""linelp.py OUT.npz SECONDS [IN.npz]: the room as the highest of a few sums of the features of the lines (feats.py). It starts from the lines of l5.json, K - line, which every event keeps, and brings
the most room at a coal idle down step by step (CAP), each step an LP with the highest piece before each event held fixed; the attacker (linefind.cpp) brings the states."""
import ctypes as C,numpy as np,sys,time,os,json,feats as F
from scipy.optimize import linprog
from scipy.sparse import csr_matrix,hstack,vstack,eye,coo_matrix
from roomfind import say,K,NV
L=C.CDLL(os.environ.get('LLIB','/tmp/claude-0/s/884342284361/scratchpad/line.so')); G=L.count(); N=F.NAMES; assert len(N)==G,(len(N),G); P=lambda a:a.ctypes.data_as(C.c_void_p); EPS=float(os.environ.get('EPS','.01')); IX={n:i for i,n in enumerate(N)}
def fe(X): X=np.ascontiguousarray(X,np.int32); g=np.zeros((len(X),G)); L.evalf(P(X),len(X),P(g)); return g
def attack(c,cap,secs,seed,mx=20000):
    c=np.ascontiguousarray(c,float); L.pieces(len(c),P(c),int(cap)); need=np.zeros(mx); vi=np.zeros(mx); k=np.zeros(mx,np.int32); st=np.zeros((mx,2*NV),np.int32); w=np.zeros(11); n=L.climb(P(c[0]),C.c_double(secs),seed,P(need),P(vi),P(k),P(st),mx,C.c_double(EPS),P(w)); return need[:n],vi[:n],k[:n],st[:n],w
class Rows:
    def __init__(z): z.AS=np.zeros((0,2*NV+1),int); z.An=np.zeros(0); z.S=np.zeros((0,G)); z.T=np.zeros((0,G))
    def add(z,AS,An): AS=np.asarray(AS,int); z.AS=np.vstack([z.AS,AS]); z.An=np.r_[z.An,An]; z.S=np.vstack([z.S,fe(AS[:,:NV])]); z.T=np.vstack([z.T,fe(AS[:,NV:-1])]); z.k=z.AS[:,-1]
def viol(c,R,cap):
    s,t=(R.S@c.T).max(1),(R.T@c.T).max(1); s0=np.maximum(s,0); v=np.where(R.k<9,np.maximum(t,0)-s0+R.An,np.where(R.k==9,s-cap,-t)); v=np.where((R.k<9)&(s>=120)&(R.An<1),0,v); return np.maximum(v,0)
def step(c,R,cap,keep,tr,reg,near=30,I=None,tl=120):
    I=np.arange(len(R.An)) if I is None else I; J=len(c); m=len(keep); S,T,An,k=R.S[I],R.T[I],R.An[I],R.k[I]; n=len(I); VS,VT=S@c.T,T@c.T; i=VS.argmax(1); s=VS.max(1); it=VT.argmax(1); W=1/SC[keep]; Sk,Tk=S[:,keep]*W,T[:,keep]*W; z=np.zeros
    live=(k<9)&~((s>=130)&(An<1)); zero=(s<=0)&(An<=0); A=[]; b=[]; own=[]; e=lambda a:csr_matrix((len(a),m))
    for j in range(J):
        a=np.nonzero(live&(VT[:,j]>np.maximum(VT.max(1),0)-near))[0]; row=[]
        for q in range(J):
            M=np.zeros((len(a),m)); w=(i[a]==q)&~zero[a]; M[w]-=Sk[a[w]]; M=M+Tk[a] if q==j else M; row.append(csr_matrix(M))
        A.append(hstack(row)); b.append(-An[a]-(VT[a,j]-np.where(zero[a],0,s[a]))); own.append(a)
        a=np.nonzero((k==9)&(VS[:,j]>cap-near))[0]; A.append(hstack([csr_matrix(Sk[a]) if q==j else e(a) for q in range(J)])); b.append(cap-VS[a,j]); own.append(a)
        a=np.nonzero(((k==10)|((k<9)&(An>0)))&(it==j)&(k==10))[0]; A.append(hstack([csr_matrix(-Tk[a]) if q==j else e(a) for q in range(J)])); b.append(VT[a,j]); own.append(a)
    A=vstack(A).tocsr(); b=np.concatenate(b); own=np.concatenate(own); nn=len(b); SL=coo_matrix((-np.ones(nn),(np.arange(nn),own)),shape=(nn,n)).tocsr()
    r=linprog(np.r_[np.full(2*J*m,reg),np.ones(n)],A_ub=hstack([A,-A,SL]).tocsr(),b_ub=b,bounds=[(0,tr)]*(2*J*m)+[(0,None)]*n,method='highs-ipm',options={'time_limit':tl})
    if r.x is None: return None
    d=c.copy(); d[:,keep]+=(r.x[:J*m]-r.x[J*m:2*J*m]).reshape(J,m)*W; return d
SC=np.ones(G)
def old(f='l5.json'):
    D=json.load(open(f))['lines']; c=[]; Kc=D['K']
    for n in D:
        if n in ('K',): continue
        v=np.zeros(G)
        for a,b in Kc.items(): v[IX[a]]+=b
        for a,b in D[n].items(): v[IX[a]]-=b
        c.append(v)
    return np.array(c),[n for n in D if n not in ('K',)]
def show(c): return ' '.join('%s:%.3g'%(N[i],c[i]) for i in np.argsort(-abs(c)*np.where(SC>0,1,1)) if abs(c[i])>2e-3)
if __name__=='__main__':
    c,names=old(); R=Rows(); t0=time.time(); 
    need,vi,k,st,w=attack(c,1000,10,1); print('old lines, no cap:',len(vi),' '.join('%s:%.1f'%(a,b) for a,b in zip(K,w) if b>EPS)); need,vi,k,st,w=attack(c,118,10,1); print('old lines, cap 118:',len(vi),' '.join('%s:%.1f'%(a,b) for a,b in zip(K,w) if b>EPS))
    I=np.argsort(-vi)[:12]; [print('%.1f'%vi[i],K[k[i]],names[int((fe(st[i][None,:NV])@c.T).argmax())],say(st[i][:NV])) for i in I]
