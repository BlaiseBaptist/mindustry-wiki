# The best flow for every choice that classes.cpp leaves (MODE 3), with one bound only: an unloader moves 11 items a second.
# An unlinked end takes only from links and its inlet, a linked one gives only to its target. python3 classflow.py < left3.txt
import sys,collections,multiprocessing as mp
from scipy.optimize import linprog
from scipy.sparse import coo_matrix
D4=[(1,0),(0,1),(-1,0),(0,-1)]
def solve(l,cap=11,ban=()):
    a,b,c=l.split(' | ');v=list(map(int,a.split()[1:]));w,h,K=v[:3];sm=[(v[3+2*i],v[4+2*i]) for i in range(K)]
    T=[tuple(map(int,x.split(','))) for x in b.split()];ps=list(map(int,c.split()))
    cell={}
    for k,(x,y) in enumerate(sm):
        for i in(0,1):
            for j in(0,1): cell[x+i,y+j]=-1-k
    for i,t in enumerate(T): cell[t[0],t[1]]=i
    side=[[cell.get((t[0]+dx,t[1]+dy)) for dx,dy in D4] for t in T];rim=[s.count(None) for s in side]
    def tw(i,j):
        p,q=T[i],T[j];return 0 if q[0]>p[0] else 1 if q[1]>p[1] else 2 if q[0]<p[0] else 3
    base=[]
    for i in range(3):
        for a,t in enumerate(T):
            c=t[2]
            if c==0: continue
            if i==2 and rim[a] and c!=4 and a not in ban: base.append((i,a,'out'))
            if c==4: base.append((i,a,t[3]))
            for e in range(4):
                b=side[a][e]
                if b is None: continue
                if b<0:
                    if i<2 and c!=4: base.append((i,a,('s',-1-b)))
                    if c==1 or i==2 and(c==2 or c==4 and tw(a,t[3])!=e): base.append((i,('s',-1-b),a))
                elif c!=4:
                    k=T[b][2]
                    if k==2 or k==4 and tw(b,T[b][3])!=(e+2)%4 or k==1 and c==2: base.append((i,a,b))
    best=(0,)
    for p in ps:
        for q in ps:
            if p==q and rim[p]<2: continue
            A=[x for x in base if not(x[2]=='out' and rim[x[1]]-(x[1]==p)-(x[1]==q)<1)]+[(1,'in',p),(0,'in',q)];n=len(A)
            eq={};R=[[],[],[]];U={}
            def put(key,v,x):
                r=eq.setdefault(key,len(eq));R[0].append(r);R[1].append(v);R[2].append(x)
            for v,(i,a,b) in enumerate(A):
                if a!='in': put((i,a),v,-1)
                if b!='out': put((i,b),v,1)
                if not isinstance(a,(str,tuple)) and T[a][2]==1: U.setdefault(a,[]).append(v)
            for k in range(K):
                for i,u in((0,2),(1,1),(2,-1)): put((i,('s',k)),n+k,-u)
            M=coo_matrix((R[2],(R[0],R[1])),shape=(len(eq),n+K)).tocsr()
            ur=[(r,v) for r,x in enumerate(U.values()) for v in x]
            ub=coo_matrix(([1]*len(ur),([r for r,_ in ur],[v for _,v in ur])),shape=(len(U),n+K)).tocsr() if ur else None
            s=linprog([0]*n+[-1]*K,A_ub=ub,b_ub=[cap/1.5]*len(U) if ur else None,A_eq=M,b_eq=[0]*len(eq),bounds=[(0,None)]*n+[(0,1)]*K,method='highs')
            if -s.fun>best[0]+1e-9: best=(-s.fun,p,q)
            if -s.fun>6+1e-6 and not FULL: return best,l
    return best,l
FULL=False
if __name__=='__main__':
    L=[x.strip() for x in sys.stdin if x.startswith('C')]
    c=collections.defaultdict(list)
    with mp.Pool(4) as p:
        for r,l in p.imap_unordered(solve,L,8): c[l.split(' | ')[0]].append((r,l))
    for k,x in c.items():
        x.sort(key=lambda a:-a[0][0]);m=[a for a in x if a[0][0]>6+1e-6]
        print(k,len(x),'fast enough',len(m),collections.Counter(round(a[0][0],2) for a in x).most_common(6));
        for r,l in m[:3]: print('   ',r,l.split(' | ')[1])
