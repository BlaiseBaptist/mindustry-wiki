"""join.py OUT A[:m][f] B[:mf] ...: puts design files side by side; m mirrors left-right, f flips top-bottom.
'drop=N' drops the N-th coal inlet (counted over all) and makes its tile an unset unloader."""
import sys
M=str.maketrans('><rl0213'[:8],'<>lr2031'[:8])
def load(a):
    f,_,m=a.partition(':'); rows=[];ports=[];tos=[]
    for l in open(f):
        l=l.rstrip('\n')
        if not l or l[0]=='#': continue
        w=l.split()
        if w[0]=='in': ports.append(['in',w[1],int(w[2]),int(w[3]),w[4]])
        elif w[0]=='out': ports.append(['out','',int(w[1]),int(w[2]),w[3]])
        elif w[0]=='to': tos.append(list(map(int,w[1:])))
        else: rows.append(l)
    W,H=len(rows[0]),len(rows)
    g={(x,H-1-r):c for r,row in enumerate(rows) for x,c in enumerate(row)}
    sm=[k for k,c in g.items() if c=='S']
    def turn(c,mx,fy):
        for base in ('>^<v','ruld','0123'):
            if c in base:
                i=base.index(c)
                if mx and i%2==0: i=2-i
                if fy and i%2==1: i=4-i
                return base[i%4]
        return c
    mx,fy='m' in m,'f' in m
    X=(lambda x:W-1-x) if mx else (lambda x:x); Y=(lambda y:H-1-y) if fy else (lambda y:y)
    o={(X(x),Y(y)):turn(c,mx,fy) for (x,y),c in g.items() if c not in 'Ss'}
    for x,y in sm:
        x0=min(X(x),X(x+1));y0=min(Y(y),Y(y+1))
        for d in((0,0),(1,0),(0,1),(1,1)): o[x0+d[0],y0+d[1]]='s'
        o[x0,y0]='S'
    sd={'east':'west','west':'east'} if mx else {}
    if fy: sd.update(north='south',south='north')
    ports=[[a,b,X(x),Y(y),sd.get(s,s)] for a,b,x,y,s in ports]
    return W,H,o,ports,[[X(a),Y(b),X(c),Y(d)] for a,b,c,d in tos]
def join(args,drop=()):
    x0=0;g={};P=[];T=[]
    for a in args:
        W,H,o,p,t=load(a)
        g.update({(x+x0,y):c for (x,y),c in o.items()})
        P+=[[q[0],q[1],q[2]+x0,q[3],q[4]] for q in p]; T+=[[q[0]+x0,q[1],q[2]+x0,q[3]] for q in t]; x0+=W
    coal=[p for p in P if p[1]=='coal']
    for n in drop: P.remove(coal[n]); g[coal[n][2],coal[n][3]]='U'
    s='\n'.join(''.join(g[x,y] for x in range(x0)) for y in range(H-1,-1,-1))+'\n'
    for a,b,x,y,d in P: s+=' '.join(filter(None,[a,b,str(x),str(y),d]))+'\n'
    for t in T: s+='to '+' '.join(map(str,t))+'\n'
    return s
if __name__=='__main__':
    a=sys.argv[2:]; d=[int(q[5:]) for q in a if q.startswith('drop=')]
    open(sys.argv[1],'w').write(join([q for q in a if not q.startswith('drop=')],d))
