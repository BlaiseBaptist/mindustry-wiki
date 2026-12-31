"""ice4.py (ice3.py with climb.cpp as a second, fast attacker that starts from the states Z3 found)
   ice.py LIM SECONDS: one more line n <= L(state), L = sum c_i f_i, so that no coal is lost at a lag under LIM. Z3 is the attacker (every event, exact), a mixed integer program finds c:
each broken step s -> t asks for  L(t) - L(s) >= n' - n   or   L(t) >= what n' can be at most there.   A loss asks for L(s) <= T(t).
Env GOAL=stop_h/r/e/a: instead of the loss, no coal stop of that smelter at a lag over LIM - 104: L(s) <= LIM - 104 where it has none.
Env AF=1: only while A is full or was a moment ago (L is asked for nowhere else, and entering must be paid by the T bound)."""
import sys,os,time,json,numpy as np
from z3 import *
from multiprocessing import Pool
from scipy.optimize import milp,LinearConstraint,Bounds
LIM,SECS=int(sys.argv[1]),float(sys.argv[2]); os.environ.setdefault('CS','3000'); os.environ.setdefault('K1','0'); os.environ.setdefault('K2','0'); AF=os.environ.get('AF','0')=='1'; GOAL=os.environ.get('GOAL','loss'); TH=LIM-104; X=GOAL[-1]; USE=[x for x in os.environ.get('USE','').split(',') if x]   # USE: files of lines found before
sys.argv=['settle.py','1756',str(LIM)]
import settle as S,rules as r
mx=r.mx
def feats(s):
    i=lambda c: If(c,1,0); p=lambda e: mx(e,0); h,q,e=s['yh'],s['yr'],s['ye']; H,R,E=s['ch'],s['cr'],s['ce']
    F=[('1',IntVal(1))]+[(k,s[k]) for k in ('yl','yh','ya','yr','ye','m','W','x6','x8','u6','u8','b','vl','vh','va','vr','ve','vk','v6','v8')]+[('Rk',mx(s['R']+s['vk'],8))]
    F+=[('r<h',i(R<H)),('h<r',i(H<R)),('e<h',i(E<H)),('h<e',i(H<E)),('r<e',i(R<E)),('e<r',i(E<R)),('cl10',i(s['cl']==10)),('ch10',i(s['ch']==10)),('ca10',i(s['ca']==10))]
    F+=[('h-r',p(h-q)),('h-e',p(h-e)),('r-e',p(q-e)),('e-r',p(e-q)),('h-240',p(h-240)),('h-120',p(h-120)),('r-120',p(q-120)),('e-120',p(e-120)),('r-240',p(q-240)),('e-240',p(e-240)),('W-60',p(s['W']-60)),('W-120',p(s['W']-120))]
    F+=[x for z in 'hrea' for x in ((z+'0',i(s['c'+z]==0)),(z+'-',i(s['y'+z]-s['v'+z]<0)),(z+'1',i(s['c'+z]<=1)),(z+'<40',p(40-s['y'+z])),(z+'<80',p(80-s['y'+z])))]
    a=s['ya']; Q=q+e; B=h+40*s['m']+s['W']; F+=[('a-%d'%k,p(a-k)) for k in (120,240,340)]+[('re-%d'%k,p(Q-k)) for k in (80,160,280,400)]+[('are-%d'%k,p(Q+a-k)) for k in (150,300,450,600)]+[('B-%d'%k,p(B-k)) for k in (200,350,500,600)]+[('aB%d'%k,p(B-a-k)) for k in (200,400)]+[('reB%d'%k,p(B-Q-k)) for k in (200,400)]
    return F
s,t=r.st(''),r.st('_'); FS,FT=feats(s),feats(t); NM=[n for n,_ in FS]; NF=len(NM); EV=r.events(s,t); NAMES=[e for e in EV if not e.startswith('tick') or e[4] in '05']
def af(s): return Or(s['ca']==10,s['ya']>=343+s['x6'])
BASE=None
def base():
    global BASE
    if BASE is None:
        BASE=SolverFor('QF_LIA'); BASE.set('timeout',3000); BASE.add(r.rng(s),r.rng(t),t['n']<=LIM,*[g for n,g in S.inv(s) if n[0]!='D' and n not in('Ll','sum','count')],s['n']<=r.T(s),*[old(u,s) for u in USE])
    return BASE
