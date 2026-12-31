import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Final46Size.bend as Z
import ./LastAnyBuild.bend as Lb
import ./Rate.bend as R
import ./RuleCertain4.bend as Four
import ./RuleNamed.bend as N

# Final46.best_6x4 with two facts left as arguments: six, that the 6x4 works in every
# order itself (SwapFourBuilt.six_rule), and small, LastAnyBuild.SmallBuilt, that no small
# print of four smelters does. The laws in full are in Final46.bend.

# Copies n of print d, a tiles each, serve q in every building order, and no print in any
# number of copies that does so scores lower, or the same with fewer copies.
def Best(+q: R.Request, +d: B.Design, +a: Nat, +n: Nat) -> Type:
  Lb.BuiltRule(q, d, n) & ({F.area(d) == a : Nat} & F.Floor(Z.built, q, F.Plan{a, n}))

# The 6x4 works in every order at every rate up to 6 a second.
def Six() -> Type:
  @w:R.Rate -> @c:R.Rate -> @s:R.Rate -> N.More(w, R.Rate{9n, 1n}) -> R.Le(w, R.Rate{6n, 0n}) -> R.Le(w, c) -> R.Le(R.scale(2n, w), s) ->
    Lb.BuiltRule(R.Request{w, c, s}, Four.six_by_four(w), 1n)

def floor_6x4(small: Lb.SmallBuilt(), w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{9n, 1n}), +le: R.Le(w, R.Rate{6n, 0n})) -> F.Floor(Z.built, R.Request{w, c, s}, F.Plan{24n, 1n}):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(F.Floor(Z.built, R.Request{R.Rate{0n, p}, c, s}, F.Plan{24n, 1n}), A.true_false(more))
    case R.Rate{1n++a, +p}:
      Z.floor_built(small, a, p, c, s, N.smelters(a, p, c, s, 3n, more, R.trans(R.Rate{1n+a, p}, R.Rate{6n, 0n}, R.Rate{12n, 1n}, le, {==})))

# For more than 4.5 and up to 6 silicon a second the 6x4, built once, is the best print.
law best_6x4:
  for six: Six()
  for small: Lb.SmallBuilt()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Best(R.Request{w, c, s}, Four.six_by_four(w), 24n, 1n)

def best_6x4(six, small, w, c, s, more, le, coal, sand):
  (six(w, c, s, more, le, coal, sand), ({==}, floor_6x4(small, w, c, s, more, le)))
