import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# The official law for a print of any recipe (GenBlocks.Recipe): Rule.works with
# the recipe as data. GenSame.bend proves that for silicon the two are the same.
#
# works(q, d, n): n copies of the design d, each with an equal share of what q
# asks for and allows, keep the request however unevenly the items arrive, as
# long as no inlet falls behind the rate it guarantees.

# ---- Requests ----

# wanted: how much of the recipe's goal, in items a second. budget: how much of
# each item is there to take, in the order of the recipe's items. Where the
# list ends there is nothing.
type Request is Data:
  Request{recipe: G.Recipe, wanted: Rate.Rate, budget: +List<Rate.Rate>}

def recipe_of(q: Request) -> G.Recipe:
  match q:
    case Request{r, w, b}:
      r

def wanted_of(q: Request) -> Rate.Rate:
  match q:
    case Request{r, w, b}:
      w

def budget_of(q: Request) -> +List<Rate.Rate>:
  match q:
    case Request{r, w, b}:
      b

def shares(bs: +List<Rate.Rate>, +extra: Nat) -> +List<Rate.Rate>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{b, rest}:
      M.share(b, extra) <> shares(rest, extra)

# One copy's share. extra: the copies beyond the first.
def split(q: Request, +extra: Nat) -> Request:
  match q:
    case Request{r, w, b}:
      Request{r, M.share(w, extra), shares(b, extra)}

def times(a: Rate.Rate, b: Rate.Rate) -> Rate.Rate:
  match a b:
    case Rate.Rate{n, p} Rate.Rate{m, +q}:
      Rate.Rate{Nat.mul(n, m), Nat.add(Nat.mul(p, 1n+q), q)}

# How much of an item from outside goes into what q wants.
def use(q: Request, +item: Nat) -> Rate.Rate:
  match q:
    case Request{r, w, b}:
      times(S.nth_rate(G.uses_of(r), item), w)

# ---- Legality: the port rules ----

def widen(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat) -> B.Bounds:
  B.widen(b, x, y, s)

def bounds(ts: +List<G.Tile>) -> B.Bounds:
  match ts:
    case Nil{}:
      B.Bounds{0n, 0n, 0n, 0n}
    case Con{G.Tile{+b, +x, +y, rot, item, to, links}, Nil{}}:
      B.Bounds{x, y, Nat.add(x, G.size(b)), Nat.add(y, G.size(b))}
    case Con{G.Tile{+b, x, y, rot, item, to, links}, rest}:
      widen(bounds(rest), x, y, G.size(b))

# A port is a distribution block: not a maker and not a node.
def is_port(b: G.Block) -> Bool:
  match b:
    case G.Factory{k}:
      False{}
    case G.Node{}:
      False{}
    case G.Large{}:
      False{}
    case G.Void{}:
      False{}
    case o:
      True{}

# Items a second an inlet may take (rule P10), as Blocks.carries.
def carries(b: G.Block) -> Rate.Rate:
  match b:
    case G.Phase{}:
      Rate.Rate{30n, 0n}
    case G.Conveyor{}:
      Rate.Rate{4n, 0n}
    case o:
      Rate.Rate{11n, 0n}

# Items that the recipe takes from outside.
def is_input(+r: G.Recipe, item: Nat) -> Bool:
  Nat.is_lt(0n, Rate.num(S.nth_rate(G.uses_of(r), item)))

def inlet_at(s: Maybe<&2, G.Spot>, +r: G.Recipe, +b: B.Bounds, x: Nat, y: Nat, from: Game.Rot, item: Nat, rate: Rate.Rate) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      is_port(blk) && (B.looks_out(b, x, y, from) && (is_input(r, item) && Rate.is_le(rate, carries(blk))))

def inlets_ok(ins: +List<G.Inlet>, +r: G.Recipe, +tiles: +List<G.Tile>, +b: B.Bounds) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{+x, +y, from, item, rate}, rest}:
      inlet_at(G.find(tiles, 0n, x, y), r, b, x, y, from, item, rate) && inlets_ok(rest, r, tiles, b)

