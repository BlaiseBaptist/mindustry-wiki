import Base
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Certain.bend as C
import ./Final.bend as F
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleCertain3.bend as Three
import ./RuleGenerate.bend as RG
import ./RuleNamed.bend as N
import ./RuleStep.bend as Step
import ./Supply.bend as Supply
import ./Table.bend as X
import ./ThreeAny.bend as Run
import ./ThreeGood.bend as Good

# That the 6x3 runs has no open argument
#
# RuleCertain3.best_6x3 says it together with the size limit, which needs Tight.NoTight.
# As there, the print stays a variable until the rate has been split: with the
# written design in the goal the kernel runs out of fuel.

def works_of(-q: R.Request, -d: B.Design, h: M.Yes(Nat.is_lt(0n, 1n)) & Rule.works(q, d, 1n)) -> Rule.works(q, d, 1n):
  (pos, w) = h
  w

def runs_as(-d: B.Design, -e: B.Design, +q: R.Request, same: {d == e : B.Design}, h: Rule.works(q, e, 1n)) -> Rule.works(q, d, 1n):
  %Equal.sym(B.Design, d, e, same) : Rule.works(q, _, 1n)
  h

law works_asked:
  for +t: X.Print
  for g: X.Core(90n, 3n, t)
  for again: X.Core(90n, 3n, t)
  for claim: Up.AnyUp(t, X.rate(90n))
  for +ins: {L.inlets(X.base_of(t)) == K.two_in(L.inlets(X.base_of(t))) : +List<P.Inlet>}
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  Rule.works(F.ask(a, p, c, s), X.design_of(t, F.ask(a, p, c, s), 1n), 1n)

def works_asked(t, g, again, claim, ins, a, p, c, s, fit, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 3n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 3n : Nat}}
  works_of(q, X.design_of(t, q, 1n), RG.works_any(90n, 3n, t, g, again, claim, ins, q, 1n, {==}, fit,
    Step.once(1n, q, 90n, N.one_enough(u, 89n, F.units_pos(q, {==}), C.upto(3n, u, e)), X.times_enough(90n, q, {==}, {==}))))

# The same for a rate w, 3 < w <= 9/2, with enough coal c and sand s.
law works_made:
  for +t: X.Print
  for g: X.Core(90n, 3n, t)
  for again: X.Core(90n, 3n, t)
  for claim: Up.AnyUp(t, X.rate(90n))
  for +ins: {L.inlets(X.base_of(t)) == K.two_in(L.inlets(X.base_of(t))) : +List<P.Inlet>}
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 0n})
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Rule.works(R.Request{w, c, s}, X.made(t, w, R.scale(2n, w)), 1n)

def works_made(t, g, again, claim, ins, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Rule.works(R.Request{R.Rate{0n, p}, c, s}, X.made(t, R.Rate{0n, p}, R.scale(2n, R.Rate{0n, p})), 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      runs_as(X.made(t, v, R.scale(2n, v)), X.design_of(t, F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), N.one_copy(t, v, c, s),
        works_asked(t, g, again, claim, ins, a, p, c, s, (coal, sand),
          N.smelters(a, p, c, s, 2n, Step.more_than(v, R.Rate{3n, 0n}, R.Rate{6n, 1n}, {==}, more), le)))

law works_6x3:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 0n})
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Rule.works(R.Request{w, c, s}, Three.six_by_three(w), 1n)

def works_6x3(w, c, s, more, le, coal, sand):
  runs_as(Three.six_by_three(w), X.made(Good.three(), w, R.scale(2n, w)), R.Request{w, c, s}, Three.design_three(w),
    works_made(Good.three(), Good.core(), Good.core(), Run.three_any(), {==}, w, c, s, more, le, coal, sand))
