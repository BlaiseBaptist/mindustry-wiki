import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Choked.bend as K
import ./Cramped.bend as Cr
import ./Every.bend as E
import ./Final.bend as F
import ./Handover.bend as H
import ./Law.bend as L
import ./LoadsClosed.bend as Closed
import ./Machine.bend as M
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./Slope.bend as Sl
import ./Table.bend as X
import ./Timing.bend as T
import ./Top.bend as Top

# The last tie-break of the order, the cost, under the official law (Rule.works), for one smelter:
# no design at all whose blocks cost less than 66 meets the law, whatever its area and copies. The
# 4x2 of Table.one costs 66.

# ---- The least cost of a print ----

def items_cost(ts: +List<B.Tile>) -> {E.items(ts) == F.cost_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, rot, item, to, links}, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(B.cost(b), z), E.items(r), F.cost_sum(r), items_cost(r))

def cost_same(d: B.Design) -> {E.cost(d) == F.cost(d) : Nat}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      items_cost(tiles)

# At most 15 silicon a second: one inlet for sand is enough.
def Modest(+q: R.Request) -> Data:
  R.Le(R.scale(2n, T.wanted_of(q)), E.thirty())

def double_share(w: R.Rate, +k: Nat, +z: R.Le(R.scale(2n, w), E.thirty())) -> R.Le(R.scale(2n, M.share(w, k)), E.thirty()):
  match w:
    case R.Rate{+n, +p}:
      E.share_small(R.Rate{Nat.mul(2n, n), p}, E.thirty(), k, z)

def small_share(q: R.Request, +k: Nat, +z: Modest(q)) -> Cr.small_of(M.split(q, k)):
  match q:
    case R.Request{+w, c, s}:
      +a = {R.trans(w, R.scale(2n, w), E.thirty(), E.half_of(w), z) : R.Le(w, E.thirty())}
      (E.share_small(w, E.thirty(), k, a), double_share(w, k, z))

def under_or(+c: Nat, +e: {Nat.is_le(66n, c) == False{} : Bool}, o: M.Yes(Nat.is_le(66n, c)) | M.Yes(Nat.is_lt(c, 66n))) -> M.Yes(Nat.is_le(c, 65n)):
  match o:
    case Inl{h}:
      Empty.absurd(M.Yes(Nat.is_le(c, 65n)), A.false_true(Equal.trans(Bool, False{}, Nat.is_le(66n, c), True{}, Equal.sym(Bool, Nat.is_le(66n, c), False{}, e), h)))
    case Inr{+h}:
      Cr.under_next(c, 65n, h)

def under(+c: Nat, +e: {Nat.is_le(66n, c) == False{} : Bool}) -> M.Yes(Nat.is_le(c, 65n)):
  under_or(c, e, A.le_or_gt(66n, c))

def raw_too(a: M.Item, +h: M.Yes(H.raw(a))) -> M.Yes(Closed.raw(a)):
  match a:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      h

def closed(+a: M.Item, +h: M.Yes(H.raw(a))) -> K.Lists(a):
  +r = {raw_too(a, h) : M.Yes(Closed.raw(a))}
  (Closed.all_closed(a, True{}, r), (Closed.all_closed(a, False{}, r), Closed.goes_on(a, r)))

def least_go(b: Bool, +q: R.Request, +d: B.Design, +n: Nat, +z: Modest(q), +want: H.Wanted(q), w: Rule.works(q, d, n), +e: {Nat.is_le(66n, E.cost(d)) == b : Bool}) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      (+ok, h) = w
      Empty.absurd(M.Yes(False{}), Cr.cramped(q, d, n, ok, small_share(q, Nat.sub(n, 1n), z), under(E.cost(d), e), want, +a => +r => closed(a, r), h))

# Every design that makes silicon for a request of at most 15 a second, in any number of copies,
# costs at least 66.
law least_cost:
  for +q: R.Request
  for +d: B.Design
  for +n: Nat
  for +z: Modest(q)
  for +want: H.Wanted(q)
  for w: Rule.works(q, d, n)
  M.Yes(Nat.is_le(66n, F.cost(d)))

def least_cost(q, d, n, z, want, w):
  %cost_same(d) : M.Yes(Nat.is_le(66n, _))
  least_go(Nat.is_le(66n, E.cost(d)), q, d, n, z, want, w, {==})