# An outlet that is a belt points out.
def outlet_at(s: Maybe<&2, G.Spot>, +b: B.Bounds, x: Nat, y: Nat, +dir: Game.Rot) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      is_port(blk) && (B.looks_out(b, x, y, dir) && (Bool.not(G.is_belt(blk)) || P.same_rot(rot, dir)))

def outlets_ok(outs: +List<P.Outlet>, +tiles: +List<G.Tile>, +b: B.Bounds) -> Bool:
  match outs:
    case Nil{}:
      True{}
    case Con{P.Outlet{+x, +y, dir}, rest}:
      outlet_at(G.find(tiles, 0n, x, y), b, x, y, dir) && outlets_ok(rest, tiles, b)

def total(ins: +List<G.Inlet>, +item: Nat) -> Rate.Rate:
  match ins:
    case Nil{}:
      Rate.Rate{0n, 0n}
    case Con{G.Inlet{x, y, from, i, rate}, rest}:
      P.counted(Nat.is_eq(i, item), rate, total(rest, item))

def inlets_of(ins: +List<G.Inlet>, +item: Nat) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{G.Inlet{x, y, from, i, rate}, rest}:
      Nat.add(M.ones(Nat.is_eq(i, item)), inlets_of(rest, item))

# How many inlets of the item bring less than 30 a second.
def slack(ins: +List<G.Inlet>, +item: Nat) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{G.Inlet{x, y, from, i, rate}, rest}:
      Nat.add(M.ones(Nat.is_eq(i, item) && Bool.not(L.full(rate))), slack(rest, item))

# The inlets take no more of the item than the budget, and are no more than it needs.
def within(+ins: +List<G.Inlet>, +item: Nat, +budget: Rate.Rate) -> Bool:
  Rate.is_le(total(ins, item), budget) && B.minimal(inlets_of(ins, item), budget)

# P10 for one item: the inlets bring what is used, there are at most
# ceil(use / 30) of them, and all but one are full.
def enough(+ins: +List<G.Inlet>, +item: Nat, +u: Rate.Rate) -> Bool:
  Rate.is_le(u, total(ins, item)) && (B.minimal(inlets_of(ins, item), u) && Nat.is_le(slack(ins, item), 1n))

# The n items from place i on: those from outside are within the budget and enough.
def supplied_ok(n: Nat, +i: Nat, +ins: +List<G.Inlet>, +q: Request) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+m:
      (Bool.not(is_input(recipe_of(q), i)) ||
        (within(ins, i, S.nth_rate(budget_of(q), i)) && enough(ins, i, use(q, i)))) && supplied_ok(m, 1n+i, ins, q)

def same_nats(xs: +List<Nat>, ys: +List<Nat>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{y, s}:
      Nat.is_eq(x, y) && same_nats(r, s)
    case _ _:
      False{}

def same_maker(a: G.Maker, b: G.Maker) -> Bool:
  match a b:
    case G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} G.Maker{b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11}:
      Nat.is_eq(a0, b0) && (Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (Bool.not(Bool.xor(a3, b3)) && (Nat.is_eq(a4, b4) &&
        (U32.is_eq(a5, b5) && (U32.is_eq(a6, b6) && (Nat.is_eq(a7, b7) && (Nat.is_eq(a8, b8) && (same_nats(a9, b9) &&
          (Nat.is_eq(a10, b10) && Nat.is_eq(a11, b11)))))))))))

def one_of(ks: +List<G.Maker>, +k: G.Maker) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{m, rest}:
      same_maker(k, m) || one_of(rest, k)

def known(b: G.Block, r: G.Recipe) -> Bool:
  match b:
    case G.Factory{k}:
      one_of(G.makers_of(r), k)
    case o:
      True{}

def set_ok(set: Maybe<&2, Nat>, r: G.Recipe) -> Bool:
  match set:
    case None{}:
      True{}
    case Some{i}:
      Nat.is_lt(i, G.kinds_of(r))

# Every maker is one of the recipe's, and no block is set to an item that the
# recipe doesn't have. (A sorter set to such an item does what an unset one
# does; an unloader set to one does nothing.)
def all_known(ts: +List<G.Tile>, +r: G.Recipe) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{G.Tile{b, x, y, rot, set, to, links}, rest}:
      (known(b, r) && set_ok(set, r)) && all_known(rest, r)