def old(u,s):
    d=json.load(open(u)); f=dict(feats(s)); g=d['D']*s['n']<=Sum([c*f[k] for k,c in d['c'].items() if c]); return Implies(af(s),g) if d['AF'] else g
def lin(C,F): return Sum([int(c)*f for c,(_,f) in zip(C,F) if c]) if any(C) else IntVal(0)
def ask(a):
    ev,C,D,eps=a; Q=base(); Q.push(); Q.add(EV[ev],D*s['n']<=lin(C,FS)) if not AF else Q.add(EV[ev],Implies(af(s),D*s['n']<=lin(C,FS)),af(t))
    out=[]
    for kind in ('step','loss'):
        if kind=='loss' and (not ev.startswith('tick') if GOAL=='loss' else ev!=GOAL): continue
        Q.push(); Q.add(D*t["n"]-int(D*eps)>lin(C,FT),t['n']<=r.T(t)) if kind=='step' else (Q.add(t['n']>r.T(t),r.T(t)<LIM,D*r.T(t)+int(D*eps)<lin(C,FS),af(s) if AF else True) if GOAL=='loss' else Q.add(S.lag(s)>TH,D*(TH-5+Sum([s["v"+x] for x in r.X]))+int(D*eps)<lin(C,FS))); q=Q.check()
        if q==sat:
            M=Q.model(); g=lambda e: M.eval(e,model_completion=True).as_long(); out.append((ev,kind,[g(f) for _,f in FS],[g(f) for _,f in FT],g(s['n']),g(t['n']),g(r.T(s)),g(r.T(t)) if kind=='step' or GOAL=='loss' else g(TH-5+Sum([s['v'+x] for x in r.X])),is_true(M.eval(af(s),model_completion=True)),r.say(M,s)))
        elif q==unknown: out.append((ev,'unknown'))
        Q.pop()
    Q.pop(); return out
def solve(rows):
    n=len(rows); A=[];lo=[];BIG=6000; st=[x for x in rows if x[1]=='step']; ls=[x for x in rows if x[1]=='loss']; k=len(st); N=2*NF+1+k   # c+, c-, slack, binaries
    P=np.zeros((2*k+len(ls)+1,N)); L=np.zeros(len(P)); j=0
    for i,x in enumerate(st):
        fs,ft=np.array(x[2],float),np.array(x[3],float); d=x[5]-x[4]; top=min(x[7],LIM)
        P[j,:NF],P[j,NF:2*NF]=ft-fs,-(ft-fs); P[j,2*NF]=1; P[j,2*NF+1+i]=BIG if (x[8] or not AF) else 0; L[j]=d if (x[8] or not AF) else -BIG; j+=1   # b=0: step
        P[j,:NF],P[j,NF:2*NF]=ft,-ft; P[j,2*NF]=1; P[j,2*NF+1+i]=-BIG if (x[8] or not AF) else 0; L[j]=top-(BIG if (x[8] or not AF) else 0); j+=1
    for x in ls: fs=np.array(x[2],float); P[j,:NF],P[j,NF:2*NF]=-fs,fs; P[j,2*NF]=1; L[j]=-x[7]; j+=1
    P[j,0],P[j,NF]=1,-1; L[j]=0; ub=np.full(N,8.); ub[[0,NF]]=3000; ub[2*NF]=np.inf; ub[2*NF+1:]=1; 
    for q,nm in enumerate(NM):
        if '<' in nm or nm[-2:]=='10' or nm in('m','b') or nm[0]=='v' or nm in [z+k for z in 'hrea' for k in '0-1']: ub[[q,NF+q]]=150
    c=np.r_[np.full(2*NF,2e-3),1,np.zeros(k)]; c[0]=c[NF]=1e-5; g=milp(c,constraints=LinearConstraint(P[:j+1],L[:j+1],np.inf),bounds=Bounds(0,ub),integrality=np.r_[np.zeros(2*NF+1),np.ones(k)],options={'time_limit':30,'mip_rel_gap':.6})
    return (g.x[:NF]-g.x[NF:2*NF],g.x[2*NF]) if g.x is not None else (None,g.message)
def rowsof(x,b):   # one inequality P.c >= l for a chosen side
    fs,ft=np.array(x[2],float),np.array(x[3],float)
    if x[1]=='loss': return -fs,-x[7]
    if AF and not x[8]: b=1
    return (ft,min(x[7],LIM)) if b else (ft-fs,x[5]-x[4])
