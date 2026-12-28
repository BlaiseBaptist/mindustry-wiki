import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# The ways items take through a print, as lists of blocks.
#
# Everything a list is judged by is where the blocks stand, their kinds, rotations, set items
# and links: no states, no ticks. Blocks are numbered as in site(d): the print's own tiles in
# the design's order (moved 4 to the right and up, as Blocks does), then the blocks outside.

# ---- Steps ----

# An item at block `at`. dir: the way it moves, for a sorter, a gate or a junction; East for any
# other block. deep: how many sorters and gates it is passing in this update, this one included
# (1 or 2); 0 for any other block.
type Stop is Data:
  Stop{at: Nat, dir: Game.Rot, deep: Nat}

def is_gate(b: B.Block) -> Bool:
  match b:
    case B.Sorter{}:
      True{}
    case B.Inverted{}:
      True{}
    case B.Overflow{}:
      True{}
    case B.Underflow{}:
      True{}
    case o:
      False{}

def is_junction(b: B.Block) -> Bool:
  match b:
    case B.Junction{}:
      True{}
    case o:
      False{}

def is_span(b: B.Block) -> Bool:
  match b:
    case B.Bridge{}:
      True{}
    case B.Phase{}:
      True{}
    case o:
      False{}

# Where an item stands that enters block k, of kind b, moving in dir. deep: the sorters and
# gates passed just before.
def arrive(b: B.Block, k: Nat, dir: Game.Rot, deep: Nat) -> Stop:
  match b:
    case B.Sorter{}:
      Stop{k, dir, 1n+deep}
    case B.Inverted{}:
      Stop{k, dir, 1n+deep}
    case B.Overflow{}:
      Stop{k, dir, 1n+deep}
    case B.Underflow{}:
      Stop{k, dir, 1n+deep}
    case B.Junction{}:
      Stop{k, dir, 0n}
    case o:
      Stop{k, Game.East{}, 0n}

def same_stop(a: Stop, b: Stop) -> Bool:
  match a b:
    case Stop{i, d, n} Stop{j, e, m}:
      Nat.is_eq(i, j) && (P.same_rot(d, e) && Nat.is_eq(n, m))

def no_way(w: Maybe<&2, B.Way>) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      False{}

# A gate or a sorter whose item it isn't sends an item that moves in `in` out to `out`.
def turns(+in: Game.Rot, +out: Game.Rot) -> Bool:
  P.same_rot(out, B.right(in)) || P.same_rot(out, B.left(in))

def ahead_or(straight: Bool, +in: Game.Rot, +out: Game.Rot) -> Bool:
  match straight:
    case True{}:
      P.same_rot(out, in)
    case False{}:
      turns(in, out)

# Block k, the tile t, can hand the item to its side `out`. in: the stop's direction.
def gives(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +in: Game.Rot, +out: Game.Rot, +item: M.Item) -> Bool:
  match t:
    case B.Tile{b, x, y, +rot, +set, to, links}:
      match b:
        case B.Smelter{}:
          M.same_item(item, M.Silicon{})
        case B.Conveyor{}:
          P.same_rot(out, rot)
        case B.Titanium{}:
          P.same_rot(out, rot)
        case B.Armored{}:
          P.same_rot(out, rot)
        case B.Plastanium{}:
          True{}
        case B.Junction{}:
          P.same_rot(out, in)
        case B.Bridge{}:
          no_way(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, links})) && B.bit(B.open_sides(ts, k), out)
        case B.Phase{}:
          no_way(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, links})) && B.bit(B.open_sides(ts, k), out)
        case B.Sorter{}:
          ahead_or(B.same_set(set, item), in, out)
        case B.Inverted{}:
          ahead_or(Bool.not(B.same_set(set, item)), in, out)
        case B.Overflow{}:
          P.same_rot(out, in) || turns(in, out)
        case B.Underflow{}:
          P.same_rot(out, in) || turns(in, out)
        case B.Router{}:
          True{}
        case B.Distributor{}:
          True{}
        case B.Unloader{}:
          H.lets(set, item)
        case o:
          False{}

