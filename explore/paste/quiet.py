"""Writes the lemmas of model/PasteQuiet.bend that follow the functions of
model/Blocks.bend one by one. python3 explore/paste/quiet.py > model/PasteQuiet.bend
Each says: with the power of unlinked bridge ends taken away the function does the same."""
import re

src = open('model/Blocks.bend').read()
types, defs = {}, {}
chunks = re.split(r'\n(?=def |law |type |@unsafe )', src)
for c in chunks:
    c = '\n'.join(l for l in c.split('\n') if not l.lstrip().startswith('#')).rstrip()
    if c.startswith('type '):
        name = re.match(r'type (\w+)', c)[1]
        types[name] = [(m[1], [f.split(':')[0].strip() for f in split] if (split := [x for x in re.split(r', (?=\w+:)', m[2]) if x]) else []) for m in re.finditer(r'^  (\w+)\{(.*)\}$', c, re.M)]
    if c.startswith('def '):
        name = re.match(r'def ([\w.]+)', c)[1]
        defs.setdefault(name, c)
ctor = {k: t for t, cs in types.items() for k, _ in cs}

# ---- expressions ----
TOK = re.compile(r'\s*(\d+n\+\+|\d+n\+|\d+n|\d+|=>|&&|\|\||<>|&\d|[A-Za-z_][\w.]*|[-+/*<>]|.)', re.S)
class Ps:
    def __init__(s, text): s.t = [t for t in TOK.findall(text) if t.strip()]; s.i = 0
    def peek(s, k=0): return s.t[s.i + k] if s.i + k < len(s.t) else None
    def next(s): s.i += 1; return s.t[s.i - 1]
    def eat(s, x): assert s.next() == x, (x, s.t[max(0, s.i - 8):s.i + 5])
    def expr(s):
        if s.peek(1) == '=>': v = s.next(); s.next(); return ('lam', v, s.expr())
        a = s.atom()
        while s.peek() in ('&&', '||', '<>', '+', '-', '*', '/'):
            o = s.next(); b = s.expr() if o in ('<>', '&&', '||') else s.atom(); a = ('op', o, a, b)
        return a
    def items(s, end):
        out = []
        while s.peek() != end:
            out.append(s.expr())
            if s.peek() == ',': s.next()
        s.next(); return out
    def atom(s):
        t = s.next()
        if re.fullmatch(r'\d+n\+\+?', t): return ('plus', t, s.atom())
        if t == '(':
            e = s.expr()
            if s.peek() == ':': s.next(); ty = s.expr(); s.eat(')'); return ('ann', e, ty)
            s.eat(')'); return ('par', e)
        if t == '[': return ('list', s.items(']'))
        if s.peek() == '(' and re.match(r'[A-Za-z_]', t): s.next(); return ('call', t, s.items(')'))
        if s.peek() == '{' and re.match(r'[A-Za-z_]', t): s.next(); return ('con', t, s.items('}'))
        return ('var', t)
def q(name, local=()):
    if name in local or name.split('.')[0] in ('M', 'P', 'Game', 'Rate', 'Rep', 'I', 'A', 'Service'): return name
    return 'B.' + name if name in defs or name in ctor or name in types else name
def show(e):
    k = e[0]
    if k == 'var': return q(e[1]) if e[1] in types else e[1]
    if k == 'raw': return e[1]
    if k == 'lam': return f'{e[1]} => {show(e[2])}'
    if k == 'op': return f'{show(e[2])} {e[1]} {show(e[3])}'
    if k == 'plus': return e[1] + show(e[2])
    if k == 'ann': return f'({show(e[1])} : {show(e[2])})'
    if k == 'par': return f'({show(e[1])})'
    if k == 'list': return '[' + ', '.join(map(show, e[1])) + ']'
    br = '()' if k == 'call' else '{}'
    return q(e[1]) + br[0] + ', '.join(map(show, e[2])) + br[1]
def sub(e, m):
    if e[0] == 'var': return m.get(e[1], e)
    if e[0] == 'lam': return ('lam', e[1], sub(e[2], {a: b for a, b in m.items() if a != e[1]}))
    return tuple([sub(y, m) for y in x] if isinstance(x, list) else sub(x, m) if isinstance(x, tuple) else x for x in e)
def has(e, v):
    if e[0] == 'var': return e[1] == v
    return any(any(has(y, v) for y in x) if isinstance(x, list) else has(x, v) if isinstance(x, tuple) else False for x in e)

