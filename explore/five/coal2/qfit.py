"""qfit.py LIM J SECONDS OUT [IN]: lines n <= c_j . F(s) beside the count and the facts, found by Z3 (breaks) and an LP (weights). Weights in 1/20."""
import sys,time,random,json,os,numpy as np
A=sys.argv[1:]; LIM=int(A[0]) if A else 1500; sys.argv=['x',str(LIM-104),str(LIM)]
import set4 as S,rules as r,jam3
from z3 import *
from multiprocessing import Pool
from scipy.optimize import linprog
mn,mx=r.mn,r.mx; N=20
class Py:   # the same terms on numbers
    pass
def feats(s,num=False):
    mn_=(lambda a,b:min(a,b)) if num else mn; mx_=(lambda a,b:max(a,b)) if num else mx; if_=(lambda c,a,b:a if c else b) if num else If
    l,h,a,q,e=[s['y'+x] for x in 'lhare']; lo=mn_(q,e); hi=mx_(q,e); D=mx_(361-h,0); B=mx_(s['R']+s['vk'],8); Z=s['W']+8*B
    lo3=mn_(h,lo); top=mx_(h,hi); mid=h+q+e-lo3-top; md=lambda k: mn_(k,mx_(0,k)) 
    f=dict(one=1,a=a,r=q,e=e,lo=lo,r360=mn_(q,360),e360=mn_(e,360),r280=mn_(q,280),e280=mn_(e,280),a360=mn_(a,360),a200=mn_(a,200),rh=mn_(q,h-40),eh=mn_(e,h-40),r_h=mn_(q,h),e_h=mn_(e,h),D=D,D2=mx_(281-h,0),D3=mx_(201-h,0),DL=mx_(361-l,0),
      Z190=mx_(Z-190,0),Z230=mx_(Z-230,0),x8=s['x8'],x6=s['x6'],u8=s['u8'],u6=s['u6'],b=s['b'],vl=1-s['vl'],vh=1-s['vh'],va=1-s['va'],vr=1-s['vr'],ve=1-s['ve'],lo3=lo3,mid=mid,mid280=mn_(mid,280),W=s['W'],m=40*s['m'],h=h,l=l,B=B,
      x86=mn_(s['x8'],s['x6']),afull=if_(s['ca']==10,1,0),rtie=if_(s['cr']>=s['ch'],1,0),etie=if_(s['ce']>=s['ch'],1,0))
    return f
NM=list(feats(r.st('q'))); G=len(NM)
def cnt(s,num=False):
    mx_=max if num else mx; T=sum(s['y'+x] for x in 'lhare')+40*s['m']+s['W']; return T-mx_(0,s['W']+5*(mx_(s['R']+s['vk'],8)-8)-200)-s['n']
def val(c,F): return Sum([int(round(w*N))*F[k] for w,k in zip(c,NM) if int(round(w*N))])
def FX(s): return [g for n,g in S.inv(s) if n[0]!='D' and n not in('Ll','stopl','lim','jam')]
EVS=[e for e in r.events(r.st(''),r.st('_')) if not(e[:4]=='tick' and e[4] not in '05') and e[:4]!='wait']
def ask(a):
    C,j,ev,lim,k,seed=a; R=random.Random(seed); s,t=r.st(''),r.st('_'); O=SolverFor('QF_LIA'); O.set('timeout',8000); O.set('random_seed',seed%1000); Fs,Ft=feats(s),feats(t); O.add(r.rng(s),r.rng(t),r.events(s,t)[ev],*FX(s),t['n']<=lim,s['n']>=300)
    for c in C: O.add(N*s['n']<=val(c,Fs))
    g=(N*t['n']-val(C[j],Ft)) if j<len(C) else -N*cnt(t); O.add(g>0); out=[]
    def take():
        M=O.model(); out.append([[M.eval(z[v],model_completion=True).as_long() for v in r.VARS] for z in (s,t)]); return M.eval(g).as_long()
    q=O.check()
    if q!=sat: return ev,j,str(q),0,out
    w=take(); hi=300*N
    for _ in range(4):
        md=(w+hi)//2; O.push(); O.add(g>=md); q=O.check(); 
        if q==sat: w=max(md,take())
        else: hi=md
        O.pop()
        if hi-w<N: break
    for _ in range(k):
        O.push(); O.add(g>=max(1,int(w*R.random())))
        for v in R.sample(r.VARS,3): x=R.choice(out)[0][r.VARS.index(v)]; O.add(R.choice([s[v]!=x,s[v]>x,s[v]<x]))
        if O.check()==sat: take()
        O.pop()
    return ev,j,'sat',w/N,out
def num(x): return dict(zip(r.VARS,x))
class Rows:
    def __init__(z): z.S=np.zeros((0,G)); z.T=np.zeros((0,G)); z.sn=np.zeros(0); z.tn=np.zeros(0); z.cs=np.zeros(0); z.ct=np.zeros(0); z.X=[]; z.seen=set()
    def add(z,P):
        for a,b in P:
            k=(tuple(a),tuple(b))
            if k in z.seen: continue
            z.seen.add(k); s,t=num(a),num(b); fs,ft=feats(s,True),feats(t,True); z.S=np.vstack([z.S,[fs[k] for k in NM]]); z.T=np.vstack([z.T,[ft[k] for k in NM]]); z.sn=np.r_[z.sn,s['n']]; z.tn=np.r_[z.tn,t['n']]; z.cs=np.r_[z.cs,cnt(s,True)]; z.ct=np.r_[z.ct,cnt(t,True)]; z.X.append((a,b))
