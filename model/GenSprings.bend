import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as Po
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# The law for prints that get a liquid from water extractors or pumps of their
# own, for an item (GenLiquids) or a liquid (GenPour) as the goal. Liquid from
# outside is allowed too, so prints of both ways are rivals of each other.
#
# What a computation settles (plumbed): the pipes and springs stand on free tiles,
# every maker that drinks is reached, no pipe gets two liquids, no conduit pours on
# the ground, the springs have power from the print's own nodes and take none
# from the makers, and there is enough: see fed.
#
# What is taken for granted, and not proved about the game:
#   - Pipes carry whatever is asked of them, and share it out so that all makers
#     get what they need, if any way of sharing does. The game moves half the
#     difference in fullness each tick, in 32-bit floats. model/LIQUIDS.md of
#     session fluids has what each pipe carries: far more than any spring gives,
#     but for long rows of liquid routers, 7200 / (n + 1) a second for n.
#     Tested by explore/recipe/share.py on random prints with cultivators,
#     extractors, routers and conduits: all make what the largest flow allows.
#   - A maker that gets just enough on average keeps the pace of the item print.
#     In the game it works slower instead of in turns, and its tank evens that out.
#   - A pump's ground gives all of its tiles full measure (liquidMultiplier 1),
#     and an extractor's ground has no bonus or lack of water. The rates are the
#     game's in exact numbers: its 0.11 is a float, less by one part in 180 million.
#   - What a spring or pipe stands in for an item block is an empty tile: neither
#     takes items or gives any. A phase conduit has its power.
#
# Not here: a liquid that a maker of the print makes for another (slag for a
# separator, oil for a compressor). There the items of the one maker would have to
# be counted along with those of the other.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Springs ----

type Pump is Data:
  Extractor{}
  Mechanical{}
  Rotary{}
  Impulse{}

# x, y is the lower left tile, liquid the game's id of what it gives.
type Spring is Data:
  Spring{pump: Pump, x: Nat, y: Nat, liquid: Nat}

# Blocks.java:2939-2950 and 2299-2321. An extractor gives 0.11 a tick; a pump
# pumpAmount for each of its tiles: 7/60, 0.2 and 0.22 a tick. Units a second.
def gives(k: Pump) -> R.Rate:
  match k:
    case Extractor{}:
      R.Rate{33n, 4n}
    case Mechanical{}:
      R.Rate{7n, 0n}
    case Rotary{}:
      R.Rate{48n, 0n}
    case Impulse{}:
      R.Rate{594n, 4n}

# A block of the same size and use of power. It is never run, only placed and
# linked. No maker of a recipe has such a name.
def pump_block(k: Pump) -> G.Block:
  match k:
    case Extractor{}:
      G.Factory{G.Maker{100n, 2n, 120n, True{}, 1n, 0, 0, 0n, 0n, Nil{}, 0n, 0n}}
    case Mechanical{}:
      G.Factory{G.Maker{101n, 1n, 25n, False{}, 1n, 0, 0, 0n, 0n, Nil{}, 0n, 0n}}
    case Rotary{}:
      G.Factory{G.Maker{102n, 2n, 175n, True{}, 1n, 0, 0, 0n, 0n, Nil{}, 0n, 0n}}
    case Impulse{}:
      G.Factory{G.Maker{103n, 3n, 275n, True{}, 1n, 0, 0, 0n, 0n, Nil{}, 0n, 0n}}

def stand(s: Spring) -> G.Tile:
  match s:
    case Spring{k, x, y, liquid}:
      G.Tile{pump_block(k), x, y, Game.East{}, None{}, None{}, Nil{}}

def stands(ss: +List<Spring>) -> +List<G.Tile>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{s, r}:
      stand(s) <> stands(r)

# ---- The request and the design ----

# A liquid from an outside conduit.
type Tap is Data:
  Tap{liquid: Nat, source: W.Source}

# order: as in GenLiquids; there may be 0 of a liquid outside. full: for each
# drink, what one maker uses a second at full speed. ground: the liquids there is
# ground for that pumps can stand on; extractors need none. juice: the goal is a
# liquid (GenPour).
type Call is Data:
  Call{order: W.Order, full: +List<R.Rate>, ground: +List<Nat>, juice: Bool}

# drain: where the goal leaves, if it is a liquid.
type Own is Data:
  Own{dry: G.Design, pipes: +List<W.Pipes>, taps: +List<Tap>, springs: +List<Spring>, drain: Maybe<&2, P.Outlet>}

def dry_of(w: Own) -> G.Design:
  match w:
    case Own{d, ps, ts, ss, dr}:
      d

def request_of(c: Call) -> L.Request:
  match c:
    case Call{o, fs, gs, j}:
      W.request_of(o)

def juice_of(c: Call) -> Bool:
  match c:
    case Call{o, fs, gs, j}:
      j

# ---- Where the liquids get ----

# What one tap or spring gives, and all the jets that come of it.
type Spout is Data:
  Spout{liquid: Nat, rate: R.Rate, jets: +List<W.Jet>}

