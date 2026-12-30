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
import ./RuleNamed.bend as Old
import ./RuleTop.bend as Top
import ./Blocks.bend as B

# The named silicon prints are still the best answers if a design may also have
# large power nodes and surge towers, any number of them and mixed with small
# nodes (LargeNode.works, LargeNode.Best).
#
#   best_one   0 < w <= 3/2 silicon a second: one 4x2.     Nothing open.
#   best_two   3/2 < w <= 3: one 2x6.                      Nothing open.
#   best_6x3   3 < w <= 9/2: one 6x3.                      leak
#   best_6x4, best_7x4   up to 15/2: in LargeBest45.
#
# leak is the open argument of the old law (RuleCertain3), about designs with small
# nodes only: what is said here about large blocks doesn't need it
# (LargeFloor.big_size).

# r is less than t, so what is more than t is more than r.
def more_than(+w: R.Rate, +r: R.Rate, +t: R.Rate, b: Bool, +e: {R.is_le(w, r) == b : Bool}, +le: R.Le(r, t), +more: Old.More(w, t)) -> Old.More(w, r):
  match b:
    case False{}:
      e
    case True{}:
      Empty.absurd(Old.More(w, r), A.true_false(Equal.trans(Bool, True{}, R.is_le(w, t), False{}, Equal.sym(Bool, R.is_le(w, t), True{}, R.trans(w, r, t, e, le)), more)))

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
        Old.smelters(a, p, c, s, 1n, more_than(R.Rate{1n+a, p}, Old.rate_of(1n), R.Rate{3n, 1n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(1n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{3n, 0n}, Old.rate_of(2n), le, {==})),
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
        Old.smelters(a, p, c, s, 2n, more_than(R.Rate{1n+a, p}, Old.rate_of(2n), R.Rate{3n, 0n}, R.is_le(R.Rate{1n+a, p}, Old.rate_of(2n)), {==}, {==}, more), R.trans(R.Rate{1n+a, p}, R.Rate{9n, 1n}, Old.rate_of(3n), le, {==})),
        18n, {==}, C3.best_6x3(leak, R.Rate{1n+a, p}, c, s, more, le, coal, sand))
