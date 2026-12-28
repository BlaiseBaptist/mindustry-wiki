import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Law.bend as L
import ./PortFacts.bend as PF
import ./Rate.bend as R
import ./SharedSize.bend as S
import ./Yield.bend as Y

# The least areas of SharedSize.bend as Final.Need: what makes the share of 3, 4
# or 5 smelters covers 18, 24 or 28 tiles. Five.bend and Rooms take these.
#
# What is still open stands in two named arguments. Both are only about a copy
# whose share needs k smelters:
#   Flow(k)   a design that works and has exactly k smelters touches (S.touches).
#             A design with more smelters, idle ones too, is not asked.
#   Last()    a design that works is none of the ten drawings S.left_22 (k = 4).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def refused(-b: Bool, ok: Yes(b), no: {b == False{} : Bool}) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, b, True{}, Equal.sym(Bool, b, False{}, no), ok))

def Flow(+k: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> {F.share_needs(q, n) == k : Nat} ->
    L.works(q, d, n) -> Yes(Nat.is_eq(S.smelters_of(d), k)) -> Yes(S.touches(d))

def Last() -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> {F.share_needs(q, n) == 4n : Nat} ->
    L.works(q, d, n) -> Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Empty

# A copy has power for the smelters its share needs
# -------------------------------------------------

law share_powered:
  for q: R.Request
  for +d: B.Design
  for n: Nat
  for want: Y.Wants(q)
  for pn: Yes(Nat.is_lt(0n, n))
  for w: L.works(q, d, n)
  Yes(Nat.is_le(F.share_needs(q, n), PF.powered(d)))

def share_powered(q, d, n, want, pn, w):
  match q n:
    case R.Request{R.Rate{0n, +p}, +c, +s} +n:
      Empty.absurd(Yes(Nat.is_le(F.share_needs(R.Request{R.Rate{0n, p}, c, s}, n), PF.powered(d))), A.false_true(want))
    case R.Request{R.Rate{1n++a, +p}, +c, +s} 0n:
      Empty.absurd(Yes(Nat.is_le(F.share_needs(F.ask(a, p, c, s), 0n), PF.powered(d))), A.false_true(pn))
    case R.Request{R.Rate{1n++a, +p}, +c, +s} 1n++k:
      %Equal.sym(Nat, PF.powered(d), Y.powered(d), F.powered_same(d)) : Yes(Nat.is_le(F.share_needs(F.ask(a, p, c, s), 1n+k), _))
      %Equal.sym(Nat, F.share_needs(F.ask(a, p, c, s), 1n+k), F.ceil(F.needed(F.ask(a, p, c, s)), k), F.share_exact(a, p, c, s, k)) :
        Yes(Nat.is_le(_, Y.powered(d)))
      F.ceil_least(F.needed(F.ask(a, p, c, s)), k, Y.powered(d),
        F.hold_of(a, p, c, s, Y.powered(d), 1n+k, Y.yield(F.ask(a, p, c, s), d, 1n+k, {==}, {==}, w)))

# L.works can be used once, and up to four facts are drawn from it. Each is a
# test, so it is computed, and L.works only refutes that it fails.

# A law of SharedSize for one design: shared_three and its like.
def Bound(+k: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat) -> Type:
  Yes(Nat.is_le(k, PF.powered(d))) -> L.works(q, d, n) -> (Yes(Nat.is_eq(S.smelters_of(d), k)) -> Yes(S.touches(d))) -> Yes(Nat.is_le(a, PF.area(d)))

def need_touch(b: Bool, c: Bool, +k: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)),
    z: {F.share_needs(q, n) == k : Nat}, w: L.works(q, d, n), flow: Flow(k), bound: Bound(k, a, q, d, n), p: Yes(Nat.is_le(k, PF.powered(d))),
    +eb: {S.touches(d) == b : Bool}, +ec: {Nat.is_eq(S.smelters_of(d), k) == c : Bool}) -> Yes(Nat.is_le(a, PF.area(d))):
  match b c:
    case True{} _:
      bound(p, w, y => eb)
    case False{} False{}:
      bound(p, w, y => Empty.absurd(Yes(S.touches(d)), refused(Nat.is_eq(S.smelters_of(d), k), y, ec)))
    case False{} True{}:
      Empty.absurd(Yes(Nat.is_le(a, PF.area(d))), refused(S.touches(d), flow(q, d, n, want, pn, z, w, ec), eb))

def need_power(b: Bool, +k: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)),
    +z: {F.share_needs(q, n) == k : Nat}, w: L.works(q, d, n), flow: Flow(k), bound: Bound(k, a, q, d, n),
    +e: {Nat.is_le(k, PF.powered(d)) == b : Bool}) -> Yes(Nat.is_le(a, PF.area(d))):
  match b:
    case True{}:
      need_touch(S.touches(d), Nat.is_eq(S.smelters_of(d), k), k, a, q, d, n, want, pn, z, w, flow, bound, e, {==}, {==})
    case False{}:
      Empty.absurd(Yes(Nat.is_le(a, PF.area(d))), refused(Nat.is_le(k, PF.powered(d)),
        (%z : Yes(Nat.is_le(_, PF.powered(d))) share_powered(q, d, n, want, pn, w)), e))

def need_of(+k: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)),
    z: {F.share_needs(q, n) == k : Nat}, w: L.works(q, d, n), flow: Flow(k), bound: Bound(k, a, q, d, n)) -> Yes(Nat.is_le(a, F.area(d))):
  %F.area_same(d) : Yes(Nat.is_le(a, _))
  need_power(Nat.is_le(k, PF.powered(d)), k, a, q, d, n, want, pn, z, w, flow, bound, {==})

law need_three:
  for flow: Flow(3n)
  F.Need(F.loose, 3n, 18n)

def need_three(flow):
  +q => +d => +n => want => pn => z => w =>
    need_of(3n, 18n, q, d, n, want, pn, z, w, flow, p => v => t => S.shared_three(q, d, n, p, v, t))

def need_last(b: Bool, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), z: {F.share_needs(q, n) == 4n : Nat},
    w: L.works(q, d, n), flow: Flow(4n), last: Last(), +e: {S.listed(S.left_22(), S.drawing_of(d)) == b : Bool}) -> Yes(Nat.is_le(24n, F.area(d))):
  match b:
    case True{}:
      Empty.absurd(Yes(Nat.is_le(24n, F.area(d))), last(q, d, n, want, pn, z, w, e))
    case False{}:
      need_of(4n, 24n, q, d, n, want, pn, z, w, flow, p => v => t =>
        S.shared_four(q, d, n, p, v, t, y => refused(S.listed(S.left_22(), S.drawing_of(d)), y, e)))

law need_four:
  for flow: Flow(4n)
  for last: Last()
  F.Need(F.loose, 4n, 24n)

def need_four(flow, last):
  +q => +d => +n => want => pn => z => w =>
    need_last(S.listed(S.left_22(), S.drawing_of(d)), q, d, n, want, pn, z, w, flow, last, {==})

law need_five:
  for flow: Flow(5n)
  F.Need(F.loose, 5n, 28n)

def need_five(flow):
  +q => +d => +n => want => pn => z => w =>
    need_of(5n, 28n, q, d, n, want, pn, z, w, flow, p => v => t => S.shared_five(q, d, n, p, v, t))
