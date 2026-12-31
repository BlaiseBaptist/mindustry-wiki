# Least boxes for n machines of size s, by three rules of rising strength.
# room : n squares fit (floor(w/s) floor(h/s) >= n) and leave e free cells
# touch: some way to stand them in which every machine touches a free cell that isn't the node
# settle: a machine that touches one such cell only: that cell touches another free cell
import sys
def room(w,h,s,n,e): return (w//s)*(h//s)>=n and w*h>=s*s*n+e
def stand(w,h,s,n):
    pos=[(x,y) for y in range(h-s+1) for x in range(w-s+1)]
    def go(i,left,used,acc):
        if left==0: yield acc,used; return
        for j in range(i,len(pos)):
            x,y=pos[j]; m=0
            for a in range(s):
                for b in range(s): m|=1<<((y+b)*w+x+a)
            if m&used: continue
            yield from go(j+1,left-1,used|m,acc+[(x,y)])
    yield from go(0,n,0,[])
def nb(c,w,h):
    x,y=c
    return [(x+a,y+b) for a,b in((1,0),(-1,0),(0,1),(0,-1)) if 0<=x+a<w and 0<=y+b<h]
def ring(p,s,w,h):
    x,y=p
    r=[(x-1,y+i) for i in range(s)]+[(x+s,y+i) for i in range(s)]+[(x+i,y-1) for i in range(s)]+[(x+i,y+s) for i in range(s)]
    return [(a,b) for a,b in r if 0<=a<w and 0<=b<h]
def outer(c,w,h): return (c[0]==0)+(c[0]==w-1)+(c[1]==0)+(c[1]==h-1)
# ports: each needs an outer side of its own, of a free cell that isn't the node
def drawings(w,h,s,n,node,settle,ports):
    for ps,used in stand(w,h,s,n):
        free={(x,y) for y in range(h) for x in range(w) if not used>>(y*w+x)&1}
        for v in (free if node else [None]):
            f=free-{v}
            ok=True
            for p in ps:
                t=[c for c in ring(p,s,w,h) if c in f]
                if not t or (settle and len(t)==1 and not any(c in f for c in nb(t[0],w,h))): ok=False;break
            if ok and sum(outer(c,w,h) for c in f)>=ports: yield ps,v
def least(test,s,n,lo):
    a=lo
    while True:
        bs=[(w,a//w) for w in range(a,0,-1) if a%w==0 and w>=a//w and test(w,a//w)]
        if bs: return a,bs
        a+=1
if __name__=="__main__":
    for s in (1,2,3):
        for node in (0,1):
            for ports in (2,3,4,5):
                row=[]
                for n in range(1,6):
                    e=1+node
                    r=least(lambda w,h:room(w,h,s,n,e),s,n,s*s*n+e)
                    t=least(lambda w,h:room(w,h,s,n,e) and next(drawings(w,h,s,n,node,0,ports),None),s,n,r[0])
                    q=least(lambda w,h:room(w,h,s,n,e) and next(drawings(w,h,s,n,node,1,ports),None),s,n,t[0])
                    row.append(f"{r[0]}/{t[0]}/{q[0]}"+"".join(f" {w}x{h}" for w,h in q[1]))
                print(f"s={s} node={node} ports={ports}:"," | ".join(row),flush=True)
