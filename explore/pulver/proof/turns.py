"""Prints explore/pulver/proof/turns.src: PressOrder's counts for the five blocks of
the 3x1 (0 pulverizer, 3 belt in, 4 belt out, 5 the belt before the belt in, 6 the outside).
Changed from the file of claude/bend2-graphite.

  python3 explore/pulver/proof/turns.py > explore/pulver/proof/turns.src
"""
P = '+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat'
IDX = {0: 0, 1: 3, 2: 4, 3: 5, 4: 6}
NAP = {0: '0n', 1: 'n1', 2: 'n2', 3: 'n3', 4: '0n'}
SMALL = '~(x => small(x))'


def five(todo, done, nap, f):
    return f'Five({todo}, {done}, {nap[1]}, {nap[2]}, {nap[3]}, {f[0]}, {f[1]}, {f[2]})'


def turn(i, todo, done, nap, f):
    if i < 3:
        return f'Turn({IDX[i]}n, {todo}, {done}, {nap[i]}, {f[i]})'
    return f'O.Once({IDX[i]}n, {todo}, {done}, {nap[i]})'


F = {0: 'f0', 1: 'f1', 2: 'f2'}
out = ['''import Base
import ./Arith.bend as A
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PressOrder.bend as O
import ./Timing.bend as T

# PressOrder for the five blocks of the 3x1 that have turns: 0 the pulverizer, 3 the belt
# that brings scrap, 4 the belt that takes sand, 5 the empty belt before 3, 6 what takes the
# sand. (1, the sorter, and 2, the node, have none.)
# Written by explore/pulver/proof/turns.py and pre.py.

def small(+x: Nat) -> Bool:
  Nat.is_eq(x, 0n) || (Nat.is_le(3n, x) && Nat.is_lt(x, 7n))

# f: 1 if block i still has its turn, else 0.
def Turn(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat) -> Data:
  M.Both(O.Once(i, todo, done, nap), {L.count(todo, i) == f : Nat})

def turn_had(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +new: Nat, +f: Nat, +up: {O.rests(new) == 0n : Nat}, h: Turn(i, i <> rest, done, nap, f)) ->
    M.Both({f == 1n : Nat}, Turn(i, rest, i <> done, new, 0n)):
  (a_, b) = h
  +a = {a_ : O.Once(i, i <> rest, done, nap)}
  +z = {T.first({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {O.rests(nap) == 0n : Nat}), O.taken(i, rest, done, nap, a)) : {L.count(rest, i) == 0n : Nat}}
  (once_is(i, rest, f, z, b), (O.had(i, rest, done, nap, new, a, up), z))

def turn_slept(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +new: Nat, +f: Nat, +down: {O.rests(new) == 1n : Nat}, h: Turn(i, i <> rest, done, nap, f)) ->
    M.Both({f == 1n : Nat}, Turn(i, M.swap(rest), done, new, 0n)):
  (a_, b) = h
  +a = {a_ : O.Once(i, i <> rest, done, nap)}
  +z = {T.first({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {O.rests(nap) == 0n : Nat}), O.taken(i, rest, done, nap, a)) : {L.count(rest, i) == 0n : Nat}}
  (once_is(i, rest, f, z, b), (O.slept(i, rest, done, nap, new, a, down), Equal.trans(Nat, L.count(M.swap(rest), i), L.count(rest, i), 0n, Or.count_swap(rest, i), z)))

def once_is(+i: Nat, +rest: +List<Nat>, +f: Nat, +z: {L.count(rest, i) == 0n : Nat}, +b: {L.count(i <> rest, i) == f : Nat}) -> {f == 1n : Nat}:
  Equal.trans(Nat, f, L.count(i <> rest, i), 1n, Equal.sym(Nat, L.count(i <> rest, i), f, b),
    Equal.trans(Nat, L.count(i <> rest, i), 1n+L.count(rest, i), 1n, O.count_self(i, rest), A.succ_cong(L.count(rest, i), 0n, z)))

def turn_by(+i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Turn(j, i <> rest, done, nap, f)) -> Turn(j, rest, i <> done, nap, f):
  (a, b) = h
  (O.other_had(i, j, rest, done, nap, ne, a), Equal.trans(Nat, L.count(rest, j), L.count(i <> rest, j), f, Equal.sym(Nat, L.count(i <> rest, j), L.count(rest, j), O.skip(i, j, rest, ne)), b))

def turn_past(+i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Turn(j, i <> rest, done, nap, f)) -> Turn(j, M.swap(rest), done, nap, f):
  (a, b) = h
  (O.other_slept(i, j, rest, done, nap, ne, a), Equal.trans(Nat, L.count(M.swap(rest), j), L.count(rest, j), f, Or.count_swap(rest, j),
    Equal.trans(Nat, L.count(rest, j), L.count(i <> rest, j), f, Equal.sym(Nat, L.count(i <> rest, j), L.count(rest, j), O.skip(i, j, rest, ne)), b)))

def turn_still(b: Bool, +i: Nat, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Turn(j, todo, done, nap, f)) -> Turn(j, M.wake(b, i, todo), done, nap, f):
  (c, d) = h
  +q = b
  (O.other_woke(q, i, j, todo, done, nap, ne, c), Equal.trans(Nat, L.count(M.wake(q, i, todo), j), L.count(todo, j), f, O.still(q, i, j, todo, ne), d))

# A belt that got an item: how often it comes now.
def turn_woke(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, todo, done, nap, f)) ->
    Turn(i, M.wake(Nat.is_eq(nap, 60n), i, todo), done, 0n, L.count(M.wake(Nat.is_eq(nap, 60n), i, todo), i)):
  (a, b) = h
  (O.woke(i, todo, done, nap, a), {==})
''']
p = out.append
p(f'def Five({P}) -> Data:\n  M.Both({turn(0, "todo", "done", NAP, F)}, M.Both({turn(1, "todo", "done", NAP, F)}, M.Both({turn(2, "todo", "done", NAP, F)}, '
  f'M.Both({turn(3, "todo", "done", NAP, F)}, M.Both({turn(4, "todo", "done", NAP, F)}, M.Both(Or.All({SMALL}, todo), Or.All({SMALL}, done)))))))\n')
