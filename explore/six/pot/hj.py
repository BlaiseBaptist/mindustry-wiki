import itertools,sys,numpy as np,time,pickle
from hs import lp
from scipy.sparse import csr_matrix
# coal half. x: levels 0..T, T: T+h with h in 0..H. mode 1: end or link hold coal; mode 0: empty, the six hold at least NN
T=int(sys.argv[1]); NN=int(sys.argv[2]); MM=int(sys.argv[3]); LOC=sys.argv[4]; TL=float(sys.argv[5]); WHY='why' in sys.argv; CR='on' if 'cross' in sys.argv else 'off'
H=10-T; S='ABCDEF'; U={1:(0,3,4),2:(1,2,3,5)}; RG={'r':39,'h':H,1:6,2:6,'P':2}
idx={};ri=[];ci=[];va=[];rhs=[];lab=[];seen=set();cur=['']
v=lambda *k: idx.setdefault(k,len(idx))
def le(d,b):
    d={k:c for k,c in d.items() if c}
    if not d and b>=0: return
    q=(tuple(sorted(d.items())),b)
    if q in seen: return
    seen.add(q); i=len(rhs); rhs.append(b); lab.append(cur[0])
    for k,c in d.items(): ri.append(i);ci.append(k);va.append(c)
def srt(x): return x if x[2]<=x[5] else (x[0],x[1],x[5],x[3],x[4],x[2])
def ref(x,i): return 7-i if i in(2,5) and x[2]>x[5] else i
g=lambda u,x:tuple(x[i] for i in U[u])
def coefs(x,m,n):  # name -> variable, for V at the state
    y=srt(x); d={}
    for i in range(6):
        d['r',i]=v('r',ref(x,i),y,m)
        if x[i]==T: d['h',i]=v('h',ref(x,i),y,m)
    d[1]=v('K',1,y,m); d[2]=v('K',2,y,m)
    if m: d['P']=v('P',y,n)
    return v('W',y,m,n),d
rng=lambda k:RG[k[0]] if isinstance(k,tuple) else RG[k]
def trans(x,m,n,y,m2,n2,setv={},shift={},cost=0,fixed={}):
    """setv: name -> (before, after): value known; before None: free. shift: after = before + s (free var). fixed: known before = after"""
    def most(z,pin):
        return sum(z)+sum(pin.get(i,H) for i in range(6) if z[i]==T)
    pin={}
    for i in range(6):
        k=('h',i)
        if k in fixed: pin[i]=fixed[k]
        elif k in setv and setv[k][0] is not None: pin[i]=setv[k][0]
        elif shift.get(k,0)>0: pin[i]=H-shift[k]
    if most(x,pin)<(MM if m else NN): return
    qin={}
    for i in range(6):
        k=('h',i)
        if k in fixed: qin[i]=fixed[k]
        elif k in setv: qin[i]=setv[k][1]
        elif shift.get(k,0)<0: qin[i]=H+shift[k]
    if most(y,qin)<(MM if m2 else NN): return
    a,A=coefs(x,m,n); b,B=coefs(y,m2,n2); row={}
    def add(k,c): row[k]=row.get(k,0)+c
    add(b,1);add(a,-1); lam=None; s0=0
    if m==0:
        lam=v('lam',len(rhs)); s0=sum(x)-NN
    for k in set(A)|set(B):
        ka=A.get(k); kb=B.get(k)
        if k in setv:
            p,q=setv[k]
            if kb is not None: add(kb,q)
            if ka is not None and p is not None: add(ka,-p)
            if isinstance(k,tuple) and k[0]=='h' and k in A and lam is not None: s0+=p or 0
            if ka is not None and p is None: # free before
                R=rng(k); e=v('f',ka); le({ka:-R,e:-1},0); add(e,1)
            continue
        R=rng(k); lo,hi=0,R; sh=shift.get(k,0)
        if sh>0: hi=R-sh
        if sh<0: lo=-sh
        if sh and kb is not None: add(kb,sh)
        if k in fixed: lo=hi=fixed[k]
        la=lam if (lam is not None and isinstance(k,tuple) and k[0]=='h') else None
        # sup over z in lo..hi of (kb-ka+lam) z
        if ka==kb and la is None: continue
        if lo:
            if kb is not None: add(kb,lo)
            if ka is not None: add(ka,-lo)
            if la is not None: s0+=lo
        if hi>lo:
            e=v('e',ka,kb,la,hi-lo) ; d={}
            for kk,c in ((kb,hi-lo),(ka,lo-hi),(la,hi-lo)):
                if kk is not None: d[kk]=d.get(kk,0)+c
            d[e]=-1; le(d,0); add(e,1)
    if lam is not None: add(lam,s0)
    if WHY and cost is not None: add(v('SL'),-1)
    le(row,-(cost or 0))
