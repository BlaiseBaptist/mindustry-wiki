import Base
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

def Five(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat) -> Data:
  M.Both(Turn(0n, todo, done, 0n, f0), M.Both(Turn(3n, todo, done, n1, f1), M.Both(Turn(4n, todo, done, n2, f2), M.Both(O.Once(5n, todo, done, n3), M.Both(O.Once(6n, todo, done, 0n), M.Both(Or.All(~(x => small(x)), todo), Or.All(~(x => small(x)), done)))))))

def low_had(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: M.Both(Or.All(~(x => small(x)), i <> rest), Or.All(~(x => small(x)), done))) -> M.Both(Or.All(~(x => small(x)), rest), Or.All(~(x => small(x)), i <> done)):
  ((a, b), c) = h
  (b, (a, c))

def low_slept(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: M.Both(Or.All(~(x => small(x)), i <> rest), Or.All(~(x => small(x)), done))) -> M.Both(Or.All(~(x => small(x)), M.swap(rest)), Or.All(~(x => small(x)), done)):
  ((a, b), c) = h
  (Or.all_swap(~(x => small(x)), rest, b), c)

def low_woke(b: Bool, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +g: M.Yes(small(i)), h: M.Both(Or.All(~(x => small(x)), todo), Or.All(~(x => small(x)), done))) -> M.Both(Or.All(~(x => small(x)), M.wake(b, i, todo)), Or.All(~(x => small(x)), done)):
  match b:
    case True{}:
      (a, c) = h
      (Or.all_wake(~(x => small(x)), todo, i, a, g), c)
    case False{}:
      h

def five_had0(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(0n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f0 == 1n : Nat}, Five(rest, 0n <> done, n1, n2, n3, 0n, f1, f2)):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  +both = {turn_had(0n, rest, done, 0n, 0n, f0, {==}, h0) : M.Both({f0 == 1n : Nat}, Turn(0n, rest, 0n <> done, 0n, 0n))}
  (T.first({f0 == 1n : Nat}, Turn(0n, rest, 0n <> done, 0n, 0n), both), (T.second({f0 == 1n : Nat}, Turn(0n, rest, 0n <> done, 0n, 0n), both), (turn_by(0n, 3n, rest, done, n1, f1, {==}, h1), (turn_by(0n, 4n, rest, done, n2, f2, {==}, h2), (O.other_had(0n, 5n, rest, done, n3, {==}, h3), (O.other_had(0n, 6n, rest, done, 0n, {==}, h4), low_had(0n, rest, done, low)))))))

def five_had1(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Five(3n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f1 == 1n : Nat}, Five(rest, 3n <> done, new, n2, n3, f0, 0n, f2)):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  +both = {turn_had(3n, rest, done, n1, new, f1, up, h1) : M.Both({f1 == 1n : Nat}, Turn(3n, rest, 3n <> done, new, 0n))}
  (T.first({f1 == 1n : Nat}, Turn(3n, rest, 3n <> done, new, 0n), both), (turn_by(3n, 0n, rest, done, 0n, f0, {==}, h0), (T.second({f1 == 1n : Nat}, Turn(3n, rest, 3n <> done, new, 0n), both), (turn_by(3n, 4n, rest, done, n2, f2, {==}, h2), (O.other_had(3n, 5n, rest, done, n3, {==}, h3), (O.other_had(3n, 6n, rest, done, 0n, {==}, h4), low_had(3n, rest, done, low)))))))

def five_had2(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Five(4n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f2 == 1n : Nat}, Five(rest, 4n <> done, n1, new, n3, f0, f1, 0n)):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  +both = {turn_had(4n, rest, done, n2, new, f2, up, h2) : M.Both({f2 == 1n : Nat}, Turn(4n, rest, 4n <> done, new, 0n))}
  (T.first({f2 == 1n : Nat}, Turn(4n, rest, 4n <> done, new, 0n), both), (turn_by(4n, 0n, rest, done, 0n, f0, {==}, h0), (turn_by(4n, 3n, rest, done, n1, f1, {==}, h1), (T.second({f2 == 1n : Nat}, Turn(4n, rest, 4n <> done, new, 0n), both), (O.other_had(4n, 5n, rest, done, n3, {==}, h3), (O.other_had(4n, 6n, rest, done, 0n, {==}, h4), low_had(4n, rest, done, low)))))))

