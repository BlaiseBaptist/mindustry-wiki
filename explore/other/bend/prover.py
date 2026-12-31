# Case tree plus exact linear certificates, written as Bend. Lines are texts "a <= b"; primes are written x' and become x_.
import re,math,sys
from fractions import Fraction
from linarith import parse,coefs,names,nat,claim,solve,tree
from z3 import Int,Solver,unsat,sat,RealVal,Real
fix=lambda t:t.replace("'",'_')
def diff(line):   # b - a >= 0
    a,b=[parse(x.strip()) for x in line.split('<=')];d=coefs(b);coefs(a,d,-1);return {k:v for k,v in d.items() if v}
_d={}
def D(line):
    if line not in _d:_d[line]=diff(line)
    return _d[line]
def neg(line):    # not a<=b : 1 + b <= a
    a,b=[x.strip() for x in line.split('<=')];return '1 + %s <= %s'%(b,a)
def le(line):
    a,b=line.split('<=');return 'T.Le(%s, %s)'%(nat(a.strip()),nat(b.strip()))
def cert(hyps,goal):
    """hyps lines -> goal line (or None: contradiction). Weights (list of (line,int)) or None"""
    g=D(goal) if goal else {1:-1}
    # goal: g = sum w d + nonneg slack in all atoms (atoms >= 0)
    import z3
    zs=[z3.Real('w%d'%i) for i in range(len(hyps))]
    keys=sorted({k for h in hyps for k in D(h)}|set(g),key=str)
    s=z3.Optimize() if False else Solver()
    s.add([w>=0 for w in zs])
    for k in keys: s.add(z3.Sum([D(h).get(k,0)*w for h,w in zip(hyps,zs)]+[z3.RealVal(0)])<=(g.get(k,0) if goal else (-1 if k==1 else 0)))
    if s.check()!=sat: return None
    m=s.model();x=[(h,Fraction(m.eval(w,model_completion=True).as_fraction())) for h,w in zip(hyps,zs)];x=[(h,w) for h,w in x if w>0]
    # fewer hypotheses
    if len(x)>1:
        for h,_ in list(x):
            y=[i for i,_ in x if i!=h];c=cert2(y,g if goal else None)
            if c is not None:x=c
    l=math.lcm(*[w.denominator for _,w in x]) if x else 1
    if goal and l>1: return None
    return [(h,int(w*l)) for h,w in x]
def cert2(hyps,g):
    import z3
    zs=[z3.Real('w%d'%i) for i in range(len(hyps))];gg=g if g is not None else {1:-1};s=Solver();s.add([w>=0 for w in zs])
    for k in {k for h in hyps for k in D(h)}|set(gg): s.add(z3.Sum([D(h).get(k,0)*w for h,w in zip(hyps,zs)]+[z3.RealVal(0)])<=gg.get(k,0))
    if s.check()!=sat:return None
    m=s.model();return [(h,w) for h,w in ((h,Fraction(m.eval(w,model_completion=True).as_fraction())) for h,w in zip(hyps,zs)) if w>0]
def ctx_unsat(hyps,extra=(),ds=()):
    import z3
    def e(line): return z3.Sum([v*(z3.Int(k) if k!=1 else 1) for k,v in D(line).items()]+[z3.IntVal(0)])>=0
    s=Solver();s.set('timeout',10000)
    ks={k for h in list(hyps)+list(extra)+[l for d in ds for b in d for l in b] for k in D(h) if k!=1}
    s.add([z3.Int(k)>=0 for k in ks]);s.add([e(h) for h in hyps]+[e(h) for h in extra]);s.add([z3.Or([z3.And([e(l) for l in b]) for b in d]) for d in ds])
    return s.check()==unsat