UB=np.full(NF,8.); UB[0]=3000
for q,nm in enumerate(NM):
    if '<' in nm or nm[-2:]=='10' or nm in('m','b') or nm[0]=='v' or nm in [z+k for z in 'hrea' for k in '0-1']: UB[q]=150
def near(rows,B,C):
    """the line next to C that keeps all rows; the chosen side of a row that hurts is turned over"""
    from scipy.optimize import linprog
    best=None
    for it in range(12):
        R=[rowsof(x,b) for x,b in zip(rows,B)]; P=np.array([p for p,_ in R]); l=np.array([v for _,v in R]); n=len(R); w=np.where(UB>100,.05,1.); w[0]=.005
        A=np.hstack([-P,P,-np.ones((n,1))]); b=P@C-l; g=linprog(np.r_[w*.01,w*.01,1],A,b,bounds=[(0,max(0,u-c)) for u,c in zip(UB,C)]+[(0,max(0,u+c)) for u,c in zip(UB,C)]+[(0,None)],method='highs',options={'time_limit':20})
        if g.x is None: break
        c=C+g.x[:NF]-g.x[NF:2*NF]; v=g.x[-1]
        if best is None or v<best[1]-1e-9: best=(c,v,list(B))
        if v<.05: break
        y=-g.ineqlin.marginals; k=0; near.y=[(float(y[j]),j,B[j]) for j in np.argsort(-y)[:40] if y[j]>1e-5]
        for j in np.argsort(-y)[:6]:
            if y[j]>1e-6 and rows[j][1]=='step' and rng.random()<.6: B[j]=1-B[j]; k+=1
        if not k: break
    return best
import ctypes
SP='/tmp/claude-0/s/762423458474/scratchpad/'; lib=ctypes.CDLL(SP+'climb.so'); dp=np.ctypeslib.ndpointer(np.float64,flags='C'); ip=np.ctypeslib.ndpointer(np.int32,flags='C'); NV=26; GI={'loss':0,'stop_h':1,'stop_a':2,'stop_r':3,'stop_e':4}[GOAL]
lib.climb.argtypes=[dp,ctypes.c_uint64,ctypes.c_int,ctypes.c_int,ctypes.c_double,ip,ctypes.c_int,ip,dp,ip,ctypes.c_int]; lib.check.argtypes=[ip,dp]; lib.setup2(LIM,int(AF),GI)
def chk(st): o=np.zeros(4+NF); assert lib.check(st,o)==NF; return o
EN={**{i:'tick' for i in (0,)},**{1+i:'work_'+x for i,x in enumerate('lhare')},**{6+i:'stop_'+x for i,x in enumerate('lhare')},11:'belt',12:'wait6',13:'six_no',14:'six_ha',15:'six_ra',16:'six_hr',17:'six_rh',18:'wait8',19:'eight_no',20:'eight',100:'GOAL'}
def show(rows,Y):
    for w,j,b in Y[:26]:
        x=rows[j]; st=x[9] if not isinstance(x[9],str) else st_of(x[9]); f=dict(zip(NM,x[3])); u=st
        print('  %.4f %s %-8s n %d->%d T %d->%d  l%d h%d a%d r%d e%d v%s m%d R%d W%d x6 %d x8 %d u6 %d u8 %d b%d'%(w,'ST' if not b else 'IN',x[0] if isinstance(x[0],str) else EN[x[0]],x[4],x[5],x[6],x[7],*u[5:10],''.join(map(str,u[10:18])),*u[18:26]),' -> h%d a%d r%d e%d'%(f['yh'],f['ya'],f['yr'],f['ye']))
def quick(a):
    c,seed,tries,steps,pool=a; cap=tries; st=np.zeros((cap,2*NV),np.int32); ns=np.zeros((cap,2)); inf=np.zeros(cap,np.int32); n=lib.climb(c,seed,tries,steps,.05,pool,len(pool),st,ns,inf,cap); out=[]
    for i in range(n):
        x,y=np.ascontiguousarray(st[i,:NV]),np.ascontiguousarray(st[i,NV:]); a,b=chk(x),chk(y); g=inf[i]==100
        out.append((int(inf[i]),'loss' if g else 'step',a[4:],b[4:],ns[i,0],ns[i,1],a[2],(b[2] if GOAL=='loss' else LIM-109+x[10:15].sum()) if g else min(b[1],b[2]),bool(a[3]),x))
    return out
