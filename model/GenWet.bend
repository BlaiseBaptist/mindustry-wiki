import Base
import ./AnySupply.bend as S
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Every.bend as E
import ./Final.bend as F
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Rate.bend as R

# GenCopies and GenBest for prints that drink a liquid (GenLiquids.works).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The box with pipes is no smaller than the one without ----

def area(w: W.Wet) -> Nat:
  F.area_of(W.box(w))

def sub_low(a: Nat, b: Nat, c: Nat, h: Yes(Nat.is_le(a, b))) -> Yes(Nat.is_le(Nat.sub(a, c), Nat.sub(b, c))):
  match a b c:
    case 0n +b 0n:
      A.zero_le(Nat.sub(b, 0n))
    case 0n +b 1n+c:
      A.zero_le(Nat.sub(b, 1n+c))
    case 1n+a 0n c:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(1n+a, c), Nat.sub(0n, c))), A.false_true(h))
    case 1n+a 1n+b 0n:
      h
    case 1n+a 1n+b 1n+c:
      sub_low(a, b, c, h)

def sub_under(a: Nat, d: Nat) -> Yes(Nat.is_le(Nat.sub(a, d), 1n+a)):
  match a d:
    case 0n 0n:
      {==}
    case 0n 1n+d:
      {==}
    case 1n++a 0n:
      A.le_succ(1n+a)
    case 1n++a 1n++d:
      A.le_trans(Nat.sub(a, d), 1n+a, 1n+1n+a, sub_under(a, d), A.le_succ(1n+a))

def sub_high(a: Nat, c: Nat, d: Nat, h: Yes(Nat.is_le(c, d))) -> Yes(Nat.is_le(Nat.sub(a, d), Nat.sub(a, c))):
  match a c d:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n+d:
      {==}
    case 0n 1n+c 0n:
      {==}
    case 0n 1n+c 1n+d:
      {==}
    case 1n++a 0n 0n:
      A.le_refl(1n+a)
    case 1n++a 0n 1n++d:
      sub_under(a, d)
    case 1n+a 1n+c 0n:
      Empty.absurd(Yes(Nat.is_le(1n+a, Nat.sub(a, c))), A.false_true(h))
    case 1n+a 1n+c 1n+d:
      sub_high(a, c, d, h)

def side_up(+r: Nat, +l: Nat, +r2: Nat, +l2: Nat, +h: Yes(Nat.is_le(r, r2)), +g: Yes(Nat.is_le(l2, l))) -> Yes(Nat.is_le(Nat.sub(r, l), Nat.sub(r2, l2))):
  A.le_trans(Nat.sub(r, l), Nat.sub(r2, l), Nat.sub(r2, l2), sub_low(r, r2, l, h), sub_high(r2, l2, l, g))

def widen_area(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat) -> Yes(Nat.is_le(F.area_of(b), F.area_of(B.widen(b, x, y, s)))):
  match b:
    case B.Bounds{+l, +d, +r, +t}:
      A.mul_le_mul(Nat.sub(r, l), Nat.sub(Nat.max(r, Nat.add(x, s)), Nat.min(l, x)), Nat.sub(t, d), Nat.sub(Nat.max(t, Nat.add(y, s)), Nat.min(d, y)),
        side_up(r, l, Nat.max(r, Nat.add(x, s)), Nat.min(l, x), E.max_left(r, Nat.add(x, s)), E.min_left(l, x)),
        side_up(t, d, Nat.max(t, Nat.add(y, s)), Nat.min(d, y), E.max_left(t, Nat.add(y, s)), E.min_left(d, y)))

def pipes_area(ps: +List<W.Pipes>, +b: B.Bounds) -> Yes(Nat.is_le(F.area_of(b), F.area_of(W.around_all(ps, b)))):
  match ps:
    case Nil{}:
      A.le_refl(F.area_of(b))
    case Con{W.Laid{+k, +x, +y, rot, to}, +r}:
      A.le_trans(F.area_of(b), F.area_of(W.around_all(r, b)), F.area_of(B.widen(W.around_all(r, b), x, y, G.size(W.foot_block(k)))),
        pipes_area(r, b), widen_area(W.around_all(r, b), x, y, G.size(W.foot_block(k))))