# The tile t takes the item, moving in dir, from a block that touches it. belt: that block is a
# conveyor (not plastanium).
def takes(t: B.Tile, +ts: +List<B.Tile>, +dir: Game.Rot, +belt: Bool, +item: M.Item) -> Bool:
  match t:
    case B.Tile{b, x, y, +rot, set, to, links}:
      match b:
        case B.Smelter{}:
          H.raw(item)
        case B.Conveyor{}:
          Bool.not(P.same_rot(dir, B.back(rot)))
        case B.Titanium{}:
          Bool.not(P.same_rot(dir, B.back(rot)))
        case B.Armored{}:
          P.same_rot(dir, rot) || (belt && Bool.not(P.same_rot(dir, B.back(rot))))
        case B.Plastanium{}:
          True{}
        case B.Bridge{}:
          B.not_ahead(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, links}), dir)
        case B.Phase{}:
          B.not_ahead(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, links}), dir)
        case B.Node{}:
          False{}
        case B.Unloader{}:
          False{}
        case B.Driver{}:
          False{}
        case o:
          True{}

# An unloader takes the item out of a smelter or a plastanium conveyor that touches it.
def drawn_by(by: B.Block, from: B.Block, +set: Maybe<&2, M.Item>, +item: M.Item) -> Bool:
  match by from:
    case B.Unloader{} B.Smelter{}:
      H.lets(set, item)
    case B.Unloader{} B.Plastanium{}:
      H.lets(set, item)
    case _ _:
      False{}

def draws(from: B.Block, by: B.Tile, +item: M.Item) -> Bool:
  match by:
    case B.Tile{b, x, y, rot, set, to, links}:
      drawn_by(b, from, set, item)

# Through the side `side` of p, which q touches.
def by_side(side: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, a: Stop, b: Stop) -> Bool:
  match side:
    case None{}:
      False{}
    case Some{+out}:
      match a:
        case Stop{+i, +in, +n}:
          match b:
            case Stop{+j, +dir, +m}:
              (same_stop(arrive(B.block_of(q), j, out, n), Stop{j, dir, m}) && Nat.is_le(m, 2n)) &&
                ((gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) ||
                  draws(B.block_of(p), q, item))

def by_link(way: Maybe<&2, B.Way>, b: Stop) -> Bool:
  match way:
    case None{}:
      False{}
    case Some{B.Way{k, d}}:
      same_stop(Stop{k, Game.East{}, 0n}, b)

def at_of(a: Stop) -> Nat:
  match a:
    case Stop{i, d, n}:
      i

def hop(p: Maybe<&2, B.Tile>, q: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop) -> Bool:
  match p q:
    case Some{+p} Some{+q}:
      by_side(B.touching(p, q), p, q, ts, item, a, b) || by_link(B.link_way(ts, p), b)
    case _ _:
      False{}

# One step: the item goes from a to b, a block that touches a, or the end of a's link.
def step(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop) -> Bool:
  hop(List.get(&2, B.Tile, ts, at_of(a)), List.get(&2, B.Tile, ts, at_of(b)), ts, item, a, b)

# ---- Lists ----

# on: xs is read the way the item goes. Else it is read backwards, the last block first.
def along(on: Bool, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop) -> Bool:
  match on:
    case True{}:
      step(ts, item, a, b)
    case False{}:
      step(ts, item, b, a)

def route(xs: +List<Stop>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+a, rest}:
      match rest:
        case Nil{}:
          True{}
        case Con{+b, r}:
          along(on, ts, item, a, b) && route(b <> r, on, ts, item)

def first(xs: +List<Stop>) -> Maybe<&2, Stop>:
  match xs:
    case Nil{}:
      None{}
    case Con{x, r}:
      Some{x}

def last(xs: +List<Stop>) -> Maybe<&2, Stop>:
  match xs:
    case Nil{}:
      None{}
    case Con{x, r}:
      match r:
        case Nil{}:
          Some{x}
        case Con{y, s}:
          last(y <> s)

def places(d: B.Design) -> +List<B.Tile>:
  B.places_of(B.site(d))