def from_springs(ss: +List<Spring>, +ps: +List<W.Pipes>) -> +List<Spout>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{Spring{+k, x, y, liquid}, r}:
      Spout{liquid, gives(k), Po.poured(G.Tile{pump_block(k), x, y, Game.East{}, None{}, None{}, Nil{}}, ps)} <> from_springs(r, ps)

def rate_of(s: W.Source) -> R.Rate:
  match s:
    case W.Source{x, y, from, rate}:
      rate

def spouts(ts: +List<Tap>, +ss: +List<Spring>, +ps: +List<W.Pipes>) -> +List<Spout>:
  match ts:
    case Nil{}:
      from_springs(ss, ps)
    case Con{Tap{liquid, +s}, r}:
      Spout{liquid, rate_of(s), W.jets(ps, s)} <> spouts(r, ss, ps)

def all_jets(xs: +List<Spout>) -> +List<W.Jet>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{Spout{liquid, rate, js}, r}:
      List.append(&2, W.Jet, js, all_jets(r))

def all_tight(xs: +List<Spout>, +solid: +List<G.Tile>, +out: W.Jet) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Spout{liquid, rate, js}, r}:
      Po.tight(js, solid, out) && all_tight(r, solid, out)

# The pipe p gets no liquid but this one.
def only(xs: +List<Spout>, +p: W.Pipes, +i: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Spout{liquid, rate, js}, r}:
      (Nat.is_eq(liquid, i) || Bool.not(Po.filled(js, p))) && only(r, p, i)

def one_liquid(xs: +List<Spout>, +p: W.Pipes) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Spout{+liquid, rate, js}, +r}:
      (Bool.not(Po.filled(js, p)) || only(r, p, liquid)) && one_liquid(r, p)

