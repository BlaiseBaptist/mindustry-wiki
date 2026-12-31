"""Prints explore/plastoil/join/turns.src: PressOrder's counts for the eight blocks with a turn
of plastanium with its own oil. After explore/plast/proof/turns.py.

  python3 explore/plastoil/join/turns.py > explore/plastoil/join/turns.src
"""
import re
ORD = (0, 1, 2, 6, 8, 4, 5, 7)
NAP = {0: '0n', 1: 'n1', 2: 'n2', 6: 'n3', 8: '0n', 4: '0n', 5: 'm1', 7: 'm3'}
F = {0: 'f0', 1: 'f1', 2: 'f2', 4: 'g0', 5: 'g1'}
ARG = '+n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat'
P = '+todo: +List<Nat>, +done: +List<Nat>, ' + ARG
PR = P.replace('+todo', '+rest')
SMALL = '~(x => small(x))'
RV = 'List.reverse.go(&2, Nat, done, Nil{})'
OPEN = '  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h'
UP = {'had': '+up: {O.rests(new) == 0n : Nat}', 'slept': '+down: {O.rests(new) == 1n : Nat}'}


def eight(todo, done, nap, f):
    return f'Eight({todo}, {done}, {nap[1]}, {nap[2]}, {nap[6]}, {f[0]}, {f[1]}, {f[2]}, {nap[5]}, {nap[7]}, {f[4]}, {f[5]})'


def turn(i, todo, done, nap, f):
    return f'U.Turn({i}n, {todo}, {done}, {nap[i]}, {f[i]})' if i in F else f'O.Once({i}n, {todo}, {done}, {nap[i]})'


def tup(xs):
    t = xs[-1]
    for x in reversed(xs[:-1]):
        t = f'({x}, {t})'
    return t


def both(xs):
    t = xs[-1]
    for x in reversed(xs[:-1]):
        t = f'M.Both({x}, {t})'
    return t


out = [f'''import Base
import ./Arith.bend as A
import ./FluidOne.bend as Q0
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PlastOne.bend as P0
import ./PlastTurns.bend as U
import ./PressOrder.bend as O
import ./Timing.bend as T

# PressOrder for the eight blocks with a turn of plastanium with its own oil (4 by 3):
# 0 the compressor, 1 the belt with titanium, 2 the belt out, 4 the spore press, 5 the belt with
# pods, 6 and 7 the belts outside that feed 1 and 5, 8 what takes the plastanium.
# Block 3, the power node, has none.
# Five and Three are the same fact, as the compressor's half and as the press's half see it.
# Written by explore/plastoil/join/turns.py and pre.py.

def small(+x: Nat) -> Bool:
  Nat.is_lt(x, 9n) && Bool.not(Nat.is_eq(x, 3n))

def Lows(+todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(Or.All({SMALL}, todo), Or.All({SMALL}, done))

def Eight({P}) -> Data:
  {both([turn(i, "todo", "done", NAP, F) for i in ORD] + ["Lows(todo, done)"])}

def low_had(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Lows(i <> rest, done)) -> Lows(rest, i <> done):
  ((a, b), c) = h
  (b, (a, c))

def low_slept(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Lows(i <> rest, done)) -> Lows(M.swap(rest), done):
  ((a, b), c) = h
  (Or.all_swap({SMALL}, rest, b), c)

def low_woke(b: Bool, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +g: M.Yes(small(i)), h: Lows(todo, done)) -> Lows(M.wake(b, i, todo), done):
  match b:
    case True{{}}:
      (a, c) = h
      (Or.all_wake({SMALL}, todo, i, a, g), c)
    case False{{}}:
      h
''']
p = out.append
A8 = 'n1, n2, n3, f0, f1, f2, m1, m3, g0, g1'
CA = '+qz: Q0.St, +cz0: Nat, +cz1: Nat'
CB = '+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat'
FA = '+n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat'
FB = '+n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat'
VA = 'n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1'
VB = 'metal_nap(xc), out_nap(xc), metal_far(xc), hc0, hc1, hc2, n1, n3, f0, f1'
p(f'''# What the other half's state says of its belts' sleep.
def pod_nap(q: Q0.St) -> Nat:
  match q:
    case Q0.St{{a, p, turn, r, low, +n1, n3}}:
      Q0.nap1(r, n1)

def pod_far(q: Q0.St) -> Nat:
  match q:
    case Q0.St{{a, p, turn, r, low, n1, n3}}:
      n3

def metal_nap(x: P0.St) -> Nat:
  match x:
    case P0.St{{a, p, turn, r, low1, +n1, u, low2, n2, n3, sold}}:
      P0.nap1(r, n1)

def out_nap(x: P0.St) -> Nat:
  match x:
    case P0.St{{a, p, turn, r, low1, n1, u, low2, +n2, n3, sold}}:
      P0.nap2(u, n2)

def metal_far(x: P0.St) -> Nat:
  match x:
    case P0.St{{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}}:
      n3

def Five({CA}, +todo: +List<Nat>, +done: +List<Nat>, {FA}) -> Data:
  Eight(todo, done, {VA})

def Three({CB}, +todo: +List<Nat>, +done: +List<Nat>, {FB}) -> Data:
  Eight(todo, done, {VB})
''')