# How many of the places are the print's own.
def own(d: B.Design) -> Nat:
  List.length(&2, B.Tile, B.tiles_of(d))

# The item enters the print at a: a stands on an inlet for it, and takes from that side (a
# bridge or phase conveyor takes from outside along a link too).
def let_in(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, +item: M.Item, +a: Stop) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{B.Spot{k, +t}}:
      same_stop(arrive(B.block_of(t), k, dir, 0n), a) && (is_span(B.block_of(t)) || takes(t, ts, dir, True{}, item))

def enters(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{x, y, +from, i, rate}, rest}:
      (M.same_item(i, item) && let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(from), item, a)) || enters(rest, ts, item, a)

# Silicon leaves the print at a: a stands on an outlet and gives to that side.
def let_out(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, a: Stop) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{B.Spot{+k, t}}:
      match a:
        case Stop{i, in, n}:
          Nat.is_eq(k, i) && gives(t, ts, k, in, dir, M.Silicon{})

def leaves(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +a: Stop) -> Bool:
  match outs:
    case Nil{}:
      False{}
    case Con{P.Outlet{x, y, dir}, rest}:
      let_out(B.find(ts, 0n, 4n+x, 4n+y), ts, dir, a) || leaves(rest, ts, a)

def outlets(d: B.Design) -> +List<P.Outlet>:
  match d:
    case B.Design{layout, ins, outs, grid}:
      outs

def enters_at(a: Maybe<&2, Stop>, +d: B.Design, +item: M.Item) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{a}:
      enters(L.inlets(d), places(d), item, a)

def leaves_at(a: Maybe<&2, Stop>, +d: B.Design) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{a}:
      leaves(outlets(d), places(d), a)

def span_at(t: Maybe<&2, B.Tile>) -> Bool:
  match t:
    case None{}:
      False{}
    case Some{t}:
      is_span(B.block_of(t))

# The block is the print's own, or a bridge or phase conveyor outside, that stands two tiles from
# an inlet and feeds it. A print's own bridge can link to such a one; no other outside block is
# ever on a list.
def stays(xs: +List<Stop>, +ts: +List<B.Tile>, +n: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Stop{+i, d, m}, rest}:
      (Nat.is_lt(i, n) || span_at(List.get(&2, B.Tile, ts, i))) && stays(rest, ts, n)

def is_first(a: Maybe<&2, Stop>, +i: Nat) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{a}:
      same_stop(a, Stop{i, Game.East{}, 0n})

# xs leads the item from an inlet to block i. Read backwards: block i first, the inlet last.
def brought(+d: B.Design, +item: M.Item, +i: Nat, +xs: +List<Stop>) -> Bool:
  (is_first(first(xs), i) && enters_at(last(xs), d, item)) && (route(xs, False{}, places(d), item) && stays(xs, places(d), own(d)))

# xs leads silicon from block i to an outlet: block i first, the outlet last.
def carried(+d: B.Design, +i: Nat, +xs: +List<Stop>) -> Bool:
  (is_first(first(xs), i) && leaves_at(last(xs), d)) && (route(xs, True{}, places(d), M.Silicon{}) && stays(xs, places(d), own(d)))

# Block i has all three lists.
def Chained(+d: B.Design, +i: Nat) -> Type:
  (&xs:+List<Stop> -> M.Yes(brought(d, M.Coal{}, i, xs))) & ((&xs:+List<Stop> -> M.Yes(brought(d, M.Sand{}, i, xs))) &
    (&xs:+List<Stop> -> M.Yes(carried(d, i, xs))))

# ---- Searching ----
# A trail is a list whose head is the stop that was found and whose last is a start; each stop
# comes `along` from the one after it. Trails of coal and sand start where a feed enters and
# read backwards; trails of silicon to an outlet start at the outside's sinks and read forwards.

type Trail is Data:
  Trail{head: Stop, tail: +List<Stop>}

def head_is(t: Trail, b: Stop) -> Bool:
  match t:
    case Trail{h, r}:
      same_stop(h, b)

def has(ts: +List<Trail>, +b: Stop) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      head_is(t, b) || has(r, b)