def st_of(txt): return np.array([int(w.split('=')[1]) for w in txt.split()][:NV],np.int32)
if __name__=='__main__':
    rng=np.random.default_rng(int(os.environ.get('SEED','1'))); D=5040; core={}; nc=0; CK=int(os.environ.get('CK','60')); rows=[]; B=[]; C=np.zeros(NF); C[0]=3000; t0=time.time(); rd=0; eps=.25; pool=np.zeros((0,NV),np.int32); seed=1; P=int(os.environ.get('P','4')); hard=0; zs=0; bad=0; tl=0
    if os.environ.get('FROM'): d=json.load(open(os.environ['FROM'])); C=np.array([d[n] for n in NM])
    with Pool(P) as p:
        while time.time()-t0<SECS:
            rd+=1; c=np.ascontiguousarray(np.round(D*C)/D); new=[x for y in p.map(quick,[(c,seed+j,60*(1+3*min(hard,3)),300*(1+hard),pool) for j in range(P)]) for x in y]; seed+=P; z=False
            if len(new)<3:
                if hard<2: hard+=1
                else:
                    z=True; zs+=1; q=[x for y in p.imap_unordered(ask,[(e,[int(round(D*v)) for v in C],D,eps) for e in NAMES]) for x in y]; unk=[x for x in q if x[1]=='unknown']; q=[x for x in q if x[1]!='unknown']
                    if zs==1 or rd%20==0: 
                        for x in q[:5]: o=chk(st_of(x[9])); assert o[0]==1 and np.allclose(o[4:],x[2]),(x[9],o[0],[(n,a,b) for n,a,b in zip(NM,o[4:],x[2]) if a!=b])
                    print('%4.0fs round %d: Z3 finds %d (unknown %d); %d rows'%(time.time()-t0,rd,len(q),len(unk),len(rows)),flush=True)
                    if not q and not new:
                        print('NOTHING BREAKS at LIM %d'%LIM,{n:round(float(v),3) for n,v in zip(NM,C) if abs(v)>1e-3}); json.dump({'D':D,'AF':AF,'LIM':LIM,'goal':GOAL,'c':{n:int(round(D*v)) for n,v in zip(NM,C)}},open(SP+'ice-%s-%d.json'%(GOAL,LIM),'w')); break
                    if len(q): pool=np.vstack([pool]+[st_of(x[9])[None] for x in q]).astype(np.int32); hard=1
                    new+=q
            if not new: continue
            pool=np.vstack([pool]+[x[9][None] for x in new if not isinstance(x[9],str)]).astype(np.int32)[-6000:]
            for x in new: v=[(lambda q,l: l-q@C)(*rowsof(x,b)) for b in (0,1)]; rows.append(x); B.append(int(v[1]<v[0]))
            q=near(rows,B,C)
            if q is None: print('LP failed'); break
            C,sl,B=q[0],q[1],list(q[2]); bad=bad+1 if sl>float(os.environ.get('BAD','1')) else 0
            if sl>.05:
                for _,j,_ in near.y: core.setdefault(id(rows[j]),rows[j])
            if len(core)>=CK*(1+nc) and len(core)>20:
                nc+=1; cr=list(core.values())[-400:]; g=solve(cr); print('%4.0fs global: %d steps, left %s'%(time.time()-t0,len(cr),g[1]),flush=True)
                if g[0] is not None and g[1]<.05: C=g[0]; B=[int((lambda q,l:l-q@C)(*rowsof(x,1))<(lambda q,l:l-q@C)(*rowsof(x,0))) for x in rows]
            if len(rows)>5000: s_=np.array([(lambda q,l:q@C-l)(*rowsof(x,b)) for x,b in zip(rows,B)]); k=np.argsort(s_)[:3500]; rows=[rows[i] for i in k]; B=[B[i] for i in k]
            if time.time()-tl>8: tl=time.time(); print('%4.0fs round %d: %d new, %d rows, hard %d, left %.2f'%(time.time()-t0,rd,len(new),len(rows),hard,sl),flush=True)
            if bad>25: print('left %.2f, %d rows: no line of this kind near'%(sl,len(rows))); show(rows,near.y); break
        if bad: show(rows,near.y)
        json.dump({n:float(v) for n,v in zip(NM,C)},open(SP+'last-%s-%d.json'%(GOAL,LIM),'w'))
