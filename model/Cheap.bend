import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./CheapParts.bend as Parts
import ./CheapTest.bend as Test
import ./Cheapest.bend as Cheapest
import ./Cramped.bend as Cr
import ./Final.bend as F
import ./Handover.bend as H
import ./Last.bend as Last
import ./Law.bend as L
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./SharedSize.bend as SS
import ./Slope.bend as Sl
import ./Table.bend as X
import ./Timing.bend as T

# The cost of two smelters. No print of 12 tiles in one copy beats the 2x6 of cost 127, once each of
# finitely many small designs has its piece of evidence (CheapTest). That is the open argument,
# `Evidence`: a print of at most `cap` in cost with two smelters, one node or more, and at most three
# small blocks has evidence against it.

# ---- What is left open ----

# More than low.
def Over(+q: R.Request, +low: R.Rate) -> Data:
  {R.is_le(T.wanted_of(q), low) == False{} : Bool}

# The designs that are left: legal for some request over low and up to top, and small.
def Left(+low: R.Rate, +top: R.Rate, +cap: Nat, +q: R.Request, +d: B.Design) -> Data:
  M.Both(Over(q, low), M.Both(Test.Upto(q, top), M.Both(M.Yes(L.legal(d, M.split(q, 0n))), M.Both({F.area(d) == 12n : Nat}, M.Both(M.Yes(Nat.is_le(F.cost(d), cap)),
    M.Both(Parts.Holds_few(B.tiles_of(d)), M.Yes(Parts.all_small(B.tiles_of(d)))))))))

def Evidence(+low: R.Rate, +top: R.Rate, +cap: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> Left(low, top, cap, q, d) -> &p:Test.Proof -> M.Yes(Test.shown(p, top, d))

# ---- One smelter or none ----

def below(+c: Nat, +n: Nat, +h: {Nat.is_le(1n+c, n) == False{} : Bool}) -> M.Yes(Nat.is_le(n, c)):
  Cr.under_next(n, c, A.lt_of_le_false(1n+c, n, h))

def few_usable(+d: B.Design, +h: {Nat.is_le(2n, SS.smelters_of(d)) == False{} : Bool}) -> M.Yes(Test.starved(d)):
  A.le_trans(Sl.usable(d), PF.powered(d), 1n, Sl.usable_powered(d),
    A.le_trans(PF.powered(d), SS.smelters_of(d), 1n, SS.powered_some(d), below(1n, SS.smelters_of(d), h)))

# ---- The law ----

def by_evidence(+q: R.Request, +d: B.Design, +top: R.Rate, +two: Test.Needs_two(q), +u: Test.Upto(q, top), e: &p:Test.Proof -> M.Yes(Test.shown(p, top, d)), w: Rule.works(q, d, 1n)) -> Empty:
  (p, ok) = e
  Test.shown_fails(p, q, d, top, two, u, ok, w)

def small_kinds(+d: B.Design, +q: R.Request, +y: M.Yes(B.legal(d, q)), h: Parts.Holds_few(B.tiles_of(d))) -> M.Yes(Parts.all_small(B.tiles_of(d))):
  Parts.kinds_of(B.tiles_of(d), M.left(B.all_modelled(B.tiles_of(d)), B.apart(B.places_of(B.site(d))), M.left(B.placed(d), B.ports_ok(d, q), y)), h)

def left_of(+low: R.Rate, +top: R.Rate, +cap: Nat, +in: M.Yes(Nat.is_le(cap, 126n)), +q: R.Request, +d: B.Design, +o: Over(q, low), +u: Test.Upto(q, top), +ok: M.Yes(L.legal(d, M.split(q, 0n))),
    +area: {F.area(d) == 12n : Nat}, +cheap: M.Yes(Nat.is_le(F.cost(d), cap)), +two: M.Yes(Nat.is_le(2n, SS.smelters_of(d)))) -> Left(low, top, cap, q, d):
  +y = {Rule.by_blocks(q, d, 1n, ok) : M.Yes(B.legal(d, M.split(q, 0n)))}
  +few = {Parts.few_parts(d, M.split(q, 0n), y, area, A.le_trans(F.cost(d), cap, 126n, cheap, in), two) : Parts.Holds_few(B.tiles_of(d))}
  (o, (u, (ok, (area, (cheap, (few, small_kinds(d, M.split(q, 0n), y, few)))))))

def none_go(b: Bool, +low: R.Rate, +top: R.Rate, +cap: Nat, +in: M.Yes(Nat.is_le(cap, 126n)), +q: R.Request, +d: B.Design, +two: Test.Needs_two(q), +o: Over(q, low), +u: Test.Upto(q, top),
    +area: {F.area(d) == 12n : Nat}, +cheap: M.Yes(Nat.is_le(F.cost(d), cap)), +e: {Nat.is_le(2n, SS.smelters_of(d)) == b : Bool}, some: Evidence(low, top, cap), w: Rule.works(q, d, 1n)) -> Empty:
  match b:
    case True{}:
      (+ok, h) = w
      by_evidence(q, d, top, two, u, some(q, d, left_of(low, top, cap, in, q, d, o, u, ok, area, cheap, e)), (ok, h))
    case False{}:
      Test.shown_fails(Test.Starved{}, q, d, top, two, u, few_usable(d, e), w)

def least_go(b: Bool, +low: R.Rate, +top: R.Rate, +cap: Nat, +in: M.Yes(Nat.is_le(cap, 126n)), +q: R.Request, +d: B.Design, +two: Test.Needs_two(q), +o: Over(q, low), +u: Test.Upto(q, top),
    +area: {F.area(d) == 12n : Nat}, +e: {Nat.is_le(1n+cap, F.cost(d)) == b : Bool}, some: Evidence(low, top, cap), w: Rule.works(q, d, 1n)) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), none_go(Nat.is_le(2n, SS.smelters_of(d)), low, top, cap, in, q, d, two, o, u, area, below(cap, F.cost(d), e), {==}, some, w))