# Two liquids may cross in a junction, but meet nowhere else.
def pure(qs: +List<W.Pipes>, +xs: +List<Spout>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (Po.crosses(p) || one_liquid(xs, p)) && pure(r, xs)

# ---- Enough for all ----

# Which spouts of this liquid reach the maker, in their order.
def row(xs: +List<Spout>, +i: Nat, +t: G.Tile) -> +List<Bool>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{Spout{liquid, rate, js}, r}:
      (Nat.is_eq(liquid, i) && W.met(js, t)) <> row(r, i, t)

def some(bs: +List<Bool>) -> Bool:
  match bs:
    case Nil{}:
      False{}
    case Con{b, r}:
      b || some(r)

def row_if(b: Bool, t: G.Tile, +xs: +List<Spout>, +i: Nat, rest: +List<+List<Bool>>) -> +List<+List<Bool>>:
  match b:
    case True{}:
      row(xs, i, t) <> rest
    case False{}:
      rest

# A row for every maker that drinks this.
def rows(ts: +List<G.Tile>, +names: +List<Nat>, +xs: +List<Spout>, +i: Nat) -> +List<+List<Bool>>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{G.Tile{+b, x, y, rot, item, to, links}, r}:
      row_if(W.drinks_here(b, names), G.Tile{b, x, y, rot, item, to, links}, xs, i, rows(r, names, xs, i))

def all_some(rs: +List<+List<Bool>>) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{b, r}:
      some(b) && all_some(r)

def plus_if(same: Bool, n: Nat, m: Nat, p: Nat, q: Nat) -> R.Rate:
  match same:
    case True{}:
      R.Rate{Nat.add(n, m), p}
    case False{}:
      R.add(R.Rate{n, p}, R.Rate{m, q})

# The sum, with small numbers if both are counted in the same parts.
def plus(a: R.Rate, b: R.Rate) -> R.Rate:
  match a b:
    case R.Rate{n, +p} R.Rate{m, +q}:
      plus_if(Nat.is_eq(p, q), n, m, p, q)

def rate_if(b: Bool, r: R.Rate, rest: R.Rate) -> R.Rate:
  match b:
    case True{}:
      plus(r, rest)
    case False{}:
      rest

# What the marked spouts give together, and so much more.
def total(xs: +List<Spout>, bs: +List<Bool>, more: R.Rate) -> R.Rate:
  match xs bs:
    case Con{Spout{liquid, rate, js}, r} Con{b, s}:
      rate_if(b, rate, total(r, s, more))
    case _ _:
      more

def either(xs: +List<Bool>, ys: +List<Bool>) -> +List<Bool>:
  match xs ys:
    case Con{a, r} Con{b, s}:
      (a || b) <> either(r, s)
    case Nil{} ys:
      ys
    case xs Nil{}:
      xs

# need: what is used a second. For every choice of makers: what reaches one of
# them, and what the others use at full speed, is no less than need. That is so just
# if the springs' liquid can be shared out to makers that together use need.
# seen: the spouts that reach the chosen, rest: what the others use.
def cuts(rs: +List<+List<Bool>>, +xs: +List<Spout>, +one: R.Rate, +seen: +List<Bool>, +rest: R.Rate, +need: R.Rate) -> Bool:
  match rs:
    case Nil{}:
      R.is_le(need, total(xs, seen, rest))
    case Con{b, +r}:
      cuts(r, xs, one, seen, plus(one, rest), need) && cuts(r, xs, one, either(b, seen), rest, need)

# w: what a copy is asked for.
def fed(ds: +List<W.Drink>, fs: +List<R.Rate>, +xs: +List<Spout>, +tiles: +List<G.Tile>, +w: R.Rate) -> Bool:
  match ds fs:
    case Nil{} _:
      True{}
    case Con{W.Drink{liquid, per, names}, more} Con{one, rest}:
      cuts(rows(tiles, names, xs, liquid), xs, one, Nil{}, R.Rate{0n, 0n}, L.times(per, w)) && fed(more, rest, xs, tiles, w)
    case _ _:
      False{}

def fed_in(ds: +List<W.Drink>, fs: +List<R.Rate>, x: Own, +w: R.Rate) -> Bool:
  match x:
    case Own{d, +ps, ts, ss, dr}:
      fed(ds, fs, spouts(ts, ss, ps), G.tiles_of(d), w)

# Every maker that drinks is reached.
def reached(ds: +List<W.Drink>, +xs: +List<Spout>, +tiles: +List<G.Tile>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{W.Drink{liquid, per, names}, more}:
      all_some(rows(tiles, names, xs, liquid)) && reached(more, xs, tiles)

# ---- Power ----

# Every spring that needs power has it.
def all_lit(ss: +List<G.Tile>, on: +List<Bool>) -> Bool:
  match ss on:
    case Nil{} _:
      True{}
    case Con{t, r} Con{o, os}:
      (Bool.not(G.uses_power(G.block_of(t))) || o) && all_lit(r, os)
    case Con{t, r} Nil{}:
      False{}

# What has power without the springs has it with them.
def still_lit(before: +List<Bool>, now: +List<Bool>, ss: +List<G.Tile>) -> Bool:
  match before now:
    case Con{b, r} Con{o, os}:
      (Bool.not(b) || o) && still_lit(r, os, ss)
    case Nil{} os:
      all_lit(ss, os)
    case Con{b, r} Nil{}:
      False{}

def lit(s: G.Site, +ss: +List<G.Tile>) -> Bool:
  match s:
    case G.Site{+places, feeds, +nodes, +own}:
      still_lit(G.power(places, nodes, own), G.power(List.append(&2, G.Tile, places, G.shift(ss)), nodes, own), ss)

# ---- In order ----

def around_springs(ss: +List<Spring>, b: B.Bounds) -> B.Bounds:
  match ss:
    case Nil{}:
      b
    case Con{Spring{+k, x, y, liquid}, r}:
      B.widen(around_springs(r, b), x, y, G.size(pump_block(k)))

def box(w: Own) -> B.Bounds:
  match w:
    case Own{d, ps, ts, ss, dr}:
      W.around_all(ps, around_springs(ss, L.bounds(G.tiles_of(d))))

# An extractor finds water (0) everywhere, a pump what the ground has.
def grounded(ss: +List<Spring>, +ground: +List<Nat>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{Spring{k, x, y, liquid}, r}:
      match k:
        case Extractor{}:
          Nat.is_eq(liquid, 0n) && grounded(r, ground)
        case o:
          W.among(ground, liquid) && grounded(r, ground)

def taps_in(ts: +List<Tap>, +ps: +List<W.Pipes>, +b: B.Bounds) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{Tap{liquid, s}, r}:
      W.source_ok(s, ps, b) && taps_in(r, ps, b)

# The place 0, 0 is left of and below the print: no jet of the print is meant.
def nowhere() -> W.Jet:
  W.Jet{0n, 0n, Game.South{}, W.ByOther{}}

# For an item: no drain. For a liquid: it runs off from every maker to the drain,
# at the edge of the box b, and meets none of the liquids that are drunk.
def runs_off(juice: Bool, dr: Maybe<&2, P.Outlet>, +tiles: +List<G.Tile>, +wet: +List<W.Jet>, +ps: +List<W.Pipes>, +solid: +List<G.Tile>, +b: B.Bounds) -> Bool:
  match juice dr:
    case True{} Some{P.Outlet{+x, +y, +dir}}:
      B.looks_out(b, x, y, dir) && Po.all_drained(tiles, wet, ps, solid, P.Outlet{x, y, dir}, W.pipe_at(ps, 0n, 1n+x, 1n+y))
    case False{} None{}:
      True{}
    case _ _:
      False{}

def in_order(juice: Bool, dr: Maybe<&2, P.Outlet>, ds: +List<W.Drink>, +ground: +List<Nat>, +d: G.Design, +ps: +List<W.Pipes>, +ts: +List<Tap>, +ss: +List<Spring>,
  +xs: +List<Spout>, +feet: +List<G.Tile>, +b: B.Bounds) -> Bool:
  ((B.box_ok(b) && W.ports_out(d, b)) && ((G.apart(List.append(&2, G.Tile, G.shift(feet), G.places_of(G.site(d)))) && W.links_ok(ps, ps)) &&
    (grounded(ss, ground) && taps_in(ts, ps, b)))) &&
  ((all_tight(xs, List.append(&2, G.Tile, feet, G.tiles_of(d)), nowhere()) && pure(ps, xs)) &&
    ((reached(ds, xs, G.tiles_of(d)) && lit(G.site(d), stands(ss))) &&
      runs_off(juice, dr, G.tiles_of(d), all_jets(xs), ps, List.append(&2, G.Tile, feet, G.tiles_of(d)), b)))

def laid(juice: Bool, ds: +List<W.Drink>, +ground: +List<Nat>, w: Own) -> Bool:
  match w:
    case Own{+d, +ps, +ts, +ss, dr}:
      in_order(juice, dr, ds, ground, d, ps, ts, ss, spouts(ts, ss, ps), List.append(&2, G.Tile, W.feet(ps), stands(ss)),
        W.around_all(ps, around_springs(ss, L.bounds(G.tiles_of(d)))))

# ---- From outside ----

def drawn(ts: +List<Tap>, +i: Nat) -> R.Rate:
  match ts:
    case Nil{}:
      R.Rate{0n, 0n}
    case Con{Tap{liquid, s}, r}:
      rate_if(Nat.is_eq(liquid, i), rate_of(s), drawn(r, i))

def carried(ts: +List<Tap>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{Tap{liquid, s}, r}:
      R.is_le(rate_of(s), W.most()) && carried(r)

# A copy takes no more of a liquid than its part of what there is.
def within(ds: +List<W.Drink>, bs: +List<R.Rate>, +ts: +List<Tap>, +extra: Nat) -> Bool:
  match ds bs:
    case Nil{} _:
      True{}
    case Con{W.Drink{liquid, per, names}, more} Con{b, left}:
      R.is_le(drawn(ts, liquid), M.share(b, extra)) && within(more, left, ts, extra)
    case _ _:
      False{}

def among_drinks(ds: +List<W.Drink>, +i: Nat) -> Bool:
  match ds:
    case Nil{}:
      False{}
    case Con{W.Drink{liquid, per, names}, r}:
      Nat.is_eq(liquid, i) || among_drinks(r, i)

def known_taps(ts: +List<Tap>, +ds: +List<W.Drink>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{Tap{liquid, s}, r}:
      among_drinks(ds, liquid) && known_taps(r, ds)

def taps_of(w: Own) -> +List<Tap>:
  match w:
    case Own{d, ps, ts, ss, dr}:
      ts

def taps_ok(+ds: +List<W.Drink>, bs: +List<R.Rate>, +ts: +List<Tap>, +extra: Nat) -> Bool:
  within(ds, bs, ts, extra) && (carried(ts) && known_taps(ts, ds))

# One outside conduit takes away what a copy makes.
def small(juice: Bool, +w: R.Rate) -> Bool:
  match juice:
    case True{}:
      R.is_le(w, W.most())
    case False{}:
      True{}

# ---- The law ----

def plumbed(c: Call, +w: Own, +n: Nat) -> Bool:
  match c:
    case Call{W.Order{L.Request{r, +want, bs}, +ds, there}, fs, gs, +j}:
      (laid(j, ds, gs, w) && fed_in(ds, fs, w, M.share(want, Nat.sub(n, 1n)))) &&
        (taps_ok(ds, there, taps_of(w), Nat.sub(n, 1n)) && small(j, M.share(want, Nat.sub(n, 1n))))

# The item print alone does its work: GenLaw's law, or GenPour's for a liquid.
def Runs(juice: Bool, +q: L.Request, +d: G.Design, +n: Nat) -> Type:
  match juice:
    case True{}:
      M.Yes(Po.legal(d, L.split(q, Nat.sub(n, 1n)))) & Po.keeps_any(q, d, n)
    case False{}:
      L.works(q, d, n)

# n copies of w serve c.
def works(+c: Call, +w: Own, +n: Nat) -> Type:
  M.Yes(plumbed(c, w, n)) & Runs(juice_of(c), request_of(c), dry_of(w), n)

# ---- Nothing scores lower ----

def area(w: Own) -> Nat:
  F.area_of(box(w))

def springs_cost(ss: +List<Spring>) -> Nat:
  match ss:
    case Nil{}:
      0n
    case Con{Spring{k, x, y, liquid}, r}:
      Nat.add(G.cost(pump_block(k)), springs_cost(r))

def cost(w: Own) -> Nat:
  match w:
    case Own{d, ps, ts, ss, dr}:
      Nat.add(Nat.add(Best.cost(d), Wet.pipes_cost(ps)), springs_cost(ss))

def springs_area(ss: +List<Spring>, +b: B.Bounds) -> Yes(Nat.is_le(F.area_of(b), F.area_of(around_springs(ss, b)))):
  match ss:
    case Nil{}:
      A.le_refl(F.area_of(b))
    case Con{Spring{+k, +x, +y, liquid}, +r}:
      A.le_trans(F.area_of(b), F.area_of(around_springs(r, b)), F.area_of(B.widen(around_springs(r, b), x, y, G.size(pump_block(k)))),
        springs_area(r, b), Wet.widen_area(around_springs(r, b), x, y, G.size(pump_block(k))))

# The box with pipes and springs is no smaller than the item print's.
def dry_area(w: Own) -> Yes(Nat.is_le(Best.area(dry_of(w)), area(w))):
  match w:
    case Own{+d, +ps, ts, +ss, dr}:
      +b = {L.bounds(G.tiles_of(d)) : B.Bounds}
      A.le_trans(F.area_of(b), F.area_of(around_springs(ss, b)), F.area_of(W.around_all(ps, around_springs(ss, b))),
        springs_area(ss, b), Wet.pipes_area(ps, around_springs(ss, b)))

def Floor(+o: Call, +p: F.Plan) -> Type:
  @+e:Own -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> works(o, e, c) -> F.Beats(p, F.Plan{area(e), c})

def items_work(+q: L.Request, -P: Data, +d: G.Design, +n: Nat, h: P & L.works(q, d, n)) -> L.works(q, d, n):
  (ok, items) = h
  items

# For an item as the goal: what no item print beats, no print with pipes and
# springs beats. (Weak: a cultivator alone is 2x2.)
law dry_floor:
  for +o: W.Order
  for +fs: +List<R.Rate>
  for +gs: +List<Nat>
  for +p: F.Plan
  for dry: Best.Floor(W.request_of(o), p)
  Floor(Call{o, fs, gs, False{}}, p)

def dry_floor(o, fs, gs, p, dry):
  e => c => pc => w =>
    F.beats_trans(p, F.Plan{Best.area(dry_of(e)), c}, F.Plan{area(e), c},
      dry(dry_of(e), c, pc, items_work(W.request_of(o), M.Yes(plumbed(Call{o, fs, gs, False{}}, e, c)), dry_of(e), c, w)),
      F.bigger(Best.area(dry_of(e)), area(e), c, dry_area(e)))

# As GenBest.Size, with pipes and springs in the box. one: what a maker makes a second.
def Size(+r: G.Recipe, +ds: +List<W.Drink>, +fs: +List<R.Rate>, +gs: +List<Nat>, +j: Bool, +one: R.Rate, limit: Nat -> Nat) -> Type:
  @+w:R.Rate -> @+bs:+List<R.Rate> -> @+there:+List<R.Rate> -> @+d:Own -> @+n:Nat -> Up.positive(w) -> Yes(Nat.is_lt(0n, n)) ->
    works(Call{W.Order{L.Request{r, w, bs}, ds, there}, fs, gs, j}, d, n) -> Yes(Nat.is_le(limit(Best.makers_for(M.share(w, Nat.sub(n, 1n)), one)), area(d)))

def floor_go(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), +r: G.Recipe, +ds: +List<W.Drink>, +fs: +List<R.Rate>, +gs: +List<Nat>, +j: Bool,
  +one: R.Rate, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, size: Size(r, ds, fs, gs, j, one, limit), +some: Up.positive(one), +want: Up.positive(w), +d: Own, c: Nat,
  pc: Yes(Nat.is_lt(0n, c)), h: works(Call{W.Order{L.Request{r, w, bs}, ds, there}, fs, gs, j}, d, c)) -> F.Beats(F.lowest(~limit, Best.makers_for(w, one)), F.Plan{area(d), c}):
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
  for +fs: +List<R.Rate>
  for +gs: +List<Nat>
  for +j: Bool
  for want: Up.positive(L.wanted_of(W.request_of(o)))
  for size: Size(L.recipe_of(W.request_of(o)), W.drinks_of(o), fs, gs, j, one, limit)
  Floor(Call{o, fs, gs, j}, F.lowest(~limit, Best.makers_for(L.wanted_of(W.request_of(o)), one)))

def floor(limit, least, one, some, o, fs, gs, j, want, size):
  match o:
    case W.Order{L.Request{+r, +w, +bs}, +ds, +there}:
      +yes = {want : Up.positive(w)}
      e => c => pc => h => floor_go(~limit, ~least, r, ds, fs, gs, j, one, w, bs, there, size, some, yes, e, c, pc, h)

# ---- Copies of a print ----

# The item print p with its pipes and springs. taps: at the rates they have at
# every request.
type Print is Data:
  Print{dry: Up.Print, pipes: +List<W.Pipes>, taps: +List<Tap>, springs: +List<Spring>, drain: Maybe<&2, P.Outlet>}

def dry_print(p: Print) -> Up.Print:
  match p:
    case Print{d, ps, ts, ss, dr}:
      d

def print_taps(p: Print) -> +List<Tap>:
  match p:
    case Print{d, ps, ts, ss, dr}:
      ts

def made(+rec: G.Recipe, p: Print, +r: R.Rate) -> Own:
  match p:
    case Print{d, ps, ts, ss, dr}:
      Own{C.made(rec, d, r), ps, ts, ss, dr}

def design_of(c: Call, p: Print, +n: Nat) -> Own:
  match c:
    case Call{W.Order{L.Request{+rec, w, bs}, ds, there}, fs, gs, j}:
      made(rec, p, M.share(w, Nat.sub(n, 1n)))

# All is in order at every rate, and there is enough at the rate top. For a print
# that has its numbers: r => {==}.
def Laid(c: Call, +p: Print, +top: R.Rate) -> Type:
  match c:
    case Call{W.Order{L.Request{+rec, w, bs}, +ds, there}, +fs, +gs, +j}:
      @+r:R.Rate -> M.Yes(laid(j, ds, gs, made(rec, p, r)) && fed_in(ds, fs, made(rec, p, r), top))

# Enough for need is enough for less.
def cuts_less(rs: +List<+List<Bool>>, +xs: +List<Spout>, +one: R.Rate, +seen: +List<Bool>, +rest: R.Rate, +a: R.Rate, +b: R.Rate, +le: R.Le(a, b), +h: Yes(cuts(rs, xs, one, seen, rest, b))) ->
    Yes(cuts(rs, xs, one, seen, rest, a)):
  match rs:
    case Nil{}:
      R.trans(a, b, total(xs, seen, rest), le, h)
    case Con{+m, +r}:
      +x = {cuts(r, xs, one, seen, plus(one, rest), b) : Bool}
      +y = {cuts(r, xs, one, either(m, seen), rest, b) : Bool}
      M.joined(cuts(r, xs, one, seen, plus(one, rest), a), cuts(r, xs, one, either(m, seen), rest, a),
        cuts_less(r, xs, one, seen, plus(one, rest), a, b, le, M.left(x, y, h)),
        cuts_less(r, xs, one, either(m, seen), rest, a, b, le, M.right(x, y, h)))

def fed_less(ds: +List<W.Drink>, fs: +List<R.Rate>, +xs: +List<Spout>, +tiles: +List<G.Tile>, +w: R.Rate, +top: R.Rate, +le: R.Le(w, top), +h: Yes(fed(ds, fs, xs, tiles, top))) ->
    Yes(fed(ds, fs, xs, tiles, w)):
  match ds fs:
    case Nil{} _:
      {==}
    case Con{W.Drink{+liquid, +per, +names}, +more} Con{+one, +rest}:
      +rs = {rows(tiles, names, xs, liquid) : +List<+List<Bool>>}
      +x = {cuts(rs, xs, one, Nil{}, R.Rate{0n, 0n}, L.times(per, top)) : Bool}
      M.joined(cuts(rs, xs, one, Nil{}, R.Rate{0n, 0n}, L.times(per, w)), fed(more, rest, xs, tiles, w),
        cuts_less(rs, xs, one, Nil{}, R.Rate{0n, 0n}, L.times(per, w), L.times(per, top), C.times_le(per, w, top, le), M.left(x, fed(more, rest, xs, tiles, top), h)),
        fed_less(more, rest, xs, tiles, w, top, le, M.right(x, fed(more, rest, xs, tiles, top), h)))
    case Con{d, more} Nil{}:
      h

def fed_in_less(+ds: +List<W.Drink>, +fs: +List<R.Rate>, x: Own, +w: R.Rate, +top: R.Rate, +le: R.Le(w, top), h: Yes(fed_in(ds, fs, x, top))) -> Yes(fed_in(ds, fs, x, w)):
  match x:
    case Own{+d, +ps, +ts, +ss, dr}:
      fed_less(ds, fs, spouts(ts, ss, ps), G.tiles_of(d), w, top, le, h)

def small_less(j: Bool, +w: R.Rate, +top: R.Rate, +le: R.Le(w, top), h: Yes(small(j, top))) -> Yes(small(j, w)):
  match j:
    case True{}:
      R.trans(w, top, W.most(), le, h)
    case False{}:
      {==}

def made_taps(+rec: G.Recipe, p: Print, +r: R.Rate) -> {print_taps(p) == taps_of(made(rec, p, r)) : +List<Tap>}:
  match p:
    case Print{d, ps, ts, ss, dr}:
      {==}

def made_dry(+rec: G.Recipe, p: Print, +r: R.Rate) -> {C.made(rec, dry_print(p), r) == dry_of(made(rec, p, r)) : G.Design}:
  match p:
    case Print{d, ps, ts, ss, dr}:
      {==}

# What the taps take, in n copies. For numbers: {==}.
def Water(c: Call, p: Print, +n: Nat) -> Data:
  match c:
    case Call{W.Order{q, +ds, there}, fs, gs, j}:
      Yes(taps_ok(ds, there, print_taps(p), Nat.sub(n, 1n)))

# If the item print does its work in n copies, so does the print with its springs.
law copies_go:
  for +p: Print
  for +top: R.Rate
  for c: Call
  for laid: Laid(c, p, top)
  for +n: Nat
  for water: Water(c, p, n)
  for less: Yes(small(juice_of(c), top))
  for +le: R.Le(M.share(L.wanted_of(request_of(c)), Nat.sub(n, 1n)), top)
  for runs: Runs(juice_of(c), request_of(c), C.made(L.recipe_of(request_of(c)), dry_print(p), M.share(L.wanted_of(request_of(c)), Nat.sub(n, 1n))), n)
  works(c, design_of(c, p, n), n)

def copies_go(p, top, c, order, n, water, less, le, runs):
  match c:
    case Call{W.Order{L.Request{+rec, +w, +bs}, +ds, +there}, +fs, +gs, +j}:
      +k = {Nat.sub(n, 1n) : Nat}
      +x = {made(rec, p, M.share(w, k)) : Own}
      +a = {laid(j, ds, gs, x) : Bool}
      +all = {order(M.share(w, k)) : M.Yes(a && fed_in(ds, fs, x, top))}
      (M.joined(a && fed_in(ds, fs, x, M.share(w, k)), taps_ok(ds, there, taps_of(x), k) && small(j, M.share(w, k)),
          M.joined(a, fed_in(ds, fs, x, M.share(w, k)), M.left(a, fed_in(ds, fs, x, top), all),
            fed_in_less(ds, fs, x, M.share(w, k), top, le, M.right(a, fed_in(ds, fs, x, top), all))),
          M.joined(taps_ok(ds, there, taps_of(x), k), small(j, M.share(w, k)),
            (%made_taps(rec, p, M.share(w, k)) : M.Yes(taps_ok(ds, there, _, k)); water),
            small_less(j, M.share(w, k), top, le, less))),
        (%made_dry(rec, p, M.share(w, k)) : Runs(j, L.Request{rec, w, bs}, _, n); runs))

def share_n(+q: L.Request, +top: R.Rate, n: Nat, +want: Up.positive(L.wanted_of(q)), +enough: C.Shared(q, n, top)) -> R.Le(M.share(L.wanted_of(q), Nat.sub(n, 1n)), top):
  match q n:
    case L.Request{rec, +w, bs} 0n:
      Empty.absurd(R.Le(M.share(w, Nat.sub(0n, 1n)), top), C.no_copy(w, top, want, enough))
    case L.Request{rec, +w, bs} 1n++j:
      %C.pred_of(j) : R.Le(M.share(w, _), top)
      C.share_top(w, top, j, enough)

def dry_made(q: L.Request, +p: Up.Print, +n: Nat) -> {C.design_of(p, q, n) == C.made(L.recipe_of(q), p, M.share(L.wanted_of(q), Nat.sub(n, 1n))) : G.Design}:
  match q:
    case L.Request{rec, w, bs}:
      {==}

# ENOUGH COPIES WORK, for an item as the goal. As GenCopies.copies_work.
law copies_work:
  for +p: Print
  for +top: R.Rate
  for +o: W.Order
  for +fs: +List<R.Rate>
  for +gs: +List<Nat>
  for +core: C.Core(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for still: C.Placed(L.recipe_of(W.request_of(o)), dry_print(p))
  for laid: Laid(Call{o, fs, gs, False{}}, p, top)
  for claim: Up.AnyUp(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(W.request_of(o)))
  for +fit: C.Fits(W.request_of(o))
  for +water: Water(Call{o, fs, gs, False{}}, p, n)
  for +enough: C.Shared(W.request_of(o), n, top)
  works(Call{o, fs, gs, False{}}, design_of(Call{o, fs, gs, False{}}, p, n), n)

def copies_work(p, top, o, fs, gs, core, still, laid, claim, n, want, fit, water, enough):
  +q = {W.request_of(o) : L.Request}
  copies_go(p, top, Call{o, fs, gs, False{}}, laid, n, water, {==}, share_n(q, top, n, want, enough),
    %dry_made(q, dry_print(p), n) : L.works(q, _, n)
    C.copies_work(dry_print(p), top, q, core, still, claim, n, want, fit, enough))

def pour_runs(+q: L.Request, +p: Up.Print, +top: R.Rate, +core: Po.Core(L.recipe_of(q), p, top), still: C.Placed(L.recipe_of(q), p), claim: Po.AnyPour(L.recipe_of(q), p, top), n: Nat,
  +want: Up.positive(L.wanted_of(q)), +fit: C.Fits(q), +enough: C.Shared(q, n, top)) -> Runs(True{}, q, C.made(L.recipe_of(q), p, M.share(L.wanted_of(q), Nat.sub(n, 1n))), n):
  match q n:
    case L.Request{+rec, +w, +bs} 0n:
      Empty.absurd(Runs(True{}, L.Request{rec, w, bs}, C.made(rec, p, M.share(w, Nat.sub(0n, 1n))), 0n), C.no_copy(w, top, want, enough))
    case L.Request{+rec, +w, +bs} 1n++j:
      Po.items_ok(rec, p, top, core, still, claim, w, bs, j, want, fit, C.share_top(w, top, j, enough))

# The same for a liquid as the goal. less: a copy makes no more at top than one
# outside conduit takes.
law pour_copies_work:
  for +p: Print
  for +top: R.Rate
  for +o: W.Order
  for +fs: +List<R.Rate>
  for +gs: +List<Nat>
  for +core: Po.Core(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for still: C.Placed(L.recipe_of(W.request_of(o)), dry_print(p))
  for laid: Laid(Call{o, fs, gs, True{}}, p, top)
  for claim: Po.AnyPour(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(W.request_of(o)))
  for +fit: C.Fits(W.request_of(o))
  for +water: Water(Call{o, fs, gs, True{}}, p, n)
  for +less: R.Le(top, W.most())
  for +enough: C.Shared(W.request_of(o), n, top)
  works(Call{o, fs, gs, True{}}, design_of(Call{o, fs, gs, True{}}, p, n), n)

def pour_copies_work(p, top, o, fs, gs, core, still, laid, claim, n, want, fit, water, less, enough):
  +q = {W.request_of(o) : L.Request}
  copies_go(p, top, Call{o, fs, gs, True{}}, laid, n, water, less, share_n(q, top, n, want, enough),
    pour_runs(q, dry_print(p), top, core, still, claim, n, want, fit, enough))

# ---- The best answer ----

def Best(+c: Call, +w: Own, +n: Nat) -> Type:
  M.Yes(Nat.is_lt(0n, n)) & (works(c, w, n) & Floor(c, F.Plan{area(w), n}))

def bare(p: Print) -> Own:
  match p:
    case Print{d, ps, ts, ss, dr}:
      Own{Up.base_of(d), ps, ts, ss, dr}

def print_area(+p: Print) -> Nat:
  area(bare(p))

# The area is the same at every rate.
def made_area(+rec: G.Recipe, p: Print, +r: R.Rate) -> {area(made(rec, p, r)) == print_area(p) : Nat}:
  match p:
    case Print{Up.Print{a, c, G.Design{G.Layout{w, h, ts}, ins, outs, grid}}, ps, taps, ss, dr}:
      {==}

def order_area(c: Call, +p: Print, +n: Nat) -> {area(design_of(c, p, n)) == print_area(p) : Nat}:
  match c:
    case Call{W.Order{L.Request{+rec, +w, bs}, ds, there}, fs, gs, j}:
      made_area(rec, p, M.share(w, Nat.sub(n, 1n)))

def lower_floor(+o: Call, +p: F.Plan, +low: F.Plan, +h: Yes(F.wins(p, low)), f: Floor(o, low)) -> Floor(o, p):
  e => c => pc => w => F.beats_trans(p, low, F.Plan{area(e), c}, F.wins_true(p, low, h), f(e, c, pc, w))

# works: from copies_work or pour_copies_work. floor: from floor or dry_floor.
# low: a computation from the print's area, n and limit.
law best_print:
  for +p: Print
  for +top: R.Rate
  for +c: Call
  for +n: Nat
  for +want: Up.positive(L.wanted_of(request_of(c)))
  for +enough: C.Shared(request_of(c), n, top)
  for serves: works(c, design_of(c, p, n), n)
  for +limit: F.Plan
  for +low: Yes(F.wins(F.Plan{print_area(p), n}, limit))
  for floor: Floor(c, limit)
  Best(c, design_of(c, p, n), n)

def best_print(p, top, c, n, want, enough, serves, limit, low, floor):
  (Best.copies_pos(n, L.wanted_of(request_of(c)), top, want, enough), (serves,
    %Equal.sym(Nat, area(design_of(c, p, n)), print_area(p), order_area(c, p, n)) : Floor(c, F.Plan{_, n})
    lower_floor(c, F.Plan{print_area(p), n}, limit, low, floor)))

# ---- Cost ----

# A rival with the same score and copies has the same area, so what cost still
# needs is the least cost of a print of that one area.

def Cheapest(+q: Call, +a: Nat, +n: Nat, +c: Nat) -> Type:
  @+e:Own -> works(q, e, n) -> {area(e) == a : Nat} -> Yes(Nat.is_le(c, cost(e)))

def cost_go(+q: Call, +a: Nat, +n: Nat, +c: Nat, +e: Own, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), cheap: Cheapest(q, a, n, c),
  w: works(q, e, k), h: F.Beats(F.Plan{a, n}, F.Plan{area(e), k})) ->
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
               cheap(e, (%Equal.sym(Nat, n, k, same) : works(q, e, _); w), Equal.sym(Nat, a, area(e), ea)))))})}

