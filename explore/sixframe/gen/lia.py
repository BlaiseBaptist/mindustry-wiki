class P:
    def __init__(s,names): s.n=names
    def ex(s,t):
        t=t.strip()
        d=0; 
        # split at top-level first '+' (right nested by default), parens keep structure
        for i,c in enumerate(t):
            if c=='(':d+=1
            elif c==')':d-=1
            elif c=='+' and d==0: return 'T.Plus{%s, %s}'%(s.ex(t[:i]),s.ex(t[i+1:]))
        d=0
        for i,c in enumerate(t):
            if c=='(':d+=1
            elif c==')':d-=1
            elif c=='*' and d==0: return 'T.Times{%sn, %s}'%(t[:i].strip(),s.ex(t[i+1:]))
        if t[0]=='(' : return s.ex(t[1:-1])
        if t.isdigit(): return 'T.K{%sn}'%t
        return 'T.V{%dn}'%s.n.index(t)
    def cl(s,c): a,b=c.split('<='); return 'T.Claim{%s, %s}'%(s.ex(a),s.ex(b))
def li(goal,hyps,names,terms=None):
    names=names.split(); p=P(names); pr='Unit{}'
    for h,q in reversed(hyps): pr='(%s, %s)'%(q,pr)
    vs=[(terms or {}).get(n,n) for n in names]
    return 'T.lin(%s, [%s], [%s], %s, {==})'%(p.cl(goal),', '.join(p.cl(h) for h,q in hyps),', '.join(vs),pr)
