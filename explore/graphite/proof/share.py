"""Writes share.src: the sums of one press that gets its coal from a sorter.
It looks for the certificates of Timing.lin itself, the kernel checks them.

  python3 explore/graphite/proof/share.py > explore/graphite/proof/share.src
"""
import itertools
import re

OUT = []


def put(s=''):
    OUT.append(s)


def coef(s, bodies={}):
    toks = re.findall(r'\d+|[A-Za-z_]\w*|[()+]', s)
    pos = 0

    def summ():
        nonlocal pos
        e = fact()
        while pos < len(toks) and toks[pos] == '+':
            pos += 1
            f = fact()
            e = {x: e.get(x, 0) + f.get(x, 0) for x in {*e, *f}}
        return e

    def fact():
        nonlocal pos
        t = toks[pos]
        pos += 1
        if t.isdigit():
            if pos < len(toks) and toks[pos] not in '+)':
                return {x: int(t) * v for x, v in fact().items()}
            return {'': int(t)}
        if t == '(':
            e = summ()
            pos += 1
            return e
        return {t: 1}
    return summ()


def sides(s):
    a, b = s.split('<=')
    a, b = coef(a), coef(b)
    return {x: b.get(x, 0) - a.get(x, 0) for x in {*a, *b}}


def lin(goal, facts):
    """@lin{..} for the goal from some of the facts [(statement, proof)]."""
    g = sides(goal)
    fs = [sides(s) for s, _ in facts]
    n = len(facts)
    for total in range(0, 7):
        for pick in itertools.combinations_with_replacement(range(n), total):
            room = dict(g)
            for i in pick:
                for x, v in fs[i].items():
                    room[x] = room.get(x, 0) - v
            if all(v >= 0 for v in room.values()):
                return '@lin{' + ' | '.join([goal] + [f'{facts[i][0]} : {facts[i][1]}' for i in pick]) + '}'
    raise SystemExit(f'no proof of {goal} from {facts}')


A = {0: '0', 1: '(k + 0)', 2: '(k + (k + 0))', 3: '(k + (k + (k + 0)))', 4: '(k + (k + (k + (k + bk))))'}
S = {0: '0', 1: '(k + 0)', 2: '(k + (k + rk))'}
PA = {0: '0n', 1: '1n', 2: '2n', 3: '3n', 4: '4n+b'}
PS = {0: '0n', 1: '1n', 2: '2n+r'}


def due(a, s, v):
    """What Due says for a coal in the press and s on the way, in the terms of v."""
    d, e, q, w, f = v['d'], v['e'], v['q'], v['w'], v['f']
    if s == 0 or a == 4:
        return []
    left = f'({w} + {f})' if a >= 2 else f
    if a in (1, 3):
        return [f'{d} + ({e} + 13({q})) <= 120k + {left}']
    r = [f'{d} + ({e} + 13({q})) <= 71k + {left}']
    if s == 2:
        r.append(f'{d} + ({e} + (13({q}) + 26k)) <= 120k + {left}')
    return r


def cap(a, d, u):
    return f'{d} <= 120k + {u}' if a >= 2 else f'{d} <= 120k'


OLD = dict(d='d', e='ek', q='qk', w='wk', f='fk')


def tup(xs):
    return 'Unit{}' if not xs else xs[0] if len(xs) == 1 else f'({xs[0]}, {xs[1]})'


def cases(name, args, extra, hyp, goal, old, new, facts, only=lambda a, s: True, swap=None, end=None):
    """A lemma by cases of a and s. old, new: (a, s) -> statements; facts: more of them, by case."""
    put(f'def {name}(a: Nat, s: Nat, {args}{extra}h: {hyp}) -> {goal}:')
    put('  match a s:')
    for a in range(5):
        for s in ((0, 1, 2) if a < 4 else (None,)):
            put(f'    case {PA[a]} {PS[s] if s is not None else "s"}:')
            o = old(a, s or 0)
            n = new(a, s or 0)
            fs = facts(a, s or 0)
            if len(o) == 1:
                put(f'      +x1 = {{h : @le{{{o[0]}}}}}')
            elif o:
                put('      (x_, y_) = h')
                put(f'      +x1 = {{x_ : @le{{{o[0]}}}}}')
                put(f'      +x2 = {{y_ : @le{{{o[1]}}}}}')
            have = [*zip(o, ('x1', 'x2')), *fs]
            put('      ' + tup([lin(g, have) for g in n]))
    put()


