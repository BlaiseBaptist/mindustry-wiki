"""Prints explore/fluids/proof/turns.src: PressOrder's counts for the blocks of a print
with one maker and one belt in (0 maker, 1 belt in, 2 power node, which has no turn,
3 the belt outside). After explore/graphite/proof/turns.py of claude/bend2-graphite.

  python3 explore/fluids/proof/turns.py > explore/fluids/proof/turns.src
"""
P = '+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat'
PR = P.replace('+todo', '+rest')
BL = (0, 1, 3)
NAP = {0: '0n', 1: 'n1', 3: 'n3'}
F = {0: 'f0', 1: 'f1'}
SMALL = '~(x => small(x))'
RV = 'List.reverse.go(&2, Nat, done, Nil{})'


def all_(xs):
    return f'Or.All({SMALL}, {xs})'


def three(todo, done, nap, f):
    return f'Three({todo}, {done}, {nap[1]}, {nap[3]}, {f[0]}, {f[1]})'


def turn(i, todo, done, nap, f):
    return f'Turn({i}n, {todo}, {done}, {nap[i]}, {f[i]})' if i in F else f'O.Once({i}n, {todo}, {done}, {nap[i]})'


def tup(xs):
    t = xs[-1]
    for x in reversed(xs[:-1]):
        t = f'({x}, {t})'
    return t


