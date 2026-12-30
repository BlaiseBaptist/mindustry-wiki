import sys
def nearest(s, half):
    bit = 2 * half
    return (s + (half - 1 if s & bit == 0 else half)) & ~(bit - 1) & 0xffffffff
def rounded(s):
    if s < 1 << 24: return s
    half = 1
    while s >= half << 25: half *= 2
    return nearest(s, half)
ONE=1<<29; GAP=214748368
above=lambda a,b: rounded(a-b) if b<a else 0
def lead(p,sp): return min(rounded(p+sp),ONE)
def follow(q,a,sp): return min(min(rounded(q+min(above(above(a,GAP),q),sp)),ONE),ONE)
def visit(st,ok,sp):
    ps,low=st
    if not ps: return ((),ONE),0
    p=[lead(ps[0],sp)]+list(ps[1:]); left=0
    while p and p[0]>=ONE and ok:
        left+=1; p=p[1:]
        if p: p[0]=lead(p[0],sp)
    if not p: return ((),ONE),left
    out=[p[0]]
    for q in p[1:]: out.append(follow(q,out[-1],sp))
    return (tuple(out),min(out)),left
def enter(st):
    ps,low=st
    return (ps+(0,),low) if len(ps)<3 and low>=GAP else None
for sp in (43003360,18790482):
    s0=((),ONE); seen={s0:0}; todo=[s0]; ml=0
    while todo:
        s=todo.pop()
        nx=[]
        for ok in (0,1):
            t,l=visit(s,ok,sp); nx.append(t); ml=max(ml,l)
        e=enter(s)
        if e: nx.append(e)
        for t in nx:
            if t not in seen: seen[t]=1; todo.append(t)
    # tau: visits (all ok) until entrance admits
    tau={}
    def T(s,k=0):
        n=0
        while not enter(s): s,_=visit(s,1,sp); n+=1
        return n
    m=max(T(s) for s in seen)
    print(sp,len(seen),"max left per visit",ml,"tau",m, "by n", [sum(len(s[0])==i for s in seen) for i in range(4)])
