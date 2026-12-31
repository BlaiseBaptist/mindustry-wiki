import itertools,sys,numpy as np
from hs import lp
from scipy.sparse import csr_matrix
N=int(sys.argv[1]); T=int(sys.argv[2]); ORD=len(sys.argv)>3   # levels 0..T, T means T or more; a giver always exists
idx={};rows=[];rhs=[];seen=set()
v=lambda *k: idx.setdefault(k,len(idx))
def le(t,b):
    d={}
    for c,k in t: d[k]=d.get(k,0)+c
    q=(tuple(sorted((k,c) for k,c in d.items() if c)),b)
    if q in seen or (not q[0] and b>=0): return
    seen.add(q); rows.append(q[0]); rhs.append(b)
# state: levels in queue order (first unused longest) if ORD, else sorted
can=(lambda x:tuple(x)) if ORD else (lambda x:tuple(sorted(x)))
def pos(x,i): return i if ORD else sorted(x).index(x[i])
W=lambda x:v('W',can(x)); K=lambda x:v('K',can(x))
def rho(x,i): return v('r',can(x),i if ORD else x[i])
M=v('M'); KM=6
def corner(x,y,mp,skip):  # other smelters' clocks 0..39: slack vars
    t=[]
    for i in range(N):
        if i in skip: continue
        a=rho(x,i); b=rho(y,mp[i])
        if a==b: continue
        e=v('e',a,b); le([(39,b),(-39,a),(-1,e)],0); t.append((1,e))
    return t
for x in itertools.product(range(T+1),repeat=N):
    if not ORD and list(x)!=sorted(x): continue
    z=x.count(0); idm=list(range(N))
    # tick
    le([(-1,rho(x,i)) for i in range(N) if x[i]>0]+([(-1,K(x))] if min(x)<T else []),-z)
    for i in range(N):
        if x[i]==T: le([(1,rho(x,i))],0); le([(-1,rho(x,i))],0)   # no use of r there
        if x[i]>0:
            for l in ([x[i]-1] if x[i]<T else [T,T-1]):
                y=list(x); y[i]=l
                for k in (0,KM): le([(1,W(y)),(-1,W(x)),(39,rho(y,i)),(k,K(y)),(-k,K(x))]+corner(x,y,idm,(i,)),0)
    lo=min(x)
    if lo<T:
        c=[i for i in range(N) if x[i]==lo]
        if ORD: c=c[:1]
        for a in c:
            # giver: any at T other than a, or none of the known ones
            for g in [None]+[i for i in range(N) if x[i]==T and i!=a]:
                y=list(x); y[a]+=1; mp=idm
                if ORD:
                    o=[i for i in range(N) if i not in (a,g)]+[a]+([g] if g is not None else []); y=[y[i] for i in o]; mp=[o.index(i) for i in range(N)]
                for r in ((0,39) if x[a]>0 else (0,)):
                    le([(1,W(y)),(-1,W(x)),(r,rho(y,mp[a])),(-r,rho(x,a)),(KM,K(y))]+corner(x,y,mp,(a,)),0)
    t=[(1,W(x)),(-1,M)]
    le(t+[(39,rho(x,i)) for i in range(N)]+[(KM,K(x))],0); le(t,0); le(t+[(KM,K(x))],0)
n=len(idx);A=csr_matrix(([c for r in rows for _,c in r],([i for i,r in enumerate(rows) for _ in r],[k for r in rows for k,_ in r])),shape=(len(rows),n))
c=np.zeros(n);c[M]=1
lo=[-3000]*n
for k,i in idx.items():
    if k[0]=='W': lo[i]=0
    if k[0]=='e': lo[i]=0
s,f,x,d=lp(c,A,rhs,lo,[3000]*n,'on',50); print(sys.argv[1:],s,'worst',round(f,2),len(rows),n)
