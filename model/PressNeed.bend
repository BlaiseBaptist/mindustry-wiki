import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./GenBest.bend as X
import ./Rate.bend as R
import ./Timing.bend as T

# More than 2/3 and up to 4/3 graphite a second needs two presses. Written by pre.py
# from need.src.

# What one press and what two presses make a second: 2/3 and 4/3.
def one() -> R.Rate:
  R.Rate{2n, 2n}

def two() -> R.Rate:
  R.Rate{4n, 2n}

# 60 in 90 ticks, as FloorTable.speed writes it.
def each() -> R.Rate:
  R.Rate{60n, 89n}

# More than one press makes is wanted.
def More(+w: R.Rate) -> Data:
  {R.is_le(w, one()) == False{} : Bool}


def ninety(+a: Nat) -> {Nat.mul(a, 90n) == Nat.mul(30n, Nat.mul(a, 3n)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, 90n), Nat.mul(90n, a), Nat.mul(30n, Nat.mul(a, 3n)), A.mul_comm(a, 90n),
    %Equal.sym(Nat, Nat.mul(a, 3n), Nat.mul(3n, a), A.mul_comm(a, 3n)) : {Nat.mul(90n, a) == Nat.mul(30n, _) : Nat}
      A.mul_assoc(30n, 3n, a))

def at_most(+a: Nat, +p: Nat, +h: T.Le(Nat.mul(a, 3n), Nat.mul(4n, 1n+p))) -> T.Le(F.ceil(Nat.mul(a, 90n), Nat.add(p, Nat.mul(59n, 1n+p))), 2n):
  F.ceil_least(Nat.mul(a, 90n), Nat.add(p, Nat.mul(59n, 1n+p)), 2n,
    T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Times{60n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Times{30n, T.V{2n}}}, T.Claim{T.Times{30n, T.V{2n}}, T.Times{30n, T.Times{4n, T.V{1n}}}}], [Nat.mul(a, 90n), 1n+p, Nat.mul(a, 3n)], (A.le_of_eq(Nat.mul(a, 90n), Nat.mul(30n, Nat.mul(a, 3n)), ninety(a)), (A.mul_le_mul_l(30n, Nat.mul(a, 3n), Nat.mul(4n, 1n+p), h), Unit{})), {==}))

def not_one(+a: Nat, +p: Nat, +e: {Nat.is_le(Nat.mul(a, 3n), Nat.mul(2n, 1n+p)) == False{} : Bool}, +few: T.Le(F.ceil(Nat.mul(a, 90n), Nat.add(p, Nat.mul(59n, 1n+p))), 1n)) -> Empty:
  +b = {A.mul_le_mul_r(F.ceil(Nat.mul(a, 90n), Nat.add(p, Nat.mul(59n, 1n+p))), 1n, Nat.mul(60n, 1n+p), few) : T.Le(Nat.mul(F.ceil(Nat.mul(a, 90n), Nat.add(p, Nat.mul(59n, 1n+p))), Nat.mul(60n, 1n+p)), Nat.mul(1n, Nat.mul(60n, 1n+p)))}
  A.false_true(Equal.trans(Bool, False{}, Nat.is_le(Nat.mul(a, 3n), Nat.mul(2n, 1n+p)), True{}, Equal.sym(Bool, Nat.is_le(Nat.mul(a, 3n), Nat.mul(2n, 1n+p)), False{}, e),
    R.le_mul_cancel(Nat.mul(a, 3n), Nat.mul(2n, 1n+p), 29n,
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{1n, T.Times{60n, T.V{4n}}}}, T.Claim{T.Times{30n, T.V{5n}}, T.V{2n}}, T.Claim{T.V{0n}, T.Times{30n, T.V{5n}}}, T.Claim{T.Times{30n, T.Times{2n, T.V{4n}}}, T.V{1n}}], [Nat.mul(Nat.mul(a, 3n), 30n), Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(a, 90n), Nat.mul(F.ceil(Nat.mul(a, 90n), Nat.add(p, Nat.mul(59n, 1n+p))), Nat.mul(60n, 1n+p)), 1n+p, Nat.mul(a, 3n)], (F.ceil_enough(Nat.mul(a, 90n), Nat.add(p, Nat.mul(59n, 1n+p))), (b, (A.le_of_eq(Nat.mul(30n, Nat.mul(a, 3n)), Nat.mul(a, 90n), Equal.sym(Nat, Nat.mul(a, 90n), Nat.mul(30n, Nat.mul(a, 3n)), ninety(a))), (A.le_of_eq(Nat.mul(Nat.mul(a, 3n), 30n), Nat.mul(30n, Nat.mul(a, 3n)), A.mul_comm(Nat.mul(a, 3n), 30n)), (A.le_of_eq(Nat.mul(30n, Nat.mul(2n, 1n+p)), Nat.mul(Nat.mul(2n, 1n+p), 30n), A.mul_comm(30n, Nat.mul(2n, 1n+p))), Unit{}))))), {==}))))

def is_two(c: Nat, le: T.Le(c, 2n), no: T.Le(c, 1n) -> Empty) -> {c == 2n : Nat}:
  match c:
    case 0n:
      Empty.absurd({0n == 2n : Nat}, no({==}))
    case 1n:
      Empty.absurd({1n == 2n : Nat}, no({==}))
    case 2n:
      {==}
    case 3n+b:
      Empty.absurd({3n+b == 2n : Nat}, A.false_true(le))

def needs_two(w: R.Rate, le: R.Le(w, two()), more: More(w)) -> {X.makers_for(w, each()) == 2n : Nat}:
  match w:
    case R.Rate{+a, +p}:
      +e = {more : {Nat.is_le(Nat.mul(a, 3n), Nat.mul(2n, 1n+p)) == False{} : Bool}}
      is_two(F.ceil(Nat.mul(a, 90n), Nat.add(p, Nat.mul(59n, 1n+p))), at_most(a, p, le), few => not_one(a, p, e, few))

