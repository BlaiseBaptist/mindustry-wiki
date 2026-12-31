import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./GenBest.bend as X
import ./PulvNeed.bend as N
import ./Rate.bend as R
import ./Timing.bend as T

# More than 9/2 and up to 6 sand a second needs four pulverizers. After PulvNeed of
# claude/bend2-pulver.

# What three pulverizers and what four make a second: 9/2 and 6.
def three() -> R.Rate:
  R.Rate{9n, 1n}

def four() -> R.Rate:
  R.Rate{12n, 1n}

# More than three pulverizers make is wanted.
def More(+w: R.Rate) -> Data:
  {R.is_le(w, three()) == False{} : Bool}

# 20 of the 40 in the makers' count are taken out of both sides.
def halves(+a: Nat) -> {Nat.mul(a, 40n) == Nat.mul(20n, Nat.mul(a, 2n)) : Nat}:
  N.forty(a, 20n, 2n, {==})

def at_most(+a: Nat, +p: Nat, +h: T.Le(Nat.mul(a, 2n), Nat.mul(12n, 1n+p))) -> T.Le(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), 4n):
  +g = {A.mul_le_mul_l(20n, Nat.mul(a, 2n), Nat.mul(12n, 1n+p), h) : T.Le(Nat.mul(20n, Nat.mul(a, 2n)), Nat.mul(20n, Nat.mul(12n, 1n+p)))}
  F.ceil_least(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p)), 4n,
    T.lin(T.Claim{T.V{0n}, T.Times{4n, T.Times{60n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{20n, T.Times{12n, T.V{1n}}}}],
      [Nat.mul(a, 40n), 1n+p, Nat.mul(20n, Nat.mul(a, 2n))],
      (A.le_of_eq(Nat.mul(a, 40n), Nat.mul(20n, Nat.mul(a, 2n)), halves(a)), (g, Unit{})), {==}))

def not_three(+a: Nat, +p: Nat, +e: {Nat.is_le(Nat.mul(a, 2n), Nat.mul(9n, 1n+p)) == False{} : Bool},
  +few: T.Le(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), 3n)) -> Empty:
  +c = {F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))) : Nat}
  +b = {A.mul_le_mul_r(c, 3n, Nat.mul(60n, 1n+p), few) : T.Le(Nat.mul(c, Nat.mul(60n, 1n+p)), Nat.mul(3n, Nat.mul(60n, 1n+p)))}
  +l = {Nat.mul(Nat.mul(a, 2n), 20n) : Nat}
  +r = {Nat.mul(Nat.mul(9n, 1n+p), 20n) : Nat}
  A.false_true(Equal.trans(Bool, False{}, Nat.is_le(Nat.mul(a, 2n), Nat.mul(9n, 1n+p)), True{}, Equal.sym(Bool, Nat.is_le(Nat.mul(a, 2n), Nat.mul(9n, 1n+p)), False{}, e),
    R.le_mul_cancel(Nat.mul(a, 2n), Nat.mul(9n, 1n+p), 19n,
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{3n, T.Times{60n, T.V{4n}}}}, T.Claim{T.Times{20n, T.V{5n}}, T.V{2n}}, T.Claim{T.V{0n}, T.Times{20n, T.V{5n}}}, T.Claim{T.Times{20n, T.Times{9n, T.V{4n}}}, T.V{1n}}],
        [l, r, Nat.mul(a, 40n), Nat.mul(c, Nat.mul(60n, 1n+p)), 1n+p, Nat.mul(a, 2n)],
        (F.ceil_enough(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), (b,
          (A.le_of_eq(Nat.mul(20n, Nat.mul(a, 2n)), Nat.mul(a, 40n), Equal.sym(Nat, Nat.mul(a, 40n), Nat.mul(20n, Nat.mul(a, 2n)), halves(a))),
          (A.le_of_eq(l, Nat.mul(20n, Nat.mul(a, 2n)), A.mul_comm(Nat.mul(a, 2n), 20n)),
          (A.le_of_eq(Nat.mul(20n, Nat.mul(9n, 1n+p)), r, A.mul_comm(20n, Nat.mul(9n, 1n+p))), Unit{}))))), {==}))))

def is_four(c: Nat, le: T.Le(c, 4n), no: T.Le(c, 3n) -> Empty) -> {c == 4n : Nat}:
  match c:
    case 0n:
      Empty.absurd({0n == 4n : Nat}, no({==}))
    case 1n:
      Empty.absurd({1n == 4n : Nat}, no({==}))
    case 2n:
      Empty.absurd({2n == 4n : Nat}, no({==}))
    case 3n:
      Empty.absurd({3n == 4n : Nat}, no({==}))
    case 4n:
      {==}
    case 5n+b:
      Empty.absurd({5n+b == 4n : Nat}, A.false_true(le))

def needs_four(w: R.Rate, le: R.Le(w, four()), more: More(w)) -> {X.makers_for(w, N.each()) == 4n : Nat}:
  match w:
    case R.Rate{+a, +p}:
      +e = {more : {Nat.is_le(Nat.mul(a, 2n), Nat.mul(9n, 1n+p)) == False{} : Bool}}
      is_four(F.ceil(Nat.mul(a, 40n), Nat.add(p, Nat.mul(59n, 1n+p))), at_most(a, p, le), few => not_three(a, p, e, few))