M=v('M'); cnt=0
for x in itertools.product(range(T+1),repeat=6):
    if x[2]>x[5]: continue
    for m in (0,1):
        tp=[i for i in range(6) if x[i]==T]
        if sum(x)+H*len(tp)<(MM if m else NN): continue
        cnt+=1
        for n in ((0,1) if m else (0,)):
            cur[0]='TICK %s m%d n%d'%(x,m,n)
            a,A=coefs(x,m,n); t={}
            for i in range(6):
                if x[i]: t[A['r',i]]=-1
            for u in (1,2):
                q=g(u,x)
                if min(q)<T and (max(q)>min(q)): t[A[u]]=-1
            if m: t[A['P']]=-1
            if WHY: t[v('SL')]=-1
            le(t,-x.count(0))
            if not m:
                cur[0]='flow starts %s'%(x,)
                for n2 in (0,1): trans(x,0,n,x,1,n2,{'P':(None,2)},cost=None)
            for i in range(6):
                if not x[i]: continue
                y=list(x)
                if x[i]<T:
                    y[i]-=1; cur[0]='craft %s %s->%s m%d'%(S[i],x,y,m); trans(x,m,n,tuple(y),m,n,{('r',i):(0,39)},cost=None)
                else:
                    cur[0]='craft %s %s top m%d'%(S[i],x,m); trans(x,m,n,x,m,n,{('r',i):(0,39)},{('h',i):-1},cost=None)
                    y[i]-=1; cur[0]='craft %s %s->%s m%d'%(S[i],x,y,m); trans(x,m,n,tuple(y),m,n,{('r',i):(0,39),('h',i):(0,0)},cost=None)
            for u in (1,2):
                q=g(u,x); lo=min(q); mx=max(q)
                for a in U[u]:
                    if x[a]!=lo: continue
                    for gi in U[u]:
                        if gi==a or x[gi]!=mx or (mx<T and mx==lo): continue
                        y=list(x); 
                        if x[a]<T: y[a]+=1
                        if x[gi]<T:
                            y[gi]-=1; cur[0]='step%d %s->%s %s->%s m%d'%(u,S[gi],S[a],x,y,m); st={u:(0,6)}
                            if y[a]==T: st['h',a]=(None,0)
                            trans(x,m,n,tuple(y),m,n,st,cost=None); continue
                        # giver above T: h falls by one
                        cur[0]='step%d %s->%s %s->%s top m%d'%(u,S[gi],S[a],x,y,m); st={u:(0,6)}
                        if x[a]<T:
                            if y[a]==T: st['h',a]=(None,0)
                            trans(x,m,n,tuple(y),m,n,st,{('h',gi):-1},cost=None)
                            z=list(y); z[gi]=T-1; st=dict(st); fx={}
                            for i in U[u]:
                                if x[i]==T and i!=gi: fx['h',i]=0
                            st['h',gi]=(0,0); cur[0]='step%d %s->%s %s->%s m%d'%(u,S[gi],S[a],x,z,m)
                            trans(x,m,n,tuple(z),m,n,st,{},None,fx)
                        else: trans(x,m,n,x,m,n,st,{('h',gi):-1,('h',a):1},cost=None)
            if m:
                for a in ((0,1) if x[n]==T else (n,)):
                    y=list(x); st={}; sh={}; fx={}
                    if a!=n: fx['h',n]=H
                    if x[a]<T:
                        y[a]+=1
                        if y[a]==T: st['h',a]=(None,0)
                    else: sh['h',a]=1
                    cur[0]='give %s %s->%s'%(S[a],x,y)
                    trans(x,1,n,tuple(y),1,1-a,{**st,'P':(0,2)},sh,None,fx)
                    if sum(y)+H*sum(l==T for l in y)>=NN: trans(x,1,n,tuple(y),0,0,{**st,'P':(0,0)},sh,None,fx)
                if x[0]==T==x[1]: # both full: nothing given
                    cur[0]='both full %s'%(x,); trans(x,1,n,x,1,n,{'P':(0,2)},{},None,{('h',0):H,('h',1):H})
            cur[0]=''
            a,A=coefs(x,m,n); up={a:1,M:-1}; dn={a:-1}
            for k,j in A.items():
                p=v('+',j); q=v('f',j); R=rng(k); le({j:R,p:-1},0); le({j:-R,q:-1},0); up[p]=up.get(p,0)+1; dn[q]=dn.get(q,0)+1
            le(up,0); le(dn,0)
nz=len(idx)
if LOC=='S':
    def tie(i,ps): le({i:1,**{p:-1 for p in ps}},0); le({i:-1,**{p:1 for p in ps}},0)
    for (k,i) in list(idx.items()):
        f=lambda y:((g(1,y)),(g(2,y)),(y[0],y[1],y[3]))
        if k[0]=='W': _,y,m,n=k; tie(i,[v('w1',g(1,y),m),v('w2',g(2,y),m),v('w3',(y[0],y[1]),m,n)])
        if k[0] in ('r','h'): z,j,y,m=k; tie(i,([v(z+'1',j,g(1,y),m)] if j in (0,3,4) else [])+([v(z+'2',j,g(2,y),m)] if j in (1,2,3,5) else []))
        if k[0]=='K': _,u,y,m=k; tie(i,[v('k',u,g(u,y),m)])
        if k[0]=='P': _,y,n=k; tie(i,[v('p',(y[0],y[1]),n)])
nn=len(idx);A=csr_matrix((va,(ri,ci)),shape=(len(rhs),nn)); c=np.zeros(nn);c[v('SL') if WHY else M]=1; lo=[-3000]*nn
for k,i in idx.items():
    if k[0] in ('e','f','+','K','P','lam','SL'): lo[i]=0
print(sys.argv[1:],'states',cnt,'rows',len(rhs),'vars',nn,flush=True); t0=time.time()
s,f,X,d=lp(c,A,rhs,lo,[3000]*nn,CR,TL); print(sys.argv[1:],s,'worst',round(f,2),'sec',round(time.time()-t0),flush=True)
if WHY:
    d=np.nan_to_num(d); print("dual",np.abs(d).max(),abs(d).sum()); d=abs(d)
    for i in [j for j in np.argsort(-d) if lab[j]][:90]:
        if d[i]>1e-7 and lab[i]: print(round(d[i],4),lab[i])
else: pickle.dump((idx,X,sys.argv),open('hj-%s.pkl'%'-'.join(sys.argv[1:5]),'wb'))
