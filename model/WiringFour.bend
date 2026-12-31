import Base
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Certain.bend as C
import ./Final.bend as F
import ./FourPrint.bend as Print
import ./FourSmelters.bend as Run
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleCertain4.bend as Four
import ./RuleGenerate.bend as RG
import ./RuleNamed.bend as N
import ./RuleStep.bend as Step
import ./Supply.bend as Supply
import ./Table.bend as X
import ./WiringSix.bend as W

# That the 6x4 works at every rate over 4.5 and up to 6 silicon a second, with
# no open argument. RuleClosed.best_6x4 says it together with the size limit,
# which needs Flow.Last.

# As in WiringSix, the print stays a variable until the rate has been split.
law works_asked:
  for +t: X.Print
  for g: X.Core(120n, 4n, t)
  for again: X.Core(120n, 4n, t)
  for claim: Up.AnyUp(t, X.rate(120n))
  for +ins: {L.inlets(X.base_of(t)) == K.two_in(L.inlets(X.base_of(t))) : +List<P.Inlet>}
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  Rule.works(F.ask(a, p, c, s), X.design_of(t, F.ask(a, p, c, s), 1n), 1n)

def works_asked(t, g, again, claim, ins, a, p, c, s, fit, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 4n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 4n : Nat}}
  W.works_of(q, X.design_of(t, q, 1n), RG.works_any(120n, 4n, t, g, again, claim, ins, q, 1n, {==}, fit,
    Step.once(1n, q, 120n, N.one_enough(u, 119n, F.units_pos(q, {==}), C.upto(4n, u, e)), X.times_enough(120n, q, {==}, {==}))))

# The same for a rate w, 9/2 < w <= 6, with enough coal c and sand s.
law works_made:
  for +t: X.Print
  for g: X.Core(120n, 4n, t)
  for again: X.Core(120n, 4n, t)
  for claim: Up.AnyUp(t, X.rate(120n))
  for +ins: {L.inlets(X.base_of(t)) == K.two_in(L.inlets(X.base_of(t))) : +List<P.Inlet>}
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Rule.works(R.Request{w, c, s}, X.made(t, w, R.scale(2n, w)), 1n)

def works_made(t, g, again, claim, ins, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Rule.works(R.Request{R.Rate{0n, p}, c, s}, X.made(t, R.Rate{0n, p}, R.scale(2n, R.Rate{0n, p})), 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      W.runs_as(X.made(t, v, R.scale(2n, v)), X.design_of(t, F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), N.one_copy(t, v, c, s),
        works_asked(t, g, again, claim, ins, a, p, c, s, (coal, sand),
          N.smelters(a, p, c, s, 3n, more, R.trans(v, R.Rate{6n, 0n}, R.Rate{12n, 1n}, le, {==}))))

def core() -> X.Core(120n, 4n, Print.four()):
  X.core_of(4n, Print.four(), Print.good())

law works_6x4:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Rule.works(R.Request{w, c, s}, Four.six_by_four(w), 1n)

def works_6x4(w, c, s, more, le, coal, sand):
  W.runs_as(Four.six_by_four(w), X.made(Print.four(), w, R.scale(2n, w)), R.Request{w, c, s}, Four.design_four(w),
    works_made(Print.four(), core(), core(), Run.four_any(), {==}, w, c, s, more, le, coal, sand))