# ---- definitions ----
def params(name):
    c = defs[name]; head = c[:re.search(r':\n', c).start()].replace('->', '→', 0); i = head.index('(') + 1; d = 1; j = i
    while d: d += {'(': 1, ')': -1}.get(head[j], 0); j += 1
    inner = head[i:j - 1].replace('\n', ' ').replace('->', '→'); out, depth, cur = [], 0, ''
    for ch in inner:
        depth += (ch in '<(&' and ch != '&') - (ch in '>)')
        if ch == ',' and depth == 0: out.append(cur); cur = ''
        else: cur += ch
    out.append(cur)
    ps = [(p.split(':', 1)[0].strip().lstrip('+-~'), re.sub(r'\s+', ' ', p.split(':', 1)[1].strip())) for p in out if p.strip()]
    ret = re.sub(r'\s+', ' ', head[j:].strip().lstrip('->').strip())
    return ps, ret, c[re.search(r':\n', c).end():]
def qt(t): return re.sub(r'(?<![\w.])([A-Z]\w*)', lambda m: 'B.' + m[1] if m[1] in types else m[1], t)

def tree(lines):
    """lines: (indent, text). -> ('match', vars, [(pattern text, tree)]) or ('leaf', expr)"""
    lets = {}
    while True:
        ind, t = lines[0]
        m = re.match(r'\+?([\w]+) = ', t)
        if not m: break
        j = 1
        while lines[j][0] > ind: j += 1
        e = Ps(' '.join([t[m.end():]] + [x for _, x in lines[1:j]])).expr()
        lets[m[1]] = ('par', sub(e, lets)) if e[0] == 'op' else sub(e, lets); lines = lines[j:]
    if lines[0][1].startswith('match '):
        vs = lines[0][1][6:-1].split(); ind = lines[1][0]; cases = []; cur = None
        for i, t in lines[1:]:
            if i == ind: cur = []; cases.append((t[5:-1], cur))
            else: cur.append((i, t))
        return ('match', vs, [(p, tree(b)) for p, b in cases])
    return ('leaf', sub(Ps(' '.join(t for _, t in lines)).expr(), lets))

PARTY = 'Maybe<&2, Part>'
targets = []
for n in list(defs)[:list(defs).index('tick') + 1]:
    if n in ('parts', 'stacks', 'trays', 'same_parts', 'parts_sound', 'parts_same', 'part_at') or n.endswith('_sound'): continue
    ps = params(n)[0]
    if any(t in ('+List<Part>', PARTY) for _, t in ps): targets.append(n)
BY_HAND = {'take', 'seek', 'choose', 'pour_out', 'span'}
order = list(defs)
LEM = set(targets)

def fresh_pat(con, args, used):
    return con + '{' + ', '.join('+' + a for a in args) + '}'
n_ = [0]
def expand(typ, pats):
    """the constructors of typ that pats (parsed) leave open, as pattern text"""
    if typ.startswith('Maybe<'):
        inner = re.match(r'Maybe<&2, (.*)>', typ)[1]; out = []
        if not any(p == ('con', 'None', []) for p in pats): out.append('None{}')
        got = [p[2][0] for p in pats if p[:2] == ('con', 'Some')]
        if any(g[0] == 'var' for g in got): return out
        return out + [f'Some{{{x}}}' for x in expand(inner, got)]
    seen = {p[1] for p in pats if p[0] == 'con'}; out = []
    for c, fs in types[typ]:
        if c not in seen:
            n_[0] += 1; out.append('B.' + c + '{' + ', '.join(f'+{f}{n_[0]}' for f in fs) + '}')
    return out
def pat(t):
    """pattern text with every variable reusable and constructors named"""
    p = Ps(t.replace('+', '+') if False else re.sub(r'(?<![\dn])\+(?=[a-z])', '', t)); out = []
    while p.peek(): out.append(p.expr() if False else p.atom())
    return out
def pshow(p):
    if p[0] == 'var': return '+' + p[1] if re.match(r'[a-z]', p[1]) else p[1]
    if p[0] == 'plus': return p[1] + p[2][1] if False else p[1].replace('++', '+') + p[2][1] if p[1].count('+') == 1 else p[1] + p[2][1]
    return q(p[1]) + '{' + ', '.join(map(pshow, p[2])) + '}'
def toexpr(p): return p

