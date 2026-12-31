"""Writes model/SwapStep.bend: a swap of two neighbours in the numbering commutes with every function of a tick.

  python3 explore/rename/make.py > model/SwapStep.bend

For each function f of Blocks.bend that sees a block number: same_f: f(e args) == e(f(args)), where e_X swaps the numbers
in a value of type X, and keep_f: the list of cells still has both places afterwards. The proof follows the function's
cases (explore/recipe/same.py does the walking). The laws in hand.bend are written by hand.
Block numbers get the type Ix here, to tell them from other numbers; it is printed as Nat.
"""
import re, sys
from pathlib import Path
HERE = Path(__file__).parent; ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / 'explore/recipe'))
sys.dont_write_bytecode = True
import same as SM
from same import Same, bare, split_type, parse
from bend import Reader, read_def, show, tokens, walk
from chunks import chunks

# ---- Which numbers are block numbers ----
NAMES = {'me', 'to', 'from', 'back', 'entry', 'front', 'skip'}
MORE = {'plain': 'i', 'put': 'i', 'update': 'i', 'requeue': 'i', 'settle': 'i', 'visit': 'i', 'pour_out': 'i', 'hauling': 'i', 'haul': 'i',
        'is_place': 'ak', 'is_at': 'ak', 'is_some': 'm', 'or0': 'm', 'part_at': 'i', 'cell_at': 'i', 'kept': 'ab'}
NOT = set()
RES = {'pick4', 'index_of', 'target', 'or0', 'skip_if'}
FIELDS = {'Way': 'to', 'Four': 'e n w s', 'Track': 'front', 'Stack': 'front', 'Partner': 'to', 'From': 'index', 'Work': 'done todo', 'Offer': 'skip',
          'Found': 'to', 'Stat': 'to', 'Lane': 'me front', 'Feed': 'entry back', 'State': 'order'}
LISTS = {('finish', 'order')}
ix = lambda t: re.sub(r'\bNat\b', 'Ix', t)

def marked(text):
    out = []
    for c in chunks(text):
        t = c.text
        if c.kind == 'type':
            for con, fs in FIELDS.items():
                m = re.search(r'^  ' + con + r'\{(.*?)\}', t, re.M | re.S)
                if m:
                    body = m[1]
                    for f in fs.split():
                        body, n = re.subn(r'(?<![\w.])(' + f + r': )([^:]*?)(?=,\s*\w+: |$)', lambda q: q[1] + ix(q[2]), body, flags=re.S)
                        assert n == 1, (con, f, body)
                    t = t[:m.start(1)] + body + t[m.end(1):]
        if c.kind == 'def' and '(' in t:
            from bend import header_end
            e = header_end(t); head = t[:e]
            i = head.index('('); d = 0
            for j in range(i, len(head)):
                d += {'(': 1, ')': -1}.get(head[j], 0)
                if d == 0: break
            ps = head[i:j]
            for f in NAMES | set(MORE.get(c.name, '')):
                if (c.name, f) in NOT: continue
                ps = re.sub(r'(?<![\w.])(' + f + r': )(Nat|Maybe<&2, Nat>)(?=[,)]|$)', lambda q: q[1] + ix(q[2]), ps)
            for n, f in LISTS:
                if n == c.name: ps = re.sub(r'(?<![\w.])(' + f + r': )(\+List<Nat>)', lambda q: q[1] + ix(q[2]), ps)
            res = head[j:]
            if c.name in RES: res = ix(res)
            t = head[:i] + ps + res + t[e:]
        out.append((c.notes + '\n' if c.notes else '') + t)
    return '\n\n'.join(out) + '\n'

HYP = {'B.Work', 'Maybe<&2, B.Work>', 'B.Moved', 'B.Passed', 'B.Sent', 'Maybe<&2, B.Sent>', 'B.Fill', 'B.Pour', 'List<B.Cell>', 'List<B.Part>', 'B.State', 'B.After', 'B.Live', 'B.Plant'}
CELLS = HYP - {'List<B.Part>', 'B.Plant'}
CLOSED = 'found or_try tray_done poured first_if ins or0 onward first3 only'.split()
SKIP = set(CLOSED) - {'only'}

