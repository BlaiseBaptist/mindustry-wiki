"""roomfind.py OUT.json SECONDS [IN.json]: the room as a sum of fixed terms (roomlib.h): LP for the weights, a climbing attacker for new states, and round again."""
import ctypes as C,faulthandler,numpy as np,json,sys,time,os
from scipy.optimize import linprog
from scipy.sparse import csr_matrix,hstack,eye
L=C.CDLL(os.environ.get('LIB','/tmp/claude-0/s/884342284361/scratchpad/roomfind.so')); L.name.restype=C.c_char_p; G=L.count(); N=[L.name(i).decode() for i in range(G)]; NV=43; faulthandler.enable()
K='tick l h a r e 6 8 k cap low'.split(); EPS=float(os.environ.get('EPS','.02')); REG=float(os.environ.get('REG','.02'))
def attack(c,secs,seed,mx=20000):
    D=np.zeros((mx,G)); need=np.zeros(mx); vi=np.zeros(mx); k=np.zeros(mx,np.int32); st=np.zeros((mx,2*NV),np.int32); w=np.zeros(11); p=lambda a:a.ctypes.data_as(C.c_void_p)
    n=L.climb(p(np.ascontiguousarray(c,float)),C.c_double(secs),seed,p(D),p(need),p(vi),p(k),p(st),mx,C.c_double(EPS),p(w)); return D[:n],need[:n],vi[:n],k[:n],st[:n],w
SC=np.array([1. if n[-1] in '0123456789' and ('<' in n) else 1 for n in N])
def g_of(x): g=np.zeros(600); x=np.ascontiguousarray(x,np.int32); L.evalv(x.ctypes.data_as(C.c_void_p),g.ctypes.data_as(C.c_void_p)); return g[:G]
def rows(AS,G):   # the rows again from the states
    D=np.zeros((len(AS),G))
    for i,a in enumerate(AS): k=a[-1]; p=g_of(a[:NV]); q=g_of(a[NV:-1]); D[i]=p-q if k<9 else -p if k==9 else q
    return D
def lp(D,need,c0=None):   # min REG*|c - c0| + sum of slack
    n,m=D.shape; c0=np.zeros(m) if c0 is None else c0; A=csr_matrix(D); nd=need-D@c0; MARGIN=float(os.environ.get('MARGIN','.03'))
    cost=np.concatenate([np.full(2*m,REG),np.ones(n)]); M=hstack([-A,A,-eye(n)]).tocsr()
    r=linprog(cost,A_ub=M,b_ub=-(nd+MARGIN),bounds=[(0,30)]*(2*m)+[(0,None)]*n,method='highs-ipm',options={'time_limit':150}); return (c0+r.x[:m]-r.x[m:2*m],r.x[2*m:]) if r.x is not None else (None,None)
VN='cl ch ca cr ce sl sh sa sr se pl ph pa pr pe n e1 e2 e3 wc dc o q b u ws ds T6 i6 T8 i8 v Lg fl fh fa fr fe f6 f8 fk fP fO'.split()
def say(x):
    s=dict(zip(VN,map(int,x))); return ' '.join('%s%d-%d%s%s'%(a,s['c'+a],s['p'+a],'' if s['f'+a] else '~','!' if s['s'+a]<2 else '') for a in 'lhare')+' n%(n)d %(e1)d,%(e2)d,%(e3)d w%(wc)d+%(dc)d 6:%(T6)d/%(i6)d 8:%(T8)d/%(i8)d v%(v)d f%(f6)d%(f8)d%(fk)d'%s
def show(c): return ' '.join('%s:%.2f'%(N[i],c[i]) for i in np.argsort(-abs(c)) if abs(c[i])>.004)
if __name__=='__main__':
    out,secs=sys.argv[1],float(sys.argv[2]); c=np.zeros(G)
    if len(sys.argv)>3: d=json.load(open(sys.argv[3])); c=np.array([d.get(n,0) for n in N])
    else:
        for n in ('z1<8+0','z2<8+11','z3<8+22','a<6+0','l<e+6'): c[N.index(n)]=1
    AD=np.zeros((0,G)); An=np.zeros(0); AS=np.zeros((0,2*NV+1),int); MARGIN=float(os.environ.get('MARGIN','.03')); t0=time.time(); r=0; print(G,'terms',flush=True); RF=out+'.npz'
    if os.path.exists(RF): z=np.load(RF); AS=z['AS']; An=z['An']; AD=rows(AS,G); print(len(An),'rows kept')
    while time.time()-t0<secs:
        D,need,vi,k,st,w=attack(c,float(os.environ.get('ATT','6')),r+1); print('%4.0fs %d: %d hits |'%(time.time()-t0,r,len(vi)),' '.join('%s:%.1f'%(a,b) for a,b in zip(K,w) if b>EPS),flush=True)
        if not len(vi): print('NOTHING FOUND'); break
        pick=[]; rng=np.random.default_rng(r)
        for e in range(11):
            I=np.nonzero(k==e)[0]; 
            if len(I): pick+=list(I[np.argsort(-vi[I])[:60]])+list(rng.choice(I,min(len(I),140),replace=False))
        pick=sorted(set(pick)); AD=np.vstack([AD,D[pick]]); An=np.concatenate([An,need[pick]]); AS=np.vstack([AS,np.hstack([st[pick],k[pick][:,None]])]); _,u=np.unique(np.round(np.hstack([AD,An[:,None]]),4),axis=0,return_index=True); AD,An,AS=AD[u],An[u],AS[u]
        np.savez(RF,AS=AS,An=An); x,s=lp(AD,An); 
        if x is None: print('no LP answer'); break
        c=x; print('      %d rows, left %.2f (most %.2f), weights %d, |c| %.1f'%(len(An),s.sum(),s.max(),(abs(c)>.004).sum(),abs(c).sum()),flush=True); json.dump({n:float(v) for n,v in zip(N,c) if abs(v)>1e-5},open(out,'w')); r+=1
        if len(An)>14000: g=AD@c-An; o=np.argsort(g)[:9000]; AD,An,AS=AD[o],An[o],AS[o]
        if r==1 or s.max()>.2:
            for i in np.argsort(-s)[:2]:
                if s[i]>.2: print('        stuck %.2f'%s[i],K[AS[i][-1]],say(AS[i][:NV]),'\n                  >',say(AS[i][NV:-1]))
    print(show(c))
