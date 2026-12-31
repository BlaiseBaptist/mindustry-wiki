import Base
import ./Arith.bend as A
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# The visiting order of a print, for any number of blocks: each place is listed,
# was visited, or sleeps, and only one of the three.

# s: 1 if it sleeps.
type Place is Data:
  Place{i: Nat, s: Nat}

def Ord(ps: +List<Place>, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{Place{i, s}, r}:
      M.Both({Nat.add(s, Nat.add(L.count(todo, i), L.count(done, i))) == 1n : Nat}, Ord(r, todo, done))

def new(b: Bool, s1: Nat, s: Nat) -> Nat:
  match b:
    case True{}:
      s1
    case False{}:
      s

# Place i sleeps from now on (s1 = 1) or is awake.
def put(ps: +List<Place>, +i: Nat, +s1: Nat) -> +List<Place>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{Place{+j, s}, r}:
      Con{Place{j, new(Nat.is_eq(i, j), s1, s)}, put(r, i, s1)}

# ---- A visit ----

def one_on(+s: Nat, +o: Nat, +x: Nat, +y: Nat, +h: {Nat.add(s, Nat.add(Nat.add(o, x), y)) == 1n : Nat}) -> {Nat.add(s, Nat.add(x, Nat.add(o, y))) == 1n : Nat}:
  A.le_antisym(Nat.add(s, Nat.add(x, Nat.add(o, y))), 1n,
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.K{1n}}], [s, o, x, y], (A.le_of_eq(Nat.add(s, Nat.add(Nat.add(o, x), y)), 1n, h), Unit{}), {==}),
    T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}}], [s, o, x, y], (A.le_of_eq(1n, Nat.add(s, Nat.add(Nat.add(o, x), y)), Equal.sym(Nat, Nat.add(s, Nat.add(Nat.add(o, x), y)), 1n, h)), Unit{}), {==}))

# It is visited and stays awake.
def ord_on(ps: +List<Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Ord(ps, Con{i, rest}, done)) -> Ord(ps, rest, Con{i, done}):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Place{+j, +s}, r}:
      (e, t) = h
      (one_on(s, M.ones(Nat.is_eq(i, j)), L.count(rest, j), L.count(done, j), e), ord_on(r, i, rest, done, t))

def one_off(b: Bool, +s: Nat, +x: Nat, +y: Nat, +h: {Nat.add(s, Nat.add(Nat.add(M.ones(b), x), y)) == 1n : Nat}) -> {Nat.add(new(b, 1n, s), Nat.add(x, y)) == 1n : Nat}:
  match b:
    case False{}:
      h
    case True{}:
      A.le_antisym(Nat.add(1n, Nat.add(x, y)), 1n,
        T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}], [s, x, y], (A.le_of_eq(Nat.add(s, Nat.add(Nat.add(1n, x), y)), 1n, h), Unit{}), {==}), A.zero_le(Nat.add(x, y)))

# It is visited and falls asleep: the last of the list takes its place.
def ord_off(ps: +List<Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Ord(ps, Con{i, rest}, done)) -> Ord(put(ps, i, 1n), M.swap(rest), done):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Place{+j, +s}, r}:
      (e, t) = h
      ((%Equal.sym(Nat, L.count(M.swap(rest), j), L.count(rest, j), Or.count_swap(rest, j)) : {Nat.add(new(Nat.is_eq(i, j), 1n, s), Nat.add(_, L.count(done, j))) == 1n : Nat}
        one_off(Nat.is_eq(i, j), s, L.count(rest, j), L.count(done, j), e)), ord_off(r, i, rest, done, t))

# ---- A block is woken ----

def At(b: Bool, +s: Nat, +k: Nat) -> Data:
  match b:
    case True{}:
      {s == k : Nat}
    case False{}:
      Unit

# Place i has s = k.
def Slept(ps: +List<Place>, +i: Nat, +k: Nat) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{Place{j, s}, r}:
      M.Both(At(Nat.is_eq(i, j), s, k), Slept(r, i, k))

