"""A small prover for Bend: facts and goals built from T.Le, {a == b : Nat}, M.Both, St.OneOf and
opaque facts. It splits the cases, finds integer multipliers and prints T.lin certificates."""
import re, itertools, numpy as np
from scipy.optimize import milp, LinearConstraint, Bounds
MAC={}   # name -> (params, body) or (params, onparam, {constructor: body})
CTORS={'F.Beat':['F.Cold{}','F.Rest{}','F.Go{}'],'Bool':['True{}','False{}'],'M.Timing':['M.Float{}','M.Nominal{}']}
OUT=[]
def close(s,i):
    d=0
    for j in range(i,len(s)):
        if s[j] in '({[': d+=1
        elif s[j] in ')}]':
            d-=1
            if d==0: return j
    raise ValueError(s)
def split(s):
    out=[];d=0;c=''
    for ch in s:
        if ch in '({[': d+=1
        if ch in ')}]': d-=1
        if ch==',' and d==0: out.append(c.strip()); c=''
        else: c+=ch
    if c.strip(): out.append(c.strip())
    return out
def call(s,name):
    s=s.strip()
    if s.startswith(name+'(') and close(s,len(name))==len(s)-1: return split(s[len(name)+1:-1])
def head(s):
    m=re.match(r'^([\w.]+)\(',s)
    if m and close(s,m.end()-1)==len(s)-1: return m.group(1),split(s[m.end():-1])
RED={'F.had_of(F.Cold{})':'False{}','F.had_of(F.Rest{})':'True{}','F.had_of(F.Go{})':'True{}'}
def subst(body,env):
    x=re.sub(r'(?<![\w.])([A-Za-z_]\w*)(?![\w({.])',lambda m: env.get(m.group(1),m.group(1)),body)
    for k,v in RED.items(): x=x.replace(k,v)
    return x
class Lin:
    def __init__(s,c=0,d=None): s.c=c; s.d=d or {}
    def add(a,b):
        d=dict(a.d)
        for k,v in b.d.items(): d[k]=d.get(k,0)+v
        return Lin(a.c+b.c,d)
    def mul(a,k): return Lin(a.c*k,{x:v*k for x,v in a.d.items()})
def term(s,atoms):
    """(Lin, printed Expr)"""
    s=s.strip()
    while s.startswith('(') and close(s,0)==len(s)-1: s=s[1:-1].strip()
    m=re.match(r'^(\d+)n$',s)
    if m: return Lin(int(m.group(1))),f'T.K{{{s}}}'
    m=re.match(r'^(\d+)n\+(.*)$',s,re.S)
    if m:
        l,e=term(m.group(2),atoms); return l.add(Lin(int(m.group(1)))),f'T.Plus{{T.K{{{m.group(1)}n}}, {e}}}'
    a=call(s,'Nat.add')
    if a:
        x,e=term(a[0],atoms); y,f=term(a[1],atoms); return x.add(y),f'T.Plus{{{e}, {f}}}'
    a=call(s,'Nat.mul')
    if a and re.match(r'^\d+n$',a[0]):
        x,e=term(a[1],atoms); return x.mul(int(a[0][:-1])),f'T.Times{{{a[0]}, {e}}}'
    h=head(s)
    if h and h[0] in NUM:
        ps,body=NUM[h[0]]; return term(subst(body,dict(zip(ps,h[1]))),atoms)
    if s not in atoms: atoms.append(s)
    return Lin(0,{s:1}),f'T.V{{{atoms.index(s)}n}}'
NUM={}   # defined numbers: name -> (params, body), unfolded in terms
def unfold(p):
    p=p.strip(); h=head(p)
    if h and h[0] in MAC:
        m=MAC[h[0]]
        env=dict(zip(m[0],h[1]))
        if len(m)==2: return unfold(subst(m[1],env))
        on=env[m[1]]
        if on in m[2]: return unfold(subst(m[2][on],env))
        if 'o' in m[2] and on.endswith('{}'): return unfold(subst(m[2]['o'],env))
    return p
def kind(p):
    p=unfold(p)
    for n,k in (('St.OneOf','or'),('M.Both','and'),('T.Le','le')):
        a=call(p,n)
        if a: return k,a
    m=re.match(r'^\{(.*) : Nat\}$',p,re.S)
    if m:
        d=0;s=m.group(1)
        for i,ch in enumerate(s):
            if ch in '({[': d+=1
            if ch in ')}]': d-=1
            if d==0 and s[i:i+4]==' == ': return 'eq',[s[:i],s[i+4:]]
    if p=='Unit': return 'unit',[]
    if p=='Empty': return 'empty',[]
    return 'op',[p]
