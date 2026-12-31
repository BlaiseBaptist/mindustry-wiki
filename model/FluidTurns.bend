import Base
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
  M.Both(O.Once(i, todo, done, nap), {L.count(todo, i) == f : Nat})

def once_is(+i: Nat, +rest: +List<Nat>, +f: Nat, +z: {L.count(rest, i) == 0n : Nat}, +b: {L.count(i <> rest, i) == f : Nat}) -> {f == 1n : Nat}:
  Equal.trans(Nat, f, L.count(i <> rest, i), 1n, Equal.sym(Nat, L.count(i <> rest, i), f, b),
    Equal.trans(Nat, L.count(i <> rest, i), 1n+L.count(rest, i), 1n, O.count_self(i, rest), A.succ_cong(L.count(rest, i), 0n, z)))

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

def Lows(+todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(Or.All(~(x => small(x)), todo), Or.All(~(x => small(x)), done))

def Three(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat) -> Data:
  M.Both(Turn(0n, todo, done, 0n, f0), M.Both(Turn(1n, todo, done, n1, f1), M.Both(O.Once(3n, todo, done, n3), Lows(todo, done))))

def low_had(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Lows(i <> rest, done)) -> Lows(rest, i <> done):
  ((a, b), c) = h
  (b, (a, c))

def low_slept(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Lows(i <> rest, done)) -> Lows(M.swap(rest), done):
  ((a, b), c) = h
  (Or.all_swap(~(x => small(x)), rest, b), c)

def low_woke(b: Bool, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +g: M.Yes(small(i)), h: Lows(todo, done)) -> Lows(M.wake(b, i, todo), done):
  match b:
    case True{}:
      (a, c) = h
      (Or.all_wake(~(x => small(x)), todo, i, a, g), c)
    case False{}:
      h

def three_had0(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: Three(0n <> rest, done, n1, n3, f0, f1)) ->
    M.Both({f0 == 1n : Nat}, Three(rest, 0n <> done, n1, n3, 0n, f1)):
  (h0, (h1, (h3, low))) = h
  +both = {turn_had(0n, rest, done, 0n, 0n, f0, {==}, h0) : M.Both({f0 == 1n : Nat}, Turn(0n, rest, 0n <> done, 0n, 0n))}
  (T.first({f0 == 1n : Nat}, Turn(0n, rest, 0n <> done, 0n, 0n), both), (T.second({f0 == 1n : Nat}, Turn(0n, rest, 0n <> done, 0n, 0n), both), (turn_by(0n, 1n, rest, done, n1, f1, {==}, h1), (O.other_had(0n, 3n, rest, done, n3, {==}, h3), low_had(0n, rest, done, low)))))

def three_had1(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Three(1n <> rest, done, n1, n3, f0, f1)) ->
    M.Both({f1 == 1n : Nat}, Three(rest, 1n <> done, new, n3, f0, 0n)):
  (h0, (h1, (h3, low))) = h
  +both = {turn_had(1n, rest, done, n1, new, f1, up, h1) : M.Both({f1 == 1n : Nat}, Turn(1n, rest, 1n <> done, new, 0n))}
  (T.first({f1 == 1n : Nat}, Turn(1n, rest, 1n <> done, new, 0n), both), (turn_by(1n, 0n, rest, done, 0n, f0, {==}, h0), (T.second({f1 == 1n : Nat}, Turn(1n, rest, 1n <> done, new, 0n), both), (O.other_had(1n, 3n, rest, done, n3, {==}, h3), low_had(1n, rest, done, low)))))

def three_had3(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Three(3n <> rest, done, n1, n3, f0, f1)) ->
    Three(rest, 3n <> done, n1, new, f0, f1):
  (h0, (h1, (h3, low))) = h
  (turn_by(3n, 0n, rest, done, 0n, f0, {==}, h0), (turn_by(3n, 1n, rest, done, n1, f1, {==}, h1), (O.had(3n, rest, done, n3, new, h3, up), low_had(3n, rest, done, low))))

def three_slept1(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Three(1n <> rest, done, n1, n3, f0, f1)) ->
    M.Both({f1 == 1n : Nat}, Three(M.swap(rest), done, new, n3, f0, 0n)):
  (h0, (h1, (h3, low))) = h
  +both = {turn_slept(1n, rest, done, n1, new, f1, down, h1) : M.Both({f1 == 1n : Nat}, Turn(1n, M.swap(rest), done, new, 0n))}
  (T.first({f1 == 1n : Nat}, Turn(1n, M.swap(rest), done, new, 0n), both), (turn_past(1n, 0n, rest, done, 0n, f0, {==}, h0), (T.second({f1 == 1n : Nat}, Turn(1n, M.swap(rest), done, new, 0n), both), (O.other_slept(1n, 3n, rest, done, n3, {==}, h3), low_slept(1n, rest, done, low)))))

def three_slept3(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Three(3n <> rest, done, n1, n3, f0, f1)) ->
    Three(M.swap(rest), done, n1, new, f0, f1):
  (h0, (h1, (h3, low))) = h
  (turn_past(3n, 0n, rest, done, 0n, f0, {==}, h0), (turn_past(3n, 1n, rest, done, n1, f1, {==}, h1), (O.slept(3n, rest, done, n3, new, h3, down), low_slept(3n, rest, done, low))))

def three_woke1(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: Three(todo, done, n1, n3, f0, f1)) ->
    Three(M.wake(Nat.is_eq(n1, 60n), 1n, todo), done, 0n, n3, f0, L.count(M.wake(Nat.is_eq(n1, 60n), 1n, todo), 1n)):
  (h0, (h1, (h3, low))) = h
  (turn_still(Nat.is_eq(n1, 60n), 1n, 0n, todo, done, 0n, f0, {==}, h0), (turn_woke(1n, todo, done, n1, f1, h1), (O.other_woke(Nat.is_eq(n1, 60n), 1n, 3n, todo, done, n3, {==}, h3), low_woke(Nat.is_eq(n1, 60n), 1n, todo, done, {==}, low))))

def turn_again(+i: Nat, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, Nil{}, done, nap, f)) -> Turn(i, List.reverse.go(&2, Nat, done, Nil{}), Nil{}, nap, L.count(List.reverse.go(&2, Nat, done, Nil{}), i)):
  (a, b) = h
  (O.again(i, done, nap, a), {==})