# ---- One smelter ----

# 40 a at most 60 b: two a at most 30 b.
def modest_of(+a: Nat, +p: Nat, +h: M.Yes(Nat.is_le(Nat.mul(1n+a, 40n), Nat.mul(1n, 1n+F.tick(p))))) -> R.Le(R.Rate{Nat.mul(2n, 1n+a), p}, E.thirty()):
  +x = {1n+a : Nat}
  +b = {1n+p : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(2n, x), 1n), Nat.mul(2n, x), A.mul_one(Nat.mul(2n, x))) : M.Yes(Nat.is_le(_, Nat.mul(30n, b)))
  Obj.cancel_le(Nat.mul(2n, x), Nat.mul(30n, b), 2n, {==},
    (%Equal.sym(Nat, Nat.mul(2n, x), Nat.mul(x, 2n), A.mul_comm(2n, x)) : M.Yes(Nat.is_le(Nat.mul(_, 2n), Nat.mul(Nat.mul(30n, b), 2n)));
     %Equal.sym(Nat, Nat.mul(Nat.mul(x, 2n), 2n), Nat.mul(x, 4n), A.mul_assoc(x, 2n, 2n)) : M.Yes(Nat.is_le(_, Nat.mul(Nat.mul(30n, b), 2n)));
     %Equal.sym(Nat, Nat.mul(Nat.mul(30n, b), 2n), Nat.mul(2n, Nat.mul(30n, b)), A.mul_comm(Nat.mul(30n, b), 2n)) : M.Yes(Nat.is_le(Nat.mul(x, 4n), _));
     %A.mul_assoc(2n, 30n, b) : M.Yes(Nat.is_le(Nat.mul(x, 4n), _));
     A.le_trans(Nat.mul(x, 4n), Nat.mul(x, 40n), Nat.mul(60n, b), A.mul_le_mul_l(x, 4n, 40n, {==}),
       (%A.add_zero(1n+F.tick(p)) : M.Yes(Nat.is_le(Nat.mul(x, 40n), _)); h))))

def one_modest(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}) -> Modest(F.ask(a, p, c, s)):
  +x = Nat.mul(1n+a, 40n)
  +t = F.tick(p)
  +h = {(%need : M.Yes(Nat.is_le(x, Nat.mul(_, 1n+t))); F.ceil_enough(x, t)) : M.Yes(Nat.is_le(x, Nat.mul(1n, 1n+t)))}
  modest_of(a, p, h)

# Rule.works, as Final takes a law.
def official(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  Rule.works(a, b, c)

# No design that meets the law costs less than the 4x2 for one smelter.
law cheapest_one:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}
  F.Cheapest(official, F.ask(a, p, c, s), 8n, 1n, 66n)

def cheapest_one(a, p, c, s, need):
  +e => w => same => least_cost(F.ask(a, p, c, s), e, 1n, one_modest(a, p, c, s, need), {==}, w)

# ---- The whole order ----
# The size limit is about Law.works, and Rule.works gives that when it is used twice. So the rule
# here holds the fact twice.

def twice(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  Rule.works(a, b, c) & Rule.works(a, b, c)

def loose_of(+q: R.Request, +e: B.Design, +c: Nat, w: twice(q, e, c)) -> F.loose(q, e, c):
  (x, y) = w
  Rule.works_steady(q, e, c, x, y)

def strict_floor(+q: R.Request, +p: F.Plan, floor: F.Floor(F.loose, q, p)) -> F.Floor(twice, q, p):
  +e => +c => pc => w => floor(e, c, pc, loose_of(q, e, c, w))

def once(+q: R.Request, +e: B.Design, +c: Nat, w: twice(q, e, c)) -> official(q, e, c):
  (x, y) = w
  x

def cheap_twice(+q: R.Request, +a: Nat, +n: Nat, +c: Nat, cheap: F.Cheapest(official, q, a, n, c)) -> F.Cheapest(twice, q, a, n, c):
  +e => w => same => cheap(e, once(q, e, n, w), same)

def one_floor(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}) -> F.Floor(F.loose, F.ask(a, p, c, s), F.Plan{8n, 1n}):
  +q = {F.ask(a, p, c, s) : R.Request}
  +low = {F.lowest(~Sl.top_limit, F.needed(q)) : F.Plan}
  first = {F.wins_true(F.Plan{8n, 1n}, low, (%Equal.sym(Nat, F.needed(q), 1n, need) : M.Yes(F.wins(F.Plan{8n, 1n}, F.lowest(~Sl.top_limit, _))); {==})) : F.Beats(F.Plan{8n, 1n}, low)}
  +e => +n => pn => w => F.beats_trans(F.Plan{8n, 1n}, low, F.Plan{F.area(e), n}, first, F.rival(~Sl.top_limit, ~Sl.top_least, F.loose, a, p, c, s, Sl.size_top(), e, n, pn, w))