def makers(ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{G.Tile{G.Factory{k}, x, y, rot, item, to, links}, rest}:
      1n+makers(rest)
    case Con{t, rest}:
      makers(rest)

def needs_power(ts: +List<G.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{G.Tile{b, x, y, rot, item, to, links}, rest}:
      G.uses_power(b) || needs_power(rest)

def all_nodes(gs: +List<Game.Link>, +tiles: +List<G.Tile>) -> Bool:
  match gs:
    case Nil{}:
      True{}
    case Con{Game.Link{x, y}, rest}:
      B.is_some(G.is_node_spot(G.find(tiles, 0n, x, y))) && all_nodes(rest, tiles)

# Blocks.ports_ok, for one copy's share q. If something in the print uses power,
# the print has a power node of its own, small or large, that the outside grid
# links to: grid names nodes of the print (all_nodes), and isn't empty then. A
# node outside doesn't count.
def ports_ok(d: G.Design, +q: Request) -> Bool:
  match d:
    case G.Design{G.Layout{w, h, +tiles}, +ins, +outs, +grid}:
      +b = bounds(tiles)
      B.box_ok(b) && (Nat.is_lt(0n, makers(tiles)) && (B.some_outlet(outs) &&
        (inlets_ok(ins, recipe_of(q), tiles, b) && (outlets_ok(outs, tiles, b) &&
        ((B.some_link(grid) || Bool.not(needs_power(tiles))) && (P.distinct(grid) && all_nodes(grid, tiles)))))))

def inlets(d: G.Design) -> +List<G.Inlet>:
  match d:
    case G.Design{layout, ins, outs, grid}:
      ins

# q: one copy's share.
def legal(+d: G.Design, +q: Request) -> Bool:
  (all_known(G.tiles_of(d), recipe_of(q)) && G.placed(d)) &&
    (ports_ok(d, q) && supplied_ok(G.kinds_of(recipe_of(q)), 0n, inlets(d), q))

# ---- What the outside may offer (P11) ----

# The inlets with other rates, in order. Where rs ends, the design's own stay.
def refit(ins: +List<G.Inlet>, rs: +List<Rate.Rate>) -> +List<G.Inlet>:
  match ins rs:
    case Nil{} _:
      Nil{}
    case Con{i, rest} Nil{}:
      i <> rest
    case Con{G.Inlet{x, y, from, item, old}, rest} Con{r, more}:
      G.Inlet{x, y, from, item, r} <> refit(rest, more)

def supplied(d: G.Design, rs: +List<Rate.Rate>) -> G.Design:
  match d:
    case G.Design{layout, ins, outs, grid}:
      G.Design{layout, refit(ins, rs), outs, grid}

def takes(s: Maybe<&2, G.Spot>, r: Rate.Rate) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      Rate.is_le(r, carries(b))

# before: the design's other inlets that came earlier. An inlet may bring any
# rate its block carries, down to its own rate or to what the makers use
# beyond the design's other inlets, whichever is less.
def offer(ins: +List<G.Inlet>, rs: +List<Rate.Rate>, +before: +List<G.Inlet>, +tiles: +List<G.Tile>, +q: Request) -> Bool:
  match ins rs:
    case Con{G.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, more}:
      takes(G.find(tiles, 0n, x, y), r) && ((Rate.is_le(old, r) ||
        Rate.is_le(use(q, item), total(G.Inlet{x, y, from, item, r} <> List.append(&2, G.Inlet, before, rest), item))) &&
        offer(rest, more, G.Inlet{x, y, from, item, old} <> before, tiles, q))
    case _ _:
      True{}

# rs are rates the outside may offer instead of the design's, each inlet on its own.
def offers(+d: G.Design, rs: +List<Rate.Rate>, +q: Request) -> Bool:
  offer(inlets(d), rs, Nil{}, G.tiles_of(d), q)

# ---- Running, with one item or none a tick at each inlet ----
# As in AnySupply, whose notes say what an inlet brings, when it is full and what
# it guarantees. What is seen of an inlet (Seen, Enough) is used from there.

def loaded(fs: +List<G.Feed>, +bs: +List<Bool>) -> +List<G.Feed>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{G.Feed{entry, dir, back, item, rate}, rest}:
      G.Feed{entry, dir, back, item, Rate.Rate{M.ones(S.head_bool(bs)), 0n}} <> loaded(rest, S.tail_bool(bs))

def fed(m: G.Plant, h: S.Haul, s: G.State) -> G.Live:
  match m:
    case G.Plant{parts, feeds, gauge}:
      G.Live{G.Plant{parts, loaded(feeds, S.brings_of(h)), gauge}, s}

def live_state(x: G.Live) -> G.State:
  match x:
    case G.Live{m, s}:
      s

def after(m: G.Plant, h: S.Haul, s: G.State) -> G.State:
  live_state(G.step(fed(m, h, s)))

# What a print makes of the arrivals w, the first tick first.
def gained(~out: G.Live -> Nat, w: +List<S.Haul>, +m: G.Plant, +s: G.State) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, rest}:
      Nat.add(out(fed(m, h, s)), gained(~out, rest, m, after(m, h, s)))

def levels_of(s: G.State) -> +List<Nat>:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      levels

def look(+i: Nat, h: S.Haul, s: G.State) -> S.Seen:
  S.Seen{S.nth_bool(S.brings_of(h), i), Nat.is_le(5n, S.nth_nat(levels_of(s), i))}

# What inlet i sees of the arrivals.
def seen(w: +List<S.Haul>, +i: Nat, +m: G.Plant, +s: G.State) -> +List<S.Seen>:
  match w:
    case Nil{}:
      Nil{}
    case Con{+h, rest}:
      look(i, h, after(m, h, s)) <> seen(rest, i, m, after(m, h, s))

# Every inlet brings what gs guarantees, in items a tick.
def Fair(+gs: +List<Rate.Rate>, +w: +List<S.Haul>, +m: G.Plant, +s: G.State) -> Type:
  @+i:Nat -> S.Enough(S.nth_rate(gs, i), seen(w, i, m, s))

# n copies make at least r a tick, up to one constant for all arrivals.
def sure(~out: G.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: G.Plant, +s: G.State) -> Type:
  &c:Nat -> @+w:+List<S.Haul> -> Fair(gs, w, m, s) ->
    I.covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, gained(~out, w, m, s))), c))