def cost_if(b: Bool, +q: Call, +a: Nat, +n: Nat, +c: Nat, +e: Own, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), +pk: Yes(Nat.is_lt(0n, k)),
  cheap: Cheapest(q, a, n, c), floor: Floor(q, F.Plan{a, n}), w: works(q, e, k), +t: {F.wins(F.Plan{a, n}, F.Plan{area(e), k}) == b : Bool}) ->
    Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))):
  match b:
    case True{}:
      cost_go(q, a, n, c, e, k, pn, cheap, w, F.wins_true(F.Plan{a, n}, F.Plan{area(e), k}, t))
    case False{}:
      Empty.absurd(Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))),
        F.second(F.Beats(F.Plan{area(e), k}, F.Plan{a, n}), F.Beats(F.Plan{a, n}, F.Plan{area(e), k}) -> Empty,
          F.wins_false(F.Plan{a, n}, F.Plan{area(e), k}, t))(floor(e, k, pk, w)))

# The whole order: score, then copies, then total cost.
def Least(+q: Call, +d: Own, +n: Nat) -> Type:
  @+e:Own -> @+k:Nat -> @+pk:Yes(Nat.is_lt(0n, k)) -> works(q, e, k) ->
    Obj.no_worse(area(d), n, Nat.mul(n, cost(d)), area(e), k, Nat.mul(k, cost(e)))

law best_cost:
  for +q: Call
  for +d: Own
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
