"""pattern.py K N OUTDIR SEED: N random fillings of the brick lattice of 2x2 smelters and 2x1 service
pairs, 6 high, for K smelters (odd K: one smelter less, the free tiles in the last column pair).
Every inlet gets the pair JP (junction, phase inlet) or PJ, other edge pairs are silicon exits,
inner pairs are unset unloaders. Starting points for hunt."""
import random,sys
K,N,out,seed=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3],int(sys.argv[4]); R=random.Random(seed); HOP=len(sys.argv)>5
W=K+K%2
nc,ns=-(-K//20),-(-K//10)
def covered(g,K,W):
    # every smelter needs a tile that takes silicon out: Q or a belt beside it, J/i/j straight above or below
    own={}
    for y in range(6):
        for x in range(W):
            if g[y][x]=='S':
                for a in(0,1):
                    for b in(0,1): own[x+a,y+b]=(x,y)
    ok=set()
    for y in(0,5):
        for x in range(W):
            c=g[y][x]; iny=y+(1 if y==0 else -1)
            if c in 'Qv^': ok|={own.get(p) for p in((x-1,y),(x+1,y),(x,iny))}
            if c in 'Jij': ok.add(own.get((x,iny)))
    return len(ok-{None})>=K
def one():
    g=[['s']*W for _ in range(6)]   # g[y][x]
    for x in range(0,W,2):
        for y in ((1,4) if x%4==0 else (0,3)): g[y][x]='S'
    def pair(x,y,s): g[y][x],g[y][x+1]=s
    edge=[(x,0 if x%4==0 else 5) for x in range(0,W,2)]
    inner=[(x,3 if x%4==0 else 2) for x in range(0,W,2)]
    outs=[];ins=[]
    def exits(x,y,s):
        for i in (0,1):
            if s[i] in 'JQij': outs.append((x+i,y,'north' if y else 'south'))
    # inlets apart from each other
    while True:
        at=R.sample(edge,nc+ns)
        xs=sorted(a[0] for a in at[nc:])
        if K>=12 and ns==2 and not(xs[0]<W/2-1 and xs[1]>W/2-1 and xs[1]-xs[0]>=W/2-2): continue
        if K<8 or all(abs(a[0]-b[0])>2 for a in at for b in at if a!=b): break
    for i,(x,y) in enumerate(at):
        left=R.random()<.5
        item='coal' if i<nc else 'sand'
        s=R.choice(['JP','QP','iP' if item=='sand' else 'jP']) ; s=s if left else s[::-1]
        pair(x,y,s); exits(x,y,s); ins.append((item,x+s.index('P'),y,'north' if y else 'south'))
    # a hop: the coal inlet also fills a linked phase conveyor beside it, which feeds a pair further on
    tos=[]
    for i,(item,x,y,side) in enumerate(list(ins)):
        if item=='coal' and K>=12 and HOP:
            x0=x-x%2; far=[e for e in edge if e not in at and e[1]==y and 4<=abs(e[0]-x0)<=10]
            if not far: continue
            e=R.choice(far); lx=x0+(x==x0)          # the other tile of the inlet's pair
            if (e[0]>x)!=(lx>x): x,lx=lx,x; ins[i]=(item,x,y,side)  # link away from the inlet
            outs=[o for o in outs if o[1]!=y or o[0] not in (x,lx)]
            pair(x0,y,'PP'); s=R.choice(['PQ','QP','PJ','JP']); pair(e[0],y,s); exits(e[0],y,s); at.append(e)
            tos.append((lx,y,e[0]+s.index('P'),y))
    rest=[e for e in edge if e not in at]
    for x,y in rest:
        s=R.choice(['Qv','vQ','QU','UQ','Qv','vQ'])
        if y: s=s.replace('v','^')
        pair(x,y,s); exits(x,y,s)
    for x,y in inner: pair(x,y,R.choice(['UU','UU','UU','UC','CU','AU','UA']))
    for i in range(-(-K//10)):
        x,y=R.choice(inner+rest); j=R.randrange(2); g[y][x+j]='N'; outs=[o for o in outs if o[:2]!=(x+j,y)]
    if K%2:
        x=W-2; y=R.choice([4,1] if x%4==0 else [3,0])
        for a in(0,1):
            for b in(0,1): g[y+a][x+b]='.'
    return g,ins,outs,tos,W
n=0
while n<N:
    g,ins,outs,tos,W=one()
    if not covered(g,K,W): continue
    s='\n'.join(''.join(r) for r in g[::-1])+'\n'
    for i in sorted(ins): s+=f"in {i[0]} {i[1]} {i[2]} {i[3]}\n"
    for o in outs: s+=f"out {o[0]} {o[1]} {o[2]}\n"
    for t in tos: s+='to %d %d %d %d\n'%t
    open(f'{out}/{n:04d}.txt','w').write(s)
    n+=1
