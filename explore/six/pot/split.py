import itertools,sys,numpy as np,time,pickle
from hs import lp
from scipy.sparse import csr_matrix
# coal half. levels 0..T (T: T or more). mode 1: end or link hold coal, mode 0: both empty, then the six hold at least NN
T=int(sys.argv[1]); NN=int(sys.argv[2]); MM=int(sys.argv[3]); LOC=sys.argv[4]  # MM: least held by six in mode 1
S='ABCDEF'; U={1:(0,3,4),2:(1,2,3,5)}; KM=6; PM=2
idx={};rows=[];rhs=[];seen=set()
v=lambda *k: idx.setdefault(k,len(idx))
def le(t,b):
    d={}
    for c,k in t: d[k]=d.get(k,0)+c
    q=(tuple(sorted((k,c) for k,c in d.items() if c)),b)
    if q in seen or (not q[0] and b>=0): return
    seen.add(q); rows.append(q[0]); rhs.append(b)
srt=lambda x:(x[0],x[1])+((x[2],x[3],x[4],x[5]) if x[2]<=x[5] else (x[5],x[3],x[4],x[2]))  # C and F alike
g3=lambda x:(x[0],x[1])
W=lambda x,m,n:v('W',srt(x),m,n)
g=lambda u,x:tuple(x[i] for i in U[u]) if u==1 else (x[1],x[3])+tuple(sorted((x[2],x[5])))
K=lambda u,x,m:v('K',u,srt(x) if LOC[0] in 'JS' else g(u,x),m)
P=lambda x,n:v('P',srt(x) if LOC[0] in 'JS' else (x[0],x[1]),n)
def rho(x,i,m):
    if x[i]==T: return None
    j=2 if i==5 else i
    if LOC[0] in 'JS':
        y=srt(x); j=i
        if i in(2,5) and x[2]>x[5]: j=7-i
        return v('r',j,y,m)
    if LOC=='G': return v('r',j,x[i],(g(1,x) if i in (0,4) else (x[i],)+g(2,x) if i!=3 else (g(1,x),g(2,x))),m)
    return v('r',j,x[i],m)
def R(c,x,i,m):
    k=rho(x,i,m); return [(c,k)] if k is not None and c else []
def corner(x,m,y,q,skip):
    t=[]
    for i in range(6):
        if i in skip: continue
        a=rho(x,i,m); b=rho(y,i,q)
        if a==b: continue
        e=v('e',a,b); le(([(39,b)] if b is not None else [])+([(-39,a)] if a is not None else [])+[(-1,e)],0); t.append((1,e))
    return t
def clk(pairs): # each clock between 0 and its most
    b=[[]]
    for a,c,mx in pairs:
        if a==c: continue
        b=[q+z for q in b for z in ([],[(mx,a),(-mx,c)])]
    return b
hi=lambda l:10 if l==T else l
def ok(x,m,know={}):
    s=sum(know.get(i,hi(l)) for i,l in enumerate(x)); return s>=(MM if m else NN)
M=v('M'); cnt=0; EQ=[]
def tie(k,parts):
    le([(1,k)]+[(-1,p) for p in parts],0); le([(-1,k)]+[(1,p) for p in parts],0)
