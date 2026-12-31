import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BuiltNamed.bend as Bn
import ./Certain.bend as C
import ./Final.bend as F
import ./LastAnyBuild.bend as Lb
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./RuleAnswers.bend as Q
import ./RuleCertain3.bend as Three
import ./RuleNamed.bend as N
import ./RuleStep.bend as Step
import ./SandBuilt.bend as Sd
import ./SandPrints.bend as Sp
import ./SandRule.bend as Sr
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./ThreeGood.bend as G
import ./Yield.bend as Y

# Up to 4.5 silicon a second the 4x2, the 2x6 and the 6x3 meet the official law in every
# building order, with their tiles, inlets and outlets listed in any order (low_rule).

# In n copies that together make enough.
def one_rule(q: R.Request, +n: Nat, +want: Y.Wants(q), fit: Supply.Fits(q), +enough: Tb.Covers(q, Nat.mul(n, 30n))) -> Lb.BuiltRule(q, Tb.design_of(Tb.chosen(1n), q, n), n):
  match q:
    case R.Request{+w, +cb, +sb}:
      (+x, +y) = fit
      +i = {R.Request{w, cb, sb} : R.Request}
      +j = {M.split(i, Nat.sub(n, 1n)) : R.Request}
      Sd.built_rule(Sp.one(), i, n, L.use(j, M.Coal{}), L.use(j, M.Sand{}), {==}, {==},
        Sr.coal_rule(30n, 1n, Sp.one(), Sp.filed_one(), Tb.core(1n, {==}), Tb.core(1n, {==}), Sp.one_coal(), Sp.one_order(), i, n, want, (x, y), enough),
        Sr.sand_rule(30n, 1n, Sp.one(), Sp.filed_one(), Tb.core(1n, {==}), Tb.core(1n, {==}), Sp.one_sand(), Sp.one_turned(), Sp.one_carries(), Sp.one_fair(), i, n, want, (x, y), enough))

def two_rule(q: R.Request, +n: Nat, +want: Y.Wants(q), fit: Supply.Fits(q), +enough: Tb.Covers(q, Nat.mul(n, 60n))) -> Lb.BuiltRule(q, Tb.design_of(Tb.chosen(2n), q, n), n):
  match q:
    case R.Request{+w, +cb, +sb}:
      (+x, +y) = fit
      +i = {R.Request{w, cb, sb} : R.Request}
      +j = {M.split(i, Nat.sub(n, 1n)) : R.Request}
      Sd.built_rule(Sp.two(), i, n, L.use(j, M.Coal{}), L.use(j, M.Sand{}), {==}, {==},
        Sr.coal_rule(60n, 2n, Sp.two(), Sp.filed_two(), Tb.core(2n, {==}), Tb.core(2n, {==}), Sp.two_coal(), Sp.two_order(), i, n, want, (x, y), enough),
        Sr.sand_rule(60n, 2n, Sp.two(), Sp.filed_two(), Tb.core(2n, {==}), Tb.core(2n, {==}), Sp.two_sand(), Sp.two_turned(), Sp.two_carries(), Sp.two_fair(), i, n, want, (x, y), enough))

def three_rule(q: R.Request, +n: Nat, +want: Y.Wants(q), fit: Supply.Fits(q), +enough: Tb.Covers(q, Nat.mul(n, 90n))) -> Lb.BuiltRule(q, Tb.design_of(G.three(), q, n), n):
  match q:
    case R.Request{+w, +cb, +sb}:
      (+x, +y) = fit
      +i = {R.Request{w, cb, sb} : R.Request}
      +j = {M.split(i, Nat.sub(n, 1n)) : R.Request}
      Sd.built_rule(Sp.three(), i, n, L.use(j, M.Coal{}), L.use(j, M.Sand{}), {==}, {==},
        Sr.coal_rule(90n, 3n, Sp.three(), Sp.filed_three(), G.core(), G.core(), Sp.three_coal(), Sp.three_order(), i, n, want, (x, y), enough),
        Sr.sand_rule(90n, 3n, Sp.three(), Sp.filed_three(), G.core(), G.core(), Sp.three_sand(), Sp.three_turned(), Sp.three_carries(), Sp.three_fair(), i, n, want, (x, y), enough))

