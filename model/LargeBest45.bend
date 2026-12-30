import Base
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Flow.bend as Flow
import ./LargeBest.bend as L
import ./LargeNode.bend as N
import ./Rate.bend as R
import ./RuleCertain45.bend as C45
import ./RuleNamed.bend as Old
import ./Table.bend as X

# As LargeBest, for four and five smelters.
#
#   best_6x4   9/2 < w <= 6: one 6x4.     leak, last
#   best_7x4   6 < w <= 15/2: one 7x4.    leak, claim
#
# The open arguments are those of RuleCertain45, about small nodes only.

# 9/2 < w <= 6: one 6x4.
law best_6x4:
  for leak: Flow.NoLeak()
  for last: Flow.Last()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: Old.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, L.plain(C45.six_by_four(w)), 24n, 1n)

def best_6x4(leak, last, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, L.plain(C45.six_by_four(R.Rate{0n, p})), 24n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      L.from_old(a, p, c, s, C45.six_by_four(R.Rate{1n+a, p}), 4n,
        Old.smelters(a, p, c, s, 3n, L.more_than(R.Rate{1n+a, p}, Old.rate_of(3n), R.Rate{9n, 1n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(3n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{6n, 0n}, Old.rate_of(4n), le, {==})),
        24n, {==}, C45.best_6x4(leak, last, R.Rate{1n+a, p}, c, s, more, le, coal, sand))

# 6 < w <= 15/2: one 7x4.
law best_7x4:
  for claim: Up.AnyUp(X.chosen(5n), X.rate(150n))
  for leak: Flow.NoLeak()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: Old.More(w, R.Rate{6n, 0n})
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, L.plain(C45.seven_by_four(w)), 28n, 1n)

def best_7x4(claim, leak, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, L.plain(C45.seven_by_four(R.Rate{0n, p})), 28n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      L.from_old(a, p, c, s, C45.seven_by_four(R.Rate{1n+a, p}), 5n,
        Old.smelters(a, p, c, s, 4n, L.more_than(R.Rate{1n+a, p}, Old.rate_of(4n), R.Rate{6n, 0n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(4n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{15n, 1n}, Old.rate_of(5n), le, {==})),
        28n, {==}, C45.best_7x4(claim, leak, R.Rate{1n+a, p}, c, s, more, le, coal, sand))