def low_again(+done: +List<Nat>, h: Lows(Nil{}, done)) -> Lows(List.reverse.go(&2, Nat, done, Nil{}), Nil{}):
  (a, b) = h
  (Or.all_reverse(~(x => small(x)), done, Nil{}, b, Unit{}), Unit{})

# The next tick's order.
def three_again(+done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: Three(Nil{}, done, n1, n3, f0, f1)) ->
    Three(List.reverse.go(&2, Nat, done, Nil{}), Nil{}, n1, n3, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n)):
  (h0, (h1, (h3, low))) = h
  (turn_again(0n, done, 0n, f0, h0), (turn_again(1n, done, n1, f1, h1), (O.again(3n, done, n3, h3), low_again(done, low))))

def not_small(x: Nat, h: M.Yes(small(4n+x))) -> Empty:
  match x:
    case 0n:
      A.false_true(h)
    case 1n+y:
      A.false_true(h)

def bump0(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, c)))) -> T.Le(Nat.add(1n, x), Nat.add(Nat.add(1n, a), Nat.add(b, c))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}], [x, a, b, c], (h, Unit{}), {==})

def bump1(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, c)))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(Nat.add(1n, b), c))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}], [x, a, b, c], (h, Unit{}), {==})

def bump3(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, c)))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(b, Nat.add(1n, c)))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}], [x, a, b, c], (h, Unit{}), {==})

# How many are listed: no more than the three blocks.
def len_three(xs: +List<Nat>, +h: Or.All(~(x => small(x)), xs)) -> T.Le(M.len(xs), Nat.add(L.count(xs, 0n), Nat.add(L.count(xs, 1n), L.count(xs, 3n)))):
  match xs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      bump0(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 3n), len_three(r, M.snd(M.Yes(small(0n)), Or.All(~(x => small(x)), r), h)))
    case Con{1n, +r}:
      bump1(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 3n), len_three(r, M.snd(M.Yes(small(1n)), Or.All(~(x => small(x)), r), h)))
    case Con{3n, +r}:
      bump3(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 3n), len_three(r, M.snd(M.Yes(small(3n)), Or.All(~(x => small(x)), r), h)))
    case Con{2n, +r}:
      Empty.absurd(T.Le(M.len(Con{2n, r}), Nat.add(L.count(Con{2n, r}, 0n), Nat.add(L.count(Con{2n, r}, 1n), L.count(Con{2n, r}, 3n)))), A.false_true(M.fst(M.Yes(small(2n)), Or.All(~(x => small(x)), r), h)))
    case Con{4n+x, +r}:
      Empty.absurd(T.Le(M.len(Con{4n+x, r}), Nat.add(L.count(Con{4n+x, r}, 0n), Nat.add(L.count(Con{4n+x, r}, 1n), L.count(Con{4n+x, r}, 3n)))), not_small(x, M.fst(M.Yes(small(4n+x)), Or.All(~(x => small(x)), r), h)))

def most_one(+x: Nat, +y: Nat, +h: {Nat.add(x, y) == 1n : Nat}) -> T.Le(x, 1n):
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

def sum_three(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, c))), +p: T.Le(a, 1n), +q: T.Le(b, 1n), +r: T.Le(c, 1n)) -> T.Le(x, 3n):
  T.lin(T.Claim{T.V{0n}, T.K{3n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}], [x, a, b, c], (h, (p, (q, (r, Unit{})))), {==})

def three_len(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: Three(todo, done, n1, n3, f0, f1)) -> T.Le(M.len(todo), 3n):
  (h0, (h1, (h3, (low, l2)))) = h
  sum_three(M.len(todo), L.count(todo, 0n), L.count(todo, 1n), L.count(todo, 3n), len_three(todo, low), most(0n, todo, done, 0n, turn_once(0n, todo, done, 0n, f0, h0)), most(1n, todo, done, n1, turn_once(1n, todo, done, n1, f1, h1)), most(3n, todo, done, n3, h3))

# Only blocks 0, 1 and 3 have a turn.
def not_listed(+x: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: Three(x <> rest, done, n1, n3, f0, f1)) -> M.Yes(small(x)):
  (h0, (h1, (h3, ((low, r), l2)))) = h
  low
