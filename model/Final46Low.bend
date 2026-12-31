import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BuiltBig.bend as Bb
import ./BuiltNamed.bend as Bn
import ./BuiltSmall.bend as Bs
import ./BuiltUp.bend as Bd
import ./Certain.bend as C
import ./Final.bend as F
import ./LastAnyBuild.bend as Lb
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./RuleAnswers.bend as Q
import ./RuleCertain3.bend as Three
import ./RuleNamed.bend as N
import ./RuleStep.bend as Step
import ./Supply.bend as Supply
import ./SwapAny.bend as An
import ./SwapOrders.bend as Od
import ./Table.bend as Tb
import ./ThreeGood.bend as G

# Up to 4.5 silicon a second the 4x2, the 2x6 and the 6x3 meet the official law in every
# building order, with their tiles and outlets listed in any order (low_loose). The two
# inlets keep the order of the file: see Final46.bend.

# d in n copies meets the official law in whatever order its blocks are built, those outside
# its ports too, and in whatever order the file lists its tiles and outlets.
def Loose(+q: R.Request, +d: B.Design, +n: Nat) -> Type:
  @+us:+List<B.Tile> -> @+h:M.Yes(Lb.rearranged(B.tiles_of(d), us)) -> @+os:+List<P.Outlet> -> @+g:M.Yes(Lb.outlets_mixed(Lb.outlets(d), os)) ->
    Bd.works_built(q, Lb.laid(d, us, L.inlets(d), os), n)

def loose(+q: R.Request, +d: B.Design, +n: Nat, +s: M.Yes(An.neat(d)), w: Bd.works_built(q, d, n)) -> Loose(q, d, n):
  +us => +h => +os => +g => Od.any_names(q, d, n, us, os, h, g, s, w)

def in_ninety(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}) -> Tb.Covers(F.ask(a, p, c, s), Nat.mul(1n, 90n)):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = F.units(q)
  +e = {C.units_are(a, p, c, s, 3n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 3n : Nat}}
  Step.once(1n, q, 90n, N.one_enough(u, 89n, F.units_pos(q, {==}), C.upto(3n, u, e)), Tb.times_enough(90n, q, {==}, {==}))

def three_loose(w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{3n, 0n}), +le: R.Le(w, R.Rate{9n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) -> Loose(R.Request{w, c, s}, Three.six_by_three(w), 1n):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Loose(R.Request{R.Rate{0n, p}, c, s}, Three.six_by_three(R.Rate{0n, p}), 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      +q = {F.ask(a, p, c, s) : R.Request}
      loose(q, Three.six_by_three(v), 1n, {==}, Bn.as_named(Three.six_by_three(v), Tb.design_of(G.three(), q, 1n), q, N.one_copy(G.three(), v, c, s),
        Bb.three_any_order(q, 1n, {==}, (coal, sand), in_ninety(a, p, c, s, N.smelters(a, p, c, s, 2n, Step.more_than(v, R.Rate{3n, 0n}, R.Rate{6n, 1n}, {==}, more), le)))))

def one_loose(+w: R.Rate, +c: R.Rate, +s: R.Rate, +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}, +le: R.Le(w, R.Rate{3n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) -> Loose(R.Request{w, c, s}, N.four_by_two(w), 1n):
  loose(R.Request{w, c, s}, N.four_by_two(w), 1n, {==}, Bn.as_named(N.four_by_two(w), Tb.design(1n, R.Request{w, c, s}, 1n), R.Request{w, c, s}, N.design_one(w, c, s),
    Bs.one_any_order(R.Request{w, c, s}, 1n, some, (coal, sand), Bn.in_thirty(w, c, s, le))))

def two_loose(+w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{3n, 1n}), +le: R.Le(w, R.Rate{3n, 0n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) -> Loose(R.Request{w, c, s}, N.two_by_six(w), 1n):
  loose(R.Request{w, c, s}, N.two_by_six(w), 1n, {==}, Bn.as_named(N.two_by_six(w), Tb.design(2n, R.Request{w, c, s}, 1n), R.Request{w, c, s}, N.design_two(w, c, s),
    Bs.two_any_order(R.Request{w, c, s}, 1n, Bn.some_of(w, more), (coal, sand), Bn.in_sixty(w, c, s, le))))

def Own(+w: R.Rate, +c: R.Rate, +s: R.Rate, +k: Nat) -> Type:
  Loose(R.Request{w, c, s}, Q.print_of(k, w), 1n)

def over_two(+w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{3n, 0n}), +le: R.Le(w, R.Rate{9n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) -> Own(w, c, s, Q.count(False{}, False{}, R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))):
  %Equal.sym(Bool, R.is_le(w, R.Rate{9n, 1n}), True{}, le) : Own(w, c, s, Q.count(False{}, False{}, _, R.is_le(w, R.Rate{6n, 0n})))
  three_loose(w, c, s, more, le, coal, sand)

def over_one(b: Bool, +w: R.Rate, +c: R.Rate, +s: R.Rate, +more: N.More(w, R.Rate{3n, 1n}), +e: {R.is_le(w, R.Rate{3n, 0n}) == b : Bool}, +le: R.Le(w, R.Rate{9n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) ->
    Own(w, c, s, Q.count(False{}, b, R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))):
  match b:
    case True{}:
      two_loose(w, c, s, more, e, coal, sand)
    case False{}:
      over_two(w, c, s, e, le, coal, sand)

def over_none(b: Bool, +w: R.Rate, +c: R.Rate, +s: R.Rate, +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}, +e: {R.is_le(w, R.Rate{3n, 1n}) == b : Bool}, +le: R.Le(w, R.Rate{9n, 1n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s)) ->
    Own(w, c, s, Q.count(b, R.is_le(w, R.Rate{3n, 0n}), R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n}))):
  match b:
    case True{}:
      one_loose(w, c, s, some, e, coal, sand)
    case False{}:
      over_one(R.is_le(w, R.Rate{3n, 0n}), w, c, s, e, {==}, le, coal, sand)

# For at most 4.5 silicon a second the print of RuleAnswers works in whatever order its
# blocks are built and its tiles and outlets are listed.
law low_loose:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Loose(R.Request{w, c, s}, Q.design_for(w), Q.copies_for(w))

def low_loose(w, c, s, some, le, coal, sand):
  over_none(R.is_le(w, R.Rate{3n, 1n}), w, c, s, some, {==}, le, coal, sand)