put('''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressSums.bend as S
import ./Timing.bend as T

# The sums behind one press of two that share a coal belt through a sorter, without
# the machine. Written by explore/graphite/proof/share.py and pre.py.
#
# k is one working tick, in a unit that makes everything whole. One coal is 45
# ticks of work, a craft 90.
#   a: coal in the press. s: coal on its way that will be for this press.
#   q: 1 if the first coal on the way is for the other press, else 0. They take turns.
#   h: 1 if the next coal to arrive will be for this press, else 0.
#   left: ticks the craft has to go at most (90 if there is no craft).
#   e: visits of the belt until its lead item gets in, at most; 13 for the whole belt.
#   d: how far the work is behind what is asked for.
#   g: what the supply still owes both, twice as much a tick as one press asks; at most one coal.
#   u, f: 1 if the press, the belt still has its turn in this tick, else 0.
# As in PressSums: the work lags at most what is in the print and still owed (Line),
# and before the press runs dry, the coal it waits for comes in time (Due). So d
# never gets above 120 ticks (Cap).

#: ak = Nat.mul(a, k)
#: bk = Nat.mul(b, k)
#: rk = Nat.mul(r, k)
#: sk = Nat.mul(s, k)
#: wk = Nat.mul(left, k)
#: ck = Nat.mul(c, k)
#: ek = Nat.mul(e, k)
#: ik = Nat.mul(i, k)
#: qk = Nat.mul(q, k)
#: hk = Nat.mul(h, k)
#: uk = Nat.mul(u, k)
#: fk = Nat.mul(f, k)
#: s2k = Nat.mul(s2, k)
#: h2k = Nat.mul(h2, k)
#: r2k = Nat.mul(r2, k)
''')

put('def Line(+k: Nat, +g: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat) -> Data:')
put('  @le{2d + 180k <= 90(ak + sk) + (2wk + (g + 45hk))}\n')
put('def Cap(a: Nat, +k: Nat, +u: Nat, +d: Nat) -> Data:\n  match a:')
for a in ('0n', '1n', '2n+b'):
    put(f'    case {a}:\n      @le{{{cap(2 if "+" in a else 0, "d", "uk")}}}')
put()
put('def Due(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat) -> Data:\n  match a s:')
for a in range(5):
    for s in ((0, 1, 2) if a < 4 else (None,)):
        put(f'    case {PA[a]} {PS[s] if s is not None else "s"}:')
        x = [f'@le{{{t}}}' for t in due(a, s or 0, OLD)]
        put('      ' + ('Unit' if not x else x[0] if len(x) == 1 else f'M.Both({x[0]}, {x[1]})'))
put('''
# e, q and h are small.
def Tail(+q: Nat, +h: Nat, +e: Nat) -> Data:
  M.Both(M.Both(T.Le(1n, e), T.Le(e, 13n)), M.Both(T.Le(q, 1n), T.Le(h, 1n)))

def Share(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat) -> Data:
  M.Both(M.Both(S.Rest(a, left), T.Le(1n, left)), M.Both(M.Both(Line(k, g, h, s, a, left, d), Cap(a, k, u, d)), M.Both(Due(a, s, k, q, e, left, f, d), Tail(q, h, e))))

# ---- Small steps ----

def halve(+x: Nat, +y: Nat, +h: @le{2x <= 2y}) -> @le{x <= y}:
  halve_if(x, y, h, A.le_or_gt(x, y))
''')
i = OUT.index(OUT[-1])
OUT[i] = OUT[i].replace('def halve(', '''def halve_if(+x: Nat, +y: Nat, +h: @le{2x <= 2y}, or: {Nat.is_le(x, y) == True{} : Bool} | {Nat.is_lt(y, x) == True{} : Bool}) -> @le{x <= y}:
  match or:
    case Inl{e}:
      e
    case Inr{e}:
      +gt = {A.succ_le_of_lt(y, x, e) : T.Le(1n+y, x)}
      Empty.absurd(@le{x <= y}, M.clash(@lin{1 <= 0 | 1 + y <= x : gt | 1 + y <= x : gt | 2x <= 2y : h}))

def halve(''')

