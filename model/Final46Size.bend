import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Flow.bend as W
import ./Handover.bend as H
import ./LastAnyBuild.bend as Lb
import ./Law.bend as L
import ./Machine.bend as M
import ./NoTight.bend as No
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Rate.bend as R
import ./Rooms3.bend as R3
import ./RuleRooms3.bend as RR
import ./SharedSize.bend as S
import ./Slope.bend as Sl
import ./Tight.bend as Ti
import ./Timing.bend as T
import ./Yield.bend as Y

# How small a print can be that makes more than 4.5 silicon a second and works in
# whatever order it is built: 24 tiles (from_built), if LastAnyBuild.SmallBuilt holds,
# and from that: nothing in any number of copies beats 24 tiles in one copy for more than
# 4.5 and up to 6 a second (floor_built). The rule is the official law in every order of
# the tiles, inlets and outlets, LastAnyBuild.BuiltRule.

def built(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  Lb.BuiltRule(a, b, c)

# The official law in every order gives the older one in every order.
def older(+q: R.Request, +d: B.Design, +n: Nat, b: Lb.BuiltRule(q, d, n)) -> Lb.Built(q, d, n):
  +us => +h => +vs => +i => +os => +g => RR.steady(q, Lb.laid(d, us, vs, os), n, b(us, h, vs, i, os, g))

def filed(+q: R.Request, +d: B.Design, +n: Nat, b: Lb.BuiltRule(q, d, n)) -> L.works(q, d, n):
  Lb.built_works(q, d, n, older(q, d, n, b))

# ---- 24 tiles ----

def fit(+q: R.Request, +d: B.Design, +n: Nat) -> Bool:
  B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(R.per_tick(T.wanted_of(q)), n, C.makers(d))

def Share(+q: R.Request, +n: Nat) -> Data:
  W.Yes(Nat.is_le(91n, F.units(M.split(q, Nat.sub(n, 1n)))))

def many(+q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +big: Share(q, n), +s: W.Yes(Nat.is_le(5n, S.smelters_of(d))), w: L.works(q, d, n), c: W.Yes(fit(q, d, n)) | W.Yes(Bool.not(fit(q, d, n)))) -> W.Yes(Nat.is_le(24n, PF.area(d))):
  match c:
    case Inl{y}:
      W.more_four(q, d, n, A.le_trans(4n, C.makers(d), PF.powered(d),
        W.makers_need(q, n, C.makers(d), 3n, want, pn, big, Pl.and_r(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(R.per_tick(T.wanted_of(q)), n, C.makers(d)), y)), W.makers_pf(d)), s, w)
    case Inr{+y}:
      Empty.absurd(W.Yes(Nat.is_le(24n, PF.area(d))), W.not_worked(q, d, n, y, C.worked(q, d, n, w)))

# At most four smelters and at most 23 tiles: a drawing of the list, which falls to small, or none, which falls to Tight.
def few(k: Bool, small: Lb.SmallBuilt(), +q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +big: Share(q, n), +s: W.Yes(Nat.is_le(S.smelters_of(d), 4n)), +z: W.Yes(Nat.is_lt(PF.area(d), 24n)),
  +e: {S.listed(S.left_22(), S.drawing_of(d)) == k : Bool}, b: Lb.Built(q, d, n)) -> W.Yes(Nat.is_le(24n, PF.area(d))):
  match k:
    case True{}:
      Empty.absurd(W.Yes(Nat.is_le(24n, PF.area(d))), small(q, d, n, want, pn, W.pred_least(S.smelters_of(d), 3n, F.units(M.split(q, Nat.sub(n, 1n))), big, s), b, e, PF.lt_succ_e(PF.area(d), 23n, z)))
    case False{}:
      Ti.limit_go(q, d, n, want, pn, 3n, big, 5n, {==}, S.left_22(), lg => p => s4 => hk => +m => z2 => Ti.left_for(d, M.split(q, Nat.sub(n, 1n)), 4n, 13n, {==}, S.upto(5n, 19n), W.spare_4(), S.left_22(), W.spare_4_all(), Ti.tight_4(), lg, p, s4, hk, m, z2),
        +p => +s5 => v => W.more_four(q, d, n, p, s5, v), No.no_tight_holds,
        al => v => y => A.false_true(Equal.trans(Bool, False{}, S.listed(S.left_22(), S.drawing_of(d)), True{}, Equal.sym(Bool, S.listed(S.left_22(), S.drawing_of(d)), False{}, e), y)),
        Lb.built_works(q, d, n, b), Pl.decide(fit(q, d, n)))

def count_go(small: Lb.SmallBuilt(), +q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +big: Share(q, n), +z: W.Yes(Nat.is_lt(PF.area(d), 24n)), b: Lb.Built(q, d, n),
  c: W.Yes(Nat.is_le(5n, S.smelters_of(d))) | W.Yes(Nat.is_lt(S.smelters_of(d), 5n))) -> W.Yes(Nat.is_le(24n, PF.area(d))):
  match c:
    case Inl{+s}:
      many(q, d, n, want, pn, big, s, Lb.built_works(q, d, n, b), Pl.decide(fit(q, d, n)))
    case Inr{+s}:
      few(S.listed(S.left_22(), S.drawing_of(d)), small, q, d, n, want, pn, big, PF.lt_succ_e(S.smelters_of(d), 4n, s), z, {==}, b)

def area_go(small: Lb.SmallBuilt(), +q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +big: Share(q, n), b: Lb.Built(q, d, n),
  c: W.Yes(Nat.is_le(24n, PF.area(d))) | W.Yes(Nat.is_lt(PF.area(d), 24n))) -> W.Yes(Nat.is_le(24n, PF.area(d))):
  match c:
    case Inl{y}:
      y
    case Inr{+z}:
      count_go(small, q, d, n, want, pn, big, z, b, A.le_or_gt(5n, S.smelters_of(d)))

# A copy that makes more than 4.5 silicon a second and works in whatever order it is
# built covers at least 24 tiles. n: the number of copies that share the request.
law from_built:
  for small: Lb.SmallBuilt()
  for +q: R.Request
  for +d: B.Design
  for +n: Nat
  for +want: Y.Wants(q)
  for +pn: W.Yes(Nat.is_lt(0n, n))
  for +big: Share(q, n)
  for b: Lb.Built(q, d, n)
  W.Yes(Nat.is_le(24n, F.area(d)))

def from_built(small, q, d, n, want, pn, big, b):
  W.area_as(24n, d, area_go(small, q, d, n, want, pn, big, b, A.le_or_gt(24n, PF.area(d))))

# ---- Any number of copies ----

def size_go(k: Bool, small: Lb.SmallBuilt(), +q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), b: Lb.BuiltRule(q, d, n), +e: {Nat.is_eq(F.share_needs(q, n), 4n) == k : Bool}) ->
    W.Yes(Nat.is_le(R3.either(k, 24n, Sl.top_limit(F.share_needs(q, n))), F.area(d))):
  match k:
    case True{}:
      from_built(small, q, d, n, want, pn, R3.low_share(q, n, 3n, want, A.eq_of_is_eq(F.share_needs(q, n), 4n, e)), older(q, d, n, b))
    case False{}:
      Sl.size_top()(q, d, n, want, pn, filed(q, d, n, b))