for x in itertools.product(range(T+1),repeat=6):
    if x[2]>x[5]: continue
    for m in (0,1):
        if not ok(x,m): continue
        cnt+=1
        for n in (0,1):
            z=x.count(0); t=[]
            for i in range(6):
                if x[i]: t+=R(-1,x,i,m)
            for u in (1,2):
                if min(g(u,x))<T: t.append((-1,K(u,x,m)))
            if m: t.append((-1,P(x,n)))
            le(t,-z)
            # mode changes
            q=1-m
            if q and ok(x,q):
                for b in clk([(K(u,x,q),K(u,x,m),KM) for u in (1,2)]+[(P(x,n),P(x,n),PM)]):
                    le([(1,W(x,q,n)),(-1,W(x,m,n))]+([(PM,P(x,n))] if q else [])+corner(x,m,x,q,())+b,0)
            for i in range(6):
                if not x[i]: continue
                for l in ([x[i]-1] if x[i]<T else [T,T-1]):
                    y=list(x);y[i]=l
                    if not ok(x,m,{i:l+1} if l<T else {}): continue
                    for b in clk([(K(u,y,m),K(u,x,m),KM) for u in (1,2)]+([(P(y,n),P(x,n),PM)] if m else [])):
                        le([(1,W(y,m,n)),(-1,W(x,m,n))]+R(39,y,i,m)+corner(x,m,y,m,(i,))+b,0)
            for u in (1,2):
                lo=min(g(u,x)); mx=max(g(u,x))
                if lo==T: continue
                for a in U[u]:
                    if x[a]!=lo: continue
                    for gi in U[u]:
                        if gi==a or x[gi]!=mx or (mx<T and mx==lo): continue
                        for l in ([mx-1] if mx<T else [T,T-1]):
                            kn={}
                            if mx==T and l==T-1:
                                kn={i:T for i in U[u] if x[i]==T}   # it was the fullest
                                if not ok(x,m,kn): continue
                            y=list(x);y[a]+=1;y[gi]=l; w=3-u
                            for b in clk([(K(w,y,m),K(w,x,m),KM)]+([(P(y,n),P(x,n),PM)] if m else [])):
                                for ra in ((0,39) if x[a] else (0,)):
                                    for rg in ((0,39) if x[gi]<T or l<T else (0,)):
                                        le([(1,W(y,m,n)),(-1,W(x,m,n)),(KM,K(u,y,m))]+R(ra,y,a,m)+R(-ra,x,a,m)+R(rg,y,gi,m)+R(-rg,x,gi,m)+corner(x,m,y,m,(a,gi))+b,0)
            if m: # a delivery to n, or to the other when n may be full
                for a in ([n] if x[n]<T else [n,1-n]):
                    y=list(x);y[a]=min(T,y[a]+1);n2=1-a
                    for q in (1,0):
                      if not ok(y,q): continue
                      for b in clk([(K(u,y,q),K(u,x,m),KM) for u in (1,2)]):
                        for ra in ((0,39) if x[a] and x[a]<T else (0,)):
                            le([(1,W(y,q,n2)),(-1,W(x,m,n))]+([(PM,P(y,n2))] if q else [])+R(ra,y,a,q)+R(-ra,x,a,m)+corner(x,m,y,q,(a,))+b,0)
            pos=[];neg=[]
            for i in range(6):
                k=rho(x,i,m)
                if k is None: continue
                p=v('+',k); q=v('-',k); le([(39,k),(-1,p)],0); le([(-39,k),(-1,q)],0); pos.append((1,p)); neg.append((1,q))
            le([(1,W(x,m,n)),(-1,M),(KM,K(1,x,m)),(KM,K(2,x,m))]+([(PM,P(x,n))] if m else [])+pos,0)
            le([(-1,W(x,m,n))]+neg,0)
if LOC[0]=='S':
    for (k,i) in list(idx.items()):
        if k[0]=='W':
            _,x,m,n=k; tie(i,[v('w1',g(1,x),m),v('w2',g(2,x),m),v('w3',g3(x),m,n)]+([v('w4',tuple(x[i] for i in (0,1,3)),m)] if 'D' in LOC else []))
        if k[0]=='r':
            _,j,y,m=k; tie(i,([v('r1',j,g(1,y),m)] if j in (0,3,4) else [])+([v('r2',j,y[j],g(2,y),m)] if j in (1,2,3,5) else []))
        if k[0]=='K' : _,u,y,m=k; tie(i,[v('k',u,g(u,y),m)]+([v('kk',u,g(3-u,y),m)] if 'K' in LOC else []))
        if k[0]=='P': _,y,n=k; tie(i,[v('p',g3(y),n)])
nn=len(idx);A=csr_matrix(([c for r in rows for _,c in r],([i for i,r in enumerate(rows) for _ in r],[k for r in rows for k,_ in r])),shape=(len(rows),nn))
c=np.zeros(nn);c[M]=1; lo=[-3000]*nn
for k,i in idx.items():
    if k[0] in 'WeKP+-': lo[i]=0
print(sys.argv[1:],'states',cnt,'rows',len(rows),'vars',nn,flush=True); t0=time.time()
s,f,x,d=lp(c,A,rhs,lo,[3000]*nn,'off',float(sys.argv[5])); print(sys.argv[1:],s,'worst',round(f,2),'sec',round(time.time()-t0))
pickle.dump((idx,x,sys.argv),open('joint-%s.pkl'%'-'.join(sys.argv[1:5]),'wb'))