def dry_area(w: W.Wet) -> Yes(Nat.is_le(Best.area(W.dry_of(w)), area(w))):
  match w:
    case W.Wet{+d, +ps, ss}:
      pipes_area(ps, L.bounds(G.tiles_of(d)))

# ---- Nothing scores lower ----

def Floor(+o: W.Order, +p: F.Plan) -> Type:
  @+e:W.Wet -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> W.works(o, e, c) -> F.Beats(p, F.Plan{area(e), c})

def items_work(+o: W.Order, +w: W.Wet, +n: Nat, h: W.works(o, w, n)) -> L.works(W.request_of(o), W.dry_of(w), n):
  (ok, items) = h
  items

# What no item print beats, no print with pipes beats.
law dry_floor:
  for +o: W.Order
  for +p: F.Plan
  for dry: Best.Floor(W.request_of(o), p)
  Floor(o, p)

def dry_floor(o, p, dry):
  e => c => pc => w =>
    F.beats_trans(p, F.Plan{Best.area(W.dry_of(e)), c}, F.Plan{area(e), c}, dry(W.dry_of(e), c, pc, items_work(o, e, c, w)),
      F.bigger(Best.area(W.dry_of(e)), area(e), c, dry_area(e)))

# As GenBest.Size, with the pipes in the box.
def Size(+r: G.Recipe, +ds: +List<W.Drink>, +one: R.Rate, limit: Nat -> Nat) -> Type:
  @+w:R.Rate -> @+bs:+List<R.Rate> -> @+there:+List<R.Rate> -> @+d:W.Wet -> @+n:Nat -> Up.positive(w) -> Yes(Nat.is_lt(0n, n)) ->
    W.works(W.Order{L.Request{r, w, bs}, ds, there}, d, n) -> Yes(Nat.is_le(limit(Best.makers_for(M.share(w, Nat.sub(n, 1n)), one)), area(d)))

def floor_go(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), +r: G.Recipe, +ds: +List<W.Drink>, +one: R.Rate, +w: R.Rate,
  +bs: +List<R.Rate>, +there: +List<R.Rate>, size: Size(r, ds, one, limit), +some: Up.positive(one), +want: Up.positive(w), +d: W.Wet, c: Nat, pc: Yes(Nat.is_lt(0n, c)),
  h: W.works(W.Order{L.Request{r, w, bs}, ds, there}, d, c)) -> F.Beats(F.lowest(~limit, Best.makers_for(w, one)), F.Plan{area(d), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.lowest(~limit, Best.makers_for(w, one)), F.Plan{area(d), 0n}), A.false_true(pc))
    case 1n++k:
      +K = {Best.makers_for(w, one) : Nat}
      F.beats_trans(F.lowest(~limit, K), F.Plan{limit(F.ceil(K, k)), 1n+k}, F.Plan{area(d), 1n+k},
        F.lowest_holds(~limit, ~least, K, k, Best.some_maker(w, one, want)),
        F.bigger(limit(F.ceil(K, k)), area(d), 1n+k,
          (%Best.share_makers(w, one, k, some) : Yes(Nat.is_le(limit(_), area(d)))
            %F.less_one(k) : Yes(Nat.is_le(limit(Best.makers_for(M.share(w, _), one)), area(d)))
            size(w, bs, there, d, 1n+k, want, {==}, h))))

law floor:
  for ~limit: Nat -> Nat
  for ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m)))
  for +one: R.Rate
  for +some: Up.positive(one)
  for o: W.Order
  for want: Up.positive(L.wanted_of(W.request_of(o)))
  for size: Size(L.recipe_of(W.request_of(o)), W.drinks_of(o), one, limit)
  Floor(o, F.lowest(~limit, Best.makers_for(L.wanted_of(W.request_of(o)), one)))

def floor(limit, least, one, some, o, want, size):
  match o:
    case W.Order{L.Request{+r, +w, +bs}, +ds, +there}:
      +yes = {want : Up.positive(w)}
      e => c => pc => h => floor_go(~limit, ~least, r, ds, one, w, bs, there, size, some, yes, e, c, pc, h)