def five_had3(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Five(5n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    Five(rest, 5n <> done, n1, n2, new, f0, f1, f2):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  (turn_by(5n, 0n, rest, done, 0n, f0, {==}, h0), (turn_by(5n, 3n, rest, done, n1, f1, {==}, h1), (turn_by(5n, 4n, rest, done, n2, f2, {==}, h2), (O.had(5n, rest, done, n3, new, h3, up), (O.other_had(5n, 6n, rest, done, 0n, {==}, h4), low_had(5n, rest, done, low))))))

def five_had4(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(6n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    Five(rest, 6n <> done, n1, n2, n3, f0, f1, f2):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  (turn_by(6n, 0n, rest, done, 0n, f0, {==}, h0), (turn_by(6n, 3n, rest, done, n1, f1, {==}, h1), (turn_by(6n, 4n, rest, done, n2, f2, {==}, h2), (O.other_had(6n, 5n, rest, done, n3, {==}, h3), (O.had(6n, rest, done, 0n, 0n, h4, {==}), low_had(6n, rest, done, low))))))

def five_slept1(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Five(3n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f1 == 1n : Nat}, Five(M.swap(rest), done, new, n2, n3, f0, 0n, f2)):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  +both = {turn_slept(3n, rest, done, n1, new, f1, down, h1) : M.Both({f1 == 1n : Nat}, Turn(3n, M.swap(rest), done, new, 0n))}
  (T.first({f1 == 1n : Nat}, Turn(3n, M.swap(rest), done, new, 0n), both), (turn_past(3n, 0n, rest, done, 0n, f0, {==}, h0), (T.second({f1 == 1n : Nat}, Turn(3n, M.swap(rest), done, new, 0n), both), (turn_past(3n, 4n, rest, done, n2, f2, {==}, h2), (O.other_slept(3n, 5n, rest, done, n3, {==}, h3), (O.other_slept(3n, 6n, rest, done, 0n, {==}, h4), low_slept(3n, rest, done, low)))))))

def five_slept2(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Five(4n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f2 == 1n : Nat}, Five(M.swap(rest), done, n1, new, n3, f0, f1, 0n)):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  +both = {turn_slept(4n, rest, done, n2, new, f2, down, h2) : M.Both({f2 == 1n : Nat}, Turn(4n, M.swap(rest), done, new, 0n))}
  (T.first({f2 == 1n : Nat}, Turn(4n, M.swap(rest), done, new, 0n), both), (turn_past(4n, 0n, rest, done, 0n, f0, {==}, h0), (turn_past(4n, 3n, rest, done, n1, f1, {==}, h1), (T.second({f2 == 1n : Nat}, Turn(4n, M.swap(rest), done, new, 0n), both), (O.other_slept(4n, 5n, rest, done, n3, {==}, h3), (O.other_slept(4n, 6n, rest, done, 0n, {==}, h4), low_slept(4n, rest, done, low)))))))

def five_slept3(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Five(5n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    Five(M.swap(rest), done, n1, n2, new, f0, f1, f2):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  (turn_past(5n, 0n, rest, done, 0n, f0, {==}, h0), (turn_past(5n, 3n, rest, done, n1, f1, {==}, h1), (turn_past(5n, 4n, rest, done, n2, f2, {==}, h2), (O.slept(5n, rest, done, n3, new, h3, down), (O.other_slept(5n, 6n, rest, done, 0n, {==}, h4), low_slept(5n, rest, done, low))))))

def five_woke1(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(todo, done, n1, n2, n3, f0, f1, f2)) ->
    Five(M.wake(Nat.is_eq(n1, 60n), 3n, todo), done, 0n, n2, n3, f0, L.count(M.wake(Nat.is_eq(n1, 60n), 3n, todo), 3n), f2):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  (turn_still(Nat.is_eq(n1, 60n), 3n, 0n, todo, done, 0n, f0, {==}, h0), (turn_woke(3n, todo, done, n1, f1, h1), (turn_still(Nat.is_eq(n1, 60n), 3n, 4n, todo, done, n2, f2, {==}, h2), (O.other_woke(Nat.is_eq(n1, 60n), 3n, 5n, todo, done, n3, {==}, h3), (O.other_woke(Nat.is_eq(n1, 60n), 3n, 6n, todo, done, 0n, {==}, h4), low_woke(Nat.is_eq(n1, 60n), 3n, todo, done, {==}, low))))))

def five_woke2(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(todo, done, n1, n2, n3, f0, f1, f2)) ->
    Five(M.wake(Nat.is_eq(n2, 60n), 4n, todo), done, n1, 0n, n3, f0, f1, L.count(M.wake(Nat.is_eq(n2, 60n), 4n, todo), 4n)):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  (turn_still(Nat.is_eq(n2, 60n), 4n, 0n, todo, done, 0n, f0, {==}, h0), (turn_still(Nat.is_eq(n2, 60n), 4n, 3n, todo, done, n1, f1, {==}, h1), (turn_woke(4n, todo, done, n2, f2, h2), (O.other_woke(Nat.is_eq(n2, 60n), 4n, 5n, todo, done, n3, {==}, h3), (O.other_woke(Nat.is_eq(n2, 60n), 4n, 6n, todo, done, 0n, {==}, h4), low_woke(Nat.is_eq(n2, 60n), 4n, todo, done, {==}, low))))))

def turn_again(+i: Nat, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, Nil{}, done, nap, f)) -> Turn(i, List.reverse.go(&2, Nat, done, Nil{}), Nil{}, nap, L.count(List.reverse.go(&2, Nat, done, Nil{}), i)):
  (a, b) = h
  (O.again(i, done, nap, a), {==})

def low_again(+done: +List<Nat>, h: M.Both(Unit, Or.All(~(x => small(x)), done))) -> M.Both(Or.All(~(x => small(x)), List.reverse.go(&2, Nat, done, Nil{})), Unit):
  (a, b) = h
  (Or.all_reverse(~(x => small(x)), done, Nil{}, b, Unit{}), Unit{})

# The next tick's order.
def five_again(+done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(Nil{}, done, n1, n2, n3, f0, f1, f2)) ->
    Five(List.reverse.go(&2, Nat, done, Nil{}), Nil{}, n1, n2, n3, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 3n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n)):
  (h0, (h1, (h2, (h3, (h4, low))))) = h
  (turn_again(0n, done, 0n, f0, h0), (turn_again(3n, done, n1, f1, h1), (turn_again(4n, done, n2, f2, h2), (O.again(5n, done, n3, h3), (O.again(6n, done, 0n, h4), low_again(done, low))))))

def bump0(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(1n, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))), Nat.add(Nat.add(1n, a), Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [a, b, c, d, e], Unit{}, {==})

def bump1(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(1n, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))), Nat.add(a, Nat.add(Nat.add(1n, b), Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [a, b, c, d, e], Unit{}, {==})

def bump2(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(1n, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))), Nat.add(a, Nat.add(b, Nat.add(Nat.add(1n, c), Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [a, b, c, d, e], Unit{}, {==})

def bump3(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(1n, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(Nat.add(1n, d), e))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}}}}}, [], [a, b, c, d, e], Unit{}, {==})

