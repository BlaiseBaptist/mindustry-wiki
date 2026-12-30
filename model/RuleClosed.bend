import Base
import ./AnyUp.bend as Up
import ./FiveBelt.bend as Five
import ./Flow.bend as Flow
import ./Rate.bend as R
import ./RuleAnswers.bend as Q
import ./RuleCertain3.bend as Three
import ./RuleCertain4.bend as Four
import ./RuleCertain5.bend as Seven
import ./RuleLeak.bend as Leak
import ./RuleNamed.bend as N
import ./Table.bend as X

# RuleCertain3, RuleCertain4, RuleCertain5 and RuleAnswers with the proof of
# Tight.NoTight (RuleLeak.no_tight) put in. w is the silicon a second.
#
#        0 < w <= 9/2    4x2, 2x6 and 6x3    nothing open
#      9/2 < w <= 6      6x4                 last: Flow.Last
#        6 < w <= 15/2   7x4                 five: the 7x4 keeps up at 7.5 a second

# 3 < w <= 9/2: the 6x3 of 18 tiles.
law best_6x3:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 0n})
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, Three.six_by_three(w), 18n, 1n)

def best_6x3(w, c, s, more, le, coal, sand):
  Three.best_6x3(Leak.no_tight(), w, c, s, more, le, coal, sand)

# 9/2 < w <= 6: the 6x4 of 24 tiles.
law best_6x4:
  for last: Flow.Last()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, Four.six_by_four(w), 24n, 1n)

def best_6x4(last, w, c, s, more, le, coal, sand):
  Four.best_6x4(Leak.no_tight(), last, w, c, s, more, le, coal, sand)

# 6 < w <= 15/2: the 7x4 of 28 tiles.
law best_7x4:
  for five: Up.AnyUp(Five.five(), X.rate(150n))
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{6n, 0n})
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, Seven.seven_by_four(w), 28n, 1n)

def best_7x4(five, w, c, s, more, le, coal, sand):
  Seven.best_7x4(five, Leak.no_tight(), w, c, s, more, le, coal, sand)

# What is still open for k smelters.
def Left(k: Nat) -> Type:
  match k:
    case 0n:
      Unit
    case 1n:
      Unit
    case 2n:
      Unit
    case 3n:
      Unit
    case 4n:
      Flow.Last()
    case 5n+r:
      Up.AnyUp(Five.five(), X.rate(150n))

def fill(k: Nat, left: Left(k)) -> Q.Needs(k):
  match k left:
    case 0n o:
      Unit{}
    case 1n o:
      Unit{}
    case 2n o:
      Unit{}
    case 3n o:
      Leak.no_tight()
    case 4n o:
      (Leak.no_tight(), o)
    case 5n+r o:
      (Leak.no_tight(), o)

# 0 < w <= 15/2: design, tiles and copies as functions of w.
law answers:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for left: Left(Q.smelters(w))
  N.Best(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w))

def answers(w, c, s, some, le, coal, sand, left):
  Q.answers(w, c, s, some, le, coal, sand, fill(Q.smelters(w), left))

def none_at(b: Bool, c: Bool, d: Bool) -> Left(Q.count(b, c, True{}, d)):
  match b c:
    case True{} _:
      Unit{}
    case False{} True{}:
      Unit{}
    case False{} False{}:
      Unit{}

def none_go(+w: R.Rate, b: Bool, c: Bool, +le: R.Le(w, R.Rate{9n, 1n}), d: Bool) -> Left(Q.count(b, c, R.is_le(w, R.Rate{9n, 1n}), d)):
  %Equal.sym(Bool, R.is_le(w, R.Rate{9n, 1n}), True{}, le) : Left(Q.count(b, c, _, d))
  none_at(b, c, d)

# 0 < w <= 9/2: the same with nothing open at all.
law answers_free:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w))

def answers_free(w, c, s, some, le, coal, sand):
  answers(w, c, s, some, R.trans(w, R.Rate{9n, 1n}, R.Rate{15n, 1n}, le, {==}), coal, sand,
    none_go(w, R.is_le(w, R.Rate{3n, 1n}), R.is_le(w, R.Rate{3n, 0n}), le, R.is_le(w, R.Rate{6n, 0n})))
