import Base
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBelt.bend as Five
import ./Flow.bend as Flow
import ./Rate.bend as R
import ./RuleCertain3.bend as Three
import ./RuleCertain4.bend as Four
import ./RuleCertain5.bend as Seven
import ./RuleNamed.bend as N
import ./Table.bend as X
import ./Tight.bend as Tight

# The best print for every request of up to 7.5 silicon a second that has the
# coal and sand for it, under the official law (Rule.works). w is the silicon a
# second. One copy is always enough:
#
#        0 < w <= 3/2    4x2     8 tiles   nothing open
#      3/2 < w <= 3      2x6    12 tiles   nothing open
#        3 < w <= 9/2    6x3    18 tiles   NoTight
#      9/2 < w <= 6      6x4    24 tiles   NoTight, Last
#        6 < w <= 15/2   7x4    28 tiles   NoTight, and that the 7x4 keeps up
#
#   answers    takes what is open for its own w and nothing more (Open).
#   answer_all takes the three open facts at once.

# ---- The answer as a function of w ----

# How many smelters w needs, from the four comparisons.
def count(a: Bool, b: Bool, c: Bool, d: Bool) -> Nat:
  match a b c d:
    case True{} _ _ _:
      1n
    case False{} True{} _ _:
      2n
    case False{} False{} True{} _:
      3n
    case False{} False{} False{} True{}:
      4n
    case False{} False{} False{} False{}:
      5n

def smelters(+w: R.Rate) -> Nat:
  count(R.is_le(w, R.Rate{3n, 1n}), R.is_le(w, R.Rate{3n, 0n}), R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))

# The print with k smelters, connected for w coal and 2 w sand a second.
def print_of(k: Nat, +w: R.Rate) -> B.Design:
  match k:
    case 0n:
      N.four_by_two(w)
    case 1n:
      N.four_by_two(w)
    case 2n:
      N.two_by_six(w)
    case 3n:
      Three.six_by_three(w)
    case 4n:
      Four.six_by_four(w)
    case 5n+r:
      Seven.seven_by_four(w)

def tiles_of(k: Nat) -> Nat:
  match k:
    case 0n:
      8n
    case 1n:
      8n
    case 2n:
      12n
    case 3n:
      18n
    case 4n:
      24n
    case 5n+r:
      28n

# What is still open for k smelters.
def Needs(k: Nat) -> Type:
  match k:
    case 0n:
      Unit
    case 1n:
      Unit
    case 2n:
      Unit
    case 3n:
      Tight.NoTight()
    case 4n:
      Tight.NoTight() & Flow.Last()
    case 5n+r:
      Tight.NoTight() & Up.AnyUp(Five.five(), X.rate(150n))

def design_for(+w: R.Rate) -> B.Design:
  print_of(smelters(w), w)

def tiles_for(+w: R.Rate) -> Nat:
  tiles_of(smelters(w))

def copies_for(w: R.Rate) -> Nat:
  1n

def Open(+w: R.Rate) -> Type:
  Needs(smelters(w))

# ---- The proof, one comparison after another ----

def Answer(+w: R.Rate, +c: R.Rate, +s: R.Rate, +k: Nat) -> Type:
  N.Best(R.Request{w, c, s}, print_of(k, w), tiles_of(k), 1n)

def over_four(+w: R.Rate, +c: R.Rate, +s: R.Rate, +le: R.Le(w, R.Rate{15n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s),
  +more: N.More(w, R.Rate{9n, 1n}), d: Bool, +e: {R.is_le(w, R.Rate{6n, 0n}) == d : Bool}, open: Needs(count(False{}, False{}, False{}, d))) ->
    Answer(w, c, s, count(False{}, False{}, False{}, d)):
  match d open:
    case True{} o:
      (tight, last) = o
      Four.best_6x4(tight, last, w, c, s, more, e, coal, sand)
    case False{} o:
      (tight, claim) = o
      Seven.best_7x4(claim, tight, w, c, s, e, le, coal, sand)

def over_two(+w: R.Rate, +c: R.Rate, +s: R.Rate, +le: R.Le(w, R.Rate{15n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s),
  +more: N.More(w, R.Rate{3n, 0n}), b: Bool, +e: {R.is_le(w, R.Rate{9n, 1n}) == b : Bool},
  open: Needs(count(False{}, False{}, b, R.is_le(w, R.Rate{6n, 0n})))) -> Answer(w, c, s, count(False{}, False{}, b, R.is_le(w, R.Rate{6n, 0n}))):
  match b:
    case True{}:
      Three.best_6x3(open, w, c, s, more, e, coal, sand)
    case False{}:
      over_four(w, c, s, le, coal, sand, e, R.is_le(w, R.Rate{6n, 0n}), {==}, open)

def over_one(+w: R.Rate, +c: R.Rate, +s: R.Rate, +le: R.Le(w, R.Rate{15n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s),
  +more: N.More(w, R.Rate{3n, 1n}), b: Bool, +e: {R.is_le(w, R.Rate{3n, 0n}) == b : Bool},
  open: Needs(count(False{}, b, R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n})))) ->
    Answer(w, c, s, count(False{}, b, R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))):
  match b:
    case True{}:
      N.best_two(w, c, s, more, e, coal, sand)
    case False{}:
      over_two(w, c, s, le, coal, sand, e, R.is_le(w, R.Rate{9n, 1n}), {==}, open)

def over_none(+w: R.Rate, +c: R.Rate, +s: R.Rate, +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}, +le: R.Le(w, R.Rate{15n, 1n}), +coal: R.Le(w, c),
  +sand: R.Le(R.scale(2n, w), s), b: Bool, +e: {R.is_le(w, R.Rate{3n, 1n}) == b : Bool},
  open: Needs(count(b, R.is_le(w, R.Rate{3n, 0n}), R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n})))) ->
    Answer(w, c, s, count(b, R.is_le(w, R.Rate{3n, 0n}), R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))):
  match b:
    case True{}:
      N.best_one(w, c, s, some, e, coal, sand)
    case False{}:
      over_one(w, c, s, le, coal, sand, e, R.is_le(w, R.Rate{3n, 0n}), {==}, open)

# ---- The laws ----

# A request wants w silicon a second, 0 < w <= 15/2, and has c coal and s sand a
# second, which are enough: w coal and 2 w sand. Then design_for(w) in
# copies_for(w) copies keeps the request however unevenly coal and sand arrive,
# it covers tiles_for(w) tiles, and no design in any number of copies that does
# the same scores lower, or as low with fewer copies.
law answers:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for open: Open(w)
  N.Best(R.Request{w, c, s}, design_for(w), tiles_for(w), copies_for(w))

def answers(w, c, s, some, le, coal, sand, open):
  over_none(w, c, s, some, le, coal, sand, R.is_le(w, R.Rate{3n, 1n}), {==}, open)

def needs_from(k: Nat, tight: Tight.NoTight(), last: Flow.Last(), five: Up.AnyUp(Five.five(), X.rate(150n))) -> Needs(k):
  match k:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Unit{}
    case 3n:
      tight
    case 4n:
      (tight, last)
    case 5n+r:
      (tight, five)

# The same with everything that is open given at once.
law answer_all:
  for tight: Tight.NoTight()
  for last: Flow.Last()
  for five: Up.AnyUp(Five.five(), X.rate(150n))
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, design_for(w), tiles_for(w), copies_for(w))

def answer_all(tight, last, five, w, c, s, some, le, coal, sand):
  answers(w, c, s, some, le, coal, sand, needs_from(smelters(w), tight, last, five))
