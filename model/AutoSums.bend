import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Sums over a list with one number per entry, and what changing one entry does
# to them. The books of a print are such sums over its smelters and belts.

def tot(~E: Data, ~f: E -> Nat, xs: +List<E>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(f(x), tot(~E, ~f, r))

def size(~E: Data, xs: +List<E>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      1n+size(~E, r)

def or_else(~E: Data, x: Maybe<&2, E>, d: E) -> E:
  match x:
    case None{}:
      d
    case Some{y}:
      y

def is_some(~E: Data, x: Maybe<&2, E>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{y}:
      True{}

def some_is(~E: Data, +a: E, +b: E, +e: {Some{a} == Some{b} : Maybe<&2, E>}) -> {a == b : E}:
  Equal.cong(Maybe<&2, E>, E, x => or_else(~E, x, a), Some{a}, Some{b}, e)

def none_no(~E: Data, +b: E, +e: {None{} == Some{b} : Maybe<&2, E>}) -> Empty:
  A.false_true(Equal.cong(Maybe<&2, E>, Bool, x => is_some(~E, x), None{}, Some{b}, e))

# (a + b) + c = (c + b) + a
def turned(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(Nat.add(a, b), c) == Nat.add(Nat.add(c, b), a) : Nat}:
  A.le_antisym(Nat.add(Nat.add(a, b), c), Nat.add(Nat.add(c, b), a),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.V{1n}}, T.V{0n}}}, [], [a, b, c], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{1n}}, T.V{0n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [a, b, c], Unit{}, {==}))

# One more summand in front of both sides.
def deeper(+h: Nat, +a: Nat, +x: Nat, +b: Nat, +y: Nat, +e: {Nat.add(a, x) == Nat.add(b, y) : Nat}) ->
    {Nat.add(Nat.add(h, a), x) == Nat.add(Nat.add(h, b), y) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(h, a), x), Nat.add(h, Nat.add(a, x)), A.add_assoc(h, a, x)) : {_ == Nat.add(Nat.add(h, b), y) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(h, b), y), Nat.add(h, Nat.add(b, y)), A.add_assoc(h, b, y)) : {Nat.add(h, Nat.add(a, x)) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(h, z), Nat.add(a, x), Nat.add(b, y), e)

# Entry i was x and is y now: the new sum and f(x) are the old sum and f(y).
law tot_set:
  for ~E: Data
  for ~f: E -> Nat
  for xs: +List<E>
  for i: Nat
  for +x: E
  for +y: E
  for +e: {List.get(&2, E, xs, i) == Some{x} : Maybe<&2, E>}
  {Nat.add(tot(~E, ~f, List.set(&2, E, xs, i, y)), f(x)) == Nat.add(tot(~E, ~f, xs), f(y)) : Nat}

def tot_set(E, f, xs, i, x, y, e):
  match xs i:
    case Nil{} +i:
      Empty.absurd({Nat.add(0n, f(x)) == Nat.add(0n, f(y)) : Nat}, none_no(~E, x, e))
    case Con{+h, +r} 0n:
      %some_is(~E, h, x, e) : {Nat.add(Nat.add(f(y), tot(~E, ~f, r)), f(_)) == Nat.add(Nat.add(f(h), tot(~E, ~f, r)), f(y)) : Nat}
      turned(f(y), tot(~E, ~f, r), f(h))
    case Con{+h, +r} 1n++j:
      deeper(f(h), tot(~E, ~f, List.set(&2, E, r, j, y)), f(x), tot(~E, ~f, r), f(y), tot_set(~E, ~f, r, j, x, y, e))

# An entry is no more than the sum.
def tot_has(~E: Data, ~f: E -> Nat, xs: +List<E>, i: Nat, +x: E, +e: {List.get(&2, E, xs, i) == Some{x} : Maybe<&2, E>}) -> T.Le(f(x), tot(~E, ~f, xs)):
  match xs i:
    case Nil{} +i:
      Empty.absurd(T.Le(f(x), 0n), none_no(~E, x, e))
    case Con{+h, +r} 0n:
      %some_is(~E, h, x, e) : T.Le(f(_), Nat.add(f(h), tot(~E, ~f, r)))
      A.le_add_r(f(h), tot(~E, ~f, r))
    case Con{+h, +r} 1n++j:
      A.le_trans(f(x), tot(~E, ~f, r), Nat.add(f(h), tot(~E, ~f, r)), tot_has(~E, ~f, r, j, x, e), A.le_add_l(f(h), tot(~E, ~f, r)))

# ---- A fact about every entry ----

def Every(~E: Data, ~P: E -> Data, xs: +List<E>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(P(x), Every(~E, ~P, r))

def every_at(~E: Data, ~P: E -> Data, xs: +List<E>, i: Nat, +x: E, +a: Every(~E, ~P, xs), +e: {List.get(&2, E, xs, i) == Some{x} : Maybe<&2, E>}) -> P(x):
  match xs i:
    case Nil{} +i:
      Empty.absurd(P(x), none_no(~E, x, e))
    case Con{+h, +r} 0n:
      %some_is(~E, h, x, e) : P(_)
      M.fst(P(h), Every(~E, ~P, r), a)
    case Con{+h, +r} 1n++j:
      every_at(~E, ~P, r, j, x, M.snd(P(h), Every(~E, ~P, r), a), e)

def every_set(~E: Data, ~P: E -> Data, xs: +List<E>, i: Nat, +y: E, +a: Every(~E, ~P, xs), +p: P(y)) -> Every(~E, ~P, List.set(&2, E, xs, i, y)):
  match xs i:
    case Nil{} i:
      Unit{}
    case Con{+h, +r} 0n:
      (p, M.snd(P(h), Every(~E, ~P, r), a))
    case Con{+h, +r} 1n++j:
      (M.fst(P(h), Every(~E, ~P, r), a), every_set(~E, ~P, r, j, y, M.snd(P(h), Every(~E, ~P, r), a), p))

# If f is at most g at every entry, so are the sums.
law tot_most:
  for ~E: Data
  for ~f: E -> Nat
  for ~g: E -> Nat
  for xs: +List<E>
  for +a: Every(~E, ~(x => T.Le(f(x), g(x))), xs)
  T.Le(tot(~E, ~f, xs), tot(~E, ~g, xs))

def tot_most(E, f, g, xs, a):
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      A.add_le_add(f(h), g(h), tot(~E, ~f, r), tot(~E, ~g, r),
        M.fst(T.Le(f(h), g(h)), Every(~E, ~(x => T.Le(f(x), g(x))), r), a),
        tot_most(~E, ~f, ~g, r, M.snd(T.Le(f(h), g(h)), Every(~E, ~(x => T.Le(f(x), g(x))), r), a)))
