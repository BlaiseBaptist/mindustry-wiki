"""hinge.py OUT.npz SECONDS ROWS.npz [IN.npz]: the room V = sum c_k max(0, a_k.B + t_k). The LP gives the weights; its prices choose new terms (column generation); a climbing attacker (hingefind.cpp) and Z3 (hingez3.py) give new states."""
import ctypes as C,numpy as np,sys,time,os,json
from scipy.optimize import linprog
from scipy.sparse import csr_matrix,hstack,eye
from roomfind import say,K,NV
L=C.CDLL(os.environ.get('HLIB','/tmp/claude-0/s/884342284361/scratchpad/hinge.so')); L.name.restype=C.c_char_p; NB=L.nbase(); BN=[L.name(i).decode() for i in range(NB)]; BIT=np.array([n in ('A10','L10','H10','v','w=0','cx=cn','h>r','r>h') or n[:2] in('i6','i8') or n[0]=='k' for n in BN]); CAP=118.
P=lambda a:a.ctypes.data_as(C.c_void_p); EPS=float(os.environ.get('EPS','.003')); REG=float(os.environ.get('REG','.003'))
def base(X): X=np.ascontiguousarray(X,np.int32); g=np.zeros((len(X),NB)); L.basev(P(X),len(X),P(g)); return g
def attack(A,t,c,secs,seed,mx=20000):
    L.terms(len(t),P(np.ascontiguousarray(A,float)),P(np.ascontiguousarray(t,float))); need=np.zeros(mx); vi=np.zeros(mx); k=np.zeros(mx,np.int32); st=np.zeros((mx,2*NV),np.int32); w=np.zeros(11)
    n=L.climb(P(np.ascontiguousarray(c,float)),C.c_double(secs),seed,P(need),P(vi),P(k),P(st),mx,C.c_double(EPS),P(w)); return need[:n],vi[:n],k[:n],st[:n],w
class Rows:
    def __init__(z): z.AS=np.zeros((0,2*NV+1),int); z.An=np.zeros(0); z.S=np.zeros((0,NB)); z.T=np.zeros((0,NB))
    def add(z,AS,An): AS=np.asarray(AS,int); z.AS=np.vstack([z.AS,AS]); z.An=np.r_[z.An,An]; z.S=np.vstack([z.S,base(AS[:,:NV])]); z.T=np.vstack([z.T,base(AS[:,NV:-1])]); z.k=z.AS[:,-1]
    def keep(z,I): z.AS,z.An,z.S,z.T=z.AS[I],z.An[I],z.S[I],z.T[I]; z.k=z.AS[:,-1]
    def col(z,A,t,I=slice(None)):   # rows x terms
        s=np.maximum(z.S[I]@A.T+t,0); u=np.maximum(z.T[I]@A.T+t,0); k=z.k[I][:,None]; return np.where(k<9,s-u,np.where(k==9,-s,u))
def lp(D,need,reg,c0):
    n,m=D.shape; A=csr_matrix(D); M=hstack([-A,A,-eye(n)]).tocsr(); nd=need-D@c0; r=linprog(np.r_[reg,reg,np.ones(n)],A_ub=M,b_ub=-nd,bounds=[(0,20)]*(2*m)+[(0,None)]*n,method='highs-ipm',options={'time_limit':200}); 
    if r.x is None: return None
    return c0+r.x[:m]-r.x[m:2*m],r.x[2*m:],-r.ineqlin.marginals
def start():
    I=BN.index; A=[]; t=[]; c=[]
    def f(w_,b_,**k):
        a=np.zeros(NB)
        for n,v in k.items(): a[I({'E1':'ee'}.get(n,n))]=v
        A.append(a); t.append(b_); c.append(w_)
    f(1,0,v8=1,z1=-1); f(1,11,v8=1,z2=-1); f(1,22,v8=1,z3=-1); f(1,0,v6=1,a=-1); f(1,0,ee=1,l=-1); f(0,1)
    for z in ('s','q','S','D'):
        for i in (1,2,3):
            for b in (-29,-18,-7,0,4,11,22,33): f(0,b,**{'v8':1,z+str(i):-1})
    for n in 'larheXY': 
        if n in BN:
            for b in (20,40,80,120,200,300): f(0,b,**{n:-1})
    for b in (-23,-12,0,10,17): f(0,b,v6=1,A=-1); f(0,b,v6=1,a=-1); f(0,b,ee=1,l=-1); f(0,b,eh=1,h=-1)
    for b in (0,40,80,150): f(0,b,mn=-1); f(0,b,mx=-1); f(0,b,mx=-1,mn=-1); f(0,b,w=1); f(0,b,w=-1); f(0,b,T=-1); f(0,b,h=-1,r=-1,e=-1,ba=-1)
    return np.array(A),np.array(t,float),np.array(c,float)
