from reach import *
import sys
def run(k,m,w,h):
    n=0;r={'two':0,'three':0,'three+near':0,'two+near':0,'three+free':0,'three+near+free':0,'two+near+free':0}
    for ss in drawsf(w,h,m):
        n+=1
        cov={(i+x,j+y) for i,j in ss for x in(0,1) for y in(0,1)}
        cells=[(i,j) for i in range(1,w+1) for j in range(1,h+1) if (i,j) not in cov]
        sides=lambda c:(c[0]==1)+(c[0]==w)+(c[1]==1)+(c[1]==h)
        T=[v for v in cells if sum(1 for x in cells if x!=v and sides(x))>=2]
        S=[v for v in T if sum(sides(x) for x in cells if x!=v)>=3]
        fr=lambda v,s:any(c in cells and c!=v for c in ring(s))
        cnt=lambda V,p:sum(any(p(v,s) for v in V) for s in ss)>=k
        r['two']+=bool(T); r['three']+=bool(S)
        r['three+near']+=cnt(S,inr); r['two+near']+=cnt(T,inr); r['three+free']+=cnt(S,fr)
        r['three+near+free']+=cnt(S,lambda v,s:inr(v,s) and fr(v,s)); r['two+near+free']+=cnt(T,lambda v,s:inr(v,s) and fr(v,s))
    print('need',k,'stand',m,(w,h),n,r,flush=True)
a=list(map(int,sys.argv[1:]))
run(*a)