def views(name, i, kind, params, h, args, res, wrapped):
    """The same lemma for one half."""
    if i in (0, 1, 2, 6, 8, None):
        def five(s):
            m = re.match(r'Eight\((.*)\)$', s)
            xs = split(m[1])
            return f'Five(qz, cz0, cz1, {", ".join(xs[:8])})'
        r = five(res)
        p(f'def five_{name}({CA}, {params.replace(ARG, FA)}, h: {five(h)}) ->\n    {wrapped.format(r)}:\n  eight_{name}({args.replace(A8, VA)}, h)\n')
    if i in (4, 5, 7, None):
        def three(s):
            m = re.match(r'Eight\((.*)\)$', s)
            xs = split(m[1])
            return f'Three(xc, hc0, hc1, hc2, {xs[0]}, {xs[1]}, {", ".join(xs[8:])})'
        ren = [('m1', 'n1'), ('m3', 'n3'), ('g0', 'f0'), ('g1', 'f1')]

        def rn(s):
            for a, b in ren:
                s = re.sub(rf'\b{a}\b', b, s)
            return s
        r = three(res)
        n = {4: '0', 5: '1', 7: '3', None: ''}[i]
        nm = re.sub(r'\d$', n, name)
        p(f'def three_{nm}({CB}, {params.replace(ARG, FB)}, h: {rn(three(h))}) ->\n    {rn(wrapped.format(r))}:\n  eight_{name}({args.replace(A8, VB)}, h)\n')


def split(s):
    xs, d, last = [], 0, 0
    for k, c in enumerate(s):
        if c in '({[':
            d += 1
        elif c in ')}]':
            d -= 1
        elif c == ',' and d == 0:
            xs.append(s[last:k].strip())
            last = k + 1
    return xs + [s[last:].strip()]


for kind in ('had', 'slept'):
    for i in ORD:
        if kind == 'slept' and i in (0, 4, 8):
            continue
        nap, f = dict(NAP), dict(F)
        extra = ''
        if i in (1, 2, 5, 6, 7):
            nap[i] = 'new'
            extra = ', +new: Nat, ' + UP[kind]
        if i in F:
            f[i] = '0n'
        todo, done = ('rest', f'{i}n <> done') if kind == 'had' else ('M.swap(rest)', 'done')
        res = eight(todo, done, nap, f)
        wrapped = f'M.Both({{{{{F[i]} == 1n : Nat}}}}, {{}})' if i in F else '{}'
        hyp = eight(f'{i}n <> rest', 'done', NAP, F)
        body = [f'def eight_{kind}{i}({PR}{extra}, h: {hyp}) ->\n    {wrapped.format(res)}:', OPEN]
        why = '{==}' if not extra else 'up' if kind == 'had' else 'down'
        if i in F:
            tys = f'{{{F[i]} == 1n : Nat}}, {turn(i, todo, done, nap, f)}'
            body.append(f'  +both = {{U.turn_{kind}({i}n, rest, done, {NAP[i]}, {nap[i]}, {F[i]}, {why}, h{i}) : M.Both({tys})}}')
        parts = []
        for j in ORD:
            if j == i:
                parts.append(f'T.second({tys}, both)' if i in F else f'O.{kind}({i}n, rest, done, {NAP[i]}, {nap[i]}, h{i}, {why})')
            elif j in F:
                parts.append(f'U.turn_{"by" if kind == "had" else "past"}({i}n, {j}n, rest, done, {NAP[j]}, {F[j]}, {{==}}, h{j})')
            else:
                parts.append(f'O.other_{kind}({i}n, {j}n, rest, done, {NAP[j]}, {{==}}, h{j})')
        parts.append(f'low_{kind}({i}n, rest, done, low)')
        t = tup(parts)
        body.append(f'  (T.first({tys}, both), {t})' if i in F else f'  {t}')
        p('\n'.join(body) + '\n')
        views(f'{kind}{i}', i, kind, PR + extra, hyp, f'rest, done, {A8}' + (f', new, {why}' if extra else ''), res, wrapped)
