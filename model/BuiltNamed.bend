import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BuiltSmall.bend as Bs
import ./BuiltUp.bend as Bd
import ./Rate.bend as R
import ./RuleNamed.bend as N
import ./Table.bend as Tb
import ./Timing.bend as T

# The answers of RuleNamed, up to 3 silicon a second, with the promise a player
# needs: the print named is best, and it works in whatever order it is built.

def as_named(-d: B.Design, -e: B.Design, +q: R.Request, same: {d == e : B.Design}, w: Bd.works_built(q, e, 1n)) -> Bd.works_built(q, d, 1n):
  %Equal.sym(B.Design, d, e, same) : Bd.works_built(q, _, 1n)
  w

# At most 3/2 a second is at most 30 units, at most 3 a second 60.
def in_thirty(w: R.Rate, -c: R.Rate, -s: R.Rate, +h: R.Le(w, R.Rate{3n, 1n})) -> Tb.Covers(R.Request{w, c, s}, 30n):
  match w:
    case R.Rate{+a, +p}:
      T.lin(T.Claim{T.V{0n}, T.Times{30n, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{20n, T.V{1n}}}, T.Claim{T.Times{10n, T.Times{2n, T.V{1n}}}, T.Times{10n, T.V{3n}}}, T.Claim{T.Times{10n, T.V{3n}}, T.Times{10n, T.Times{3n, T.V{2n}}}}],
        [Nat.mul(a, 20n), a, 1n+p, Nat.mul(a, 2n)],
        (A.le_of_eq(Nat.mul(a, 20n), Nat.mul(20n, a), A.mul_comm(a, 20n)),
          (A.mul_le_mul_l(10n, Nat.mul(2n, a), Nat.mul(a, 2n), A.le_of_eq(Nat.mul(2n, a), Nat.mul(a, 2n), A.mul_comm(2n, a))),
            (A.mul_le_mul_l(10n, Nat.mul(a, 2n), Nat.mul(3n, 1n+p), h), Unit{}))), {==})

def in_sixty(w: R.Rate, -c: R.Rate, -s: R.Rate, +h: R.Le(w, R.Rate{3n, 0n})) -> Tb.Covers(R.Request{w, c, s}, 60n):
  match w:
    case R.Rate{+a, +p}:
      T.lin(T.Claim{T.V{0n}, T.Times{60n, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{20n, T.V{1n}}}, T.Claim{T.Times{20n, T.V{1n}}, T.Times{20n, T.V{3n}}}, T.Claim{T.Times{20n, T.V{3n}}, T.Times{20n, T.Times{3n, T.V{2n}}}}],
        [Nat.mul(a, 20n), a, 1n+p, Nat.mul(a, 1n)],
        (A.le_of_eq(Nat.mul(a, 20n), Nat.mul(20n, a), A.mul_comm(a, 20n)),
          (A.mul_le_mul_l(20n, a, Nat.mul(a, 1n), A.le_of_eq(a, Nat.mul(a, 1n), Equal.sym(Nat, Nat.mul(a, 1n), a, A.mul_one(a)))),
            (A.mul_le_mul_l(20n, Nat.mul(a, 1n), Nat.mul(3n, 1n+p), h), Unit{}))), {==})

# More than 3/2 is more than nothing.
def some_of(w: R.Rate, +more: N.More(w, R.Rate{3n, 1n})) -> Tb.positive(w):
  match w:
    case R.Rate{0n, +p}:
      Empty.absurd(Tb.positive(R.Rate{0n, p}), A.true_false(more))
    case R.Rate{1n+a, +p}:
      {==}

# 0 < w <= 3/2 silicon a second, for a request with enough coal and sand.
law best_one_built:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{3n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, N.four_by_two(w), 8n, 1n) & Bd.works_built(R.Request{w, c, s}, N.four_by_two(w), 1n)

def best_one_built(w, c, s, some, le, coal, sand):
  (N.best_one(w, c, s, some, le, coal, sand),
    as_named(N.four_by_two(w), Tb.design(1n, R.Request{w, c, s}, 1n), R.Request{w, c, s}, N.design_one(w, c, s),
      Bs.one_any_order(R.Request{w, c, s}, 1n, some, (coal, sand), in_thirty(w, c, s, le))))

# 3/2 < w <= 3.
law best_two_built:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 1n})
  for +le: R.Le(w, R.Rate{3n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, N.two_by_six(w), 12n, 1n) & Bd.works_built(R.Request{w, c, s}, N.two_by_six(w), 1n)

def best_two_built(w, c, s, more, le, coal, sand):
  (N.best_two(w, c, s, more, le, coal, sand),
    as_named(N.two_by_six(w), Tb.design(2n, R.Request{w, c, s}, 1n), R.Request{w, c, s}, N.design_two(w, c, s),
      Bs.two_any_order(R.Request{w, c, s}, 1n, some_of(w, more), (coal, sand), in_sixty(w, c, s, le))))