OPEN = '  (h0, (h1, (h3, low))) = h'
out = [f'''import Base
import ./Arith.bend as A
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PressOrder.bend as O
import ./Timing.bend as T

# PressOrder for the blocks of a print with one maker and one belt in: 0 the maker,
# 1 the belt, 3 the feeder belt outside. Block 2 is the power node, which has no turn.
# Written by explore/fluids/proof/turns.py and pre.py, after PressTurns of claude/bend2-graphite.

def small(+x: Nat) -> Bool:
  Nat.is_lt(x, 4n) && Bool.not(Nat.is_eq(x, 2n))

# f: 1 if block i still has its turn, else 0.
def Turn(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat) -> Data:
  M.Both(O.Once(i, todo, done, nap), {{L.count(todo, i) == f : Nat}})

def once_is(+i: Nat, +rest: +List<Nat>, +f: Nat, +z: {{L.count(rest, i) == 0n : Nat}}, +b: {{L.count(i <> rest, i) == f : Nat}}) -> {{f == 1n : Nat}}:
  Equal.trans(Nat, f, L.count(i <> rest, i), 1n, Equal.sym(Nat, L.count(i <> rest, i), f, b),
    Equal.trans(Nat, L.count(i <> rest, i), 1n+L.count(rest, i), 1n, O.count_self(i, rest), A.succ_cong(L.count(rest, i), 0n, z)))

def turn_had(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +new: Nat, +f: Nat, +up: {{O.rests(new) == 0n : Nat}}, h: Turn(i, i <> rest, done, nap, f)) ->
    M.Both({{f == 1n : Nat}}, Turn(i, rest, i <> done, new, 0n)):
  (a_, b) = h
  +a = {{a_ : O.Once(i, i <> rest, done, nap)}}
  +z = {{T.first({{L.count(rest, i) == 0n : Nat}}, M.Both({{L.count(done, i) == 0n : Nat}}, {{O.rests(nap) == 0n : Nat}}), O.taken(i, rest, done, nap, a)) : {{L.count(rest, i) == 0n : Nat}}}}
  (once_is(i, rest, f, z, b), (O.had(i, rest, done, nap, new, a, up), z))

def turn_slept(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +new: Nat, +f: Nat, +down: {{O.rests(new) == 1n : Nat}}, h: Turn(i, i <> rest, done, nap, f)) ->
    M.Both({{f == 1n : Nat}}, Turn(i, M.swap(rest), done, new, 0n)):
  (a_, b) = h
  +a = {{a_ : O.Once(i, i <> rest, done, nap)}}
  +z = {{T.first({{L.count(rest, i) == 0n : Nat}}, M.Both({{L.count(done, i) == 0n : Nat}}, {{O.rests(nap) == 0n : Nat}}), O.taken(i, rest, done, nap, a)) : {{L.count(rest, i) == 0n : Nat}}}}
  (once_is(i, rest, f, z, b), (O.slept(i, rest, done, nap, new, a, down), Equal.trans(Nat, L.count(M.swap(rest), i), L.count(rest, i), 0n, Or.count_swap(rest, i), z)))

def turn_by(+i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, +ne: {{Nat.is_eq(i, j) == False{{}} : Bool}}, h: Turn(j, i <> rest, done, nap, f)) -> Turn(j, rest, i <> done, nap, f):
  (a, b) = h
  (O.other_had(i, j, rest, done, nap, ne, a), Equal.trans(Nat, L.count(rest, j), L.count(i <> rest, j), f, Equal.sym(Nat, L.count(i <> rest, j), L.count(rest, j), O.skip(i, j, rest, ne)), b))

def turn_past(+i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, +ne: {{Nat.is_eq(i, j) == False{{}} : Bool}}, h: Turn(j, i <> rest, done, nap, f)) -> Turn(j, M.swap(rest), done, nap, f):
  (a, b) = h
  (O.other_slept(i, j, rest, done, nap, ne, a), Equal.trans(Nat, L.count(M.swap(rest), j), L.count(rest, j), f, Or.count_swap(rest, j),
    Equal.trans(Nat, L.count(rest, j), L.count(i <> rest, j), f, Equal.sym(Nat, L.count(i <> rest, j), L.count(rest, j), O.skip(i, j, rest, ne)), b)))

def turn_still(b: Bool, +i: Nat, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, +ne: {{Nat.is_eq(i, j) == False{{}} : Bool}}, h: Turn(j, todo, done, nap, f)) -> Turn(j, M.wake(b, i, todo), done, nap, f):
  (c, d) = h
  +q = b
  (O.other_woke(q, i, j, todo, done, nap, ne, c), Equal.trans(Nat, L.count(M.wake(q, i, todo), j), L.count(todo, j), f, O.still(q, i, j, todo, ne), d))

# A belt that got an item: how often it comes now.
def turn_woke(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, todo, done, nap, f)) ->
    Turn(i, M.wake(Nat.is_eq(nap, 60n), i, todo), done, 0n, L.count(M.wake(Nat.is_eq(nap, 60n), i, todo), i)):
  (a, b) = h
  (O.woke(i, todo, done, nap, a), {{==}})

def Lows(+todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both({all_("todo")}, {all_("done")})

def Three({P}) -> Data:
  M.Both({turn(0, "todo", "done", NAP, F)}, M.Both({turn(1, "todo", "done", NAP, F)}, M.Both({turn(3, "todo", "done", NAP, F)}, Lows(todo, done))))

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
for kind in ('had', 'slept'):
    for i in BL:
        if kind == 'slept' and i == 0:
            continue
        nap, f = dict(NAP), dict(F)
        extra = ''
        if i:
            nap[i] = 'new'
            extra = ', +new: Nat, ' + ('+up: {O.rests(new) == 0n : Nat}' if kind == 'had' else '+down: {O.rests(new) == 1n : Nat}')
        if i in F:
            f[i] = '0n'
        todo, done = ('rest', f'{i}n <> done') if kind == 'had' else ('M.swap(rest)', 'done')
        res = three(todo, done, nap, f)
        ty = f'M.Both({{{F[i]} == 1n : Nat}}, {res})' if i in F else res
        body = [f'def three_{kind}{i}({PR}{extra}, h: {three(f"{i}n <> rest", "done", NAP, F)}) ->\n    {ty}:', OPEN]
        why = '{==}' if i == 0 else 'up' if kind == 'had' else 'down'
        parts = []
        if i in F:
            tys = f'{{{F[i]} == 1n : Nat}}, {turn(i, todo, done, nap, f)}'
            body.append(f'  +both = {{turn_{kind}({i}n, rest, done, {NAP[i]}, {nap[i]}, {F[i]}, {why}, h{i}) : M.Both({tys})}}')
        for j in BL:
            if j == i:
                parts.append(f'T.second({tys}, both)' if i in F else f'O.{kind}({i}n, rest, done, {NAP[i]}, {nap[i]}, h{i}, {why})')
            elif j in F:
                parts.append(f'turn_{"by" if kind == "had" else "past"}({i}n, {j}n, rest, done, {NAP[j]}, {F[j]}, {{==}}, h{j})')
            else:
                parts.append(f'O.other_{kind}({i}n, {j}n, rest, done, {NAP[j]}, {{==}}, h{j})')
        parts.append(f'low_{kind}({i}n, rest, done, low)')
        t = tup(parts)
        body.append(f'  (T.first({tys}, both), {t})' if i in F else f'  {t}')
        p('\n'.join(body) + '\n')
wk = 'M.wake(Nat.is_eq(n1, 60n), 1n, todo)'
p(f'''def three_woke1({P}, h: {three("todo", "done", NAP, F)}) ->
    {three(wk, "done", {1: "0n", 3: "n3"}, {0: "f0", 1: f"L.count({wk}, 1n)"})}:
{OPEN}
  (turn_still(Nat.is_eq(n1, 60n), 1n, 0n, todo, done, 0n, f0, {{==}}, h0), (turn_woke(1n, todo, done, n1, f1, h1), (O.other_woke(Nat.is_eq(n1, 60n), 1n, 3n, todo, done, n3, {{==}}, h3), low_woke(Nat.is_eq(n1, 60n), 1n, todo, done, {{==}}, low))))

def turn_again(+i: Nat, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, Nil{{}}, done, nap, f)) -> Turn(i, {RV}, Nil{{}}, nap, L.count({RV}, i)):
  (a, b) = h
  (O.again(i, done, nap, a), {{==}})