PR = P.replace('+todo', '+rest')


def lows(kind, i):
    ty = f'M.Both(M.Yes(small({IDX[i]}n)), Or.All({SMALL}, rest))'
    if kind == 'had':
        return 'low_had'
    return 'low_slept'


p(f'''def low_had(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: M.Both(Or.All({SMALL}, i <> rest), Or.All({SMALL}, done))) -> M.Both(Or.All({SMALL}, rest), Or.All({SMALL}, i <> done)):
  ((a, b), c) = h
  (b, (a, c))

def low_slept(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: M.Both(Or.All({SMALL}, i <> rest), Or.All({SMALL}, done))) -> M.Both(Or.All({SMALL}, M.swap(rest)), Or.All({SMALL}, done)):
  ((a, b), c) = h
  (Or.all_swap({SMALL}, rest, b), c)

def low_woke(b: Bool, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +g: M.Yes(small(i)), h: M.Both(Or.All({SMALL}, todo), Or.All({SMALL}, done))) -> M.Both(Or.All({SMALL}, M.wake(b, i, todo)), Or.All({SMALL}, done)):
  match b:
    case True{{}}:
      (a, c) = h
      (Or.all_wake({SMALL}, todo, i, a, g), c)
    case False{{}}:
      h
''')
for kind in ('had', 'slept'):
    for i in range(5):
        if kind == 'slept' and i not in (1, 2, 3):
            continue
        nap, f = dict(NAP), dict(F)
        extra = ''
        if i in (1, 2, 3):
            nap[i] = 'new'
            extra = ', +new: Nat, ' + ('+up: {O.rests(new) == 0n : Nat}' if kind == 'had' else '+down: {O.rests(new) == 1n : Nat}')
        if i < 3:
            f[i] = '0n'
        todo, done = ('rest', f'{IDX[i]}n <> done') if kind == 'had' else ('M.swap(rest)', 'done')
        res = five(todo, done, nap, f)
        ty = f'M.Both({{{F[i]} == 1n : Nat}}, {res})' if i < 3 else res
        names = [f'h{j}' for j in range(5)]
        body = [f'def five_{kind}{i}({PR}{extra}, h: {five(f"{IDX[i]}n <> rest", "done", NAP, F)}) ->\n    {ty}:']
        body.append('  (h0, (h1, (h2, (h3, (h4, low))))) = h')
        why = 'up' if kind == 'had' else 'down'
        w2 = {0: '{==}', 4: '{==}'}.get(i, why)
        new = nap[i]
        if i < 3:
            tys = f'{{{F[i]} == 1n : Nat}}, {turn(i, todo, done, nap, f)}'
            body.append(f'  +both = {{turn_{kind}({IDX[i]}n, rest, done, {NAP[i]}, {new}, {F[i]}, {w2}, h{i}) : M.Both({tys})}}')
            one, own = f'T.first({tys}, both)', f'T.second({tys}, both)'
        parts = []
        for j in range(5):
            if j == i:
                parts.append(own if i < 3 else f'O.{kind}({IDX[i]}n, rest, done, {NAP[i]}, {new}, h{i}, {w2})')
            elif j < 3:
                parts.append(f'turn_{"by" if kind == "had" else "past"}({IDX[i]}n, {IDX[j]}n, rest, done, {NAP[j]}, {F[j]}, {{==}}, h{j})')
            else:
                parts.append(f'O.other_{kind}({IDX[i]}n, {IDX[j]}n, rest, done, {NAP[j]}, {{==}}, h{j})')
        parts.append(f'low_{kind}({IDX[i]}n, rest, done, low)')
        t = parts[-1]
        for q in reversed(parts[:-1]):
            t = f'({q}, {t})'
        body.append(f'  ({one}, {t})' if i < 3 else f'  {t}')
        p('\n'.join(body) + '\n')