cnt=itertools.count()
def leaves(p,used=True):
    """patterns of a hypothesis with the facts each binds"""
    k,a=kind(p)
    if k=='or': return [(f'Inl{{{q}}}',f) for q,f in leaves(a[0])]+[(f'Inr{{{q}}}',f) for q,f in leaves(a[1])]
    v=f'h{next(cnt)}'
    if k=='unit': return [(v,[])]
    if k=='and':
        fs=[(kind(t)[0],kind(t)[1],q) for t,q in flat(p,v)]
        assert all(f[0]!='or' for f in fs),p
        return [('+'+v,fs)]
    return [('+'+v,[(k,a,v)])]
def solve(goal,facts,atoms0=()):
    """goal (a,b): a <= b"""
    atoms=[]
    ga,_=term(goal[0],atoms); gb,_=term(goal[1],atoms)
    H=[]
    for k,a,v in facts:
        if k=='le': H.append((a[0],a[1],v))
        if k=='eq':
            H.append((a[0],a[1],f'A.le_of_eq({a[0]}, {a[1]}, {v})'))
            H.append((a[1],a[0],f'A.le_of_eq({a[1]}, {a[0]}, Equal.sym(Nat, {a[0]}, {a[1]}, {v}))'))
    L=[]
    for x,y,v in H:
        p,_=term(x,atoms); q,_=term(y,atoms); L.append(q.add(p.mul(-1)))
    G=gb.add(ga.mul(-1)); n=len(H)
    def row(f): return [f(l) for l in L]
    if n==0:
        if G.c<0 or any(v<0 for v in G.d.values()): return None
        lam=[]
    else:
        M=[row(lambda l:l.c)]+[row(lambda l,x=x:l.d.get(x,0)) for x in atoms]
        ub=[G.c]+[G.d.get(x,0) for x in atoms]
        r=milp(np.ones(n),constraints=LinearConstraint(np.array(M,float),-np.inf,np.array(ub,float)),integrality=np.ones(n),bounds=Bounds(0,200),options={'time_limit':10})
        if r.x is None: return None
        lam=[int(round(v)) for v in r.x]
        for m,u in zip(M,ub): assert sum(a*b for a,b in zip(m,lam))<=u
    atoms=[]
    _,g1=term(goal[0],atoms); _,g2=term(goal[1],atoms)
    cl=[];pr=''; end=''
    for (x,y,v),k in zip(H,lam):
        for _ in range(k):
            _,e=term(x,atoms); _,f=term(y,atoms); cl.append(f'T.Claim{{{e}, {f}}}'); pr+=f'({v}, '; end+=')'
    return f'T.lin(T.Claim{{{g1}, {g2}}}, [{", ".join(cl)}], [{", ".join(atoms)}], {pr}Unit{{}}{end}, {{==}})'
def norm(s): return re.sub(r'\s+','',s)
def clash(facts):
    for k,a,v in facts:
        if k=='empty': return v
        if k=='op':
            m=re.match(r'^\{(.*) == (True|False)\{\} : Bool\}$',a[0],re.S)
            if m:
                if m.group(1) in ('True{}','False{}') and m.group(1)!=m.group(2)+'{}':
                    return f'A.false_true({v})' if m.group(1)=='False{}' else f'A.true_false({v})'
                if m.group(2)=='True':
                    for k2,a2,v2 in facts:
                        if k2=='op' and norm(a2[0])==norm(f'{{{m.group(1)} == False{{}} : Bool}}'):
                            return f'A.true_false((%{v} : {{_ == False{{}} : Bool}} {v2}))'
    s=solve(('1n','0n'),facts)
    if s: return f'A.false_true({s})'
def prove(goal,facts):
    k,a=kind(goal)
    if k=='unit': return 'Unit{}'
    if k=='and':
        x=prove(a[0],facts); y=x and prove(a[1],facts); return y and f'({x}, {y})'
    if k=='or':
        x=prove(a[0],facts)
        if x: return f'Inl{{{x}}}'
        y=prove(a[1],facts); return y and f'Inr{{{y}}}'
    if k=='le':
        x=solve(a,facts)
        if x: return x
        x=solve(('1n','0n'),facts+[('le',['1n+'+a[1],a[0]],'hh')])
        return x and f'{NOT}({a[0]}, {a[1]}, Nat.is_le({a[0]}, {a[1]}), {{==}}, +hh => A.false_true({x}))'
    if k=='eq':
        x=solve(a,facts); y=x and solve((a[1],a[0]),facts); return y and f'A.le_antisym({a[0]}, {a[1]}, {x}, {y})'
    m=re.match(r'^\{(.*) == (.*) : [^{}]*\}$',a[0],re.S)
    for k2,a2,v in facts:
        if k2=='op' and norm(a2[0])==norm(a[0]): return v
    if m and norm(m.group(1))==norm(m.group(2)): return '{==}'
    return None
NOT='not_over'
NOTDEF='''def not_over(+x: Nat, +n: Nat, b: Bool, +e: {Nat.is_le(x, n) == b : Bool}, k: @+h:T.Le(1n+n, x) -> Empty) -> T.Le(x, n):
  match b:
    case True{}:
      e
    case False{}:
      Empty.absurd(T.Le(x, n), k(A.succ_le_of_lt(n, x, A.lt_of_le_false(x, n, e))))'''
