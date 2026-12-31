import re
def split(s,c):
    d=0;o=[];b=''
    for ch in s:
        d+=(ch=='(')-(ch==')')
        if ch==c and d==0: o.append(b.strip());b=''
        else: b+=ch
    return o+[b.strip()]
def L(goal,hyps,env):
    """goal 'a <= b'; hyps [('a <= b', proof)]; + groups to the right, brackets as written, 3*(..) is T.Times"""
    names=[]
    for s in [goal]+[h for h,_ in hyps]:
        for n in re.findall(r"[A-Za-z_]\w*",s):
            if n not in names: names.append(n)
    def ex(s):
        ts=split(s,'+')
        if len(ts)>1:
            r=ex(ts[-1])
            for t in reversed(ts[:-1]): r=f"T.Plus{{{ex(t)}, {r}}}"
            return r
        t=ts[0]
        fs=split(t,'*')
        if len(fs)>1: return f"T.Times{{{fs[0]}n, {ex(fs[1])}}}"
        if t[0]=='(': return ex(t[1:-1])
        if t.isdigit(): return f"T.K{{{t}n}}"
        return f"T.V{{{names.index(t)}n}}"
    def cl(s): a,b=s.split('<='); return f"T.Claim{{{ex(a.strip())}, {ex(b.strip())}}}"
    fs="Unit{}"
    for _,p in reversed(hyps): fs=f"({p}, {fs})"
    return f"T.lin({cl(goal)}, [{', '.join(cl(h) for h,_ in hyps)}], [{', '.join(env.get(n,n) for n in names)}], {fs}, {{==}})"
_L=L
import itertools
from collections import Counter
def co(s,k=1):
    c=Counter()
    for t in split(s,'+'):
        f=split(t,'*')
        if len(f)>1:
            for a,b in co(f[1]).items(): c[a]+=int(f[0])*b*k
        elif t[0]=='(':
            for a,b in co(t[1:-1]).items(): c[a]+=b*k
        elif t.isdigit(): c['1']+=int(t)*k
        else: c[t]+=k
    return c
def L(goal,hyps,env):
    gl,gr=[co(x.strip()) for x in goal.split('<=')]
    hc=[[co(x.strip()) for x in h.split('<=')] for h,_ in hyps]
    best=None
    for ms in itertools.product(range(7),repeat=len(hyps)):
        if best and sum(ms)>=sum(best): continue
        t=Counter(gr); t.subtract(gl)
        for m,(a,b) in zip(ms,hc):
            for v,c in a.items(): t[v]+=m*c
            for v,c in b.items(): t[v]-=m*c
        if all(v>=0 for v in t.values()): best=ms
    if best is None: raise SystemExit(f'no combination: {goal} from {[h for h,_ in hyps]}')
    return _L(goal,[h for h,m in zip(hyps,best) for _ in range(m)],env)
