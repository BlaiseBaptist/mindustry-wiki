"""idleloop.py X ITEM SIGMA D OUT.json SECONDS [IN.json]: how long can smelter X still stand idle for want of ITEM (s or c) from any state with at least SIGMA of it?
Looks for lines with   ticks idle since then <= each line, one of them the constant D. Needed: every line is >= 0 in every state of the model that holds
SIGMA (the count starts anywhere), and each event keeps least(after) >= least(before) + (1 if X stood idle for ITEM), when SIGMA is held before and
after it, at any rate. Z3 finds states that break this, an LP moves the coefficients."""
import sys, os, time, json, random, feats as F, model as m, numpy as np, cert, scipy.sparse as sp
from scipy.optimize import linprog
from z3 import *
from multiprocessing import Pool
def stock(T,item): 
    return sum(T['S'+x] for x in 'lhare')+T['O']+T['P']+T['waitS']+T['debtS'] if item=='s' else sum(T['C'+x] for x in 'lhare')+T['belt']+T['waitC']+T['debtC']
def ask(a):   # one event (or 'start') and one line: states that break it
    lines,x,item,sigma,ev,lam,name,N,secs,seed=a; r=random.Random(seed); s=m.st(''); S=SolverFor('QF_LIA'); S.set('timeout',int(secs*1000)); Ts=dict(F.terms(s)); S.add(m.rng(s),stock(Ts,item)>=sigma)
    if ev=='start': e,q=cert.linear(lines[name],Ts); gap=-e; I=None
    else:
        t=m.st("'"); I=Int('I'); S.add(m.events(s,t,lam)[ev],s['L']==0); Tt=dict(F.terms(t)); S.add(stock(Tt,item)>=sigma,I>=0)
        for d in lines.values(): e,q=cert.linear(d,Ts); S.add(q*I<=e)
        e,q=cert.linear(lines[name],Tt); idle=If(s[item+x]<(2 if item=='s' else 1),1,0) if ev==x+'-' else 0; gap=q*(I+idle)-e
    def take(): M=S.model(); out.append([M.eval(s[k],model_completion=True).as_long() for k in m.VARS]); return M.eval(gap).as_long()
    out=[]; S.push(); S.add(gap>0); R=S.check()
    if R!=sat: return ev,lam,name,str(R),0,out
    lo=take(); S.pop(); hi=400*q; S.set('timeout',int(secs*400))
    for _ in range(6):
        if hi-lo<=max(1,q//4): break
        mid=(lo+hi)//2; S.push(); S.add(gap>=mid); R=S.check()
        if R==sat: lo=max(mid,take())
        else: hi=mid
        S.pop()
    for _ in range(N):
        S.push(); S.add(gap>=max(1,int(lo*r.random())))
        for k in r.sample([k for k in m.VARS if k not in ('L','wc','ws')],4): v=r.choice(out)[m.VARS.index(k)]; S.add(r.choice([s[k]!=v,s[k]>v,s[k]<v]))
        if S.check()==sat: take()
        S.pop()
    return ev,lam,name,'sat',lo/q,out
def walk(a):   # random events on from a state, toward idling: the states met
    x,seed,steps=a; r=random.Random(seed); o=[]; x=np.array(x,np.int32)
    for _ in range(steps):
        Y=F.succs(x,5 if r.random()<.9 else 0)
        if not len(Y): break
        x=Y[r.randrange(len(Y))][:F.V].copy(); x[LG]=0; o.append(x)
    return o
LG=m.VARS.index('L')
class LP:
    def __init__(z,lines,free,x,item,sigma): z.names=list(lines); z.A=np.array([F.of(lines[k]) for k in z.names]); z.may=np.array([[f in free.get(k,()) for f in F.NAMES] for k in z.names]); z.x,z.item,z.sigma=x,item,sigma; z.S=np.zeros((0,F.NF)); z.T=np.zeros((0,F.NF)); z.g=np.zeros(0); z.abs=np.zeros(0,bool); z.seen=set()
    def lines(z): return {k:{n:round(float(v),4) for n,v in zip(F.NAMES,a) if abs(v)>1e-4} for k,a in zip(z.names,z.A)}
    def ok(z,f): return stock({k:f[F.IX[k]] for k in F.NAMES if k in F.IX},z.item)>=z.sigma
    def add(z,X):
        S=[];T=[];g=[];ab=[]; j=F.X.index(z.x) if isinstance(F.X,str) else list(F.X).index(z.x)
        for x in X:
            x=np.array(x,np.int32); k=x.tobytes()
            if k in z.seen: continue
            z.seen.add(k); f=F.feat(x)
            if not z.ok(f): continue
            S.append(f);T.append(f);g.append(0);ab.append(True)
            for lam in (5,0) if all(x[-10:]) else (5,):
                for y in F.succs(x,lam):
                    h=F.feat(y[:F.V])
                    if z.ok(h): S.append(f);T.append(h);ab.append(False);g.append(1 if y[F.V]==1+j and y[F.V+1]==0 and x[(5 if z.item=='s' else 0)+j]<(2 if z.item=='s' else 1) else 0)
        if S: z.S=np.vstack([z.S,S]);z.T=np.vstack([z.T,T]);z.g=np.r_[z.g,g];z.abs=np.r_[z.abs,np.array(ab,bool)]
    def gap(z): b=z.S@z.A.T; base=np.where(z.abs,0,b.min(1)); live=z.abs|(base>=0); return np.where(live[:,None],base[:,None]+z.g[:,None]-z.T@z.A.T,-1e6),b.argmin(1)
    def score(z): g=z.gap()[0].max(1); g=g[g>.005]; return g.sum()+20*g.max() if len(g) else 0
    def lp(z,step,near=60,cap=9000,reg=None):
        reg=reg or REG; g,arg=z.gap(); I,J=np.nonzero(g>-near)
        if len(I)>cap: k=np.argsort(-g[I,J])[:cap//2]; k=np.unique(np.r_[k,np.random.choice(len(I),cap//2,replace=False)]); I,J=I[k],J[k]
        var=np.argwhere(z.may); vi=-np.ones(z.may.shape,int); vi[z.may]=np.arange(len(var)); nv=len(var); n=len(I); R=[];C=[];D=[]
        for M,l,sg,use in ((z.T[I],J,-1.,np.ones(n,bool)),(z.S[I],arg[I],1.,~z.abs[I])):
            for q in range(len(z.names)):
                cols=np.nonzero(z.may[q])[0]; w=np.nonzero((l==q)&use)[0]
                if len(cols) and len(w): B=sg*M[np.ix_(w,cols)]; r,c=np.nonzero(B); R.append(w[r]); C.append(vi[q,cols[c]]); D.append(B[r,c])
        G=sp.csr_matrix((np.concatenate(D),(np.concatenate(R),np.concatenate(C))),shape=(n,nv)); sc=np.array([60. if f==F.NF-1 else SC[f] for _,f in var])*step
        E=sp.eye(nv,format='csr'); O=sp.csr_matrix((nv,n)); o1=sp.csr_matrix((nv,1))
        M=sp.vstack([sp.hstack([G,-sp.eye(n),sp.csr_matrix((n,nv)),sp.csr_matrix((n,1))]),sp.hstack([sp.csr_matrix((n,nv)),sp.eye(n),sp.csr_matrix((n,nv)),-np.ones((n,1))]),sp.hstack([E,O,-E,o1]),sp.hstack([-E,O,-E,o1])]).tocsr()
        r=linprog(np.r_[np.zeros(nv),np.ones(n),reg/sc*step*n*.01,20.],M,np.r_[-g[I,J]-.03,np.zeros(n+2*nv)],bounds=np.vstack([np.c_[-sc,sc],np.c_[np.zeros(n+nv+1),np.full(n+nv+1,np.inf)]]),method='highs',options=dict(time_limit=15))
        if r.x is None: return False
        old=z.score(); A=z.A.copy()
        for h in (1,.5,.25,.1):
            z.A=A.copy(); z.A[z.may]+=h*r.x[:nv]
            if z.score()<old-1e-6: return True
        z.A=A; return False
REG=float(os.environ.get('REG','2')); WALK=int(os.environ.get('WALK','2000'))
SC=np.array([1. if a[0]=='R' or a in ('T6','T8') else 8. if a[0]=='~' or a in 'uvb' else .3 for a in F.NAMES])
def run(z,secs,pool,out,meta,log=True,N=3,first=1.):
    t0=time.time(); r=0; EV=[k for k in m.events(m.st(''),m.st("'")) if k not in ('l-','k')]+['start']
    while time.time()-t0<secs:
        L=z.lines(); json.dump(dict(meta,lines=L),open(out,'w'),indent=1); W=[(L,z.x,z.item,z.sigma,e,lam,n,N,5,random.randrange(1<<30)) for e in EV for lam in ((0,5) if e=='tick' else (5,)) for n in z.names]; random.shuffle(W)
        R=pool.map(ask,W,chunksize=1); bad=sorted([(w,e,n) for e,_,n,s,w,_ in R if s=='sat'],reverse=True); un=[(e,n) for e,_,n,s,_,_ in R if s=='unknown']
        if log: print('%4.0fs %d: %d broken; unknown %s | %s'%(time.time()-t0,r,len(bad),un,' '.join('%s/%s:%.1f'%(e,n,w) for w,e,n in bad[:14])),flush=True)
        if not bad: return not un
        X=[x for q in R for x in q[5]]; z.add(X); X=[y for q in pool.map(walk,[(x,random.randrange(1<<30),40) for x in random.sample(X,min(len(X),WALK//40))]) for y in q]; z.add(X); st=first; k=0
        while st>.03 and k<15:
            k+=1
            if not z.lp(st): st/=3
            elif z.score()==0: break
        g=z.gap()[0].max(1); r+=1
        if log: print('        %d rows, after LP most %.2f, sum %.1f'%(len(z.g),g.max(),g[g>.01].sum()),flush=True)
    return False
SF=['S%s'%x for x in 'lhare']+['S%s<%d'%(x,c) for x in 'hare' for c in (20,40,80,120)]+['m1s<20','m1s<40','m1s<60','m2s<20','m2s<40','m2s<80','m1s','m2s','R6s','R8s','T6','T8','v','b','u','P<20','P<60','O<20','O','P','waitS','debtS','out<280']+['~f'+k for k in 'lhare68PO']+['1']
def begin(x,D):
    top=lambda c:{'1':c}; S='S'+x; f='~f'+x
    L={'D':top(D)}
    if x=='a': L['A']={S:1,f:-1,'R6s':-1,'~f6':1,'1':D-20}; L['B']={S:1,f:-1,'R6s':-1,'~f6':1,'Sr<40':.3,'Sh<40':.3,'1':D-30}
    if x=='r': L['A']={S:1,f:-1,'R8s':-1,'~f8':1,'1':D-20}; L['B']={'m1s<40':1,'m2s<40':.5,'R8s':-1,'~f8':1,'1':D-35}
    if x in 'he': L['A']={S:1,f:-1,'1':D-20}; L['B']={'m1s<40':1,'m2s<40':.5,'R8s':-1,'~f8':1,'1':D-35}
    return L
if __name__=='__main__':
    x,item,sigma,D,out,secs=sys.argv[1],sys.argv[2],float(sys.argv[3]),float(sys.argv[4]),sys.argv[5],float(sys.argv[6]); sigma=int(sigma)
    L=json.load(open(sys.argv[7]))['lines'] if len(sys.argv)>7 else begin(x,D); SF=[f for f in os.environ['SF'].split()] if os.environ.get('SF') else SF; free={k:[f for f in SF if f in F.IX] for k in L if k!='D'}
    with Pool(int(os.environ.get('CPU','4'))) as p:
        z=LP(L,free,x,item,sigma); ok=run(z,secs,p,out,dict(x=x,item=item,sigma=sigma)); print('FOUND' if ok else 'not found')
        for k,a in zip(z.names,z.A): print('%-3s'%k,F.show(a,.004))
