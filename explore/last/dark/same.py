"""Writes the proof that a file of the general model is the old one when the recipe is silicon.

  python3 explore/recipe/same.py plan/same_blocks.py > model/GenSameBlocks.bend

For every type X that changed there is e_X, which turns an old value into a new one, and for every
function f that changed a law same_f: new f(e args) == e(old f(args)). The proof follows the old
function's cases and rewrites the calls in it, the inner ones first. Laws that need more thought are
written by hand in the plan's parts file.
"""
import re
import runpy
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from bend import Reader, read_def, show, tokens, walk
from chunks import chunks

HERE = Path(__file__).parent
ROOT = HERE.parent.parent
FULL = False


def parse(text):
    r = Reader(tokens(text))
    e = r.expr()
    assert r.peek() is None, text
    return e


def bare(t):
    return t.lstrip('+').strip()


def split_type(t):
    """('Maybe'|'List', inner) or (name, None)"""
    t = bare(t)
    m = re.match(r'Maybe<&2, (.*)>$', t)
    if m:
        return 'Maybe', bare(m[1])
    m = re.match(r'List<(.*)>$', t)
    if m:
        return 'List', bare(m[1])
    return t, None


class Same:
    def __init__(self, plan):
        self.plan = plan
        self.old = plan['alias_old']          # 'B'
        self.new = plan['alias_new']          # 'G'
        self.types = {'Bool': [('True', []), ('False', [])]}     # qualified name -> [(constructor, [(field, type)])]
        for alias, path in plan['imports_types'].items():
            self.read_types(alias, chunks((ROOT / path).read_text()))
        items = chunks((ROOT / plan['old']).read_text())
        stop = [c.name for c in items].index(plan['last'])
        self.items = [c for c in items[:stop + 1] if c.kind == 'def']
        self.own = {}
        for c in items:
            if c.kind in ('def', 'type'):
                self.own[c.name] = self.old + '.' + c.name
        self.con_type = {c: t for t, cs in self.types.items() for c, _ in cs}
        for t, cs in self.types.items():
            if t.startswith(self.old + '.'):
                for c, _ in cs:
                    self.own.setdefault(c.split('.')[1], c)
        new = chunks((ROOT / plan['new']).read_text())
        self.new_names = {c.name for c in new}
        self.changed_types = dict(plan['types'])                 # qualified old -> new
        for t in self.types:
            if t.startswith(self.old + '.') and t.split('.')[1] in self.new_names:
                self.changed_types.setdefault(t, self.new + '.' + t.split('.')[1])
        self.defs = {}                                           # qualified name -> (params, result)
        self.bodies = {}
        self.embs, self.out, self.lists = {}, [], set()
        self.adapt = plan['adapt']
        self.cons = plan['cons']
        self.changed = set(plan['also_changed'])
        for name, sig in plan['also_changed'].items():
            _, ps, res, _ = read_def(sig + '\n  x')
            self.defs[name] = (ps, res)

    def read_types(self, alias, items):
        local = {c.name for c in items if c.kind == 'type'}

        def fix(t):
            return re.sub(r'(?<![\w.])([A-Z]\w*)', lambda m: alias + '.' + m[1] if m[1] in local else m[1], t)
        for c in items:
            if c.kind != 'type':
                continue
            cs = []
            text = re.sub(r'#.*', '', c.text)
            for m in re.finditer(r'^  (\w+)\{(.*?)\}', text, re.M | re.S):
                r, fields = Reader(tokens(m[2])), []
                while r.peek():
                    f = r.next()
                    r.next(':')
                    fields.append((f, fix(r.type())))
                    if r.peek() == ',':
                        r.next()
                cs.append((alias + '.' + m[1], fields))
            self.types[alias + '.' + c.name] = cs

    # ---- types ----
    def fix_type(self, t):
        return re.sub(r'(?<![\w.])([A-Z]\w*)', lambda m: self.own.get(m[1], m[1]), t)

    def new_type(self, t):
        return re.sub(r'(?<![\w.])([A-Z]\w*(?:\.[A-Z]\w*)?)', lambda m: self.changed_types.get(m[1], m[1]), t)

    def tainted(self, t):
        return self.new_type(t) != t

    def emb_name(self, t):
        k, inner = split_type(t)
        if inner:
            return {'Maybe': 'eM', 'List': 'eL'}[k] + self.emb_name(inner)[1:]
        return 'e_' + k.split('.')[-1]

    def emb(self, t, e):
        if not self.tainted(t):
            return e
        self.need(t)
        return ('call', self.emb_name(t), [e])

    def need(self, t):
        """Writes the definition of e_.. for t, once."""
        t = bare(t)
        n = self.emb_name(t)
        if n in self.embs or n in self.plan.get('external', ()):
            return
        self.embs[n] = t
        k, inner = split_type(t)
        if inner:
            self.need(inner)
            i = self.emb_name(inner)
            full = '+List' if k == 'List' else 'Maybe'
            nt = self.new_type(t)
            if k == 'List':
                self.out.append(f'def {n}(xs: +{t}) -> +{nt}:\n  match xs:\n    case Nil{{}}:\n      Nil{{}}\n    case Con{{x, r}}:\n      {i}(x) <> {n}(r)')
            else:
                self.out.append(f'def {n}(x: {t}) -> {nt}:\n  match x:\n    case None{{}}:\n      None{{}}\n    case Some{{y}}:\n      Some{{{i}(y)}}')
            return
        rows = []
        for c, fields in self.types[k]:
            for _, ft in fields:
                if self.tainted(ft):
                    self.need(ft)
            args = [('var', f) for f, _ in fields]
            rows.append(f'    case {c}{{{", ".join(f for f, _ in fields)}}}:\n      {show(self.new_con(c, args, args))}')
        self.out.append(f'def {n}(x: {t}) -> {self.new_type(t)}:\n  match x:\n' + '\n'.join(rows))

    def new_con(self, c, old_args, new_args=None):
        """The new constructor on arguments that are translated here."""
        fields = dict(next(cs for t, cs in self.types.items() for x, cs in cs if x == c))
        names = list(fields)
        args = {f: self.emb(fields[f], a) for f, a in zip(names, old_args)}
        return self.con_of(c, args, names)

    def con_of(self, c, args, names):
        if c in self.cons:
            return self.fill(self.cons[c], args)
        t = self.con_type[c]
        nt = self.changed_types.get(t)
        if not nt:
            return ('con', c, [args[f] for f in names])
        return ('con', (nt.split('.')[0] + '.' if '.' in nt else '') + c.split('.')[-1], [args[f] for f in names])

    def fill(self, template, args):
        return walk(parse(template), lambda e: args[e[1]] if e[0] == 'var' and e[1] in args else e)

    # ---- old expressions, with names in full ----
    def qualify(self, e, own_vars=()):
        def f(e):
            if e[0] == 'call' and e[1] in self.own:
                return ('call', self.own[e[1]], e[2])
            if e[0] == 'con' and e[1] in self.own:
                return ('con', self.own[e[1]], e[2])
            if e[0] == 'type':
                return ('type', self.fix_type(e[1]))
            if e[0] == 'ann':
                return ('ann', e[1], self.fix_type(e[2]))
            if e[0] == 'var' and e[1].startswith('~') and e[1][1:] in self.own:
                return ('var', '~' + self.own[e[1][1:]])
            return e
        return walk(e, f)

    def qual_pat(self, p):
        if p[0] == 'con':
            return ('con', self.own.get(p[1], p[1]), [self.qual_pat(x) for x in p[2]])
        if p[0] == 'succ':
            return ('succ', p[1], self.qual_pat(p[2]))
        return p

    # ---- translation ----
    def translate(self, e, types):
        """A tree of the new expression. Changed calls become ('tc', key, old expression, new call, result type)."""
        k = e[0]
        if k == 'var':
            t = types.get(e[1])
            return self.emb(t, e) if t else e
        if k in ('lit', 'raw'):
            return e
        if k == 'num':
            new = ('call', e[3], [self.translate(a, types) for a in e[2]])
            law = f'{e[4]}({", ".join(map(show, e[2]))})'
            return ('tc', law, ('lit', e[1]), new, 'Nat', law)
        if k == 'type':
            return ('type', self.new_type(e[1]))
        if k == 'con':
            if e[1] in ('Nil', 'Con', 'None', 'Some', 'True', 'False'):
                return ('con', e[1], [self.translate(a, types) for a in e[2]])
            names = [f for f, _ in next(cs for t, cs in self.types.items() for x, cs in cs if x == e[1])]
            return self.con_of(e[1], {f: self.translate(a, types) for f, a in zip(names, e[2])}, names)
        if k == 'succ':
            return (k, e[1], self.translate(e[2], types))
        if k == 'op':
            return (k, e[1], self.translate(e[2], types), self.translate(e[3], types))
        if k == 'ann':
            return (k, self.translate(e[1], types), self.new_type(e[2]))
        if k == 'pair':
            return (k, self.translate(e[1], types), self.translate(e[2], types))
        if k == 'lam':
            raise NotImplementedError('lambda')
        if k == 'call':
            f = e[1]
            args = [self.translate(a, types) for a in e[2]]
            if f.startswith('List.') and any(a[0] == 'type' and self.tainted(a[1]) for a in e[2]):
                t = next(a[1] for a in e[2] if a[0] == 'type' and self.tainted(a[1]))
                self.lists.add((f, bare(t)))
                lemma = {'List.set': 'set', 'List.get': 'get', 'List.append': 'app', 'List.length': 'len'}[f] + self.emb_name(t)[1:]
                res = {'List.set': f'+List<{t}>', 'List.get': f'Maybe<&2, {t}>', 'List.append': f'+List<{t}>', 'List.length': 'Nat'}[f]
                self.list_law(f, bare(t), lemma)
                return ('tc', show(e), e, ('call', f, args), res, f'{lemma}({", ".join(show(a) for a in e[2] if a[0] != "type")})')
            if f in self.changed:
                ps, res = self.defs[f]
                if f in self.adapt:
                    new = self.fill(self.adapt[f], {p: a for (p, _), a in zip(ps, args)})
                else:
                    new = ('call', self.new + '.' + f.split('.', 1)[1], args)
                return ('tc', show(e), e, new, res, f'same_{f.split(".", 1)[1]}({", ".join(show(a) for a in e[2])})')
            return (k, f, args)
        raise ValueError(k)

    def list_law(self, f, t, lemma):
        if lemma in self.embs:
            return
        self.embs[lemma] = t
        self.need(f'List<{t}>')
        e, eL, nt = self.emb_name(t), self.emb_name(f'List<{t}>'), self.new_type(t)
        if f == 'List.get':
            self.need(f'Maybe<&2, {t}>')
            eM = self.emb_name(f'Maybe<&2, {t}>')
            self.out.append(f'''def {lemma}(xs: +List<{t}>, i: Nat) -> {{List.get(&2, {nt}, {eL}(xs), i) == {eM}(List.get(&2, {t}, xs, i)) : Maybe<&2, {nt}>}}:
  match xs i:
    case Nil{{}} 0n:
      {{==}}
    case Nil{{}} 1n+k:
      {{==}}
    case Con{{x, r}} 0n:
      {{==}}
    case Con{{x, r}} 1n+k:
      {lemma}(r, k)''')
        elif f == 'List.set':
            self.out.append(f'''def {lemma}(xs: +List<{t}>, i: Nat, +v: {t}) -> {{List.set(&2, {nt}, {eL}(xs), i, {e}(v)) == {eL}(List.set(&2, {t}, xs, i, v)) : +List<{nt}>}}:
  match xs i:
    case Nil{{}} 0n:
      {{==}}
    case Nil{{}} 1n+k:
      {{==}}
    case Con{{x, r}} 0n:
      {{==}}
    case Con{{+x, +r}} 1n++k:
      %{lemma}(r, k, v) : {{Con{{{e}(x), List.set(&2, {nt}, {eL}(r), k, {e}(v))}} == Con{{{e}(x), _}} : +List<{nt}>}}
      {{==}}''')
        elif f == 'List.append':
            self.out.append(f'''def {lemma}(xs: +List<{t}>, +ys: +List<{t}>) -> {{List.append(&2, {nt}, {eL}(xs), {eL}(ys)) == {eL}(List.append(&2, {t}, xs, ys)) : +List<{nt}>}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      %{lemma}(r, ys) : {{Con{{{e}(x), List.append(&2, {nt}, {eL}(r), {eL}(ys))}} == Con{{{e}(x), _}} : +List<{nt}>}}
      {{==}}''')
        else:
            self.out.append(f'''def {lemma}(xs: +List<{t}>) -> {{List.length(&2, {nt}, {eL}(xs)) == List.length(&2, {t}, xs) : Nat}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      %{lemma}(r) : {{1n+List.length(&2, {nt}, {eL}(r)) == 1n+_ : Nat}}
      {{==}}''')

    def render(self, t, done, hole=None):
        k = t[0]
        if k == 'tc':
            if t[1] == hole:
                return ('raw', '_')
            if t[1] in done:
                return self.emb(t[4], t[2])
            return self.render(t[3], done, hole)
        if k in ('call', 'con'):
            return (k, t[1], [self.render(a, done, hole) for a in t[2]])
        if k == 'succ':
            return (k, t[1], self.render(t[2], done, hole))
        if k == 'op':
            return (k, t[1], self.render(t[2], done, hole), self.render(t[3], done, hole))
        if k == 'ann':
            return (k, self.render(t[1], done, hole), t[2])
        if k == 'pair':
            return (k, self.render(t[1], done, hole), self.render(t[2], done, hole))
        return t

    def steps(self, t, out, seen):
        k = t[0]
        if k == 'tc':
            self.steps(t[3], out, seen)
            if t[1] not in seen:
                seen.add(t[1])
                out.append(t)
        elif k in ('call', 'con'):
            for a in t[2]:
                self.steps(a, out, seen)
        elif k == 'succ':
            self.steps(t[2], out, seen)
        elif k == 'op':
            self.steps(t[2], out, seen)
            self.steps(t[3], out, seen)
        elif k == 'ann':
            self.steps(t[1], out, seen)
        elif k == 'pair':
            self.steps(t[1], out, seen)
            self.steps(t[2], out, seen)

    def leaf(self, e, types, goal, res, pad):
        t = self.translate(e, types)
        out = []
        self.steps(t, out, set())
        done, lines = set(), []
        nt = self.new_type(res)
        for s in out:
            if s is out[-1] and t[0] == 'tc' and s[1] == t[1]:
                return '\n'.join(pad + l for l in lines + [s[5]])
            new, old = show(self.render(s[3], done)), show(self.emb(s[4], s[2]))
            at = show(self.render(t, done, s[1]))
            lines.append(f'%Equal.sym({self.new_type(s[4])}, {new}, {old}, {s[5]}) : {{{at} == {goal} : {nt}}}')
            done.add(s[1])
        return '\n'.join(pad + l for l in lines + ['{==}'])

    # ---- cases ----
    def fresh(self, base):
        self.count += 1
        return f'{re.sub(r"_[0-9]+$", "", base)}_{self.count}'

    def ways(self, t):
        """[(constructor, [(name, type)])] of a type that can be matched on."""
        k, inner = split_type(t)
        if k == 'Maybe':
            return [('None', []), ('Some', [('y', inner)])]
        if k == 'List':
            return [('Nil', []), ('Con', [('x', inner), ('r', '+List<' + inner + '>')])]
        return self.types[k]

    def tree(self, b, types, env, make, pad):
        """Follows a body. env: what the old function's variables stand for. make: writes a leaf."""
        if b[0] == 'let':
            return self.tree(b[3], types, {**env, b[1]: self.sub(b[2], env)}, make, pad)
        if b[0] == 'match':
            rows = [([self.qual_pat(p) for p in ps], {}, body) for ps, body in b[2]]
            return self.cases([env.get(n, ('var', n)) for n in b[1]], rows, types, env, make, pad)
        return make(self.sub(b, env), types, env, pad)

    def sub(self, e, env):
        return walk(e, lambda x: env[x[1]] if x[0] == 'var' and x[1] in env else x)

    def cases(self, subj, rows, types, env, make, pad):
        # subj: what is matched, as old expressions; rows: patterns for them, with what is bound so far
        if not rows:
            return pad + '{==}'
        ps, bound, body = rows[0]
        at = None
        for i, p in enumerate(ps):
            if p[0] != 'var':
                at = i
                break
        if at is None and FULL:
            for i in range(len(ps)):
                if any(r[0][i][0] != 'var' for r in rows) and subj[i][0] == 'var':
                    at = i
                    break
        if at is None:
            e2 = {**env, **bound}
            for p, s in zip(ps, subj):
                if p[1] != '_':
                    e2[p[1]] = s
            return self.tree(body, types, e2, make, pad)
        s = subj[at]
        if s[0] == 'var':
            v, t = s[1], types[s[1]]
            text = [f'{pad}match {v}:']
            for c, fields, whole in self.split_ways(t, rows, at, v):
                names = [self.fresh(f) for f, _ in fields]
                ty2 = {**types, **{n: ft for n, (_, ft) in zip(names, fields)}}
                put = {v: self.whole(whole, c, names)}
                subj2 = [self.sub(x, put) for x in subj]
                env2 = {k: self.sub(x, put) for k, x in env.items()}
                rows2 = [(p, {k: self.sub(x, put) for k, x in b.items()}, bd) for p, b, bd in rows]
                env2.setdefault(v, put[v])
                self.put_all(put)
                pat = self.pattern_text(whole, c, names)
                text.append(f'{pad}  case {pat}:')
                text.append(self.cases(subj2, rows2, ty2, env2, lambda e, ty, en, pd, m=make, q=put: m(e, ty, en, pd), pad + '    '))
                self.drop_all(put)
            return '\n'.join(text)
        # a constructor is known: keep the rows that fit
        rows2 = []
        parts = None
        if s[0] == 'succ' or (s[0] == 'lit' and s[1].endswith('n')):
            return self.nat_known(s, at, subj, rows, types, env, make, pad)
        for ps, bound, body in rows:
            p = ps[at]
            if p[0] == 'var':
                b2 = dict(bound)
                if p[1] != '_':
                    b2[p[1]] = s
                rows2.append((ps[:at] + [('var', '_')] * len(s[2]) + ps[at + 1:], b2, body))
            elif p[1] == s[1]:
                rows2.append((ps[:at] + p[2] + ps[at + 1:], bound, body))
        return self.cases(subj[:at] + s[2] + subj[at + 1:], rows2, types, env, make, pad)

    def nat_known(self, s, at, subj, rows, types, env, make, pad):
        def low(x):      # (known ones, rest)
            if x[0] == 'lit':
                return int(x[1][:-1]), None
            n, r = low(x[2]) if x[2][0] in ('succ', 'lit') else (0, x[2])
            return n + x[1], r
        n, rest = low(s)
        rows2 = []
        for ps, bound, body in rows:
            p = ps[at]
            if p[0] == 'var':
                b2 = dict(bound)
                if p[1] != '_':
                    b2[p[1]] = s
                rows2.append((ps[:at] + [('var', '_')] + ps[at + 1:], b2, body))
                continue
            m, q = low_pat(p)
            if q is None:
                if rest is None and n == m:
                    rows2.append((ps[:at] + [('var', '_')] + ps[at + 1:], bound, body))
                elif rest is not None and n <= m:
                    return self.split_more(rest, at, subj, rows, types, env, make, pad)
            elif n >= m:
                left = nat_expr(n - m, rest)
                b2 = dict(bound)
                if q[1] != '_':
                    b2[q[1]] = left
                rows2.append((ps[:at] + [('var', '_')] + ps[at + 1:], b2, body))
            elif rest is not None:
                return self.split_more(rest, at, subj, rows, types, env, make, pad)
        return self.cases(subj, rows2, types, env, make, pad)

    def split_more(self, rest, at, subj, rows, types, env, make, pad):
        """The rest of a number has to be known better: match on it."""
        v = rest[1]
        text = [f'{pad}match {v}:']
        for n in (0, 1):
            name = self.fresh('n')
            val = ('lit', '0n') if n == 0 else ('succ', 1, ('var', name))
            put = {v: val}
            self.put_all(put)
            text.append(f'{pad}  case {"0n" if n == 0 else "1n++" + name}:')
            text.append(self.cases([self.sub(x, put) for x in subj], [(p, {k: self.sub(x, put) for k, x in b.items()}, bd) for p, b, bd in rows],
                                   {**types, name: 'Nat'}, {k: self.sub(x, put) for k, x in env.items()}, make, pad + '    '))
            self.drop_all(put)
        return '\n'.join(text)

    def split_ways(self, t, rows, at, v):
        if bare(t) == 'Nat':
            return [('0n', [], 'nat'), ('1n', [('n', 'Nat')], 'nat')]
        return [(c, f, 'con') for c, f in self.ways(t)]

    def whole(self, kind, c, names):
        if kind == 'nat':
            return ('lit', '0n') if c == '0n' else ('succ', 1, ('var', names[0]))
        return ('con', c, [('var', n) for n in names])

    def pattern_text(self, kind, c, names):
        if kind == 'nat':
            return '0n' if c == '0n' else '1n++' + names[0]
        return f'{c}{{{", ".join("+" + n for n in names)}}}'

    # the parameters of the law as they are known now
    def put_all(self, put):
        self.stack.append(self.now)
        self.now = {k: self.sub(x, put) for k, x in self.now.items()}

    def drop_all(self, put):
        self.now = self.stack.pop()

    def head(self, f):
        ps, res = self.defs[f]
        n = f.split('.', 1)[1]
        args = {p: self.emb(t, ('var', p)) for p, t in ps}
        new = self.fill(self.adapt[f], args) if f in self.adapt else ('call', self.new + '.' + n, [args[p] for p, _ in ps])
        old = self.emb(res, ('call', f, [('var', p) for p, _ in ps]))
        pars = ', '.join(f'+{p}: {t}' for p, t in ps)
        return f'def same_{n}({pars}) -> {{{show(new)} == {show(old)} : {self.new_type(res)}}}:'

    def law(self, f):
        ps, res = self.defs[f]
        self.count = 0
        self.now, self.stack = {p: ('var', p) for p, _ in ps}, []
        types = dict(ps)

        def make(e, types, env, pad):
            goal = show(self.emb(res, ('call', f, [self.now[p] for p, _ in ps])))
            return self.leaf(e, types, goal, res, pad)
        head = self.head(f)
        text = self.tree(self.bodies[f], types, {}, make, '  ')
        self.out.append(head + '\n' + text)

    def run(self):
        global FULL
        hand = {c.name: c for c in chunks((HERE / self.plan['parts']).read_text())} if self.plan.get('parts') else {}
        before = self.plan.get('before', {})
        # what is changed: a function that the new file has too
        for c in self.items:
            name, ps, res, b = read_def(c.text)
            q = self.old + '.' + name
            ps = [(p, self.fix_type(t)) for p, t in ps]
            self.defs[q] = (ps, self.fix_type(res))
            self.bodies[q] = b
            if name in self.new_names or q in self.adapt:
                self.changed.add(q)
        failed = []
        used = set()

        def put(n):
            used.add(n)
            for t in self.plan.get('needs', {}).get(n, ()):
                self.need(t)
            self.out.append((hand[n].notes + '\n' if hand[n].notes else '') + hand[n].text)
        for n in self.plan.get('first', ()):
            put(n)
        for c in self.items:
            q = self.old + '.' + c.name
            if q not in self.changed or c.name in self.plan.get('skip', ()):
                continue
            for n in before.get(c.name, ()):
                put(n)
            ps, res = self.defs[q]
            if 'same_' + c.name not in hand and any('->' in t for _, t in ps):
                failed.append(c.name + ' (takes a function)')
                continue
            for _, t in ps:
                '->' not in t and self.tainted(t) and self.need(t)
            self.tainted(res) and self.need(res)
            if 'same_' + c.name in hand:
                put('same_' + c.name)
                continue
            if '=>' in c.text:
                failed.append(c.name + ' (has a function)')
                continue
            self.bodies[q] = self.qualify_body(self.bodies[q])
            self.bodies[q] = self.numbers(self.bodies[q], list(self.plan.get('numbers', {}).get(c.name, ())))
            if c.name in self.plan.get('open', {}):     # look inside this argument first
                v = self.plan['open'][c.name]
                con, fields = self.ways(dict(ps)[v])[0]
                self.bodies[q] = ('match', [v], [([('con', con, [('var', '_')] * len(fields))], self.bodies[q])])
            FULL = c.name in self.plan.get('full', ())
            try:
                self.law(q)
            except NotImplementedError as e:
                failed.append(f'{c.name} ({e})')
        for n in self.plan.get('end', ()):
            put(n)
        left = [n for n in hand if n not in used]
        if failed or left:
            sys.stderr.write(f'by hand: {", ".join(failed)}\nunused: {", ".join(left)}\n')
        return self.plan['head'].strip('\n') + '\n\n' + '\n\n'.join(self.out) + '\n'

    def numbers(self, b, todo):
        """Marks the numbers of an old body that the new file computes, in the order of the plan."""
        def f(e):
            if todo and e == ('lit', todo[0][0]):
                n, args, fun, law = todo.pop(0)
                return ('num', n, [self.qualify(parse(a)) for a in args], fun, law)
            return e
        if b[0] == 'let':
            return ('let', b[1], walk(b[2], f), self.numbers(b[3], todo))
        if b[0] == 'match':
            return ('match', b[1], [(ps, self.numbers(x, todo)) for ps, x in b[2]])
        return walk(b, f)

    def qualify_body(self, b):
        if b[0] == 'let':
            return ('let', b[1], self.qualify(b[2]), self.qualify_body(b[3]))
        if b[0] == 'match':
            return ('match', b[1], [(ps, self.qualify_body(x)) for ps, x in b[2]])
        return self.qualify(b)


def low_pat(p):
    if p[0] == 'lit':
        return int(p[1][:-1]), None
    if p[0] == 'succ':
        n, r = low_pat(p[2])
        return n + p[1], r
    return 0, p


def nat_expr(n, rest):
    if rest is None:
        return ('lit', f'{n}n')
    return rest if n == 0 else ('succ', n, rest)


if __name__ == '__main__':
    sys.setrecursionlimit(20000)
    sys.stdout.write(Same(runpy.run_path(str(HERE / sys.argv[1]))['plan']).run())
