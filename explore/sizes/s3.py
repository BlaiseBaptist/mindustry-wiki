import weakfn as W, sys
from reach import *
k,w,h=map(int,sys.argv[1:])
n=len(list(drawsf(w,h,k)))
for S3 in (False,True):
    G=list(W.goodv(w,h,k,S3))
    a=[s for s,g in G if g]; b=[s for s,g in G if all(any(inr(v,t) for v in g) for t in s)]
    print(k,w,h,'draw',n,'S3' if S3 else '--',len(a),len(b),len({canon(s,w,h) for s in b}),flush=True)