# ---- Copies of a print ----

# The sources with just what r of the goal a second needs.
def drawn(ds: +List<W.Drink>, ss: +List<W.Source>, +r: R.Rate) -> +List<W.Source>:
  match ds ss:
    case Con{W.Drink{liquid, per, names}, more} Con{W.Source{x, y, from, old}, rest}:
      W.Source{x, y, from, L.times(per, r)} <> drawn(more, rest, r)
    case _ ss:
      ss

# A print with pipes: the item print p, one source for each drink.
type Print is Data:
  Print{dry: Up.Print, pipes: +List<W.Pipes>, sources: +List<W.Source>}

def dry_print(p: Print) -> Up.Print:
  match p:
    case Print{d, ps, ss}:
      d

def made(+rec: G.Recipe, +ds: +List<W.Drink>, p: Print, +r: R.Rate) -> W.Wet:
  match p:
    case Print{+d, ps, ss}:
      W.Wet{C.made(rec, d, r), ps, drawn(ds, ss, r)}

def design_of(o: W.Order, p: Print, +n: Nat) -> W.Wet:
  match o:
    case W.Order{L.Request{+rec, w, bs}, +ds, there}:
      made(rec, ds, p, M.share(w, Nat.sub(n, 1n)))

# The pipes are in order at every rate: r => {==} for a print that has its numbers.
def Laid(+rec: G.Recipe, +ds: +List<W.Drink>, +p: Print) -> Type:
  @+r:R.Rate -> M.Yes(W.laid(ds, made(rec, ds, p, r)))

# There is as much of each liquid as is used, and a source carries what a copy
# needs at top.
def fits(ds: +List<W.Drink>, ss: +List<W.Source>, bs: +List<R.Rate>, +w: R.Rate, +top: R.Rate) -> Data:
  match ds ss bs:
    case Nil{} _ _:
      Unit
    case Con{W.Drink{liquid, +per, names}, more} Con{s, rest} Con{b, left}:
      M.Both(R.Le(L.times(per, w), b), M.Both(R.Le(L.times(per, top), W.most()), fits(more, rest, left, w, top)))
    case _ _ _:
      {False{} == True{} : Bool}

def supply(ds: +List<W.Drink>, ss: +List<W.Source>, bs: +List<R.Rate>, +w: R.Rate, +top: R.Rate, +k: Nat, +le: R.Le(M.share(w, k), top), h: fits(ds, ss, bs, w, top)) ->
  M.Yes(W.enough(ds, drawn(ds, ss, M.share(w, k)), bs, M.share(w, k), k)):
  match ds ss bs:
    case Nil{} _ _:
      {==}
    case Con{W.Drink{liquid, +per, names}, +more} Con{W.Source{x, y, from, old}, +rest} Con{+b, +left}:
      (there, h2) = h
      (carried, others) = h2
      +u = {L.times(per, M.share(w, k)) : R.Rate}
      M.joined(R.is_le(u, u) && (R.is_le(u, M.share(b, k)) && R.is_le(u, W.most())), W.enough(more, drawn(more, rest, M.share(w, k)), left, M.share(w, k), k),
        M.joined(R.is_le(u, u), R.is_le(u, M.share(b, k)) && R.is_le(u, W.most()), R.refl(u),
          M.joined(R.is_le(u, M.share(b, k)), R.is_le(u, W.most()),
            (%Equal.sym(R.Rate, u, M.share(L.times(per, w), k), C.times_share(per, w, k)) : R.Le(_, M.share(b, k)); C.share_le(L.times(per, w), b, k, there)),
            R.trans(u, L.times(per, top), W.most(), C.times_le(per, M.share(w, k), top, le), carried))),
        supply(more, rest, left, w, top, k, le, others))
    case Con{d, more} Nil{} _:
      Empty.absurd(M.Yes(W.enough(Con{d, more}, Nil{}, bs, M.share(w, k), k)), A.false_true(h))
    case Con{d, more} Con{s, rest} Nil{}:
      Empty.absurd(M.Yes(W.enough(Con{d, more}, drawn(Con{d, more}, Con{s, rest}, M.share(w, k)), Nil{}, M.share(w, k), k)), A.false_true(h))

