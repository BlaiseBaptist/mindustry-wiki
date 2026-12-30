import glob,re,sys
def parse(b):
    L=b.split('\n'); g=L[1:6][::-1]; return g,L[6]
D=[(1,0),(0,1),(-1,0),(0,-1)]
def dirof(c): return 'ENWS'.index(c)
def marg(b):
    g,io=parse(b); H=5;W=7
    at=lambda x,y: g[y][x] if 0<=x<W and 0<=y<H else None
    m=re.match(r'coal (\d),(\d) (.)\s+sand (\d),(\d) (.)',io); cx,cy,cd,sx,sy,sd=m.groups()
    def near(x,y,d,ore):
        got=set(); seen=set()
        def go(x,y,d,k): # item enters x,y moving d
            c=at(x,y)
            if c is None or (x,y,d) in seen: return
            seen.add((x,y,d))
            if c in 'ABCDEF': got.add(c); return
            f=[d]; s=[(d+1)%4,(d+3)%4]
            if c=='g': t=f+s
            elif c=='+': t=f
            elif c in '123': t=f if '123'.index(c)==ore else s
            elif c in '456': t=s if '456'.index(c)==ore else f
            elif c in '>^<v': t=['>^<v'.index(c)]
            else: return
            for e in t: go(x+D[e][0],y+D[e][1],e,k+1)
        c=at(x,y)
        if c in 'PQ':
            for e in range(4): go(x+D[e][0],y+D[e][1],e,0)
        else: go(x,y,(d+2)%4,0)
        return got
    out=[]
    for ore,(x,y,d,ch) in enumerate([(int(cx),int(cy),dirof(cd),'c'),(int(sx),int(sy),dirof(sd),'s')]):
        n=near(x,y,d,ore); G=[]; bad=0
        for yy in range(H):
            for xx in range(W):
                if at(xx,yy)==ch:
                    G.append({at(xx+a,yy+e) for a,e in D}&set('ABCDEF'))
                    bad+=sum((at(xx+a,yy+e) or '.') in '+g123456><^v' for a,e in D)
        u={i:set().union({i},*[q for q in G if i in q]) for i in 'ABCDEF'}
        um=min(len(v) for v in u.values())
        P=at(x,y) in 'PQ'
        out.append((10*len(n)+(25 if P else 9)-10*(6-um),len(n),um,P,bad,G))
    return out,('.' in ''.join(g))
if __name__=='__main__':
    S={}
    for f in glob.glob('*.txt'):
        for b in open(f).read().split('\n\n'):
            if b.startswith('score') and 'MIX' not in b and len(b.split('\n'))>=7 and len(b.split('\n')[1])==7:
                b=b.rstrip('\n'); S['\n'.join(b.split('\n')[1:])]=b
    R=[]
    for b in S.values():
        o,node=marg(b)
        g,_=parse(b)
        q=[(x,y) for y in range(5) for x in range(7) if g[y][x] in 'PQ']
        line=len(q)==2 and (q[0][0]==q[1][0] or q[0][1]==q[1][1])
        if node and not line: R.append((min(o[0][0]*1.5 if 0 else o[0][0],o[1][0]),-sum(k[4] for k in o),o[0][0]+o[1][0],b,o))
    R.sort(key=lambda r:r[:3],reverse=True); print(len(R))
    for r in R[:int(sys.argv[1])]: print(r[3]); print([k[:5] for k in r[4]],'\n')
