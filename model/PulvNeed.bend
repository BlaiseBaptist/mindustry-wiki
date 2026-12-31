import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./GenBest.bend as X
import ./Rate.bend as R
import ./Timing.bend as T

# More than 3/2 and up to 3 sand a second needs two pulverizers. Written by
# explore/pulver/proof/pre.py from need.src, after PressNeed of claude/bend2-graphite.

# What one pulverizer and what two make a second: 3/2 and 3.
def one() -> R.Rate:
  R.Rate{3n, 1n}

def two() -> R.Rate:
  R.Rate{3n, 0n}

# 60 in 40 ticks, as FloorTable.speed writes it.
def each() -> R.Rate:
  R.Rate{60n, 39n}

# More than one pulverizer makes is wanted.
def More(+w: R.Rate) -> Data:
  {R.is_le(w, one()) == False{} : Bool}


def forty(+a: Nat, +m: Nat, +i: Nat, +e: {Nat.mul(m, i) == 40n : Nat}) -> {Nat.mul(a, 40n) == Nat.mul(m, Nat.mul(a, i)) : Nat}:
  %e : {Nat.mul(a, _) == Nat.mul(m, Nat.mul(a, i)) : Nat}
  Equal.trans(Nat, Nat.mul(a, Nat.mul(m, i)), Nat.mul(Nat.mul(a, m), i), Nat.mul(m, Nat.mul(a, i)), Equal.sym(Nat, Nat.mul(Nat.mul(a, m), i), Nat.mul(a, Nat.mul(m, i)), A.mul_assoc(a, m, i)),
    %A.mul_comm(m, a) : {Nat.mul(_, i) == Nat.mul(m, Nat.mul(a, i)) : Nat}
      A.mul_assoc(m, a, i))

def at_most(+a: Nat, +p: Nat, +h: T.Le(Nat.mul(a, 1n), Nat.mul(3n, 1n+p))) -> T.Le(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), 2n):
  F.ceil_least(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p)), 2n,
    T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Times{60n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Times{40n, T.V{2n}}}, T.Claim{T.Times{40n, T.V{2n}}, T.Times{40n, T.Times{3n, T.V{1n}}}}], [Nat.mul(a, 40n), 1n+p, Nat.mul(a, 1n)], (A.le_of_eq(Nat.mul(a, 40n), Nat.mul(40n, Nat.mul(a, 1n)), forty(a, 40n, 1n, {==})), (A.mul_le_mul_l(40n, Nat.mul(a, 1n), Nat.mul(3n, 1n+p), h), Unit{})), {==}))

def not_one(+a: Nat, +p: Nat, +e: {Nat.is_le(Nat.mul(a, 2n), Nat.mul(3n, 1n+p)) == False{} : Bool}, +few: T.Le(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), 1n)) -> Empty:
  +b = {A.mul_le_mul_r(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), 1n, Nat.mul(60n, 1n+p), few) : T.Le(Nat.mul(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), Nat.mul(60n, 1n+p)), Nat.mul(1n, Nat.mul(60n, 1n+p)))}
  A.false_true(Equal.trans(Bool, False{}, Nat.is_le(Nat.mul(a, 2n), Nat.mul(3n, 1n+p)), True{}, Equal.sym(Bool, Nat.is_le(Nat.mul(a, 2n), Nat.mul(3n, 1n+p)), False{}, e),
    R.le_mul_cancel(Nat.mul(a, 2n), Nat.mul(3n, 1n+p), 19n,
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{1n, T.Times{60n, T.V{4n}}}}, T.Claim{T.Times{20n, T.V{5n}}, T.V{2n}}, T.Claim{T.V{0n}, T.Times{20n, T.V{5n}}}, T.Claim{T.Times{20n, T.Times{3n, T.V{4n}}}, T.V{1n}}], [Nat.mul(Nat.mul(a, 2n), 20n), Nat.mul(Nat.mul(3n, 1n+p), 20n), Nat.mul(a, 40n), Nat.mul(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), Nat.mul(60n, 1n+p)), 1n+p, Nat.mul(a, 2n)], (F.ceil_enough(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), (b, (A.le_of_eq(Nat.mul(20n, Nat.mul(a, 2n)), Nat.mul(a, 40n), Equal.sym(Nat, Nat.mul(a, 40n), Nat.mul(20n, Nat.mul(a, 2n)), forty(a, 20n, 2n, {==}))), (A.le_of_eq(Nat.mul(Nat.mul(a, 2n), 20n), Nat.mul(20n, Nat.mul(a, 2n)), A.mul_comm(Nat.mul(a, 2n), 20n)), (A.le_of_eq(Nat.mul(20n, Nat.mul(3n, 1n+p)), Nat.mul(Nat.mul(3n, 1n+p), 20n), A.mul_comm(20n, Nat.mul(3n, 1n+p))), Unit{}))))), {==}))))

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
      +e = {more : {Nat.is_le(Nat.mul(a, 2n), Nat.mul(3n, 1n+p)) == False{} : Bool}}
      is_two(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), at_most(a, p, le), few => not_one(a, p, e, few))