class Fail(Exception): pass
def flat(t,v):
    """the pieces of a conjunction, as (type, proof)"""
    k,a=kind(t)
    if k=='and': return flat(a[0],f'M.fst({a[0]}, {a[1]}, {v})')+flat(a[1],f'M.snd({a[0]}, {a[1]}, {v})')
    if k=='unit': return []
    return [(t,v)]
def lemma(name,vars,hyps,goal,split=(),doc=''):
    vs=[]
    for part in vars.split(';'):
        if part.strip():
            ns,t=part.split(':',1); vs+=[(n,t.strip()) for n in ns.split()]
    ty=dict(vs); mains=[]
    for ch in itertools.product(*[CTORS[ty[v]] for v in split]):
        env=dict(zip(split,ch)); g=subst(goal,env)
        ps=[x for n,t in hyps for x in flat(subst(t,env),n)]
        fact=[(kind(t)[0],kind(t)[1],v) for t,v in ps]
        ors=[(t,v) for (t,v),f in zip(ps,fact) if f[0]=='or']; plain=[(t,v) for (t,v),f in zip(ps,fact) if f[0]!='or']
        def fin(facts,g,info):
            pr=prove(g,facts)
            if pr is None:
                cl=clash(facts)
                if cl is None: raise Fail(f'{name}: case {info}\n goal {g}\n facts '+'\n   '.join(f'{v}: {k} {a}' for k,a,v in facts))
                pr=f'Empty.absurd({g}, {cl})'
            return pr
        if not ors: mains.append((ch,fin([f for f in fact],g,ch))); continue
        sub=name+'_go'+(''.join('_'+re.sub(r'\W','',c.split('.')[-1]).lower() for c in ch))
        rest=[(n,t) for n,t in vs if n not in split]
        pn=[f'p{i}' for i in range(len(plain))]; on=[f'o{i}' for i in range(len(ors))]
        o=f'def {sub}('+', '.join([f'+{n}: {t}' for n,t in rest]+[f'+{n}: {t}' for n,(t,_) in zip(pn,plain)]+[f'{n}: {t}' for n,(t,_) in zip(on,ors)])+f') ->\n    {g}:\n  match {" ".join(on)}:\n'
        base=[(kind(t)[0],kind(t)[1],n) for n,(t,_) in zip(pn,plain)]
        for c in itertools.product(*[leaves(t) for t,_ in ors]):
            pr=fin(base+[x for _,f in c for x in f],g,(ch,[p for p,_ in c]))
            o+=f'    case {" ".join(p for p,_ in c)}:\n      {pr}\n'
        OUT.append(o+'\n')
        mains.append((ch,f'{sub}({", ".join([n for n,_ in rest]+[v for _,v in plain]+[v for _,v in ors])})'))
    sig=', '.join([f'{"" if n in split else "+"}{n}: {t}' for n,t in vs]+[f'+{n}: {t}' for n,t in hyps])
    o=(f'# {doc}\n' if doc else '')+f'def {name}({sig}) ->\n    {goal}:\n'
    if split:
        o+=f'  match {" ".join(split)}:\n'+''.join(f'    case {" ".join(ch)}:\n      {pr}\n' for ch,pr in mains)
    else: o+=f'  {mains[0][1]}\n'
    OUT.append(o+'\n')
def data(name,params,body,doc=''):
    ps=[x.split(':') for x in params.split(';') if x.strip()]
    names=[n for a,_ in ps for n in a.split()]
    sig=', '.join(f'+{n}: {t.strip()}' for a,t in ps for n in a.split())
    MAC[name]=(names,body)
    OUT.append((f'# {doc}\n' if doc else '')+f'def {name}({sig}) -> Data:\n  {body}\n\n')
def data_on(name,params,on,cases,doc=''):
    ps=[x.split(':') for x in params.split(';') if x.strip()]
    names=[n for a,_ in ps for n in a.split()]
    sig=', '.join(f'{"" if n==on else "+"}{n}: {t.strip()}' for a,t in ps for n in a.split())
    MAC[name]=(names,on,cases)
    OUT.append((f'# {doc}\n' if doc else '')+f'def {name}({sig}) -> Data:\n  match {on}:\n'+''.join(f'    case {c}:\n      {b}\n' for c,b in cases.items())+'\n')
def num(name,params,body,doc=''):
    ps=[x.split(':') for x in params.split(';') if x.strip()]
    names=[n for a,_ in ps for n in a.split()]
    sig=', '.join(f'+{n}: {t.strip()}' for a,t in ps for n in a.split())
    NUM[name]=(names,body)
    OUT.append((f'# {doc}\n' if doc else '')+f'def {name}({sig}) -> Nat:\n  {body}\n\n')
def raw(s): OUT.append(s.strip('\n')+'\n\n')