def hit_if(yes: Bool, t: Trail, rest: @u:Unit -> Maybe<&2, Trail>) -> Maybe<&2, Trail>:
  match yes:
    case True{}:
      Some{t}
    case False{}:
      rest(Unit{})

# The first of the trails that the stop b can be put on.
def hit(fs: +List<Trail>, +b: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Maybe<&2, Trail>:
  match fs:
    case Nil{}:
      None{}
    case Con{Trail{+h, +r}, more}:
      hit_if(along(on, ts, item, b, h), Trail{b, h <> r}, u => hit(more, b, on, ts, item))

type Sieve is Data:
  Sieve{new: +List<Trail>, rest: +List<Stop>}

def sort_in(t: Maybe<&2, Trail>, b: Stop, s: Sieve) -> Sieve:
  match t s:
    case None{} Sieve{new, rest}:
      Sieve{new, b <> rest}
    case Some{t} Sieve{new, rest}:
      Sieve{t <> new, rest}

# Which of the stops not yet found are one step from the front.
def sieve(bs: +List<Stop>, +front: +List<Trail>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Sieve:
  match bs:
    case Nil{}:
      Sieve{Nil{}, Nil{}}
    case Con{+b, more}:
      sort_in(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item))

def grow(fuel: Nat, s: Sieve, +found: +List<Trail>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> +List<Trail>:
  match fuel s:
    case 0n Sieve{new, rest}:
      found
    case 1n+p Sieve{+new, +rest}:
      grow(p, sieve(rest, new, on, ts, item), List.append(&2, Trail, new, found), on, ts, item)

# Every stop an item can make.
def four_stops(+k: Nat, +n: Nat, rest: +List<Stop>) -> +List<Stop>:
  Stop{k, Game.East{}, n} <> (Stop{k, Game.North{}, n} <> (Stop{k, Game.West{}, n} <> (Stop{k, Game.South{}, n} <> rest)))

def stops_of(b: B.Block, +k: Nat, rest: +List<Stop>) -> +List<Stop>:
  match b:
    case B.Sorter{}:
      four_stops(k, 1n, four_stops(k, 2n, rest))
    case B.Inverted{}:
      four_stops(k, 1n, four_stops(k, 2n, rest))
    case B.Overflow{}:
      four_stops(k, 1n, four_stops(k, 2n, rest))
    case B.Underflow{}:
      four_stops(k, 1n, four_stops(k, 2n, rest))
    case B.Junction{}:
      four_stops(k, 0n, rest)
    case o:
      Stop{k, Game.East{}, 0n} <> rest

def stops(ts: +List<B.Tile>, +k: Nat) -> +List<Stop>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      stops_of(B.block_of(t), k, stops(r, 1n+k))

# Where a feed for the item enters.
def fed_stop(t: Maybe<&2, B.Tile>, k: Nat, dir: Game.Rot, b: Stop) -> Bool:
  match t:
    case None{}:
      False{}
    case Some{t}:
      same_stop(arrive(B.block_of(t), k, dir, 0n), b)

def fed_here(entry: Maybe<&2, Nat>, +ts: +List<B.Tile>, dir: Game.Rot, b: Stop) -> Bool:
  match entry:
    case None{}:
      False{}
    case Some{+k}:
      fed_stop(List.get(&2, B.Tile, ts, k), k, dir, b)

def fed_at(fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +b: Stop) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{B.Feed{entry, dir, back, i, rate}, rest}:
      (M.same_item(i, item) && fed_here(entry, ts, dir, b)) || fed_at(rest, ts, item, b)

def is_void(b: B.Block) -> Bool:
  match b:
    case B.Void{}:
      True{}
    case o:
      False{}

def void_at(t: Maybe<&2, B.Tile>) -> Bool:
  match t:
    case None{}:
      False{}
    case Some{t}:
      is_void(B.block_of(t))

# Where the search starts: feeds of the item, or the sinks outside.
def start(on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +b: Stop) -> Bool:
  match on:
    case True{}:
      void_at(List.get(&2, B.Tile, ts, at_of(b)))
    case False{}:
      fed_at(fs, ts, item, b)

def begin_if(yes: Bool, +b: Stop) -> Maybe<&2, Trail>:
  match yes:
    case True{}:
      Some{Trail{b, Nil{}}}
    case False{}:
      None{}

def begin(bs: +List<Stop>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> Sieve:
  match bs:
    case Nil{}:
      Sieve{Nil{}, Nil{}}
    case Con{+b, more}:
      sort_in(begin_if(start(on, fs, ts, item, b), b), b, begin(more, on, fs, ts, item))

# All trails.
def reach(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> +List<Trail>:
  +bs = stops(ts, 0n)
  grow(1n+List.length(&2, Stop, bs), begin(bs, on, fs, ts, item), Nil{}, on, ts, item)

# ---- The lists of a block ----

def pick(yes: Bool, xs: +List<Stop>, rest: @u:Unit -> +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      xs
    case False{}:
      rest(Unit{})

def trail_to(fs: +List<Trail>, +b: Stop) -> +List<Stop>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{Trail{+h, +r}, more}:
      pick(same_stop(h, b), h <> r, u => trail_to(more, b))

def keep(yes: Bool, a: Stop, rest: +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      a <> rest
    case False{}:
      Nil{}

# Where a list ends: the item enters the print there, or silicon leaves it.
def end_at(on: Bool, +d: B.Design, +item: M.Item, +a: Stop) -> Bool:
  match on:
    case True{}:
      leaves(outlets(d), places(d), a)
    case False{}:
      enters(L.inlets(d), places(d), item, a)

def cut_if(ends: Bool, a: Stop, rest: +List<Stop>) -> +List<Stop>:
  match ends:
    case True{}:
      a <> Nil{}
    case False{}:
      a <> rest

# A trail up to the first stop that can be its end.
def cut(xs: +List<Stop>, +on: Bool, +d: B.Design, +item: M.Item) -> +List<Stop>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+a, rest}:
      cut_if(end_at(on, d, item, a), a, cut(rest, on, d, item))

def body(k: Nat) -> Stop:
  Stop{k, Game.East{}, 0n}

def match_feeds(s: B.Site) -> +List<B.Feed>:
  match s:
    case B.Site{ps, fs, nodes, own}:
      fs

def feeds(d: B.Design) -> +List<B.Feed>:
  match_feeds(B.site(d))

def coal_list(+d: B.Design, +i: Nat) -> +List<Stop>:
  cut(trail_to(reach(False{}, feeds(d), places(d), M.Coal{}), body(i)), False{}, d, M.Coal{})

def sand_list(+d: B.Design, +i: Nat) -> +List<Stop>:
  cut(trail_to(reach(False{}, feeds(d), places(d), M.Sand{}), body(i)), False{}, d, M.Sand{})

def way_out(+d: B.Design, +i: Nat) -> +List<Stop>:
  cut(trail_to(reach(True{}, Nil{}, places(d), M.Silicon{}), body(i)), True{}, d, M.Silicon{})

# ---- Makers ----

def parts(d: B.Design) -> +List<B.Part>:
  H.parts_of(B.compile(B.job(d)))

def lit(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Oven{powered, gain, full, near}}:
      powered
    case o:
      False{}

# Block i is a smelter with power, and coal, sand and a way out are found for it.
def maker(+d: B.Design, +i: Nat) -> Bool:
  lit(List.get(&2, B.Part, parts(d), i)) && (has(reach(False{}, feeds(d), places(d), M.Coal{}), body(i)) &&
    (has(reach(False{}, feeds(d), places(d), M.Sand{}), body(i)) && has(reach(True{}, Nil{}, places(d), M.Silicon{}), body(i))))

def count(+d: B.Design, n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++i:
      Nat.add(M.ones(maker(d, i)), count(d, i))

def makers(+d: B.Design) -> Nat:
  count(d, own(d))

# ---- The statement ----

# A design that works has enough makers for the request, and every maker has its three lists.
# With something wanted there is at least one.
def Chains(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))) & (@i:Nat -> M.Yes(maker(d, i)) -> Chained(d, i))

# What this file is to prove.
def Goal() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> L.works(q, d, n) -> Chains(q, d, n)