def low_again(+done: +List<Nat>, h: Lows(Nil{{}}, done)) -> Lows({RV}, Nil{{}}):
  (a, b) = h
  (Or.all_reverse({SMALL}, done, Nil{{}}, b, Unit{{}}), Unit{{}})

# The next tick's order.
def three_again(+done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: {three("Nil{}", "done", NAP, F)}) ->
    {three(RV, "Nil{}", NAP, {i: f"L.count({RV}, {i}n)" for i in F})}:
{OPEN}
  (turn_again(0n, done, 0n, f0, h0), (turn_again(1n, done, n1, f1, h1), (O.again(3n, done, n3, h3), low_again(done, low))))

# How many are listed: no more than the three blocks.
#: ca = L.count(r, 0n)
#: cb = L.count(r, 1n)
#: cc = L.count(r, 3n)
def len_three(xs: +List<Nat>, +h: {all_("xs")}) -> T.Le(M.len(xs), Nat.add(L.count(xs, 0n), Nat.add(L.count(xs, 1n), L.count(xs, 3n)))):
  match xs:
    case Nil{{}}:
      {{==}}''')
for i, g in ((0, '(1 + a) + (b + c)'), (1, 'a + ((1 + b) + c)'), (3, 'a + (b + (1 + c))')):
    p(f'''    case Con{{{i}n, +r}}:
      bump{i}(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 3n), len_three(r, M.snd(M.Yes(small({i}n)), {all_("r")}, h)))''')
for i in ('2n', '4n+x'):
    p(f'''    case Con{{{i}, +r}}:
      Empty.absurd(T.Le(M.len(Con{{{i}, r}}), Nat.add(L.count(Con{{{i}, r}}, 0n), Nat.add(L.count(Con{{{i}, r}}, 1n), L.count(Con{{{i}, r}}, 3n)))), {"A.false_true" if i == "2n" else "not_small"}({"" if i == "2n" else "x, "}M.fst(M.Yes(small({i})), {all_("r")}, h)))''')
bumps = ''.join(f'''def bump{i}(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +h: @le{{x <= a + (b + c)}}) -> @le{{1 + x <= {g}}}:
  @lin{{1 + x <= {g} | x <= a + (b + c) : h}}

''' for i, g in ((0, '(1 + a) + (b + c)'), (1, 'a + ((1 + b) + c)'), (3, 'a + (b + (1 + c))')))
p(f'''
def most_one(+x: Nat, +y: Nat, +h: {{Nat.add(x, y) == 1n : Nat}}) -> T.Le(x, 1n):
  A.le_trans(x, Nat.add(x, y), 1n, A.le_add_r(x, y), A.le_of_eq(Nat.add(x, y), 1n, h))

def most(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +h: O.Once(i, todo, done, nap)) -> T.Le(L.count(todo, i), 1n):
  most_one(L.count(todo, i), Nat.add(L.count(done, i), O.rests(nap)), h)

def turn_once(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, todo, done, nap, f)) -> O.Once(i, todo, done, nap):
  (a, b) = h
  a

def turn_most(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, todo, done, nap, f)) -> T.Le(f, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  most(i, todo, done, nap, a)

def sum_three(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +h: @le{{x <= a + (b + c)}}, +p: @le{{a <= 1}}, +q: @le{{b <= 1}}, +r: @le{{c <= 1}}) -> @le{{x <= 3}}:
  @lin{{x <= 3 | x <= a + (b + c) : h | a <= 1 : p | b <= 1 : q | c <= 1 : r}}

def three_len({P}, h: {three("todo", "done", NAP, F)}) -> T.Le(M.len(todo), 3n):
  (h0, (h1, (h3, (low, l2)))) = h
  sum_three(M.len(todo), L.count(todo, 0n), L.count(todo, 1n), L.count(todo, 3n), len_three(todo, low), most(0n, todo, done, 0n, turn_once(0n, todo, done, 0n, f0, h0)), most(1n, todo, done, n1, turn_once(1n, todo, done, n1, f1, h1)), most(3n, todo, done, n3, h3))

# Only blocks 0, 1 and 3 have a turn.
def not_listed(+x: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: Three(x <> rest, done, n1, n3, f0, f1)) -> M.Yes(small(x)):
  (h0, (h1, (h3, ((low, r), l2)))) = h
  low''')
s = '\n'.join(out)
s = s.replace('# How many are listed', '''def not_small(x: Nat, h: M.Yes(small(4n+x))) -> Empty:
  match x:
    case 0n:
      A.false_true(h)
    case 1n+y:
      A.false_true(h)

''' + bumps + '# How many are listed')
print(s)