def viol(R,C):
    s=R.S@C.T-R.sn[:,None]; t=np.hstack([R.T@C.T-R.tn[:,None],R.ct[:,None]]); base=np.minimum(np.minimum(s.min(1),R.cs),1e9); return np.where((base>=-.001)[:,None],np.maximum(-t,0),0),s,t
MG=float(os.environ.get('MG','.6')); FREE=[k for k in NM if k not in os.environ.get('NO','').split(',')]; SCL=np.array([100. if k in('one',) else 20. if k in('afull','rtie','etie','b') else 1. if k in('x8','x6','u8','u6','B','x86') or k[0]=='v' else .3 for k in NM])
def lp(R,C,step,reg,near=60,cap=6000):
    v,s,t=viol(R,C); J=len(C); base=np.minimum(s.min(1),R.cs); I,Q=np.nonzero((base[:,None]>=-near)&(t<near)&np.r_[np.ones(J,bool),True][None,:])
    # a row: after line Q (or the count): t_Q >= min over lines before: choose the active one i.  or, for the count, some line before must be below 0
    if len(I)>cap: k=np.random.choice(len(I),cap,replace=False); w=np.argsort(-v[I,Q])[:cap//3]; k=np.unique(np.r_[k,w]); I,Q=I[k],Q[k]
    ss=np.hstack([s,R.cs[:,None]]); ia=ss.argmin(1)[I]; n=len(I); nv=J*G; 
    cq=Q==J; ia=np.where(cq,s.argmin(1)[I],ia)
    M=np.zeros((n,nv)); b=np.zeros(n)
    for j in range(J):
        w=Q==j; M[np.ix_(w,range(j*G,j*G+G))]-=R.T[I[w]]
        w=ia==j; M[np.ix_(w,range(j*G,j*G+G))]+=R.S[I[w]]
    b=t[I,Q]-ss[I,ia]; b=np.where(cq,t[I,Q]-s[I,np.minimum(ia,J-1)],b)
    sc=np.tile(SCL,J)*step; fr=np.tile(np.isin(NM,FREE),J); sc=np.where(fr,sc,0)
    r_=linprog(np.r_[np.zeros(nv),np.ones(n),np.tile(reg/SCL,J)],np.block([[M,-np.eye(n),np.zeros((n,nv))],[np.eye(nv),np.zeros((nv,n)),-np.eye(nv)],[-np.eye(nv),np.zeros((nv,n)),-np.eye(nv)]]),np.r_[b-MG,-C.ravel(),C.ravel()],bounds=np.vstack([np.c_[-sc,sc],np.c_[np.zeros(n+nv),np.full(n+nv,np.inf)]]),method='highs',options=dict(time_limit=20))
    if r_.x is None: return C,False
    old=score(R,C,reg)
    for h in (1,.5,.25,.1):
        D=C+h*r_.x[:nv].reshape(J,G)
        if score(R,D,reg)<old-1e-6: return D,True
    return C,False
def score(R,C,reg): v=viol(R,C)[0]; return v.sum()+20*v.max()+(reg*abs(C)/SCL).sum()
def show(c): return ' '.join('%s:%.3g'%(k,w) for k,w in zip(NM,c) if abs(w)>=.025)
def start(J):
    d=[dict(one=1027,a=1,r360=1,e360=1,x8=-3.6,x6=-1.4,vl=-1,vh=-1),dict(one=1027+300,a=1,lo=1,x8=-3,x6=-1.4,vl=-1,vh=-1,D=.3),dict(one=1200,a=1,r=1,e=1,D=-1)][:J]; C=np.zeros((J,G))
    for j,x in enumerate(d):
        for k,w in x.items(): C[j,NM.index(k)]=w
    return C
if __name__=='__main__':
    J=int(A[1]); secs=float(A[2]); out=A[3]; t0=time.time(); C=np.array(json.load(open(A[4]))['C']) if len(A)>4 else start(J); R=Rows(); lim=int(os.environ.get('FROM',LIM)); reg=float(os.environ.get('REG','.05')); rd=0
    with Pool(4) as pool:
        while time.time()-t0<secs:
            C=np.round(C*N)/N; W=[(C.tolist(),j,e,lim,4,random.randrange(1<<30)) for j in range(J+1) for e in EVS]; random.shuffle(W); X=pool.map(ask,W,chunksize=1); bad=sorted([(w,e,j) for e,j,q,w,_ in X if q=='sat'],reverse=True); un=[(e,j) for e,j,q,_,_ in X if q=='unknown']
            print('%4.0fs lim %d round %d: %d broken %s| %s'%(time.time()-t0,lim,rd,len(bad),un or '',' '.join('%s/%d:%.0f'%(e,j,w) for w,e,j in bad[:9])),flush=True); rd+=1
            json.dump(dict(C=C.tolist(),names=NM,lim=lim),open(out,'w'))
            if not bad:
                print('KEPT at',lim); [print('   ',show(c)) for c in C]
                if lim>=LIM: break
                lim=min(LIM,lim+20); continue
            R.add([p for x in X for p in x[4]]); st=1.; k=0
            while st>.02 and k<12:
                k+=1; C,ok=lp(R,C,st,reg)
                if not ok: st/=3
                elif viol(R,C)[0].max()<.01: break
            v=viol(R,C)[0]; print('       %d rows, most %.1f sum %.0f'%(len(R.S),v.max(),v.sum()),flush=True)
    [print('   ',show(c)) for c in C]