def Water(o: W.Order, p: Print, +top: R.Rate) -> Data:
  match o p:
    case W.Order{q, ds, there} Print{d, ps, ss}:
      fits(ds, ss, there, L.wanted_of(q), top)

# A print whose item part keeps up and whose pipes are in order: enough copies of
# it meet the law. As GenCopies.copies_work, with still, wet and water for the pipes.
law copies_work:
  for +p: Print
  for +top: R.Rate
  for o: W.Order
  for +core: C.Core(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for still: C.Placed(L.recipe_of(W.request_of(o)), dry_print(p))
  for wet: Laid(L.recipe_of(W.request_of(o)), W.drinks_of(o), p)
  for claim: Up.AnyUp(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for n: Nat
  for +want: Up.positive(L.wanted_of(W.request_of(o)))
  for +fit: C.Fits(W.request_of(o))
  for +water: Water(o, p, top)
  for +enough: C.Shared(W.request_of(o), n, top)
  W.works(o, design_of(o, p, n), n)

def copies_work(p, top, o, core, still, wet, claim, n, want, fit, water, enough):
  match p:
    case Print{+d, +ps, +ss}:
      match o:
        case W.Order{L.Request{+rec, +w, +bs}, +ds, +there}:
          match n:
            case 0n:
              Empty.absurd(W.works(W.Order{L.Request{rec, w, bs}, ds, there}, design_of(W.Order{L.Request{rec, w, bs}, ds, there}, Print{d, ps, ss}, 0n), 0n), C.no_copy(w, top, want, enough))
            case 1n++j:
              +k = {Nat.sub(1n+j, 1n) : Nat}
              +le = {(%C.pred_of(j) : R.Le(M.share(w, _), top); C.share_top(w, top, j, enough)) : R.Le(M.share(w, k), top)}
              (M.joined(W.laid(ds, made(rec, ds, Print{d, ps, ss}, M.share(w, k))), W.enough(ds, drawn(ds, ss, M.share(w, k)), there, M.share(w, k), k),
                  wet(M.share(w, k)), supply(ds, ss, there, w, top, k, le, water)),
                C.copies_work(d, top, L.Request{rec, w, bs}, core, still, claim, 1n+j, want, fit, enough))

# ---- The best answer ----

# w in n copies keeps the order, and nothing that keeps it scores lower, or the
# same with fewer copies.
def Best(+o: W.Order, +w: W.Wet, +n: Nat) -> Type:
  M.Yes(Nat.is_lt(0n, n)) & (W.works(o, w, n) & Floor(o, F.Plan{area(w), n}))

def pipes_of(p: Print) -> +List<W.Pipes>:
  match p:
    case Print{d, ps, ss}:
      ps

# The area is the same at every rate.
def made_area(+rec: G.Recipe, +ds: +List<W.Drink>, p: Print, +r: R.Rate) -> {area(made(rec, ds, p, r)) == area(W.Wet{Up.base_of(dry_print(p)), pipes_of(p), Nil{}}) : Nat}:
  match p:
    case Print{Up.Print{a, c, G.Design{G.Layout{w, h, ts}, ins, outs, grid}}, ps, ss}:
      {==}

def print_area(+p: Print) -> Nat:
  area(W.Wet{Up.base_of(dry_print(p)), pipes_of(p), Nil{}})

def lower_floor(+o: W.Order, +p: F.Plan, +low: F.Plan, +h: Yes(F.wins(p, low)), f: Floor(o, low)) -> Floor(o, p):
  e => c => pc => w => F.beats_trans(p, low, F.Plan{area(e), c}, F.wins_true(p, low, h), f(e, c, pc, w))

# floor: from floor, or from dry_floor and a floor of the item prints. low: a
# computation from the print's area, n and limit.
law best_print:
  for +p: Print
  for +top: R.Rate
  for +o: W.Order
  for +core: C.Core(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for still: C.Placed(L.recipe_of(W.request_of(o)), dry_print(p))
  for wet: Laid(L.recipe_of(W.request_of(o)), W.drinks_of(o), p)
  for claim: Up.AnyUp(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(W.request_of(o)))
  for +fit: C.Fits(W.request_of(o))
  for +water: Water(o, p, top)
  for +enough: C.Shared(W.request_of(o), n, top)
  for +limit: F.Plan
  for +low: Yes(F.wins(F.Plan{print_area(p), n}, limit))
  for floor: Floor(o, limit)
  Best(o, design_of(o, p, n), n)

def order_area(o: W.Order, +p: Print, +n: Nat) -> {area(design_of(o, p, n)) == print_area(p) : Nat}:
  match o:
    case W.Order{L.Request{+rec, +w, bs}, +ds, there}:
      made_area(rec, ds, p, M.share(w, Nat.sub(n, 1n)))

def best_print(p, top, o, core, still, wet, claim, n, want, fit, water, enough, limit, low, floor):
  (Best.copies_pos(n, L.wanted_of(W.request_of(o)), top, want, enough), (copies_work(p, top, o, core, still, wet, claim, n, want, fit, water, enough),
    %Equal.sym(Nat, area(design_of(o, p, n)), print_area(p), order_area(o, p, n)) : Floor(o, F.Plan{_, n})
    lower_floor(o, F.Plan{print_area(p), n}, limit, low, floor)))

# ---- Cost ----

def pipes_cost(ps: +List<W.Pipes>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{W.Laid{k, x, y, rot, to}, r}:
      Nat.add(W.pipe_cost(k), pipes_cost(r))

def cost(w: W.Wet) -> Nat:
  match w:
    case W.Wet{d, ps, ss}:
      Nat.add(Best.cost(d), pipes_cost(ps))

# A rival with the same score and copies has the same area, so what cost still
# needs is the least cost of a print of that one area.

def Cheapest(+q: W.Order, +a: Nat, +n: Nat, +c: Nat) -> Type:
  @+e:W.Wet -> W.works(q, e, n) -> {area(e) == a : Nat} -> Yes(Nat.is_le(c, cost(e)))

def cost_go(+q: W.Order, +a: Nat, +n: Nat, +c: Nat, +e: W.Wet, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), cheap: Cheapest(q, a, n, c),
  w: W.works(q, e, k), h: F.Beats(F.Plan{a, n}, F.Plan{area(e), k})) ->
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
               cheap(e, (%Equal.sym(Nat, n, k, same) : W.works(q, e, _); w), Equal.sym(Nat, a, area(e), ea)))))})}

