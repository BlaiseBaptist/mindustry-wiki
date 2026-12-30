import Base
import ./AnyRuns.bend as Runs
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Final.bend as F
import ./FiveBelt.bend as Five
import ./FourPrint.bend as Four
import ./FourSmelters.bend as FourRun
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./Supply.bend as Supply
import ./Table.bend as X
import ./ThreeAny.bend as ThreeRun
import ./ThreeGood.bend as Three
import ./Yield.bend as Y
import ../Objective.bend as Obj
import ./Blocks.bend as B
import ./Law.bend as L
import ./RuleTop.bend as Top

# Copies of the proved prints, for requests that no single proved print serves.
#
# n copies of a print of a tiles score a * n * 1.2^(n-1) (Final). So whatever
# print is best at a rate can't score more than the copies below:
#
#   up to 12 silicon a second     two 6x4     24, 2 copies    57.6
#   up to 13.5                    three 6x3   18, 3 copies    77.76
#   up to 15                      three 6x4   24, 3 copies   103.68
#   up to 15, given AnyUp(7x4)    two 7x4     28, 2 copies    67.2

# ---- They meet the official law, in every number of copies that is enough ----

law sixfours:
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: X.Covers(q, Nat.mul(n, 120n))
  Rule.works(q, X.design_of(Four.four(), q, n), n)

def sixfours(q, n, want, fit, enough):
  Runs.core_any(120n, 4n, Four.four(), X.core_of(4n, Four.four(), Four.good()), X.core_of(4n, Four.four(), Four.good()),
    FourRun.four_any(), Four.ports(), q, n, want, fit, enough)

law sixthrees:
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: X.Covers(q, Nat.mul(n, 90n))
  Rule.works(q, X.design_of(Three.three(), q, n), n)

def sixthrees(q, n, want, fit, enough):
  Runs.core_any(90n, 3n, Three.three(), Three.core(), Three.core(), ThreeRun.three_any(), Three.ports(), q, n, want, fit, enough)

# Open: five, that the 7x4 keeps up at 7.5 a second for every arrival pattern.
law sevenfours:
  for five: Up.AnyUp(Five.five(), X.rate(150n))
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: X.Covers(q, Nat.mul(n, 150n))
  Rule.works(q, X.design_of(Five.five(), q, n), n)

def sevenfours(five, q, n, want, fit, enough):
  Runs.core_any(150n, 5n, Five.five(), Five.core(), Five.core(), five, Five.ports(), q, n, want, fit, enough)

# ---- In plain numbers: w silicon, c coal and s sand a second ----

# w at most top, a rate of u units, is what copies of u units in all have to cover.
def in_units(+w: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Rate, +u: Nat, le: R.Le(w, top), as: R.Le(top, R.Rate{u, 19n})) ->
    X.Covers(R.Request{w, c, s}, u):
  R.trans(w, top, R.Rate{u, 19n}, le, as)

