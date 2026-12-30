p='/root/w/gen/lia.py'; s=open(p).read()
a=s.index('def lemma('); b=s.index('def data(')
s=s[:a]+'''def flat(t,v):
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
                if cl is None: raise Fail(f'{name}: case {info}\\n goal {g}\\n facts '+'\\n   '.join(f'{v}: {k} {a}' for k,a,v in facts))
                pr=f'Empty.absurd({g}, {cl})'
            return pr
        if not ors: mains.append((ch,fin([f for f in fact],g,ch))); continue
        sub=name+'_go'+(''.join('_'+re.sub(r'\\W','',c.split('.')[-1]).lower() for c in ch))
        rest=[(n,t) for n,t in vs if n not in split]
        pn=[f'p{i}' for i in range(len(plain))]; on=[f'o{i}' for i in range(len(ors))]
        o=f'def {sub}('+', '.join([f'+{n}: {t}' for n,t in rest]+[f'+{n}: {t}' for n,(t,_) in zip(pn,plain)]+[f'{n}: {t}' for n,(t,_) in zip(on,ors)])+f') ->\\n    {g}:\\n  match {" ".join(on)}:\\n'
        base=[(kind(t)[0],kind(t)[1],n) for n,(t,_) in zip(pn,plain)]
        for c in itertools.product(*[leaves(t) for t,_ in ors]):
            pr=fin(base+[x for _,f in c for x in f],g,(ch,[p for p,_ in c]))
            o+=f'    case {" ".join(p for p,_ in c)}:\\n      {pr}\\n'
        OUT.append(o+'\\n')
        mains.append((ch,f'{sub}({", ".join([n for n,_ in rest]+[v for _,v in plain]+[v for _,v in ors])})'))
    sig=', '.join([f'{"" if n in split else "+"}{n}: {t}' for n,t in vs]+[f'+{n}: {t}' for n,t in hyps])
    o=(f'# {doc}\\n' if doc else '')+f'def {name}({sig}) ->\\n    {goal}:\\n'
    if split:
        o+=f'  match {" ".join(split)}:\\n'+''.join(f'    case {" ".join(ch)}:\\n      {pr}\\n' for ch,pr in mains)
    else: o+=f'  {mains[0][1]}\\n'
    OUT.append(o+'\\n')
'''+s[b:]
open(p,'w').write(s)
