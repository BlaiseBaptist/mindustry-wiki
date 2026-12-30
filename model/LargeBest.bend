import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./Flow.bend as Flow
import ./LargeFloor.bend as Fl
import ./LargeNode.bend as N
import ./LargeRoom.bend as Ro
import ./Machine.bend as M
import ./Rate.bend as R
import ./RuleCertain3.bend as C3
import ./RuleCertain45.bend as C45
import ./RuleNamed.bend as Old
import ./RuleTop.bend as Top
import ./AnyUp.bend as Up
import ./Blocks.bend as B
import ./Table.bend as X

# The named silicon prints are still the best answers if a design may also have
# large power nodes and surge towers, any number of them and mixed with small
# nodes (LargeNode.works, LargeNode.Best).
#
#   best_one   0 < w <= 3/2 silicon a second: one 4x2.     Nothing open.
#   best_two   3/2 < w <= 3: one 2x6.                      Nothing open.
#   best_6x3   3 < w <= 9/2: one 6x3.                      leak
#   best_6x4   9/2 < w <= 6: one 6x4.                      leak, last
#   best_7x4   6 < w <= 15/2: one 7x4.                     leak, claim
#
# leak, last and claim are the open arguments of the old laws (RuleNamed,
# RuleCertain3, RuleCertain45), about designs with small nodes only: what is said
# here about large blocks needs none of them (LargeFloor.big_size).

# The print, written as a Wide with no large block.
def plain(d: B.Design) -> N.Wide:
  N.Wide{Nil{}, d}

def from_old(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +d: B.Design, +j: Nat, +need: {F.needed(F.ask(a, p, c, s)) == j : Nat}, +t: Nat, +win: M.Yes(F.wins(F.Plan{t, 1n}, F.lowest(~Ro.room, j))),
    b: Old.Best(F.ask(a, p, c, s), d, t, 1n)) -> N.Best(F.ask(a, p, c, s), plain(d), t, 1n):
  (w, more) = b
  (same, floor) = more
  (N.none_works(F.ask(a, p, c, s), d, 1n, w), (same, Fl.floor_all(a, p, c, s, j, need, F.Plan{t, 1n}, win, floor)))

# 0 < w <= 3/2: one 4x2.
law best_one:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{3n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, plain(Old.four_by_two(w)), 8n, 1n)

def best_one(w, c, s, some, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, plain(Old.four_by_two(R.Rate{0n, p})), 8n, 1n), A.false_true(some))
    case R.Rate{1n++a, +p}:
      from_old(a, p, c, s, Old.four_by_two(R.Rate{1n+a, p}), 1n,
        Old.smelters(a, p, c, s, 0n, {==}, R.trans(R.Rate{1n+a, p}, R.Rate{3n, 1n}, Old.rate_of(1n), le, {==})),
        8n, {==}, Old.best_one(R.Rate{1n+a, p}, c, s, some, le, coal, sand))

# 3/2 < w <= 3: one 2x6.
law best_two:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: Old.More(w, R.Rate{3n, 1n})
  for +le: R.Le(w, R.Rate{3n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, plain(Old.two_by_six(w)), 12n, 1n)

def best_two(w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, plain(Old.two_by_six(R.Rate{0n, p})), 12n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      from_old(a, p, c, s, Old.two_by_six(R.Rate{1n+a, p}), 2n,
        Old.smelters(a, p, c, s, 1n, C45.more_than(R.Rate{1n+a, p}, Old.rate_of(1n), R.Rate{3n, 1n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(1n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{3n, 0n}, Old.rate_of(2n), le, {==})),
        12n, {==}, Old.best_two(R.Rate{1n+a, p}, c, s, more, le, coal, sand))

# 3 < w <= 9/2: one 6x3.
law best_6x3:
  for leak: Flow.NoLeak()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: Old.More(w, R.Rate{3n, 0n})
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, plain(C3.six_by_three(w)), 18n, 1n)

def best_6x3(leak, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, plain(C3.six_by_three(R.Rate{0n, p})), 18n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      from_old(a, p, c, s, C3.six_by_three(R.Rate{1n+a, p}), 3n,
        Old.smelters(a, p, c, s, 2n, C45.more_than(R.Rate{1n+a, p}, Old.rate_of(2n), R.Rate{3n, 0n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(2n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{9n, 1n}, Old.rate_of(3n), le, {==})),
        18n, {==}, C3.best_6x3(leak, R.Rate{1n+a, p}, c, s, more, le, coal, sand))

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
  N.Best(R.Request{w, c, s}, plain(C45.six_by_four(w)), 24n, 1n)

def best_6x4(leak, last, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, plain(C45.six_by_four(R.Rate{0n, p})), 24n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      from_old(a, p, c, s, C45.six_by_four(R.Rate{1n+a, p}), 4n,
        Old.smelters(a, p, c, s, 3n, C45.more_than(R.Rate{1n+a, p}, Old.rate_of(3n), R.Rate{9n, 1n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(3n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{6n, 0n}, Old.rate_of(4n), le, {==})),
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
  N.Best(R.Request{w, c, s}, plain(C45.seven_by_four(w)), 28n, 1n)

def best_7x4(claim, leak, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, plain(C45.seven_by_four(R.Rate{0n, p})), 28n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      from_old(a, p, c, s, C45.seven_by_four(R.Rate{1n+a, p}), 5n,
        Old.smelters(a, p, c, s, 4n, C45.more_than(R.Rate{1n+a, p}, Old.rate_of(4n), R.Rate{6n, 0n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(4n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{15n, 1n}, Old.rate_of(5n), le, {==})),
        28n, {==}, C45.best_7x4(claim, leak, R.Rate{1n+a, p}, c, s, more, le, coal, sand))