# 0 < w <= 12: two copies of the 6x4, each with inlets for w/2 coal and w sand.
law two_sixfours:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: M.Yes(Nat.is_lt(0n, R.num(w)))
  for +le: R.Le(w, R.Rate{12n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Rule.works(R.Request{w, c, s}, X.design_of(Four.four(), R.Request{w, c, s}, 2n), 2n)

def two_sixfours(w, c, s, some, le, coal, sand):
  sixfours(R.Request{w, c, s}, 2n, some, (coal, sand), in_units(w, c, s, R.Rate{12n, 0n}, 240n, le, {==}))

# 0 < w <= 27/2: three copies of the 6x3.
law three_sixthrees:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: M.Yes(Nat.is_lt(0n, R.num(w)))
  for +le: R.Le(w, R.Rate{27n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Rule.works(R.Request{w, c, s}, X.design_of(Three.three(), R.Request{w, c, s}, 3n), 3n)

def three_sixthrees(w, c, s, some, le, coal, sand):
  sixthrees(R.Request{w, c, s}, 3n, some, (coal, sand), in_units(w, c, s, R.Rate{27n, 1n}, 270n, le, {==}))

# 0 < w <= 18: three copies of the 6x4.
law three_sixfours:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: M.Yes(Nat.is_lt(0n, R.num(w)))
  for +le: R.Le(w, R.Rate{18n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Rule.works(R.Request{w, c, s}, X.design_of(Four.four(), R.Request{w, c, s}, 3n), 3n)

def three_sixfours(w, c, s, some, le, coal, sand):
  sixfours(R.Request{w, c, s}, 3n, some, (coal, sand), in_units(w, c, s, R.Rate{18n, 0n}, 360n, le, {==}))

# 0 < w <= 15, given that the 7x4 keeps up: two copies of it.
law two_sevenfours:
  for five: Up.AnyUp(Five.five(), X.rate(150n))
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: M.Yes(Nat.is_lt(0n, R.num(w)))
  for +le: R.Le(w, R.Rate{15n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Rule.works(R.Request{w, c, s}, X.design_of(Five.five(), R.Request{w, c, s}, 2n), 2n)

def two_sevenfours(five, w, c, s, some, le, coal, sand):
  sevenfours(five, R.Request{w, c, s}, 2n, some, (coal, sand), in_units(w, c, s, R.Rate{15n, 0n}, 300n, le, {==}))

# ---- What one print must stay below ----

def heavier(+x: Nat, +y: Nat, +n: Nat, h: M.Yes(Nat.is_le(x, y))) -> M.Yes(Nat.is_le(Obj.weight(x, 1n, n), Obj.weight(y, 1n, n))):
  A.mul_le_mul_r(Nat.mul(x, Obj.lead(1n)), Nat.mul(y, Obj.lead(1n)), Obj.den(n), A.mul_le_mul_r(x, y, Obj.lead(1n), h))

# n copies of a tiles weigh less than one copy of x, so that copy doesn't beat them.
def no_beat(+x: Nat, +a: Nat, +n: Nat, more: M.Yes(Nat.is_lt(Obj.weight(a, n, 1n), Obj.weight(x, 1n, n))),
    b: F.Beats(F.Plan{x, 1n}, F.Plan{a, n})) -> Empty:
  match b:
    case Inl{lt}:
      A.lt_not_le(Obj.weight(a, n, 1n), Obj.weight(x, 1n, n), more, A.lt_le(Obj.weight(x, 1n, n), Obj.weight(a, n, 1n), lt))
    case Inr{(same, f)}:
      A.lt_not_le(Obj.weight(a, n, 1n), Obj.weight(x, 1n, n), more, A.le_of_eq(Obj.weight(x, 1n, n), Obj.weight(a, n, 1n), same))

# One copy that n copies of a tiles don't beat has at most m tiles, if they beat
# one of 1 + m.
def too_wide(+x: Nat, +m: Nat, +a: Nat, +n: Nat, +bar: M.Yes(Nat.is_lt(Obj.weight(a, n, 1n), Obj.weight(1n+m, 1n, n))),
    b: F.Beats(F.Plan{x, 1n}, F.Plan{a, n}), o: M.Yes(Nat.is_le(x, m)) | M.Yes(Nat.is_lt(m, x))) -> M.Yes(Nat.is_le(x, m)):
  match o:
    case Inl{le}:
      le
    case Inr{gt}:
      Empty.absurd(M.Yes(Nat.is_le(x, m)),
        no_beat(x, a, n, A.lt_le_trans(Obj.weight(a, n, 1n), Obj.weight(1n+m, 1n, n), Obj.weight(x, 1n, n), bar,
          heavier(1n+m, x, n, A.succ_le_of_lt(m, x, gt))), b))

def area_as(+x: Nat, -y: Nat, -a: Nat, -n: Nat, e: {y == a : Nat}, b: F.Beats(F.Plan{x, 1n}, F.Plan{y, n})) -> F.Beats(F.Plan{x, 1n}, F.Plan{a, n}):
  %e : F.Beats(F.Plan{x, 1n}, F.Plan{_, n})
  b

def tiles_of(+k: Nat, +p: X.Print, g: X.Good(k, p), +q: R.Request, +n: Nat) -> {F.area(X.design_of(p, q, n)) == X.area_in(p) : Nat}:
  X.area_core(Nat.mul(k, 30n), k, p, X.core_of(k, p, g), L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}), L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}))

# If one copy of d is best for q, and n copies of e meet the law for q, then d
# covers at most m tiles.
law at_most:
  for +m: Nat
  for +q: R.Request
  for +d: B.Design
  for +e: B.Design
  for +a: Nat
  for +n: Nat
  for +same: {F.area(e) == a : Nat}
  for +pn: M.Yes(Nat.is_lt(0n, n))
  for +bar: M.Yes(Nat.is_lt(Obj.weight(a, n, 1n), Obj.weight(1n+m, 1n, n)))
  for w: Rule.works(q, e, n)
  for best: F.Floor(Top.official, q, F.Plan{F.area(d), 1n})
  M.Yes(Nat.is_le(F.area(d), m))

def at_most(m, q, d, e, a, n, same, pn, bar, w, best):
  too_wide(F.area(d), m, a, n, bar, area_as(F.area(d), F.area(e), a, n, same, best(e, n, pn, w)), A.le_or_gt(F.area(d), m))

# One print that is best at some rate has at most
#   57 tiles up to 12 a second (two 6x4), 77 up to 13.5 (three 6x3) and 103 up to
#   18 (three 6x4). Given that the 7x4 keeps up: 67 up to 15.
law one_twelve:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: M.Yes(Nat.is_lt(0n, R.num(w)))
  for +le: R.Le(w, R.Rate{12n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for +d: B.Design
  for best: F.Floor(Top.official, R.Request{w, c, s}, F.Plan{F.area(d), 1n})
  M.Yes(Nat.is_le(F.area(d), 57n))

def one_twelve(w, c, s, some, le, coal, sand, d, best):
  +q = {R.Request{w, c, s} : R.Request}
  at_most(57n, q, d, X.design_of(Four.four(), q, 2n), 24n, 2n, tiles_of(4n, Four.four(), Four.good(), q, 2n), {==}, {==},
    two_sixfours(w, c, s, some, le, coal, sand), best)

law one_thirteen:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: M.Yes(Nat.is_lt(0n, R.num(w)))
  for +le: R.Le(w, R.Rate{27n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for +d: B.Design
  for best: F.Floor(Top.official, R.Request{w, c, s}, F.Plan{F.area(d), 1n})
  M.Yes(Nat.is_le(F.area(d), 77n))

def one_thirteen(w, c, s, some, le, coal, sand, d, best):
  +q = {R.Request{w, c, s} : R.Request}
  at_most(77n, q, d, X.design_of(Three.three(), q, 3n), 18n, 3n, tiles_of(3n, Three.three(), Three.good(), q, 3n), {==}, {==},
    three_sixthrees(w, c, s, some, le, coal, sand), best)

law one_eighteen:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: M.Yes(Nat.is_lt(0n, R.num(w)))
  for +le: R.Le(w, R.Rate{18n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for +d: B.Design
  for best: F.Floor(Top.official, R.Request{w, c, s}, F.Plan{F.area(d), 1n})
  M.Yes(Nat.is_le(F.area(d), 103n))

def one_eighteen(w, c, s, some, le, coal, sand, d, best):
  +q = {R.Request{w, c, s} : R.Request}
  at_most(103n, q, d, X.design_of(Four.four(), q, 3n), 24n, 3n, tiles_of(4n, Four.four(), Four.good(), q, 3n), {==}, {==},
    three_sixfours(w, c, s, some, le, coal, sand), best)

law one_fifteen:
  for five: Up.AnyUp(Five.five(), X.rate(150n))
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: M.Yes(Nat.is_lt(0n, R.num(w)))
  for +le: R.Le(w, R.Rate{15n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for +d: B.Design
  for best: F.Floor(Top.official, R.Request{w, c, s}, F.Plan{F.area(d), 1n})
  M.Yes(Nat.is_le(F.area(d), 67n))

def one_fifteen(five, w, c, s, some, le, coal, sand, d, best):
  +q = {R.Request{w, c, s} : R.Request}
  at_most(67n, q, d, X.design_of(Five.five(), q, 2n), 28n, 2n, tiles_of(5n, Five.five(), Five.good(), q, 2n), {==}, {==},
    two_sevenfours(five, w, c, s, some, le, coal, sand), best)