# For every request that one smelter can make, up to 1.5 silicon a second, the 4x2 is no worse than
# any design that meets the law: in score, then copies, then cost.
law best_one:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}
  for +e: B.Design
  for +k: Nat
  for +pk: M.Yes(Nat.is_lt(0n, k))
  for w: Rule.works(F.ask(a, p, c, s), e, k)
  for again: Rule.works(F.ask(a, p, c, s), e, k)
  Obj.no_worse(8n, 1n, 66n, F.area(e), k, Nat.mul(k, F.cost(e)))

def best_one(a, p, c, s, need, e, k, pk, w, again):
  +q = {F.ask(a, p, c, s) : R.Request}
  F.with_cost(twice, q, X.base_of(X.one()), 1n, {==}, strict_floor(q, F.Plan{8n, 1n}, one_floor(a, p, c, s, need)), cheap_twice(q, 8n, 1n, 66n, cheapest_one(a, p, c, s, need)), e, k, pk, (w, again))

# ---- Two smelters ----

def two_floor(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}) -> F.Floor(F.loose, F.ask(a, p, c, s), F.Plan{12n, 1n}):
  +q = {F.ask(a, p, c, s) : R.Request}
  +low = {F.lowest(~Sl.top_limit, F.needed(q)) : F.Plan}
  first = {F.wins_true(F.Plan{12n, 1n}, low, (%Equal.sym(Nat, F.needed(q), 2n, need) : M.Yes(F.wins(F.Plan{12n, 1n}, F.lowest(~Sl.top_limit, _))); {==})) : F.Beats(F.Plan{12n, 1n}, low)}
  +e => +n => pn => w => F.beats_trans(F.Plan{12n, 1n}, low, F.Plan{F.area(e), n}, first, F.rival(~Sl.top_limit, ~Sl.top_least, F.loose, a, p, c, s, Sl.size_top(), e, n, pn, w))

# For every request that needs two smelters, above 1.5 and up to 3 silicon a second: a print d of 12
# tiles is no worse than any design that meets the law, in score, then copies, then cost, if no design
# of 12 tiles in one copy that meets it costs less. That is the open argument, cheap.
# For the 2x6, of cost 127, a search says it holds below 30/19 and above 2 silicon a second, and
# doesn't between: there a print of cost 126 seems to meet the law (Edges.bend).
law best_two:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  for +d: B.Design
  for +size: {F.area(d) == 12n : Nat}
  for cheap: F.Cheapest(official, F.ask(a, p, c, s), F.area(d), 1n, F.cost(d))
  for +e: B.Design
  for +k: Nat
  for +pk: M.Yes(Nat.is_lt(0n, k))
  for w: Rule.works(F.ask(a, p, c, s), e, k)
  for again: Rule.works(F.ask(a, p, c, s), e, k)
  Obj.no_worse(F.area(d), 1n, Nat.mul(1n, F.cost(d)), F.area(e), k, Nat.mul(k, F.cost(e)))

def best_two(a, p, c, s, need, d, size, cheap, e, k, pk, w, again):
  +q = {F.ask(a, p, c, s) : R.Request}
  F.with_cost(twice, q, d, 1n, {==},
    (%Equal.sym(Nat, F.area(d), 12n, size) : F.Floor(twice, q, F.Plan{_, 1n}); strict_floor(q, F.Plan{12n, 1n}, two_floor(a, p, c, s, need))),
    cheap_twice(q, F.area(d), 1n, F.cost(d), cheap), e, k, pk, (w, again))
