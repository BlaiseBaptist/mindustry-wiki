import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Rate.bend as R

# The best print for a request of any recipe: Final.bend and RuleTop.bend with
# the recipe as data, about GenLaw.works. Two things are left to each recipe:
#   - that its print keeps up (GenUp.AnyUp);
#   - a size limit: what makes the share of k makers covers at least limit(k)
#     tiles (Size).
# best_print makes the best answer of them, and best_cost adds the total cost.
# The order on score and copies (Plan, Beats, wins, lowest) is Final's.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- How many makers a request needs ----

# What one maker at full speed makes a second: count items every craft.
def speed(+k: G.Maker) -> R.Rate:
  R.Rate{Nat.mul(60n, G.count_of(k)), A.pred(G.ticks_of(k))}

# w / one, rounded up. one: what one maker makes, more than nothing.
def makers_for(w: R.Rate, one: R.Rate) -> Nat:
  match w one:
    case R.Rate{a, +p} R.Rate{f, g}:
      F.ceil(Nat.mul(a, 1n+g), A.pred(Nat.mul(f, 1n+p)))

# The share of one of 1 + k copies needs as many as that share of all makers,
# rounded up.
law share_makers:
  for w: R.Rate
  for one: R.Rate
  for +k: Nat
  for some: Up.positive(one)
  {makers_for(M.share(w, k), one) == F.ceil(makers_for(w, one), k) : Nat}

def share_makers(w, one, k, some):
  match w one:
    case R.Rate{+a, +p} R.Rate{0n, +g}:
      Empty.absurd({makers_for(M.share(R.Rate{a, p}, k), R.Rate{0n, g}) == F.ceil(makers_for(R.Rate{a, p}, R.Rate{0n, g}), k) : Nat}, A.false_true(some))
    case R.Rate{+a, +p} R.Rate{1n++f, +g}:
      F.ceil_twice(Nat.mul(a, 1n+g), A.pred(Nat.mul(1n+f, 1n+p)), k, A.pred(Nat.mul(1n+f, Nat.mul(1n+k, 1n+p))), R.mul_left(1n+f, 1n+k, 1n+p))

# What is wanted needs at least one maker.
def some_maker(w: R.Rate, one: R.Rate, want: Up.positive(w)) -> Yes(Nat.is_lt(0n, makers_for(w, one))):
  match w one:
    case R.Rate{+a, +p} R.Rate{+f, +g}:
      F.ceil_pos(Nat.mul(a, 1n+g), A.pred(Nat.mul(f, 1n+p)), A.mul_pos(a, 1n+g, want, {==}))

# ---- Area and cost ----

# The tight box of a design's tiles.
def area(d: G.Design) -> Nat:
  F.area_of(L.bounds(G.tiles_of(d)))