def bump4(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(1n, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n, e)))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{4n}}}}}}}, [], [a, b, c, d, e], Unit{}, {==})

def not_small(x: Nat, h: M.Yes(small(7n+x))) -> Empty:
  match x:
    case 0n:
      A.false_true(h)
    case 1n+y:
      A.false_true(h)

# How many are listed: no more than the five blocks.
def len_sum(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))), +p: T.Le(a, 1n), +q: T.Le(b, 1n), +r: T.Le(c, 1n), +s: T.Le(d, 1n), +t: T.Le(e, 1n)) -> T.Le(x, 5n):
  T.lin(T.Claim{T.V{0n}, T.K{5n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}], [x, a, b, c, d, e], (h, (p, (q, (r, (s, (t, Unit{})))))), {==})

def len_one(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +a2: Nat, +b2: Nat, +c2: Nat, +d2: Nat, +e2: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))),
  +g: T.Le(Nat.add(1n, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))), Nat.add(a2, Nat.add(b2, Nat.add(c2, Nat.add(d2, e2)))))) -> T.Le(Nat.add(1n, x), Nat.add(a2, Nat.add(b2, Nat.add(c2, Nat.add(d2, e2))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}], [x, a2, b2, c2, d2, e2, a, b, c, d, e], (h, (g, Unit{})), {==})