def lin(goal,used,pf):
    """goal line from weighted hyps; pf: line -> proof term. In steps of two hypotheses."""
    contra=goal is None
    if contra: goal='1 <= 0'
    def scaled(h,w):
        a,b=[parse(x.strip()) for x in h.split('<=')];p=pf[h]
        if w==1:return a,b,p
        return ('*',w,a),('*',w,b),'A.mul_le_mul_l(%dn, %s, %s, %s)'%(w,nat(a),nat(b),p)
    def one(g,hs):
        ga,gb=g;order=[];names(ga,order);names(gb,order)
        for a,b,p in hs:names(a,order);names(b,order)
        idx={v:i for i,v in enumerate(order)};fs='Unit{}'
        for a,b,p in reversed(hs):fs='(%s, %s)'%(p,fs)
        return 'T.lin(T.Claim{%s, %s}, [%s], [%s], %s, {==})'%(claim(ga,idx),claim(gb,idx),', '.join('T.Claim{%s, %s}'%(claim(a,idx),claim(b,idx)) for a,b,p in hs),', '.join(order),fs)
    g=tuple(parse(x.strip()) for x in goal.split('<='));hs=[scaled(h,w) for h,w in used]
    order=[];names(g[0],order);names(g[1],order)
    for a,b,p in hs:names(a,order);names(b,order)
    W=2
    while len(hs)>W:
        a,b={},{}
        for x,y,p in hs[:W]:coefs(x,a);coefs(y,b)
        for k in set(a)|set(b):
            m=min(a.get(k,0),b.get(k,0));a[k]=a.get(k,0)-m;b[k]=b.get(k,0)-m
        t=(tree(a,order),tree(b,order));hs=[(t[0],t[1],'{%s : T.Le(%s, %s)}'%(one(t,hs[:W]),nat(t[0]),nat(t[1])))]+hs[W:]
    return one(g,hs)
class Writer:
    def __init__(s):s.out=[];s.n=0
def conj(ts,both='M.Both'):
    return ts[0] if len(ts)==1 else '%s(%s, %s)'%(both,ts[0],conj(ts[1:],both))
def alt(ts): return ts[0] if len(ts)==1 else 'St.OneOf(%s, %s)'%(ts[0],alt(ts[1:]))
def pair(ts): return ts[0] if len(ts)==1 else '(%s, %s)'%(ts[0],pair(ts[1:]))
def inj(i,n,t):
    if n==1:return t
    return 'Inl{%s}'%t if i==0 else 'Inr{%s}'%inj(i-1,n-1,t)