def sure_from(~out: G.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: G.Live) -> Type:
  match x:
    case G.Live{+m, +s}:
      sure(~out, r, n, gs, m, s)

def feed_rates(fs: +List<G.Feed>) -> +List<Rate.Rate>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{G.Feed{entry, dir, back, item, rate}, rest}:
      rate <> feed_rates(rest)

def site_feeds(s: G.Site) -> +List<G.Feed>:
  match s:
    case G.Site{places, feeds, nodes, own}:
      feeds

# What the inlets of e bring a tick, in the order of the feeds.
def asked(e: G.Design) -> +List<Rate.Rate>:
  feed_rates(site_feeds(G.site(e)))

# ---- The makers' work ----
# A maker works in a tick when its craft progress takes one full step
# (as Timing.pace), at the maker's own pace.

def wound(+p: U32, +whole: U32) -> U32:
  M.lower(M.pick(U32.is_lt(p, whole), p, (p - whole : U32)), whole)

def paced(+gain: U32, +whole: U32, p: U32) -> U32:
  wound(M.rounded((p + gain : U32)), whole)

# A maker and its craft progress.
type Turn is Data:
  Turn{maker: G.Maker, progress: U32}

# The makers of a print in the order of their cells, which no tick changes.
def turns(cs: +List<G.Cell>) -> +List<Turn>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{G.Craft{k, held, p, turn}, r}:
      Turn{k, p} <> turns(r)
    case Con{c, r}:
      turns(r)