# No design of 12 tiles in one copy that meets the official law costs cap or less, for a request over
# low and up to top that one smelter can't make.
law cheap_from:
  for +low: R.Rate
  for +top: R.Rate
  for +cap: Nat
  for +in: M.Yes(Nat.is_le(cap, 126n))
  for some: Evidence(low, top, cap)
  for +q: R.Request
  for +two: Test.Needs_two(q)
  for +o: Over(q, low)
  for +u: Test.Upto(q, top)
  F.Cheapest(Cheapest.official, q, 12n, 1n, 1n+cap)

def cheap_from(low, top, cap, in, some, q, two, o, u):
  +e => w => +same => least_go(Nat.is_le(1n+cap, F.cost(e)), low, top, cap, in, q, e, two, o, u, same, {==}, some, w)

# ---- Requests that need two smelters ----

def two_needed(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}) -> Test.Needs_two(F.ask(a, p, c, s)):
  +x = Nat.mul(1n+a, 40n)
  +t = F.tick(p)
  Last.no_if(H.ample(R.per_tick(R.Rate{1n+a, p}), 1n, 1n), +e =>
    M.clash((%need : M.Yes(Nat.is_le(_, 1n)); F.ceil_least(x, t, 1n,
      (%Equal.sym(Nat, Nat.mul(1n, 1n+t), 1n+t, A.one_mul(1n+t)) : M.Yes(Nat.is_le(x, _))
       %A.mul_one(1n+t) : M.Yes(Nat.is_le(x, _))
       %A.mul_one(Nat.mul(1n+t, 1n)) : M.Yes(Nat.is_le(x, _))
       e)))))