def typ(goal): return alt([conj([le(l) for l in b]) for b in goal])
def prove(name,hyps,disj,goal,depth=0):
    """hyps lines, disj list of disjunctions, goal disjunction. Returns a proof tree:
       ('done',i,{line:cert}), ('absurd',cert), ('cut',disjunction index,[(lines,tree)]), ('cmp',line,tree,tree)"""
    if depth>14: raise SystemExit('too deep '+name+' '+str(goal)+' '+' | '.join(hyps[-24:]))
    c=cert(hyps,None)
    if c is not None:return ('absurd',c)
    for i,b in enumerate(goal):
        cs={}
        for l in b:
            c=cert(hyps,l)
            if c is None:break
            cs[l]=c
        else:return ('done',i,cs)
    # a line of a goal that isn't certain
    if len(goal)==1:
        b=goal[0]
        open_=[l for l in b if cert(hyps,l) is None]
        if len(b)>1:
            return ('all',[prove(name,hyps,disj,[[l]],depth+1) for l in b])
        l=b[0]
        if neg(l) not in hyps: return ('cmp',l,('done',0,{l:[(l,1)]}),prove(name,hyps+[neg(l)],disj,goal,depth+1))
    elif not ctx_unsat(hyps,ds=disj):
        known=lambda b:all(ctx_unsat(hyps+[neg(l)],ds=disj) for l in b)
        for i,b in enumerate(goal):
            if known(b):return ('pick',i,prove(name,hyps,disj,[b],depth+1))
        # split what is given, then compare a line of the goal
        for d in disj:
            if len(d)>1 and (d is disj[0] or len(disj)<=2 or not name.endswith('arm') or 'n' in str(d)):
                rest=[x for x in disj if x is not d]
                return ('cut',disj.index(d),[prove(name,hyps+x,rest,goal,depth+1) for x in d],d)
        for b in goal:
            if any(neg(l) in hyps for l in b):continue
            for l in b:
                if l not in hyps and cert(hyps,l) is None:
                    return ('cmp',l,prove(name,hyps+[l],disj,goal,depth+1),prove(name,hyps+[neg(l)],disj,goal,depth+1))
    # now it must be a contradiction. Drop disjunctions that aren't needed
    if not ctx_unsat(hyps,ds=disj): raise SystemExit('not true: '+name+' '+str(goal)+'\n'+'\n'.join(hyps))
    need=list(disj)
    for d in disj:
        r=[x for x in need if x is not d]
        if ctx_unsat(hyps,ds=r):need=r
    if need:
        d=need[0];return ('cut',disj.index(d),[prove(name,hyps+b,[x for x in need if x is not d],goal,depth+1) if True else 0 for b in d],d)
    # integers: split a variable
    import z3
    s=Solver();ks=sorted({k for h in hyps for k in D(h) if k!=1});s.add([z3.Real(k)>=0 for k in ks])
    for h in hyps:s.add(z3.Sum([v*(z3.Real(k) if k!=1 else 1) for k,v in D(h).items()])>=0)
    assert s.check()==sat;m=s.model()
    lo={};hi={}
    small=[k for k in ks if k in('q','p','t','p_','q_','u6','u8','z') or (k[0]=='s' and len(k)==2)]
    for k in small:
        for sgn,out in ((1,lo),(-1,hi)):
            o=z3.Optimize();o.add([z3.Real(i)>=0 for i in ks])
            for h in hyps:o.add(z3.Sum([v*(z3.Real(i) if i!=1 else 1) for i,v in D(h).items()])>=0)
            (o.minimize if sgn==1 else o.maximize)(z3.Real(k));o.check();x=o.model().eval(z3.Real(k),model_completion=True)
            f=Fraction(x.as_fraction());out[k]=math.ceil(f) if sgn==1 else f.numerator//f.denominator
    def rank(l): return -sum(cert(hyps+[x],None) is not None for x in(l,neg(l)))
    cand=[]
    for k in small:
        fr=Fraction(m.eval(z3.Real(k),model_completion=True).as_fraction())
        if lo[k]>=hi[k] and not (fr.denominator>1):continue
        for g in {fr.numerator//fr.denominator,lo[k],hi[k]-1}:
            if g>=0:
                l='%s <= %d'%(k,g)
                if l in hyps or neg(l) in hyps:continue
                cand.append((rank(l),hi[k]-lo[k],l))
    if not cand:
        for k in ks:
            fr=Fraction(m.eval(z3.Real(k),model_completion=True).as_fraction())
            if fr.denominator>1:l='%s <= %d'%(k,fr.numerator//fr.denominator);cand.append((rank(l),0,l))
    if not cand:raise SystemExit('stuck '+name+'\n'+'\n'.join(hyps))
    l=min(cand)[2];return ('cmp',l,prove(name,hyps+[l],[],goal,depth+1),prove(name,hyps+[neg(l)],[],goal,depth+1))
def uses(t,g0=None):
    k=t[0]
    if k=='absurd':return {h for h,_ in t[1]}
    if k=='done':return {h for c in t[2].values() for h,_ in c}
    if k=='pick':return uses(t[2])
    if k=='all':return set().union(*[uses(x) for x in t[1]])
    if k=='cmp':return (uses(t[2])-{t[1]})|(uses(t[3])-{neg(t[1])})
    if k=='cut':
        r=set()
        for b,x in zip(t[3],t[2]):r|=uses(x)-set(b)
        return r
def cuts(t):
    k=t[0]
    if k in('absurd','done'):return []
    ks=t[1] if k=='all' else [t[2]] if k=='pick' else [t[2],t[3]] if k=='cmp' else t[2]
    r=[t[3]] if k=='cut' else []
    for x in ks:
        for d in cuts(x):
            if d not in r:r.append(d)
    return r
def variables(lines):
    o=[]
    for l in lines:
        for x in l.split('<='):names(parse(x.strip()),o)
    return o
def emit(w,name,t,goal):
    """Writes defs; returns (lines needed, disjunctions needed, call)"""
    L=sorted(uses(t));C=cuts(t);k=t[0]
    def head(nm,L,C,extra=''):
        vs=variables(L+[l for d in C for b in d for l in b]+[l for b in goal for l in b]);w.vs=vs
        return vs
    def call(nm,L,C,vs,pf,cf,first=None): return '%s(%s)'%(nm,', '.join(vs+([first] if first else [])+[pf[l] for l in L]+[cf[str(d)] for d in C]))
    pf={l:'f%d'%i for i,l in enumerate(L)};cf={str(d):'g%d'%i for i,d in enumerate(C)}
    vs=variables(L+[l for d in C for b in d for l in b]+[l for b in goal for l in b])
    ps=['+%s: Nat'%v for v in vs]+['+%s: %s'%(pf[l],le(l)) for l in L]
    nv=len(vs);pre=''.join('+%s: Nat, '%v for v in vs)
    dp=lambda C:['+%s: %s'%(cf[str(d)],typ(d)) for d in C]
    ty=typ(goal)
    if k=='absurd': body='  Empty.absurd(%s, A.false_true(%s))\n'%(ty,lin(None,t[1],pf));sig=ps+dp(C)
    elif k=='done': body='  %s\n'%inj(t[1],len(goal),pair([lin(l,c,pf) for l,c in t[2].items()]));sig=ps+dp(C)
    elif k=='pick':
        nm=name+'p';l2,c2,v2=emit(w,nm,t[2],[goal[t[1]]]);body='  %s\n'%inj(t[1],len(goal),call(nm,l2,c2,v2,pf,cf));sig=ps+dp(C)
    elif k=='all':
        rs=[]
        for i,x in enumerate(t[1]):
            nm='%s_%d'%(name,i);rs.append((nm,)+emit(w,nm,x,[[goal[0][i]]]))
        body='  %s\n'%pair([call(nm,l2,c2,v2,pf,cf) for nm,l2,c2,v2 in rs]);sig=ps+dp(C)
    elif k=='cmp':
        l=t[1];n=neg(l);r=[]
        for x,q,s in((t[2],l,'y'),(t[3],n,'n')):
            if x[0]=='done' and len(goal)==1 and x[2]=={l:[(l,1)]}:r.append('y0');continue
            nm=name+s;l2,c2,v2=emit(w,nm,x,goal);p2=dict(pf);p2[q]='y0';r.append(call(nm,l2,c2,v2,p2,cf))
        a,b=[x.strip() for x in l.split('<=')]
        w.out.append('def %s_cmp(%sx: St.OneOf(%s, %s), %s) -> %s:\n  match x:\n    case Inl{+y0}:\n      %s\n    case Inr{+y0}:\n      %s\n'%(name,pre,le(l),le(n),', '.join(ps[nv:]+dp(C)),ty,r[0],r[1]))
        body='  %s\n'%call(name+'_cmp',L,C,vs,pf,cf,'cmp(%s, %s)'%(nat(a),nat(b)));sig=ps+dp(C)
    elif k=='cut':
        d=t[3];rest=C;r=[]
        for i,(b,x) in enumerate(zip(d,t[2])):
            nm='%s_%s'%(name,'abcdef'[i]);l2,c2,v2=emit(w,nm,x,goal);p2=dict(pf)
            for j,l in enumerate(b):p2[l]='c%d'%j
            r.append(('+'+pair(['c0']) if len(b)==1 else None,b,call(nm,l2,c2,v2,p2,cf)))
        others=[c for c in C if c!=d];rs=[]
        for i,(p,b,c) in enumerate(r):
            if len(b)==1:rs.append(c);continue
            nm='%s_%sw'%(name,'abcdef'[i]);s='';cur='w'
            for j in range(len(b)-1):
                nx='c%d'%(j+1) if j==len(b)-2 else 'd%d'%j
                s+='  (+c%d, +%s) = %s\n'%(j,nx,cur);cur=nx
            w.out.append('def %s(%s+w: %s%s) -> %s:\n%s  %s\n'%(nm,pre,typ([b]),''.join(', '+i for i in (ps+dp(others))[nv:]),ty,s,c))
            rs.append(call(nm,L,others,vs,pf,cf,'c0'))
        def case(i,ind,v):
            sp='  '*ind;pl='+' if len(d[i])==1 else ''
            if i==len(d)-1:return sp+rs[i].replace('c0',v)+'\n' if v!='c0' else sp+rs[i]+'\n'
            lt=i==len(d)-2;nr=('+c0' if len(d[i+1])==1 else 'c0') if lt else 'z%d'%i
            return '%smatch %s:\n%s  case Inl{%sc0}:\n%s    %s\n%s  case Inr{%s}:\n%s'%(sp,v,sp,pl,sp,rs[i],sp,nr,case(i+1,ind+2,nr.strip('+')))
        sig=ps+dp(others)
        w.out.append('def %s_if(%sx: %s%s) -> %s:\n%s'%(name,pre,typ(d),''.join(', '+i for i in sig[nv:]),ty,case(0,1,'x')))
        body='  %s\n'%call(name+'_if',L,others,vs,pf,cf,cf[str(d)]);sig=ps+dp(C)
    w.out.append('def %s(%s) -> %s:\n%s'%(name,', '.join(sig),ty,body))
    return L,C,vs