# How many makers of this name took a full step from xs to ys.
def worked(xs: +List<Turn>, ys: +List<Turn>, +name: Nat) -> Nat:
  match xs ys:
    case Con{Turn{+k, p}, r} Con{Turn{k2, p2}, s}:
      Nat.add(M.ones(Nat.is_eq(G.name_of(k), name) && U32.is_eq(p2, paced(G.gain_of(k), G.whole_of(k), p))), worked(r, s, name))
    case _ _:
      0n

# After a fault nothing counts as work.
def between(a: G.State, b: G.State, +name: Nat) -> Nat:
  match a b:
    case G.State{xs, o1, l1, c1, w1, f1} G.State{ys, o2, l2, c2, w2, f2}:
      M.deliver(f2, worked(turns(xs), turns(ys), name))

def gauge_of(x: G.Live) -> Nat:
  match x:
    case G.Live{G.Plant{parts, feeds, gauge}, s}:
      gauge

# The makers named by the gauge that work at full speed in the coming tick.
def work(+x: G.Live) -> Nat:
  between(live_state(x), live_state(G.step(x)), gauge_of(x))

# ---- The law ----

# In the file's order.
def start(+j: G.Job) -> G.Live:
  G.init(j)

# For each kind of maker: what w of the goal a second needs of its work.
def Works(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: G.Live) -> Type:
  match ts:
    case Nil{}:
      Unit
    case Con{G.Toil{+name, +ticks}, rest}:
      sure_from(~(y => work(y)), Rate.per_tick(times(ticks, w)), n, gs, G.aim(name, x)) & Works(rest, w, n, gs, x)

# With the game's 32-bit floats some makers now and then take a tick longer for a
# craft than craftTime, so what they deliver falls behind without end; for those
# (the recipe's toils) the work is counted. The crafts of the others never take
# longer and now and then a tick less, so there counting ticks would fall behind.
# For them the goal is delivered under Float too. A recipe without toils asks for
# just that, so leaving one out of the list never makes the law easier to meet.
def Floats(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +y: G.Live) -> Type:
  match ts:
    case Nil{}:
      sure_from(~G.report, Rate.per_tick(w), n, gs, y)
    case Con{+t, +rest}:
      Works(t <> rest, w, n, gs, y)

# x: the start under Nominal timing, y: under Float. The goal is delivered
# under Nominal timing, and also under Float or the makers do the work for it.
def Steady(+r: G.Recipe, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: G.Live, +y: G.Live) -> Type:
  sure_from(~G.report, Rate.per_tick(w), n, gs, x) & Floats(G.toils_of(r), w, n, gs, y)

def holds(+q: Request, +n: Nat, +d: G.Design, +gs: +List<Rate.Rate>, +l: B.Luck) -> Type:
  Steady(recipe_of(q), wanted_of(q), n, gs, start(G.Job{recipe_of(q), d, M.Nominal{}, l}), start(G.Job{recipe_of(q), d, M.Float{}, l}))

# As AnySupply.suits: a linked phase conveyor connected above 11 a second has at
# least 11 guaranteed.
def suits(xs: +List<G.Inlet>, ys: +List<G.Inlet>) -> Bool:
  match xs ys:
    case Con{G.Inlet{x, y, from, item, r}, rest} Con{G.Inlet{x2, y2, from2, item2, g}, more}:
      (Bool.not(B.fast(r)) || Rate.is_le(S.eleven(), g)) && suits(rest, more)
    case _ _:
      True{}

# rs: the rates the print is connected for. gs: what the inlets guarantee.
def keeps_any(+q: Request, +d: G.Design, +n: Nat) -> Type:
  @rs:+List<Rate.Rate> -> @gs:+List<Rate.Rate> ->
    M.Yes(offers(d, rs, split(q, Nat.sub(n, 1n)))) -> M.Yes(offers(d, gs, split(q, Nat.sub(n, 1n)))) ->
    M.Yes(suits(inlets(supplied(d, rs)), inlets(supplied(d, gs)))) -> @l:B.Luck ->
      holds(q, n, supplied(d, rs), asked(supplied(d, gs)), l)

# The official law.
def works(+q: Request, +d: G.Design, +n: Nat) -> Type:
  M.Yes(legal(d, split(q, Nat.sub(n, 1n)))) & keeps_any(q, d, n)