put('''def k_e(+k: Nat, +e: Nat, +h: T.Le(1n, e)) -> @le{1k <= ek}:
  A.mul_le_mul_r(1n, e, k, h)

def e_13(+k: Nat, +e: Nat, +h: T.Le(e, 13n)) -> @le{ek <= 13k}:
  A.mul_le_mul_r(e, 13n, k, h)

def few_k(+k: Nat, +u: Nat, +h: T.Le(u, 1n)) -> @le{uk <= 1k}:
  A.mul_le_mul_r(u, 1n, k, h)

def q_13(+k: Nat, +q: Nat, +h: T.Le(q, 1n)) -> @le{13qk <= 13k}:
  A.mul_le_mul_l(13n, Nat.mul(q, k), k, @lin{qk <= k | qk <= 1k : few_k(k, q, h)})

def h_45(+k: Nat, +h: Nat, +le: T.Le(h, 1n)) -> @le{45hk <= 45k}:
  A.mul_le_mul_l(45n, Nat.mul(h, k), k, @lin{hk <= k | hk <= 1k : few_k(k, h, le)})
''')

# The bounds that come with every lemma, as facts for lin.
Kargs = '+k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat, '
E1, E13, Q13 = ('1k <= ek', 'e1'), ('ek <= 13k', 'e13'), ('13qk <= 13k', 'q13')
W90 = ('90k <= wk', 'w90')

# The lead coal comes a step closer.
put('# ---- The belt\'s turn ----\n')
v = dict(OLD, e='(k + ik)', f='(k + 0)')
n = dict(OLD, e='ik', f='0')
cases('due_slide', '+k: Nat, +q: Nat, +i: Nat, +left: Nat, +d: Nat, ', '', 'Due(a, s, k, q, 1n+i, left, 1n, d)', 'Due(a, s, k, q, i, left, 0n, d)',
      lambda a, s: due(a, s, v), lambda a, s: due(a, s, n), lambda a, s: [])


def caps(a, u='uk'):
    return [(cap(a, 'd', u), 'cap')]


# Coal gets in. The case a is the coal before it.
def give(name, qold, qnew, same, note):
    """same: the coal on the way that is for this press stays the same number."""
    put(note)
    olds = dict(OLD, q=qold[1])
    news = dict(OLD, e='13k', q=qnew[1], f='0')

    def old(a, s):
        return due(a, s if same else min(s + 1, 2), olds)
    # with one less, two or more on the way were three or more: r is one more there
    def new(a, s):
        return due(a + 1, s, dict(news, w='wk')) if a < 4 else []
    sold = 's' if same else '1n+s'
    put(f'def {name}(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +u: Nat, +f: Nat, +d: Nat, +few: @le{{fk <= 1k}}, +usual: @le{{uk <= 1k}}, +e1: @le{{1k <= ek}}, +q13: @le{{13qk <= 13k}},')
    put(f'  +rest: S.Rest(a, left), +cap: Cap(a, k, u, d), h: Due(a, {sold}, k, {qold[0]}, e, left, f, d)) -> Due(1n+a, s, k, {qnew[0]}, 13n, left, 0n, d):')
    put('  match a s:')
    for a in range(5):
        for s in ((0, 1, 2) if a < 4 else (None,)):
            put(f'    case {PA[a]} {PS[s] if s is not None else "s"}:')
            if s is None:
                put('      Unit{}')
                continue
            o, n = old(a, s), new(a, s)
            if not n:
                put('      Unit{}')
                continue
            if len(o) == 1:
                put(f'      +x1 = {{h : @le{{{o[0]}}}}}')
            elif o:
                put('      (x_, y_) = h')
                put(f'      +x1 = {{x_ : @le{{{o[0]}}}}}')
                put(f'      +x2 = {{y_ : @le{{{o[1]}}}}}')
            have = [*zip(o, ('x1', 'x2')), ('fk <= 1k', 'few'), ('uk <= 1k', 'usual'), E1, Q13, *caps(a)]
            if a < 2:
                have.append(('90k <= wk', 'S.left_least(k, left, rest)'))
            put('      ' + tup([lin(g, have) for g in n]))
    put()


give('due_mine', ('0n', '0'), ('1n', '1k'), False, '# The lead coal was for this press, and the next is for the other.')
give('due_more', ('q', 'qk'), ('q', 'qk'), True, "# The other press is full, so this one gets its coal, and the turn doesn't change.")
give('due_next', ('q', 'qk'), ('q', 'qk'), False, '# The same, with one less on its way.')

