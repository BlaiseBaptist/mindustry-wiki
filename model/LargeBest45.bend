import Base
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./FiveBelt.bend as Five
import ./Flow.bend as Flow
import ./LargeBest.bend as L
import ./LargeNode.bend as N
import ./Rate.bend as R
import ./RuleCertain4.bend as Four
import ./RuleCertain5.bend as Seven
import ./RuleClosed.bend as Closed
import ./RuleNamed.bend as Old
import ./Table.bend as X

# As LargeBest, for four and five smelters.
#
#   best_6x4   9/2 < w <= 6: one 6x4.     last
#   best_7x4   6 < w <= 15/2: one 7x4.    five
#
# The open arguments are those of RuleClosed, about small nodes only.

# 9/2 < w <= 6: one 6x4.
law best_6x4:
  for last: Flow.Last()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: Old.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, L.plain(Four.six_by_four(w)), 24n, 1n)

def best_6x4(last, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, L.plain(Four.six_by_four(R.Rate{0n, p})), 24n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      L.from_old(a, p, c, s, Four.six_by_four(R.Rate{1n+a, p}), 4n,
        Old.smelters(a, p, c, s, 3n, L.more_than(R.Rate{1n+a, p}, Old.rate_of(3n), R.Rate{9n, 1n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(3n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{6n, 0n}, Old.rate_of(4n), le, {==})),
        24n, {==}, Closed.best_6x4(last, R.Rate{1n+a, p}, c, s, more, le, coal, sand))

# 6 < w <= 15/2: one 7x4.
law best_7x4:
  for five: Up.AnyUp(Five.five(), X.rate(150n))
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: Old.More(w, R.Rate{6n, 0n})
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, L.plain(Seven.seven_by_four(w)), 28n, 1n)

def best_7x4(five, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, L.plain(Seven.seven_by_four(R.Rate{0n, p})), 28n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      L.from_old(a, p, c, s, Seven.seven_by_four(R.Rate{1n+a, p}), 5n,
        Old.smelters(a, p, c, s, 4n, L.more_than(R.Rate{1n+a, p}, Old.rate_of(4n), R.Rate{6n, 0n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(4n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{15n, 1n}, Old.rate_of(5n), le, {==})),
        28n, {==}, Closed.best_7x4(five, R.Rate{1n+a, p}, c, s, more, le, coal, sand))