MUTES, MUTE = 'quiets', 'quietm'
def proof(e, env, ind, left, ret, muted):
    """env: parts variable names; muted: variables standing for a part, muted on the left"""
    out, cur = [], [e]
    def put(path, new):
        def go(x, p):
            if not p: return new
            x = list(x); k = p[0]
            if isinstance(k, tuple): l = list(x[k[0]]); l[k[1]] = go(l[k[1]], p[1:]); x[k[0]] = l
            else: x[k] = go(x[k], p[1:])
            return tuple(x)
        cur[0] = go(cur[0], path)
    def step(path, lemma, new):
        old = cur[0]; put(path, ('var', '_')); mot = show(cur[0]); cur[0] = old
        out.append(f'{ind}%{lemma} : {{{left} == {mot} : {ret}}}'); put(path, new)
    def at(path):
        x = cur[0]
        for k in path: x = x[k[0]][k[1]] if isinstance(k, tuple) else x[k]
        return x
    def walk(path):
        x = at(path)
        for i, y in enumerate(x):
            if isinstance(y, tuple): walk(path + [i])
            elif isinstance(y, list):
                for j in range(len(y)): walk(path + [(i, j)])
        x = at(path)
        if x[0] == 'lam': assert not has(x, 'parts'), show(x)
        if x[0] != 'call': return
        f, a = x[1], x[2]
        if f in LEM:
            ps = params(f)[0]; new = []; parts_at = []
            for i, ((pn, pt), arg) in enumerate(zip(ps, a)):
                if pt == '+List<Part>': new.append(('call', MUTES, [arg]))
                elif pt == PARTY: new.append(('call', MUTE, [arg])); parts_at.append(i)
                else: new.append(arg)
            step(path, f'{f}_quiet({", ".join(map(show, a))})', ('call', f, new))
            for i in parts_at:
                g = a[i]
                if g[0] == 'call' and g[1] == 'part_at': step(path + [(2, i)], f'part_at_quiet({show(g[2][0])}, {show(g[2][1])})', ('call', 'part_at', [('call', MUTES, [g[2][0]]), g[2][1]]))
                elif g[0] == 'call' and g[1] == 'List.get': step(path + [(2, i)], f'get_quiet({show(g[2][2])}, {show(g[2][3])})', ('call', 'List.get', g[2][:2] + [('call', MUTES, [g[2][2]]), g[2][3]]))
        elif f == 'List.length' and has(a[-1], 'parts'): step(path + [(2, 2)] if False else path, f'length_quiet({show(a[-1])})', ('call', f, a[:-1] + [('call', MUTES, [a[-1]])]))
    walk([])
    return out + [ind + '{==}']

# the last cases of these, spelled out
REST = {
    'cook': ['False{} +c +s', 'True{} 0n +s', 'True{} 1n+c 0n', 'True{} 1n+c 1n'],
    'move': ['None{} +y', 'Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} None{}'],
    'dump': ['B.Moved{B.Smelt{+coal, +sand, 0n, +progress, +turn}, +w}'] + [f'B.Moved{{B.{c}{{{", ".join("+" + f for f in fs)}}}, +v}}' for c, fs in types['Cell'] if c != 'Smelt'],
}

def emit(n):
    ps, ret, body = params(n); types_of = dict(ps)
    lines = [(len(l) - len(l.lstrip()), l.strip()) for l in body.split('\n') if l.strip()]
    tr = tree(lines)
    left = f'B.{n}(' + ', '.join(f'{MUTES}({p})' if t == '+List<Part>' else f'{MUTE}({p})' if t == PARTY else p for p, t in ps) + ')'
    print(f'\ndef {n}_quiet({", ".join(f"+{p}: {qt(t)}" for p, t in ps)}) ->\n    {{{left} == B.{n}({", ".join(p for p, _ in ps)}) : {qt(ret)}}}:')
    def go(tr, ind, subst):
        if tr[0] == 'leaf':
            e = sub(tr[1], subst)
            # the left side, with what the matches fixed
            l = Ps(left).expr(); l = sub(l, subst)
            print('\n'.join(proof(e, None, ind, show(l), qt(ret), None))); return
        _, vs, cases = tr
        print(f'{ind}match {" ".join(vs)}:'); done = []
        for ptxt, b in cases:
            if n in REST and len(cases) > 1 and ptxt == cases[-1][0] and b[0] == 'leaf' and vs != ['fire']:
                for r in REST[n]: print(f'{ind}  case {r}:\n{ind}    {{==}}')
                continue
            ps_ = pat(ptxt.replace(' todo,', ' Con{i, todo},') if n == 'run' else ptxt)
            if len(vs) == 1 and ps_[0][0] == 'var' and ps_[0][1] not in ('_',) and not re.fullmatch(r'\d+n', ps_[0][1]):
                for alt in expand(types_of[vs[0]] if vs[0] in types_of else {'cell': 'Maybe<&2, Cell>'}[vs[0]], done):
                    a = pat(alt); print(f'{ind}  case {pshow(a[0])}:')
                    go(b, ind + '    ', {**subst, ps_[0][1]: a[0], vs[0]: a[0]})
            else:
                done += ps_ if len(vs) == 1 else []
                print(f'{ind}  case {" ".join(map(pshow, ps_))}:')
                go(b, ind + '    ', {**subst, **{v: p for v, p in zip(vs, ps_) if p != ('var', '_')}})
    go(tr, '  ', {})

HEAD = open('explore/paste/quiet-head.bend').read()
HAND = {re.findall(r'(?m)^def (\w+)_quiet\(', x)[-1]: x.strip() for x in open('explore/paste/quiet-hand.bend').read().split('# ==\n')}
print(HEAD.rstrip())
for n in order:
    if n in targets:
        if n in HAND: print('\n' + HAND[n].rstrip())
        else: emit(n)
print(open('explore/paste/quiet-tail.bend').read().rstrip())