for i in (1, 2, 5):
    b = f'Nat.is_eq({NAP[i]}, 60n)'
    wk = f'M.wake({b}, {i}n, todo)'
    nap, f = dict(NAP), dict(F)
    nap[i], f[i] = '0n', f'L.count({wk}, {i}n)'
    parts = [f'U.turn_woke({i}n, todo, done, {NAP[i]}, {F[i]}, h{i})' if j == i else
             f'U.turn_still({b}, {i}n, {j}n, todo, done, {NAP[j]}, {F[j]}, {{==}}, h{j})' if j in F else
             f'O.other_woke({b}, {i}n, {j}n, todo, done, {NAP[j]}, {{==}}, h{j})' for j in ORD] + [f'low_woke({b}, {i}n, todo, done, {{==}}, low)']
    res, hyp = eight(wk, 'done', nap, f), eight('todo', 'done', NAP, F)
    p(f'def eight_woke{i}({P}, h: {hyp}) ->\n    {res}:\n{OPEN}\n  {tup(parts)}\n')
    views(f'woke{i}', i, 'woke', P, hyp, f'todo, done, {A8}', res, '{}')
parts = [f'U.turn_again({j}n, done, {NAP[j]}, {F[j]}, h{j})' if j in F else f'O.again({j}n, done, {NAP[j]}, h{j})' for j in ORD] + ['low_again(done, low)']
p(f'''def low_again(+done: +List<Nat>, h: Lows(Nil{{}}, done)) -> Lows({RV}, Nil{{}}):
  (a, b) = h
  (Or.all_reverse({SMALL}, done, Nil{{}}, b, Unit{{}}), Unit{{}})

# The next tick's order.
def eight_again(+done: +List<Nat>, {ARG}, h: {eight("Nil{}", "done", NAP, F)}) ->
    {eight(RV, "Nil{}", NAP, {i: f"L.count({RV}, {i}n)" for i in F})}:
{OPEN}
  {tup(parts)}

def not_small(x: Nat, h: M.Yes(small(9n+x))) -> Empty:
  match x:
    case 0n:
      A.false_true(h)
    case 1n+y:
      A.false_true(h)
''')
L8 = 'abcdijkl'
S8 = '(' * 0 + ' + ('.join(L8) + ')' * 7
SUM = lambda r: re.sub(r'\b([a-l])\b', lambda m: f'L.count({r}, {ORD[L8.index(m[1])]}n)', 'Nat.add(' + ', Nat.add('.join(L8[:7]) + ', ' + L8[7] + ')' * 7)
VARS = ', '.join(f'+{c}: Nat' for c in L8)
for n, c in enumerate(L8):
    g = S8.replace(c, f'(1 + {c})', 1)
    p(f'''def bump{ORD[n]}(+x: Nat, {VARS}, +h: @le{{x <= {S8}}}) -> @le{{1 + x <= {g}}}:
  @lin{{1 + x <= {g} | x <= {S8} : h}}
''')
p(f'''# How many are listed: no more than the eight blocks.
def len_eight(xs: +List<Nat>, +h: Or.All({SMALL}, xs)) -> T.Le(M.len(xs), {SUM("xs")}):
  match xs:
    case Nil{{}}:
      {{==}}''')
for i in ORD:
    p(f'''    case Con{{{i}n, +r}}:
      bump{i}(M.len(r), {", ".join(f"L.count(r, {j}n)" for j in ORD)}, len_eight(r, M.snd(M.Yes(small({i}n)), Or.All({SMALL}, r), h)))''')
for i in ('3n', '9n+x'):
    p(f'''    case Con{{{i}, +r}}:
      Empty.absurd(T.Le(M.len(Con{{{i}, r}}), {SUM("Con{" + i + ", r}")}), {"A.false_true" if i == "3n" else "not_small"}({"" if i == "3n" else "x, "}M.fst(M.Yes(small({i})), Or.All({SMALL}, r), h)))''')
p(f'''
def sum_eight(+x: Nat, {VARS}, +h: @le{{x <= {S8}}}, {", ".join(f"+p{c}: @le{{{c} <= 1}}" for c in L8)}) -> @le{{x <= 8}}:
  @lin{{x <= 8 | x <= {S8} : h | {" | ".join(f"{c} <= 1 : p{c}" for c in L8)}}}

def eight_len({P}, h: {eight("todo", "done", NAP, F)}) -> T.Le(M.len(todo), 8n):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, (low, l2))))))))) = h
  sum_eight(M.len(todo), {", ".join(f"L.count(todo, {j}n)" for j in ORD)}, len_eight(todo, low), {", ".join(f"U.most({j}n, todo, done, {NAP[j]}, " + (f"U.turn_once({j}n, todo, done, {NAP[j]}, {F[j]}, h{j})" if j in F else f"h{j}") + ")" for j in ORD)})

def turn_most(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, h: U.Turn(i, todo, done, nap, f)) -> T.Le(f, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  U.most(i, todo, done, nap, a)

# Only the eight blocks have a turn.
def not_listed(+x: Nat, +rest: +List<Nat>, +done: +List<Nat>, {ARG}, h: {eight("x <> rest", "done", NAP, F)}) -> M.Yes(small(x)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, ((low, r), l2))))))))) = h
  low''')
print('\n'.join(out))
