"""Do the roles of plastanium conveyors depend on the order of the file? A port of Blocks.lay, tried on every way to put n
of them (each turned any way) into a w x h box, in every order and with every order of each one's neighbours.
    python3 explore/rename/docks.py N W H"""
import itertools, sys
D=[(1,0),(0,1),(-1,0),(0,-1)]
def replay(pl, order, rings):                 # pl: [(x,y,rot)], order: placement; rings[i]: neighbours as (tile, side)
    pos={t:i for i,t in enumerate(order)}; n=len(pl); dock=['H']*n; busy=[False]*n
    def at(i,d,lim):
        for t,s in rings[i]:
            if s==d and pos[t]<lim: return t
    def new(i,lim):
        r=pl[i][2]; o=at(i,(r+2)%4,lim); un=lambda t: dock[t]=='U'
        behind=o is not None and (un(o) or pl[o][2]==r)
        def side(d):
            t=at(i,d,lim); return t is not None and not un(t) and pl[t][2]==(d+2)%4
        straight=not side((r+3)%4) and not side((r+1)%4)
        faced=any(pos[t]<lim and pl[t][2]==(s+2)%4 for t,s in rings[i])
        if not straight: return 'H'
        if at(i,r,lim) is not None: return 'L' if (not behind or un(o)) and not faced else 'H'
        return 'U' if behind else 'H'
    for i in order:
        lim=pos[i]+1; stack=[[i,[(i,0)]+list(rings[i])]]; fuel=64*(n+1)
        while stack:
            fuel-=1
            if fuel<0: return 'short'
            f=stack[-1]
            if not f[1]: busy[f[0]]=False; stack.pop(); continue
            t,_=f[1].pop(0)
            if pos[t]<lim and not (busy[t] and dock[t]!='U'):
                d=new(t,lim)
                if d!=dock[t]: dock[t]=d; busy[t]=True; stack.append([t,list(rings[t])])
    return ''.join(dock)
if __name__=='__main__':
    n,w,h=map(int,sys.argv[1:]); hits=0; seen=0
    for cells in itertools.combinations([(x,y) for y in range(h) for x in range(w)],n):
        near=[[(j,d) for j in range(n) for d in range(4) if (cells[i][0]+D[d][0],cells[i][1]+D[d][1])==cells[j]] for i in range(n)]
        for rots in itertools.product(range(4),repeat=n):
            pl=[c+(r,) for c,r in zip(cells,rots)]; seen+=1
            res={o:{replay(pl,o,rg) for rg in itertools.product(*[list(itertools.permutations(x)) for x in near])} for o in itertools.permutations(range(n))}
            if len({frozenset(v) for v in res.values()})>1:
                hits+=1
                if hits<4: print(pl,{o:sorted(v) for o,v in res.items()})
    print(n,'in',w,h,':',hits,'of',seen,'depend on the order')
