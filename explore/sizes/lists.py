# The scan of model/SizesDraw.bend in Python: which drawings are left in a box, and how much work the
# first smelter's place makes, to cut the scan into pieces.
import sys
from count import ring,around
def frees(cs,free): return [c for c in cs if c in free]
def parts(w,h,ss):
    cov={(i+x,j+y) for i,j in ss for x in(0,1) for y in(0,1)}
    cells=[(i,j) for j in range(h,0,-1) for i in range(w,0,-1)]
    return cells,[c for c in cells if c not in cov]
def outer(w,h,c): return (c[0]>=w)+(c[0]<=1)+(c[1]>=h)+(c[1]<=1)
def gap(c,lo): return max(0,2*lo-c)+max(0,c-2*(lo+2))
def near(v,s): return gap(2*v[0]+1,s[0])**2+gap(2*v[1]+1,s[1])**2<144
def exact(w,h,ss):
    cells,op=parts(w,h,ss);G=[]
    for v in op:
        fr=set(op)-{v};rims=[c for c in fr if outer(w,h,c)]
        if len(rims)<2 or sum(outer(w,h,c) for c in rims)<3: continue
        F={s:frees(ring(s),fr) for s in ss};ok=True
        for s in ss:
            f=F[s]
            if not f: ok=False;break
            if len(f)==1:
                c=f[0];js=[t for t in ss if t!=s and c in ring(t)]
                if frees(around(c),fr) or (outer(w,h,c)>=2 and js) or any(len(F[t])>3 for t in js): continue
                ok=False;break
        if ok: G.append(v)
    return all(any(near(v,s) for v in G) for s in ss)
def more(w,h,ss,k):   # k: one more than have to work
    cells,op=parts(w,h,ss)
    for v in op:
        fr=set(op)-{v}
        if sum(1 for c in fr if outer(w,h,c))<2: continue
        if len(ss)>=k+1 or sum(1 for s in ss if not frees(ring(s),fr))<2: return True
    return False
def scan(w,h,k,test,start=None):
    cs=[(i,j) for j in range(h-1,0,-1) for i in range(w-1,0,-1)]
    left=[];work=[0]
    def go(n,acc):
        work[0]+=1
        if n==len(cs):
            if len(acc)>=k:
                work[0]+=40
                if test(acc): left.append(acc)
            return
        if len(cs)-n+len(acc)<k: return
        go(n+1,acc);c=cs[n]
        if all(abs(c[0]-a[0])>=2 or abs(c[1]-a[1])>=2 for a in acc): go(n+1,(c,)+acc)
    if start is None: go(0,())
    else: go(start+1,(cs[start],))
    return left,work[0]
def places(w,h): return (w-1)*(h-1)
def all_starts(w,h,k,test):
    left=[];ws=[]
    for m in range(places(w,h)-k+1):
        l,x=scan(w,h,k,test,m);left+=l;ws.append(x)
    return left,ws
if __name__=='__main__':
    for k,lo,hi in ((6,27,34),(7,31,39)):
        for a in range(lo,hi+1):
            for w in range(2,20):
                if a%w or not 2<=a//w<20: continue
                h=a//w
                l,ws=all_starts(w,h,k,lambda s:exact(w,h,s));m,xs=all_starts(w,h,k+1,lambda s:more(w,h,s,k+1))
                print(k,a,(w,h),'left',len(l),'work',sum(ws),'one more',len(m),'work',sum(xs),flush=True)