def add_swap(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  A.le_antisym(Nat.add(a, Nat.add(b, c)), Nat.add(b, Nat.add(a, c)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [a, b, c], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [a, b, c], Unit{}, {==}))

def count_end(xs: +List<Nat>, +i: Nat, +k: Nat) -> {L.count(List.append(&2, Nat, xs, [i]), k) == Nat.add(M.ones(Nat.is_eq(i, k)), L.count(xs, k)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(Nat, L.count(List.append(&2, Nat, r, [i]), k), Nat.add(M.ones(Nat.is_eq(i, k)), L.count(r, k)), count_end(r, i, k)) : {Nat.add(M.ones(Nat.is_eq(x, k)), _) == Nat.add(M.ones(Nat.is_eq(i, k)), Nat.add(M.ones(Nat.is_eq(x, k)), L.count(r, k))) : Nat}
      add_swap(M.ones(Nat.is_eq(x, k)), M.ones(Nat.is_eq(i, k)), L.count(r, k))

def one_woke(b: Bool, +s: Nat, +x: Nat, +y: Nat, +a: At(b, s, 1n), +h: {Nat.add(s, Nat.add(x, y)) == 1n : Nat}) -> {Nat.add(new(b, 0n, s), Nat.add(Nat.add(M.ones(b), x), y)) == 1n : Nat}:
  match b:
    case False{}:
      h
    case True{}:
      %a : {Nat.add(_, Nat.add(x, y)) == 1n : Nat}
      h

def one_kept(b: Bool, +s: Nat, +x: Nat, +a: At(b, s, 0n), +h: {Nat.add(s, x) == 1n : Nat}) -> {Nat.add(new(b, 0n, s), x) == 1n : Nat}:
  match b:
    case False{}:
      h
    case True{}:
      %a : {Nat.add(_, x) == 1n : Nat}
      h

def ord_woke(ps: +List<Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, a: Slept(ps, i, 1n), h: Ord(ps, rest, done)) -> Ord(put(ps, i, 0n), List.append(&2, Nat, rest, [i]), done):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Place{+j, +s}, r}:
      (a1, a2) = a
      (e, t) = h
      ((%Equal.sym(Nat, L.count(List.append(&2, Nat, rest, [i]), j), Nat.add(M.ones(Nat.is_eq(i, j)), L.count(rest, j)), count_end(rest, i, j)) : {Nat.add(new(Nat.is_eq(i, j), 0n, s), Nat.add(_, L.count(done, j))) == 1n : Nat}
        one_woke(Nat.is_eq(i, j), s, L.count(rest, j), L.count(done, j), a1, e)), ord_woke(r, i, rest, done, a2, t))

def ord_kept(ps: +List<Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, a: Slept(ps, i, 0n), h: Ord(ps, rest, done)) -> Ord(put(ps, i, 0n), rest, done):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Place{+j, +s}, r}:
      (a1, a2) = a
      (e, t) = h
      (one_kept(Nat.is_eq(i, j), s, Nat.add(L.count(rest, j), L.count(done, j)), a1, e), ord_kept(r, i, rest, done, a2, t))

# An item was put on belt i: it is awake, and listed if it slept.
def ord_wake(b: Bool, +ps: +List<Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +a: Slept(ps, i, M.ones(b)), +h: Ord(ps, rest, done)) -> Ord(put(ps, i, 0n), M.wake(b, i, rest), done):
  match b:
    case True{}:
      ord_woke(ps, i, rest, done, a, h)
    case False{}:
      ord_kept(ps, i, rest, done, a, h)

# ---- Who can be listed ----

def listed(ps: +List<Place>, +i: Nat) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{Place{j, s}, r}:
      Nat.is_eq(i, j) || listed(r, i)

def Only(+ps: +List<Place>, todo: +List<Nat>) -> Data:
  match todo:
    case Nil{}:
      Unit
    case Con{+i, r}:
      M.Both(M.Yes(listed(ps, i)), Only(ps, r))

def listed_or(b: Bool, x: Bool, y: Bool, +e: {x == y : Bool}) -> {(b || x) == (b || y) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      e

def listed_put(ps: +List<Place>, +i: Nat, +s: Nat, +k: Nat) -> {listed(put(ps, i, s), k) == listed(ps, k) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{Place{+j, +t}, +r}:
      listed_or(Nat.is_eq(k, j), listed(put(r, i, s), k), listed(r, k), listed_put(r, i, s, k))

def only_put(todo: +List<Nat>, +ps: +List<Place>, +i: Nat, +s: Nat, h: Only(ps, todo)) -> Only(put(ps, i, s), todo):
  match todo:
    case Nil{}:
      Unit{}
    case Con{+k, r}:
      (a, t) = h
      ((%Equal.sym(Bool, listed(put(ps, i, s), k), listed(ps, k), listed_put(ps, i, s, k)) : {_ == True{} : Bool}
        a), only_put(r, ps, i, s, t))

def only_end(xs: +List<Nat>, +ps: +List<Place>, +i: Nat, h: Only(ps, xs), +a: M.Yes(listed(ps, i))) -> Only(ps, List.append(&2, Nat, xs, [i])):
  match xs:
    case Nil{}:
      (a, Unit{})
    case Con{+k, r}:
      (b, t) = h
      (b, only_end(r, ps, i, t, a))

def only_wake(b: Bool, +ps: +List<Place>, +i: Nat, +rest: +List<Nat>, +h: Only(ps, rest), +a: M.Yes(listed(ps, i))) -> Only(ps, M.wake(b, i, rest)):
  match b:
    case True{}:
      only_end(rest, ps, i, h, a)
    case False{}:
      h

def only_back(xs: +List<Nat>, +ys: +List<Nat>, +ps: +List<Place>, h: Only(ps, xs), +g: Only(ps, ys)) -> Only(ps, List.reverse.go(&2, Nat, xs, ys)):
  match xs:
    case Nil{}:
      g
    case Con{+x, r}:
      (a, t) = h
      only_back(r, Con{x, ys}, ps, t, (a, g))

def only_swap_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>, +ps: +List<Place>, a: Only(ps, t), +b: M.Yes(listed(ps, h)), +g: Only(ps, acc)) -> Only(ps, M.swap.go(t, h, acc)):
  match t:
    case Nil{}:
      (b, only_back(acc, Nil{}, ps, g, Unit{}))
    case Con{+x, r}:
      (c, d) = a
      only_swap_go(r, x, Con{h, acc}, ps, d, c, (b, g))

def only_swap(xs: +List<Nat>, +ps: +List<Place>, h: Only(ps, xs)) -> Only(ps, M.swap(xs)):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, r}:
      (a, t) = h
      only_swap_go(r, x, Nil{}, ps, t, a, Unit{})

# ---- How long the list is ----

def len_end(xs: +List<Nat>, +i: Nat) -> {M.len(List.append(&2, Nat, xs, [i])) == 1n+M.len(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, M.len(List.append(&2, Nat, r, [i])), 1n+M.len(r), len_end(r, i))

def len_wake(b: Bool, +i: Nat, +xs: +List<Nat>) -> {M.len(M.wake(b, i, xs)) == Nat.add(M.ones(b), M.len(xs)) : Nat}:
  match b:
    case True{}:
      len_end(xs, i)
    case False{}:
      {==}

def len_back(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, Con{x, ys})), Nat.add(M.len(r), 1n+M.len(ys)), 1n+Nat.add(M.len(r), M.len(ys)), len_back(r, Con{x, ys}), A.add_succ(M.len(r), M.len(ys)))

def len_swap_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {M.len(M.swap.go(t, h, acc)) == Nat.add(1n+M.len(t), M.len(acc)) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, n => 1n+n, M.len(List.reverse.go(&2, Nat, acc, Nil{})), M.len(acc), Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(M.len(acc), 0n), M.len(acc), len_back(acc, Nil{}), A.add_zero(M.len(acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(M.swap.go(r, x, Con{h, acc})), Nat.add(1n+M.len(r), 1n+M.len(acc)), Nat.add(2n+M.len(r), M.len(acc)), len_swap_go(r, x, Con{h, acc}), A.add_succ(1n+M.len(r), M.len(acc)))

def len_swap(xs: +List<Nat>) -> {M.len(M.swap(xs)) == M.len(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, M.len(M.swap.go(t, h, Nil{})), Nat.add(1n+M.len(t), 0n), 1n+M.len(t), len_swap_go(t, h, Nil{}), A.add_zero(1n+M.len(t)))