def cost_if(b: Bool, +q: W.Order, +a: Nat, +n: Nat, +c: Nat, +e: W.Wet, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), +pk: Yes(Nat.is_lt(0n, k)),
  cheap: Cheapest(q, a, n, c), floor: Floor(q, F.Plan{a, n}), w: W.works(q, e, k), +t: {F.wins(F.Plan{a, n}, F.Plan{area(e), k}) == b : Bool}) ->
    Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))):
  match b:
    case True{}:
      cost_go(q, a, n, c, e, k, pn, cheap, w, F.wins_true(F.Plan{a, n}, F.Plan{area(e), k}, t))
    case False{}:
      Empty.absurd(Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))),
        F.second(F.Beats(F.Plan{area(e), k}, F.Plan{a, n}), F.Beats(F.Plan{a, n}, F.Plan{area(e), k}) -> Empty,
          F.wins_false(F.Plan{a, n}, F.Plan{area(e), k}, t))(floor(e, k, pk, w)))

# The whole order: score, then copies, then total cost.
def Least(+q: W.Order, +d: W.Wet, +n: Nat) -> Type:
  @+e:W.Wet -> @+k:Nat -> @+pk:Yes(Nat.is_lt(0n, k)) -> W.works(q, e, k) ->
    Obj.no_worse(area(d), n, Nat.mul(n, cost(d)), area(e), k, Nat.mul(k, cost(e)))

law best_cost:
  for +q: W.Order
  for +d: W.Wet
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
