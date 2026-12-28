import Base
import ../../Generate.bend as G
import ../../model/Finite.bend as F

# Reflection for Nat.is_eq, and a request-dependent predicate on lists.
def same(a: Nat, b: Nat, e: {Nat.is_eq(a, b) == True{} : Bool}) -> {a == b : Nat}:
  match a:
    case 0n:
      match b:
        case 0n:
          {==}
        case 1n+q:
          Empty.absurd({0n == 1n+q : Nat}, F.clash(False{}, {==}, e))
    case 1n+p:
      match b:
        case 0n:
          Empty.absurd({1n+p == 0n : Nat}, F.clash(False{}, {==}, e))
        case 1n+q:
          Equal.cong(Nat, Nat, n => 1n+n, p, q, same(p, q, e))

def equal(a: Nat) -> {Nat.is_eq(a, a) == True{} : Bool}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      equal(p)

def agree(+a: Nat, -b: Nat, e: {a == b : Nat}) -> {Nat.is_eq(a, b) == True{} : Bool}:
  %e : {Nat.is_eq(a, _) == True{} : Bool}
  equal(a)

def sum(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{h, t}:
      Nat.add(h, sum(t))

def pays(q: Nat, xs: +List<Nat>) -> Bool:
  Nat.is_eq(sum(xs), q)

# At most three coins of 2 or 5 that add up to q.
def Change(q: Nat, xs: +List<Nat>) -> Type:
  F.Within(Nat, xs, 3n, [2n, 5n]) & {sum(xs) == q : Nat}

def change_sound(+q: Nat, +xs: +List<Nat>, w: F.Within(Nat, xs, 3n, [2n, 5n]),
  e: {pays(q, xs) == True{} : Bool}) -> Change(q, xs):
  (w, same(sum(xs), q, e))

def change_complete(-q: Nat, +xs: +List<Nat>, p: Change(q, xs)) ->
    F.Within(Nat, xs, 3n, [2n, 5n]) & {pays(q, xs) == True{} : Bool}:
  (w, e) = p
  (w, agree(sum(xs), q, e))

def change(+q: Nat) -> G.decide(&xs:+List<Nat> -> Change(q, xs)):
  F.decide_lists(~Nat, ~Nat, ~pays, xs => Change(q, xs), q, 3n, [2n, 5n],
    xs => w => e => change_sound(q, xs, w, e), xs => p => change_complete(q, xs, p))

def coins(d: G.decide(&xs:+List<Nat> -> Change(9n, xs))) -> Maybe<&2, +List<Nat>>:
  match d:
    case Inl{w}:
      (xs, p) = w
      Some{xs}
    case Inr{no}:
      None{}

def pays_nine() -> {coins(change(9n)) == Some{[2n, 2n, 5n]} : Maybe<&2, +List<Nat>>}:
  {==}

def is_no(-P: Type, d: G.decide(P)) -> Bool:
  match d:
    case Inl{p}:
      False{}
    case Inr{no}:
      True{}

# 8 needs four coins, 3 is never payable, and zero coins pay 0.
def cannot_pay() -> {is_no(&xs:+List<Nat> -> Change(8n, xs), change(8n)) == True{} : Bool} &
    {is_no(&xs:+List<Nat> -> Change(3n, xs), change(3n)) == True{} : Bool} &
    {is_no(&xs:+List<Nat> -> Change(0n, xs), change(0n)) == False{} : Bool}:
  ({==}, {==}, {==})

# The refutation really applies to every list.
def refutes(-P: Type, d: G.decide(P), e: {is_no(P, d) == True{} : Bool}, p: P) -> Empty:
  match d:
    case Inl{x}:
      F.clash(False{}, {==}, e)
    case Inr{no}:
      no(p)

def never_three(p: &xs:+List<Nat> -> Change(3n, xs)) -> Empty:
  refutes(&xs:+List<Nat> -> Change(3n, xs), change(3n), {==}, p)

# A single value below a bound, with separate Data proofs joined by `both`.
def square(q: Nat, +x: Nat) -> Bool:
  Nat.is_eq(Nat.mul(x, x), q)

def Root(q: Nat, x: Nat) -> Data:
  F.Both({Nat.is_lt(x, 10n) == True{} : Bool}, {square(q, x) == True{} : Bool})

def small(-q: Nat, +x: Nat, p: Root(q, x)) -> F.In(Nat, x, F.below(10n)):
  (lt, e) = p
  F.in_below(10n, x, lt)

def exact(-q: Nat, -x: Nat, p: Root(q, x)) -> {square(q, x) == True{} : Bool}:
  (lt, e) = p
  e

def root(+q: Nat) -> G.decide(&x:Nat -> Root(q, x)):
  F.decide(~Nat, ~Nat, ~(q => x => square(q, x)), x => Root(q, x), q, F.below(10n),
    x => m => e => (F.below_in(10n, x, m), e),
    x => p => F.both(Nat, x => F.In(Nat, x, F.below(10n)), x => square(q, x), x => Root(q, x),
      x => p => small(q, x, p), x => p => exact(q, x, p), x, p))

def roots() -> {is_no(&x:Nat -> Root(49n, x), root(49n)) == False{} : Bool} &
    {is_no(&x:Nat -> Root(50n, x), root(50n)) == True{} : Bool} &
    {is_no(&x:Nat -> Root(100n, x), root(100n)) == True{} : Bool}:
  ({==}, {==}, {==})

# Enumerations.
def enumerations() -> {F.below(3n) == [0n, 1n, 2n] : +List<Nat>} &
    {F.pairs(Nat, Bool, [1n, 2n], [True{}, False{}]) ==
      [(1n, True{}), (1n, False{}), (2n, True{}), (2n, False{})] : +List<F.Both(Nat, Bool)>} &
    {F.lists(~Nat, 2n, [1n, 2n]) ==
      [[], [1n], [1n, 1n], [1n, 2n], [2n], [2n, 1n], [2n, 2n]] : +List<+List<Nat>>}:
  ({==}, {==}, {==})

# The hit found, with its proofs dropped.
def shown(-A: Data, -D: A -> Type, -f: A -> Bool, r: F.answer(A, D, f)) -> Maybe<&2, A>:
  match r:
    case Inl{hit}:
      (x, m, yes) = hit
      Some{x}
    case Inr{none}:
      None{}

def product(q: Nat, p: F.Both(Nat, Nat)) -> Bool:
  (a, +b) = p
  Nat.is_eq(Nat.mul(a, b), q)

def factors(+q: Nat) -> Maybe<&2, F.Both(Nat, Nat)>:
  shown(F.Both(Nat, Nat), p => F.In(F.Both(Nat, Nat), p, F.pairs(Nat, Nat, [2n, 3n], [4n, 5n])),
    p => product(q, p), F.find_pairs(~Nat, ~Nat, ~Nat, ~product, q, [2n, 3n], [4n, 5n]))

def factored() -> {factors(12n) == Some{(3n, 4n)} : Maybe<&2, F.Both(Nat, Nat)>} &
    {factors(20n) == None{} : Maybe<&2, F.Both(Nat, Nat)>}:
  ({==}, {==})

# There are 2^201 - 1 candidates. Only an early stop makes this check finish.
def deep() -> {shown(+List<Nat>, xs => F.Within(Nat, xs, 200n, [1n, 2n]), xs => pays(6n, xs),
    F.find_lists(~Nat, ~Nat, ~pays, 6n, 200n, [1n, 2n])) ==
      Some{[1n, 1n, 1n, 1n, 1n, 1n]} : Maybe<&2, +List<Nat>>}:
  {==}