for i in (1, 2):
    nap, f = dict(NAP), dict(F)
    nap[i] = '0n'
    wk = f'M.wake(Nat.is_eq({NAP[i]}, 60n), {IDX[i]}n, todo)'
    f[i] = f'L.count({wk}, {IDX[i]}n)'
    parts = []
    for j in range(5):
        if j == i:
            parts.append(f'turn_woke({IDX[i]}n, todo, done, {NAP[i]}, {F[i]}, h{i})')
        elif j < 3:
            parts.append(f'turn_still(Nat.is_eq({NAP[i]}, 60n), {IDX[i]}n, {IDX[j]}n, todo, done, {NAP[j]}, {F[j]}, {{==}}, h{j})')
        else:
            parts.append(f'O.other_woke(Nat.is_eq({NAP[i]}, 60n), {IDX[i]}n, {IDX[j]}n, todo, done, {NAP[j]}, {{==}}, h{j})')
    parts.append(f'low_woke(Nat.is_eq({NAP[i]}, 60n), {IDX[i]}n, todo, done, {{==}}, low)')
    t = parts[-1]
    for q in reversed(parts[:-1]):
        t = f'({q}, {t})'
    p(f'def five_woke{i}({P}, h: {five("todo", "done", NAP, F)}) ->\n    {five(wk, "done", nap, f)}:\n  (h0, (h1, (h2, (h3, (h4, low))))) = h\n  {t}\n')
rv = 'List.reverse.go(&2, Nat, done, Nil{})'
f = {i: f'L.count({rv}, {IDX[i]}n)' for i in range(3)}
parts = []
for j in range(5):
    if j < 3:
        parts.append(f'turn_again({IDX[j]}n, done, {NAP[j]}, {F[j]}, h{j})')
    else:
        parts.append(f'O.again({IDX[j]}n, done, {NAP[j]}, h{j})')
parts.append('low_again(done, low)')
t = parts[-1]
for q in reversed(parts[:-1]):
    t = f'({q}, {t})'
p(f'''def turn_again(+i: Nat, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, Nil{{}}, done, nap, f)) -> Turn(i, {rv}, Nil{{}}, nap, L.count({rv}, i)):
  (a, b) = h
  (O.again(i, done, nap, a), {{==}})

def low_again(+done: +List<Nat>, h: M.Both(Unit, Or.All({SMALL}, done))) -> M.Both(Or.All({SMALL}, {rv}), Unit):
  (a, b) = h
  (Or.all_reverse({SMALL}, done, Nil{{}}, b, Unit{{}}), Unit{{}})

# The next tick's order.
def five_again(+done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: {five("Nil{}", "done", NAP, F)}) ->
    {five(rv, "Nil{}", NAP, f)}:
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  {t}

# How many are listed: no more than the five blocks.
def len_sum(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +h: @le{{x <= a + (b + (c + (d + e)))}}, +p: @le{{a <= 1}}, +q: @le{{b <= 1}}, +r: @le{{c <= 1}}, +s: @le{{d <= 1}}, +t: @le{{e <= 1}}) -> @le{{x <= 5}}:
  @lin{{x <= 5 | x <= a + (b + (c + (d + e))) : h | a <= 1 : p | b <= 1 : q | c <= 1 : r | d <= 1 : s | e <= 1 : t}}

def len_one(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +a2: Nat, +b2: Nat, +c2: Nat, +d2: Nat, +e2: Nat, +h: @le{{x <= a + (b + (c + (d + e)))}},
  +g: @le{{1 + (a + (b + (c + (d + e)))) <= a2 + (b2 + (c2 + (d2 + e2)))}}) -> @le{{1 + x <= a2 + (b2 + (c2 + (d2 + e2)))}}:
  @lin{{1 + x <= a2 + (b2 + (c2 + (d2 + e2))) | x <= a + (b + (c + (d + e))) : h | 1 + (a + (b + (c + (d + e)))) <= a2 + (b2 + (c2 + (d2 + e2))) : g}}

def len_five(xs: +List<Nat>, +h: Or.All({SMALL}, xs)) -> T.Le(M.len(xs), Nat.add(L.count(xs, 0n), Nat.add(L.count(xs, 3n), Nat.add(L.count(xs, 4n), Nat.add(L.count(xs, 5n), L.count(xs, 6n)))))):
  match xs:
    case Nil{{}}:
      {{==}}''')