def cost_sum(ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{G.Tile{b, x, y, rot, item, to, links}, r}:
      Nat.add(G.cost(b), cost_sum(r))

def cost(d: G.Design) -> Nat:
  cost_sum(G.tiles_of(d))

# Other rates at the inlets change no tile.
def tiles_same(d: G.Design, +rs: +List<R.Rate>) -> {G.tiles_of(L.supplied(d, rs)) == G.tiles_of(d) : +List<G.Tile>}:
  match d:
    case G.Design{G.Layout{w, h, ts}, ins, outs, grid}:
      {==}

def print_tiles(+p: Up.Print, +q: L.Request, +n: Nat) -> {G.tiles_of(C.design_of(p, q, n)) == G.tiles_of(Up.base_of(p)) : +List<G.Tile>}:
  tiles_same(Up.base_of(p), C.uses_at(L.inlets(Up.base_of(p)), L.recipe_of(q), M.share(L.wanted_of(q), Nat.sub(n, 1n))))

# ---- What a size limit says ----

# In every design that serves some request for r's goal, in any number n of
# copies, a copy covers at least limit(k) tiles if its share needs k makers. The
# makers it holds don't count: some of them may stand idle.
def Size(+r: G.Recipe, +one: R.Rate, limit: Nat -> Nat) -> Type:
  @+w:R.Rate -> @+bs:+List<R.Rate> -> @+d:G.Design -> @+n:Nat -> Up.positive(w) -> Yes(Nat.is_lt(0n, n)) ->
    L.works(L.Request{r, w, bs}, d, n) -> Yes(Nat.is_le(limit(makers_for(M.share(w, Nat.sub(n, 1n)), one)), area(d)))

# No design in any number of copies that serves q scores lower than p, or the
# same with fewer copies.
def Floor(+q: L.Request, +p: F.Plan) -> Type:
  @+e:G.Design -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> L.works(q, e, c) -> F.Beats(p, F.Plan{area(e), c})

# d in n copies serves q, and nothing that serves q scores lower, or the same
# with fewer copies.
def Best(+q: L.Request, +d: G.Design, +n: Nat) -> Type:
  M.Yes(Nat.is_lt(0n, n)) & (L.works(q, d, n) & Floor(q, F.Plan{area(d), n}))

# ---- From a size limit to a limit on every score ----

# A rival in 1 + k copies scores no lower than its size limit does.
def rival(~limit: Nat -> Nat, +r: G.Recipe, +one: R.Rate, +w: R.Rate, +bs: +List<R.Rate>, size: Size(r, one, limit), +some: Up.positive(one), +want: Up.positive(w),
  +d: G.Design, +k: Nat, h: L.works(L.Request{r, w, bs}, d, 1n+k)) ->
    F.Beats(F.Plan{limit(F.ceil(makers_for(w, one), k)), 1n+k}, F.Plan{area(d), 1n+k}):
  F.bigger(limit(F.ceil(makers_for(w, one), k)), area(d), 1n+k,
    (%share_makers(w, one, k, some) : Yes(Nat.is_le(limit(_), area(d)))
      %F.less_one(k) : Yes(Nat.is_le(limit(makers_for(M.share(w, _), one)), area(d)))
      size(w, bs, d, 1n+k, want, {==}, h)))

def floor_go(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), +r: G.Recipe, +one: R.Rate, +w: R.Rate, +bs: +List<R.Rate>,
  size: Size(r, one, limit), +some: Up.positive(one), +want: Up.positive(w), +d: G.Design, c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: L.works(L.Request{r, w, bs}, d, c)) ->
    F.Beats(F.lowest(~limit, makers_for(w, one)), F.Plan{area(d), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.lowest(~limit, makers_for(w, one)), F.Plan{area(d), 0n}), A.false_true(pc))
    case 1n++k:
      F.beats_trans(F.lowest(~limit, makers_for(w, one)), F.Plan{limit(F.ceil(makers_for(w, one), k)), 1n+k}, F.Plan{area(d), 1n+k},
        F.lowest_holds(~limit, ~least, makers_for(w, one), k, some_maker(w, one, want)),
        rival(~limit, r, one, w, bs, size, some, want, d, k, h))

# With a size limit, no answer scores lower than Final.lowest(limit, K), which is
# found by going through finitely many numbers of copies. K: the makers needed.
law floor:
  for ~limit: Nat -> Nat
  for ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m)))
  for +one: R.Rate
  for +some: Up.positive(one)
  for q: L.Request
  for want: Up.positive(L.wanted_of(q))
  for size: Size(L.recipe_of(q), one, limit)
  Floor(q, F.lowest(~limit, makers_for(L.wanted_of(q), one)))

def floor(limit, least, one, some, q, want, size):
  match q:
    case L.Request{+r, +w, +bs}:
      +yes = {want : Up.positive(w)}
      e => c => pc => h => floor_go(~limit, ~least, r, one, w, bs, size, some, yes, e, c, pc, h)

# ---- Where a limit is too low for some numbers of copies ----

# For each number of copies in which the limit doesn't settle the rivals: that
# they don't beat best. Nothing is asked for the others.
def Rooms(limit: Nat -> Nat, +one: R.Rate, +q: L.Request, +best: F.Plan) -> Type:
  @+k:Nat -> Yes(Bool.not(F.wins(best, F.Plan{limit(F.ceil(makers_for(L.wanted_of(q), one), k)), 1n+k}))) ->
    @+d:G.Design -> L.works(q, d, 1n+k) -> F.Beats(best, F.Plan{area(d), 1n+k})

def closed(~limit: Nat -> Nat, b: Bool, +r: G.Recipe, +one: R.Rate, +w: R.Rate, +bs: +List<R.Rate>, size: Size(r, one, limit), +some: Up.positive(one),
  +want: Up.positive(w), +best: F.Plan, rooms: Rooms(limit, one, L.Request{r, w, bs}, best), +d: G.Design, +k: Nat, h: L.works(L.Request{r, w, bs}, d, 1n+k),
  +e: {F.wins(best, F.Plan{limit(F.ceil(makers_for(w, one), k)), 1n+k}) == b : Bool}) -> F.Beats(best, F.Plan{area(d), 1n+k}):
  match b:
    case True{}:
      F.beats_trans(best, F.Plan{limit(F.ceil(makers_for(w, one), k)), 1n+k}, F.Plan{area(d), 1n+k},
        F.wins_true(best, F.Plan{limit(F.ceil(makers_for(w, one), k)), 1n+k}, e), rival(~limit, r, one, w, bs, size, some, want, d, k, h))
    case False{}:
      rooms(k, (%Equal.sym(Bool, F.wins(best, F.Plan{limit(F.ceil(makers_for(w, one), k)), 1n+k}), False{}, e) : Yes(Bool.not(_)); {==}), d, h)