CO=np.array([-2,-1,-1,-1,1,1,1,2]); 
def price(R,u,rng,count,rounds=60):   # new terms with the greatest |u.D|
    I=np.nonzero(u>1e-7)[0]; S,T,k,w=R.S[I],R.T[I],R.k[I],u[I]; m=1500; sc=np.where(BIT,40,1.); S=S*sc; T=T*sc   # bits count 40
    ws=np.where(k==9,-w,np.where(k<9,w,0)); wt=np.where(k==9,0,np.where(k<9,-w,w))
    def score(A,t): return ws@np.maximum(S@A.T+t,0)+wt@np.maximum(T@A.T+t,0)
    A=np.zeros((m,NB)); 
    for i in range(m): q=rng.choice(NB,rng.integers(1,4),replace=False); A[i,q]=rng.choice(CO,len(q))
    r=rng.integers(0,len(I),m); t=-np.einsum('ij,ij->i',A,np.where(rng.random(m)[:,None]<.5,S[r],T[r]))+rng.choice([0,1,5,11,20,40],m); t=np.round(t*11)/11; v=abs(score(A,t))
    for _ in range(rounds):
        B=A.copy(); b=t.copy(); w1=rng.random(m)
        for i in range(m):
            if w1[i]<.45: b[i]+=rng.choice([-40,-20,-11,-5,-1,1,5,11,20,40])
            elif w1[i]<.8: q=rng.integers(NB); B[i,q]=rng.choice(CO) if np.count_nonzero(B[i])<4 else 0
            elif w1[i]<.9: q=np.nonzero(B[i])[0]; B[i,rng.choice(q)]=0 if len(q)>1 else 1
            else: r=rng.integers(len(I)); b[i]=-(B[i]@(S[r] if rng.random()<.5 else T[r]))
        b=np.round(b*11)/11; x=abs(score(B,b)); g=x>v; A[g],t[g],v[g]=B[g],b[g],x[g]
    cost=v/(1+.15*(np.count_nonzero(A,axis=1)-1)); o=np.argsort(-cost); out=[]; seen=set()
    for i in o:
        key=round(v[i],3)
        if key in seen: continue
        seen.add(key); out.append(i)
        if len(out)>=count: break
    return A[out]*sc,t[out],v[out]
def text(A,t,c):
    o=np.argsort(-abs(c)); return '\n'.join('%8.3f * (%s %+g)+'%(c[i],' '.join('%+g %s'%(A[i,j],BN[j]) for j in np.nonzero(A[i])[0]),round(t[i],3)) for i in o if abs(c[i])>1e-3)
def save(f,A,t,c,R): np.savez(f,A=A,t=t,c=c,AS=R.AS,An=R.An)
def main():
    out,secs=sys.argv[1],float(sys.argv[2]); R=Rows(); z=np.load(sys.argv[3]); R.add(z['AS'],z['An']); A,t,c=start(); t0=time.time(); rng=np.random.default_rng(int(os.environ.get('SEED','1'))); 
    if len(sys.argv)>4: z=np.load(sys.argv[4]); A,t,c=z['A'],z['t'],z['c']; R.add(z['AS'],z['An']) if 'AS' in z and len(z['AS']) else 0
    ATT=float(os.environ.get('ATT','6')); r=0; MAXR=int(os.environ.get('MAXR','5000')); FULL=R
    while time.time()-t0<secs:
        # the rows that matter: broken or nearly
        for inner in range(int(os.environ.get('INNER','6'))):
            g=np.concatenate([R.col(A,t,slice(i,i+4000))@c for i in range(0,len(R.An),4000)])-R.An; o=np.argsort(g); I=np.unique(np.r_[o[:MAXR*2//3],rng.choice(len(g),min(len(g),MAXR//3),replace=False)]); D=R.col(A,t,I); reg=REG*(1+.15*(np.count_nonzero(A,axis=1)-1)); reg[c==0]*=1
            t1=time.time(); x=lp(D,R.An[I],reg,np.zeros(len(c)))
            if x is None: print('no LP'); break
            c,s,u=x; g2=np.concatenate([R.col(A,t,slice(i,i+4000))@c for i in range(0,len(R.An),4000)])-R.An; lack=np.maximum(-g2,0); used=abs(c)>1e-6
            print('%4.0fs %d.%d: %d rows, %d terms, %d used; left %.2f (LP rows %.2f), most %.2f, LP %.0fs'%(time.time()-t0,r,inner,len(R.An),len(c),used.sum(),lack.sum(),s.sum(),lack.max(),time.time()-t1),flush=True); save(out,A[used],t[used],c[used],R)
            if s.sum()<.02 and lack.max()>.02: continue
            if s.sum()<.02: break
            if os.environ.get('NOATT') and inner==int(os.environ.get('INNER','6'))-1: print(text(A,t,c)); return
            U=np.zeros(len(R.An)); U[I]=u; NA,Nt,v=price(R,U,rng,int(os.environ.get('NEW','30'))); print('        new terms worth %.3f .. %.3f'%(v[0],v[-1]),flush=True)
            if v[0]<REG*1.02: break; idle=~used; q=np.nonzero(used|(rng.random(len(c))<.5))[0] if len(c)>220 else np.arange(len(c)); A,t,c=np.vstack([A[q],NA]),np.r_[t[q],Nt],np.r_[c[q],np.zeros(len(NA))]
        need,vi,k,st,w=attack(A,t,c,ATT,1000*r+int(os.environ.get('SEED','1'))); pick=[]
        for e in range(11):
            I=np.nonzero(k==e)[0]
            if len(I): pick+=list(I[np.argsort(-vi[I])[:80]])+list(rng.choice(I,min(len(I),200),replace=False))
        pick=sorted(set(pick)); print('%4.0fs %d: climb %d | %s'%(time.time()-t0,r,len(vi),' '.join('%s:%.1f'%(a,b) for a,b in zip(K,w) if b>EPS)),flush=True)
        if len(pick): R.add(np.hstack([st[pick],k[pick][:,None]]),need[pick])
        elif ATT>30: print('NOTHING FOUND'); break
        else: ATT*=2
        r+=1
    print(text(A,t,c))
if __name__=='__main__': main()
