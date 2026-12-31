"""Reads GenBlocks.bend and writes one lemma for each of its functions, for quiet.py and bare.py.
Taken from explore/paste/quiet.py of claude/bend2-paste (99a01bc)."""
import re

types, defs = {}, {}
split_up = lambda path: re.split(r'\n(?=def |law |type |@unsafe )', open(path).read())
def law_chunks():
    """GenLaw.bend, as if it stood in GenBlocks.bend: its own names get L. in front."""
    cs = split_up('model/GenLaw.bend'); own = set(re.findall(r'(?m)^(?:def|type) (\w+)', '\n'.join(cs)))
    return [re.sub(r'\bG\.', '', re.sub(r'(?<![\w.])(\w+)(?=[({])|(?<=: )(Request)\b', lambda m: 'L.' + m[0] if m[0] in own else m[0], c)) for c in cs if c.startswith('def ')]
for c, of in [(c, 'B.') for c in split_up('model/Blocks.bend') if c.startswith('type ')] + [(c, '') for c in split_up('model/GenBlocks.bend')] + [(c, '') for c in law_chunks()]:
    c = '\n'.join(l for l in c.split('\n') if not l.lstrip().startswith('#')).rstrip()
    if c.startswith('type '):
        name = re.match(r'type (\w+)', c)[1]
        types[of + name] = [(of + m[1], [f.split(':')[0].strip() for f in split] if (split := [x for x in re.split(r', (?=\w+:)', m[2]) if x]) else []) for m in re.finditer(r'^  (\w+)\{(.*)\}$', c, re.M)]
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
    if name in local or name.split('.')[0] in ('L', 'S', 'B', 'M', 'P', 'Game', 'Rate', 'Rep', 'I', 'A', 'Service'): return name
    return 'G.' + name if name in defs or name in ctor or name in types else name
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
def qt(t): return re.sub(r'(?<![\w.])([A-Z]\w*)', lambda m: 'G.' + m[1] if m[1] in types else m[1], t)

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


def fresh_pat(con, args): return con + '{' + ', '.join('+' + a for a in args) + '}'
n_ = [0]
def expand(typ, pats):
    """the constructors of typ that pats (parsed) leave open, as pattern text"""
    typ = typ.lstrip('+')
    if typ.startswith('Maybe<'):
        inner = re.match(r'Maybe<&2, (.*)>', typ)[1]; out = []
        if not any(p == ('con', 'None', []) for p in pats): out.append('None{}')
        got = [p[2][0] for p in pats if p[:2] == ('con', 'Some')]
        if any(g[0] == 'var' for g in got): return out
        return out + [f'Some{{{x}}}' for x in expand(inner, got)]
    seen = {p[1] for p in pats if p[0] == 'con'}; out = []
    for c, fs in types[typ]:
        if c not in seen:
            n_[0] += 1; out.append(q(c) + '{' + ', '.join(f'+{f}{n_[0]}' for f in fs) + '}')
    return out
def pat(t):
    p = Ps(re.sub(r'(?<![\dn])\+(?=[a-z])', '', t)); out = []
    while p.peek(): out.append(p.atom())
    return out
def pshow(p):
    if p[0] == 'var': return '+' + p[1] if re.match(r'[a-z]', p[1]) else p[1]
    if p[0] == 'plus': return p[1].replace('++', '+') + p[2][1] if p[1].count('+') == 1 else p[1] + p[2][1]
    return q(p[1]) + '{' + ', '.join(map(pshow, p[2])) + '}'

