import sys,json,re,os
out=sys.argv[1]; os.makedirs(out,exist_ok=True); n=0; seen=set()
W3=['coal','sand','silicon']; D={'E':'east','N':'north','W':'west','S':'south'}
def one(txt,want):
    L=txt.strip().split('\n'); score=int(L[0].split()[1]); rows=L[1:-1]; info=L[-1]; H=len(rows); W=len(rows[0]); g={(x,H-1-r):rows[r][x] for r in range(H) for x in range(W)}
    m=re.match(r'coal (\d+),(\d+) (.)  sand (\d+),(\d+) (.)  out(.*)',info)
    P=(int(m[1]),int(m[2])); Q=(int(m[4]),int(m[5])); tiles=[]; sm={}; free=[]
    for y in range(H):
        for x in range(W):
            c=g[x,y]; t=None
            if c in 'ABCDEFGH':
                if c not in sm: sm[c]=(x,y); tiles.append(dict(block='silicon-smelter',x=x,y=y,rot=0))
                continue
            if c=='.': free.append((x,y)); continue
            t=dict(x=x,y=y,rot=0)
            if c=='g': t['block']='underflow-gate'
            elif c=='+': t['block']='junction'
            elif c in 'PQ': t['block']='phase-conveyor'
            elif c in '>^<v': t['block']='titanium-conveyor'; t['rot']='>^<v'.index(c)
            elif c in '123': t['block']='sorter'; t['item']=W3['123'.index(c)]
            elif c in '456': t['block']='inverted-sorter'; t['item']=W3['456'.index(c)]
            elif c in 'ucs': t['block']='unloader'; t['item']={'u':'silicon','c':'coal','s':'sand'}[c]
            elif c=='o': t['block']='bridge-conveyor'
            elif c in 'RULD':
                t['block']='bridge-conveyor'; dx,dy=[(1,0),(0,1),(-1,0),(0,-1)]['RULD'.index(c)]
                k=1
                while g.get((x+k*dx,y+k*dy))!='o': k+=1
                t['to']=[x+k*dx,y+k*dy]
            else: raise Exception(c)
            tiles.append(t)
    res=[]
    for f in free[:1] if len(free)==1 else free:
        links=[]
        for c,(x,y) in sm.items():
            if not any(abs(f[0]-a)+abs(f[1]-b)==1 for a in (x,x+1) for b in (y,y+1)): links.append([x,y])
        res.append(dict(name='k6',tiles=tiles+[dict(block='power-node',x=f[0],y=f[1],rot=0,links=links)],inlets=[dict(item='coal',x=P[0],y=P[1],**{'from':D[m[3]]},rate=want),dict(item='sand',x=Q[0],y=Q[1],**{'from':D[m[6]]},rate=2*want)],
          outlets=[dict(x=int(a),y=int(b),side=D[s]) for a,b,s in re.findall(r'(\d+),(\d+)([ENWS])',m[7])],nodes=[list(f)],want=want))
    return score,res[:1]
for fn in sys.argv[3:]:
    for txt in open(fn).read().split('\n\n'):
        if not txt.strip().startswith('score'): continue
        s,r=one(txt,float(sys.argv[2]))
        key=json.dumps(r)
        if not r or key in seen: continue
        seen.add(key); json.dump(r[0],open(f'{out}/c{n}.json','w')); open(f'{out}/c{n}.txt','w').write(txt+'\n'); n+=1
print(n)
