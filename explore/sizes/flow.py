# The best rate each candidate block layout could reach, by flow alone: linear programming over where coal, sand and silicon
# can move at most, with only this about speed: an unloader moves 11 items a second, a belt, junction lane or router no more
# than it can. Reads the lines of `STATIC=1 LIST=1 small` (explore/small/search with search-power.patch) from stdin.
# python3 flow.py < list. Needs scipy. All rates in crafts of one smelter at full speed (1.5 a second).
import sys,re,ast,collections,multiprocessing as mp
D4=[(1,0),(0,1),(-1,0),(0,-1)]
CAP={'Unloader':11,'Belt0':8,'Belt1':11.1,'Belt2':11.1,'Belt3':40,'Router':7.5,'Span0':13,'Span1':30,'Junction':14}
def parse(l):
    l,_,o=l.partition(' | ')
    m=re.match(r'L (\[.*?\]) (\[.*?\]) (\[.*?\]) (.*)$',l)
    f=lambda s:ast.literal_eval(s)
    t=[]
    for x in m[4].split():
        k,_,a=x.partition('(');a=a.rstrip(')').split(',') if a else []
        t.append((k,)+tuple((v=='true') if v in('true','false') else int(v) for v in a))
    return f(m[1]),f(m[2]),f(m[3]),t
def graph(ports,sm,mv,t):
    """arcs: (item, from, to). Nodes: ('m',j,d,n), ('s',k), 'in', 'out'."""
    cell={}
    for k,(a,b) in enumerate(sm):
        for dx in(0,1):
            for dy in(0,1): cell[a+dx,b+dy]=('s',k)
    for j,p in enumerate(mv): cell[p]=('m',j)
    W=max(x for x,_ in cell)+1
    return cell
def arcs(ports,sm,mv,t,w,h,ok):
    # ok: the sides where silicon can get out and coal and sand surely don't
    cell=graph(ports,sm,mv,t)
    def side(j,e):
        p=(mv[j][0]+D4[e][0],mv[j][1]+D4[e][1])
        if not(0<=p[0]<w and 0<=p[1]<h): return None
        return cell.get(p,('inert',))
    def enter(j,d,n,belt):
        k=t[j];back=(d+2)%4
        if k[0]=='Belt': ok=(k[2]!=back and (belt or k[2]==d)) if k[1]==2 else k[2]!=back
        elif k[0]=='Span':
            if k[2]==99: ok=False
            else:
                a,b=mv[j],mv[k[2]];l=0 if b[0]>a[0] else 1 if b[1]>a[1] else 2 if b[0]<a[0] else 3;ok=l!=back
        elif k[0] in('Sorter','Gate'): ok=n<2
        elif k[0]=='Unloader': ok=False
        else: ok=True
        return node(j,d,n) if ok else None
    def node(j,d,n):
        k=t[j][0]
        if k in('Sorter','Gate'): return('m',j,d,n)
        if k=='Junction': return('m',j,d,0)
        return('m',j,4,0)
    out=[]
    pumps=lambda j:t[j][0]=='Unloader' and (t[j][1] in(0,1) or t[j][1]==3 and any(side(j,e) and side(j,e)[0]=='s' for e in range(4)))
    for item in range(3):
        seen=set();st=[]
        def give(src,j,d,n):
            belt=t[j][0]=='Belt' and t[j][1]<3
            c=side(j,d)
            if c is None:
                if (j,d) in ok and item==2: out.append((item,src,'out'))
            elif c[0]=='s':
                if item!=2: out.append((item,src,c))
            elif c[0]=='m':
                x=enter(c[1],d,n,belt)
                if x: out.append((item,src,x));st.append(x)
        for k in range(len(sm)):
            for j in range(len(mv)):
                for d in range(4):
                    if side(j,d)==('s',k):
                        if t[j][0]=='Unloader' and t[j][1] in(3,item): x=('m',j,4,0);out.append((item,('s',k),x));st.append(x)
                        elif item==2:
                            x=enter(j,(d+2)%4,0,False)
                            if x: out.append((item,('s',k),x));st.append(x)
        if item<2:
            j,d=ports[PORT[item]]
            x=('m',j,4,0) if t[j][0]=='Span' else enter(j,(d+2)%4,0,True)
            if x: out.append((item,'in',x));st.append(x)
        while st:
            x=st.pop()
            if x in seen: continue
            seen.add(x);_,j,d,n=x;k=t[j]
            if k[0]=='Belt':
                es=[k[2]] if k[1]<3 else [e for e in range(4) if e!=(k[2]+2)%4]
                for e in es: give(x,j,e,0)
                if k[1]==3:
                    for e in range(4):
                        c=side(j,e)
                        if c and c[0]=='m' and t[c[1]][0]=='Unloader': y=('m',c[1],4,0);out.append((item,x,y));st.append(y)
            elif k[0]=='Junction': give(x,j,d,0)
            elif k[0]=='Span':
                if k[2]==99:
                    for e in range(4): give(x,j,e,0)
                else: y=('m',k[2],4,0);out.append((item,x,y));st.append(y)
            elif k[0]=='Sorter':
                if (k[1]==item)!=k[2]: give(x,j,d,n+1)
                else: give(x,j,(d+1)%4,n+1);give(x,j,(d+3)%4,n+1)
            elif k[0]=='Gate':
                for e in(0,1,3): give(x,j,(d+e)%4,n+1)
            else:
                for e in range(4): give(x,j,e,0)
    return list(dict.fromkeys(out))
