"""ice.py LIM SECONDS: one more line n <= L(state), L = sum c_i f_i, so that no coal is lost at a lag under LIM. Z3 is the attacker (every event, exact), a mixed integer program finds c:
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
    c=np.r_[np.full(2*NF,2e-3),1,np.zeros(k)]; c[0]=c[NF]=1e-5; g=milp(c,constraints=LinearConstraint(P[:j+1],L[:j+1],np.inf),bounds=Bounds(0,ub),integrality=np.r_[np.zeros(2*NF+1),np.ones(k)],options={'time_limit':20,'mip_rel_gap':.6})
    return (g.x[:NF]-g.x[NF:2*NF],g.x[2*NF]) if g.x is not None else (None,g.message)
if __name__=='__main__':
    D=5040; rows=[]; C=np.zeros(NF); C[0]=3000; t0=time.time(); rd=0; eps=.25
    with Pool(int(os.environ.get('P','4'))) as p:
        while time.time()-t0<SECS:
            new=[x for y in p.imap_unordered(ask,[(e,[int(round(D*v)) for v in C],D,eps) for e in NAMES]) for x in y]; unk=[x for x in new if x[1]=='unknown']; new=[x for x in new if x[1]!='unknown']; rd+=1; tz=time.time()-t0
            if not new: print('%3.0fs round %d: NOTHING BREAKS at LIM %d (unknown %d)'%(tz,rd,LIM,len(unk)),{n:round(float(v),2) for n,v in zip(NM,C) if abs(v)>1e-2}); json.dump({'D':D,'AF':AF,'LIM':LIM,'goal':GOAL,'c':{n:int(round(D*v)) for n,v in zip(NM,C)}},open('/tmp/claude-0/s/762423458474/scratchpad/ice-%s-%d.json'%(GOAL,LIM),'w')); break
            rows+=new; C2,sl=solve(rows)
            if rd%10==1 or C2 is None or sl>.6: print('%3.0fs round %d: %d new, %d rows, left %s  (%.0fs)'%(tz,rd,len(new),len(rows),sl,time.time()-t0-tz),flush=True)
            if C2 is None or sl>3: [print('   ',x[0],x[1],x[4],x[5],x[6],x[9][:210]) for x in rows if x[1]=='loss'][:5]; break
            C=C2
