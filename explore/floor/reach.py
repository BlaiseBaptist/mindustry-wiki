#!/usr/bin/env python3
# Which boxes have room for n machines s x s if items only have to be able to reach them? reach.py N S POWER RAWS W H [show]
# Every free tile does all a carrying tile could: 'O' takes from inlets, tiles and machines and gives to all; 'U' (an unloader)
# draws anything out of machines, takes from nothing else. A tile left empty is never better. Prints the first layout found.
import sys,itertools
def boxes(n,s,power,raws,w,h,show=False):
    cells=[(i,j) for i in range(w) for j in range(h)]
    spots=[(x,y) for x in range(w-s+1) for y in range(h-s+1)]
    cov={p:frozenset((p[0]+a,p[1]+b) for a in range(s) for b in range(s)) for p in spots}
    D=[(1,0),(0,1),(-1,0),(0,-1)]
    found=[]
    def place(k,start,used,ms):
        if k==0: yield ms,used; return
        for t in range(start,len(spots)):
            c=cov[spots[t]]
            if not (c&used): yield from place(k-1,t+1,used|c,ms+[spots[t]])
    for ms,used in place(n,0,frozenset(),[]):
        free=[c for c in cells if c not in used]
        own={}
        for m,p in enumerate(ms):
            for c in cov[p]: own[c]=m
        for nd in (free if power else [None]):
            fr=[c for c in free if c!=nd]; idx={c:i for i,c in enumerate(fr)}
            nb=[[idx[(c[0]+a,c[1]+b)] for a,b in D if (c[0]+a,c[1]+b) in idx] for c in fr]
            mb=[sorted({own[(c[0]+a,c[1]+b)] for a,b in D if (c[0]+a,c[1]+b) in own}) for c in fr]
            out=[sum(not(0<=c[0]+a<w and 0<=c[1]+b<h) for a,b in D) for c in fr]
            if len({m for x in mb for m in x})<n: continue
            touch=[i for i in range(len(fr)) if mb[i]]
            for r in range(len(touch)+1):
              for us in itertools.combinations(touch,r):
                U=set(us)
                # where every raw may come in and the product go out: sides on the rim
                rims=[i for i in range(len(fr)) if out[i]]
                def flood(srcs):
                    seen=set(srcs); mach=set(); st=list(srcs)
                    while st:
                        i=st.pop()
                        for j in nb[i]:
                            if j not in U and j not in seen: seen.add(j); st.append(j)
                        for m in mb[i]:
                            if m not in mach:
                                mach.add(m)
                                for u in U:
                                    if m in mb[u] and u not in seen: seen.add(u); st.append(u)
                    return mach
                full={i for i in rims if i not in U and len(flood([i]))==n}
                # the product: from machine m to an outlet, never through a machine
                def gets_out(m,o):
                    seen={i for i in range(len(fr)) if m in mb[i]}; st=list(seen)
                    while st:
                        i=st.pop()
                        if i==o: return True
                        for j in nb[i]:
                            if j not in U and j not in seen: seen.add(j); st.append(j)
                    return False
                outs={o for o in rims if all(gets_out(m,o) for m in range(n))}
                # one inlet a raw that reaches all machines, one outlet that all reach (more ports only take more sides; see below)
                ok=False
                for o in outs:
                    room=sum(out[i]-(i==o) for i in full)
                    if room>=raws: ok=True
                # several outlets and inlets: union of floods; checked with counts of sides
                if not ok:
                    ok=many(rims,out,U,flood,gets_out,n,raws)
                if ok:
                    found.append((ms,nd,[fr[i] for i in U]))
                    if show: draw(ms,nd,fr,U,w,h,cov)
                    return found
    return found
def many(rims,out,U,flood,gets_out,n,raws):
    ins=[i for i in rims if i not in U]; F={i:flood([i]) for i in ins}; G={o:frozenset(m for m in range(n) if gets_out(m,o)) for o in rims}
    def covers(sets):
        r=[]
        for k in (1,2,3):
            for c in itertools.combinations(sets,k):
                if len(set().union(*[sets[i] for i in c]))==n and not any(set(x)<set(c) for x in r): r.append(c)
        return r
    A=covers(F); B=covers(G)
    for b in B:
        for ch in itertools.combinations_with_replacement(A,raws):
            use={}
            for c in list(ch)+[b]:
                for i in c: use[i]=use.get(i,0)+1
            if all(use[i]<=out[i] for i in use): return True
    return False
def draw(ms,nd,fr,U,w,h,cov):
    for j in reversed(range(h)):
        r=''
        for i in range(w):
            c=(i,j); t='.'
            for m,p in enumerate(ms):
                if c in cov[p]: t=str(m)
            if c==nd: t='n'
            if c in fr: t='u' if fr.index(c) in U else 'o'
            r+=t
        print(r)
if __name__=='__main__':
    n,s,power,raws,w,h=map(int,sys.argv[1:7]); f=boxes(n,s,power,raws,w,h,len(sys.argv)>7); print(f'n={n} s={s} {w}x{h}={w*h}:', 'possible' if f else 'none',flush=True)