cs = [f'L.count(r, {IDX[j]}n)' for j in range(5)]
for i in range(5):
    c2 = list(cs)
    c2[i] = '1n+' + cs[i]
    nm = 'abcde'
    left = '1 + (a + (b + (c + (d + e))))'
    rs = [f'(1 + {n})' if j == i else n for j, n in enumerate(nm)]
    p(f'''    case Con{{{IDX[i]}n, +r}}:
      len_one(M.len(r), {", ".join(cs)}, {", ".join(c2)}, len_five(r, M.snd(M.Yes(small({IDX[i]}n)), Or.All({SMALL}, r), h)), bump{i}({", ".join(cs)}))''')
def ADD(xs):
    return f'Nat.add(L.count({xs}, 0n), Nat.add(L.count({xs}, 3n), Nat.add(L.count({xs}, 4n), Nat.add(L.count({xs}, 5n), L.count({xs}, 6n)))))'


for c, w in (('1n', 'A.false_true'), ('2n', 'A.false_true'), ('7n+x', 'not_small')):
    e = f'Con{{{c}, r}}'
    g = f'M.fst(M.Yes(small({c})), Or.All({SMALL}, r), h)'
    p(f"""    case Con{{{c}, +r}}:
      Empty.absurd(T.Le(M.len({e}), {ADD(e)}), {f'not_small(x, {g})' if c[-1] == 'x' else f'A.false_true({g})'})""")
p('')

bumps = []
for i in range(5):
    nm = 'abcde'
    left = '1 + (a + (b + (c + (d + e))))'
    rs = [f'(1 + {n})' if j == i else n for j, n in enumerate(nm)]
    right = f'{rs[0]} + ({rs[1]} + ({rs[2]} + ({rs[3]} + {rs[4]})))'
    bumps.append(f'def bump{i}(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> @le{{{left} <= {right}}}:\n  @lin{{{left} <= {right}}}\n')
bumps.append('''def not_small(x: Nat, h: M.Yes(small(7n+x))) -> Empty:
  match x:
    case 0n:
      A.false_true(h)
    case 1n+y:
      A.false_true(h)
''')
k = next(i for i, s in enumerate(out) if '# How many are listed' in s)
out[k] = out[k].replace('# How many are listed', '\n'.join(bumps) + '\n# How many are listed')
once = lambda i: f'O.Once({IDX[i]}n, todo, done, {NAP[i]})'
p(f'''def most_one(+x: Nat, +y: Nat, +h: {{Nat.add(x, y) == 1n : Nat}}) -> T.Le(x, 1n):
  A.le_trans(x, Nat.add(x, y), 1n, A.le_add_r(x, y), A.le_of_eq(Nat.add(x, y), 1n, h))

def most(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +h: O.Once(i, todo, done, nap)) -> T.Le(L.count(todo, i), 1n):
  most_one(L.count(todo, i), Nat.add(L.count(done, i), O.rests(nap)), h)

def turn_once(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, todo, done, nap, f)) -> O.Once(i, todo, done, nap):
  (a, b) = h
  a

def five_len({P}, h: {five("todo", "done", NAP, F)}) -> T.Le(M.len(todo), 5n):
  (h0, (h1, (h2, (h3, (h4, (low, l2)))))) = h
  len_sum(M.len(todo), {", ".join(f"L.count(todo, {IDX[j]}n)" for j in range(5))}, len_five(todo, low), {", ".join((f"most({IDX[j]}n, todo, done, {NAP[j]}, turn_once({IDX[j]}n, todo, done, {NAP[j]}, {F[j]}, h{j}))" if j < 3 else f"most({IDX[j]}n, todo, done, {NAP[j]}, h{j})") for j in range(5))})
''')
s = '\n'.join(out)
a = s.index('def once_is('); b = s.index('def turn_by(')
t = s[a:b]
s = s[:a] + s[b:]
s = s.replace('def turn_had(', t + 'def turn_had(', 1)
print(s)