put('# The other press got the lead coal: the next is for this one.')
v = dict(OLD, q='1k')
n = dict(OLD, q='0', e='13k', f='0')
cases('due_other', '+k: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat, +few: @le{fk <= 1k}, +e1: @le{1k <= ek}, ', '', 'Due(a, s, k, 1n, e, left, f, d)', 'Due(a, s, k, 0n, 13n, left, 0n, d)',
      lambda a, s: due(a, s, v), lambda a, s: due(a, s, n), lambda a, s: [('fk <= 1k', 'few'), E1])

put('# ---- The press\'s turn ----\n')
put("# A tick of work that doesn't end the craft. x: a + 2.")
v = dict(OLD, w='(k + ck)')
n = dict(OLD, d='v', w='ck')


def on_craft(name, args, dold, dnew, wold, wnew, facts, down, note):
    """The press has 2 + a coal, and down of them go."""
    put(note)
    put(f'def {name}(a: Nat, s: Nat, {args}')
    put('  match a s:')
    o_v, n_v = dict(OLD, d=dold, w=wold), dict(OLD, d=dnew, w=wnew)
    for a in range(5 if down else 3):
        last = 4 if down else 2
        for s in ((0, 1, 2) if a < last else (None,)):
            pa = PA[a] if down else {0: '0n', 1: '1n', 2: '2n+b'}[a]
            put(f'    case {pa} {PS[s] if s is not None else "s"}:')
            if s is None:
                put('      Unit{}')
                continue
            o = due(min(a + 2, 4), s, o_v)
            n = due(a if down else a + 2, s, n_v)
            if not n:
                put('      Unit{}')
                continue
            if dold and len(o) == 1:
                put(f'      +x1 = {{h : @le{{{o[0]}}}}}')
            elif dold and o:
                put('      (x_, y_) = h')
                put(f'      +x1 = {{x_ : @le{{{o[0]}}}}}')
                put(f'      +x2 = {{y_ : @le{{{o[1]}}}}}')
            have = ([*zip(o, ('x1', 'x2'))] if dold else []) + facts
            put('      ' + tup([lin(g, have) for g in n]))
    put()


on_craft('due_work', '+k: Nat, +q: Nat, +e: Nat, +c: Nat, +f: Nat, +d: Nat, +v: Nat, +le: @le{v + 1k <= d}, h: Due(2n+a, s, k, q, e, 1n+c, f, d)) -> Due(2n+a, s, k, q, e, c, f, v):',
         'd', 'v', '(k + ck)', 'ck', [('v + 1k <= d', 'le')], False, "# A tick of work that doesn't end the craft.")
on_craft('due_over', '+k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat, +v: Nat, +le: @le{v + wk <= d}, +low: @le{v <= 120k}, +e13: @le{ek <= 13k}, +q13: @le{13qk <= 13k}, h: Due(2n+a, s, k, q, e, left, f, d)) -> Due(a, s, k, q, e, 90n, f, v):',
         'd', 'v', 'wk', '90k', [('v + wk <= d', 'le'), ('v <= 120k', 'low'), E13, Q13], True, '# The turn that ends the craft: all that was left counts as done.')
put('# Nothing behind: nothing is due.')
n = dict(OLD, d='0')
put('def due_none(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +e13: @le{ek <= 13k}, +q13: @le{13qk <= 13k}) -> Due(a, s, k, q, e, left, f, 0n):')
put('  match a s:')
for a in range(5):
    for s in ((0, 1, 2) if a < 4 else (None,)):
        put(f'    case {PA[a]} {PS[s] if s is not None else "s"}:')
        put('      ' + tup([lin(g, [E13, Q13]) for g in due(a, s or 0, n)]))
put()

put('# ---- The start of a tick ----\n')
put('# What a tick more behind changes, if no coal came or it is for the other press.')
v = dict(OLD, f='0')
n = dict(OLD, d='(d + x)', f='(k + 0)')
HX = ('x <= 1k', 'hx')
cases('due_old', '+k: Nat, +q: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +hx: @le{x <= 1k}, ', '', 'Due(a, s, k, q, e, left, 0n, d)', 'Due(a, s, k, q, e, left, 1n, Nat.add(d, x))',
      lambda a, s: due(a, s, v), lambda a, s: due(a, s, n), lambda a, s: [HX])