def rooms_go(~limit: Nat -> Nat, +r: G.Recipe, +one: R.Rate, +w: R.Rate, +bs: +List<R.Rate>, size: Size(r, one, limit), +some: Up.positive(one),
  +want: Up.positive(w), +best: F.Plan, rooms: Rooms(limit, one, L.Request{r, w, bs}, best), +d: G.Design, c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: L.works(L.Request{r, w, bs}, d, c)) ->
    F.Beats(best, F.Plan{area(d), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(best, F.Plan{area(d), 0n}), A.false_true(pc))
    case 1n++k:
      closed(~limit, F.wins(best, F.Plan{limit(F.ceil(makers_for(w, one), k)), 1n+k}), r, one, w, bs, size, some, want, best, rooms, d, k, h, {==})

law floor_rooms:
  for ~limit: Nat -> Nat
  for +one: R.Rate
  for +some: Up.positive(one)
  for q: L.Request
  for want: Up.positive(L.wanted_of(q))
  for size: Size(L.recipe_of(q), one, limit)
  for +best: F.Plan
  for rooms: Rooms(limit, one, q, best)
  Floor(q, best)

def floor_rooms(limit, one, some, q, want, size, best, rooms):
  match q:
    case L.Request{+r, +w, +bs}:
      +yes = {want : Up.positive(w)}
      e => c => pc => h => rooms_go(~limit, r, one, w, bs, size, some, yes, best, rooms, e, c, pc, h)

# ---- The best answer ----

# A lower plan than a limit is a limit too.
def lower_floor(+q: L.Request, +p: F.Plan, +low: F.Plan, h: Yes(F.wins(p, low)), f: Floor(q, low)) -> Floor(q, p):
  +t = {h : Yes(F.wins(p, low))}
  e => c => pc => w => F.beats_trans(p, low, F.Plan{area(e), c}, F.wins_true(p, low, t), f(e, c, pc, w))

def copies_pos(n: Nat, w: R.Rate, top: R.Rate, some: Up.positive(w), h: R.Le(w, R.scale(n, top))) -> M.Yes(Nat.is_lt(0n, n)):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Nat.is_lt(0n, 0n)), C.no_copy(w, top, some, h))
    case 1n+m:
      {==}

def print_area(+p: Up.Print, +q: L.Request, +n: Nat) -> {area(C.design_of(p, q, n)) == area(Up.base_of(p)) : Nat}:
  Equal.cong(+List<G.Tile>, Nat, ts => F.area_of(L.bounds(ts)), G.tiles_of(C.design_of(p, q, n)), G.tiles_of(Up.base_of(p)), print_tiles(p, q, n))

def print_cost(+p: Up.Print, +q: L.Request, +n: Nat) -> {cost(C.design_of(p, q, n)) == cost(Up.base_of(p)) : Nat}:
  Equal.cong(+List<G.Tile>, Nat, ts => cost_sum(ts), G.tiles_of(C.design_of(p, q, n)), G.tiles_of(Up.base_of(p)), print_tiles(p, q, n))

# The print p in n copies is the best answer for q. The first eight arguments
# after p are those of GenCopies.copies_work. floor: from `floor` or
# `floor_rooms`; low: that p in n copies scores no more than that limit, a
# computation ({==}) once the numbers are given.
law best_print:
  for +p: Up.Print
  for +top: R.Rate
  for +q: L.Request
  for +core: C.Core(L.recipe_of(q), p, top)
  for still: C.Placed(L.recipe_of(q), p)
  for claim: Up.AnyUp(L.recipe_of(q), p, top)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(q))
  for +fit: C.Fits(q)
  for +enough: C.Shared(q, n, top)
  for +limit: F.Plan
  for low: Yes(F.wins(F.Plan{area(Up.base_of(p)), n}, limit))
  for floor: Floor(q, limit)
  Best(q, C.design_of(p, q, n), n)

def best_print(p, top, q, core, still, claim, n, want, fit, enough, limit, low, floor):
  (copies_pos(n, L.wanted_of(q), top, want, enough), (C.copies_work(p, top, q, core, still, claim, n, want, fit, enough),
    %Equal.sym(Nat, area(C.design_of(p, q, n)), area(Up.base_of(p)), print_area(p, q, n)) : Floor(q, F.Plan{_, n})
    lower_floor(q, F.Plan{area(Up.base_of(p)), n}, limit, low, floor)))