def size(small: Lb.SmallBuilt()) -> F.Size(built, R3.limit_4):
  +q => +d => +n => +want => +pn => b => size_go(Nat.is_eq(F.share_needs(q, n), 4n), small, q, d, n, want, pn, b, {==})

def low_wins() -> F.Yes(F.wins(F.Plan{24n, 1n}, F.lowest(~R3.limit_4, 4n))):
  {==}

# No print in any number of copies that works in every order beats 24 tiles in one copy, for a request that takes four smelters.
law floor_built:
  for small: Lb.SmallBuilt()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  F.Floor(built, F.ask(a, p, c, s), F.Plan{24n, 1n})

def floor_built(small, a, p, c, s, need):
  +low = {F.lowest(~R3.limit_4, F.needed(F.ask(a, p, c, s))) : F.Plan}
  +d => +n => pn => w => F.beats_trans(F.Plan{24n, 1n}, low, F.Plan{F.area(d), n},
    F.wins_true(F.Plan{24n, 1n}, low, (%Equal.sym(Nat, F.needed(F.ask(a, p, c, s)), 4n, need) : F.Yes(F.wins(F.Plan{24n, 1n}, F.lowest(~R3.limit_4, _))); low_wins())),
    F.rival(~R3.limit_4, ~R3.least_4, built, a, p, c, s, size(small), d, n, pn, w))