def in_ninety(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}) -> Tb.Covers(F.ask(a, p, c, s), Nat.mul(1n, 90n)):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = F.units(q)
  +e = {C.units_are(a, p, c, s, 3n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 3n : Nat}}
  Step.once(1n, q, 90n, N.one_enough(u, 89n, F.units_pos(q, {==}), C.upto(3n, u, e)), Tb.times_enough(90n, q, {==}, {==}))

def three_go(w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{3n, 0n}), +le: R.Le(w, R.Rate{9n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) -> Lb.BuiltRule(R.Request{w, c, s}, Three.six_by_three(w), 1n):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Lb.BuiltRule(R.Request{R.Rate{0n, p}, c, s}, Three.six_by_three(R.Rate{0n, p}), 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      +q = {F.ask(a, p, c, s) : R.Request}
      %Equal.sym(B.Design, Three.six_by_three(v), Tb.design_of(G.three(), q, 1n), N.one_copy(G.three(), v, c, s)) : Lb.BuiltRule(q, _, 1n)
      three_rule(q, 1n, {==}, (coal, sand), in_ninety(a, p, c, s, N.smelters(a, p, c, s, 2n, Step.more_than(v, R.Rate{3n, 0n}, R.Rate{6n, 1n}, {==}, more), le)))

def one_go(+w: R.Rate, +c: R.Rate, +s: R.Rate, +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}, +le: R.Le(w, R.Rate{3n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) -> Lb.BuiltRule(R.Request{w, c, s}, N.four_by_two(w), 1n):
  %Equal.sym(B.Design, N.four_by_two(w), Tb.design(1n, R.Request{w, c, s}, 1n), N.design_one(w, c, s)) : Lb.BuiltRule(R.Request{w, c, s}, _, 1n)
  one_rule(R.Request{w, c, s}, 1n, some, (coal, sand), Bn.in_thirty(w, c, s, le))

def two_go(+w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{3n, 1n}), +le: R.Le(w, R.Rate{3n, 0n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) -> Lb.BuiltRule(R.Request{w, c, s}, N.two_by_six(w), 1n):
  %Equal.sym(B.Design, N.two_by_six(w), Tb.design(2n, R.Request{w, c, s}, 1n), N.design_two(w, c, s)) : Lb.BuiltRule(R.Request{w, c, s}, _, 1n)
  two_rule(R.Request{w, c, s}, 1n, Bn.some_of(w, more), (coal, sand), Bn.in_sixty(w, c, s, le))

def Own(+w: R.Rate, +c: R.Rate, +s: R.Rate, +k: Nat) -> Type:
  Lb.BuiltRule(R.Request{w, c, s}, Q.print_of(k, w), 1n)

def over_two(+w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{3n, 0n}), +le: R.Le(w, R.Rate{9n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) -> Own(w, c, s, Q.count(False{}, False{}, R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))):
  %Equal.sym(Bool, R.is_le(w, R.Rate{9n, 1n}), True{}, le) : Own(w, c, s, Q.count(False{}, False{}, _, R.is_le(w, R.Rate{6n, 0n})))
  three_go(w, c, s, more, le, coal, sand)

def over_one(b: Bool, +w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{3n, 1n}), +e: {R.is_le(w, R.Rate{3n, 0n}) == b : Bool}, +le: R.Le(w, R.Rate{9n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) ->
    Own(w, c, s, Q.count(False{}, b, R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))):
  match b:
    case True{}:
      two_go(w, c, s, more, e, coal, sand)
    case False{}:
      over_two(w, c, s, e, le, coal, sand)

def over_none(b: Bool, +w: R.Rate, +c: R.Rate, +s: R.Rate, +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}, +e: {R.is_le(w, R.Rate{3n, 1n}) == b : Bool}, +le: R.Le(w, R.Rate{9n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) ->
    Own(w, c, s, Q.count(b, R.is_le(w, R.Rate{3n, 0n}), R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))):
  match b:
    case True{}:
      one_go(w, c, s, some, e, coal, sand)
    case False{}:
      over_one(R.is_le(w, R.Rate{3n, 0n}), w, c, s, e, {==}, le, coal, sand)

# For at most 4.5 silicon a second the print of RuleAnswers works in whatever order its
# blocks are built and its tiles, inlets and outlets are listed.
law low_rule:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Lb.BuiltRule(R.Request{w, c, s}, Q.design_for(w), Q.copies_for(w))

def low_rule(w, c, s, some, le, coal, sand):
  over_none(R.is_le(w, R.Rate{3n, 1n}), w, c, s, some, {==}, le, coal, sand)