# The same for all requests that need K makers at once: with a size limit that is
# least at 1, low is a computation from K, n and the print's area alone.
law best_for:
  for ~limit: Nat -> Nat
  for ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m)))
  for +one: R.Rate
  for +some: Up.positive(one)
  for +p: Up.Print
  for +top: R.Rate
  for +q: L.Request
  for +core: C.Core(L.recipe_of(q), p, top)
  for still: C.Placed(L.recipe_of(q), p)
  for claim: Up.AnyUp(L.recipe_of(q), p, top)
  for size: Size(L.recipe_of(q), one, limit)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(q))
  for +fit: C.Fits(q)
  for +enough: C.Shared(q, n, top)
  for +K: Nat
  for +need: {makers_for(L.wanted_of(q), one) == K : Nat}
  for +low: Yes(F.wins(F.Plan{area(Up.base_of(p)), n}, F.lowest(~limit, K)))
  Best(q, C.design_of(p, q, n), n)

def best_for(limit, least, one, some, p, top, q, core, still, claim, size, n, want, fit, enough, K, need, low):
  best_print(p, top, q, core, still, claim, n, want, fit, enough, F.lowest(~limit, K), low,
    %need : Floor(q, F.lowest(~limit, _))
    floor(~limit, ~least, one, some, q, want, size))

# ---- Cost ----
# A rival with the same score and copies has the same area, so what cost still
# needs is the least cost of a print of that one area.

def Cheapest(+q: L.Request, +a: Nat, +n: Nat, +c: Nat) -> Type:
  @+e:G.Design -> L.works(q, e, n) -> {area(e) == a : Nat} -> Yes(Nat.is_le(c, cost(e)))

def cost_go(+q: L.Request, +a: Nat, +n: Nat, +c: Nat, +e: G.Design, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), cheap: Cheapest(q, a, n, c),
  w: L.works(q, e, k), h: F.Beats(F.Plan{a, n}, F.Plan{area(e), k})) ->
    Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))):
  match h:
    case Inl{lt}:
      Inl{lt}
    case Inr{(+eq, few)}:
      match few:
        case Inl{lt}:
          Inr{(eq, Inl{lt})}
        case Inr{(+same, z)}:
          +ea = {F.same_area(a, area(e), n, pn, (%Equal.sym(Nat, n, k, same) : {Obj.weight(a, n, _) == Obj.weight(area(e), _, n) : Nat}; eq)) : {a == area(e) : Nat}}
          Inr{(eq, Inr{(same,
            (%same : Yes(Nat.is_le(Nat.mul(n, c), Nat.mul(_, cost(e))))
             A.mul_le_mul_l(n, c, cost(e),
               cheap(e, (%Equal.sym(Nat, n, k, same) : L.works(q, e, _); w), Equal.sym(Nat, a, area(e), ea)))))})}

def cost_if(b: Bool, +q: L.Request, +a: Nat, +n: Nat, +c: Nat, +e: G.Design, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), +pk: Yes(Nat.is_lt(0n, k)),
  cheap: Cheapest(q, a, n, c), floor: Floor(q, F.Plan{a, n}), w: L.works(q, e, k), +t: {F.wins(F.Plan{a, n}, F.Plan{area(e), k}) == b : Bool}) ->
    Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))):
  match b:
    case True{}:
      cost_go(q, a, n, c, e, k, pn, cheap, w, F.wins_true(F.Plan{a, n}, F.Plan{area(e), k}, t))
    case False{}:
      Empty.absurd(Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))),
        F.second(F.Beats(F.Plan{area(e), k}, F.Plan{a, n}), F.Beats(F.Plan{a, n}, F.Plan{area(e), k}) -> Empty,
          F.wins_false(F.Plan{a, n}, F.Plan{area(e), k}, t))(floor(e, k, pk, w)))

# The whole order: score, then copies, then total cost.
def Least(+q: L.Request, +d: G.Design, +n: Nat) -> Type:
  @+e:G.Design -> @+k:Nat -> @+pk:Yes(Nat.is_lt(0n, k)) -> L.works(q, e, k) ->
    Obj.no_worse(area(d), n, Nat.mul(n, cost(d)), area(e), k, Nat.mul(k, cost(e)))

law best_cost:
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +pn: Yes(Nat.is_lt(0n, n))
  for floor: Floor(q, F.Plan{area(d), n})
  for cheap: Cheapest(q, area(d), n, cost(d))
  Least(q, d, n)

def best_cost(q, d, n, pn, floor, cheap):
  e => k => +pk => w =>
    +e2 = e
    +k2 = k
    cost_if(F.wins(F.Plan{area(d), n}, F.Plan{area(e2), k2}), q, area(d), n, cost(d), e2, k2, pn, pk, cheap, floor, w, {==})