def len_five(xs: +List<Nat>, +h: Or.All(~(x => small(x)), xs)) -> T.Le(M.len(xs), Nat.add(L.count(xs, 0n), Nat.add(L.count(xs, 3n), Nat.add(L.count(xs, 4n), Nat.add(L.count(xs, 5n), L.count(xs, 6n)))))):
  match xs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      len_one(M.len(r), L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n), 1n+L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n), len_five(r, M.snd(M.Yes(small(0n)), Or.All(~(x => small(x)), r), h)), bump0(L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n)))
    case Con{3n, +r}:
      len_one(M.len(r), L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n), L.count(r, 0n), 1n+L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n), len_five(r, M.snd(M.Yes(small(3n)), Or.All(~(x => small(x)), r), h)), bump1(L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n)))
    case Con{4n, +r}:
      len_one(M.len(r), L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n), L.count(r, 0n), L.count(r, 3n), 1n+L.count(r, 4n), L.count(r, 5n), L.count(r, 6n), len_five(r, M.snd(M.Yes(small(4n)), Or.All(~(x => small(x)), r), h)), bump2(L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n)))
    case Con{5n, +r}:
      len_one(M.len(r), L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n), L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), 1n+L.count(r, 5n), L.count(r, 6n), len_five(r, M.snd(M.Yes(small(5n)), Or.All(~(x => small(x)), r), h)), bump3(L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n)))
    case Con{6n, +r}:
      len_one(M.len(r), L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n), L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), 1n+L.count(r, 6n), len_five(r, M.snd(M.Yes(small(6n)), Or.All(~(x => small(x)), r), h)), bump4(L.count(r, 0n), L.count(r, 3n), L.count(r, 4n), L.count(r, 5n), L.count(r, 6n)))
    case Con{1n, +r}:
      Empty.absurd(T.Le(M.len(Con{1n, r}), Nat.add(L.count(Con{1n, r}, 0n), Nat.add(L.count(Con{1n, r}, 3n), Nat.add(L.count(Con{1n, r}, 4n), Nat.add(L.count(Con{1n, r}, 5n), L.count(Con{1n, r}, 6n)))))), A.false_true(M.fst(M.Yes(small(1n)), Or.All(~(x => small(x)), r), h)))
    case Con{2n, +r}:
      Empty.absurd(T.Le(M.len(Con{2n, r}), Nat.add(L.count(Con{2n, r}, 0n), Nat.add(L.count(Con{2n, r}, 3n), Nat.add(L.count(Con{2n, r}, 4n), Nat.add(L.count(Con{2n, r}, 5n), L.count(Con{2n, r}, 6n)))))), A.false_true(M.fst(M.Yes(small(2n)), Or.All(~(x => small(x)), r), h)))
    case Con{7n+x, +r}:
      Empty.absurd(T.Le(M.len(Con{7n+x, r}), Nat.add(L.count(Con{7n+x, r}, 0n), Nat.add(L.count(Con{7n+x, r}, 3n), Nat.add(L.count(Con{7n+x, r}, 4n), Nat.add(L.count(Con{7n+x, r}, 5n), L.count(Con{7n+x, r}, 6n)))))), not_small(x, M.fst(M.Yes(small(7n+x)), Or.All(~(x => small(x)), r), h)))

def most_one(+x: Nat, +y: Nat, +h: {Nat.add(x, y) == 1n : Nat}) -> T.Le(x, 1n):
  A.le_trans(x, Nat.add(x, y), 1n, A.le_add_r(x, y), A.le_of_eq(Nat.add(x, y), 1n, h))

def most(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +h: O.Once(i, todo, done, nap)) -> T.Le(L.count(todo, i), 1n):
  most_one(L.count(todo, i), Nat.add(L.count(done, i), O.rests(nap)), h)

def turn_once(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, h: Turn(i, todo, done, nap, f)) -> O.Once(i, todo, done, nap):
  (a, b) = h
  a

def five_len(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(todo, done, n1, n2, n3, f0, f1, f2)) -> T.Le(M.len(todo), 5n):
  (h0, (h1, (h2, (h3, (h4, (low, l2)))))) = h
  len_sum(M.len(todo), L.count(todo, 0n), L.count(todo, 3n), L.count(todo, 4n), L.count(todo, 5n), L.count(todo, 6n), len_five(todo, low), most(0n, todo, done, 0n, turn_once(0n, todo, done, 0n, f0, h0)), most(3n, todo, done, n1, turn_once(3n, todo, done, n1, f1, h1)), most(4n, todo, done, n2, turn_once(4n, todo, done, n2, f2, h2)), most(5n, todo, done, n3, h3), most(6n, todo, done, 0n, h4))