put('# One more coal is on its way for this press: with little on its way before, the work isn\'t far behind.')
put('def due_new(a: Nat, s: Nat, +k: Nat, +g: Nat, +q: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +hx: @le{x <= 1k}, +hg: @le{g <= 45k}, +e13: @le{ek <= 13k}, +q13: @le{13qk <= 13k},')
put('  +rest: S.Rest(a, left), +line: Line(k, g, 1n, s, a, left, d), h: Due(a, s, k, q, e, left, 0n, d)) -> Due(a, 1n+s, k, q, e, left, 1n, Nat.add(d, x)):')
put('  match a s:')


def bound(a, s, hh, hfact):
    """A proof that d is at most (a + s + 1 - 2) coals and what is left, from Line."""
    ln = f'2d + 180k <= 90({A[a]} + {S[s]}) + (2wk + (g + 45({hh})))'
    t = 45 * (a + s)
    if a < 2:
        body = f'2(d) <= 2({t + 45}k)'
        fs = [(ln, 'line'), ('g <= 45k', 'hg'), ('wk <= 90k', 'S.left_most(k, left, rest)'), *hfact]
        st, args = f'd <= {t + 45}k', f'd, Nat.mul({t + 45}n, k)'
    else:
        body = f'2(d) <= 2({t - 45}k + wk)'
        fs = [(ln, 'line'), ('g <= 45k', 'hg'), *hfact]
        st, args = f'd <= {t - 45}k + wk', f'd, Nat.add(Nat.mul({t - 45}n, k), Nat.mul(left, k))'
    return st, f'halve({args}, {lin(body, fs)})'


for a in range(5):
    for s in ((0, 1, 2) if a < 4 else (None,)):
        put(f'    case {PA[a]} {PS[s] if s is not None else "s"}:')
        if s is None:
            put('      Unit{}')
            continue
        o, g = due(a, s, v), due(a, min(s + 1, 2), n)
        if len(o) == 1:
            put(f'      +x1 = {{h : @le{{{o[0]}}}}}')
        elif o:
            put('      (x_, y_) = h')
            put(f'      +x1 = {{x_ : @le{{{o[0]}}}}}')
            put(f'      +x2 = {{y_ : @le{{{o[1]}}}}}')
        have = [*zip(o, ('x1', 'x2')), HX, E13, Q13]
        if s == 0:
            st, pr = bound(a, 0, '1k', [])
            put(f'      +b = {{{pr} : @le{{{st}}}}}')
            have.append((st, 'b'))
        put('      ' + tup([lin(t, have) for t in g]))
put()

put('def cap_day(a: Nat, s: Nat, +k: Nat, +g: Nat, +h: Nat, +q: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +hx: @le{x <= 1k}, +hg: @le{g <= 45k}, +h45: @le{45hk <= 45k}, +e1: @le{1k <= ek},')
put('  +rest: S.Rest(a, left), +line: Line(k, g, h, s, a, left, d), +cap: Cap(a, k, 0n, d), t: Due(a, s, k, q, e, left, 0n, d)) -> Cap(a, k, 1n, Nat.add(d, x)):')
put('  match a s:')
for a in range(3):
    for s in ((0, 1, 2) if a < 2 else (None,)):
        put(f'    case {["0n", "1n", "2n+b"][a]} {PS[s] if s is not None else "s"}:')
        goal = f'(d + x) <= 120k' if a < 2 else '(d + x) <= 120k + (k + 0)'
        if s is None:
            put('      ' + lin(goal, [('d <= 120k + 0', 'cap'), HX]))
            continue
        o = due(a, s, v)
        if len(o) == 1:
            put(f'      +x1 = {{t : @le{{{o[0]}}}}}')
        elif o:
            put('      (x_, y_) = t')
            put(f'      +x1 = {{x_ : @le{{{o[0]}}}}}')
        have = [*zip(o, ('x1', 'x2')), HX, E1]
        if s == 0:
            st, pr = bound(a, 0, 'hk', [('45hk <= 45k', 'h45')])
            put(f'      +b = {{{pr} : @le{{{st}}}}}')
            have.append((st, 'b'))
        put('      ' + lin(goal, have))
put()
put('def due_same(a: Nat, z: Nat, +r: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat, h: Due(a, 2n+z, k, q, e, left, f, d)) -> Due(a, 2n+r, k, q, e, left, f, d):')
put('  match a:')
for a in PA.values():
    put(f'    case {a}:\n      {"Unit{}" if "b" in a else "h"}')
put()
put(open(__file__.replace('.py', '_laws.src')).read())
print('\n'.join(OUT))