class Swap(Same):
    def __init__(self):
        text = marked((ROOT / 'model/Blocks.bend').read_text())
        tmp = ROOT / 'explore/rename/.blocks'; tmp.write_text(text)
        self.vis = None
        taint = {}
        plan = dict(alias_old='B', alias_new='B', imports_types={'Game': 'model/Game.bend', 'M': 'model/Machine.bend', 'P': 'model/Ports.bend', 'Rate': 'model/Rate.bend', 'B': 'explore/rename/.blocks'},
                    old='explore/rename/.blocks', new='explore/rename/.blocks', last='step', types={}, adapt={}, cons={}, also_changed={
                        'M.wake': 'def f(woke: Bool, i: Ix, todo: +List<Ix>) -> +List<Ix>:', 'M.swap': 'def f(todo: +List<Ix>) -> +List<Ix>:'})
        Same.__init__(self, plan); tmp.unlink()
        # tainted types: those that hold a block number
        bad = {'Ix'}
        while True:
            more = {t for t, cs in self.types.items() if t not in bad and any(self.has(ft, bad) for _, fs in cs for _, ft in fs)}
            if not more: break
            bad |= more
        bad |= {'B.Work', 'B.Cell', 'B.Part'}; self.bad = bad
        self.hyp = {}

    def has(self, t, bad): return any(x in bad for x in re.findall(r'[A-Za-z][\w.]*', t))
    def tainted(self, t): return self.has(t, self.bad)
    def new_type(self, t): return t

    def emb_name(self, t):
        t = bare(t)
        if t == 'Ix': return 'Sw.no'
        if t == 'Maybe<&2, Ix>': return 'eM_Nat'
        if t == 'List<Ix>': return 'eL_Nat'
        return Same.emb_name(self, t)

    def emb(self, t, e):
        if not self.tainted(t): return e
        self.need(t)
        return ('call', self.emb_name(t), [('var', 'z'), e])

    def need(self, t):
        t = bare(t)
        n = self.emb_name(t)
        if n in self.embs or t == 'Ix': return
        self.embs[n] = t
        k, inner = split_type(t)
        if inner:
            self.need(inner); i = self.emb_name(inner)
            if k == 'List' and inner in ('B.Cell', 'B.Part'):
                s = inner[2:]
                self.out.append(f'def each_{s}(+z: Nat, xs: +{t}) -> +{t}:\n  match xs:\n    case Nil{{}}:\n      Nil{{}}\n    case Con{{x, r}}:\n      {i}(z, x) <> each_{s}(z, r)')
                self.out.append(f'# The places too.\ndef {n}(+z: Nat, xs: +{t}) -> +{t}:\n  Sw.at(z, {inner}, each_{s}(z, xs))')
                self.out.append(f'def each_fits_{s}(z: Nat, +y: Nat, xs: +{t}) -> {{Sw.fits(z, {inner}, each_{s}(y, xs)) == Sw.fits(z, {inner}, xs) : Bool}}:\n  match z xs:\n    case 0n Nil{{}}:\n      {{==}}\n    case 0n Con{{a, Nil{{}}}}:\n      {{==}}\n    case 0n Con{{a, Con{{b, r}}}}:\n      {{==}}\n    case 1n+z Nil{{}}:\n      {{==}}\n    case 1n+z Con{{a, r}}:\n      each_fits_{s}(z, y, r)')
            elif k == 'List':
                self.out.append(f'def {n}(+z: Nat, xs: +{t}) -> +{t}:\n  match xs:\n    case Nil{{}}:\n      Nil{{}}\n    case Con{{x, r}}:\n      {i}(z, x) <> {n}(z, r)')
            else:
                self.out.append(f'def {n}(z: Nat, x: {t}) -> {t}:\n  match x:\n    case None{{}}:\n      None{{}}\n    case Some{{y}}:\n      Some{{{i}(z, y)}}')
            return
        rows = []
        for c, fields in self.types[k]:
            for _, ft in fields: self.tainted(ft) and self.need(ft)
            args = {f: self.emb(ft, ('var', f)) for f, ft in fields}
            if c == 'B.Held':
                args['from'] = ('call', 'giver', [('var', 'z'), ('var', 'item'), ('var', 'from')])
                pat = ', '.join('+item' if f == 'item' else f for f, _ in fields)
            else: pat = ', '.join(f for f, _ in fields)
            rows.append(f'    case {c}{{{pat}}}:\n      {show(("con", c, [args[f] for f, _ in fields]))}')
        self.out.append(f'def {n}(+z: Nat, x: {t}) -> {t}:\n  match x:\n' + '\n'.join(rows))

    # ---- hypotheses ----
    def hyped(self, t): return bare(t) in HYP
    def fits_name(self, t): return 'fits' + Same.emb_name(self, t)[1:]
    def prove(self, e, types):
        """A proof that the cells (or parts) in e have both places."""
        k = e[0]
        if k == 'var': return self.hyp[e[1]]
        if k == 'con':
            if e[1] == 'None': return '{==}'
            if e[1] == 'Some': return self.prove(e[2][0], types)
            fs = next(cs for t, cs in self.types.items() for x, cs in cs if x == e[1])
            for (f, ft), a in zip(fs, e[2]):
                if self.hyped(ft) and bare(ft) != 'B.Plant': return self.prove(a, types)
        if k == 'call':
            f, args = e[1], e[2]
            if f == 'List.set':
                xs, i, v = [a for a in args if a[0] != 'type']
                return f'Sw.set_fits(z, B.Cell, {show(xs)}, {show(i)}, {show(v)}, {self.prove(xs, types)})'
            ps, res = self.defs[f]
            hs = [self.prove(a, types) for (p, t), a in zip(ps, args) if bare(t) in CELLS]
            return f'keep_{f.split(".", 1)[1]}({", ".join(["z"] + [show(a) for a in args] + hs)})'
        raise NotImplementedError('fits ' + show(e))

    def knows(self, me):
        if me[0] == 'con' and me[1] == 'Some': return lambda parts: f'known_some(List.get(&2, B.Part, {parts}, {show(me[2][0])}), {show(me[2][0])})'
        return lambda parts: f'known_at({parts}, {show(me)})'

    def law_call(self, f, args, types):
        n = f.split('.', 1)[1]; ps, _ = self.defs[f]
        if n == 'onward': return f'onward_some(z, {", ".join(map(show, args))}, {show(self.now["part"][2][0])}, kn)'
        extra = [self.prove(a, types) for (p, t), a in zip(ps, args) if self.hyped(t)]
        if n in ('accepts', 'hand'):
            pos = {p: a for (p, _), a in zip(ps, args)}
            extra.append(self.knows(pos['me'])(show(pos['parts'])))
        return f'same_{n}({", ".join(["z"] + [show(a) for a in args] + extra)})'

    def is_ix(self, a, types):
        return a[0] == 'var' and bare(types.get(a[1], '')) == 'Ix'

    def translate(self, e, types):
        k = e[0]
        if k == 'con' and e[1] == 'B.Held':
            fs = next(cs for t, cs in self.types.items() for x, cs in cs if x == 'B.Held')
            args = [self.translate(a, types) for a in e[2]]
            fr = e[2][1]
            if fr[0] == 'var': args[1] = ('call', 'giver', [('var', 'z'), args[0], fr])
            return ('con', e[1], args)
        if k == 'con': return ('con', e[1], [self.translate(a, types) for a in e[2]])
        if k == 'type': return e
        if k == 'ann': return (k, self.translate(e[1], types), e[2])
        if k == 'call':
            f = e[1]; args = [self.translate(a, types) for a in e[2]]
            if f == 'Nat.is_eq' and all(self.is_ix(a, types) for a in e[2]):
                return ('tc', show(e), e, ('call', f, args), 'Bool', f'Sw.eq_no(z, {", ".join(map(show, e[2]))})')
            if f.startswith('List.') and any(a[0] == 'type' and self.tainted(a[1]) for a in e[2]):
                t = bare(next(a[1] for a in e[2] if a[0] == 'type' and self.tainted(a[1])))
                real = [a for a in e[2] if a[0] != 'type']
                res = {'List.set': f'+List<{t}>', 'List.get': f'Maybe<&2, {t}>', 'List.append': f'+List<{t}>', 'List.length': 'Nat'}[f]
                if f == 'List.length' and t == 'B.Partner': law = f'len_Partner(z, {show(real[0])})'
                elif t in ('B.Cell', 'B.Part'):
                    law = {'List.set': 'set', 'List.get': 'get', 'List.length': 'len'}[f] + '_' + t[2:]
                    self.need(f'List<{t}>'); self.tainted(res) and self.need(res)
                    h = [] if f == 'List.length' else [self.prove(real[0], types)]
                    law = f'{law}({", ".join(["z"] + [show(a) for a in real] + h)})'
                    self.basic(t)
                else: raise NotImplementedError('list ' + show(e))
                return ('tc', show(e), e, ('call', f, args), res, law)
            if f == 'List.reverse.go' and any(self.tainted(types.get(a[1], '')) for a in e[2] if a[0] == 'var'):
                self.need('List<Ix>')
                return ('tc', show(e), e, ('call', f, args), '+List<Ix>', f'rev_Nat(z, {show(e[2][2])}, {show(e[2][3])})')
            if f == 'B.hub': args[1] = ('call', 'giver', [('var', 'z'), args[0], e[2][1]])
            if f in self.changed:
                ps, res = self.defs[f]
                law = self.law_call(f, e[2], types)
                return ('tc', show(e), e, ('call', f, args), res, law)
            return (k, f, args)
        if k in ('var', 'lit', 'raw'): return Same.translate(self, e, types)
        return Same.translate(self, e, types)

    def basic(self, t):
        s = t[2:]
        if 'get_' + s in self.embs: return
        self.embs['get_' + s] = t
        T, e, m, L = t, f'e_{s}(z, ', f'eM_{s}', f'eL_{s}(z, xs)'
        self.need(f'Maybe<&2, {t}>')
        self.out.append(f'''def each_get_{s}(+z: Nat, xs: +List<{T}>, k: Nat) -> {{List.get(&2, {T}, each_{s}(z, xs), k) == {m}(z, List.get(&2, {T}, xs, k)) : Maybe<&2, {T}>}}:
  match xs k:
    case Nil{{}} 0n:
      {{==}}
    case Nil{{}} 1n+k:
      {{==}}
    case Con{{x, r}} 0n:
      {{==}}
    case Con{{x, r}} 1n+k:
      each_get_{s}(z, r, k)

def get_{s}(+z: Nat, +xs: +List<{T}>, +k: Nat, +h: M.Yes(Sw.fits(z, {T}, xs))) -> {{List.get(&2, {T}, {L}, Sw.no(z, k)) == {m}(z, List.get(&2, {T}, xs, k)) : Maybe<&2, {T}>}}:
  Equal.trans(Maybe<&2, {T}>, List.get(&2, {T}, {L}, Sw.no(z, k)), List.get(&2, {T}, each_{s}(z, xs), k), {m}(z, List.get(&2, {T}, xs, k)),
    Sw.get_at(z, {T}, each_{s}(z, xs), k, %Equal.sym(Bool, Sw.fits(z, {T}, each_{s}(z, xs)), Sw.fits(z, {T}, xs), each_fits_{s}(z, z, xs)) : M.Yes(_)
      h), each_get_{s}(z, xs, k))

def each_len_{s}(+z: Nat, xs: +List<{T}>) -> {{List.length(&2, {T}, each_{s}(z, xs)) == List.length(&2, {T}, xs) : Nat}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{x, +r}}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, {T}, each_{s}(z, r)), List.length(&2, {T}, r), each_len_{s}(z, r))

def len_{s}(+z: Nat, +xs: +List<{T}>) -> {{List.length(&2, {T}, {L}) == List.length(&2, {T}, xs) : Nat}}:
  Equal.trans(Nat, List.length(&2, {T}, {L}), List.length(&2, {T}, each_{s}(z, xs)), List.length(&2, {T}, xs), Sw.len_at(z, {T}, each_{s}(z, xs)), each_len_{s}(z, xs))''')
        if s == 'Cell':
            self.out.append(f'''def each_set_{s}(+z: Nat, xs: +List<{T}>, k: Nat, +v: {T}) -> {{List.set(&2, {T}, each_{s}(z, xs), k, {e}v)) == each_{s}(z, List.set(&2, {T}, xs, k, v)) : +List<{T}>}}:
  match xs k:
    case Nil{{}} 0n:
      {{==}}
    case Nil{{}} 1n+k:
      {{==}}
    case Con{{x, r}} 0n:
      {{==}}
    case Con{{+x, +r}} 1n++k:
      Equal.cong(+List<{T}>, +List<{T}>, t => {e}x) <> t, List.set(&2, {T}, each_{s}(z, r), k, {e}v)), each_{s}(z, List.set(&2, {T}, r, k, v)), each_set_{s}(z, r, k, v))

def set_{s}(+z: Nat, +xs: +List<{T}>, +k: Nat, +v: {T}, +h: M.Yes(Sw.fits(z, {T}, xs))) -> {{List.set(&2, {T}, {L}, Sw.no(z, k), {e}v)) == eL_{s}(z, List.set(&2, {T}, xs, k, v)) : +List<{T}>}}:
  Equal.trans(+List<{T}>, List.set(&2, {T}, {L}, Sw.no(z, k), {e}v)), Sw.at(z, {T}, List.set(&2, {T}, each_{s}(z, xs), k, {e}v))), eL_{s}(z, List.set(&2, {T}, xs, k, v)),
    Sw.set_at(z, {T}, each_{s}(z, xs), k, {e}v), %Equal.sym(Bool, Sw.fits(z, {T}, each_{s}(z, xs)), Sw.fits(z, {T}, xs), each_fits_{s}(z, z, xs)) : M.Yes(_)
      h),
    Equal.cong(+List<{T}>, +List<{T}>, t => Sw.at(z, {T}, t), List.set(&2, {T}, each_{s}(z, xs), k, {e}v)), each_{s}(z, List.set(&2, {T}, xs, k, v)), each_set_{s}(z, xs, k, v)))''')

    # the hypothesis of a value goes to its part
    def cases(self, subj, rows, types, env, make, pad):
        return Same.cases(self, subj, rows, types, env, make, pad)
    def split_ways(self, t, rows, at, v):
        self.parent = (v, t)
        return Same.split_ways(self, t, rows, at, v)
    def fresh(self, base):
        n = Same.fresh(self, base)
        v = self.parent[0]
        if v in self.hyp: self.hyp[n] = self.hyp[v]
        return n

    def head(self, f, keep=False):
        ps, res = self.defs[f]; n = f.split('.', 1)[1]
        args = [self.emb(t, ('var', p)) for p, t in ps]
        if n == 'hub': args[1] = ('call', 'giver', [('var', 'z'), ('var', 'held'), ('var', 'from')])
        old = ('call', f, [('var', p) for p, _ in ps])
        hs = [(p, t) for p, t in ps if self.hyped(t) and (not keep or bare(t) in CELLS)]
        self.hyp = {p: 'h_' + p for p, _ in hs}
        pars = ['+z: Nat'] + [f'+{p}: {t}' for p, t in ps] + [f'+h_{p}: M.Yes({self.fits_name(t)}(z, {p}))' for p, t in hs]
        if keep: return f'def keep_{n}({", ".join(pars)}) -> M.Yes({self.fits_name(res)}(z, {show(old)})):'
        if n in ('accepts', 'hand'): pars.append('+kn: M.Yes(known(part, me))')
        return f'def same_{n}({", ".join(pars)}) -> {{{show(("call", f, args))} == {show(self.emb(res, old))} : {res}}}:'

    def law(self, f):
        Same.law(self, f)
        ps, res = self.defs[f]
        if bare(res) not in CELLS: return
        self.count = 0; self.now, self.stack = {p: ('var', p) for p, _ in ps}, []
        h = self.head(f, True)
        self.out.append(h + '\n' + self.tree(self.bodies[f], dict(ps), {}, lambda e, types, env, pad: pad + self.prove(e, types), '  '))

    def run(self):
        hand = {c.name: c for c in chunks((HERE / 'hand.bend').read_text())}
        items, on = [], False
        cut = False
        for c in self.items:
            if c.name == 'plain': on = True
            if c.name == 'is_belt': cut = True
            if c.name == 'after': cut = False
            if on and not cut: items.append(c)
        for c in self.items:
            name, ps, res, b = read_def(c.text); q = 'B.' + name
            self.defs[q] = ([(p, self.fix_type(t)) for p, t in ps], self.fix_type(res)); self.bodies[q] = b
        for c in items:
            q = 'B.' + c.name; ps, res = self.defs[q]
            if any(self.tainted(t) for _, t in ps) or self.tainted(res): self.changed.add(q)
        used, failed = set(), []
        # hand laws stand where they are needed: '# before f' in their notes, or in place of same_f
        first = [n for n, c in hand.items() if '# first' in c.notes]
        before = {}
        for n, c in hand.items():
            m = re.search(r'# before (\w+)', c.notes)
            if m: before.setdefault(m[1], []).append(n)
        def put(n):
            used.add(n); c = hand[n]
            for t in re.findall(r'# needs (.*)', c.notes):
                for x in t.split(';'): self.need(x.strip())
            notes = '\n'.join(l for l in c.notes.split('\n') if not re.match(r'# (first|before|needs)', l)).strip()
            self.out.append((notes + '\n' if notes else '') + c.text)
        for n in first: put(n)
        for t in ['Maybe<&2, Ix>', 'List<B.Cell>', 'List<B.Part>']: self.need(t)
        self.basic('B.Cell'); self.basic('B.Part')
        for c in items:
            q = 'B.' + c.name
            if q not in self.changed: continue
            for n in before.get(c.name, ()): put(n)
            if c.name in SKIP: continue
            ps, res = self.defs[q]
            for _, t in ps: '->' not in t and self.tainted(t) and self.need(t)
            self.tainted(res) and self.need(res)
            if 'same_' + c.name in hand:
                put('same_' + c.name)
                if 'keep_' + c.name in hand: put('keep_' + c.name)
                continue
            if '=>' in c.text or any('->' in t for _, t in ps): failed.append(c.name + ' (function)'); continue
            self.bodies[q] = self.qualify_body(self.bodies[q])
            try: self.law(q)
            except (NotImplementedError, KeyError) as e: failed.append(f'{c.name} ({e!r})')
        left = [n for n in hand if n not in used]
        sys.stderr.write(f'by hand: {", ".join(failed)}\nunused: {", ".join(left)}\n')
        text = (HERE / 'head.txt').read_text().strip('\n') + '\n\n' + '\n\n'.join(self.out) + '\n'
        return re.sub(r'\bIx\b', 'Nat', re.sub(r'e_Ix|L_Ix', lambda m: m[0], text))

if __name__ == '__main__':
    sys.setrecursionlimit(20000)
    sys.stdout.write(Swap().run())