PORT=(1,0) # items as in sim2: 0 sand, 1 coal, 2 silicon; ports: coal, sand
def outs(l): return ast.literal_eval(l.partition(' | ')[2])
def best(line,w,h):
    from scipy.optimize import linprog
    ports,sm,mv,t=parse(line);ok=set(outs(line));A=arcs(ports,sm,mv,t,w,h,ok);n=len(A);K=len(sm)
    eq=collections.defaultdict(dict);ub=collections.defaultdict(dict)
    for v,(i,a,b) in enumerate(A):
        if a!='in': eq[i,a][v]=eq[i,a].get(v,0)-1
        if b!='out': eq[i,b][v]=eq[i,b].get(v,0)+1
        if a!='in' and a[0]=='m' and t[a[1]][0] not in('Sorter','Gate'):
            q=t[a[1]];key=(a[1],a[2]) if q[0]=='Junction' else (a[1],)
            ub[key][v]=1
    use={0:2,1:1,2:-1}
    R=[];rhs=[]
    for k in range(K):
        for i in range(3): eq[i,('s',k)][n+k]=-use[i]
    for d in eq.values(): R.append(d);rhs.append(0)
    U=[];c=[]
    for key,d in ub.items():
        q=t[key[0]];U.append(d);c.append(CAP[q[0]+(str(q[1]) if q[0] in('Belt','Span') else '')]/1.5)
    from scipy.sparse import lil_matrix
    def mat(rows):
        m=lil_matrix((len(rows),n+K))
        for r,d in enumerate(rows):
            for v,x in d.items(): m[r,v]=x
        return m.tocsr()
    r=linprog([0]*n+[-1]*K,A_ub=mat(U) if U else None,b_ub=c if U else None,A_eq=mat(R),b_eq=rhs,bounds=[(0,None)]*n+[(0,1)]*K,method='highs')
    return -r.fun,sm,line
def job(a): return best(*a)
if __name__=='__main__':
    w,h=int(sys.argv[1]),int(sys.argv[2]);need=float(sys.argv[3])
    L=[l.strip() for l in sys.stdin if l.startswith('L ')]
    c=collections.defaultdict(list)
    with mp.Pool(4) as p:
        for v,sm,l in p.imap_unordered(job,[(l,w,h) for l in L],64): c[str(sm)].append((v,l))
    for k,x in c.items():
        x.sort(key=lambda a:-a[0]);print(len(x),k,'best',round(x[0][0],4),'over need',sum(a[0]>need+1e-6 for a in x))
        print('   ',collections.Counter(round(a[0],2) for a in x).most_common(8));print('   ',x[0][1])