# 40 a at most 120 b.
def three_most(+a: Nat, +p: Nat, +h: M.Yes(Nat.is_le(Nat.mul(1n+a, 40n), Nat.mul(2n, 1n+F.tick(p))))) -> R.Le(R.Rate{1n+a, p}, R.Rate{3n, 0n}):
  +x = {1n+a : Nat}
  +b = {1n+p : Nat}
  %Equal.sym(Nat, Nat.mul(x, 1n), x, A.mul_one(x)) : M.Yes(Nat.is_le(_, Nat.mul(3n, b)))
  Obj.cancel_le(x, Nat.mul(3n, b), 40n, {==},
    (%A.mul_comm(40n, Nat.mul(3n, b)) : M.Yes(Nat.is_le(Nat.mul(x, 40n), _))
     %A.mul_assoc(40n, 3n, b) : M.Yes(Nat.is_le(Nat.mul(x, 40n), _))
     %Equal.sym(Nat, Nat.mul(Nat.mul(2n, 60n), b), Nat.mul(2n, Nat.mul(60n, b)), A.mul_assoc(2n, 60n, b)) : M.Yes(Nat.is_le(Nat.mul(x, 40n), _))
     h))

def two_upto(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}) -> Test.Upto(F.ask(a, p, c, s), R.Rate{3n, 0n}):
  +x = Nat.mul(1n+a, 40n)
  +t = F.tick(p)
  three_most(a, p, (%need : M.Yes(Nat.is_le(x, Nat.mul(_, 1n+t))); F.ceil_enough(x, t)))

# ---- The 2x6 ----

def six() -> B.Design:
  X.base_of(X.two())

def six_facts() -> M.Both({F.area(six()) == 12n : Nat}, {F.cost(six()) == 127n : Nat}):
  ({==}, {==})

# Above low (in silicon a second) and up to 3 the 2x6 is no worse than any design that meets the
# official law, in score, then copies, then cost, if the designs that are left have evidence against them.
law best_six:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  for +low: R.Rate
  for +o: Over(F.ask(a, p, c, s), low)
  for some: Evidence(low, R.Rate{3n, 0n}, 126n)
  for +e: B.Design
  for +k: Nat
  for +pk: M.Yes(Nat.is_lt(0n, k))
  for w: Rule.works(F.ask(a, p, c, s), e, k)
  for again: Rule.works(F.ask(a, p, c, s), e, k)
  Obj.no_worse(12n, 1n, 127n, F.area(e), k, Nat.mul(k, F.cost(e)))

def best_six(a, p, c, s, need, low, o, some, e, k, pk, w, again):
  Cheapest.best_two(a, p, c, s, need, six(), {==},
    cheap_from(low, R.Rate{3n, 0n}, 126n, {==}, some, F.ask(a, p, c, s), two_needed(a, p, c, s, need), o, two_upto(a, p, c, s, need)), e, k, pk, w, again)

# ---- Any print of 12 tiles ----

# The same up to top for any print of 12 tiles in one copy that costs 1 + cap, at most 127: with cap = 125
# for the 4x3 of cost 126.
law best_at:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  for +low: R.Rate
  for +top: R.Rate
  for +cap: Nat
  for +in: M.Yes(Nat.is_le(cap, 126n))
  for +o: Over(F.ask(a, p, c, s), low)
  for +u: Test.Upto(F.ask(a, p, c, s), top)
  for some: Evidence(low, top, cap)
  for +d: B.Design
  for +size: {F.area(d) == 12n : Nat}
  for +price: {F.cost(d) == 1n+cap : Nat}
  for +e: B.Design
  for +k: Nat
  for +pk: M.Yes(Nat.is_lt(0n, k))
  for w: Rule.works(F.ask(a, p, c, s), e, k)
  for again: Rule.works(F.ask(a, p, c, s), e, k)
  Obj.no_worse(F.area(d), 1n, Nat.mul(1n, F.cost(d)), F.area(e), k, Nat.mul(k, F.cost(e)))

def best_at(a, p, c, s, need, low, top, cap, in, o, u, some, d, size, price, e, k, pk, w, again):
  Cheapest.best_two(a, p, c, s, need, d, size,
    (%Equal.sym(Nat, F.area(d), 12n, size) : F.Cheapest(Cheapest.official, F.ask(a, p, c, s), _, 1n, F.cost(d))
     %Equal.sym(Nat, F.cost(d), 1n+cap, price) : F.Cheapest(Cheapest.official, F.ask(a, p, c, s), 12n, 1n, _)
     cheap_from(low, top, cap, in, some, F.ask(a, p, c, s), two_needed(a, p, c, s, need), o, u)), e, k, pk, w, again)
