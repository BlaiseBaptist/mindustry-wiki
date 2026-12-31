# The drawings of No_36 with each free tile known only as: power node, unloader, or anything else (which passes any item on to all sides, and
# may link to any other such tile in its row or column). For how many choices can all seven smelters get coal and sand and be rid of their silicon,
# and what is the best rate if an unloader moves 11 items a second and one inlet 30? python3 classes.py  (needs scipy)
import re,sys,itertools,collections,multiprocessing as mp
NEED=7 # above 9 a second every one of the seven is needed
D4=[(1,0),(0,1),(-1,0),(0,-1)]
def drawings():
    s=open('model/SizesLists.bend').read();s=s[s.index('def left_36'):]
    s=s[:s.index('\ndef ',5)] if '\ndef ' in s[5:] else s
    out=set()
    for m in re.findall(r'S\.Drawing\{\[(.*?)\]\}',s):
        c=[(int(a)-1,int(b)-1) for a,b in re.findall(r'Cell\{(\d+)n, (\d+)n\}',m)]
        w=max(x for x,_ in c)+2;h=max(y for _,y in c)+2
        while w*h<36:
            if w<h: w,h=(w+1,h) if (w+1)*h<=36 and w+1 in(4,6,9) else (w,h+1)
            else: w,h=(w,h+1) if w*(h+1)<=36 and h+1 in(4,6,9) else (w+1,h)
        im=[]
        for t in range(2):
            for fx in(0,1):
                for fy in(0,1):
                    q=[((w-2-x) if fx else x,(h-2-y) if fy else y) for x,y in c]
                    W,H=w,h
                    if t: q=[(y,x) for x,y in q];W,H=h,w
                    im.append((-W,H,tuple(sorted(q,key=lambda p:(p[1],p[0])))))
        out.add(min(im))
    return [(-a,b,c) for a,b,c in sorted(out)]
def work(a):
    w,h,sm=a;occ={}
    for k,(x,y) in enumerate(sm):
        for i in(0,1):
            for j in(0,1): occ[x+i,y+j]=k
    free=[(x,y) for y in range(h) for x in range(w) if (x,y) not in occ];F=set(free)
    nb=lambda p:[(p[0]+dx,p[1]+dy) for dx,dy in D4]
    rim=lambda p:sum(not(0<=q[0]<w and 0<=q[1]<h) for q in nb(p))
    tch={p:{occ[q] for q in nb(p) if q in occ} for p in free}
    cnt=collections.Counter();best=(0,);keep=[]
    from scipy.optimize import linprog
    for nd in free:
        rest=[p for p in free if p!=nd]
        for r in range(len(rest)+1):
            for U in itertools.combinations(rest,r):
                U=set(U);M=[p for p in rest if p not in U]
                step={}
                for p in rest: step[p]=[q for q in nb(p) if q in M]+([q for q in M if q!=p and (q[0]==p[0] or q[1]==p[1])] if p not in U else [])+([q for q in nb(p) if q in U] if p not in U else [])
                def flood(start,sil):
                    seen=set();st=list(start);got=set()
                    while st:
                        p=st.pop()
                        if p in seen: continue
                        seen.add(p);st+=step[p]
                        if not sil:
                            for k in tch[p]-got: got.add(k);st+=[q for q in U if k in tch[q]]
                    return got,seen
                ports=[p for p in M if rim(p)]
                okout=set()
                for k in range(len(sm)):
                    _,s=flood([p for p in rest if k in tch[p]],True)
                    if any(rim(p) for p in s): okout.add(k)
                if len(okout)<NEED: cnt['silicon stays']+=1;continue
                g={p:flood([p],False)[0]&okout for p in ports}
                any_=False
                for p in ports:
                    for q in ports:
                        if p==q and rim(p)<2: continue
                        if len(g[p]&g[q])<NEED: continue
                        any_=True;keep.append((nd,sorted(U),p,q))
                cnt['fed' if any_ else 'not fed']+=1
    # the best flow for each (node, unloaders, coal port, sand port)
    res=[]
    for nd,U,p,q in keep:
        Us=set(U);rest=[x for x in free if x!=nd];M=[x for x in rest if x not in Us];A=[];K=len(sm)
        for i in range(3):
            for x in rest:
                for y in nb(x):
                    if y in M: A.append((i,x,y))
                    elif y in Us and x not in Us: A.append((i,x,y))
                    elif y in occ and i<2: A.append((i,x,('s',occ[y])))
                    if y in occ and (i==2 or x in Us): A.append((i,('s',occ[y]),x))
                if x not in Us: A+=[(i,x,y) for y in M if y!=x and (y[0]==x[0] or y[1]==x[1])]
                if i==2 and rim(x)-(x==p)-(x==q)>0: A.append((i,x,'out'))
        A=list(dict.fromkeys(A));A+=[(1,'in',p),(0,'in',q)];n=len(A)
        eq={};ub={}
        for v,(i,a_,b) in enumerate(A):
            if a_!='in': eq.setdefault((i,a_),{})[v]=-1
            if b!='out': eq.setdefault((i,b),{})[v]=1
            if a_ in Us: ub.setdefault(a_,{})[v]=1
        for k in range(K):
            for i,u in((0,2),(1,1),(2,-1)): eq.setdefault((i,('s',k)),{})[n+k]=-u
        def mat(R):
            m=[[0]*(n+K) for _ in R]
            for r,d in enumerate(R):
                for v,x in d.items(): m[r][v]=x
            return m
        r=linprog([0]*n+[-1]*K,A_ub=mat(ub.values()) if ub else None,b_ub=[11/1.5]*len(ub) if ub else None,A_eq=mat(eq.values()),b_eq=[0]*len(eq),bounds=[(0,30/1.5)]*n+[(0,1)]*K,method='highs')
        res.append((-r.fun,nd,U,p,q))
    res.sort(key=lambda a:-a[0])
    return a,dict(cnt),len(keep),sum(x[0]>6+1e-6 for x in res),res[:2]
if __name__=='__main__':
    ds=drawings()
    if sys.argv[1:]==['list']:
        for w,h,sm in ds: print(w,h,len(sm),*[v for p in sm for v in p])
        sys.exit()
    print(len(ds),'drawings')
    with mp.Pool(4) as p:
        for a,c,n,m,top in p.imap(work,ds): print(a[:2],a[2],c,'choices',n,'fast enough',m,'best',top[:1],flush=True)