class Writer:
    """strip: {type: the function that takes away what doesn't matter}. ends: the suffix of the lemmas.
    make: functions (and List.get) that hand on such a thing, and what is taken off it. rest: last cases, spelled out."""
    def __init__(s, strip, ends, targets, make, rest):
        s.strip, s.ends, s.lem, s.make, s.rest = strip, ends, set(targets), make, rest
    def lemma(s, f): return f.replace('L.', 'law_') + '_' + s.ends
    def proof(s, e, ind, left, ret):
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
        def lift(f, a):
            """a stripped argument that a maker hands on: strip what the maker reads instead"""
            ps = params(f)[0] if f in defs else None
            return [('call', s.strip[t], [x]) if t in s.strip else x for (_, t), x in zip(ps, a)]
        def inside(path):
            g = at(path)
            if g[0] != 'call' or g[1] not in s.strip.values(): return
            h = g[2][0]
            if h[0] == 'call' and h[1] == 'List.get': step(path, f'get_{s.ends}({show(h[2][2])}, {show(h[2][3])})', ('call', 'List.get', h[2][:2] + [('call', s.make['List.get'], [h[2][2]]), h[2][3]]))
            elif h[0] == 'call' and h[1] in s.make:
                step(path, f'{h[1]}_{s.ends}({", ".join(map(show, h[2]))})', ('call', h[1], lift(h[1], h[2])))
                for i in range(len(h[2])): inside(path + [(2, i)])
        def walk(path):
            x = at(path)
            if x[0] == 'call' and x[1] in s.strip.values(): return
            for i, y in enumerate(x):
                if isinstance(y, tuple): walk(path + [i])
                elif isinstance(y, list):
                    for j in range(len(y)): walk(path + [(i, j)])
            x = at(path)
            if x[0] != 'call': return
            f, a = x[1], x[2]
            if f in s.lem:
                step(path, f'{s.lemma(f)}({", ".join(map(show, a))})', ('call', f, lift(f, a)))
                for i in range(len(a)): inside(path + [(2, i)])
            elif f == 'List.length' and a[1][1] in s.long: step(path, f'length_{s.ends}({show(a[-1])})', ('call', f, a[:-1] + [('call', s.make['List.get'], [a[-1]])]))
        walk([])
        return out + [ind + '{==}']
    long = ('Part', 'Tile')
    def emit(s, n):
        ps, ret, body = params(n); types_of = dict(ps)
        lines = [(len(l) - len(l.lstrip()), l.strip()) for l in body.split('\n') if l.strip()]
        tr = tree(lines)
        left = f'{q(n)}(' + ', '.join(f'{s.strip[t]}({p})' if t in s.strip else p for p, t in ps) + ')'
        out = [f'\ndef {s.lemma(n)}({", ".join(f"+{p}: {qt(t)}" for p, t in ps)}) ->\n    {{{left} == {q(n)}({", ".join(p for p, _ in ps)}) : {qt(ret)}}}:']
        def go(tr, ind, subst):
            if tr[0] == 'leaf':
                e = sub(tr[1], subst); l = sub(Ps(left).expr(), subst)
                out.extend(s.proof(e, ind, show(l), qt(ret))); return
            _, vs, cases = tr
            out.append(f'{ind}match {" ".join(vs)}:'); done = []
            for ptxt, b in cases:
                if n in s.rest and len(cases) > 1 and ptxt == cases[-1][0] and b[0] == 'leaf' and vs != ['fire']:
                    for r in s.rest[n]: out.append(f'{ind}  case {r}:\n{ind}    {{==}}')
                    continue
                ps_ = pat(ptxt.replace(' todo,', ' Con{i, todo},') if n == 'run' else ptxt)
                if len(vs) == 1 and ps_[0][0] == 'var' and ps_[0][1] not in ('_',) and not re.fullmatch(r'\d+n', ps_[0][1]):
                    for alt in expand(types_of[vs[0]] if vs[0] in types_of else {'cell': 'Maybe<&2, Cell>'}[vs[0]], done):
                        a = pat(alt); out.append(f'{ind}  case {pshow(a[0])}:')
                        go(b, ind + '    ', {**subst, ps_[0][1]: a[0], vs[0]: a[0]})
                else:
                    done += ps_ if len(vs) == 1 else []
                    out.append(f'{ind}  case {" ".join(map(pshow, ps_))}:')
                    go(b, ind + '    ', {**subst, **{v: p for v, p in zip(vs, ps_) if p != ('var', '_')}})
        go(tr, '  ', {})
        return '\n'.join(out)
    def write(s, order, head, hand, tail):
        hands = {re.findall(rf'(?m)^def ([\w.]+)_{s.ends}\(', x)[-1].replace('law_', 'L.'): x.strip() for x in open(hand).read().split('# ==\n')}
        print(open(head).read().rstrip())
        for n in order:
            if n in hands: print('\n' + hands[n].rstrip())
            elif n in s.lem: print(s.emit(n))
        print(open(tail).read().rstrip())
