import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as Cycle
import ./Final.bend as Final
import ./Yield.bend as Yield
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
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
          True{}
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

# The block that a 1x1 block faces.
def ahead_of(+ts: +List<B.Tile>, +t: B.Tile) -> Maybe<&2, Nat>:
  B.pick4(B.four(B.near(ts, 0n, t)), B.rot_of(t))

# Some plastanium conveyor faces block k.
def pushed(qs: +List<B.Tile>, +ts: +List<B.Tile>, +k: Nat) -> Bool:
  match qs:
    case Nil{}:
      False{}
    case Con{+q, rest}:
      (B.stack_block(B.block_of(q)) && B.is_place(ahead_of(ts, q), k)) || pushed(rest, ts, k)

# Block k, of kind b, can carry the item. An unloader carries the item it is set to, or any if it
# is set to none. A plastanium conveyor has to face one, or be faced by one.
def can(b: B.Block, +t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +item: M.Item) -> Bool:
  match b:
    case B.Unloader{}:
      H.lets(B.set_of(t), item) || pushed(ts, ts, k)
    case B.Plastanium{}:
      B.is_tray(ts, ahead_of(ts, t)) || pushed(ts, ts, k)
    case o:
      True{}

def can_at(t: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +k: Nat, +item: M.Item) -> Bool:
  match t:
    case None{}:
      False{}
    case Some{+t}:
      can(B.block_of(t), t, ts, k, item)

def at_of(a: Stop) -> Nat:
  match a:
    case Stop{i, d, n}:
      i

def carries(+ts: +List<B.Tile>, +item: M.Item, +a: Stop) -> Bool:
  can_at(List.get(&2, B.Tile, ts, at_of(a)), ts, at_of(a), item)

# At most two sorters and gates in a row.
def shallow(a: Stop) -> Bool:
  match a:
    case Stop{i, d, n}:
      Nat.is_le(n, 2n)

# Through the side `side` of p, which q touches.
def by_side(side: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, a: Stop, +j: Nat, +b: Stop) -> Bool:
  match side:
    case None{}:
      False{}
    case Some{+out}:
      match a:
        case Stop{+i, +in, +n}:
          (same_stop(arrive(B.block_of(q), j, out, n), b) && shallow(b)) &&
            ((gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) ||
              draws(B.block_of(p), q, item))

def by_link(way: Maybe<&2, B.Way>, b: Stop) -> Bool:
  match way:
    case None{}:
      False{}
    case Some{B.Way{k, d}}:
      same_stop(Stop{k, Game.East{}, 0n}, b)

# A plastanium conveyor hands its whole stack to the block it faces.
def by_stack(+p: B.Tile, +ts: +List<B.Tile>, +j: Nat, b: Stop) -> Bool:
  (B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), j)) && same_stop(Stop{j, Game.East{}, 0n}, b)

def hop(p: Maybe<&2, B.Tile>, q: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +j: Nat, +b: Stop) -> Bool:
  match p q:
    case Some{+p} Some{+q}:
      by_side(B.touching(p, q), p, q, ts, item, a, j, b) || (by_link(B.link_way(ts, p), b) || by_stack(p, ts, j, b))
    case _ _:
      False{}

# One step: the item goes from a to b, a block that touches a, or the end of a's link, and both
# can carry it.
def step(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop) -> Bool:
  (carries(ts, item, a) && carries(ts, item, b)) &&
    hop(List.get(&2, B.Tile, ts, at_of(a)), List.get(&2, B.Tile, ts, at_of(b)), ts, item, a, at_of(b), b)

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

def makers(d: B.Design) -> Nat:
  +e = d
  count(e, own(e))

# ---- The statement ----

# A design that works has enough makers for the request, and every maker has its three lists.
# With something wanted there is at least one.
def Chains(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))) & (@i:Nat -> M.Yes(maker(d, i)) -> Chained(d, i))

# ---- The search finds only trails, and misses none ----

def or_do(a: Bool, -b: Bool, -Z: Type, h: M.Yes(a || b), f: M.Yes(a) -> Z, g: M.Yes(b) -> Z) -> Z:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(h)

def or_l(a: Bool, -b: Bool, h: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(h))

def or_r(a: Bool, -b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def not_both(-b: Bool, x: M.Yes(b), y: M.Yes(Bool.not(b))) -> Empty:
  M.clash((%x : M.Yes(Bool.not(_))
    y))

def rot_true(d: Game.Rot, e: Game.Rot, h: M.Yes(P.same_rot(d, e))) -> {d == e : Game.Rot}:
  match d e:
    case Game.East{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(h))

def nat_true(a: Nat, b: Nat, h: M.Yes(Nat.is_eq(a, b))) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, M.clash(h))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, M.clash(h))
    case 1n++p 1n++q:
      Equal.cong(Nat, Nat, n => 1n+n, p, q, nat_true(p, q, h))

def nat_same(a: Nat) -> M.Yes(Nat.is_eq(a, a)):
  match a:
    case 0n:
      {==}
    case 1n+p:
      nat_same(p)

def stop_true(a: Stop, b: Stop, +h: M.Yes(same_stop(a, b))) -> {a == b : Stop}:
  match a b:
    case Stop{+i, +d, +n} Stop{+j, +e, +m}:
      +r = {M.right(Nat.is_eq(i, j), P.same_rot(d, e) && Nat.is_eq(n, m), h) : M.Yes(P.same_rot(d, e) && Nat.is_eq(n, m))}
      %nat_true(i, j, M.left(Nat.is_eq(i, j), P.same_rot(d, e) && Nat.is_eq(n, m), h)) : {Stop{i, d, n} == Stop{_, e, m} : Stop}
      %rot_true(d, e, M.left(P.same_rot(d, e), Nat.is_eq(n, m), r)) : {Stop{i, d, n} == Stop{i, _, m} : Stop}
      %nat_true(n, m, M.right(P.same_rot(d, e), Nat.is_eq(n, m), r)) : {Stop{i, d, n} == Stop{i, d, _} : Stop}
      {==}

def stop_same(a: Stop) -> M.Yes(same_stop(a, a)):
  match a:
    case Stop{+i, +d, +n}:
      M.joined(Nat.is_eq(i, i), P.same_rot(d, d) && Nat.is_eq(n, n), nat_same(i), M.joined(P.same_rot(d, d), Nat.is_eq(n, n), H.same_rot_self(d), nat_same(n)))

def mem(bs: +List<Stop>, +v: Stop) -> Bool:
  match bs:
    case Nil{}:
      False{}
    case Con{b, r}:
      same_stop(b, v) || mem(r, v)

def start_at(a: Maybe<&2, Stop>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{a}:
      start(on, fs, ts, item, a)

# A route, that ends at a start.
def sound(t: Trail, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match t:
    case Trail{+h, +r}:
      route(h <> r, on, ts, item) && start_at(last(h <> r), on, fs, ts, item)

def all_sound(xs: +List<Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{t, r}:
      sound(t, on, fs, ts, item) && all_sound(r, on, fs, ts, item)

def sound_opt(t: Maybe<&2, Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match t:
    case None{}:
      True{}
    case Some{t}:
      sound(t, on, fs, ts, item)

def new_of(s: Sieve) -> +List<Trail>:
  match s:
    case Sieve{new, rest}:
      new

def rest_of(s: Sieve) -> +List<Stop>:
  match s:
    case Sieve{new, rest}:
      rest

def hit_sound(yes: Bool, +b: Stop, +h: Stop, +r: +List<Stop>, more: @u:Unit -> Maybe<&2, Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item,
  +e: {along(on, ts, item, b, h) == yes : Bool}, +s: M.Yes(sound(Trail{h, r}, on, fs, ts, item)), k: M.Yes(sound_opt(more(Unit{}), on, fs, ts, item))) ->
    M.Yes(sound_opt(hit_if(yes, Trail{b, h <> r}, more), on, fs, ts, item)):
  match yes:
    case True{}:
      M.joined(along(on, ts, item, b, h) && route(h <> r, on, ts, item), start_at(last(h <> r), on, fs, ts, item),
        M.joined(along(on, ts, item, b, h), route(h <> r, on, ts, item), e, M.left(route(h <> r, on, ts, item), start_at(last(h <> r), on, fs, ts, item), s)),
        M.right(route(h <> r, on, ts, item), start_at(last(h <> r), on, fs, ts, item), s))
    case False{}:
      k

def hits_sound(front: +List<Trail>, +b: Stop, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +s: M.Yes(all_sound(front, on, fs, ts, item))) ->
    M.Yes(sound_opt(hit(front, b, on, ts, item), on, fs, ts, item)):
  match front:
    case Nil{}:
      {==}
    case Con{Trail{+h, +r}, +more}:
      hit_sound(along(on, ts, item, b, h), b, h, r, u => hit(more, b, on, ts, item), on, fs, ts, item, {==},
        M.left(sound(Trail{h, r}, on, fs, ts, item), all_sound(more, on, fs, ts, item), s),
        hits_sound(more, b, on, fs, ts, item, M.right(sound(Trail{h, r}, on, fs, ts, item), all_sound(more, on, fs, ts, item), s)))

def sort_sound(t: Maybe<&2, Trail>, -b: Stop, s: Sieve, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: M.Yes(sound_opt(t, on, fs, ts, item)),
  +k: M.Yes(all_sound(new_of(s), on, fs, ts, item))) -> M.Yes(all_sound(new_of(sort_in(t, b, s)), on, fs, ts, item)):
  match t s:
    case None{} Sieve{new, rest}:
      k
    case Some{+t} Sieve{+new, rest}:
      M.joined(sound(t, on, fs, ts, item), all_sound(new, on, fs, ts, item), a, k)

def sieve_sound(bs: +List<Stop>, +front: +List<Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +s: M.Yes(all_sound(front, on, fs, ts, item))) ->
    M.Yes(all_sound(new_of(sieve(bs, front, on, ts, item)), on, fs, ts, item)):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      sort_sound(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item), on, fs, ts, item, hits_sound(front, b, on, fs, ts, item, s),
        sieve_sound(more, front, on, fs, ts, item, s))

def begun_sound(yes: Bool, +b: Stop, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +e: {start(on, fs, ts, item, b) == yes : Bool}) ->
    M.Yes(sound_opt(begin_if(yes, b), on, fs, ts, item)):
  match yes:
    case True{}:
      e
    case False{}:
      {==}

def begin_sound(bs: +List<Stop>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(all_sound(new_of(begin(bs, on, fs, ts, item)), on, fs, ts, item)):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      sort_sound(begin_if(start(on, fs, ts, item, b), b), b, begin(more, on, fs, ts, item), on, fs, ts, item, begun_sound(start(on, fs, ts, item, b), b, on, fs, ts, item, {==}),
        begin_sound(more, on, fs, ts, item))

def join_sound(xs: +List<Trail>, +ys: +List<Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: M.Yes(all_sound(xs, on, fs, ts, item)), +b: M.Yes(all_sound(ys, on, fs, ts, item))) ->
    M.Yes(all_sound(List.append(&2, Trail, xs, ys), on, fs, ts, item)):
  match xs:
    case Nil{}:
      b
    case Con{+t, +r}:
      M.joined(sound(t, on, fs, ts, item), all_sound(List.append(&2, Trail, r, ys), on, fs, ts, item), M.left(sound(t, on, fs, ts, item), all_sound(r, on, fs, ts, item), a),
        join_sound(r, ys, on, fs, ts, item, M.right(sound(t, on, fs, ts, item), all_sound(r, on, fs, ts, item), a), b))

def grow_sound(fuel: Nat, s: Sieve, +found: +List<Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: M.Yes(all_sound(new_of(s), on, fs, ts, item)),
  +b: M.Yes(all_sound(found, on, fs, ts, item))) -> M.Yes(all_sound(grow(fuel, s, found, on, ts, item), on, fs, ts, item)):
  match fuel s:
    case 0n Sieve{new, rest}:
      b
    case 1n+p Sieve{+new, +rest}:
      grow_sound(p, sieve(rest, new, on, ts, item), List.append(&2, Trail, new, found), on, fs, ts, item, sieve_sound(rest, new, on, fs, ts, item, a),
        join_sound(new, found, on, fs, ts, item, a, b))

def reach_sound(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(all_sound(reach(on, fs, ts, item), on, fs, ts, item)):
  +bs = stops(ts, 0n)
  grow_sound({1n+List.length(&2, Stop, bs) : Nat}, begin(bs, on, fs, ts, item), Nil{}, on, fs, ts, item, begin_sound(bs, on, fs, ts, item), {==})

# No trail found is one step from v.
def free(xs: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Trail{h, t}, r}:
      Bool.not(along(on, ts, item, v, h)) && free(r, v, on, ts, item)

# For the stop itself: a trail to it was found, or there is none and z holds.
def told(t: Maybe<&2, Trail>, +v: Stop, z: Bool) -> Bool:
  match t:
    case None{}:
      z
    case Some{t}:
      head_is(t, v)

def hit_or(yes: Bool, +b: Stop, +xs: +List<Stop>, more: @u:Unit -> Maybe<&2, Trail>, -z: Bool, k: M.Yes(told(more(Unit{}), b, z))) ->
    M.Yes(told(hit_if(yes, Trail{b, xs}, more), b, Bool.not(yes) && z)):
  match yes:
    case True{}:
      stop_same(b)
    case False{}:
      k

def hits_or(front: +List<Trail>, +b: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(told(hit(front, b, on, ts, item), b, free(front, b, on, ts, item))):
  match front:
    case Nil{}:
      {==}
    case Con{Trail{+h, +r}, +more}:
      hit_or(along(on, ts, item, b, h), b, h <> r, u => hit(more, b, on, ts, item), free(more, b, on, ts, item), hits_or(more, b, on, ts, item))

# v is found, or still waits and z holds.
def due(s: Sieve, +v: Stop, z: Bool) -> Bool:
  match s:
    case Sieve{new, rest}:
      has(new, v) || (mem(rest, v) && z)

def due_more(t: Maybe<&2, Trail>, +b: Stop, s: Sieve, +v: Stop, +z: Bool, +h: M.Yes(due(s, v, z))) -> M.Yes(due(sort_in(t, b, s), v, z)):
  match t s:
    case None{} Sieve{+new, +rest}:
      or_do(has(new, v), mem(rest, v) && z, M.Yes(has(new, v) || ((same_stop(b, v) || mem(rest, v)) && z)), h, x => or_l(has(new, v), (same_stop(b, v) || mem(rest, v)) && z, x),
        +y => or_r(has(new, v), (same_stop(b, v) || mem(rest, v)) && z, M.joined(same_stop(b, v) || mem(rest, v), z, or_r(same_stop(b, v), mem(rest, v), M.left(mem(rest, v), z, y)), M.right(mem(rest, v), z, y))))
    case Some{+t} Sieve{+new, +rest}:
      or_do(has(new, v), mem(rest, v) && z, M.Yes((head_is(t, v) || has(new, v)) || (mem(rest, v) && z)), h,
        x => or_l(head_is(t, v) || has(new, v), mem(rest, v) && z, or_r(head_is(t, v), has(new, v), x)),
        y => or_r(head_is(t, v) || has(new, v), mem(rest, v) && z, y))

def due_here(t: Maybe<&2, Trail>, +v: Stop, s: Sieve, +z: Bool, +h: M.Yes(told(t, v, z))) -> M.Yes(due(sort_in(t, v, s), v, z)):
  match t s:
    case None{} Sieve{+new, +rest}:
      or_r(has(new, v), (same_stop(v, v) || mem(rest, v)) && z, M.joined(same_stop(v, v) || mem(rest, v), z, or_l(same_stop(v, v), mem(rest, v), stop_same(v)), h))
    case Some{+t} Sieve{+new, +rest}:
      or_l(head_is(t, v) || has(new, v), mem(rest, v) && z, or_l(head_is(t, v), has(new, v), h))

def sieve_due(bs: +List<Stop>, +front: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +m: M.Yes(mem(bs, v))) ->
    M.Yes(due(sieve(bs, front, on, ts, item), v, free(front, v, on, ts, item))):
  match bs:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(m))
    case Con{+b, +more}:
      +z = free(front, v, on, ts, item)
      or_do(same_stop(b, v), mem(more, v), M.Yes(due(sort_in(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item)), v, z)), m,
        x => (%Equal.sym(Stop, b, v, stop_true(b, v, x)) : M.Yes(due(sort_in(hit(front, _, on, ts, item), _, sieve(more, front, on, ts, item)), v, z))
          due_here(hit(front, v, on, ts, item), v, sieve(more, front, on, ts, item), z, hits_or(front, v, on, ts, item))),
        y => due_more(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item), v, z, sieve_due(more, front, v, on, ts, item, y)))

def or_assoc(a: Bool, +b: Bool, -c: Bool, -z: Bool, h: M.Yes((a || b) || c), k: M.Yes(b || c) -> M.Yes(z)) -> M.Yes(a || z):
  match a:
    case True{}:
      {==}
    case False{}:
      k(h)

def has_join(xs: +List<Trail>, +ys: +List<Trail>, +v: Stop, h: M.Yes(has(xs, v) || has(ys, v))) -> M.Yes(has(List.append(&2, Trail, xs, ys), v)):
  match xs:
    case Nil{}:
      h
    case Con{+t, +r}:
      or_assoc(head_is(t, v), has(r, v), has(ys, v), has(List.append(&2, Trail, r, ys), v), h, k => has_join(r, ys, v, k))

def free_join(xs: +List<Trail>, +ys: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +a: M.Yes(free(xs, v, on, ts, item)), +b: M.Yes(free(ys, v, on, ts, item))) ->
    M.Yes(free(List.append(&2, Trail, xs, ys), v, on, ts, item)):
  match xs:
    case Nil{}:
      b
    case Con{Trail{+h, +t}, +r}:
      M.joined(Bool.not(along(on, ts, item, v, h)), free(List.append(&2, Trail, r, ys), v, on, ts, item), M.left(Bool.not(along(on, ts, item, v, h)), free(r, v, on, ts, item), a),
        free_join(r, ys, v, on, ts, item, M.right(Bool.not(along(on, ts, item, v, h)), free(r, v, on, ts, item), a), b))

# ---- The search ends in time ----

def none_new(new: +List<Trail>) -> Bool:
  match new:
    case Nil{}:
      True{}
    case Con{t, r}:
      False{}

def slen(bs: +List<Stop>) -> Nat:
  List.length(&2, Stop, bs)

# Nothing new, or enough fuel for all that waits.
def fuelled(s: Sieve, fuel: Nat) -> Bool:
  match s:
    case Sieve{new, rest}:
      none_new(new) || Nat.is_le(1n+slen(rest), fuel)

# Nothing new and all wait, or fewer than n wait.
def fewer(s: Sieve, +n: Nat) -> Bool:
  match s:
    case Sieve{+new, +rest}:
      Nat.is_le(slen(rest), n) && (none_new(new) || Nat.is_le(1n+slen(rest), n))

def fewer_more(t: Maybe<&2, Trail>, -b: Stop, s: Sieve, +n: Nat, +h: M.Yes(fewer(s, n))) -> M.Yes(fewer(sort_in(t, b, s), 1n+n)):
  match t s:
    case None{} Sieve{+new, +rest}:
      h
    case Some{+t} Sieve{+new, +rest}:
      +l = {M.left(Nat.is_le(slen(rest), n), none_new(new) || Nat.is_le(1n+slen(rest), n), h) : M.Yes(Nat.is_le(slen(rest), n))}
      M.joined(Nat.is_le(slen(rest), 1n+n), Nat.is_le(slen(rest), n), A.le_trans(slen(rest), n, 1n+n, l, A.le_succ(n)), l)

def sieve_fewer(bs: +List<Stop>, +front: +List<Trail>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(fewer(sieve(bs, front, on, ts, item), slen(bs))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      fewer_more(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item), slen(more), sieve_fewer(more, front, on, ts, item))

def begin_fewer(bs: +List<Stop>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(fewer(begin(bs, on, fs, ts, item), slen(bs))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      fewer_more(begin_if(start(on, fs, ts, item, b), b), b, begin(more, on, fs, ts, item), slen(more), begin_fewer(more, on, fs, ts, item))

def fewer_fuel(s: Sieve, +n: Nat, +p: Nat, +h: M.Yes(fewer(s, n)), +le: M.Yes(Nat.is_le(n, p))) -> M.Yes(fuelled(s, p)):
  match s:
    case Sieve{+new, +rest}:
      or_do(none_new(new), Nat.is_le(1n+slen(rest), n), M.Yes(none_new(new) || Nat.is_le(1n+slen(rest), p)), M.right(Nat.is_le(slen(rest), n), none_new(new) || Nat.is_le(1n+slen(rest), n), h),
        x => or_l(none_new(new), Nat.is_le(1n+slen(rest), p), x), y => or_r(none_new(new), Nat.is_le(1n+slen(rest), p), A.le_trans(1n+slen(rest), n, p, y, le)))

def sieve_none(bs: +List<Stop>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> {sieve(bs, Nil{}, on, ts, item) == Sieve{Nil{}, bs} : Sieve}:
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      Equal.cong(Sieve, Sieve, s => sort_in(None{}, b, s), sieve(more, Nil{}, on, ts, item), Sieve{Nil{}, more}, sieve_none(more, on, ts, item))

def next_fuel(new: +List<Trail>, +rest: +List<Stop>, +p: Nat, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(fuelled(Sieve{new, rest}, 1n+p))) ->
    M.Yes(fuelled(sieve(rest, new, on, ts, item), p)):
  match new:
    case Nil{}:
      %Equal.sym(Sieve, sieve(rest, Nil{}, on, ts, item), Sieve{Nil{}, rest}, sieve_none(rest, on, ts, item)) : M.Yes(fuelled(_, p))
      {==}
    case Con{+t, +r}:
      fewer_fuel(sieve(rest, Con{t, r}, on, ts, item), slen(rest), p, sieve_fewer(rest, Con{t, r}, on, ts, item), h)

# ---- What the search leaves out ----

# v is new, or found, or waits with none of the found one step from it.
def told_of(s: Sieve, +found: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match s:
    case Sieve{new, rest}:
      (has(new, v) || has(found, v)) || (mem(rest, v) && free(found, v, on, ts, item))

def found_due(s: Sieve, +found: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(due(s, v, free(found, v, on, ts, item)))) -> M.Yes(told_of(s, found, v, on, ts, item)):
  match s:
    case Sieve{+new, +rest}:
      +w = mem(rest, v) && free(found, v, on, ts, item)
      or_do(has(new, v), w, M.Yes((has(new, v) || has(found, v)) || w), h, x => or_l(has(new, v) || has(found, v), w, or_l(has(new, v), has(found, v), x)),
        y => or_r(has(new, v) || has(found, v), w, y))

def found_old(s: Sieve, +found: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(has(found, v))) -> M.Yes(told_of(s, found, v, on, ts, item)):
  match s:
    case Sieve{+new, +rest}:
      or_l(has(new, v) || has(found, v), mem(rest, v) && free(found, v, on, ts, item), or_r(has(new, v), has(found, v), h))

def due_z(s: Sieve, +v: Stop, +z: Bool, +y: Bool, +h: M.Yes(due(s, v, z)), +k: M.Yes(H.imp(z, y))) -> M.Yes(due(s, v, y)):
  match s:
    case Sieve{+new, +rest}:
      or_do(has(new, v), mem(rest, v) && z, M.Yes(has(new, v) || (mem(rest, v) && y)), h, x => or_l(has(new, v), mem(rest, v) && y, x),
        +w => or_r(has(new, v), mem(rest, v) && y, M.joined(mem(rest, v), y, M.left(mem(rest, v), z, w), H.imp_get(z, y, k, M.right(mem(rest, v), z, w)))))

def next_told(+new: +List<Trail>, +rest: +List<Stop>, +found: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(told_of(Sieve{new, rest}, found, v, on, ts, item))) ->
    M.Yes(told_of(sieve(rest, new, on, ts, item), List.append(&2, Trail, new, found), v, on, ts, item)):
  +all = List.append(&2, Trail, new, found)
  +s = sieve(rest, new, on, ts, item)
  or_do(has(new, v) || has(found, v), mem(rest, v) && free(found, v, on, ts, item), M.Yes(told_of(s, all, v, on, ts, item)), h,
    x => found_old(s, all, v, on, ts, item, has_join(new, found, v, x)),
    +y => found_due(s, all, v, on, ts, item, due_z(s, v, free(new, v, on, ts, item), free(all, v, on, ts, item), sieve_due(rest, new, v, on, ts, item, M.left(mem(rest, v), free(found, v, on, ts, item), y)),
      H.imp_fn(free(new, v, on, ts, item), free(all, v, on, ts, item), f => free_join(new, found, v, on, ts, item, f, M.right(mem(rest, v), free(found, v, on, ts, item), y))))))

def last_told(new: +List<Trail>, +rest: +List<Stop>, +found: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +f: M.Yes(fuelled(Sieve{new, rest}, 0n)),
  +h: M.Yes(told_of(Sieve{new, rest}, found, v, on, ts, item))) -> M.Yes(has(found, v) || free(found, v, on, ts, item)):
  match new:
    case Nil{}:
      or_do(has(found, v), mem(rest, v) && free(found, v, on, ts, item), M.Yes(has(found, v) || free(found, v, on, ts, item)), h, x => or_l(has(found, v), free(found, v, on, ts, item), x),
        y => or_r(has(found, v), free(found, v, on, ts, item), M.right(mem(rest, v), free(found, v, on, ts, item), y)))
    case Con{t, r}:
      Empty.absurd(M.Yes(has(found, v) || free(found, v, on, ts, item)), M.clash(f))

def grow_told(fuel: Nat, s: Sieve, +found: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +f: M.Yes(fuelled(s, fuel)), +h: M.Yes(told_of(s, found, v, on, ts, item))) ->
    M.Yes(has(grow(fuel, s, found, on, ts, item), v) || free(grow(fuel, s, found, on, ts, item), v, on, ts, item)):
  match fuel s:
    case 0n Sieve{+new, +rest}:
      last_told(new, rest, found, v, on, ts, item, f, h)
    case 1n++p Sieve{+new, +rest}:
      grow_told(p, sieve(rest, new, on, ts, item), List.append(&2, Trail, new, found), v, on, ts, item, next_fuel(new, rest, p, on, ts, item, f), next_told(new, rest, found, v, on, ts, item, h))

def last_kept(new: +List<Trail>, +rest: +List<Stop>, +found: +List<Trail>, +v: Stop, +f: M.Yes(fuelled(Sieve{new, rest}, 0n)), +h: M.Yes(has(new, v) || has(found, v))) -> M.Yes(has(found, v)):
  match new:
    case Nil{}:
      h
    case Con{t, r}:
      Empty.absurd(M.Yes(has(found, v)), M.clash(f))

# What was found stays found.
def grow_keeps(fuel: Nat, s: Sieve, +found: +List<Trail>, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +f: M.Yes(fuelled(s, fuel)), +h: M.Yes(has(new_of(s), v) || has(found, v))) ->
    M.Yes(has(grow(fuel, s, found, on, ts, item), v)):
  match fuel s:
    case 0n Sieve{+new, +rest}:
      last_kept(new, rest, found, v, f, h)
    case 1n++p Sieve{+new, +rest}:
      +all = List.append(&2, Trail, new, found)
      grow_keeps(p, sieve(rest, new, on, ts, item), all, v, on, ts, item, next_fuel(new, rest, p, on, ts, item, f), or_r(has(new_of(sieve(rest, new, on, ts, item)), v), has(all, v), has_join(new, found, v, h)))

def begun_told(yes: Bool, +b: Stop) -> M.Yes(told(begin_if(yes, b), b, Bool.not(yes))):
  match yes:
    case True{}:
      stop_same(b)
    case False{}:
      {==}

def begin_due(bs: +List<Stop>, +v: Stop, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +m: M.Yes(mem(bs, v))) ->
    M.Yes(due(begin(bs, on, fs, ts, item), v, Bool.not(start(on, fs, ts, item, v)))):
  match bs:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(m))
    case Con{+b, +more}:
      +z = Bool.not(start(on, fs, ts, item, v))
      or_do(same_stop(b, v), mem(more, v), M.Yes(due(sort_in(begin_if(start(on, fs, ts, item, b), b), b, begin(more, on, fs, ts, item)), v, z)), m,
        x => (%Equal.sym(Stop, b, v, stop_true(b, v, x)) : M.Yes(due(sort_in(begin_if(start(on, fs, ts, item, _), _), _, begin(more, on, fs, ts, item)), v, z))
          due_here(begin_if(start(on, fs, ts, item, v), v), v, begin(more, on, fs, ts, item), z, begun_told(start(on, fs, ts, item, v), v))),
        y => due_more(begin_if(start(on, fs, ts, item, b), b), b, begin(more, on, fs, ts, item), v, z, begin_due(more, v, on, fs, ts, item, y)))

def begin_fuel(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(fuelled(begin(stops(ts, 0n), on, fs, ts, item), 1n+slen(stops(ts, 0n)))):
  +bs = stops(ts, 0n)
  fewer_fuel(begin(bs, on, fs, ts, item), slen(bs), {1n+slen(bs) : Nat}, begin_fewer(bs, on, fs, ts, item), A.le_succ(slen(bs)))

def reach_told(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +v: Stop, +m: M.Yes(mem(stops(ts, 0n), v))) ->
    M.Yes(has(reach(on, fs, ts, item), v) || free(reach(on, fs, ts, item), v, on, ts, item)):
  +bs = stops(ts, 0n)
  +s = begin(bs, on, fs, ts, item)
  grow_told({1n+slen(bs) : Nat}, s, Nil{}, v, on, ts, item, begin_fuel(on, fs, ts, item),
    found_due(s, Nil{}, v, on, ts, item, due_z(s, v, Bool.not(start(on, fs, ts, item, v)), True{}, begin_due(bs, v, on, fs, ts, item, m), H.imp_mk(Bool.not(start(on, fs, ts, item, v)), True{}, {==}))))

def due_new(s: Sieve, +v: Stop, +a: Bool, +h: M.Yes(due(s, v, Bool.not(a))), +k: M.Yes(a)) -> M.Yes(has(new_of(s), v) || False{}):
  match s:
    case Sieve{+new, +rest}:
      or_do(has(new, v), mem(rest, v) && Bool.not(a), M.Yes(has(new, v) || False{}), h, x => or_l(has(new, v), False{}, x),
        y => Empty.absurd(M.Yes(has(new, v) || False{}), not_both(a, k, M.right(mem(rest, v), Bool.not(a), y))))

# Every start is found.
def reach_start(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +v: Stop, +m: M.Yes(mem(stops(ts, 0n), v)), +h: M.Yes(start(on, fs, ts, item, v))) -> M.Yes(has(reach(on, fs, ts, item), v)):
  +bs = stops(ts, 0n)
  +s = begin(bs, on, fs, ts, item)
  grow_keeps({1n+slen(bs) : Nat}, s, Nil{}, v, on, ts, item, begin_fuel(on, fs, ts, item), due_new(s, v, start(on, fs, ts, item, v), begin_due(bs, v, on, fs, ts, item, m), h))

def free_no(xs: +List<Trail>, +a: Stop, +v: Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(has(xs, a)), +e: M.Yes(along(on, ts, item, v, a)), +f: M.Yes(free(xs, v, on, ts, item))) -> Empty:
  match xs:
    case Nil{}:
      M.clash(h)
    case Con{Trail{+b, +t}, +r}:
      or_do(same_stop(b, a), has(r, a), Empty, h,
        x => not_both(along(on, ts, item, v, a), e, (%stop_true(b, a, x) : M.Yes(Bool.not(along(on, ts, item, v, _)))
          M.left(Bool.not(along(on, ts, item, v, b)), free(r, v, on, ts, item), f))),
        y => free_no(r, a, v, on, ts, item, y, e, M.right(Bool.not(along(on, ts, item, v, b)), free(r, v, on, ts, item), f)))

# What is one step from a found stop is found.
def reach_closed(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +v: Stop, +m: M.Yes(mem(stops(ts, 0n), v)), +h: M.Yes(has(reach(on, fs, ts, item), a)),
  +e: M.Yes(along(on, ts, item, v, a))) -> M.Yes(has(reach(on, fs, ts, item), v)):
  +r = reach(on, fs, ts, item)
  or_do(has(r, v), free(r, v, on, ts, item), M.Yes(has(r, v)), reach_told(on, fs, ts, item, v, m), x => x, f => Empty.absurd(M.Yes(has(r, v)), free_no(r, a, v, on, ts, item, h, e, f)))

# ---- The marks of the reached stops ----

# The item may stand at s; c: its worth where it comes from (only silicon that can still leave
# is worth anything).
def came(+ts: +List<B.Tile>, +fs: +List<B.Feed>, item: M.Item, +s: Stop, +c: Nat) -> Bool:
  match item:
    case M.Coal{}:
      has(reach(False{}, fs, ts, M.Coal{}), s)
    case M.Sand{}:
      has(reach(False{}, fs, ts, M.Sand{}), s)
    case M.Silicon{}:
      H.imp(has(reach(True{}, Nil{}, ts, M.Silicon{}), s), Nat.is_le(1n, c))

def okay(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +item: M.Item, +s: Stop, +c: Nat) -> Bool:
  carries(ts, item, s) && came(ts, fs, item, s, c)

def kinds(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: Stop) -> H.Kinds:
  H.Kinds{carries(ts, M.Coal{}, s) && has(reach(False{}, fs, ts, M.Coal{}), s), carries(ts, M.Sand{}, s) && has(reach(False{}, fs, ts, M.Sand{}), s),
    carries(ts, M.Silicon{}, s), Bool.not(has(reach(True{}, Nil{}, ts, M.Silicon{}), s))}

def same_all(+k: H.Kinds) -> H.Mark:
  H.Mark{k, k, k, k}

# For blocks that hold nothing.
def any_mark() -> H.Mark:
  same_all(H.Kinds{True{}, True{}, True{}, True{}})

def mark_of(b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat) -> H.Mark:
  match b:
    case B.Junction{}:
      H.Mark{kinds(ts, fs, Stop{k, Game.East{}, 0n}), kinds(ts, fs, Stop{k, Game.North{}, 0n}), kinds(ts, fs, Stop{k, Game.West{}, 0n}), kinds(ts, fs, Stop{k, Game.South{}, 0n})}
    case B.Sorter{}:
      any_mark()
    case B.Inverted{}:
      any_mark()
    case B.Overflow{}:
      any_mark()
    case B.Underflow{}:
      any_mark()
    case B.Node{}:
      any_mark()
    case B.Driver{}:
      any_mark()
    case o:
      same_all(kinds(ts, fs, body(k)))

def marks_from(qs: +List<B.Tile>, +k: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>) -> +List<H.Mark>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      mark_of(B.block_of(t), ts, fs, k) <> marks_from(r, 1n+k, ts, fs)

def marks(+ts: +List<B.Tile>, +fs: +List<B.Feed>) -> +List<H.Mark>:
  marks_from(ts, 0n, ts, fs)

# ---- Block k of the site and its part ----

def some_tile(m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      True{}

def some_part(m: Maybe<&2, B.Part>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      True{}

def no_some(-t: B.Tile, e: {None{} == Some{t} : Maybe<&2, B.Tile>}) -> Empty:
  M.clash((%e : {some_tile(None{}) == some_tile(_) : Bool}
    {==}))

def no_part(-p: B.Part, e: {None{} == Some{p} : Maybe<&2, B.Part>}) -> Empty:
  M.clash((%e : {some_part(None{}) == some_part(_) : Bool}
    {==}))

def mark_some(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat) -> Maybe<&2, H.Mark>:
  match m:
    case None{}:
      None{}
    case Some{t}:
      Some{mark_of(B.block_of(t), ts, fs, k)}

def near_some(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>) -> +List<B.Way>:
  match m:
    case None{}:
      Nil{}
    case Some{t}:
      B.near(ts, 0n, t)

def stacked_some(m: Maybe<&2, B.Part>, b: Bool, d: B.Dock, f: Maybe<&2, Nat>, ws: +List<B.Way>) -> Maybe<&2, B.Part>:
  match m:
    case None{}:
      None{}
    case Some{p}:
      Some{B.stacked(b, p, d, f, ws)}

def tile_same(t: B.Tile, -ts: +List<B.Tile>, -p: B.Part, -d: B.Dock, -ws: +List<B.Way>) ->
    {Some{B.stacked(B.tray_tile(Some{t}), p, d, B.pick4(B.four(ws), B.rot_get(Some{t})), ws)} == Some{B.stacked(B.stack_block(B.block_of(t)), p, d, B.pick4(B.four(ws), B.rot_of(t)), ws)} : Maybe<&2, B.Part>}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def At(-ts: +List<B.Tile>, -k: Nat, -t: B.Tile) -> Data:
  {List.get(&2, B.Tile, ts, k) == Some{t} : Maybe<&2, B.Tile>}

def mark_get(qs: +List<B.Tile>, i: Nat, +k: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +t: B.Tile, +e: At(qs, i, t)) ->
    {List.get(&2, H.Mark, marks_from(qs, k, ts, fs), i) == Some{mark_of(B.block_of(t), ts, fs, Nat.add(i, k))} : Maybe<&2, H.Mark>}:
  match qs i:
    case Nil{} 0n:
      Empty.absurd({List.get(&2, H.Mark, Nil{}, 0n) == Some{mark_of(B.block_of(t), ts, fs, k)} : Maybe<&2, H.Mark>}, no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd({List.get(&2, H.Mark, Nil{}, 1n+j) == Some{mark_of(B.block_of(t), ts, fs, 1n+Nat.add(j, k))} : Maybe<&2, H.Mark>}, no_some(t, e))
    case Con{+q, r} 0n:
      Equal.cong(Maybe<&2, B.Tile>, Maybe<&2, H.Mark>, m => mark_some(m, ts, fs, k), Some{q}, Some{t}, e)
    case Con{q, +r} 1n++j:
      %A.add_succ(j, k) : {List.get(&2, H.Mark, marks_from(r, 1n+k, ts, fs), j) == Some{mark_of(B.block_of(t), ts, fs, _)} : Maybe<&2, H.Mark>}
      mark_get(r, j, {1n+k : Nat}, ts, fs, t, e)

def mark_here(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, +t: B.Tile, +e: At(ts, k, t)) -> {List.get(&2, H.Mark, marks(ts, fs), k) == Some{mark_of(B.block_of(t), ts, fs, k)} : Maybe<&2, H.Mark>}:
  %A.add_zero(k) : {List.get(&2, H.Mark, marks_from(ts, 0n, ts, fs), k) == Some{mark_of(B.block_of(t), ts, fs, _)} : Maybe<&2, H.Mark>}
  mark_get(ts, k, 0n, ts, fs, t, e)

# The part of block k, a tile t, before plastanium conveyors are put in; in placement order.
def raw_part(+ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +t: B.Tile) -> B.Part:
  B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, ts, k, B.bool_at(on, k), B.near(ts, 0n, t))

def row_none(k: Nat) -> {B.row_at(Nil{}, k) == Nil{} : +List<Nat>}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

def part_some(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat) -> Maybe<&2, B.Part>:
  match m:
    case None{}:
      None{}
    case Some{+t}:
      Some{raw_part(ts, on, k, t)}

def raw_get(qs: +List<B.Tile>, i: Nat, +k: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +t: B.Tile, +e: At(qs, i, t)) ->
    {List.get(&2, B.Part, B.parts(qs, k, ts, M.Nominal{}, on, Nil{}), i) == Some{raw_part(ts, on, Nat.add(i, k), t)} : Maybe<&2, B.Part>}:
  match qs i:
    case Nil{} 0n:
      Empty.absurd({List.get(&2, B.Part, Nil{}, 0n) == Some{raw_part(ts, on, k, t)} : Maybe<&2, B.Part>}, no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd({List.get(&2, B.Part, Nil{}, 1n+j) == Some{raw_part(ts, on, 1n+Nat.add(j, k), t)} : Maybe<&2, B.Part>}, no_some(t, e))
    case Con{+q, r} 0n:
      %Equal.sym(+List<Nat>, B.row_at(Nil{}, k), Nil{}, row_none(k)) : {Some{B.part_of(B.block_of(q), B.rot_of(q), B.set_of(q), q, M.Nominal{}, ts, k, B.bool_at(on, k), B.permute(_, B.near(ts, 0n, q)))} == Some{raw_part(ts, on, k, t)} : Maybe<&2, B.Part>}
      Equal.cong(Maybe<&2, B.Tile>, Maybe<&2, B.Part>, m => part_some(m, ts, on, k), Some{q}, Some{t}, e)
    case Con{q, +r} 1n++j:
      %A.add_succ(j, k) : {List.get(&2, B.Part, B.parts(r, 1n+k, ts, M.Nominal{}, on, Nil{}), j) == Some{raw_part(ts, on, _, t)} : Maybe<&2, B.Part>}
      raw_get(r, j, {1n+k : Nat}, ts, on, t, e)

# With them.
def full_part(any: Bool, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +t: B.Tile) -> B.Part:
  match any:
    case False{}:
      raw_part(ts, on, k, t)
    case True{}:
      B.stacked(B.stack_block(B.block_of(t)), raw_part(ts, on, k, t), B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k}), ahead_of(ts, t), B.near(ts, 0n, t))

def site_parts(+ts: +List<B.Tile>, +on: +List<Bool>) -> +List<B.Part>:
  B.trays(B.has_tray(ts), B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), ts, Nil{})

def ring_get(qs: +List<B.Tile>, i: Nat, +k: Nat, +ts: +List<B.Tile>, +t: B.Tile, +e: At(qs, i, t)) -> {B.ring_at(B.rings(qs, k, ts, Nil{}), i) == B.near(ts, 0n, t) : +List<B.Way>}:
  match qs i:
    case Nil{} 0n:
      Empty.absurd({B.ring_at(Nil{}, 0n) == B.near(ts, 0n, t) : +List<B.Way>}, no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd({B.ring_at(Nil{}, 1n+j) == B.near(ts, 0n, t) : +List<B.Way>}, no_some(t, e))
    case Con{+q, r} 0n:
      %Equal.sym(+List<Nat>, B.row_at(Nil{}, k), Nil{}, row_none(k)) : {B.permute(_, B.near(ts, 0n, q)) == B.near(ts, 0n, t) : +List<B.Way>}
      Equal.cong(Maybe<&2, B.Tile>, +List<B.Way>, m => near_some(m, ts), Some{q}, Some{t}, e)
    case Con{q, +r} 1n++j:
      ring_get(r, j, {1n+k : Nat}, ts, t, e)

def stack_get(ps: +List<B.Part>, i: Nat, +k: Nat, +ts: +List<B.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>, +p: B.Part, +e: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}) ->
    {List.get(&2, B.Part, B.stacks(ps, k, ts, rs, ds), i) == Some{B.stacked(B.is_tray(ts, Some{Nat.add(i, k)}), p, B.dock_at(ds, Some{Nat.add(i, k)}),
      B.pick4(B.four(B.ring_at(rs, Nat.add(i, k))), B.rot_at(ts, Some{Nat.add(i, k)})), B.ring_at(rs, Nat.add(i, k)))} : Maybe<&2, B.Part>}:
  match ps i:
    case Nil{} 0n:
      Empty.absurd({List.get(&2, B.Part, Nil{}, 0n) == Some{B.stacked(B.is_tray(ts, Some{k}), p, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rs, k)), B.rot_at(ts, Some{k})), B.ring_at(rs, k))} : Maybe<&2, B.Part>}, no_part(p, e))
    case Nil{} 1n++j:
      Empty.absurd({List.get(&2, B.Part, Nil{}, 1n+j) == Some{B.stacked(B.is_tray(ts, Some{1n+Nat.add(j, k)}), p, B.dock_at(ds, Some{1n+Nat.add(j, k)}), B.pick4(B.four(B.ring_at(rs, 1n+Nat.add(j, k))), B.rot_at(ts, Some{1n+Nat.add(j, k)})), B.ring_at(rs, 1n+Nat.add(j, k)))} : Maybe<&2, B.Part>}, no_part(p, e))
    case Con{+q, r} 0n:
      Equal.cong(Maybe<&2, B.Part>, Maybe<&2, B.Part>, m => stacked_some(m, B.is_tray(ts, Some{k}), B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rs, k)), B.rot_at(ts, Some{k})), B.ring_at(rs, k)), Some{q}, Some{p}, e)
    case Con{q, +r} 1n++j:
      %A.add_succ(j, k) : {List.get(&2, B.Part, B.stacks(r, 1n+k, ts, rs, ds), j) == Some{B.stacked(B.is_tray(ts, Some{_}), p, B.dock_at(ds, Some{_}), B.pick4(B.four(B.ring_at(rs, _)), B.rot_at(ts, Some{_})), B.ring_at(rs, _))} : Maybe<&2, B.Part>}
      stack_get(r, j, {1n+k : Nat}, ts, rs, ds, p, e)

def stacked_at(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile, +p: B.Part, +d: B.Dock, +e: At(ts, k, t)) ->
    {Some{B.stacked(B.is_tray(ts, Some{k}), p, d, B.pick4(B.four(B.ring_at(B.rings(ts, 0n, ts, Nil{}), k)), B.rot_at(ts, Some{k})), B.ring_at(B.rings(ts, 0n, ts, Nil{}), k))} ==
      Some{B.stacked(B.stack_block(B.block_of(t)), p, d, ahead_of(ts, t), B.near(ts, 0n, t))} : Maybe<&2, B.Part>}:
  %Equal.sym(+List<B.Way>, B.ring_at(B.rings(ts, 0n, ts, Nil{}), k), B.near(ts, 0n, t), ring_get(ts, k, 0n, ts, t, e)) :
    {Some{B.stacked(B.is_tray(ts, Some{k}), p, d, B.pick4(B.four(_), B.rot_at(ts, Some{k})), _)} == Some{B.stacked(B.stack_block(B.block_of(t)), p, d, ahead_of(ts, t), B.near(ts, 0n, t))} : Maybe<&2, B.Part>}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{t}, e) :
    {Some{B.stacked(B.tray_tile(_), p, d, B.pick4(B.four(B.near(ts, 0n, t)), B.rot_get(_)), B.near(ts, 0n, t))} == Some{B.stacked(B.stack_block(B.block_of(t)), p, d, ahead_of(ts, t), B.near(ts, 0n, t))} : Maybe<&2, B.Part>}
  tile_same(t, ts, p, d, B.near(ts, 0n, t))

def raw_here(+ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +t: B.Tile, +e: At(ts, k, t)) -> {List.get(&2, B.Part, B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), k) == Some{raw_part(ts, on, k, t)} : Maybe<&2, B.Part>}:
  %A.add_zero(k) : {List.get(&2, B.Part, B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), k) == Some{raw_part(ts, on, _, t)} : Maybe<&2, B.Part>}
  raw_get(ts, k, 0n, ts, on, t, e)

def stack_here(+ts: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Ring>, +ds: +List<B.Dock>, +k: Nat, +t: B.Tile, +e: At(ts, k, t)) ->
    {List.get(&2, B.Part, B.stacks(B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), 0n, ts, rs, ds), k) ==
      Some{B.stacked(B.is_tray(ts, Some{k}), raw_part(ts, on, k, t), B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rs, k)), B.rot_at(ts, Some{k})), B.ring_at(rs, k))} : Maybe<&2, B.Part>}:
  %A.add_zero(k) : {List.get(&2, B.Part, B.stacks(B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), 0n, ts, rs, ds), k) ==
      Some{B.stacked(B.is_tray(ts, Some{_}), raw_part(ts, on, k, t), B.dock_at(ds, Some{_}), B.pick4(B.four(B.ring_at(rs, _)), B.rot_at(ts, Some{_})), B.ring_at(rs, _))} : Maybe<&2, B.Part>}
  stack_get(B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), k, 0n, ts, rs, ds, raw_part(ts, on, k, t), raw_here(ts, on, k, t, e))

def trays_get(any: Bool, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +t: B.Tile, +e: At(ts, k, t)) ->
    {List.get(&2, B.Part, B.trays(any, B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), ts, Nil{}), k) == Some{full_part(any, ts, on, k, t)} : Maybe<&2, B.Part>}:
  match any:
    case False{}:
      raw_here(ts, on, k, t, e)
    case True{}:
      +rs = B.rings(ts, 0n, ts, Nil{})
      +ds = B.docks_of(B.docks(ts, Nil{}))
      Equal.trans(Maybe<&2, B.Part>, List.get(&2, B.Part, B.stacks(B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), 0n, ts, rs, ds), k),
        Some{B.stacked(B.is_tray(ts, Some{k}), raw_part(ts, on, k, t), B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rs, k)), B.rot_at(ts, Some{k})), B.ring_at(rs, k))},
        Some{full_part(True{}, ts, on, k, t)},
        stack_here(ts, on, rs, ds, k, t, e), stacked_at(ts, k, t, raw_part(ts, on, k, t), B.dock_at(ds, Some{k}), e))

def part_here(+ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +t: B.Tile, +e: At(ts, k, t)) -> {List.get(&2, B.Part, site_parts(ts, on), k) == Some{full_part(B.has_tray(ts), ts, on, k, t)} : Maybe<&2, B.Part>}:
  trays_get(B.has_tray(ts), ts, on, k, t, e)

# ---- Every stop is searched ----

def four_later(+k: Nat, +n: Nat, +rest: +List<Stop>, +v: Stop, +h: M.Yes(mem(rest, v))) -> M.Yes(mem(four_stops(k, n, rest), v)):
  or_r(same_stop(Stop{k, Game.East{}, n}, v), mem(Stop{k, Game.North{}, n} <> (Stop{k, Game.West{}, n} <> (Stop{k, Game.South{}, n} <> rest)), v),
    or_r(same_stop(Stop{k, Game.North{}, n}, v), mem(Stop{k, Game.West{}, n} <> (Stop{k, Game.South{}, n} <> rest), v),
      or_r(same_stop(Stop{k, Game.West{}, n}, v), mem(Stop{k, Game.South{}, n} <> rest, v), or_r(same_stop(Stop{k, Game.South{}, n}, v), mem(rest, v), h))))

def mem_later(b: B.Block, +k: Nat, +rest: +List<Stop>, +v: Stop, +h: M.Yes(mem(rest, v))) -> M.Yes(mem(stops_of(b, k, rest), v)):
  match b:
    case B.Smelter{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Node{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Conveyor{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Titanium{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Armored{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Plastanium{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Bridge{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Phase{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Router{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Distributor{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Unloader{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Driver{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Void{}:
      or_r(same_stop(Stop{k, Game.East{}, 0n}, v), mem(rest, v), h)
    case B.Junction{}:
      four_later(k, 0n, rest, v, h)
    case B.Sorter{}:
      four_later(k, 1n, four_stops(k, 2n, rest), v, four_later(k, 2n, rest, v, h))
    case B.Inverted{}:
      four_later(k, 1n, four_stops(k, 2n, rest), v, four_later(k, 2n, rest, v, h))
    case B.Overflow{}:
      four_later(k, 1n, four_stops(k, 2n, rest), v, four_later(k, 2n, rest, v, h))
    case B.Underflow{}:
      four_later(k, 1n, four_stops(k, 2n, rest), v, four_later(k, 2n, rest, v, h))

def four_here(+k: Nat, +n: Nat, +rest: +List<Stop>, d: Game.Rot) -> M.Yes(mem(four_stops(k, n, rest), Stop{k, d, n})):
  match d:
    case Game.East{}:
      or_l(same_stop(Stop{k, Game.East{}, n}, Stop{k, Game.East{}, n}), mem(Stop{k, Game.North{}, n} <> (Stop{k, Game.West{}, n} <> (Stop{k, Game.South{}, n} <> rest)), Stop{k, Game.East{}, n}), stop_same(Stop{k, Game.East{}, n}))
    case Game.North{}:
      +v = {Stop{k, Game.North{}, n} : Stop}
      or_r(same_stop(Stop{k, Game.East{}, n}, v), mem(v <> (Stop{k, Game.West{}, n} <> (Stop{k, Game.South{}, n} <> rest)), v),
        or_l(same_stop(v, v), mem(Stop{k, Game.West{}, n} <> (Stop{k, Game.South{}, n} <> rest), v), stop_same(v)))
    case Game.West{}:
      +v = {Stop{k, Game.West{}, n} : Stop}
      or_r(same_stop(Stop{k, Game.East{}, n}, v), mem(Stop{k, Game.North{}, n} <> (v <> (Stop{k, Game.South{}, n} <> rest)), v),
        or_r(same_stop(Stop{k, Game.North{}, n}, v), mem(v <> (Stop{k, Game.South{}, n} <> rest), v),
          or_l(same_stop(v, v), mem(Stop{k, Game.South{}, n} <> rest, v), stop_same(v))))
    case Game.South{}:
      +v = {Stop{k, Game.South{}, n} : Stop}
      or_r(same_stop(Stop{k, Game.East{}, n}, v), mem(Stop{k, Game.North{}, n} <> (Stop{k, Game.West{}, n} <> (v <> rest)), v),
        or_r(same_stop(Stop{k, Game.North{}, n}, v), mem(Stop{k, Game.West{}, n} <> (v <> rest), v),
          or_r(same_stop(Stop{k, Game.West{}, n}, v), mem(v <> rest, v),
            or_l(same_stop(v, v), mem(rest, v), stop_same(v)))))

def gate_here(+k: Nat, +rest: +List<Stop>, +d: Game.Rot, n: Nat, +h: M.Yes(Nat.is_le(1n+n, 2n))) -> M.Yes(mem(four_stops(k, 1n, four_stops(k, 2n, rest)), Stop{k, d, 1n+n})):
  match n:
    case 0n:
      four_here(k, 1n, four_stops(k, 2n, rest), d)
    case 1n+0n:
      four_later(k, 1n, four_stops(k, 2n, rest), Stop{k, d, 2n}, four_here(k, 2n, rest, d))
    case 1n+(1n+m):
      Empty.absurd(M.Yes(mem(four_stops(k, 1n, four_stops(k, 2n, rest)), Stop{k, d, 1n+(1n+(1n+m))})), M.clash(h))

def mem_here(b: B.Block, +k: Nat, +rest: +List<Stop>, +d: Game.Rot, +n: Nat, +h: M.Yes(shallow(arrive(b, k, d, n)))) -> M.Yes(mem(stops_of(b, k, rest), arrive(b, k, d, n))):
  match b:
    case B.Smelter{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Node{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Conveyor{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Titanium{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Armored{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Plastanium{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Bridge{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Phase{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Router{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Distributor{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Unloader{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Driver{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Void{}:
      or_l(same_stop(body(k), body(k)), mem(rest, body(k)), stop_same(body(k)))
    case B.Junction{}:
      four_here(k, 0n, rest, d)
    case B.Sorter{}:
      gate_here(k, rest, d, n, h)
    case B.Inverted{}:
      gate_here(k, rest, d, n, h)
    case B.Overflow{}:
      gate_here(k, rest, d, n, h)
    case B.Underflow{}:
      gate_here(k, rest, d, n, h)

def stop_some(m: Maybe<&2, B.Tile>, +k: Nat, +rest: +List<Stop>, +v: Stop) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      mem(stops_of(B.block_of(t), k, rest), v)

def mem_at(qs: +List<B.Tile>, i: Nat, +k: Nat, +t: B.Tile, +e: At(qs, i, t), +d: Game.Rot, +n: Nat, +h: M.Yes(shallow(arrive(B.block_of(t), Nat.add(i, k), d, n)))) ->
    M.Yes(mem(stops(qs, k), arrive(B.block_of(t), Nat.add(i, k), d, n))):
  match qs i:
    case Nil{} 0n:
      Empty.absurd(M.Yes(mem(Nil{}, arrive(B.block_of(t), k, d, n))), no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(mem(Nil{}, arrive(B.block_of(t), 1n+Nat.add(j, k), d, n))), no_some(t, e))
    case Con{+q, +r} 0n:
      %Equal.sym(Maybe<&2, B.Tile>, Some{q}, Some{t}, e) : M.Yes(stop_some(_, k, stops(r, 1n+k), arrive(B.block_of(t), k, d, n)))
      mem_here(B.block_of(t), k, stops(r, 1n+k), d, n, h)
    case Con{+q, +r} 1n++j:
      mem_later(B.block_of(q), k, stops(r, 1n+k), arrive(B.block_of(t), 1n+Nat.add(j, k), d, n),
        (%A.add_succ(j, k) : M.Yes(mem(stops(r, 1n+k), arrive(B.block_of(t), _, d, n)))
          mem_at(r, j, {1n+k : Nat}, t, e, d, n, (%Equal.sym(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), A.add_succ(j, k)) : M.Yes(shallow(arrive(B.block_of(t), _, d, n)))
            h))))

def Is(+ts: +List<B.Tile>, +v: Stop) -> Data:
  M.Yes(mem(stops(ts, 0n), v))

def arrive_is(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: At(ts, k, t), +d: Game.Rot, +n: Nat, +h: M.Yes(shallow(arrive(B.block_of(t), k, d, n)))) -> Is(ts, arrive(B.block_of(t), k, d, n)):
  %A.add_zero(k) : M.Yes(mem(stops(ts, 0n), arrive(B.block_of(t), _, d, n)))
  mem_at(ts, k, 0n, t, e, d, n, (%Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : M.Yes(shallow(arrive(B.block_of(t), _, d, n)))
    h))

def step_to(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop, +s: M.Yes(step(ts, item, a, b))) -> M.Yes(carries(ts, item, b)):
  +h = hop(List.get(&2, B.Tile, ts, at_of(a)), List.get(&2, B.Tile, ts, at_of(b)), ts, item, a, at_of(b), b)
  M.right(carries(ts, item, a), carries(ts, item, b), M.left(carries(ts, item, a) && carries(ts, item, b), h, s))

# ---- What is one step from an item's place is its place too ----

def okay_step(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +a: Stop, +b: Stop, +c: Nat, +ia: Is(ts, a), +ib: Is(ts, b), +h: M.Yes(okay(ts, fs, item, a, c)), +s: M.Yes(step(ts, item, a, b))) ->
    M.Yes(okay(ts, fs, item, b, c)):
  match item:
    case M.Coal{}:
      M.joined(carries(ts, M.Coal{}, b), has(reach(False{}, fs, ts, M.Coal{}), b), step_to(ts, M.Coal{}, a, b, s),
        reach_closed(False{}, fs, ts, M.Coal{}, a, b, ib, M.right(carries(ts, M.Coal{}, a), has(reach(False{}, fs, ts, M.Coal{}), a), h), s))
    case M.Sand{}:
      M.joined(carries(ts, M.Sand{}, b), has(reach(False{}, fs, ts, M.Sand{}), b), step_to(ts, M.Sand{}, a, b, s),
        reach_closed(False{}, fs, ts, M.Sand{}, a, b, ib, M.right(carries(ts, M.Sand{}, a), has(reach(False{}, fs, ts, M.Sand{}), a), h), s))
    case M.Silicon{}:
      +r = reach(True{}, Nil{}, ts, M.Silicon{})
      M.joined(carries(ts, M.Silicon{}, b), H.imp(has(r, b), Nat.is_le(1n, c)), step_to(ts, M.Silicon{}, a, b, s),
        H.imp_fn(has(r, b), Nat.is_le(1n, c), x => H.imp_get(has(r, a), Nat.is_le(1n, c), M.right(carries(ts, M.Silicon{}, a), H.imp(has(r, a), Nat.is_le(1n, c)), h),
          reach_closed(True{}, Nil{}, ts, M.Silicon{}, b, a, ia, x, s))))

# ---- Marks and places ----

def le_self(b: Bool, c: Nat, +h: M.Yes(H.imp(b, Nat.is_le(1n, c)))) -> M.Yes(Nat.is_le(M.ones(Bool.not(Bool.not(b))), c)):
  match b:
    case True{}:
      h
    case False{}:
      A.zero_le(c)

def okay_land(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: Stop, +c: Nat, +h: M.Yes(okay(ts, fs, item, s, c))) -> M.Yes(H.land(kinds(ts, fs, s), item, c)):
  match item:
    case M.Coal{}:
      M.joined(carries(ts, M.Coal{}, s) && has(reach(False{}, fs, ts, M.Coal{}), s), Nat.is_le(0n, c), h, A.zero_le(c))
    case M.Sand{}:
      M.joined(carries(ts, M.Sand{}, s) && has(reach(False{}, fs, ts, M.Sand{}), s), Nat.is_le(0n, c), h, A.zero_le(c))
    case M.Silicon{}:
      +r = has(reach(True{}, Nil{}, ts, M.Silicon{}), s)
      M.joined(carries(ts, M.Silicon{}, s), Nat.is_le(M.ones(Bool.not(Bool.not(r))), c), M.left(carries(ts, M.Silicon{}, s), H.imp(r, Nat.is_le(1n, c)), h),
        le_self(r, c, M.right(carries(ts, M.Silicon{}, s), H.imp(r, Nat.is_le(1n, c)), h)))

def self_worth(b: Bool) -> M.Yes(H.imp(b, Nat.is_le(1n, M.ones(Bool.not(Bool.not(b)))))):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def marked_okay(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: Stop, +h: M.Yes(H.allow(kinds(ts, fs, s), item))) -> M.Yes(okay(ts, fs, item, s, H.worth(kinds(ts, fs, s), item))):
  match item:
    case M.Coal{}:
      h
    case M.Sand{}:
      h
    case M.Silicon{}:
      +r = has(reach(True{}, Nil{}, ts, M.Silicon{}), s)
      M.joined(carries(ts, M.Silicon{}, s), H.imp(r, Nat.is_le(1n, M.ones(Bool.not(Bool.not(r))))), h, self_worth(r))

# The marks k stand for places at s.
def fine(+k: H.Kinds, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: Stop) -> Bool:
  H.per(k, okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{})), okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{})), okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{})))

def three(-a: Bool, -b: Bool, -c: Bool, +x: M.Yes(a), +y: M.Yes(b), +z: M.Yes(c)) -> M.Yes(a && (b && c)):
  %Equal.sym(Bool, a, True{}, x) : M.Yes(_ && (b && c))
  %Equal.sym(Bool, b, True{}, y) : M.Yes(_ && c)
  z

def kinds_fine(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: Stop) -> M.Yes(fine(kinds(ts, fs, s), ts, fs, s)):
  +k = kinds(ts, fs, s)
  three(H.imp(H.allow(k, M.Coal{}), okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{}))), H.imp(H.allow(k, M.Sand{}), okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{}))), H.imp(H.allow(k, M.Silicon{}), okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{}))),
    H.imp_fn(H.allow(k, M.Coal{}), okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{})), h => marked_okay(M.Coal{}, ts, fs, s, h)),
    H.imp_fn(H.allow(k, M.Sand{}), okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{})), h => marked_okay(M.Sand{}, ts, fs, s, h)),
    H.imp_fn(H.allow(k, M.Silicon{}), okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{})), h => marked_okay(M.Silicon{}, ts, fs, s, h)))

def output_fine(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: Stop) -> M.Yes(fine(H.output(kinds(ts, fs, s)), ts, fs, s)):
  +k = kinds(ts, fs, s)
  H.imp_fn(H.allow(k, M.Silicon{}), okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{})), h => marked_okay(M.Silicon{}, ts, fs, s, h))

# ---- A plastanium conveyor that loads faces one ----

def dock_ok(+ts: +List<B.Tile>, m: Maybe<&2, B.Tile>, d: B.Dock) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{+t}:
      H.imp(B.loads(d), B.is_tray(ts, ahead_of(ts, t)))

def docks_ok(ds: +List<B.Dock>, qs: +List<B.Tile>, +ts: +List<B.Tile>) -> Bool:
  match ds qs:
    case Con{d, r} Con{t, s}:
      dock_ok(ts, Some{t}, d) && docks_ok(r, s, ts)
    case _ _:
      True{}

def hauls_ok(qs: +List<B.Tile>, +ts: +List<B.Tile>) -> M.Yes(docks_ok(B.hauls(qs), qs, ts)):
  match qs:
    case Nil{}:
      {==}
    case Con{t, r}:
      hauls_ok(r, ts)

def docks_set(ds: +List<B.Dock>, qs: +List<B.Tile>, i: Nat, +d: B.Dock, +ts: +List<B.Tile>, +h: M.Yes(docks_ok(ds, qs, ts)), +n: M.Yes(dock_ok(ts, List.get(&2, B.Tile, qs, i), d))) ->
    M.Yes(docks_ok(List.set(&2, B.Dock, ds, i, d), qs, ts)):
  match ds qs i:
    case Nil{} Nil{} 0n:
      {==}
    case Nil{} Nil{} 1n+j:
      {==}
    case Nil{} Con{t, s} 0n:
      {==}
    case Nil{} Con{t, s} 1n+j:
      {==}
    case Con{x, r} Nil{} 0n:
      {==}
    case Con{x, r} Nil{} 1n+j:
      {==}
    case Con{+x, +r} Con{+t, +s} 0n:
      M.joined(dock_ok(ts, Some{t}, d), docks_ok(r, s, ts), n, M.right(dock_ok(ts, Some{t}, x), docks_ok(r, s, ts), h))
    case Con{+x, +r} Con{+t, +s} 1n++j:
      M.joined(dock_ok(ts, Some{t}, x), docks_ok(List.set(&2, B.Dock, r, j, d), s, ts), M.left(dock_ok(ts, Some{t}, x), docks_ok(r, s, ts), h),
        docks_set(r, s, j, d, ts, M.right(dock_ok(ts, Some{t}, x), docks_ok(r, s, ts), h), n))

def dock_get_ok(ds: +List<B.Dock>, qs: +List<B.Tile>, i: Nat, +t: B.Tile, +ts: +List<B.Tile>, +h: M.Yes(docks_ok(ds, qs, ts)), +e: At(qs, i, t)) ->
    M.Yes(dock_ok(ts, Some{t}, B.dock_get(List.get(&2, B.Dock, ds, i)))):
  match ds qs i:
    case Nil{} qs 0n:
      {==}
    case Nil{} qs 1n+j:
      {==}
    case Con{+x, r} Nil{} 0n:
      Empty.absurd(M.Yes(dock_ok(ts, Some{t}, x)), no_some(t, e))
    case Con{x, +r} Nil{} 1n++j:
      Empty.absurd(M.Yes(dock_ok(ts, Some{t}, B.dock_get(List.get(&2, B.Dock, r, j)))), no_some(t, e))
    case Con{+x, +r} Con{+u, +s} 0n:
      %e : M.Yes(dock_ok(ts, _, x))
      M.left(dock_ok(ts, Some{u}, x), docks_ok(r, s, ts), h)
    case Con{+x, +r} Con{+u, +s} 1n++j:
      dock_get_ok(r, s, j, t, ts, M.right(dock_ok(ts, Some{u}, x), docks_ok(r, s, ts), h), e)

def kept_tray(b: Bool, +j: Nat, +ts: +List<B.Tile>, +h: M.Yes(B.is_tray(ts, B.keep_placed(b, j)))) -> M.Yes(B.is_tray(ts, Some{j})):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(B.is_tray(ts, Some{j})), M.clash(h))

def earlier_tray(k: Maybe<&2, Nat>, +placed: Nat, +ts: +List<B.Tile>, +h: M.Yes(B.is_tray(ts, B.earlier(k, placed)))) -> M.Yes(B.is_tray(ts, k)):
  match k:
    case None{}:
      h
    case Some{+j}:
      kept_tray(Nat.is_lt(j, placed), j, ts, h)

def chosen(straight: Bool, front: Bool, behind: Bool, free: Bool, -z: Bool, k: M.Yes(front) -> M.Yes(z)) -> M.Yes(H.imp(B.loads(B.choose_dock(straight, front, behind, free)), z)):
  match straight front behind free:
    case False{} front behind free:
      {==}
    case True{} True{} behind True{}:
      k({==})
    case True{} True{} behind False{}:
      {==}
    case True{} False{} True{} free:
      {==}
    case True{} False{} False{} free:
      {==}

def rot_is(t: B.Tile) -> {B.rot_of(t) == B.rot_get(Some{t}) : Game.Rot}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def new_in(+ts: +List<B.Tile>, +ws: +List<B.Way>, +rot: Game.Rot, +placed: Nat, +docks: +List<B.Dock>) -> M.Yes(H.imp(B.loads(B.new_dock(ts, ws, rot, placed, docks)), B.is_tray(ts, B.pick4(B.four(ws), rot)))):
  +o = B.beside(ws, B.back(rot), placed)
  +behind = B.blend_back(ts, docks, o, rot)
  chosen(Bool.not(B.blend_side(ts, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(B.blend_side(ts, docks, B.beside(ws, B.left(rot), placed), B.left(rot))),
    B.is_tray(ts, B.beside(ws, rot, placed)), behind, (Bool.not(behind) || (B.is_tray(ts, o) && B.unloads(B.dock_at(docks, o)))) && Bool.not(B.faced(ws, ts, placed)),
    B.is_tray(ts, B.pick4(B.four(ws), rot)), x => earlier_tray(B.pick4(B.four(ws), rot), placed, ts, x))

# What a plastanium conveyor chooses, in the ring of its tile.
def new_ok(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +placed: Nat, +docks: +List<B.Dock>) -> M.Yes(dock_ok(ts, m, B.new_dock(ts, near_some(m, ts), B.rot_get(m), placed, docks))):
  match m:
    case None{}:
      {==}
    case Some{+t}:
      %rot_is(t) : M.Yes(H.imp(B.loads(B.new_dock(ts, B.near(ts, 0n, t), _, placed, docks)), B.is_tray(ts, ahead_of(ts, t))))
      new_in(ts, B.near(ts, 0n, t), B.rot_of(t), placed, docks)

def ring_some(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +k: Nat, +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +tray: M.Yes(B.tray_tile(m))) ->
    {near_some(m, ts) == B.ring_at(B.rings(ts, 0n, ts, Nil{}), k) : +List<B.Way>}:
  match m:
    case None{}:
      Empty.absurd({Nil{} == B.ring_at(B.rings(ts, 0n, ts, Nil{}), k) : +List<B.Way>}, M.clash(tray))
    case Some{+t}:
      Equal.sym(+List<B.Way>, B.ring_at(B.rings(ts, 0n, ts, Nil{}), k), B.near(ts, 0n, t), ring_get(ts, k, 0n, ts, t, e))

def new_here(+ts: +List<B.Tile>, +k: Nat, +placed: Nat, +docks: +List<B.Dock>, +tray: M.Yes(B.is_tray(ts, Some{k}))) ->
    M.Yes(dock_ok(ts, List.get(&2, B.Tile, ts, k), B.new_dock(ts, B.ring_at(B.rings(ts, 0n, ts, Nil{}), k), B.rot_at(ts, Some{k}), placed, docks))):
  %ring_some(List.get(&2, B.Tile, ts, k), ts, k, {==}, tray) : M.Yes(dock_ok(ts, List.get(&2, B.Tile, ts, k), B.new_dock(ts, _, B.rot_at(ts, Some{k}), placed, docks)))
  new_ok(List.get(&2, B.Tile, ts, k), ts, placed, docks)

def net_ok(n: B.Net, +ts: +List<B.Tile>) -> Bool:
  docks_ok(B.docks_of(n), ts, ts)

def entered_ok(changed: Bool, +to: Nat, +d: B.Dock, ws: +List<B.Way>, stack: +List<B.Frame>, net: B.Net, +ts: +List<B.Tile>, +h: M.Yes(net_ok(net, ts)), +n: M.Yes(dock_ok(ts, List.get(&2, B.Tile, ts, to), d))) ->
    M.Yes(net_ok(B.net_of(B.entered(changed, to, d, ws, stack, net)), ts)):
  match changed net:
    case False{} net:
      h
    case True{} B.Net{+docks, busy, short}:
      docks_set(docks, ts, to, d, ts, h, n)

def call_ok(ok: Bool, +to: Nat, +ts: +List<B.Tile>, +placed: Nat, stack: +List<B.Frame>, +net: B.Net, +h: M.Yes(net_ok(net, ts)), +tray: M.Yes(H.imp(ok, B.is_tray(ts, Some{to})))) ->
    M.Yes(net_ok(B.net_of(B.call_on(ok, to, ts, B.rings(ts, 0n, ts, Nil{}), placed, stack, net)), ts)):
  match ok:
    case False{}:
      h
    case True{}:
      +rs = B.rings(ts, 0n, ts, Nil{})
      +d = B.new_dock(ts, B.ring_at(rs, to), B.rot_at(ts, Some{to}), placed, B.docks_of(net))
      entered_ok(Bool.not(B.same_docks(d, B.dock_at(B.docks_of(net), Some{to}))), to, d, B.ring_at(rs, to), stack, net, ts, h, new_here(ts, to, placed, B.docks_of(net), tray))

def told_tray(+to: Nat, +ts: +List<B.Tile>, +placed: Nat, +net: B.Net) -> M.Yes(H.imp(B.told(to, ts, placed, net), B.is_tray(ts, Some{to}))):
  +a = Nat.is_lt(to, placed)
  +b = B.is_tray(ts, Some{to})
  +c = Bool.not(B.bool_at(B.busy_of(net), to) && Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to}))))
  H.imp_fn(a && (b && c), b, h => M.left(b, c, M.right(a, b && c, h)))

def busy_ok(n: B.Net, -i: Nat, -b: Bool, +ts: +List<B.Tile>, +h: M.Yes(net_ok(n, ts))) -> M.Yes(net_ok(B.set_busy(n, i, b), ts)):
  match n:
    case B.Net{docks, busy, short}:
      h

def short_ok(n: B.Net, +ts: +List<B.Tile>, +h: M.Yes(net_ok(n, ts))) -> M.Yes(net_ok(B.ran_short(n), ts)):
  match n:
    case B.Net{docks, busy, short}:
      h

def walk_ok(fuel: Nat, stack: +List<B.Frame>, +ts: +List<B.Tile>, +placed: Nat, +net: B.Net, +h: M.Yes(net_ok(net, ts))) ->
    M.Yes(net_ok(B.walk(fuel, stack, ts, B.rings(ts, 0n, ts, Nil{}), placed, net), ts)):
  match fuel stack:
    case 0n Nil{}:
      h
    case 0n Con{f, more}:
      short_ok(net, ts, h)
    case 1n+p Nil{}:
      h
    case 1n++p Con{B.Frame{+at, Nil{}}, +more}:
      walk_ok(p, more, ts, placed, B.set_busy(net, at, False{}), busy_ok(net, at, False{}, ts, h))
    case 1n++p Con{B.Frame{+at, Con{B.Way{+to, dir}, +rest}}, +more}:
      +r = B.call_on(B.told(to, ts, placed, net), to, ts, B.rings(ts, 0n, ts, Nil{}), placed, B.Frame{at, rest} <> more, net)
      walk_ok(p, B.stack_of(r), ts, placed, B.net_of(r), call_ok(B.told(to, ts, placed, net), to, ts, placed, B.Frame{at, rest} <> more, net, h, told_tray(to, ts, placed, net)))

def lay_ok(ps: +List<B.Tile>, +i: Nat, +ts: +List<B.Tile>, +fuel: Nat, +net: B.Net, +h: M.Yes(net_ok(net, ts))) ->
    M.Yes(net_ok(B.lay(ps, i, ts, B.rings(ts, 0n, ts, Nil{}), fuel, net), ts)):
  match ps:
    case Nil{}:
      h
    case Con{t, +rest}:
      +st = {[B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(B.rings(ts, 0n, ts, Nil{}), i)}] : +List<B.Frame>}
      lay_ok(rest, {1n+i : Nat}, ts, fuel, B.walk(fuel, st, ts, B.rings(ts, 0n, ts, Nil{}), {1n+i : Nat}, net), walk_ok(fuel, st, ts, {1n+i : Nat}, net, h))

def no_docks(qs: +List<B.Tile>) -> M.Yes(docks_ok(Nil{}, qs, qs)):
  match qs:
    case Nil{}:
      {==}
    case Con{t, r}:
      {==}

def docked_ok(any: Bool, +ts: +List<B.Tile>) -> M.Yes(net_ok(B.docked(any, ts, Nil{}), ts)):
  match any:
    case False{}:
      no_docks(ts)
    case True{}:
      lay_ok(ts, 0n, ts, Nat.mul(64n, 1n+B.tlen(ts)), B.Net{B.hauls(ts), B.idle(ts), False{}}, hauls_ok(ts, ts))

def loads_face(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: At(ts, k, t), +h: M.Yes(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})))) -> M.Yes(B.is_tray(ts, ahead_of(ts, t))):
  H.imp_get(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})), B.is_tray(ts, ahead_of(ts, t)), dock_get_ok(B.docks_of(B.docks(ts, Nil{})), ts, k, t, ts, docked_ok(B.has_tray(ts), ts), e), h)

# ---- Steps between tiles that are known ----

def at_arrive(b: B.Block, -k: Nat, -d: Game.Rot, -n: Nat) -> {at_of(arrive(b, k, d, n)) == k : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def side_is(s: Maybe<&2, Game.Rot>, +d: Game.Rot, h: M.Yes(H.on_side(s, d))) -> {s == Some{d} : Maybe<&2, Game.Rot>}:
  match s:
    case None{}:
      Empty.absurd({None{} == Some{d} : Maybe<&2, Game.Rot>}, M.clash(h))
    case Some{+e}:
      Equal.cong(Game.Rot, Maybe<&2, Game.Rot>, x => Some{x}, e, d, rot_true(e, d, h))

def hopped(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +j: Nat, +b: Stop) -> Bool:
  by_side(B.touching(p, q), p, q, ts, item, a, j, b) || (by_link(B.link_way(ts, p), b) || by_stack(p, ts, j, b))

def step_known(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop, +i: Nat, +j: Nat, +p: B.Tile, +q: B.Tile, +ei: At(ts, i, p), +ej: At(ts, j, q), +xa: {at_of(a) == i : Nat}, +xb: {at_of(b) == j : Nat},
  +ca: M.Yes(carries(ts, item, a)), +cb: M.Yes(can_at(Some{q}, ts, j, item)), +h: M.Yes(hopped(p, q, ts, item, a, j, b))) -> M.Yes(step(ts, item, a, b)):
  M.joined(carries(ts, item, a) && carries(ts, item, b), hop(List.get(&2, B.Tile, ts, at_of(a)), List.get(&2, B.Tile, ts, at_of(b)), ts, item, a, at_of(b), b),
    M.joined(carries(ts, item, a), carries(ts, item, b), ca,
      (%Equal.sym(Nat, at_of(b), j, xb) : M.Yes(can_at(List.get(&2, B.Tile, ts, _), ts, _, item))
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, j), Some{q}, ej) : M.Yes(can_at(_, ts, j, item))
          cb))),
    (%Equal.sym(Nat, at_of(b), j, xb) : M.Yes(hop(List.get(&2, B.Tile, ts, at_of(a)), List.get(&2, B.Tile, ts, _), ts, item, a, _, b))
      (%Equal.sym(Nat, at_of(a), i, xa) : M.Yes(hop(List.get(&2, B.Tile, ts, _), List.get(&2, B.Tile, ts, j), ts, item, a, j, b))
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, i), Some{p}, ei) : M.Yes(hop(_, List.get(&2, B.Tile, ts, j), ts, item, a, j, b))
          (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, j), Some{q}, ej) : M.Yes(hop(Some{p}, _, ts, item, a, j, b))
            h)))))

def side_hop(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +in: Game.Rot, +n: Nat, +j: Nat, +out: Game.Rot, +t: M.Yes(H.on_side(B.touching(p, q), out)),
  +sh: M.Yes(shallow(arrive(B.block_of(q), j, out, n))),
  +h: M.Yes((gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), q, item))) -> M.Yes(hopped(p, q, ts, item, Stop{i, in, n}, j, arrive(B.block_of(q), j, out, n))):
  +b = arrive(B.block_of(q), j, out, n)
  or_l(by_side(B.touching(p, q), p, q, ts, item, Stop{i, in, n}, j, b), by_link(B.link_way(ts, p), b) || by_stack(p, ts, j, b),
    (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, q), Some{out}, side_is(B.touching(p, q), out, t)) : M.Yes(by_side(_, p, q, ts, item, Stop{i, in, n}, j, b))
      M.joined(same_stop(b, b) && shallow(b), (gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), q, item),
        M.joined(same_stop(b, b), shallow(b), stop_same(b), sh), h)))

# From block i, on its side `out`, to block j.
def side_step(+ts: +List<B.Tile>, +item: M.Item, +i: Nat, +in: Game.Rot, +n: Nat, +j: Nat, +p: B.Tile, +q: B.Tile, +ei: At(ts, i, p), +ej: At(ts, j, q), +out: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(p, q), out)), +sh: M.Yes(shallow(arrive(B.block_of(q), j, out, n))), +ca: M.Yes(carries(ts, item, Stop{i, in, n})), +cb: M.Yes(can_at(Some{q}, ts, j, item)),
  +h: M.Yes((gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), q, item))) -> M.Yes(step(ts, item, Stop{i, in, n}, arrive(B.block_of(q), j, out, n))):
  step_known(ts, item, Stop{i, in, n}, arrive(B.block_of(q), j, out, n), i, j, p, q, ei, ej, {==}, at_arrive(B.block_of(q), j, out, n), ca, cb, side_hop(p, q, ts, item, i, in, n, j, out, t, sh, h))

# ---- Where a handed item lands ----

def landed(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, +t: B.Tile, +e: At(ts, k, t), +lane: Game.Rot, +s: Stop, +item: M.Item, +c: Nat,
  +q: {kinds(ts, fs, s) == H.slot(mark_of(B.block_of(t), ts, fs, k), lane) : H.Kinds}, +ok: M.Yes(okay(ts, fs, item, s, c))) -> M.Yes(H.lands(List.get(&2, H.Mark, marks(ts, fs), k), lane, item, c)):
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), k), Some{mark_of(B.block_of(t), ts, fs, k)}, mark_here(ts, fs, k, t, e)) : M.Yes(H.lands(_, lane, item, c))
  %q : M.Yes(H.land(_, item, c))
  okay_land(item, ts, fs, s, c, ok)

def cross_slot(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, d: Game.Rot) -> {kinds(ts, fs, Stop{k, d, 0n}) == H.slot(mark_of(B.Junction{}, ts, fs, k), d) : H.Kinds}:
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def met(d: Game.Rot, r: Game.Rot, -b: Bool, h: M.Yes(H.enters(M.meet(0n, d, r), False{}, b))) -> M.Yes(Bool.not(P.same_rot(d, B.back(r)))):
  match d r:
    case Game.East{} Game.East{}:
      h
    case Game.East{} Game.North{}:
      h
    case Game.East{} Game.West{}:
      h
    case Game.East{} Game.South{}:
      h
    case Game.North{} Game.East{}:
      h
    case Game.North{} Game.North{}:
      h
    case Game.North{} Game.West{}:
      h
    case Game.North{} Game.South{}:
      h
    case Game.West{} Game.East{}:
      h
    case Game.West{} Game.North{}:
      h
    case Game.West{} Game.West{}:
      h
    case Game.West{} Game.South{}:
      h
    case Game.South{} Game.East{}:
      h
    case Game.South{} Game.North{}:
      h
    case Game.South{} Game.West{}:
      h
    case Game.South{} Game.South{}:
      h

def met_side(d: Game.Rot, r: Game.Rot, b: Bool, h: M.Yes(H.enters(M.meet(0n, d, r), True{}, b))) -> M.Yes(P.same_rot(d, r) || (b && Bool.not(P.same_rot(d, B.back(r))))):
  match d r b:
    case Game.East{} Game.East{} True{}:
      h
    case Game.East{} Game.East{} False{}:
      h
    case Game.East{} Game.North{} True{}:
      h
    case Game.East{} Game.North{} False{}:
      h
    case Game.East{} Game.West{} True{}:
      h
    case Game.East{} Game.West{} False{}:
      h
    case Game.East{} Game.South{} True{}:
      h
    case Game.East{} Game.South{} False{}:
      h
    case Game.North{} Game.East{} True{}:
      h
    case Game.North{} Game.East{} False{}:
      h
    case Game.North{} Game.North{} True{}:
      h
    case Game.North{} Game.North{} False{}:
      h
    case Game.North{} Game.West{} True{}:
      h
    case Game.North{} Game.West{} False{}:
      h
    case Game.North{} Game.South{} True{}:
      h
    case Game.North{} Game.South{} False{}:
      h
    case Game.West{} Game.East{} True{}:
      h
    case Game.West{} Game.East{} False{}:
      h
    case Game.West{} Game.North{} True{}:
      h
    case Game.West{} Game.North{} False{}:
      h
    case Game.West{} Game.West{} True{}:
      h
    case Game.West{} Game.West{} False{}:
      h
    case Game.West{} Game.South{} True{}:
      h
    case Game.West{} Game.South{} False{}:
      h
    case Game.South{} Game.East{} True{}:
      h
    case Game.South{} Game.East{} False{}:
      h
    case Game.South{} Game.North{} True{}:
      h
    case Game.South{} Game.North{} False{}:
      h
    case Game.South{} Game.West{} True{}:
      h
    case Game.South{} Game.West{} False{}:
      h
    case Game.South{} Game.South{} True{}:
      h
    case Game.South{} Game.South{} False{}:
      h

def no_stack(b: B.Block, -x: Nat, -y: Nat, -rot: Game.Rot, -set: Maybe<&2, M.Item>, -to: Maybe<&2, Game.Link>, -ls: +List<Game.Link>, -ts: +List<B.Tile>, -on: +List<Bool>, -k: Nat, h: {B.stack_block(b) == False{} : Bool}) ->
    {full_part(True{}, ts, on, k, B.Tile{b, x, y, rot, set, to, ls}) == raw_part(ts, on, k, B.Tile{b, x, y, rot, set, to, ls}) : B.Part}:
  match b:
    case B.Plastanium{}:
      Empty.absurd({full_part(True{}, ts, on, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}) == raw_part(ts, on, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}) : B.Part}, M.clash(Equal.sym(Bool, True{}, False{}, h)))
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def plain_part(any: Bool, b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +h: {B.stack_block(b) == False{} : Bool}) ->
    {full_part(any, ts, on, k, B.Tile{b, x, y, rot, set, to, ls}) == raw_part(ts, on, k, B.Tile{b, x, y, rot, set, to, ls}) : B.Part}:
  match any:
    case False{}:
      {==}
    case True{}:
      no_stack(b, x, y, rot, set, to, ls, ts, on, k, h)

# What a call to spill asks for, once the block that is handed to is known.
def Spills(+p: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +part: Maybe<&2, B.Part>, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat) -> Data:
  M.Yes(H.spill(1n+p, site_parts(ts, on), marks(ts, fs), Some{k}, part, out, f, item, c))

def part_in(+p: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat,
  +e: At(ts, k, B.Tile{b, x, y, rot, set, to, ls}), +h: {B.stack_block(b) == False{} : Bool}, +g: Spills(p, ts, fs, on, k, Some{raw_part(ts, on, k, B.Tile{b, x, y, rot, set, to, ls})}, out, f, item, c)) ->
    Spills(p, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c):
  +t = {B.Tile{b, x, y, rot, set, to, ls} : B.Tile}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, site_parts(ts, on), k), Some{full_part(B.has_tray(ts), ts, on, k, t)}, part_here(ts, on, k, t, e)) : Spills(p, ts, fs, on, k, _, out, f, item, c)
  %Equal.sym(B.Part, full_part(B.has_tray(ts), ts, on, k, t), raw_part(ts, on, k, t), plain_part(B.has_tray(ts), b, x, y, rot, set, to, ls, ts, on, k, h)) : Spills(p, ts, fs, on, k, Some{_}, out, f, item, c)
  g

# The item arrives at the block, if the block takes and can carry it.
def Arrives(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, +t: B.Tile, +out: Game.Rot, +n: Nat, +f: B.From, +item: M.Item, +c: Nat) -> Type:
  M.Yes(takes(t, ts, out, B.belt_of(f), item) && (can(B.block_of(t), t, ts, k, item) && shallow(arrive(B.block_of(t), k, out, n)))) -> M.Yes(okay(ts, fs, item, arrive(B.block_of(t), k, out, n), c))

# From a sorter or gate at k it goes on.
def Onward(+p: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +t: B.Tile, +in: Game.Rot, +n: Nat, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat) -> Type:
  @kind:B.Valve -> Is(ts, Stop{k, in, 1n+n}) -> M.Yes(okay(ts, fs, item, Stop{k, in, 1n+n}, c)) -> M.Yes(gives(t, ts, k, in, out, item)) -> {False{} == B.is_belt(B.block_of(t)) : Bool} ->
    M.Yes(H.spill(p, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, t)), out), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, t)), out)), out, B.onward(Some{k}, kind, f), item, c))

def right_turn(+d: Game.Rot) -> M.Yes(turns(d, B.right(d))):
  or_l(P.same_rot(B.right(d), B.right(d)), P.same_rot(B.right(d), B.left(d)), H.same_rot_self(B.right(d)))

def left_turn(+d: Game.Rot) -> M.Yes(turns(d, B.left(d))):
  or_r(P.same_rot(B.left(d), B.right(d)), P.same_rot(B.left(d), B.left(d)), H.same_rot_self(B.left(d)))

def ways_sort(st: Bool, +d: Game.Rot, -a: Bool, -b: Bool, -c: Bool, fa: M.Yes(ahead_or(st, d, d)) -> M.Yes(a), fb: M.Yes(ahead_or(st, d, B.right(d))) -> M.Yes(b), fc: M.Yes(ahead_or(st, d, B.left(d))) -> M.Yes(c)) ->
    M.Yes(H.gate_ways(B.Sort{}, st, a, b, c)):
  match st:
    case True{}:
      fa(H.same_rot_self(d))
    case False{}:
      M.joined(b, c, fb(right_turn(d)), fc(left_turn(d)))

def ways_invert(st: Bool, +d: Game.Rot, -a: Bool, -b: Bool, -c: Bool, fa: M.Yes(ahead_or(st, d, d)) -> M.Yes(a), fb: M.Yes(ahead_or(st, d, B.right(d))) -> M.Yes(b), fc: M.Yes(ahead_or(st, d, B.left(d))) -> M.Yes(c)) ->
    M.Yes(H.gate_ways(B.Invert{}, st, a, b, c)):
  match st:
    case True{}:
      fa(H.same_rot_self(d))
    case False{}:
      M.joined(b, c, fb(right_turn(d)), fc(left_turn(d)))

def end_sort(st: Bool) -> M.Yes(H.gate_ways(B.Sort{}, st, True{}, True{}, True{})):
  match st:
    case True{}:
      {==}
    case False{}:
      {==}

def end_invert(st: Bool) -> M.Yes(H.gate_ways(B.Invert{}, st, True{}, True{}, True{})):
  match st:
    case True{}:
      {==}
    case False{}:
      {==}

def one_more(+q: Nat, +n: Nat, +h: M.Yes(Nat.is_le(Nat.add(q, n), 1n))) -> M.Yes(Nat.is_le(1n+n, 2n)):
  A.le_trans(n, Nat.add(q, n), 1n, A.le_add_l(q, n), h)

def sink_worth(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: Stop, +c: Nat, +iv: Is(ts, s), +v: M.Yes(void_at(List.get(&2, B.Tile, ts, at_of(s)))), +ok: M.Yes(okay(ts, fs, item, s, c))) -> M.Yes(H.raw(item) || Nat.is_le(1n, c)):
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      +r = has(reach(True{}, Nil{}, ts, M.Silicon{}), s)
      H.imp_get(r, Nat.is_le(1n, c), M.right(carries(ts, M.Silicon{}, s), H.imp(r, Nat.is_le(1n, c)), ok), reach_start(True{}, Nil{}, ts, M.Silicon{}, s, iv, v))

def and3(-a: Bool, -b: Bool, +x: M.Yes(a), +y: M.Yes(b)) -> M.Yes(a && (b && True{})):
  %Equal.sym(Bool, a, True{}, x) : M.Yes(_ && (b && True{}))
  %Equal.sym(Bool, b, True{}, y) : M.Yes(_ && True{})
  {==}

def and_true(-a: Bool, +x: M.Yes(a)) -> M.Yes(a && True{}):
  %Equal.sym(Bool, a, True{}, x) : M.Yes(_ && True{})
  {==}

def stack_part_in(any: Bool, +p: Nat, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
  +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +e: At(ts, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}), arr: Arrives(ts, fs, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, out, n, f, item, c)) ->
    Spills(p, ts, fs, on, k, Some{full_part(any, ts, on, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls})}, out, f, item, c):
  match any:
    case False{}:
      {==}
    case True{}:
      +t = {B.Tile{B.Plastanium{}, x, y, rot, set, to, ls} : B.Tile}
      +d = B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})
      +w = Bool.not(B.is_place(ahead_of(ts, t), B.index_of(f)))
      H.unless(B.loads(d) && w, H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, t, e, Game.East{}, body(k), item, c, {==},
        arr(and_true(can(B.Plastanium{}, t, ts, k, item), or_l(B.is_tray(ts, ahead_of(ts, t)), pushed(ts, ts, k), loads_face(ts, k, t, e, M.left(B.loads(d), w, h)))))))

def stack_block_in(+p: Nat, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
  +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +e: At(ts, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}), arr: Arrives(ts, fs, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, out, n, f, item, c)) ->
    Spills(p, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c):
  +t = {B.Tile{B.Plastanium{}, x, y, rot, set, to, ls} : B.Tile}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, site_parts(ts, on), k), Some{full_part(B.has_tray(ts), ts, on, k, t)}, part_here(ts, on, k, t, e)) : Spills(p, ts, fs, on, k, _, out, f, item, c)
  stack_part_in(B.has_tray(ts), p, n, ts, fs, on, k, x, y, rot, set, to, ls, out, f, item, c, e, arr)

def reach_block(b: B.Block, p: Nat, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
  +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +e: At(ts, k, B.Tile{b, x, y, rot, set, to, ls}), +lf: {False{} == B.link_of(f) : Bool}, +dn: M.Yes(Nat.is_le(Nat.add(p, n), 2n)),
  arr: Arrives(ts, fs, k, B.Tile{b, x, y, rot, set, to, ls}, out, n, f, item, c),
  ga: Onward(p, ts, fs, on, k, B.Tile{b, x, y, rot, set, to, ls}, out, n, out, f, item, c),
  gb: Onward(p, ts, fs, on, k, B.Tile{b, x, y, rot, set, to, ls}, out, n, B.right(out), f, item, c),
  gc: Onward(p, ts, fs, on, k, B.Tile{b, x, y, rot, set, to, ls}, out, n, B.left(out), f, item, c)) ->
    Spills(p, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c):
  match b p:
    case B.Smelter{} +p:
      part_in(p, ts, fs, on, k, B.Smelter{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, arr(and3(takes(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, h, {==})))))
    case B.Node{} +p:
      part_in(p, ts, fs, on, k, B.Node{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Conveyor{} +p:
      part_in(p, ts, fs, on, k, B.Conveyor{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, arr(and3(takes(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, met(out, rot, B.belt_of(f), h), {==})))))
    case B.Titanium{} +p:
      part_in(p, ts, fs, on, k, B.Titanium{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Titanium{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, arr(and3(takes(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, met(out, rot, B.belt_of(f), h), {==})))))
    case B.Armored{} +p:
      part_in(p, ts, fs, on, k, B.Armored{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Armored{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, arr(and3(takes(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, met_side(out, rot, B.belt_of(f), h), {==})))))
    case B.Plastanium{} +p:
      stack_block_in(p, n, ts, fs, on, k, x, y, rot, set, to, ls, out, f, item, c, e, arr)
    case B.Junction{} +p:
      part_in(p, ts, fs, on, k, B.Junction{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Junction{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), out, item, c), h => landed(ts, fs, k, B.Tile{B.Junction{}, x, y, rot, set, to, ls}, e, out, Stop{k, out, 0n}, item, c, cross_slot(ts, fs, k, out), arr(and3(takes(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, {==}, {==})))))
    case B.Bridge{} +p:
      part_in(p, ts, fs, on, k, B.Bridge{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, arr(and3(takes(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, (%Equal.sym(Bool, False{}, B.link_of(f), lf) : M.Yes(_ || B.not_ahead(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), out))
        h), {==})))))
    case B.Phase{} +p:
      part_in(p, ts, fs, on, k, B.Phase{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, arr(and3(takes(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, (%Equal.sym(Bool, False{}, B.link_of(f), lf) : M.Yes(_ || B.not_ahead(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), out))
        h), {==})))))
    case B.Sorter{} 0n:
      part_in(0n, ts, fs, on, k, B.Sorter{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, end_sort(B.straight(B.Sort{}, set, item)))
    case B.Sorter{} 1n++q:
      +sh = {one_more(q, n, dn) : M.Yes(Nat.is_le(1n+n, 2n))}
      +iv = {arrive_is(ts, k, B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, e, out, n, sh) : Is(ts, Stop{k, out, 1n+n})}
      +ok = {arr(sh) : M.Yes(okay(ts, fs, item, Stop{k, out, 1n+n}, c))}
      part_in(1n+q, ts, fs, on, k, B.Sorter{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, ways_sort(B.straight(B.Sort{}, set, item), out, H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), out), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), out)), out, B.onward(Some{k}, B.Sort{}, f), item, c), H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), B.right(out)), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), B.right(out))), B.right(out), B.onward(Some{k}, B.Sort{}, f), item, c), H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), B.left(out)), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), B.left(out))), B.left(out), B.onward(Some{k}, B.Sort{}, f), item, c), u => ga(B.Sort{})(iv)(ok)(u)({==}), u => gb(B.Sort{})(iv)(ok)(u)({==}), u => gc(B.Sort{})(iv)(ok)(u)({==})))
    case B.Inverted{} 0n:
      part_in(0n, ts, fs, on, k, B.Inverted{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, end_invert(B.straight(B.Invert{}, set, item)))
    case B.Inverted{} 1n++q:
      +sh = {one_more(q, n, dn) : M.Yes(Nat.is_le(1n+n, 2n))}
      +iv = {arrive_is(ts, k, B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, e, out, n, sh) : Is(ts, Stop{k, out, 1n+n})}
      +ok = {arr(sh) : M.Yes(okay(ts, fs, item, Stop{k, out, 1n+n}, c))}
      part_in(1n+q, ts, fs, on, k, B.Inverted{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, ways_invert(B.straight(B.Invert{}, set, item), out, H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), out), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), out)), out, B.onward(Some{k}, B.Invert{}, f), item, c), H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), B.right(out)), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), B.right(out))), B.right(out), B.onward(Some{k}, B.Invert{}, f), item, c), H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), B.left(out)), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), B.left(out))), B.left(out), B.onward(Some{k}, B.Invert{}, f), item, c), u => ga(B.Invert{})(iv)(ok)(u)({==}), u => gb(B.Invert{})(iv)(ok)(u)({==}), u => gc(B.Invert{})(iv)(ok)(u)({==})))
    case B.Router{} +p:
      part_in(p, ts, fs, on, k, B.Router{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Router{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Router{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, arr(and3(takes(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, {==}, {==})))))
    case B.Distributor{} +p:
      part_in(p, ts, fs, on, k, B.Distributor{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Distributor{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, arr(and3(takes(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, {==}, {==})))))
    case B.Overflow{} 0n:
      part_in(0n, ts, fs, on, k, B.Overflow{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Overflow{} 1n++q:
      +sh = {one_more(q, n, dn) : M.Yes(Nat.is_le(1n+n, 2n))}
      +iv = {arrive_is(ts, k, B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, e, out, n, sh) : Is(ts, Stop{k, out, 1n+n})}
      +ok = {arr(sh) : M.Yes(okay(ts, fs, item, Stop{k, out, 1n+n}, c))}
      part_in(1n+q, ts, fs, on, k, B.Overflow{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, three(H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), out), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), out)), out, B.onward(Some{k}, B.Over{}, f), item, c), H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), B.right(out)), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), B.right(out))), B.right(out), B.onward(Some{k}, B.Over{}, f), item, c), H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), B.left(out)), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), B.left(out))), B.left(out), B.onward(Some{k}, B.Over{}, f), item, c), ga(B.Over{})(iv)(ok)(or_l(P.same_rot(out, out), turns(out, out), H.same_rot_self(out)))({==}), gb(B.Over{})(iv)(ok)(or_r(P.same_rot(B.right(out), out), turns(out, B.right(out)), right_turn(out)))({==}), gc(B.Over{})(iv)(ok)(or_r(P.same_rot(B.left(out), out), turns(out, B.left(out)), left_turn(out)))({==})))
    case B.Underflow{} 0n:
      part_in(0n, ts, fs, on, k, B.Underflow{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Underflow{} 1n++q:
      +sh = {one_more(q, n, dn) : M.Yes(Nat.is_le(1n+n, 2n))}
      +iv = {arrive_is(ts, k, B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, e, out, n, sh) : Is(ts, Stop{k, out, 1n+n})}
      +ok = {arr(sh) : M.Yes(okay(ts, fs, item, Stop{k, out, 1n+n}, c))}
      part_in(1n+q, ts, fs, on, k, B.Underflow{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, three(H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), out), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), out)), out, B.onward(Some{k}, B.Under{}, f), item, c), H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), B.right(out)), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), B.right(out))), B.right(out), B.onward(Some{k}, B.Under{}, f), item, c), H.spill(1n+q, site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), B.left(out)), B.part_at(site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), B.left(out))), B.left(out), B.onward(Some{k}, B.Under{}, f), item, c), ga(B.Under{})(iv)(ok)(or_l(P.same_rot(out, out), turns(out, out), H.same_rot_self(out)))({==}), gb(B.Under{})(iv)(ok)(or_r(P.same_rot(B.right(out), out), turns(out, B.right(out)), right_turn(out)))({==}), gc(B.Under{})(iv)(ok)(or_r(P.same_rot(B.left(out), out), turns(out, B.left(out)), left_turn(out)))({==})))
    case B.Unloader{} +p:
      part_in(p, ts, fs, on, k, B.Unloader{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Driver{} +p:
      part_in(p, ts, fs, on, k, B.Driver{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Void{} +p:
      +ok = {arr({==}) : M.Yes(okay(ts, fs, item, body(k), c))}
      part_in(p, ts, fs, on, k, B.Void{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, M.joined(H.raw(item) || Nat.is_le(1n, c), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), sink_worth(item, ts, fs, body(k), c, arrive_is(ts, k, B.Tile{B.Void{}, x, y, rot, set, to, ls}, e, out, n, {==}), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{B.Tile{B.Void{}, x, y, rot, set, to, ls}}, e) : M.Yes(void_at(_))
          {==}), ok), landed(ts, fs, k, B.Tile{B.Void{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, ok)))

# ---- Following an item ----

def seek(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +k: Nat, +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +p: B.Tile, +out: Game.Rot, +so: M.Yes(H.touches(m, p, out)), -Z: Type,
  go: @q:B.Tile -> At(ts, k, q) -> M.Yes(H.on_side(B.touching(p, q), out)) -> Z) -> Z:
  match m:
    case None{}:
      Empty.absurd(Z, M.clash(so))
    case Some{+q}:
      go(q)(e)(so)

def reach_tile(t: B.Tile, p: Nat, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +e: At(ts, k, t), +lf: {False{} == B.link_of(f) : Bool}, +dn: M.Yes(Nat.is_le(Nat.add(p, n), 2n)),
  arr: Arrives(ts, fs, k, t, out, n, f, item, c), ga: Onward(p, ts, fs, on, k, t, out, n, out, f, item, c), gb: Onward(p, ts, fs, on, k, t, out, n, B.right(out), f, item, c), gc: Onward(p, ts, fs, on, k, t, out, n, B.left(out), f, item, c)) ->
    Spills(p, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      reach_block(b, p, n, ts, fs, on, k, x, y, rot, set, to, ls, out, f, item, c, e, lf, dn, arr, ga, gb, gc)

def near_side(+ts: +List<B.Tile>, +p: B.Tile, +d: Game.Rot) -> M.Yes(H.side_ok(B.pick4(B.four(B.near(ts, 0n, p)), d), d, ts, p)):
  H.four_ok(B.near(ts, 0n, p), d, ts, p, H.near_touches(ts, p))

# The step to a block that takes the item.
def step_in(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +in: Game.Rot, +n: Nat, +k: Nat, +q: B.Tile, +ek: At(ts, k, q), +out: Game.Rot, +t: M.Yes(H.on_side(B.touching(p, q), out)), +f: B.From, +item: M.Item, +c: Nat,
  +ia: Is(ts, Stop{i, in, n}), +ok: M.Yes(okay(ts, fs, item, Stop{i, in, n}, c)), +g: M.Yes(gives(p, ts, i, in, out, item)), +bf: {B.is_belt(B.block_of(p)) == B.belt_of(f) : Bool},
  +h: M.Yes(takes(q, ts, out, B.belt_of(f), item) && (can(B.block_of(q), q, ts, k, item) && shallow(arrive(B.block_of(q), k, out, n))))) -> M.Yes(okay(ts, fs, item, arrive(B.block_of(q), k, out, n), c)):
  +tk = takes(q, ts, out, B.belt_of(f), item)
  +cn = can(B.block_of(q), q, ts, k, item)
  +sw = shallow(arrive(B.block_of(q), k, out, n))
  +sh = {M.right(cn, sw, M.right(tk, cn && sw, h)) : M.Yes(sw)}
  okay_step(item, ts, fs, Stop{i, in, n}, arrive(B.block_of(q), k, out, n), c, ia, arrive_is(ts, k, q, ek, out, n, sh), ok,
    side_step(ts, item, i, in, n, k, p, q, ei, ek, out, t, sh, M.left(carries(ts, item, Stop{i, in, n}), came(ts, fs, item, Stop{i, in, n}, c), ok), M.left(cn, sw, M.right(tk, cn && sw, h)),
      or_l(gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item), draws(B.block_of(p), q, item),
        M.joined(gives(p, ts, i, in, out, item), takes(q, ts, out, B.is_belt(B.block_of(p)), item), g,
          (%Equal.sym(Bool, B.is_belt(B.block_of(p)), B.belt_of(f), bf) : M.Yes(takes(q, ts, out, _, item))
            M.left(tk, cn && sw, h))))))

def less_fuel(+p: Nat, +n: Nat, +h: M.Yes(Nat.is_le(Nat.add(1n+p, n), 3n))) -> M.Yes(Nat.is_le(Nat.add(p, 1n+n), 3n)):
  %Equal.sym(Nat, Nat.add(p, 1n+n), 1n+Nat.add(p, n), A.add_succ(p, n)) : M.Yes(Nat.is_le(_, 3n))
  h

def follow(fuel: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +in: Game.Rot, +n: Nat, to: Maybe<&2, Nat>, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat,
  +ia: Is(ts, Stop{i, in, n}), +ok: M.Yes(okay(ts, fs, item, Stop{i, in, n}, c)), +g: M.Yes(gives(p, ts, i, in, out, item)), +so: M.Yes(H.side_ok(to, out, ts, p)), +lf: {False{} == B.link_of(f) : Bool},
  +bf: {B.is_belt(B.block_of(p)) == B.belt_of(f) : Bool}, +dn: M.Yes(Nat.is_le(Nat.add(fuel, n), 3n))) ->
    M.Yes(H.spill(fuel, site_parts(ts, on), marks(ts, fs), to, B.part_at(site_parts(ts, on), to), out, f, item, c)):
  match fuel to:
    case 0n to:
      {==}
    case 1n+q None{}:
      {==}
    case 1n++q Some{+k}:
      seek(List.get(&2, B.Tile, ts, k), ts, k, {==}, p, out, so, Spills(q, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c),
        +t => +ek => +tc => reach_tile(t, q, n, ts, fs, on, k, out, f, item, c, ek, lf, dn, h => step_in(ts, fs, i, p, ei, in, n, k, t, ek, out, tc, f, item, c, ia, ok, g, bf, h),
          kind => +iv => +o => +gv => +bv => follow(q, ts, fs, on, k, t, ek, out, {1n+n : Nat}, B.pick4(B.four(B.near(ts, 0n, t)), out), out, B.onward(Some{k}, kind, f), item, c, iv, o, gv, near_side(ts, t, out), {==},
            Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), less_fuel(q, n, dn)),
          kind => +iv => +o => +gv => +bv => follow(q, ts, fs, on, k, t, ek, out, {1n+n : Nat}, B.pick4(B.four(B.near(ts, 0n, t)), B.right(out)), B.right(out), B.onward(Some{k}, kind, f), item, c, iv, o, gv, near_side(ts, t, B.right(out)), {==},
            Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), less_fuel(q, n, dn)),
          kind => +iv => +o => +gv => +bv => follow(q, ts, fs, on, k, t, ek, out, {1n+n : Nat}, B.pick4(B.four(B.near(ts, 0n, t)), B.left(out)), B.left(out), B.onward(Some{k}, kind, f), item, c, iv, o, gv, near_side(ts, t, B.left(out)), {==},
            Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), less_fuel(q, n, dn))))

# ---- What a block hands on ----

def flow_of(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: H.Kinds, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) -> Bool:
  H.flow(site_parts(ts, on), marks(ts, fs), k, to, dir, f)

def per_three(k: H.Kinds, -a: Bool, -b: Bool, -c: Bool, x: M.Yes(H.allow(k, M.Coal{})) -> M.Yes(a), y: M.Yes(H.allow(k, M.Sand{})) -> M.Yes(b), z: M.Yes(H.allow(k, M.Silicon{})) -> M.Yes(c)) -> M.Yes(H.per(k, a, b, c)):
  match k:
    case H.Kinds{+kc, +ks, +ki, st}:
      M.joined(H.imp(kc, a), H.imp(ks, b) && H.imp(ki, c), H.imp_fn(kc, a, x), M.joined(H.imp(ks, b), H.imp(ki, c), H.imp_fn(ks, b, y), H.imp_fn(ki, c, z)))

def per_all(k: H.Kinds, -a: Bool, -b: Bool, -c: Bool, +x: M.Yes(a), +y: M.Yes(b), +z: M.Yes(c)) -> M.Yes(H.per(k, a, b, c)):
  per_three(k, a, b, c, u => x, u => y, u => z)

def gives_kinds(+k: H.Kinds, +t: B.Tile, +ts: +List<B.Tile>, +i: Nat, +in: Game.Rot, +out: Game.Rot) -> Bool:
  H.per(k, gives(t, ts, i, in, out, M.Coal{}), gives(t, ts, i, in, out, M.Sand{}), gives(t, ts, i, in, out, M.Silicon{}))

def flows(+k: H.Kinds, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +in: Game.Rot, +to: Maybe<&2, Nat>, +out: Game.Rot, +f: B.From, +ia: Is(ts, Stop{i, in, 0n}), +fk: M.Yes(fine(k, ts, fs, Stop{i, in, 0n})),
  +g: M.Yes(gives_kinds(k, p, ts, i, in, out)), +so: M.Yes(H.side_ok(to, out, ts, p)), +lf: {False{} == B.link_of(f) : Bool}, +bf: {B.is_belt(B.block_of(p)) == B.belt_of(f) : Bool}) -> M.Yes(flow_of(ts, fs, on, k, to, out, f)):
  +s = {Stop{i, in, 0n} : Stop}
  +P = site_parts(ts, on)
  +S = marks(ts, fs)
  +oc = okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{}))
  +os = okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{}))
  +oi = okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{}))
  +gc = gives(p, ts, i, in, out, M.Coal{})
  +gs = gives(p, ts, i, in, out, M.Sand{})
  +gi = gives(p, ts, i, in, out, M.Silicon{})
  per_three(k, H.flow1(P, S, k, to, out, f, M.Coal{}), H.flow1(P, S, k, to, out, f, M.Sand{}), H.flow1(P, S, k, to, out, f, M.Silicon{}),
    +a => follow(3n, ts, fs, on, i, p, ei, in, 0n, to, out, f, M.Coal{}, H.worth(k, M.Coal{}), ia, H.per_get(k, M.Coal{}, oc, os, oi, fk, a), H.per_get(k, M.Coal{}, gc, gs, gi, g, a), so, lf, bf, {==}),
    +a => follow(3n, ts, fs, on, i, p, ei, in, 0n, to, out, f, M.Sand{}, H.worth(k, M.Sand{}), ia, H.per_get(k, M.Sand{}, oc, os, oi, fk, a), H.per_get(k, M.Sand{}, gc, gs, gi, g, a), so, lf, bf, {==}),
    +a => follow(3n, ts, fs, on, i, p, ei, in, 0n, to, out, f, M.Silicon{}, H.worth(k, M.Silicon{}), ia, H.per_get(k, M.Silicon{}, oc, os, oi, fk, a), H.per_get(k, M.Silicon{}, gc, gs, gi, g, a), so, lf, bf, {==}))

def gives_open(+k: H.Kinds, +t: B.Tile, +ts: +List<B.Tile>, +i: Nat, +open: B.Sides) -> Bool:
  H.imp(B.bit(open, Game.East{}), gives_kinds(k, t, ts, i, Game.East{}, Game.East{})) && (H.imp(B.bit(open, Game.North{}), gives_kinds(k, t, ts, i, Game.East{}, Game.North{})) &&
    (H.imp(B.bit(open, Game.West{}), gives_kinds(k, t, ts, i, Game.East{}, Game.West{})) && H.imp(B.bit(open, Game.South{}), gives_kinds(k, t, ts, i, Game.East{}, Game.South{}))))

def open_pick(d: Game.Rot, -k: H.Kinds, -t: B.Tile, -ts: +List<B.Tile>, -i: Nat, -open: B.Sides, +a: M.Yes(H.imp(B.bit(open, Game.East{}), gives_kinds(k, t, ts, i, Game.East{}, Game.East{}))), +b: M.Yes(H.imp(B.bit(open, Game.North{}), gives_kinds(k, t, ts, i, Game.East{}, Game.North{}))),
  +c: M.Yes(H.imp(B.bit(open, Game.West{}), gives_kinds(k, t, ts, i, Game.East{}, Game.West{}))), +e: M.Yes(H.imp(B.bit(open, Game.South{}), gives_kinds(k, t, ts, i, Game.East{}, Game.South{})))) -> M.Yes(H.imp(B.bit(open, d), gives_kinds(k, t, ts, i, Game.East{}, d))):
  match d:
    case Game.East{}:
      a
    case Game.North{}:
      b
    case Game.West{}:
      c
    case Game.South{}:
      e

def open_at(+k: H.Kinds, +t: B.Tile, +ts: +List<B.Tile>, +i: Nat, +open: B.Sides, d: Game.Rot, +h: M.Yes(gives_open(k, t, ts, i, open))) -> M.Yes(H.imp(B.bit(open, d), gives_kinds(k, t, ts, i, Game.East{}, d))):
  +a = H.imp(B.bit(open, Game.East{}), gives_kinds(k, t, ts, i, Game.East{}, Game.East{}))
  +b = H.imp(B.bit(open, Game.North{}), gives_kinds(k, t, ts, i, Game.East{}, Game.North{}))
  +c = H.imp(B.bit(open, Game.West{}), gives_kinds(k, t, ts, i, Game.East{}, Game.West{}))
  +e = H.imp(B.bit(open, Game.South{}), gives_kinds(k, t, ts, i, Game.East{}, Game.South{}))
  open_pick(d, k, t, ts, i, open, M.left(a, b && (c && e), h), M.left(b, c && e, M.right(a, b && (c && e), h)), M.left(c, e, M.right(b, c && e, M.right(a, b && (c && e), h))), M.right(c, e, M.right(b, c && e, M.right(a, b && (c && e), h))))

def arounds(ways: +List<B.Way>, +k: H.Kinds, +open: B.Sides, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +f: B.From, +ia: Is(ts, body(i)), +fk: M.Yes(fine(k, ts, fs, body(i))),
  +g: M.Yes(gives_open(k, p, ts, i, open)), +be: M.Yes(H.beside(ways, ts, p)), +lf: {False{} == B.link_of(f) : Bool}, +bf: {B.is_belt(B.block_of(p)) == B.belt_of(f) : Bool}) ->
    M.Yes(H.around(ways, open, site_parts(ts, on), marks(ts, fs), k, f)):
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +rest}:
      +tc = H.touches(List.get(&2, B.Tile, ts, to), p, dir)
      M.joined(H.imp(B.bit(open, dir), flow_of(ts, fs, on, k, Some{to}, dir, f)), H.around(rest, open, site_parts(ts, on), marks(ts, fs), k, f),
        H.imp_fn(B.bit(open, dir), flow_of(ts, fs, on, k, Some{to}, dir, f), h => flows(k, ts, fs, on, i, p, ei, Game.East{}, Some{to}, dir, f, ia, fk, H.imp_get(B.bit(open, dir), gives_kinds(k, p, ts, i, Game.East{}, dir), open_at(k, p, ts, i, open, dir, g), h),
          M.left(tc, H.beside(rest, ts, p), be), lf, bf)),
        arounds(rest, k, open, ts, fs, on, i, p, ei, f, ia, fk, g, M.right(tc, H.beside(rest, ts, p), be), lf, bf))

def four_and(-a: Bool, -b: Bool, -c: Bool, -d: Bool, +x: M.Yes(a), +y: M.Yes(b), +z: M.Yes(c), +w: M.Yes(d)) -> M.Yes(a && (b && (c && d))):
  %Equal.sym(Bool, a, True{}, x) : M.Yes(_ && (b && (c && d)))
  three(b, c, d, y, z, w)

# ---- Links ----

# Where find looks, there it stands.
def Spotted(+ts: +List<B.Tile>, m: Maybe<&2, B.Spot>) -> Data:
  match m:
    case None{}:
      Unit
    case Some{B.Spot{k, t}}:
      At(ts, k, t)

def spot_hit(yes: Bool, +ts: +List<B.Tile>, +k: Nat, +t: B.Tile, -rest: Unit -> Maybe<&2, B.Spot>, +a: At(ts, k, t), +b: Spotted(ts, rest(Unit{}))) -> Spotted(ts, B.hit(yes, k, t, rest)):
  match yes:
    case True{}:
      a
    case False{}:
      b

def spotted(qs: +List<B.Tile>, +k: Nat, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +e: {H.skip(k, ts) == qs : +List<B.Tile>}) -> Spotted(ts, B.find(qs, k, x, y)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      spot_hit(B.covers(t, x, y), ts, k, t, u => B.find(r, 1n+k, x, y),
        Equal.trans(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), H.head_of(H.skip(k, ts)), Some{t}, H.skip_head(k, ts), Equal.cong(+List<B.Tile>, Maybe<&2, B.Tile>, H.head_of, H.skip(k, ts), t <> r, e)),
        spotted(r, {1n+k : Nat}, ts, x, y, Equal.trans(+List<B.Tile>, H.skip(1n+k, ts), H.tail_of(H.skip(k, ts)), r, H.skip_tail(k, ts), Equal.cong(+List<B.Tile>, +List<B.Tile>, H.tail_of, H.skip(k, ts), t <> r, e))))

def way_get(m: Maybe<&2, B.Way>) -> B.Way:
  match m:
    case None{}:
      B.Way{0n, Game.East{}}
    case Some{w}:
      w

def way_index(w: B.Way) -> Nat:
  match w:
    case B.Way{k, d}:
      k

def no_way_some(-w: B.Way, e: {None{} == Some{w} : Maybe<&2, B.Way>}) -> Empty:
  M.clash(Equal.sym(Bool, True{}, False{}, Equal.cong(Maybe<&2, B.Way>, Bool, m => no_way(m), None{}, Some{w}, e)))

def Linked(+ts: +List<B.Tile>, +j: Nat) -> Data:
  M.Yes(span_at(List.get(&2, B.Tile, ts, j)))

def span_of(a: B.Block, b: B.Block, h: M.Yes(B.same_span(a, b))) -> M.Yes(is_span(b)):
  match a b:
    case B.Smelter{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Bridge{}:
      {==}
    case B.Smelter{} B.Phase{}:
      {==}
    case B.Smelter{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Smelter{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Bridge{}:
      {==}
    case B.Node{} B.Phase{}:
      {==}
    case B.Node{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Bridge{}:
      {==}
    case B.Conveyor{} B.Phase{}:
      {==}
    case B.Conveyor{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Bridge{}:
      {==}
    case B.Titanium{} B.Phase{}:
      {==}
    case B.Titanium{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Bridge{}:
      {==}
    case B.Armored{} B.Phase{}:
      {==}
    case B.Armored{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Bridge{}:
      {==}
    case B.Plastanium{} B.Phase{}:
      {==}
    case B.Plastanium{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Bridge{}:
      {==}
    case B.Junction{} B.Phase{}:
      {==}
    case B.Junction{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Bridge{}:
      {==}
    case B.Bridge{} B.Phase{}:
      {==}
    case B.Bridge{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Bridge{}:
      {==}
    case B.Phase{} B.Phase{}:
      {==}
    case B.Phase{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Bridge{}:
      {==}
    case B.Sorter{} B.Phase{}:
      {==}
    case B.Sorter{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Bridge{}:
      {==}
    case B.Inverted{} B.Phase{}:
      {==}
    case B.Inverted{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Bridge{}:
      {==}
    case B.Router{} B.Phase{}:
      {==}
    case B.Router{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Bridge{}:
      {==}
    case B.Distributor{} B.Phase{}:
      {==}
    case B.Distributor{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Bridge{}:
      {==}
    case B.Overflow{} B.Phase{}:
      {==}
    case B.Overflow{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Bridge{}:
      {==}
    case B.Underflow{} B.Phase{}:
      {==}
    case B.Underflow{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Bridge{}:
      {==}
    case B.Unloader{} B.Phase{}:
      {==}
    case B.Unloader{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Bridge{}:
      {==}
    case B.Driver{} B.Phase{}:
      {==}
    case B.Driver{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Bridge{}:
      {==}
    case B.Void{} B.Phase{}:
      {==}
    case B.Void{} B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def way_to(yes: Bool, +w: B.Way, +j: Nat, +d: Game.Rot, +e: {B.way_or(yes, w) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> M.Yes(yes) & {w == B.Way{j, d} : B.Way}:
  match yes:
    case True{}:
      ({==}, Equal.cong(Maybe<&2, B.Way>, B.Way, m => way_get(m), Some{w}, Some{B.Way{j, d}}, e))
    case False{}:
      Empty.absurd(M.Yes(False{}) & {w == B.Way{j, d} : B.Way}, no_way_some(B.Way{j, d}, e))

def way_yes(yes: Bool, -w: B.Way, -j: Nat, -d: Game.Rot, +e: {B.way_or(yes, w) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> M.Yes(yes):
  match yes:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), no_way_some(B.Way{j, d}, e))

def link_end(+ts: +List<B.Tile>, +k: Nat, +j: Nat, +qb: B.Block, +same: Bool, -more: Bool, +dir: Game.Rot, +d: Game.Rot, +sp: Linked(ts, k), h: M.Yes(same && more) & {B.Way{k, dir} == B.Way{j, d} : B.Way}) -> Linked(ts, j):
  (a, e) = h
  %Equal.cong(B.Way, Nat, way_index, B.Way{k, dir}, B.Way{j, d}, e) : Linked(ts, _)
  sp

def link_spot(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +j: Nat, +d: Game.Rot, +sp: Spotted(ts, s), +e: {B.link_hit(s, b, x, y, tx, ty) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Linked(ts, j):
  match s:
    case None{}:
      Empty.absurd(Linked(ts, j), no_way_some(B.Way{j, d}, e))
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}}}:
      +more = Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qt, x, y))))))
      +dir = B.link_dir(x, y, tx, ty)
      link_end(ts, k, j, qb, B.same_span(b, qb), more, dir, d,
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{B.Tile{qb, qx, qy, qr, qi, qt, ql}}, sp) : M.Yes(span_at(_))
          span_of(b, qb, M.left(B.same_span(b, qb), more, way_yes(B.same_span(b, qb) && more, B.Way{k, dir}, j, d, e)))),
        way_to(B.same_span(b, qb) && more, B.Way{k, dir}, j, d, e))

def link_target(+ts: +List<B.Tile>, t: B.Tile, +j: Nat, +d: Game.Rot, +e: {B.link_way(ts, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Linked(ts, j):
  match t:
    case B.Tile{b, x, y, rot, item, None{}, links}:
      Empty.absurd(Linked(ts, j), no_way_some(B.Way{j, d}, e))
    case B.Tile{+b, +x, +y, rot, item, Some{Game.Link{+tx, +ty}}, links}:
      link_spot(B.find(ts, 0n, tx, ty), ts, b, x, y, tx, ty, j, d, spotted(ts, 0n, ts, tx, ty, {==}), e)

# ---- Along a link ----

def link_block(b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat,
  +e: At(ts, k, B.Tile{b, x, y, rot, set, to, ls}), +sp: M.Yes(is_span(b)), +ok: M.Yes(okay(ts, fs, item, body(k), c))) -> Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c):
  match b:
    case B.Smelter{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Node{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Conveyor{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Titanium{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Armored{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Plastanium{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Junction{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Sorter{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Inverted{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Router{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Distributor{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Overflow{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Underflow{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Unloader{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Driver{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Void{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Bridge{}:
      part_in(2n, ts, fs, on, k, B.Bridge{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, or_r(Bool.not(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls})}, out, f, item)), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c),
        landed(ts, fs, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, ok)))
    case B.Phase{}:
      part_in(2n, ts, fs, on, k, B.Phase{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, or_r(Bool.not(H.admits(Some{raw_part(ts, on, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls})}, out, f, item)), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c),
        landed(ts, fs, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, Game.East{}, body(k), item, c, {==}, ok)))

def span_is(b: B.Block, +ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: At(ts, k, B.Tile{b, x, y, rot, set, to, ls}), +sp: M.Yes(is_span(b))) -> Is(ts, body(k)):
  match b:
    case B.Smelter{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Node{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Conveyor{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Titanium{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Armored{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Plastanium{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Junction{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Sorter{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Inverted{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Router{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Distributor{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Overflow{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Underflow{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Unloader{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Driver{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Void{}:
      Empty.absurd(Is(ts, body(k)), M.clash(sp))
    case B.Bridge{}:
      arrive_is(ts, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==})
    case B.Phase{}:
      arrive_is(ts, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==})

def span_can(b: B.Block, -q: B.Tile, -ts: +List<B.Tile>, -k: Nat, -item: M.Item, +sp: M.Yes(is_span(b))) -> M.Yes(can(b, q, ts, k, item)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Unloader{}:
      Empty.absurd(M.Yes(can(B.Unloader{}, q, ts, k, item)), M.clash(sp))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(can(B.Plastanium{}, q, ts, k, item)), M.clash(sp))

def link_tile(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +k: Nat, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +w: {B.link_way(ts, p) == Some{B.Way{k, out}} : Maybe<&2, B.Way>},
  +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +sp: M.Yes(span_at(m)), +ia: Is(ts, body(i)), +ok: M.Yes(okay(ts, fs, item, body(i), c))) -> Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c):
  match m:
    case None{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case Some{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}}:
      +q = {B.Tile{b, x, y, rot, set, to, ls} : B.Tile}
      link_block(b, ts, fs, on, k, x, y, rot, set, to, ls, out, f, item, c, e, sp,
        okay_step(item, ts, fs, body(i), body(k), c, ia, span_is(b, ts, k, x, y, rot, set, to, ls, e, sp), ok,
          step_known(ts, item, body(i), body(k), i, k, p, q, ei, e, {==}, {==}, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), span_can(b, q, ts, k, item, sp),
            or_r(by_side(B.touching(p, q), p, q, ts, item, body(i), k, body(k)), by_link(B.link_way(ts, p), body(k)) || by_stack(p, ts, k, body(k)),
              or_l(by_link(B.link_way(ts, p), body(k)), by_stack(p, ts, k, body(k)),
                (%Equal.sym(Maybe<&2, B.Way>, B.link_way(ts, p), Some{B.Way{k, out}}, w) : M.Yes(by_link(_, body(k)))
                  stop_same(body(k))))))))

def link_spill(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +k: Nat, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +w: {B.link_way(ts, p) == Some{B.Way{k, out}} : Maybe<&2, B.Way>},
  +ia: Is(ts, body(i)), +ok: M.Yes(okay(ts, fs, item, body(i), c))) -> Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), out, f, item, c):
  link_tile(List.get(&2, B.Tile, ts, k), ts, fs, on, i, p, ei, k, out, f, item, c, w, {==}, link_target(ts, p, k, out, w), ia, ok)

def link_flow(+k: H.Kinds, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +to: Nat, +out: Game.Rot, +f: B.From, +ia: Is(ts, body(i)), +fk: M.Yes(fine(k, ts, fs, body(i))),
  +w: {B.link_way(ts, p) == Some{B.Way{to, out}} : Maybe<&2, B.Way>}) -> M.Yes(flow_of(ts, fs, on, k, Some{to}, out, f)):
  +s = {body(i) : Stop}
  +P = site_parts(ts, on)
  +S = marks(ts, fs)
  +oc = okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{}))
  +os = okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{}))
  +oi = okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{}))
  per_three(k, H.flow1(P, S, k, Some{to}, out, f, M.Coal{}), H.flow1(P, S, k, Some{to}, out, f, M.Sand{}), H.flow1(P, S, k, Some{to}, out, f, M.Silicon{}),
    +a => link_spill(ts, fs, on, i, p, ei, to, out, f, M.Coal{}, H.worth(k, M.Coal{}), w, ia, H.per_get(k, M.Coal{}, oc, os, oi, fk, a)),
    +a => link_spill(ts, fs, on, i, p, ei, to, out, f, M.Sand{}, H.worth(k, M.Sand{}), w, ia, H.per_get(k, M.Sand{}, oc, os, oi, fk, a)),
    +a => link_spill(ts, fs, on, i, p, ei, to, out, f, M.Silicon{}, H.worth(k, M.Silicon{}), w, ia, H.per_get(k, M.Silicon{}, oc, os, oi, fk, a)))

# ---- A whole stack ----

def place_same(k: Maybe<&2, Nat>, +j: Nat, +e: {k == Some{j} : Maybe<&2, Nat>}) -> M.Yes(B.is_place(k, j)):
  %Equal.sym(Maybe<&2, Nat>, k, Some{j}, e) : M.Yes(B.is_place(_, j))
  nat_same(j)

def faces_some(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +j: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+q}:
      B.stack_block(B.block_of(q)) && B.is_place(ahead_of(ts, q), j)

# A plastanium conveyor at i that faces j is among those that face j.
def pushed_here(qs: +List<B.Tile>, i: Nat, +ts: +List<B.Tile>, +j: Nat, +p: B.Tile, +e: At(qs, i, p), +h: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), j))) -> M.Yes(pushed(qs, ts, j)):
  match qs i:
    case Nil{} 0n:
      Empty.absurd(M.Yes(False{}), no_some(p, e))
    case Nil{} 1n+k:
      Empty.absurd(M.Yes(False{}), no_some(p, e))
    case Con{+q, +r} 0n:
      or_l(B.stack_block(B.block_of(q)) && B.is_place(ahead_of(ts, q), j), pushed(r, ts, j),
        (%Equal.sym(Maybe<&2, B.Tile>, Some{q}, Some{p}, e) : M.Yes(faces_some(_, ts, j))
          h))
    case Con{+q, +r} 1n+k:
      or_r(B.stack_block(B.block_of(q)) && B.is_place(ahead_of(ts, q), j), pushed(r, ts, j), pushed_here(r, k, ts, j, p, e, h))

def can_pushed(b: B.Block, +t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +item: M.Item, +h: M.Yes(pushed(ts, ts, k))) -> M.Yes(can(b, t, ts, k, item)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Unloader{}:
      or_r(H.lets(B.set_of(t), item), pushed(ts, ts, k), h)
    case B.Plastanium{}:
      or_r(B.is_tray(ts, ahead_of(ts, t)), pushed(ts, ts, k), h)

def free_land(item: M.Item, +c: Nat) -> M.Yes(H.land(H.main_of(any_mark()), item, c)):
  match item:
    case M.Coal{}:
      A.zero_le(c)
    case M.Sand{}:
      A.zero_le(c)
    case M.Silicon{}:
      A.zero_le(c)

def stack_step(+ts: +List<B.Tile>, +item: M.Item, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +k: Nat, +q: B.Tile, +ek: At(ts, k, q), +ca: M.Yes(carries(ts, item, body(i))), +h: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), k))) -> M.Yes(step(ts, item, body(i), body(k))):
  step_known(ts, item, body(i), body(k), i, k, p, q, ei, ek, {==}, {==}, ca, can_pushed(B.block_of(q), q, ts, k, item, pushed_here(ts, i, ts, k, p, ei, h)),
    or_r(by_side(B.touching(p, q), p, q, ts, item, body(i), k, body(k)), by_link(B.link_way(ts, p), body(k)) || by_stack(p, ts, k, body(k)),
      or_r(by_link(B.link_way(ts, p), body(k)), by_stack(p, ts, k, body(k)),
        M.joined(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), k), same_stop(body(k), body(k)), h, stop_same(body(k))))))

def shunt_block(b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +item: M.Item, +c: Nat, +ek: At(ts, k, B.Tile{b, x, y, rot, set, to, ls}),
  +h: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), k)), +ia: Is(ts, body(i)), +ok: M.Yes(okay(ts, fs, item, body(i), c))) -> M.Yes(H.land(H.main_of(mark_of(b, ts, fs, k)), item, c)):
  match b:
    case B.Smelter{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Node{}:
      free_land(item, c)
    case B.Conveyor{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Titanium{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Armored{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Plastanium{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Junction{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Bridge{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Phase{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Sorter{}:
      free_land(item, c)
    case B.Inverted{}:
      free_land(item, c)
    case B.Router{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Router{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Router{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Distributor{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Overflow{}:
      free_land(item, c)
    case B.Underflow{}:
      free_land(item, c)
    case B.Unloader{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))
    case B.Driver{}:
      free_land(item, c)
    case B.Void{}:
      okay_land(item, ts, fs, body(k), c, okay_step(item, ts, fs, body(i), body(k), c, ia, arrive_is(ts, k, B.Tile{B.Void{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Void{}, x, y, rot, set, to, ls}, ek, M.left(carries(ts, item, body(i)), came(ts, fs, item, body(i), c), ok), h)))

def shunt_tile(q: B.Tile, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +k: Nat, +item: M.Item, +c: Nat, +ek: At(ts, k, q),
  +h: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), k)), +ia: Is(ts, body(i)), +ok: M.Yes(okay(ts, fs, item, body(i), c))) -> M.Yes(H.land(H.main_of(mark_of(B.block_of(q), ts, fs, k)), item, c)):
  match q:
    case B.Tile{b, x, y, rot, set, to, ls}:
      shunt_block(b, ts, fs, i, p, ei, k, x, y, rot, set, to, ls, item, c, ek, h, ia, ok)

def shunts(front: Maybe<&2, Nat>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +p: B.Tile, +ei: At(ts, i, p), +sb: M.Yes(B.stack_block(B.block_of(p))), +ia: Is(ts, body(i)), +w: {ahead_of(ts, p) == front : Maybe<&2, Nat>}, +so: M.Yes(H.side_ok(front, B.rot_of(p), ts, p))) ->
    M.Yes(H.shunt(kinds(ts, fs, body(i)), H.mark_at(marks(ts, fs), front))):
  match front:
    case None{}:
      {==}
    case Some{+k}:
      +s = {body(i) : Stop}
      +K = kinds(ts, fs, s)
      +h = {M.joined(B.stack_block(B.block_of(p)), B.is_place(ahead_of(ts, p), k), sb, place_same(ahead_of(ts, p), k, w)) : M.Yes(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), k))}
      seek(List.get(&2, B.Tile, ts, k), ts, k, {==}, p, B.rot_of(p), so, M.Yes(H.shunt(K, List.get(&2, H.Mark, marks(ts, fs), k))),
        +q => +ek => tc => (%Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), k), Some{mark_of(B.block_of(q), ts, fs, k)}, mark_here(ts, fs, k, q, ek)) : M.Yes(H.shunt(K, _))
          per_three(K, H.land(H.main_of(mark_of(B.block_of(q), ts, fs, k)), M.Coal{}, H.worth(K, M.Coal{})), H.land(H.main_of(mark_of(B.block_of(q), ts, fs, k)), M.Sand{}, H.worth(K, M.Sand{})),
            H.land(H.main_of(mark_of(B.block_of(q), ts, fs, k)), M.Silicon{}, H.worth(K, M.Silicon{})),
            a => shunt_tile(q, ts, fs, i, p, ei, k, M.Coal{}, H.worth(K, M.Coal{}), ek, h, ia, marked_okay(M.Coal{}, ts, fs, s, a)),
            a => shunt_tile(q, ts, fs, i, p, ei, k, M.Sand{}, H.worth(K, M.Sand{}), ek, h, ia, marked_okay(M.Sand{}, ts, fs, s, a)),
            a => shunt_tile(q, ts, fs, i, p, ei, k, M.Silicon{}, H.worth(K, M.Silicon{}), ek, h, ia, marked_okay(M.Silicon{}, ts, fs, s, a)))))

# ---- Each block hands on only to its marks ----

def Sends(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +part: B.Part, +m: H.Mark) -> Data:
  M.Yes(H.sends(site_parts(ts, on), marks(ts, fs), i, part, m))

def give_all(+k: H.Kinds, +p: B.Tile, +ts: +List<B.Tile>, +i: Nat, +a: M.Yes(gives_kinds(k, p, ts, i, Game.East{}, Game.East{})), +b: M.Yes(gives_kinds(k, p, ts, i, Game.East{}, Game.North{})), +c: M.Yes(gives_kinds(k, p, ts, i, Game.East{}, Game.West{})),
  +d: M.Yes(gives_kinds(k, p, ts, i, Game.East{}, Game.South{}))) -> M.Yes(gives_open(k, p, ts, i, B.all_sides())):
  four_and(gives_kinds(k, p, ts, i, Game.East{}, Game.East{}), gives_kinds(k, p, ts, i, Game.East{}, Game.North{}), gives_kinds(k, p, ts, i, Game.East{}, Game.West{}), gives_kinds(k, p, ts, i, Game.East{}, Game.South{}), a, b, c, d)

def per_yes(k: H.Kinds) -> M.Yes(H.per(k, True{}, True{}, True{})):
  per_all(k, True{}, True{}, True{}, {==}, {==}, {==})

def per_last(k: Bool) -> M.Yes(H.imp(k, True{})):
  H.imp_mk(k, True{}, {==})

def span_gives(+k: H.Kinds, +way: Bool, +open: Bool, +w: M.Yes(way)) -> M.Yes(H.imp(open, H.per(k, way && open, way && open, way && open))):
  H.imp_fn(open, H.per(k, way && open, way && open, way && open), +h => per_all(k, way && open, way && open, way && open, M.joined(way, open, w, h), M.joined(way, open, w, h), M.joined(way, open, w, h)))

def no_way_at(+ts: +List<B.Tile>, +p: B.Tile, +e: {B.link_way(ts, p) == None{} : Maybe<&2, B.Way>}) -> M.Yes(no_way(B.link_way(ts, p))):
  %Equal.sym(Maybe<&2, B.Way>, B.link_way(ts, p), None{}, e) : M.Yes(no_way(_))
  {==}

def sends_bridge(w: Maybe<&2, B.Way>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +pw: Bool, +e: At(ts, i, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), +ew: {B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}) == w : Maybe<&2, B.Way>}) ->
    Sends(ts, fs, on, i, B.Span{False{}, pw, w, B.open_sides(ts, i), B.near(ts, 0n, B.Tile{B.Bridge{}, x, y, rot, set, to, ls})}, same_all(kinds(ts, fs, body(i)))):
  match w:
    case None{}:
      +p = {B.Tile{B.Bridge{}, x, y, rot, set, to, ls} : B.Tile}
      +k = kinds(ts, fs, body(i))
      +nw = {no_way_at(ts, p, ew) : M.Yes(no_way(B.link_way(ts, p)))}
      +op = B.open_sides(ts, i)
      arounds(B.near(ts, 0n, p), k, op, ts, fs, on, i, p, e, B.plain(i), arrive_is(ts, i, p, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)),
        four_and(H.imp(B.bit(op, Game.East{}), gives_kinds(k, p, ts, i, Game.East{}, Game.East{})), H.imp(B.bit(op, Game.North{}), gives_kinds(k, p, ts, i, Game.East{}, Game.North{})), H.imp(B.bit(op, Game.West{}), gives_kinds(k, p, ts, i, Game.East{}, Game.West{})), H.imp(B.bit(op, Game.South{}), gives_kinds(k, p, ts, i, Game.East{}, Game.South{})),
          span_gives(k, no_way(B.link_way(ts, p)), B.bit(op, Game.East{}), nw), span_gives(k, no_way(B.link_way(ts, p)), B.bit(op, Game.North{}), nw), span_gives(k, no_way(B.link_way(ts, p)), B.bit(op, Game.West{}), nw), span_gives(k, no_way(B.link_way(ts, p)), B.bit(op, Game.South{}), nw)),
        H.near_touches(ts, p), {==}, {==})
    case Some{B.Way{+j, +d}}:
      link_flow(kinds(ts, fs, body(i)), ts, fs, on, i, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, j, d, B.linked(i), arrive_is(ts, i, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)), ew)

def sends_phase(w: Maybe<&2, B.Way>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +pw: Bool, +e: At(ts, i, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), +ew: {B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}) == w : Maybe<&2, B.Way>}) ->
    Sends(ts, fs, on, i, B.Span{True{}, pw, w, B.open_sides(ts, i), B.near(ts, 0n, B.Tile{B.Phase{}, x, y, rot, set, to, ls})}, same_all(kinds(ts, fs, body(i)))):
  match w:
    case None{}:
      +p = {B.Tile{B.Phase{}, x, y, rot, set, to, ls} : B.Tile}
      +k = kinds(ts, fs, body(i))
      +nw = {no_way_at(ts, p, ew) : M.Yes(no_way(B.link_way(ts, p)))}
      +op = B.open_sides(ts, i)
      arounds(B.near(ts, 0n, p), k, op, ts, fs, on, i, p, e, B.plain(i), arrive_is(ts, i, p, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)),
        four_and(H.imp(B.bit(op, Game.East{}), gives_kinds(k, p, ts, i, Game.East{}, Game.East{})), H.imp(B.bit(op, Game.North{}), gives_kinds(k, p, ts, i, Game.East{}, Game.North{})), H.imp(B.bit(op, Game.West{}), gives_kinds(k, p, ts, i, Game.East{}, Game.West{})), H.imp(B.bit(op, Game.South{}), gives_kinds(k, p, ts, i, Game.East{}, Game.South{})),
          span_gives(k, no_way(B.link_way(ts, p)), B.bit(op, Game.East{}), nw), span_gives(k, no_way(B.link_way(ts, p)), B.bit(op, Game.North{}), nw), span_gives(k, no_way(B.link_way(ts, p)), B.bit(op, Game.West{}), nw), span_gives(k, no_way(B.link_way(ts, p)), B.bit(op, Game.South{}), nw)),
        H.near_touches(ts, p), {==}, {==})
    case Some{B.Way{+j, +d}}:
      link_flow(kinds(ts, fs, body(i)), ts, fs, on, i, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, j, d, B.linked(i), arrive_is(ts, i, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)), ew)

def stack_sends(any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: At(ts, i, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls})) ->
    Sends(ts, fs, on, i, full_part(any, ts, on, i, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}), same_all(kinds(ts, fs, body(i)))):
  match any:
    case False{}:
      {==}
    case True{}:
      +p = {B.Tile{B.Plastanium{}, x, y, rot, set, to, ls} : B.Tile}
      +k = kinds(ts, fs, body(i))
      +d = B.unloads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{i}))
      +ia = {arrive_is(ts, i, p, e, Game.East{}, 0n, {==}) : Is(ts, body(i))}
      +ar = H.around(B.near(ts, 0n, p), B.all_sides(), site_parts(ts, on), marks(ts, fs), k, B.plain(i))
      +sh = H.shunt(k, H.mark_at(marks(ts, fs), ahead_of(ts, p)))
      M.joined(H.imp(d, ar), d || sh,
        H.imp_mk(d, ar, arounds(B.near(ts, 0n, p), k, B.all_sides(), ts, fs, on, i, p, e, B.plain(i), ia, kinds_fine(ts, fs, body(i)), give_all(k, p, ts, i, per_yes(k), per_yes(k), per_yes(k), per_yes(k)), H.near_touches(ts, p), {==}, {==})),
        or_r(d, sh, shunts(ahead_of(ts, p), ts, fs, i, p, e, {==}, ia, {==}, near_side(ts, p, rot))))

def oven_sends(+on1: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: At(ts, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})) ->
    Sends(ts, fs, on, i, B.Oven{on1, 1, 40, B.near(ts, 0n, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})}, same_all(kinds(ts, fs, body(i)))):
  +p = {B.Tile{B.Smelter{}, x, y, rot, set, to, ls} : B.Tile}
  +k = kinds(ts, fs, body(i))
  +o = H.output(k)
  +cs = carries(ts, M.Silicon{}, body(i))
  +g = {per_last(cs) : M.Yes(H.imp(cs, True{}))}
  M.joined(H.imp(H.fed(on1, k), cs), H.around(B.near(ts, 0n, p), B.all_sides(), site_parts(ts, on), marks(ts, fs), o, B.plain(i)),
    H.imp_mk(H.fed(on1, k), cs, (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, i), Some{p}, e) : M.Yes(can_at(_, ts, i, M.Silicon{}))
      {==})),
    arounds(B.near(ts, 0n, p), o, B.all_sides(), ts, fs, on, i, p, e, B.plain(i), arrive_is(ts, i, p, e, Game.East{}, 0n, {==}), output_fine(ts, fs, body(i)), give_all(o, p, ts, i, g, g, g, g), H.near_touches(ts, p), {==}, {==}))

def cross_flow(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: At(ts, i, B.Tile{B.Junction{}, x, y, rot, set, to, ls}), +d: Game.Rot) ->
    M.Yes(flow_of(ts, fs, on, kinds(ts, fs, Stop{i, d, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), d), d, B.plain(i))):
  +p = {B.Tile{B.Junction{}, x, y, rot, set, to, ls} : B.Tile}
  +k = kinds(ts, fs, Stop{i, d, 0n})
  +r = {H.same_rot_self(d) : M.Yes(P.same_rot(d, d))}
  flows(k, ts, fs, on, i, p, e, d, B.pick4(B.four(B.near(ts, 0n, p)), d), d, B.plain(i), arrive_is(ts, i, p, e, d, 0n, {==}), kinds_fine(ts, fs, Stop{i, d, 0n}), per_all(k, P.same_rot(d, d), P.same_rot(d, d), P.same_rot(d, d), r, r, r), near_side(ts, p, d), {==}, {==})

def raw_sends(any: Bool, b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +h: {B.stack_block(b) == False{} : Bool}, +g: Sends(ts, fs, on, i, raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i))) ->
    Sends(ts, fs, on, i, full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i)):
  %Equal.sym(B.Part, full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), plain_part(any, b, x, y, rot, set, to, ls, ts, on, i, h)) : Sends(ts, fs, on, i, _, mark_of(b, ts, fs, i))
  g

def block_sends(b: B.Block, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: At(ts, i, B.Tile{b, x, y, rot, set, to, ls})) ->
    Sends(ts, fs, on, i, full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i)):
  match b:
    case B.Smelter{}:
      raw_sends(any, B.Smelter{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, oven_sends(B.bool_at(on, i), ts, fs, on, i, x, y, rot, set, to, ls, e))
    case B.Node{}:
      raw_sends(any, B.Node{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Conveyor{}:
      raw_sends(any, B.Conveyor{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, flows(kinds(ts, fs, body(i)), ts, fs, on, i, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, e, Game.East{}, B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls})), rot), rot, B.From{i, True{}, False{}, False{}, False{}, False{}}, arrive_is(ts, i, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)), per_all(kinds(ts, fs, body(i)), P.same_rot(rot, rot), P.same_rot(rot, rot), P.same_rot(rot, rot), H.same_rot_self(rot), H.same_rot_self(rot), H.same_rot_self(rot)), near_side(ts, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, rot), {==}, {==}))
    case B.Titanium{}:
      raw_sends(any, B.Titanium{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, flows(kinds(ts, fs, body(i)), ts, fs, on, i, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, e, Game.East{}, B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Titanium{}, x, y, rot, set, to, ls})), rot), rot, B.From{i, True{}, False{}, False{}, False{}, False{}}, arrive_is(ts, i, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)), per_all(kinds(ts, fs, body(i)), P.same_rot(rot, rot), P.same_rot(rot, rot), P.same_rot(rot, rot), H.same_rot_self(rot), H.same_rot_self(rot), H.same_rot_self(rot)), near_side(ts, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, rot), {==}, {==}))
    case B.Armored{}:
      raw_sends(any, B.Armored{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, flows(kinds(ts, fs, body(i)), ts, fs, on, i, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, e, Game.East{}, B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Armored{}, x, y, rot, set, to, ls})), rot), rot, B.From{i, True{}, False{}, False{}, False{}, False{}}, arrive_is(ts, i, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)), per_all(kinds(ts, fs, body(i)), P.same_rot(rot, rot), P.same_rot(rot, rot), P.same_rot(rot, rot), H.same_rot_self(rot), H.same_rot_self(rot), H.same_rot_self(rot)), near_side(ts, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, rot), {==}, {==}))
    case B.Plastanium{}:
      stack_sends(any, ts, fs, on, i, x, y, rot, set, to, ls, e)
    case B.Junction{}:
      raw_sends(any, B.Junction{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, four_and(flow_of(ts, fs, on, kinds(ts, fs, Stop{i, Game.East{}, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), Game.East{}), Game.East{}, B.plain(i)), flow_of(ts, fs, on, kinds(ts, fs, Stop{i, Game.North{}, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), Game.North{}), Game.North{}, B.plain(i)), flow_of(ts, fs, on, kinds(ts, fs, Stop{i, Game.West{}, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), Game.West{}), Game.West{}, B.plain(i)), flow_of(ts, fs, on, kinds(ts, fs, Stop{i, Game.South{}, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), Game.South{}), Game.South{}, B.plain(i)), cross_flow(ts, fs, on, i, x, y, rot, set, to, ls, e, Game.East{}), cross_flow(ts, fs, on, i, x, y, rot, set, to, ls, e, Game.North{}), cross_flow(ts, fs, on, i, x, y, rot, set, to, ls, e, Game.West{}), cross_flow(ts, fs, on, i, x, y, rot, set, to, ls, e, Game.South{})))
    case B.Bridge{}:
      raw_sends(any, B.Bridge{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, sends_bridge(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), ts, fs, on, i, x, y, rot, set, to, ls, B.bool_at(on, i), e, {==}))
    case B.Phase{}:
      raw_sends(any, B.Phase{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, sends_phase(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), ts, fs, on, i, x, y, rot, set, to, ls, B.bool_at(on, i), e, {==}))
    case B.Sorter{}:
      raw_sends(any, B.Sorter{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Inverted{}:
      raw_sends(any, B.Inverted{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Router{}:
      raw_sends(any, B.Router{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, arounds(B.near(ts, 0n, B.Tile{B.Router{}, x, y, rot, set, to, ls}), kinds(ts, fs, body(i)), B.all_sides(), ts, fs, on, i, B.Tile{B.Router{}, x, y, rot, set, to, ls}, e, B.plain(i), arrive_is(ts, i, B.Tile{B.Router{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)), give_all(kinds(ts, fs, body(i)), B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts, i, per_yes(kinds(ts, fs, body(i))), per_yes(kinds(ts, fs, body(i))), per_yes(kinds(ts, fs, body(i))), per_yes(kinds(ts, fs, body(i)))), H.near_touches(ts, B.Tile{B.Router{}, x, y, rot, set, to, ls}), {==}, {==}))
    case B.Distributor{}:
      raw_sends(any, B.Distributor{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, arounds(B.near(ts, 0n, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}), kinds(ts, fs, body(i)), B.all_sides(), ts, fs, on, i, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, e, B.plain(i), arrive_is(ts, i, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)), give_all(kinds(ts, fs, body(i)), B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts, i, per_yes(kinds(ts, fs, body(i))), per_yes(kinds(ts, fs, body(i))), per_yes(kinds(ts, fs, body(i))), per_yes(kinds(ts, fs, body(i)))), H.near_touches(ts, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}), {==}, {==}))
    case B.Overflow{}:
      raw_sends(any, B.Overflow{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Underflow{}:
      raw_sends(any, B.Underflow{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Unloader{}:
      raw_sends(any, B.Unloader{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Driver{}:
      raw_sends(any, B.Driver{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Void{}:
      raw_sends(any, B.Void{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})

# ---- Unloaders ----

def is_side_of(s: Maybe<&2, Game.Rot>, -d: Game.Rot, h: M.Yes(H.on_side(s, d))) -> M.Yes(B.is_side(s)):
  match s:
    case None{}:
      h
    case Some{e}:
      {==}

def turned_side(s: Maybe<&2, Game.Rot>, +h: M.Yes(B.is_side(s)), -Z: Type, go: @d:Game.Rot -> M.Yes(H.on_side(s, d)) -> Z) -> Z:
  match s:
    case None{}:
      Empty.absurd(Z, M.clash(h))
    case Some{+e}:
      go(e)(H.same_rot_self(e))

def pull_step(+ts: +List<B.Tile>, +item: M.Item, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +q: B.Tile, +ek: At(ts, k, q), +dir: Game.Rot, +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, q), dir)),
  +ls1: M.Yes(H.lets(set, item)), +ca: M.Yes(carries(ts, item, body(k))), +dr: M.Yes(draws(B.block_of(q), B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item))) -> M.Yes(step(ts, item, body(k), body(i))):
  +p = {B.Tile{B.Unloader{}, x, y, rot, set, to, ls} : B.Tile}
  turned_side(B.touching(q, p), PF.side_flip(p, q, is_side_of(B.touching(p, q), dir, t)), M.Yes(step(ts, item, body(k), body(i))),
    +d => +td => side_step(ts, item, k, Game.East{}, 0n, i, q, p, ek, ei, d, td, {==}, ca, or_l(H.lets(set, item), pushed(ts, ts, i), ls1),
      or_r(gives(q, ts, k, Game.East{}, d, item) && takes(p, ts, d, B.is_belt(B.block_of(q)), item), draws(B.block_of(q), p, item), dr)))

def Pulls(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, +set: Maybe<&2, M.Item>, +i: Nat, +item: M.Item, +part: Maybe<&2, B.Part>) -> Data:
  M.Yes(H.imp(H.lets(set, item) && H.source(part), H.drawn(List.get(&2, H.Mark, marks(ts, fs), k), kinds(ts, fs, body(i)), item)))

def pull_land(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +item: M.Item, +k: Nat, +i: Nat, +ik: Is(ts, body(k)), +ii: Is(ts, body(i)), +a: M.Yes(H.allow(kinds(ts, fs, body(k)), item)), st: M.Yes(carries(ts, item, body(k))) -> M.Yes(step(ts, item, body(k), body(i)))) ->
    M.Yes(H.land(kinds(ts, fs, body(i)), item, H.worth(kinds(ts, fs, body(k)), item))):
  +c = H.worth(kinds(ts, fs, body(k)), item)
  +ok = {marked_okay(item, ts, fs, body(k), a) : M.Yes(okay(ts, fs, item, body(k), c))}
  okay_land(item, ts, fs, body(i), c, okay_step(item, ts, fs, body(k), body(i), c, ik, ii, ok, st(M.left(carries(ts, item, body(k)), came(ts, fs, item, body(k), c), ok))))

# From a smelter.
def pull_smelter(+part: Maybe<&2, B.Part>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +ek: At(ts, k, B.Tile{B.Smelter{}, qx, qy, qr, qs, qt, ql}), +dir: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, B.Tile{B.Smelter{}, qx, qy, qr, qs, qt, ql}), dir)), +item: M.Item) -> Pulls(ts, fs, k, set, i, item, part):
  +q = {B.Tile{B.Smelter{}, qx, qy, qr, qs, qt, ql} : B.Tile}
  +K = kinds(ts, fs, body(k))
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), k), Some{mark_of(B.Smelter{}, ts, fs, k)}, mark_here(ts, fs, k, q, ek)) : M.Yes(H.imp(H.lets(set, item) && H.source(part), H.drawn(_, kinds(ts, fs, body(i)), item)))
  H.imp_fn(H.lets(set, item) && H.source(part), H.imp(H.allow(K, item), H.land(kinds(ts, fs, body(i)), item, H.worth(K, item))), +h => H.imp_fn(H.allow(K, item), H.land(kinds(ts, fs, body(i)), item, H.worth(K, item)),
    +a => pull_land(ts, fs, item, k, i, arrive_is(ts, k, q, ek, Game.East{}, 0n, {==}), arrive_is(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ei, Game.East{}, 0n, {==}), a,
      ca => pull_step(ts, item, i, x, y, rot, set, to, ls, ei, k, q, ek, dir, t, M.left(H.lets(set, item), H.source(part), h), ca, M.left(H.lets(set, item), H.source(part), h)))))

# From a plastanium conveyor.
def pull_plastanium(+part: Maybe<&2, B.Part>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +ek: At(ts, k, B.Tile{B.Plastanium{}, qx, qy, qr, qs, qt, ql}), +dir: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, B.Tile{B.Plastanium{}, qx, qy, qr, qs, qt, ql}), dir)), +item: M.Item) -> Pulls(ts, fs, k, set, i, item, part):
  +q = {B.Tile{B.Plastanium{}, qx, qy, qr, qs, qt, ql} : B.Tile}
  +K = kinds(ts, fs, body(k))
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), k), Some{mark_of(B.Plastanium{}, ts, fs, k)}, mark_here(ts, fs, k, q, ek)) : M.Yes(H.imp(H.lets(set, item) && H.source(part), H.drawn(_, kinds(ts, fs, body(i)), item)))
  H.imp_fn(H.lets(set, item) && H.source(part), H.imp(H.allow(K, item), H.land(kinds(ts, fs, body(i)), item, H.worth(K, item))), +h => H.imp_fn(H.allow(K, item), H.land(kinds(ts, fs, body(i)), item, H.worth(K, item)),
    +a => pull_land(ts, fs, item, k, i, arrive_is(ts, k, q, ek, Game.East{}, 0n, {==}), arrive_is(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ei, Game.East{}, 0n, {==}), a,
      ca => pull_step(ts, item, i, x, y, rot, set, to, ls, ei, k, q, ek, dir, t, M.left(H.lets(set, item), H.source(part), h), ca, M.left(H.lets(set, item), H.source(part), h)))))

def not_let(a: Bool, -b: Bool) -> M.Yes(H.imp(a && False{}, b)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# Nothing is drawn from any other block.
def pull_none(any: Bool, b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Nat, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +item: M.Item, +h: {B.stack_block(b) == False{} : Bool}, +n: {H.source(Some{raw_part(ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql})}) == False{} : Bool}) ->
    Pulls(ts, fs, k, set, i, item, Some{full_part(any, ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql})}):
  +dr = H.drawn(List.get(&2, H.Mark, marks(ts, fs), k), kinds(ts, fs, body(i)), item)
  %Equal.sym(B.Part, full_part(any, ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql}), raw_part(ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql}), plain_part(any, b, qx, qy, qr, qs, qt, ql, ts, on, k, h)) : Pulls(ts, fs, k, set, i, item, Some{_})
  %Equal.sym(Bool, H.source(Some{raw_part(ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql})}), False{}, n) : M.Yes(H.imp(H.lets(set, item) && _, dr))
  not_let(H.lets(set, item), dr)

def pull_block(b: B.Block, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +ek: At(ts, k, B.Tile{b, qx, qy, qr, qs, qt, ql}), +dir: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, B.Tile{b, qx, qy, qr, qs, qt, ql}), dir)), +item: M.Item) -> Pulls(ts, fs, k, set, i, item, Some{full_part(any, ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql})}):
  match b:
    case B.Smelter{}:
      pull_smelter(Some{full_part(any, ts, on, k, B.Tile{B.Smelter{}, qx, qy, qr, qs, qt, ql})}, ts, fs, i, x, y, rot, set, to, ls, ei, k, qx, qy, qr, qs, qt, ql, ek, dir, t, item)
    case B.Node{}:
      pull_none(any, B.Node{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Conveyor{}:
      pull_none(any, B.Conveyor{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Titanium{}:
      pull_none(any, B.Titanium{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Armored{}:
      pull_none(any, B.Armored{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Plastanium{}:
      pull_plastanium(Some{full_part(any, ts, on, k, B.Tile{B.Plastanium{}, qx, qy, qr, qs, qt, ql})}, ts, fs, i, x, y, rot, set, to, ls, ei, k, qx, qy, qr, qs, qt, ql, ek, dir, t, item)
    case B.Junction{}:
      pull_none(any, B.Junction{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Bridge{}:
      pull_none(any, B.Bridge{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Phase{}:
      pull_none(any, B.Phase{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Sorter{}:
      pull_none(any, B.Sorter{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Inverted{}:
      pull_none(any, B.Inverted{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Router{}:
      pull_none(any, B.Router{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Distributor{}:
      pull_none(any, B.Distributor{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Overflow{}:
      pull_none(any, B.Overflow{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Underflow{}:
      pull_none(any, B.Underflow{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Unloader{}:
      pull_none(any, B.Unloader{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Driver{}:
      pull_none(any, B.Driver{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Void{}:
      pull_none(any, B.Void{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})

def pull_tile(q: B.Tile, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +ek: At(ts, k, q), +dir: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, q), dir)), +item: M.Item) -> Pulls(ts, fs, k, set, i, item, Some{full_part(any, ts, on, k, q)}):
  match q:
    case B.Tile{b, qx, qy, qr, qs, qt, ql}:
      pull_block(b, any, ts, fs, on, i, x, y, rot, set, to, ls, ei, k, qx, qy, qr, qs, qt, ql, ek, dir, t, item)

def pull(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +dir: Game.Rot, +so: M.Yes(H.touches(List.get(&2, B.Tile, ts, k), B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, dir)), +item: M.Item) ->
    Pulls(ts, fs, k, set, i, item, List.get(&2, B.Part, site_parts(ts, on), k)):
  seek(List.get(&2, B.Tile, ts, k), ts, k, {==}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, dir, so, Pulls(ts, fs, k, set, i, item, List.get(&2, B.Part, site_parts(ts, on), k)),
    +q => +ek => +t => (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, site_parts(ts, on), k), Some{full_part(B.has_tray(ts), ts, on, k, q)}, part_here(ts, on, k, q, ek)) : Pulls(ts, fs, k, set, i, item, _)
      pull_tile(q, B.has_tray(ts), ts, fs, on, i, x, y, rot, set, to, ls, ei, k, ek, dir, t, item)))

def lift_ok(ws: +List<B.Way>, used: +List<Nat>, +all: +List<B.Partner>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +be: M.Yes(H.beside(ws, ts, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}))) ->
    M.Yes(H.partners_ok(B.ranks.go(B.partners(ws, used), all), site_parts(ts, on), marks(ts, fs), i, set, kinds(ts, fs, body(i)))):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +dir}, +rest}:
      +p = {B.Tile{B.Unloader{}, x, y, rot, set, to, ls} : B.Tile}
      +K = kinds(ts, fs, body(i))
      +P = site_parts(ts, on)
      +S = marks(ts, fs)
      +tc = H.touches(List.get(&2, B.Tile, ts, k), p, dir)
      +so = {M.left(tc, H.beside(rest, ts, p), be) : M.Yes(tc)}
      +pc = H.pulls(P, S, set, K, k, M.Coal{})
      +ps = H.pulls(P, S, set, K, k, M.Sand{})
      +pi = H.pulls(P, S, set, K, k, M.Silicon{})
      M.joined((pc && (ps && pi)) && flow_of(ts, fs, on, K, Some{k}, dir, B.plain(i)), H.partners_ok(B.ranks.go(B.partners(rest, P.tail0(used)), all), P, S, i, set, K),
        M.joined(pc && (ps && pi), flow_of(ts, fs, on, K, Some{k}, dir, B.plain(i)),
          three(pc, ps, pi, pull(ts, fs, on, i, x, y, rot, set, to, ls, ei, k, dir, so, M.Coal{}), pull(ts, fs, on, i, x, y, rot, set, to, ls, ei, k, dir, so, M.Sand{}), pull(ts, fs, on, i, x, y, rot, set, to, ls, ei, k, dir, so, M.Silicon{})),
          flows(K, ts, fs, on, i, p, ei, Game.East{}, Some{k}, dir, B.plain(i), arrive_is(ts, i, p, ei, Game.East{}, 0n, {==}), kinds_fine(ts, fs, body(i)), per_yes(K), so, {==}, {==})),
        lift_ok(rest, P.tail0(used), all, ts, fs, on, i, x, y, rot, set, to, ls, ei, M.right(tc, H.beside(rest, ts, p), be)))

# ---- All blocks ----

def fulls(qs: +List<B.Tile>, +any: Bool, +k: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> +List<B.Part>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      full_part(any, ts, on, k, t) <> fulls(r, any, 1n+k, ts, on)

def skip_at(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile, -r: +List<B.Tile>, +e: {H.skip(k, ts) == t <> r : +List<B.Tile>}) -> At(ts, k, t):
  Equal.trans(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), H.head_of(H.skip(k, ts)), Some{t}, H.skip_head(k, ts), Equal.cong(+List<B.Tile>, Maybe<&2, B.Tile>, H.head_of, H.skip(k, ts), t <> r, e))

def skip_next(+ts: +List<B.Tile>, +k: Nat, -t: B.Tile, -r: +List<B.Tile>, +e: {H.skip(k, ts) == t <> r : +List<B.Tile>}) -> {H.skip(1n+k, ts) == r : +List<B.Tile>}:
  Equal.trans(+List<B.Tile>, H.skip(1n+k, ts), H.tail_of(H.skip(k, ts)), r, H.skip_tail(k, ts), Equal.cong(+List<B.Tile>, +List<B.Tile>, H.tail_of, H.skip(k, ts), t <> r, e))

def raws_are(qs: +List<B.Tile>, +k: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> {B.parts(qs, k, ts, M.Nominal{}, on, Nil{}) == fulls(qs, False{}, k, ts, on) : +List<B.Part>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(+List<Nat>, B.row_at(Nil{}, k), Nil{}, row_none(k)) : {B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, ts, k, B.bool_at(on, k), B.permute(_, B.near(ts, 0n, t))) <> B.parts(r, 1n+k, ts, M.Nominal{}, on, Nil{}) == fulls(t <> r, False{}, k, ts, on) : +List<B.Part>}
      Equal.cong(+List<B.Part>, +List<B.Part>, l => raw_part(ts, on, k, t) <> l, B.parts(r, 1n+k, ts, M.Nominal{}, on, Nil{}), fulls(r, False{}, 1n+k, ts, on), raws_are(r, {1n+k : Nat}, ts, on))

def part_or(m: Maybe<&2, B.Part>) -> B.Part:
  match m:
    case None{}:
      B.Fixed{}
    case Some{p}:
      p

def stacks_are(qs: +List<B.Tile>, +k: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +e: {H.skip(k, ts) == qs : +List<B.Tile>}) ->
    {B.stacks(fulls(qs, False{}, k, ts, on), k, ts, B.rings(ts, 0n, ts, Nil{}), B.docks_of(B.docks(ts, Nil{}))) == fulls(qs, True{}, k, ts, on) : +List<B.Part>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +rs = B.rings(ts, 0n, ts, Nil{})
      +ds = B.docks_of(B.docks(ts, Nil{}))
      +l = B.stacked(B.is_tray(ts, Some{k}), raw_part(ts, on, k, t), B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rs, k)), B.rot_at(ts, Some{k})), B.ring_at(rs, k))
      %Equal.sym(B.Part, l, full_part(True{}, ts, on, k, t), Equal.cong(Maybe<&2, B.Part>, B.Part, part_or, Some{l}, Some{full_part(True{}, ts, on, k, t)}, stacked_at(ts, k, t, raw_part(ts, on, k, t), B.dock_at(ds, Some{k}), skip_at(ts, k, t, r, e)))) :
        {_ <> B.stacks(fulls(r, False{}, 1n+k, ts, on), 1n+k, ts, rs, ds) == fulls(t <> r, True{}, k, ts, on) : +List<B.Part>}
      Equal.cong(+List<B.Part>, +List<B.Part>, m => full_part(True{}, ts, on, k, t) <> m, B.stacks(fulls(r, False{}, 1n+k, ts, on), 1n+k, ts, rs, ds), fulls(r, True{}, 1n+k, ts, on), stacks_are(r, {1n+k : Nat}, ts, on, skip_next(ts, k, t, r, e)))

def fulls_are(any: Bool, +ts: +List<B.Tile>, +on: +List<Bool>) -> {B.trays(any, B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), ts, Nil{}) == fulls(ts, any, 0n, ts, on) : +List<B.Part>}:
  match any:
    case False{}:
      raws_are(ts, 0n, ts, on)
    case True{}:
      %Equal.sym(+List<B.Part>, B.parts(ts, 0n, ts, M.Nominal{}, on, Nil{}), fulls(ts, False{}, 0n, ts, on), raws_are(ts, 0n, ts, on)) : {B.stacks(_, 0n, ts, B.rings(ts, 0n, ts, Nil{}), B.docks_of(B.docks(ts, Nil{}))) == fulls(ts, True{}, 0n, ts, on) : +List<B.Part>}
      stacks_are(ts, 0n, ts, on, {==})

def tile_sends(t: B.Tile, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +e: At(ts, i, t)) -> Sends(ts, fs, on, i, full_part(any, ts, on, i, t), mark_of(B.block_of(t), ts, fs, i)):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      block_sends(b, any, ts, fs, on, i, x, y, rot, set, to, ls, e)

def sends_all(qs: +List<B.Tile>, +any: Bool, +i: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +e: {H.skip(i, ts) == qs : +List<B.Tile>}) ->
    M.Yes(H.all_send(fulls(qs, any, i, ts, on), marks_from(qs, i, ts, fs), i, site_parts(ts, on), marks(ts, fs))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      M.joined(H.sends(site_parts(ts, on), marks(ts, fs), i, full_part(any, ts, on, i, t), mark_of(B.block_of(t), ts, fs, i)), H.all_send(fulls(r, any, 1n+i, ts, on), marks_from(r, 1n+i, ts, fs), 1n+i, site_parts(ts, on), marks(ts, fs)),
        tile_sends(t, any, ts, fs, on, i, skip_at(ts, i, t, r, e)), sends_all(r, any, {1n+i : Nat}, ts, fs, on, skip_next(ts, i, t, r, e)))

# ---- At the start ----

def Holds(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +part: B.Part, +m: H.Mark, +c: B.Cell) -> Data:
  M.Yes(H.hold(site_parts(ts, on), marks(ts, fs), i, part, m, c))

def flips_hold(d: Game.Rot, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +part: B.Part, +m: H.Mark) -> Holds(ts, fs, on, i, part, m, B.flips_of(d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def raw_holds(any: Bool, b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +c: B.Cell, +h: {B.stack_block(b) == False{} : Bool}, +g: Holds(ts, fs, on, i, raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i), c)) ->
    Holds(ts, fs, on, i, full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i), c):
  %Equal.sym(B.Part, full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), plain_part(any, b, x, y, rot, set, to, ls, ts, on, i, h)) : Holds(ts, fs, on, i, _, mark_of(b, ts, fs, i), c)
  g

def block_holds(b: B.Block, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +used: +List<Nat>, +e: At(ts, i, B.Tile{b, x, y, rot, set, to, ls})) ->
    Holds(ts, fs, on, i, full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i), B.fresh(b, rot, B.near(ts, 0n, B.Tile{b, x, y, rot, set, to, ls}), used)):
  match b:
    case B.Smelter{}:
      raw_holds(any, B.Smelter{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Smelter{}, rot, B.near(ts, 0n, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Node{}:
      raw_holds(any, B.Node{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Node{}, rot, B.near(ts, 0n, B.Tile{B.Node{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Conveyor{}:
      raw_holds(any, B.Conveyor{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Conveyor{}, rot, B.near(ts, 0n, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Titanium{}:
      raw_holds(any, B.Titanium{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Titanium{}, rot, B.near(ts, 0n, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Armored{}:
      raw_holds(any, B.Armored{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Armored{}, rot, B.near(ts, 0n, B.Tile{B.Armored{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      raw_holds(any, B.Junction{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Junction{}, rot, B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Bridge{}:
      raw_holds(any, B.Bridge{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Bridge{}, rot, B.near(ts, 0n, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Phase{}:
      raw_holds(any, B.Phase{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Phase{}, rot, B.near(ts, 0n, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Sorter{}:
      raw_holds(any, B.Sorter{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Sorter{}, rot, B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls}), used), {==}, flips_hold(rot, ts, fs, on, i, raw_part(ts, on, i, B.Tile{B.Sorter{}, x, y, rot, set, to, ls}), any_mark()))
    case B.Inverted{}:
      raw_holds(any, B.Inverted{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Inverted{}, rot, B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls}), used), {==}, flips_hold(rot, ts, fs, on, i, raw_part(ts, on, i, B.Tile{B.Inverted{}, x, y, rot, set, to, ls}), any_mark()))
    case B.Router{}:
      raw_holds(any, B.Router{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Router{}, rot, B.near(ts, 0n, B.Tile{B.Router{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Distributor{}:
      raw_holds(any, B.Distributor{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Distributor{}, rot, B.near(ts, 0n, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Overflow{}:
      raw_holds(any, B.Overflow{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Overflow{}, rot, B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls}), used), {==}, flips_hold(rot, ts, fs, on, i, raw_part(ts, on, i, B.Tile{B.Overflow{}, x, y, rot, set, to, ls}), any_mark()))
    case B.Underflow{}:
      raw_holds(any, B.Underflow{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Underflow{}, rot, B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls}), used), {==}, flips_hold(rot, ts, fs, on, i, raw_part(ts, on, i, B.Tile{B.Underflow{}, x, y, rot, set, to, ls}), any_mark()))
    case B.Unloader{}:
      raw_holds(any, B.Unloader{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Unloader{}, rot, B.near(ts, 0n, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), used), {==}, lift_ok(B.near(ts, 0n, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), used, B.partners(B.near(ts, 0n, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), used), ts, fs, on, i, x, y, rot, set, to, ls, e, H.near_touches(ts, B.Tile{B.Unloader{}, x, y, rot, set, to, ls})))
    case B.Driver{}:
      raw_holds(any, B.Driver{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Driver{}, rot, B.near(ts, 0n, B.Tile{B.Driver{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Void{}:
      raw_holds(any, B.Void{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Void{}, rot, B.near(ts, 0n, B.Tile{B.Void{}, x, y, rot, set, to, ls}), used), {==}, {==})

def tile_holds(t: B.Tile, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +used: +List<Nat>, +e: At(ts, i, t)) ->
    Holds(ts, fs, on, i, full_part(any, ts, on, i, t), mark_of(B.block_of(t), ts, fs, i), B.fresh(B.block_of(t), B.rot_of(t), B.near(ts, 0n, t), used)):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      block_holds(b, any, ts, fs, on, i, x, y, rot, set, to, ls, used, e)

def holds_all(qs: +List<B.Tile>, +any: Bool, +i: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +used: +List<B.Row>, +e: {H.skip(i, ts) == qs : +List<B.Tile>}) ->
    M.Yes(H.holds(fulls(qs, any, i, ts, on), marks_from(qs, i, ts, fs), B.cells(qs, i, ts, Nil{}, used), i, site_parts(ts, on), marks(ts, fs))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +pt = full_part(any, ts, on, i, t)
      +mk = mark_of(B.block_of(t), ts, fs, i)
      +more = H.holds(fulls(r, any, 1n+i, ts, on), marks_from(r, 1n+i, ts, fs), B.cells(r, 1n+i, ts, Nil{}, used), 1n+i, site_parts(ts, on), marks(ts, fs))
      %Equal.sym(+List<Nat>, B.row_at(Nil{}, i), Nil{}, row_none(i)) : M.Yes(H.hold(site_parts(ts, on), marks(ts, fs), i, pt, mk, B.fresh(B.block_of(t), B.rot_of(t), B.permute(_, B.near(ts, 0n, t)), B.row_at(used, i))) && more)
      M.joined(H.hold(site_parts(ts, on), marks(ts, fs), i, pt, mk, B.fresh(B.block_of(t), B.rot_of(t), B.near(ts, 0n, t), B.row_at(used, i))), more,
        tile_holds(t, any, ts, fs, on, i, B.row_at(used, i), skip_at(ts, i, t, r, e)), holds_all(r, any, {1n+i : Nat}, ts, fs, on, used, skip_next(ts, i, t, r, e)))

# ---- Inlets ----

def feeds_raw(fs: +List<B.Feed>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{B.Feed{entry, dir, back, item, rate}, r}:
      H.raw(item) && feeds_raw(r)

def item_same(i: M.Item) -> M.Yes(M.same_item(i, i)):
  match i:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

# What is fed is found.
def fed_in(pre: +List<B.Feed>, +k: Nat, +dir: Game.Rot, -back: Nat, +item: M.Item, -rate: Rate.Rate, +rest: +List<B.Feed>, +ts: +List<B.Tile>, +t: B.Tile, +e: At(ts, k, t)) ->
    M.Yes(fed_at(List.append(&2, B.Feed, pre, B.Feed{Some{k}, dir, back, item, rate} <> rest), ts, item, arrive(B.block_of(t), k, dir, 0n))):
  match pre:
    case Nil{}:
      +b = arrive(B.block_of(t), k, dir, 0n)
      or_l(M.same_item(item, item) && fed_stop(List.get(&2, B.Tile, ts, k), k, dir, b), fed_at(rest, ts, item, b), M.joined(M.same_item(item, item), fed_stop(List.get(&2, B.Tile, ts, k), k, dir, b), item_same(item),
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{t}, e) : M.Yes(fed_stop(_, k, dir, b))
          stop_same(b))))
    case Con{B.Feed{+en, +d, bk, +it, rt}, +more}:
      +b = arrive(B.block_of(t), k, dir, 0n)
      or_r(M.same_item(it, item) && fed_here(en, ts, d, b), fed_at(List.append(&2, B.Feed, more, B.Feed{Some{k}, dir, back, item, rate} <> rest), ts, item, b), fed_in(more, k, dir, back, item, rate, rest, ts, t, e))

def carry_arrive(+ts: +List<B.Tile>, +item: M.Item, +k: Nat, +t: B.Tile, +e: At(ts, k, t), +d: Game.Rot, +n: Nat, +h: M.Yes(can(B.block_of(t), t, ts, k, item))) -> M.Yes(carries(ts, item, arrive(B.block_of(t), k, d, n))):
  %Equal.sym(Nat, at_of(arrive(B.block_of(t), k, d, n)), k, at_arrive(B.block_of(t), k, d, n)) : M.Yes(can_at(List.get(&2, B.Tile, ts, _), ts, _, item))
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{t}, e) : M.Yes(can_at(_, ts, k, item))
  h

def fed_okay(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +b: Stop, +iv: Is(ts, b), +ca: M.Yes(carries(ts, item, b)), +rw: M.Yes(H.raw(item)), +h: M.Yes(fed_at(fs, ts, item, b))) -> M.Yes(okay(ts, fs, item, b, 0n)):
  match item:
    case M.Coal{}:
      M.joined(carries(ts, M.Coal{}, b), has(reach(False{}, fs, ts, M.Coal{}), b), ca, reach_start(False{}, fs, ts, M.Coal{}, b, iv, h))
    case M.Sand{}:
      M.joined(carries(ts, M.Sand{}, b), has(reach(False{}, fs, ts, M.Sand{}), b), ca, reach_start(False{}, fs, ts, M.Sand{}, b, iv, h))
    case M.Silicon{}:
      Empty.absurd(M.Yes(okay(ts, fs, M.Silicon{}, b, 0n)), M.clash(rw))

def fed_tile(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +dir: Game.Rot, +back: Nat, +item: M.Item, +t: B.Tile, +e: At(ts, k, t), +rw: M.Yes(H.raw(item)), +h: M.Yes(fed_at(fs, ts, item, arrive(B.block_of(t), k, dir, 0n)))) ->
    Spills(2n, ts, fs, on, k, List.get(&2, B.Part, site_parts(ts, on), k), dir, B.supply(back), item, 0n):
  +f = B.supply(back)
  +tk = takes(t, ts, dir, B.belt_of(f), item)
  +cn = can(B.block_of(t), t, ts, k, item)
  +sw = shallow(arrive(B.block_of(t), k, dir, 0n))
  reach_tile(t, 2n, 0n, ts, fs, on, k, dir, f, item, 0n, e, {==}, {==}, +a => fed_okay(item, ts, fs, arrive(B.block_of(t), k, dir, 0n), arrive_is(ts, k, t, e, dir, 0n, M.right(cn, sw, M.right(tk, cn && sw, a))),
      carry_arrive(ts, item, k, t, e, dir, 0n, M.left(cn, sw, M.right(tk, cn && sw, a))), rw, h),
    kind => +iv => +o => +gv => +bv => follow(2n, ts, fs, on, k, t, e, dir, 1n, B.pick4(B.four(B.near(ts, 0n, t)), dir), dir, B.onward(Some{k}, kind, f), item, 0n, iv, o, gv, near_side(ts, t, dir), {==}, Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), {==}),
    kind => +iv => +o => +gv => +bv => follow(2n, ts, fs, on, k, t, e, dir, 1n, B.pick4(B.four(B.near(ts, 0n, t)), B.right(dir)), B.right(dir), B.onward(Some{k}, kind, f), item, 0n, iv, o, gv, near_side(ts, t, B.right(dir)), {==}, Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), {==}),
    kind => +iv => +o => +gv => +bv => follow(2n, ts, fs, on, k, t, e, dir, 1n, B.pick4(B.four(B.near(ts, 0n, t)), B.left(dir)), B.left(dir), B.onward(Some{k}, kind, f), item, 0n, iv, o, gv, near_side(ts, t, B.left(dir)), {==}, Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), {==}))

def fulls_none(qs: +List<B.Tile>, i: Nat, +any: Bool, +k: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +e: {List.get(&2, B.Tile, qs, i) == None{} : Maybe<&2, B.Tile>}) -> {List.get(&2, B.Part, fulls(qs, any, k, ts, on), i) == None{} : Maybe<&2, B.Part>}:
  match qs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+t, r} 0n:
      Empty.absurd({Some{full_part(any, ts, on, k, t)} == None{} : Maybe<&2, B.Part>}, no_some(t, Equal.sym(Maybe<&2, B.Tile>, Some{t}, None{}, e)))
    case Con{t, +r} 1n+j:
      fulls_none(r, j, any, {1n+k : Nat}, ts, on, e)

def fed_maybe(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +pre: +List<B.Feed>, +rest: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +dir: Game.Rot, +back: Nat, +item: M.Item, +rate: Rate.Rate, +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +rw: M.Yes(H.raw(item))) ->
    Spills(2n, ts, List.append(&2, B.Feed, pre, B.Feed{Some{k}, dir, back, item, rate} <> rest), on, k, List.get(&2, B.Part, site_parts(ts, on), k), dir, B.supply(back), item, 0n):
  match m:
    case None{}:
      +fs = List.append(&2, B.Feed, pre, B.Feed{Some{k}, dir, back, item, rate} <> rest)
      %Equal.sym(+List<B.Part>, site_parts(ts, on), fulls(ts, B.has_tray(ts), 0n, ts, on), fulls_are(B.has_tray(ts), ts, on)) : Spills(2n, ts, fs, on, k, List.get(&2, B.Part, _, k), dir, B.supply(back), item, 0n)
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, fulls(ts, B.has_tray(ts), 0n, ts, on), k), None{}, fulls_none(ts, k, B.has_tray(ts), 0n, ts, on, e)) : Spills(2n, ts, fs, on, k, _, dir, B.supply(back), item, 0n)
      {==}
    case Some{+t}:
      fed_tile(ts, List.append(&2, B.Feed, pre, B.Feed{Some{k}, dir, back, item, rate} <> rest), on, k, dir, back, item, t, e, rw, fed_in(pre, k, dir, back, item, rate, rest, ts, t, e))

def app_one(pre: +List<B.Feed>, -f: B.Feed, -rest: +List<B.Feed>) -> {List.append(&2, B.Feed, List.append(&2, B.Feed, pre, [f]), rest) == List.append(&2, B.Feed, pre, f <> rest) : +List<B.Feed>}:
  match pre:
    case Nil{}:
      {==}
    case Con{+g, r}:
      Equal.cong(+List<B.Feed>, +List<B.Feed>, l => g <> l, List.append(&2, B.Feed, List.append(&2, B.Feed, r, [f]), rest), List.append(&2, B.Feed, r, f <> rest), app_one(r, f, rest))

def FedIn(+fs: +List<B.Feed>, +ts: +List<B.Tile>, +on: +List<Bool>, +all: +List<B.Feed>) -> Data:
  M.Yes(H.feeds_in(fs, site_parts(ts, on), marks(ts, all)))

def feeds_all(fs: +List<B.Feed>, +pre: +List<B.Feed>, +ts: +List<B.Tile>, +on: +List<Bool>, +rw: M.Yes(feeds_raw(fs))) -> FedIn(fs, ts, on, List.append(&2, B.Feed, pre, fs)):
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{None{}, +dir, +back, +item, +rate}, +rest}:
      +f = {B.Feed{None{}, dir, back, item, rate} : B.Feed}
      %app_one(pre, f, rest) : FedIn(rest, ts, on, _)
      feeds_all(rest, List.append(&2, B.Feed, pre, [f]), ts, on, M.right(H.raw(item), feeds_raw(rest), rw))
    case Con{B.Feed{Some{+k}, +dir, +back, +item, +rate}, +rest}:
      +f = {B.Feed{Some{k}, dir, back, item, rate} : B.Feed}
      +all = List.append(&2, B.Feed, pre, f <> rest)
      M.joined(H.spill(3n, site_parts(ts, on), marks(ts, all), Some{k}, List.get(&2, B.Part, site_parts(ts, on), k), dir, B.supply(back), item, 0n), H.feeds_in(rest, site_parts(ts, on), marks(ts, all)),
        fed_maybe(List.get(&2, B.Tile, ts, k), ts, pre, rest, on, k, dir, back, item, rate, {==}, M.left(H.raw(item), feeds_raw(rest), rw)),
        (%app_one(pre, f, rest) : FedIn(rest, ts, on, _)
          feeds_all(rest, List.append(&2, B.Feed, pre, [f]), ts, on, M.right(H.raw(item), feeds_raw(rest), rw))))

# ---- The certificate ----

def site_ok(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +used: +List<B.Row>, +rw: M.Yes(feeds_raw(fs))) ->
    M.Yes((H.all_send(site_parts(ts, on), marks(ts, fs), 0n, site_parts(ts, on), marks(ts, fs)) && H.feeds_in(fs, site_parts(ts, on), marks(ts, fs))) && H.holds(site_parts(ts, on), marks(ts, fs), B.cells(ts, 0n, ts, Nil{}, used), 0n, site_parts(ts, on), marks(ts, fs))):
  +P = site_parts(ts, on)
  +S = marks(ts, fs)
  +cs = B.cells(ts, 0n, ts, Nil{}, used)
  +q = Equal.sym(+List<B.Part>, P, fulls(ts, B.has_tray(ts), 0n, ts, on), fulls_are(B.has_tray(ts), ts, on))
  M.joined(H.all_send(P, S, 0n, P, S) && H.feeds_in(fs, P, S), H.holds(P, S, cs, 0n, P, S),
    M.joined(H.all_send(P, S, 0n, P, S), H.feeds_in(fs, P, S), (%q : M.Yes(H.all_send(_, S, 0n, P, S))
      sends_all(ts, B.has_tray(ts), 0n, ts, fs, on, {==})), feeds_all(fs, Nil{}, ts, on, rw)),
    (%q : M.Yes(H.holds(_, S, cs, 0n, P, S))
      holds_all(ts, B.has_tray(ts), 0n, ts, fs, on, used, {==})))

def design_marks(+d: B.Design) -> +List<H.Mark>:
  marks(places(d), feeds(d))

def site_certified(s: B.Site, +fault: Bool, +rw: M.Yes(feeds_raw(match_feeds(s)))) -> M.Yes(H.certifies(B.Live{B.plant_of(s, M.Nominal{}, B.no_luck()), B.start(s, B.no_luck(), fault)}, marks(B.places_of(s), match_feeds(s)))):
  match s:
    case B.Site{+ts, +fs, +ns, +own}:
      site_ok(ts, fs, B.power(ts, ns, own), Nil{}, rw)

# For every design whose inlets bring only coal and sand, the marks of the reached stops pass
# Handover's check.
def certified(+d: B.Design, +rw: M.Yes(feeds_raw(feeds(d)))) -> M.Yes(H.certifies(B.init(B.job(d)), design_marks(d))):
  site_certified(B.site(d), Bool.not(B.placed(d)) || B.dock_short(B.site(d), B.no_luck()), rw)

# ---- Every legal design ----

def raw_ins(ins: +List<P.Inlet>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, rate}, r}:
      H.raw(item) && raw_ins(r)

def leads_raw(ls: +List<B.Lead>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+l, r}:
      H.raw(B.lead_item(l)) && leads_raw(r)

def inlet_raw(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, +h: M.Yes(B.inlet_at(s, b, x, y, from, item, rate))) -> M.Yes(H.raw(item)):
  match s item:
    case None{} item:
      Empty.absurd(M.Yes(H.raw(item)), M.clash(h))
    case Some{B.Spot{k, t}} M.Coal{}:
      {==}
    case Some{B.Spot{k, t}} M.Sand{}:
      {==}
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}} M.Silicon{}:
      M.right(B.looks_out(b, x, y, from), False{}, M.right(B.is_port(blk), B.looks_out(b, x, y, from) && False{}, h))

def ins_raw(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +h: M.Yes(B.inlets_ok(ins, ts, b))) -> M.Yes(raw_ins(ins)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +a = B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate)
      M.joined(H.raw(item), raw_ins(r), inlet_raw(B.find(ts, 0n, x, y), b, x, y, from, item, rate, M.left(a, B.inlets_ok(r, ts, b), h)), ins_raw(r, ts, b, M.right(a, B.inlets_ok(r, ts, b), h)))

def join_raw(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, more: B.Leads, +h: M.Yes(H.raw(item)), +g: M.Yes(leads_raw(B.leads_of(more)))) ->
    M.Yes(leads_raw(B.leads_of(B.join(B.led(e, s, k, x, y, from, item, rate), k, more)))):
  match e more:
    case B.Direct{} B.Leads{es, +ls, gs}:
      M.joined(H.raw(item), leads_raw(ls), h, g)
    case B.Pushed{b} B.Leads{es, +ls, gs}:
      M.joined(H.raw(item), leads_raw(ls), h, g)
    case B.Beamed{b} B.Leads{es, +ls, gs}:
      M.joined(H.raw(item), leads_raw(ls), h, g)

def all_leads_raw(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +h: M.Yes(raw_ins(ins))) -> M.Yes(leads_raw(B.leads_of(B.leads(ins, ts, k)))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +e = B.entry_kind(B.find(ts, 0n, 4n+x, 4n+y), from, rate)
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +nk = B.next(B.led(e, s, k, {4n+x : Nat}, {4n+y : Nat}, from, item, rate), k)
      join_raw(e, s, k, 4n+x, 4n+y, from, item, rate, B.leads(r, ts, nk), M.left(H.raw(item), raw_ins(r), h),
        all_leads_raw(r, ts, nk, M.right(H.raw(item), raw_ins(r), h)))

def keep_raw(yes: Bool, +l: B.Lead, +ls: +List<B.Lead>, +h: M.Yes(H.raw(B.lead_item(l))), +g: M.Yes(leads_raw(ls))) -> M.Yes(leads_raw(B.keep(yes, l, ls))):
  match yes:
    case True{}:
      M.joined(H.raw(B.lead_item(l)), leads_raw(ls), h, g)
    case False{}:
      g

def group_raw(ls: +List<B.Lead>, +item: M.Item, +want: Bool, +h: M.Yes(leads_raw(ls))) -> M.Yes(leads_raw(B.group(ls, item, want))):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_raw(Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)), l, B.group(r, item, want), M.left(H.raw(B.lead_item(l)), leads_raw(r), h), group_raw(r, item, want, M.right(H.raw(B.lead_item(l)), leads_raw(r), h)))

def append_raw(ls: +List<B.Lead>, +ms: +List<B.Lead>, +h: M.Yes(leads_raw(ls)), +g: M.Yes(leads_raw(ms))) -> M.Yes(leads_raw(List.append(&2, B.Lead, ls, ms))):
  match ls:
    case Nil{}:
      g
    case Con{+l, +r}:
      M.joined(H.raw(B.lead_item(l)), leads_raw(List.append(&2, B.Lead, r, ms)), M.left(H.raw(B.lead_item(l)), leads_raw(r), h), append_raw(r, ms, M.right(H.raw(B.lead_item(l)), leads_raw(r), h), g))

def feeds_of_raw(ls: +List<B.Lead>, +k: Nat, +h: M.Yes(leads_raw(ls))) -> M.Yes(feeds_raw(B.feeds_of(ls, k))):
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, entry, at, dir, rate}, +r}:
      M.joined(H.raw(item), feeds_raw(B.feeds_of(r, 1n+k)), M.left(H.raw(item), leads_raw(r), h), feeds_of_raw(r, {1n+k : Nat}, M.right(H.raw(item), leads_raw(r), h)))

# The inlets of a legal design bring only coal and sand.
def legal_feeds(d: B.Design, q: Rate.Request, +h: M.Yes(B.legal(d, q))) -> M.Yes(feeds_raw(feeds(d))):
  match d q:
    case B.Design{B.Layout{+w, +hi, +ts}, +ins, +outs, +grid} Rate.Request{+wa, +cb, +sb}:
      +b = B.bounds(ts)
      +d0 = {B.Design{B.Layout{w, hi, ts}, ins, outs, grid} : B.Design}
      +t5 = B.outlets_ok(outs, ts, b) && (Rate.is_le(P.total(ins, M.Coal{}), cb) && (Rate.is_le(P.total(ins, M.Sand{}), sb) && (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)))))))
      +t4 = B.inlets_ok(ins, ts, b) && t5
      +t3 = B.some_outlet(outs) && t4
      +t2 = Nat.is_lt(0n, B.smelters(ts)) && t3
      +io = {M.left(B.inlets_ok(ins, ts, b), t5, M.right(B.some_outlet(outs), t4, M.right(Nat.is_lt(0n, B.smelters(ts)), t3, M.right(B.box_ok(b), t2, M.right(B.placed(d0), B.box_ok(b) && t2, h))))) : M.Yes(B.inlets_ok(ins, ts, b))}
      +us = B.shift(ts)
      +ls = B.leads_of(B.leads(ins, us, B.tlen(us)))
      +rl = {all_leads_raw(ins, us, B.tlen(us), ins_raw(ins, ts, b, io)) : M.Yes(leads_raw(ls))}
      feeds_of_raw(B.grouped(ls), Nat.add(B.tlen(us), Nat.add(B.tlen(B.extra_of(B.leads(ins, us, B.tlen(us)))), B.tlen(B.drain_extra(B.drains(outs, us))))),
        append_raw(B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}), group_raw(ls, B.first_item(ls), True{}, rl), group_raw(ls, B.first_item(ls), False{}, rl)))

# No legal design is left out: the marks of the search are a certificate for each.
def legal_certified(+d: B.Design, +q: Rate.Request, +h: M.Yes(B.legal(d, q))) -> M.Yes(H.certifies(B.init(B.job(d)), design_marks(d))):
  certified(d, legal_feeds(d, q, h))

# ---- What the makers can pay for ----

def maker_at(+ps: +List<B.Part>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +i: Nat) -> Bool:
  lit(List.get(&2, B.Part, ps, i)) && (has(reach(False{}, fs, ts, M.Coal{}), body(i)) &&
    (has(reach(False{}, fs, ts, M.Sand{}), body(i)) && has(reach(True{}, Nil{}, ts, M.Silicon{}), body(i))))

def count_at(+ps: +List<B.Part>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++i:
      Nat.add(M.ones(maker_at(ps, fs, ts, i)), count_at(ps, fs, ts, i))

def count_is(+d: B.Design, n: Nat) -> {count_at(parts(d), feeds(d), places(d), n) == count(d, n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++i:
      Equal.cong(Nat, Nat, k => Nat.add(M.ones(maker(d, i)), k), count_at(parts(d), feeds(d), places(d), i), count(d, i), count_is(d, i))

def one_due(+on: Bool, +cc: Bool, +c: Bool, +cs: Bool, +s: Bool, +o: Bool) -> T.Le(H.when((on && ((cc && c) && (cs && s))) && Bool.not(Bool.not(o)), 1n), M.ones(on && (c && (s && o)))):
  match on cc c cs s o:
    case True{} True{} True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{} False{} True{}:
      {==}
    case True{} True{} True{} True{} False{} False{}:
      {==}
    case True{} True{} True{} False{} True{} True{}:
      {==}
    case True{} True{} True{} False{} True{} False{}:
      {==}
    case True{} True{} True{} False{} False{} True{}:
      {==}
    case True{} True{} True{} False{} False{} False{}:
      {==}
    case True{} True{} False{} True{} True{} True{}:
      {==}
    case True{} True{} False{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{} False{} True{}:
      {==}
    case True{} True{} False{} True{} False{} False{}:
      {==}
    case True{} True{} False{} False{} True{} True{}:
      {==}
    case True{} True{} False{} False{} True{} False{}:
      {==}
    case True{} True{} False{} False{} False{} True{}:
      {==}
    case True{} True{} False{} False{} False{} False{}:
      {==}
    case True{} False{} True{} True{} True{} True{}:
      {==}
    case True{} False{} True{} True{} True{} False{}:
      {==}
    case True{} False{} True{} True{} False{} True{}:
      {==}
    case True{} False{} True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{} True{} False{}:
      {==}
    case True{} False{} True{} False{} False{} True{}:
      {==}
    case True{} False{} True{} False{} False{} False{}:
      {==}
    case True{} False{} False{} True{} True{} True{}:
      {==}
    case True{} False{} False{} True{} True{} False{}:
      {==}
    case True{} False{} False{} True{} False{} True{}:
      {==}
    case True{} False{} False{} True{} False{} False{}:
      {==}
    case True{} False{} False{} False{} True{} True{}:
      {==}
    case True{} False{} False{} False{} True{} False{}:
      {==}
    case True{} False{} False{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{} True{} True{}:
      {==}
    case False{} True{} True{} True{} True{} False{}:
      {==}
    case False{} True{} True{} True{} False{} True{}:
      {==}
    case False{} True{} True{} True{} False{} False{}:
      {==}
    case False{} True{} True{} False{} True{} True{}:
      {==}
    case False{} True{} True{} False{} True{} False{}:
      {==}
    case False{} True{} True{} False{} False{} True{}:
      {==}
    case False{} True{} True{} False{} False{} False{}:
      {==}
    case False{} True{} False{} True{} True{} True{}:
      {==}
    case False{} True{} False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} True{} False{} False{}:
      {==}
    case False{} True{} False{} False{} True{} True{}:
      {==}
    case False{} True{} False{} False{} True{} False{}:
      {==}
    case False{} True{} False{} False{} False{} True{}:
      {==}
    case False{} True{} False{} False{} False{} False{}:
      {==}
    case False{} False{} True{} True{} True{} True{}:
      {==}
    case False{} False{} True{} True{} True{} False{}:
      {==}
    case False{} False{} True{} True{} False{} True{}:
      {==}
    case False{} False{} True{} True{} False{} False{}:
      {==}
    case False{} False{} True{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{} True{} False{}:
      {==}
    case False{} False{} True{} False{} False{} True{}:
      {==}
    case False{} False{} True{} False{} False{} False{}:
      {==}
    case False{} False{} False{} True{} True{} True{}:
      {==}
    case False{} False{} False{} True{} True{} False{}:
      {==}
    case False{} False{} False{} True{} False{} True{}:
      {==}
    case False{} False{} False{} True{} False{} False{}:
      {==}
    case False{} False{} False{} False{} True{} True{}:
      {==}
    case False{} False{} False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{} False{} False{}:
      {==}

def is_oven_block(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case o:
      False{}

def pay_raw(any: Bool, b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +m: H.Mark, +n: Nat, +h: {B.stack_block(b) == False{} : Bool}, +g: T.Le(H.pay(raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), m), n)) ->
    T.Le(H.pay(full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), m), n):
  %Equal.sym(B.Part, full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), plain_part(any, b, x, y, rot, set, to, ls, ts, on, i, h)) : T.Le(H.pay(_, m), n)
  g

def pay_stack(any: Bool, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +m: H.Mark, +n: Nat) -> T.Le(H.pay(full_part(any, ts, on, i, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}), m), n):
  match any:
    case True{}:
      A.zero_le(n)
    case False{}:
      A.zero_le(n)

def none_pays(b: B.Block, +any: Bool, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +m: H.Mark, +n: Nat, +h: {is_oven_block(b) == False{} : Bool}) -> T.Le(H.pay(full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), m), n):
  match b:
    case B.Smelter{}:
      Empty.absurd(T.Le(H.pay(full_part(any, ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), m), n), M.clash(Equal.sym(Bool, True{}, False{}, h)))
    case B.Node{}:
      pay_raw(any, B.Node{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Conveyor{}:
      pay_raw(any, B.Conveyor{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Titanium{}:
      pay_raw(any, B.Titanium{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Armored{}:
      pay_raw(any, B.Armored{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Plastanium{}:
      pay_stack(any, x, y, rot, set, to, ls, ts, on, i, m, n)
    case B.Junction{}:
      pay_raw(any, B.Junction{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Bridge{}:
      pay_raw(any, B.Bridge{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Phase{}:
      pay_raw(any, B.Phase{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Sorter{}:
      pay_raw(any, B.Sorter{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Inverted{}:
      pay_raw(any, B.Inverted{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Router{}:
      pay_raw(any, B.Router{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Distributor{}:
      pay_raw(any, B.Distributor{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Overflow{}:
      pay_raw(any, B.Overflow{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Underflow{}:
      pay_raw(any, B.Underflow{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Unloader{}:
      pay_raw(any, B.Unloader{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Driver{}:
      pay_raw(any, B.Driver{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))
    case B.Void{}:
      pay_raw(any, B.Void{}, x, y, rot, set, to, ls, ts, on, i, m, n, {==}, A.zero_le(n))

# One smelter is worth one silicon a craft if it is a maker, else nothing; other blocks nothing.
def tile_pays(b: B.Block, +any: Bool, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +ep: {List.get(&2, B.Part, site_parts(ts, on), i) == Some{full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls})} : Maybe<&2, B.Part>}) ->
    T.Le(H.pay(full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i)), M.ones(maker_at(site_parts(ts, on), fs, ts, i))):
  match b:
    case B.Smelter{}:
      +rc = has(reach(False{}, fs, ts, M.Coal{}), body(i))
      +rs = has(reach(False{}, fs, ts, M.Sand{}), body(i))
      +ro = has(reach(True{}, Nil{}, ts, M.Silicon{}), body(i))
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, site_parts(ts, on), i), Some{full_part(any, ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})}, ep) : T.Le(H.pay(full_part(any, ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), mark_of(B.Smelter{}, ts, fs, i)), M.ones(lit(_) && (rc && (rs && ro))))
      %Equal.sym(B.Part, full_part(any, ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), raw_part(ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), plain_part(any, B.Smelter{}, x, y, rot, set, to, ls, ts, on, i, {==})) : T.Le(H.pay(_, mark_of(B.Smelter{}, ts, fs, i)), M.ones(lit(Some{_}) && (rc && (rs && ro))))
      one_due(B.bool_at(on, i), carries(ts, M.Coal{}, body(i)), rc, carries(ts, M.Sand{}, body(i)), rs, ro)
    case B.Node{}:
      none_pays(B.Node{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Node{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Conveyor{}:
      none_pays(B.Conveyor{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Conveyor{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Titanium{}:
      none_pays(B.Titanium{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Titanium{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Armored{}:
      none_pays(B.Armored{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Armored{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Plastanium{}:
      none_pays(B.Plastanium{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Plastanium{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Junction{}:
      none_pays(B.Junction{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Junction{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Bridge{}:
      none_pays(B.Bridge{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Bridge{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Phase{}:
      none_pays(B.Phase{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Phase{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Sorter{}:
      none_pays(B.Sorter{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Sorter{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Inverted{}:
      none_pays(B.Inverted{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Inverted{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Router{}:
      none_pays(B.Router{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Router{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Distributor{}:
      none_pays(B.Distributor{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Distributor{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Overflow{}:
      none_pays(B.Overflow{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Overflow{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Underflow{}:
      none_pays(B.Underflow{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Underflow{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Unloader{}:
      none_pays(B.Unloader{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Unloader{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Driver{}:
      none_pays(B.Driver{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Driver{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})
    case B.Void{}:
      none_pays(B.Void{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Void{}, ts, fs, i), M.ones(maker_at(site_parts(ts, on), fs, ts, i)), {==})

def pays_here(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +t: B.Tile, +e: At(ts, i, t), +n: Nat, +h: T.Le(H.pay(full_part(B.has_tray(ts), ts, on, i, t), mark_of(B.block_of(t), ts, fs, i)), n)) ->
    T.Le(H.due_of(List.get(&2, B.Part, site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), n):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, site_parts(ts, on), i), Some{full_part(B.has_tray(ts), ts, on, i, t)}, part_here(ts, on, i, t, e)) : T.Le(H.due_of(_, List.get(&2, H.Mark, marks(ts, fs), i)), n)
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), i), Some{mark_of(B.block_of(t), ts, fs, i)}, mark_here(ts, fs, i, t, e)) : T.Le(H.due_of(Some{full_part(B.has_tray(ts), ts, on, i, t)}, _), n)
  h

def tile_due(t: B.Tile, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +e: At(ts, i, t)) ->
    T.Le(H.due_of(List.get(&2, B.Part, site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), M.ones(maker_at(site_parts(ts, on), fs, ts, i))):
  match t:
    case B.Tile{+b, +x, +y, +rot, +set, +to, +ls}:
      pays_here(ts, fs, on, i, B.Tile{b, x, y, rot, set, to, ls}, e, M.ones(maker_at(site_parts(ts, on), fs, ts, i)), tile_pays(b, B.has_tray(ts), x, y, rot, set, to, ls, ts, fs, on, i, part_here(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}, e)))

def light_free(b: B.Block, +h: M.Yes(Bool.not(Bool.or(PF.smelts(b), B.is_node(b))))) -> {is_oven_block(b) == False{} : Bool}:
  match b:
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))

def light_due(t: B.Tile, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +e: At(ts, i, t), +h: M.Yes(Bool.not(PF.heavy(t)))) ->
    T.Le(H.due_of(List.get(&2, B.Part, site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), 0n):
  match t:
    case B.Tile{+b, +x, +y, +rot, +set, +to, +ls}:
      pays_here(ts, fs, on, i, B.Tile{b, x, y, rot, set, to, ls}, e, 0n, none_pays(b, B.has_tray(ts), x, y, rot, set, to, ls, ts, on, i, mark_of(b, ts, fs, i), 0n, light_free(b, h)))

def Dues(+ks: +List<Nat>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +n: Nat) -> Data:
  T.Le(H.tally(ks, site_parts(ts, on), marks(ts, fs)), n)

def cons_due(yes: Bool, +i: Nat, +ks: +List<Nat>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +a: Nat, +n: Nat, +h: T.Le(H.due_of(List.get(&2, B.Part, site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), a),
  +g: Dues(ks, ts, fs, on, n)) -> Dues(B.cons_nat(yes, i, ks), ts, fs, on, Nat.add(a, n)):
  match yes:
    case True{}:
      A.add_le_add(H.due_of(List.get(&2, B.Part, site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), a, H.tally(ks, site_parts(ts, on), marks(ts, fs)), n, h, g)
    case False{}:
      A.le_trans(H.tally(ks, site_parts(ts, on), marks(ts, fs)), n, Nat.add(a, n), g, A.le_add_l(a, n))

def light_dues(qs: +List<B.Tile>, +i: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +e: {H.skip(i, ts) == qs : +List<B.Tile>}, +h: M.Yes(PF.light(qs))) -> Dues(B.order(qs, i), ts, fs, on, 0n):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      cons_due(B.updates(B.block_of(t)), i, B.order(r, 1n+i), ts, fs, on, 0n, 0n, light_due(t, ts, fs, on, i, skip_at(ts, i, t, r, e), M.left(Bool.not(PF.heavy(t)), PF.light(r), h)),
        light_dues(r, {1n+i : Nat}, ts, fs, on, skip_next(ts, i, t, r, e), M.right(Bool.not(PF.heavy(t)), PF.light(r), h)))

# How many of the blocks i, 1+i, .. (j of them) are makers.
def count_up(+ps: +List<B.Part>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, j: Nat, +i: Nat) -> Nat:
  match j:
    case 0n:
      0n
    case 1n+k:
      Nat.add(M.ones(maker_at(ps, fs, ts, i)), count_up(ps, fs, ts, k, 1n+i))

def own_dues(qs: +List<B.Tile>, +out: +List<B.Tile>, +i: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +e: {H.skip(i, ts) == List.append(&2, B.Tile, qs, out) : +List<B.Tile>}, +h: M.Yes(PF.light(out))) ->
    Dues(B.order(List.append(&2, B.Tile, qs, out), i), ts, fs, on, count_up(site_parts(ts, on), fs, ts, List.length(&2, B.Tile, qs), i)):
  match qs:
    case Nil{}:
      light_dues(out, i, ts, fs, on, e, h)
    case Con{+t, +r}:
      +l = List.append(&2, B.Tile, r, out)
      cons_due(B.updates(B.block_of(t)), i, B.order(l, 1n+i), ts, fs, on, M.ones(maker_at(site_parts(ts, on), fs, ts, i)), count_up(site_parts(ts, on), fs, ts, List.length(&2, B.Tile, r), 1n+i),
        tile_due(t, ts, fs, on, i, skip_at(ts, i, t, l, e)), own_dues(r, out, {1n+i : Nat}, ts, fs, on, skip_next(ts, i, t, l, e), h))

def count_sum(+ps: +List<B.Part>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, j: Nat, +i: Nat) -> {Nat.add(count_up(ps, fs, ts, j, i), count_at(ps, fs, ts, i)) == count_at(ps, fs, ts, Nat.add(j, i)) : Nat}:
  match j:
    case 0n:
      {==}
    case 1n++k:
      +m = M.ones(maker_at(ps, fs, ts, i))
      +u = count_up(ps, fs, ts, k, 1n+i)
      +c = count_at(ps, fs, ts, i)
      %A.add_succ(k, i) : {Nat.add(Nat.add(m, u), c) == count_at(ps, fs, ts, _) : Nat}
      %count_sum(ps, fs, ts, k, {1n+i : Nat}) : {Nat.add(Nat.add(m, u), c) == _ : Nat}
      Equal.trans(Nat, Nat.add(Nat.add(m, u), c), Nat.add(m, Nat.add(u, c)), Nat.add(u, Nat.add(m, c)), A.add_assoc(m, u, c), A.add_left_comm(m, u, c))

def count_whole(+ps: +List<B.Part>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +j: Nat) -> {count_up(ps, fs, ts, j, 0n) == count_at(ps, fs, ts, j) : Nat}:
  %A.add_zero(count_up(ps, fs, ts, j, 0n)) : {_ == count_at(ps, fs, ts, j) : Nat}
  %A.add_zero(j) : {Nat.add(count_up(ps, fs, ts, j, 0n), 0n) == count_at(ps, fs, ts, _) : Nat}
  count_sum(ps, fs, ts, j, 0n)

def shift_len(ts: +List<B.Tile>) -> {List.length(&2, B.Tile, B.shift(ts)) == List.length(&2, B.Tile, ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{b, x, y, rot, set, to, ls}, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, B.Tile, B.shift(r)), List.length(&2, B.Tile, r), shift_len(r))

def makers_pay_at(d: B.Design) -> T.Le(H.makers_in(B.init(B.job(d)), design_marks(d)), count_at(parts(d), feeds(d), places(d), own(d))):
  match d:
    case B.Design{B.Layout{+w, +hi, +tiles}, +ins, +outs, +grid}:
      +us = B.shift(tiles)
      +out = PF.outer(ins, outs, us)
      +ts = List.append(&2, B.Tile, us, out)
      +fs = feeds(B.Design{B.Layout{w, hi, tiles}, ins, outs, grid})
      +on = B.power(ts, B.grid_nodes(grid, us), B.grid_of(B.leads(ins, us, B.tlen(us))))
      +ps = site_parts(ts, on)
      %shift_len(tiles) : Dues(B.order(ts, 0n), ts, fs, on, count_at(ps, fs, ts, _))
      %count_whole(ps, fs, ts, List.length(&2, B.Tile, us)) : Dues(B.order(ts, 0n), ts, fs, on, _)
      own_dues(us, out, 0n, ts, fs, on, {==}, PF.outer_light(ins, outs, us))

# The certificate's bound counts no block but the makers.
def makers_pay(+d: B.Design) -> T.Le(H.makers_in(B.init(B.job(d)), design_marks(d)), makers(d)):
  %count_is(d, own(d)) : T.Le(H.makers_in(B.init(B.job(d)), design_marks(d)), _)
  makers_pay_at(d)

def ample_up(+r: Rate.Rate, +n: Nat, +u: Nat, +v: Nat, +h: M.Yes(H.ample(r, n, u)), +le: T.Le(u, v)) -> M.Yes(H.ample(r, n, v)):
  +c = Nat.mul(Rate.den(r), n)
  A.le_trans(Nat.mul(Rate.num(r), 40n), Nat.mul(c, u), Nat.mul(c, v), h, A.mul_le_mul_l(c, u, v, le))

# A design that works is legal, and has enough makers for the request.
def Worked(+q: Rate.Request, +d: B.Design, +n: Nat) -> Data:
  M.Both(M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))))

def worked(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) -> Worked(q, d, n):
  (+ok, more) = w
  +ms = design_marks(d)
  +k = M.split(q, Nat.sub(n, 1n))
  +l = {M.left(B.legal(d, k), L.enough(L.inlets(d), M.Coal{}, L.use(k, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(k, M.Sand{})), ok) : M.Yes(B.legal(d, k))}
  (l, ample_up(Rate.per_tick(T.wanted_of(q)), n, H.makers_in(B.init(B.job(d)), ms), makers(d), H.works_ample(q, d, n, (ok, more), ms, legal_certified(d, k, l)), makers_pay(d)))

def enough_of(-q: Rate.Request, -d: B.Design, -n: Nat, w: Worked(q, d, n)) -> M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))):
  (l, a) = w
  a

# With something wanted it has at least one.
def one_maker(+q: Rate.Request, +d: B.Design, +n: Nat, +want: H.Wanted(q), +h: M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d)))) -> M.Yes(Nat.is_lt(0n, makers(d))):
  +r = Rate.per_tick(T.wanted_of(q))
  H.some_maker(Rate.num(r), Nat.mul(Rate.den(r), n), makers(d), H.wanted_tick(T.wanted_of(q), want), h)

# ---- Makers and powered smelters ----

def lit_cons(p: B.Part, +n: Nat, +r: +List<B.Part>, +h: T.Le(n, Yield.lit_ovens(r))) -> T.Le(Nat.add(M.ones(lit(Some{p})), n), Yield.lit_ovens(p <> r)):
  match p:
    case B.Oven{True{}, g, f, ne}:
      h
    case B.Oven{False{}, g, f, ne}:
      h
    case B.Track{a0, a1, a2, a3, a4}:
      h
    case B.Hub{a0}:
      h
    case B.Cross{a0}:
      h
    case B.Span{a0, a1, a2, a3, a4}:
      h
    case B.Gate{a0, a1, a2}:
      h
    case B.Lifter{a0, a1, a2}:
      h
    case B.Stack{a0, a1, a2}:
      h
    case B.Sink{}:
      h
    case B.Fixed{}:
      h

def lit_fewer(a: Bool, b: Bool) -> T.Le(M.ones(a && b), M.ones(a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

# Among the first j of the parts ps, seen from the front.
def lits(ps: +List<B.Part>, j: Nat) -> Nat:
  match ps j:
    case ps 0n:
      0n
    case Nil{} 1n+k:
      0n
    case Con{+p, r} 1n+k:
      Nat.add(M.ones(lit(Some{p})), lits(r, k))

def lits_low(ps: +List<B.Part>, j: Nat) -> T.Le(lits(ps, j), Yield.lit_ovens(ps)):
  match ps j:
    case Nil{} 0n:
      {==}
    case Con{+p, +r} 0n:
      A.zero_le(Yield.lit_ovens(p <> r))
    case Nil{} 1n+k:
      {==}
    case Con{+p, +r} 1n++k:
      lit_cons(p, lits(r, k), r, lits_low(r, k))

def lits_last(ps: +List<B.Part>, j: Nat) -> {lits(ps, 1n+j) == Nat.add(M.ones(lit(List.get(&2, B.Part, ps, j))), lits(ps, j)) : Nat}:
  match ps j:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{+p, Nil{}} 0n:
      {==}
    case Con{+p, Con{q, r}} 0n:
      {==}
    case Con{+p, +r} 1n++k:
      +a = M.ones(lit(Some{p}))
      +b = M.ones(lit(List.get(&2, B.Part, r, k)))
      Equal.trans(Nat, Nat.add(a, lits(r, 1n+k)), Nat.add(a, Nat.add(b, lits(r, k))), Nat.add(b, Nat.add(a, lits(r, k))), Equal.cong(Nat, Nat, z => Nat.add(a, z), lits(r, 1n+k), Nat.add(b, lits(r, k)), lits_last(r, k)), A.add_left_comm(a, b, lits(r, k)))

def count_lit(+d: B.Design, n: Nat) -> T.Le(count(d, n), lits(parts(d), n)):
  match n:
    case 0n:
      A.zero_le(lits(parts(d), 0n))
    case 1n++i:
      +l = lit(List.get(&2, B.Part, parts(d), i))
      %Equal.sym(Nat, lits(parts(d), 1n+i), Nat.add(M.ones(l), lits(parts(d), i)), lits_last(parts(d), i)) : T.Le(count(d, 1n+i), _)
      A.add_le_add(M.ones(maker(d, i)), M.ones(l), count(d, i), lits(parts(d), i), lit_fewer(l, has(reach(False{}, feeds(d), places(d), M.Coal{}), body(i)) &&
        (has(reach(False{}, feeds(d), places(d), M.Sand{}), body(i)) && has(reach(True{}, Nil{}, places(d), M.Silicon{}), body(i)))), count_lit(d, i))

def lit_plant_is(p: B.Plant) -> {Yield.lit_ovens(H.parts_of(p)) == Yield.lit_plant(p) : Nat}:
  match p:
    case B.Plant{ps, fs}:
      {==}

# Every maker is a smelter with power.
def makers_powered(+d: B.Design) -> T.Le(makers(d), Yield.powered(d)):
  %lit_plant_is(B.compile(B.job(d))) : T.Le(makers(d), _)
  A.le_trans(makers(d), lits(parts(d), own(d)), Yield.lit_ovens(parts(d)), count_lit(d, own(d)), lits_low(parts(d), own(d)))

def turn_enough(q: Rate.Request, +n: Nat, +u: Nat, +h: M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, u))) -> Yield.Enough(q, Nat.mul(n, u)):
  match q:
    case Rate.Request{+w, c, s}:
      +r = Rate.per_tick(w)
      +dn = Rate.den(r)
      %A.mul_comm(dn, Nat.mul(n, u)) : M.Yes(Nat.is_le(Nat.mul(Rate.num(r), 40n), _))
      %A.mul_assoc(dn, n, u) : M.Yes(Nat.is_le(Nat.mul(Rate.num(r), 40n), _))
      h

# n copies of a design that works hold enough makers for q, so one copy holds at
# least the smelters that its share needs (Final.share_needs).
def yield() -> @q:Rate.Request -> @d:B.Design -> @n:Nat -> Yield.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> L.works(q, d, n) ->
    Yield.Enough(q, Nat.mul(n, makers(d))):
  +q => +d => +n => want => pos => w => turn_enough(q, n, makers(d), enough_of(q, d, n, worked(q, d, n, w)))

# ---- Smelters that are no makers ----

# The cell is no smelter's, or has none of the item.
def smelt_lacks(item: M.Item, coal: Nat, sand: Nat, made: Nat) -> Bool:
  match item:
    case M.Coal{}:
      Nat.is_eq(coal, 0n)
    case M.Sand{}:
      Nat.is_eq(sand, 0n)
    case M.Silicon{}:
      Nat.is_eq(made, 0n)

def lacks(item: M.Item, c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Smelt{coal, sand, made, progress, turn}}:
      smelt_lacks(item, coal, sand, made)
    case o:
      True{}

def none_there(k: Nat, -b: Bool, +e: {b == False{} : Bool}, +h: M.Yes(H.imp(H.some(k), b))) -> M.Yes(Nat.is_eq(k, 0n)):
  match k:
    case 0n:
      {==}
    case 1n+j:
      Empty.absurd(M.Yes(Nat.is_eq(1n+j, 0n)), M.clash((%e : M.Yes(_)
        h)))

def store_lacks(item: M.Item, +k: H.Kinds, +coal: Nat, +sand: Nat, +made: Nat, +e: {H.allow(k, item) == False{} : Bool}, +h: M.Yes(H.store_ok(k, coal, sand, made))) -> M.Yes(lacks(item, Some{B.Smelt{coal, sand, made, 0, 0n}})):
  match item:
    case M.Coal{}:
      none_there(coal, H.allow(k, M.Coal{}), e, M.left(H.imp(H.some(coal), H.allow(k, M.Coal{})), H.imp(H.some(sand), H.allow(k, M.Sand{})) && H.imp(H.some(made), H.allow(k, M.Silicon{})), h))
    case M.Sand{}:
      none_there(sand, H.allow(k, M.Sand{}), e, M.left(H.imp(H.some(sand), H.allow(k, M.Sand{})), H.imp(H.some(made), H.allow(k, M.Silicon{})), M.right(H.imp(H.some(coal), H.allow(k, M.Coal{})), H.imp(H.some(sand), H.allow(k, M.Sand{})) && H.imp(H.some(made), H.allow(k, M.Silicon{})), h)))
    case M.Silicon{}:
      none_there(made, H.allow(k, M.Silicon{}), e, M.right(H.imp(H.some(sand), H.allow(k, M.Sand{})), H.imp(H.some(made), H.allow(k, M.Silicon{})), M.right(H.imp(H.some(coal), H.allow(k, M.Coal{})), H.imp(H.some(sand), H.allow(k, M.Sand{})) && H.imp(H.some(made), H.allow(k, M.Silicon{})), h)))

def other_lacks(item: M.Item, +progress: U32, +turn: Nat, +coal: Nat, +sand: Nat, +made: Nat, +h: M.Yes(lacks(item, Some{B.Smelt{coal, sand, made, 0, 0n}}))) -> M.Yes(lacks(item, Some{B.Smelt{coal, sand, made, progress, turn}})):
  match item:
    case M.Coal{}:
      h
    case M.Sand{}:
      h
    case M.Silicon{}:
      h

def hold_lacks(c: B.Cell, +item: M.Item, +P: +List<B.Part>, +S: +List<H.Mark>, +i: Nat, +p: B.Part, +m: H.Mark, +e: {H.allow(H.main_of(m), item) == False{} : Bool}, +h: M.Yes(H.hold(P, S, i, p, m, c))) -> M.Yes(lacks(item, Some{c})):
  match c:
    case B.Smelt{+coal, +sand, +made, +progress, +turn}:
      +so = H.store_ok(H.main_of(m), coal, sand, made)
      +se = H.imp(H.timed(p), H.seated(40n, progress))
      other_lacks(item, progress, turn, coal, sand, made, store_lacks(item, H.main_of(m), coal, sand, made, e, M.left(so, se, M.right(H.is_oven(p), so && se, h))))
    case B.Belt{c0, c1, c2}:
      {==}
    case B.Held{c0, c1, c2, c3, c4, c5, c6}:
      {==}
    case B.Lanes{c0, c1, c2, c3, c4}:
      {==}
    case B.Stock{c0, c1, c2, c3, c4, c5, c6, c7}:
      {==}
    case B.Flips{c0, c1, c2, c3}:
      {==}
    case B.Lift{c0, c1, c2}:
      {==}
    case B.Tray{c0, c1, c2, c3, c4, c5}:
      {==}
    case B.Still{}:
      {==}

def mark_or(m: Maybe<&2, H.Mark>) -> H.Mark:
  match m:
    case Some{k}:
      k
    case None{}:
      any_mark()

def holds_lack(j: Nat, ps: +List<B.Part>, ks: +List<H.Mark>, cs: +List<B.Cell>, +item: M.Item, +i: Nat, +P: +List<B.Part>, +S: +List<H.Mark>, +m: H.Mark, +em: {List.get(&2, H.Mark, ks, j) == Some{m} : Maybe<&2, H.Mark>},
  +e: {H.allow(H.main_of(m), item) == False{} : Bool}, +h: M.Yes(H.holds(ps, ks, cs, i, P, S))) -> M.Yes(lacks(item, List.get(&2, B.Cell, cs, j))):
  match j ps ks cs:
    case 0n ps ks Nil{}:
      {==}
    case 1n+k ps ks Nil{}:
      {==}
    case 0n Nil{} Nil{} Con{c, t}:
      Empty.absurd(M.Yes(lacks(item, Some{c})), M.clash(h))
    case 1n+k Nil{} Nil{} Con{c, t}:
      Empty.absurd(M.Yes(lacks(item, List.get(&2, B.Cell, t, k))), M.clash(h))
    case 0n Nil{} Con{n, s} Con{c, t}:
      Empty.absurd(M.Yes(lacks(item, Some{c})), M.clash(h))
    case 1n+k Nil{} Con{n, s} Con{c, t}:
      Empty.absurd(M.Yes(lacks(item, List.get(&2, B.Cell, t, k))), M.clash(h))
    case 0n Con{p, r} Nil{} Con{c, t}:
      Empty.absurd(M.Yes(lacks(item, Some{c})), M.clash(h))
    case 1n+k Con{p, r} Nil{} Con{c, t}:
      Empty.absurd(M.Yes(lacks(item, List.get(&2, B.Cell, t, k))), M.clash(h))
    case 0n Con{+p, +r} Con{+n, +s} Con{+c, +t}:
      hold_lacks(c, item, P, S, i, p, n, (%Equal.sym(Maybe<&2, H.Mark>, Some{n}, Some{m}, em) : {H.allow(H.main_of(mark_or(_)), item) == False{} : Bool}
        e), M.left(H.hold(P, S, i, p, n, c), H.holds(r, s, t, 1n+i, P, S), h))
    case 1n++k Con{+p, +r} Con{+n, +s} Con{+c, +t}:
      holds_lack(k, r, s, t, item, {1n+i : Nat}, P, S, m, em, e, M.right(H.hold(P, S, i, p, n, c), H.holds(r, s, t, 1n+i, P, S), h))

def and_low(a: Bool, -b: Bool, +e: {b == False{} : Bool}) -> {(a && b) == False{} : Bool}:
  match a:
    case True{}:
      e
    case False{}:
      {==}

def smelter_kinds(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +rw: M.Yes(H.raw(item)), +e: {has(reach(False{}, fs, ts, item), body(i)) == False{} : Bool}) -> {H.allow(kinds(ts, fs, body(i)), item) == False{} : Bool}:
  match item:
    case M.Coal{}:
      and_low(carries(ts, M.Coal{}, body(i)), has(reach(False{}, fs, ts, M.Coal{}), body(i)), e)
    case M.Sand{}:
      and_low(carries(ts, M.Sand{}, body(i)), has(reach(False{}, fs, ts, M.Sand{}), body(i)), e)
    case M.Silicon{}:
      Empty.absurd({H.allow(kinds(ts, fs, body(i)), M.Silicon{}) == False{} : Bool}, M.clash(rw))

# If the search finds no coal (or no sand) for smelter i, none is in it after any number of ticks.
def never_fed(+d: B.Design, +q: Rate.Request, +legal: M.Yes(B.legal(d, q)), +n: Nat, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
  +e: At(places(d), i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), +item: M.Item, +rw: M.Yes(H.raw(item)), +no: {has(reach(False{}, feeds(d), places(d), item), body(i)) == False{} : Bool}) ->
    M.Yes(lacks(item, List.get(&2, B.Cell, H.cells_in(B.live_state(Cycle.run(~B.Live, ~B.step, n, B.init(B.job(d))))), i))):
  +v = Cycle.run(~B.Live, ~B.step, n, B.init(B.job(d)))
  +P = H.parts_of(B.live_plant(v))
  +S = design_marks(d)
  holds_lack(i, P, S, H.cells_in(B.live_state(v)), item, 0n, P, S, mark_of(B.Smelter{}, places(d), feeds(d), i), mark_here(places(d), feeds(d), i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, e),
    smelter_kinds(item, places(d), feeds(d), i, rw, no), H.marked_for_ever(B.init(B.job(d)), S, n, legal_certified(d, q, legal)))

def quiet(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +coal: Nat, +sand: Nat, +progress: U32, +turn: Nat, +w: B.Work) ->
    {B.dump(fire, parts, t, i, near, B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w}) == B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w} : B.Moved}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

def dry_cook(go: Bool, coal: Nat, sand: Nat, +gain: U32, +full: U32, +near: +List<B.Way>, +progress: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h: M.Yes(Nat.is_eq(coal, 0n) || Nat.is_eq(sand, 0n))) ->
    {B.dump(B.fire_of(t), parts, t, i, near, B.cook(go, coal, sand, 0n, progress, turn, gain, full, parts, t, i, near, w)) == B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w} : B.Moved}:
  match go coal sand:
    case False{} +c +s:
      quiet(B.fire_of(t), parts, t, i, near, c, s, progress, turn, w)
    case True{} 0n +s:
      quiet(B.fire_of(t), parts, t, i, near, 0n, s, progress, turn, w)
    case True{} 1n++c 0n:
      quiet(B.fire_of(t), parts, t, i, near, 1n+c, 0n, progress, turn, w)
    case True{} 1n+c 1n+s:
      Empty.absurd({B.dump(B.fire_of(t), parts, t, i, near, B.cook(True{}, 1n+c, 1n+s, 0n, progress, turn, gain, full, parts, t, i, near, w)) == B.Moved{B.Smelt{1n+c, 1n+s, 0n, progress, turn}, w} : B.Moved}, M.clash(h))

# Without power, coal or sand an empty smelter's update changes nothing: no silicon is made.
def idle(powered: Bool, coal: Nat, sand: Nat) -> Bool:
  Bool.not(powered) || (Nat.is_eq(coal, 0n) || Nat.is_eq(sand, 0n))

def never_makes(powered: Bool, coal: Nat, sand: Nat, +gain: U32, +full: U32, +near: +List<B.Way>, +progress: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h: M.Yes(idle(powered, coal, sand))) ->
    {B.update(Some{B.Oven{powered, gain, full, near}}, B.Smelt{coal, sand, 0n, progress, turn}, parts, t, i, w) == B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w} : B.Moved}:
  match powered coal sand:
    case False{} +c +s:
      quiet(B.fire_of(t), parts, t, i, near, c, s, progress, turn, w)
    case True{} 0n +s:
      dry_cook(B.warm_of(t) && True{}, 0n, s, gain, full, near, progress, turn, parts, t, i, w, {==})
    case True{} 1n++c 0n:
      dry_cook(B.warm_of(t) && True{}, {1n+c : Nat}, 0n, gain, full, near, progress, turn, parts, t, i, w, {==})
    case True{} 1n+c 1n+s:
      Empty.absurd({B.update(Some{B.Oven{True{}, gain, full, near}}, B.Smelt{1n+c, 1n+s, 0n, progress, turn}, parts, t, i, w) == B.Moved{B.Smelt{1n+c, 1n+s, 0n, progress, turn}, w} : B.Moved}, M.clash(h))

# ---- Touching blocks and cells ----

# The next cell in the direction d.
def cell_by(+x: Nat, +y: Nat, d: Game.Rot) -> Game.Link:
  match d:
    case Game.East{}:
      Game.Link{1n+x, y}
    case Game.North{}:
      Game.Link{x, 1n+y}
    case Game.West{}:
      Game.Link{A.pred(x), y}
    case Game.South{}:
      Game.Link{x, A.pred(y)}

def over_link(t: B.Tile, l: Game.Link) -> Bool:
  match l:
    case Game.Link{x, y}:
      B.covers(t, x, y)

def pick_b(e: Bool, n: Bool, w: Bool, s: Bool, d: Game.Rot) -> Bool:
  match d:
    case Game.East{}:
      e
    case Game.North{}:
      n
    case Game.West{}:
      w
    case Game.South{}:
      s

def toward_on(e: Bool, n: Bool, w: Bool, s: Bool, d: Game.Rot, +h: M.Yes(H.on_side(M.toward(e, n, w, s), d))) -> M.Yes(pick_b(e, n, w, s, d)):
  match e n w s d:
    case True{} True{} True{} True{} Game.East{}:
      {==}
    case True{} True{} True{} True{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, True{}, True{}, Game.North{})), M.clash(h))
    case True{} True{} True{} True{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, True{}, True{}, Game.West{})), M.clash(h))
    case True{} True{} True{} True{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, True{}, True{}, Game.South{})), M.clash(h))
    case True{} True{} True{} False{} Game.East{}:
      {==}
    case True{} True{} True{} False{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, True{}, False{}, Game.North{})), M.clash(h))
    case True{} True{} True{} False{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, True{}, False{}, Game.West{})), M.clash(h))
    case True{} True{} True{} False{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, True{}, False{}, Game.South{})), M.clash(h))
    case True{} True{} False{} True{} Game.East{}:
      {==}
    case True{} True{} False{} True{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, False{}, True{}, Game.North{})), M.clash(h))
    case True{} True{} False{} True{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, False{}, True{}, Game.West{})), M.clash(h))
    case True{} True{} False{} True{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, False{}, True{}, Game.South{})), M.clash(h))
    case True{} True{} False{} False{} Game.East{}:
      {==}
    case True{} True{} False{} False{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, False{}, False{}, Game.North{})), M.clash(h))
    case True{} True{} False{} False{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, False{}, False{}, Game.West{})), M.clash(h))
    case True{} True{} False{} False{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(True{}, True{}, False{}, False{}, Game.South{})), M.clash(h))
    case True{} False{} True{} True{} Game.East{}:
      {==}
    case True{} False{} True{} True{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, True{}, True{}, Game.North{})), M.clash(h))
    case True{} False{} True{} True{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, True{}, True{}, Game.West{})), M.clash(h))
    case True{} False{} True{} True{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, True{}, True{}, Game.South{})), M.clash(h))
    case True{} False{} True{} False{} Game.East{}:
      {==}
    case True{} False{} True{} False{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, True{}, False{}, Game.North{})), M.clash(h))
    case True{} False{} True{} False{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, True{}, False{}, Game.West{})), M.clash(h))
    case True{} False{} True{} False{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, True{}, False{}, Game.South{})), M.clash(h))
    case True{} False{} False{} True{} Game.East{}:
      {==}
    case True{} False{} False{} True{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, False{}, True{}, Game.North{})), M.clash(h))
    case True{} False{} False{} True{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, False{}, True{}, Game.West{})), M.clash(h))
    case True{} False{} False{} True{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, False{}, True{}, Game.South{})), M.clash(h))
    case True{} False{} False{} False{} Game.East{}:
      {==}
    case True{} False{} False{} False{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, False{}, False{}, Game.North{})), M.clash(h))
    case True{} False{} False{} False{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, False{}, False{}, Game.West{})), M.clash(h))
    case True{} False{} False{} False{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(True{}, False{}, False{}, False{}, Game.South{})), M.clash(h))
    case False{} True{} True{} True{} Game.East{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, True{}, True{}, Game.East{})), M.clash(h))
    case False{} True{} True{} True{} Game.North{}:
      {==}
    case False{} True{} True{} True{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, True{}, True{}, Game.West{})), M.clash(h))
    case False{} True{} True{} True{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, True{}, True{}, Game.South{})), M.clash(h))
    case False{} True{} True{} False{} Game.East{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, True{}, False{}, Game.East{})), M.clash(h))
    case False{} True{} True{} False{} Game.North{}:
      {==}
    case False{} True{} True{} False{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, True{}, False{}, Game.West{})), M.clash(h))
    case False{} True{} True{} False{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, True{}, False{}, Game.South{})), M.clash(h))
    case False{} True{} False{} True{} Game.East{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, False{}, True{}, Game.East{})), M.clash(h))
    case False{} True{} False{} True{} Game.North{}:
      {==}
    case False{} True{} False{} True{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, False{}, True{}, Game.West{})), M.clash(h))
    case False{} True{} False{} True{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, False{}, True{}, Game.South{})), M.clash(h))
    case False{} True{} False{} False{} Game.East{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, False{}, False{}, Game.East{})), M.clash(h))
    case False{} True{} False{} False{} Game.North{}:
      {==}
    case False{} True{} False{} False{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, False{}, False{}, Game.West{})), M.clash(h))
    case False{} True{} False{} False{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(False{}, True{}, False{}, False{}, Game.South{})), M.clash(h))
    case False{} False{} True{} True{} Game.East{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, True{}, True{}, Game.East{})), M.clash(h))
    case False{} False{} True{} True{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, True{}, True{}, Game.North{})), M.clash(h))
    case False{} False{} True{} True{} Game.West{}:
      {==}
    case False{} False{} True{} True{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, True{}, True{}, Game.South{})), M.clash(h))
    case False{} False{} True{} False{} Game.East{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, True{}, False{}, Game.East{})), M.clash(h))
    case False{} False{} True{} False{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, True{}, False{}, Game.North{})), M.clash(h))
    case False{} False{} True{} False{} Game.West{}:
      {==}
    case False{} False{} True{} False{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, True{}, False{}, Game.South{})), M.clash(h))
    case False{} False{} False{} True{} Game.East{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, False{}, True{}, Game.East{})), M.clash(h))
    case False{} False{} False{} True{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, False{}, True{}, Game.North{})), M.clash(h))
    case False{} False{} False{} True{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, False{}, True{}, Game.West{})), M.clash(h))
    case False{} False{} False{} True{} Game.South{}:
      {==}
    case False{} False{} False{} False{} Game.East{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, False{}, False{}, Game.East{})), M.clash(h))
    case False{} False{} False{} False{} Game.North{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, False{}, False{}, Game.North{})), M.clash(h))
    case False{} False{} False{} False{} Game.West{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, False{}, False{}, Game.West{})), M.clash(h))
    case False{} False{} False{} False{} Game.South{}:
      Empty.absurd(M.Yes(pick_b(False{}, False{}, False{}, False{}, Game.South{})), M.clash(h))

def swap2(+a: Bool, +b: Bool, +h: M.Yes(a && b)) -> M.Yes(b && a):
  M.joined(b, a, M.right(a, b, h), M.left(a, b, h))

def pred_of(-a: Nat, -b: Nat, e: {1n+a == b : Nat}) -> {a == A.pred(b) : Nat}:
  Equal.cong(Nat, Nat, A.pred, 1n+a, b, e)

def in_size(l: Game.Link, +qx: Nat, +qy: Nat, +r: Nat) -> Bool:
  match l:
    case Game.Link{x, y}:
      M.inside(x, qx, r) && M.inside(y, qy, r)

def before_in(+a: Nat, +q: Nat, +r: Nat, +z: M.Yes(Nat.is_lt(0n, r)), +y: M.Yes(Nat.is_eq(Nat.add(q, r), 1n+a))) -> M.Yes(M.inside(a, q, r)):
  %Equal.cong(Nat, Nat, A.pred, Nat.add(q, r), 1n+a, nat_true(Nat.add(q, r), 1n+a, y)) : M.Yes(M.inside(_, q, r))
  PF.before_at(q, r, z)

def front_go(d: Game.Rot, +a: Nat, +b: Nat, +qx: Nat, +qy: Nat, +r: Nat, +z: M.Yes(Nat.is_lt(0n, r)),
  +h: M.Yes(pick_b(PF.level(1n+b, 1n, qy, r) && Nat.is_eq(qx, Nat.add(1n+a, 1n)), PF.level(1n+a, 1n, qx, r) && Nat.is_eq(qy, Nat.add(1n+b, 1n)), PF.level(1n+b, 1n, qy, r) && Nat.is_eq(Nat.add(qx, r), 1n+a), PF.level(1n+a, 1n, qx, r) && Nat.is_eq(Nat.add(qy, r), 1n+b), d))) ->
    M.Yes(in_size(cell_by(1n+a, 1n+b, d), qx, qy, r)):
  match d:
    case Game.East{}:
      M.joined(M.inside(2n+a, qx, r), M.inside(1n+b, qy, r), PF.after_in(1n+a, qx, r, z, M.right(PF.level(1n+b, 1n, qy, r), Nat.is_eq(qx, Nat.add(1n+a, 1n)), h)), PF.level_in(1n+b, qy, r, M.left(PF.level(1n+b, 1n, qy, r), Nat.is_eq(qx, Nat.add(1n+a, 1n)), h)))
    case Game.North{}:
      M.joined(M.inside(1n+a, qx, r), M.inside(2n+b, qy, r), PF.level_in(1n+a, qx, r, M.left(PF.level(1n+a, 1n, qx, r), Nat.is_eq(qy, Nat.add(1n+b, 1n)), h)), PF.after_in(1n+b, qy, r, z, M.right(PF.level(1n+a, 1n, qx, r), Nat.is_eq(qy, Nat.add(1n+b, 1n)), h)))
    case Game.West{}:
      M.joined(M.inside(a, qx, r), M.inside(1n+b, qy, r), before_in(a, qx, r, z, M.right(PF.level(1n+b, 1n, qy, r), Nat.is_eq(Nat.add(qx, r), 1n+a), h)), PF.level_in(1n+b, qy, r, M.left(PF.level(1n+b, 1n, qy, r), Nat.is_eq(Nat.add(qx, r), 1n+a), h)))
    case Game.South{}:
      M.joined(M.inside(1n+a, qx, r), M.inside(b, qy, r), PF.level_in(1n+a, qx, r, M.left(PF.level(1n+a, 1n, qx, r), Nat.is_eq(Nat.add(qy, r), 1n+b), h)), before_in(b, qy, r, z, M.right(PF.level(1n+a, 1n, qx, r), Nat.is_eq(Nat.add(qy, r), 1n+b), h)))

def in_over(l: Game.Link, +qb: B.Block, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, h: M.Yes(in_size(l, qx, qy, B.size(qb)))) -> M.Yes(over_link(B.Tile{qb, qx, qy, qr, qi, qt, ql}, l)):
  match l:
    case Game.Link{x, y}:
      h

# A 1x1 block touches q on its side d: q covers the cell in front of that side.
def front_of(q: B.Tile, +d: Game.Rot, +pb: B.Block, +a: Nat, +b: Nat, +pr: Game.Rot, +pi: Maybe<&2, M.Item>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +one: {B.size(pb) == 1n : Nat}, +h: M.Yes(H.on_side(B.touching(B.Tile{pb, 1n+a, 1n+b, pr, pi, pt, pl}, q), d))) ->
    M.Yes(over_link(q, cell_by(1n+a, 1n+b, d))):
  match q:
    case B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
      +r = B.size(qb)
      +z = {PF.size_pos(qb) : M.Yes(Nat.is_lt(0n, r))}
      +px = {1n+a : Nat}
      +py = {1n+b : Nat}
      in_over(cell_by(1n+a, 1n+b, d), qb, qx, qy, qr, qi, qt, ql, front_go(d, a, b, qx, qy, r, z, toward_on(PF.level(py, 1n, qy, r) && Nat.is_eq(qx, Nat.add(px, 1n)), PF.level(px, 1n, qx, r) && Nat.is_eq(qy, Nat.add(py, 1n)), PF.level(py, 1n, qy, r) && Nat.is_eq(Nat.add(qx, r), px), PF.level(px, 1n, qx, r) && Nat.is_eq(Nat.add(qy, r), py), d,
        (%one : M.Yes(H.on_side(M.toward(PF.level(py, _, qy, r) && Nat.is_eq(qx, Nat.add(px, _)), PF.level(px, _, qx, r) && Nat.is_eq(qy, Nat.add(py, _)), PF.level(py, _, qy, r) && Nat.is_eq(Nat.add(qx, r), px), PF.level(px, _, qx, r) && Nat.is_eq(Nat.add(qy, r), py)), d))
          h))))

def flip_eq(+a: Nat, +b: Nat, +h: M.Yes(Nat.is_eq(a, b))) -> M.Yes(Nat.is_eq(b, a)):
  %nat_true(a, b, h) : M.Yes(Nat.is_eq(_, a))
  nat_same(a)

# p touches a 1x1 block on its side d: p covers the cell behind that block.
def rear_go(d: Game.Rot, +a: Nat, +b: Nat, +px: Nat, +py: Nat, +r: Nat, +z: M.Yes(Nat.is_lt(0n, r)),
  +h: M.Yes(pick_b(PF.level(py, r, 1n+b, 1n) && Nat.is_eq(1n+a, Nat.add(px, r)), PF.level(px, r, 1n+a, 1n) && Nat.is_eq(1n+b, Nat.add(py, r)), PF.level(py, r, 1n+b, 1n) && Nat.is_eq(Nat.add(1n+a, 1n), px), PF.level(px, r, 1n+a, 1n) && Nat.is_eq(Nat.add(1n+b, 1n), py), d))) ->
    M.Yes(in_size(cell_by(1n+a, 1n+b, B.back(d)), px, py, r)):
  match d:
    case Game.East{}:
      M.joined(M.inside(a, px, r), M.inside(1n+b, py, r), before_in(a, px, r, z, flip_eq(1n+a, Nat.add(px, r), M.right(PF.level(py, r, 1n+b, 1n), Nat.is_eq(1n+a, Nat.add(px, r)), h))), PF.level_in(1n+b, py, r, swap2(Nat.is_lt(py, Nat.add(1n+b, 1n)), Nat.is_lt(1n+b, Nat.add(py, r)), M.left(PF.level(py, r, 1n+b, 1n), Nat.is_eq(1n+a, Nat.add(px, r)), h))))
    case Game.North{}:
      M.joined(M.inside(1n+a, px, r), M.inside(b, py, r), PF.level_in(1n+a, px, r, swap2(Nat.is_lt(px, Nat.add(1n+a, 1n)), Nat.is_lt(1n+a, Nat.add(px, r)), M.left(PF.level(px, r, 1n+a, 1n), Nat.is_eq(1n+b, Nat.add(py, r)), h))), before_in(b, py, r, z, flip_eq(1n+b, Nat.add(py, r), M.right(PF.level(px, r, 1n+a, 1n), Nat.is_eq(1n+b, Nat.add(py, r)), h))))
    case Game.West{}:
      M.joined(M.inside(2n+a, px, r), M.inside(1n+b, py, r), PF.after_in(1n+a, px, r, z, flip_eq(Nat.add(1n+a, 1n), px, M.right(PF.level(py, r, 1n+b, 1n), Nat.is_eq(Nat.add(1n+a, 1n), px), h))), PF.level_in(1n+b, py, r, swap2(Nat.is_lt(py, Nat.add(1n+b, 1n)), Nat.is_lt(1n+b, Nat.add(py, r)), M.left(PF.level(py, r, 1n+b, 1n), Nat.is_eq(Nat.add(1n+a, 1n), px), h))))
    case Game.South{}:
      M.joined(M.inside(1n+a, px, r), M.inside(2n+b, py, r), PF.level_in(1n+a, px, r, swap2(Nat.is_lt(px, Nat.add(1n+a, 1n)), Nat.is_lt(1n+a, Nat.add(px, r)), M.left(PF.level(px, r, 1n+a, 1n), Nat.is_eq(Nat.add(1n+b, 1n), py), h))), PF.after_in(1n+b, py, r, z, flip_eq(Nat.add(1n+b, 1n), py, M.right(PF.level(px, r, 1n+a, 1n), Nat.is_eq(Nat.add(1n+b, 1n), py), h))))

def rear_of(p: B.Tile, +d: Game.Rot, +qb: B.Block, +a: Nat, +b: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +one: {B.size(qb) == 1n : Nat}, +h: M.Yes(H.on_side(B.touching(p, B.Tile{qb, 1n+a, 1n+b, qr, qi, qt, ql}), d))) ->
    M.Yes(over_link(p, cell_by(1n+a, 1n+b, B.back(d)))):
  match p:
    case B.Tile{+pb, +px, +py, +pr, +pi, +pt, +pl}:
      +r = B.size(pb)
      +qx = {1n+a : Nat}
      +qy = {1n+b : Nat}
      in_over(cell_by(1n+a, 1n+b, B.back(d)), pb, px, py, pr, pi, pt, pl, rear_go(d, a, b, px, py, r, PF.size_pos(pb), toward_on(PF.level(py, r, qy, 1n) && Nat.is_eq(qx, Nat.add(px, r)), PF.level(px, r, qx, 1n) && Nat.is_eq(qy, Nat.add(py, r)), PF.level(py, r, qy, 1n) && Nat.is_eq(Nat.add(qx, 1n), px), PF.level(px, r, qx, 1n) && Nat.is_eq(Nat.add(qy, 1n), py), d,
        (%one : M.Yes(H.on_side(M.toward(PF.level(py, r, qy, _) && Nat.is_eq(qx, Nat.add(px, r)), PF.level(px, r, qx, _) && Nat.is_eq(qy, Nat.add(py, r)), PF.level(py, r, qy, _) && Nat.is_eq(Nat.add(qx, _), px), PF.level(px, r, qx, _) && Nat.is_eq(Nat.add(qy, _), py)), d))
          h))))

# ---- The box of the print ----

# The cell lies in the box, moved by 4, 4 as the site is.
def in_box(b: B.Bounds, l: Game.Link) -> Bool:
  match b l:
    case B.Bounds{left, bottom, right, top} Game.Link{+u, +v}:
      (Nat.is_le(4n+left, u) && Nat.is_lt(u, 4n+right)) && (Nat.is_le(4n+bottom, v) && Nat.is_lt(v, 4n+top))

def wide_lo(+l: Nat, +x: Nat, +u: Nat, +h: M.Yes(Nat.is_le(4n+l, u))) -> M.Yes(Nat.is_le(4n+Nat.min(l, x), u)):
  A.le_trans(4n+Nat.min(l, x), 4n+l, u, Pl.min_le_l(l, x), h)

def wide_hi(+r: Nat, +x: Nat, +u: Nat, +h: M.Yes(Nat.is_lt(u, 4n+r))) -> M.Yes(Nat.is_lt(u, 4n+Nat.max(r, x))):
  A.lt_le_trans(u, 4n+r, 4n+Nat.max(r, x), h, Pl.max_ge_l(r, x))

def new_lo(+l: Nat, +x: Nat, +u: Nat, +h: M.Yes(Nat.is_le(4n+x, u))) -> M.Yes(Nat.is_le(4n+Nat.min(l, x), u)):
  A.le_trans(4n+Nat.min(l, x), 4n+x, u, Pl.min_le_r(l, x), h)

def new_hi(+r: Nat, +x: Nat, +u: Nat, +h: M.Yes(Nat.is_lt(u, 4n+x))) -> M.Yes(Nat.is_lt(u, 4n+Nat.max(r, x))):
  A.lt_le_trans(u, 4n+x, 4n+Nat.max(r, x), h, Pl.max_ge_r(r, x))

def all4(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +ha: M.Yes(a), +hb: M.Yes(b), +hc: M.Yes(c), +hd: M.Yes(d)) -> M.Yes((a && b) && (c && d)):
  M.joined(a && b, c && d, M.joined(a, b, ha, hb), M.joined(c, d, hc, hd))

def box_old(b: B.Bounds, l: Game.Link, +x: Nat, +y: Nat, +s: Nat, +h: M.Yes(in_box(b, l))) -> M.Yes(in_box(B.widen(b, x, y, s), l)):
  match b l:
    case B.Bounds{+left, +bottom, +right, +top} Game.Link{+u, +v}:
      +a = Nat.is_le(4n+left, u)
      +b = Nat.is_lt(u, 4n+right)
      +c = Nat.is_le(4n+bottom, v)
      +d = Nat.is_lt(v, 4n+top)
      all4(Nat.is_le(4n+Nat.min(left, x), u), Nat.is_lt(u, 4n+Nat.max(right, Nat.add(x, s))), Nat.is_le(4n+Nat.min(bottom, y), v), Nat.is_lt(v, 4n+Nat.max(top, Nat.add(y, s))),
        wide_lo(left, x, u, M.left(a, b, M.left(a && b, c && d, h))), wide_hi(right, Nat.add(x, s), u, M.right(a, b, M.left(a && b, c && d, h))),
        wide_lo(bottom, y, v, M.left(c, d, M.right(a && b, c && d, h))), wide_hi(top, Nat.add(y, s), v, M.right(c, d, M.right(a && b, c && d, h))))

def box_new(b: B.Bounds, l: Game.Link, +x: Nat, +y: Nat, +s: Nat, +h: M.Yes(in_size(l, 4n+x, 4n+y, s))) -> M.Yes(in_box(B.widen(b, x, y, s), l)):
  match b l:
    case B.Bounds{+left, +bottom, +right, +top} Game.Link{+u, +v}:
      +a = Nat.is_le(4n+x, u)
      +b = Nat.is_lt(u, 4n+Nat.add(x, s))
      +c = Nat.is_le(4n+y, v)
      +d = Nat.is_lt(v, 4n+Nat.add(y, s))
      all4(Nat.is_le(4n+Nat.min(left, x), u), Nat.is_lt(u, 4n+Nat.max(right, Nat.add(x, s))), Nat.is_le(4n+Nat.min(bottom, y), v), Nat.is_lt(v, 4n+Nat.max(top, Nat.add(y, s))),
        new_lo(left, x, u, M.left(a, b, M.left(a && b, c && d, h))), new_hi(right, Nat.add(x, s), u, M.right(a, b, M.left(a && b, c && d, h))),
        new_lo(bottom, y, v, M.left(c, d, M.right(a && b, c && d, h))), new_hi(top, Nat.add(y, s), v, M.right(c, d, M.right(a && b, c && d, h))))

def box_one(l: Game.Link, +x: Nat, +y: Nat, +s: Nat, h: M.Yes(in_size(l, 4n+x, 4n+y, s))) -> M.Yes(in_box(B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)}, l)):
  match l:
    case Game.Link{u, v}:
      h

def over_in(l: Game.Link, +qb: B.Block, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, h: M.Yes(over_link(B.Tile{qb, qx, qy, qr, qi, qt, ql}, l))) -> M.Yes(in_size(l, qx, qy, B.size(qb))):
  match l:
    case Game.Link{x, y}:
      h

def tile_or(m: Maybe<&2, B.Tile>, +t: B.Tile) -> B.Tile:
  match m:
    case None{}:
      t
    case Some{u}:
      u

def some_eq(-a: B.Tile, +b: B.Tile, e: {Some{a} == Some{b} : Maybe<&2, B.Tile>}) -> {a == b : B.Tile}:
  Equal.cong(Maybe<&2, B.Tile>, B.Tile, m => tile_or(m, b), Some{a}, Some{b}, e)

def get_nil(j: Nat, -t: B.Tile, e: {List.get(&2, B.Tile, Nil{}, j) == Some{t} : Maybe<&2, B.Tile>}) -> {None{} == Some{t} : Maybe<&2, B.Tile>}:
  match j:
    case 0n:
      e
    case 1n+k:
      e

# What a block of the print covers lies in the box.
def boxed(ts: +List<B.Tile>, i: Nat, +t: B.Tile, +l: Game.Link, +e: At(B.shift(ts), i, t), +h: M.Yes(over_link(t, l))) -> M.Yes(in_box(B.bounds(ts), l)):
  match ts i:
    case Nil{} 0n:
      Empty.absurd(M.Yes(in_box(B.bounds(Nil{}), l)), no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(in_box(B.bounds(Nil{}), l)), no_some(t, e))
    case Con{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}, Nil{}} 0n:
      box_one(l, x, y, B.size(b), over_in(l, b, 4n+x, 4n+y, rot, set, B.shift_to(to), B.shift_links(ls), (%Equal.sym(B.Tile, B.Tile{b, 4n+x, 4n+y, rot, set, B.shift_to(to), B.shift_links(ls)}, t, some_eq(B.Tile{b, 4n+x, 4n+y, rot, set, B.shift_to(to), B.shift_links(ls)}, t, e)) : M.Yes(over_link(_, l))
        h)))
    case Con{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}, Nil{}} 1n+j:
      Empty.absurd(M.Yes(in_box(B.Bounds{x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))}, l)), no_some(t, get_nil(j, t, e)))
    case Con{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}, Con{+u, +r}} 0n:
      box_new(B.bounds(u <> r), l, x, y, B.size(b), over_in(l, b, 4n+x, 4n+y, rot, set, B.shift_to(to), B.shift_links(ls), (%Equal.sym(B.Tile, B.Tile{b, 4n+x, 4n+y, rot, set, B.shift_to(to), B.shift_links(ls)}, t, some_eq(B.Tile{b, 4n+x, 4n+y, rot, set, B.shift_to(to), B.shift_links(ls)}, t, e)) : M.Yes(over_link(_, l))
        h)))
    case Con{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}, Con{+u, +r}} 1n++j:
      box_old(B.bounds(u <> r), l, x, y, B.size(b), boxed(u <> r, j, t, l, e, h))

# ---- Outside the box ----

type Gap is Data:
  G1{}
  G2{}
  G3{}

def gap(g: Gap) -> Nat:
  match g:
    case G1{}:
      1n
    case G2{}:
      2n
    case G3{}:
      3n

# The cell `gap` tiles from the port at x, y, moved by 4, 4.
def spot_out(+x: Nat, +y: Nat, +s: Game.Rot, +g: Gap) -> Game.Link:
  B.ahead(4n+x, 4n+y, s, gap(g))

def step_link(l: Game.Link, +d: Game.Rot) -> Game.Link:
  match l:
    case Game.Link{x, y}:
      cell_by(x, y, d)

def no_lt_self(+m: Nat, +x: Nat, +h: M.Yes(Nat.is_lt(Nat.add(m, x), x))) -> Empty:
  M.clash(Equal.trans(Bool, False{}, Nat.is_lt(x, x), True{}, Equal.sym(Bool, Nat.is_lt(x, x), False{}, A.lt_irrefl(x)), A.le_lt_trans(x, Nat.add(m, x), x, A.le_add_l(m, x), h)))

def far_hi(+m: Nat, +x: Nat, +r: Nat, +h: M.Yes(Nat.is_lt(1n+Nat.add(m, x), r)), +k: M.Yes(Nat.is_le(r, 1n+x))) -> Empty:
  no_lt_self(m, x, A.lt_le_trans(1n+Nat.add(m, x), r, 1n+x, h, k))

def far_lo(+m: Nat, +x: Nat, +l: Nat, +h: M.Yes(Nat.is_le(1n+Nat.add(m, l), x)), +k: M.Yes(Nat.is_le(x, l))) -> Empty:
  no_lt_self(m, l, A.lt_of_succ_le(Nat.add(m, l), l, A.le_trans(1n+Nat.add(m, l), x, l, h, k)))

def is_g1(g: Gap) -> Bool:
  match g:
    case G1{}:
      True{}
    case o:
      False{}

# A block of the print that has the cell behind an outside block, seen moving in d, touches it from
# the port's side, and it is the nearest outside block.
def rim(b: B.Bounds, s: Game.Rot, g: Gap, d: Game.Rot, +x: Nat, +y: Nat, +o: M.Yes(B.looks_out(b, x, y, s)), +h: M.Yes(in_box(b, step_link(spot_out(x, y, s, g), B.back(d))))) -> M.Yes(P.same_rot(d, s) && is_g1(g)):
  match b s g d:
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G1{} Game.East{}:
      {==}
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G1{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.East{}) && is_g1(G1{})), far_hi(0n, x, r, M.right(Nat.is_le(4n+l, 5n+x), Nat.is_lt(5n+x, 4n+r), M.left(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G1{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.East{}) && is_g1(G1{})), far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G1{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.East{}) && is_g1(G1{})), far_hi(0n, x, r, M.right(Nat.is_le(4n+l, 5n+x), Nat.is_lt(5n+x, 4n+r), M.left(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G2{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.East{}) && is_g1(G2{})), far_hi(0n, x, r, M.right(Nat.is_le(4n+l, 5n+x), Nat.is_lt(5n+x, 4n+r), M.left(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G2{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.East{}) && is_g1(G2{})), far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G2{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.East{}) && is_g1(G2{})), far_hi(2n, x, r, M.right(Nat.is_le(4n+l, 7n+x), Nat.is_lt(7n+x, 4n+r), M.left(Nat.is_le(4n+l, 7n+x) && Nat.is_lt(7n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G2{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.East{}) && is_g1(G2{})), far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G3{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.East{}) && is_g1(G3{})), far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G3{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.East{}) && is_g1(G3{})), far_hi(2n, x, r, M.right(Nat.is_le(4n+l, 7n+x), Nat.is_lt(7n+x, 4n+r), M.left(Nat.is_le(4n+l, 7n+x) && Nat.is_lt(7n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G3{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.East{}) && is_g1(G3{})), far_hi(3n, x, r, M.right(Nat.is_le(4n+l, 8n+x), Nat.is_lt(8n+x, 4n+r), M.left(Nat.is_le(4n+l, 8n+x) && Nat.is_lt(8n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} G3{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.East{}) && is_g1(G3{})), far_hi(2n, x, r, M.right(Nat.is_le(4n+l, 7n+x), Nat.is_lt(7n+x, 4n+r), M.left(Nat.is_le(4n+l, 7n+x) && Nat.is_lt(7n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G1{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.North{}) && is_g1(G1{})), far_hi(0n, y, t, M.right(Nat.is_le(4n+bo, 5n+y), Nat.is_lt(5n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G1{} Game.North{}:
      {==}
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G1{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.North{}) && is_g1(G1{})), far_hi(0n, y, t, M.right(Nat.is_le(4n+bo, 5n+y), Nat.is_lt(5n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G1{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.North{}) && is_g1(G1{})), far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G2{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.North{}) && is_g1(G2{})), far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G2{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.North{}) && is_g1(G2{})), far_hi(0n, y, t, M.right(Nat.is_le(4n+bo, 5n+y), Nat.is_lt(5n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G2{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.North{}) && is_g1(G2{})), far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G2{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.North{}) && is_g1(G2{})), far_hi(2n, y, t, M.right(Nat.is_le(4n+bo, 7n+y), Nat.is_lt(7n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 7n+y) && Nat.is_lt(7n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G3{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.North{}) && is_g1(G3{})), far_hi(2n, y, t, M.right(Nat.is_le(4n+bo, 7n+y), Nat.is_lt(7n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 7n+y) && Nat.is_lt(7n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G3{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.North{}) && is_g1(G3{})), far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G3{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.North{}) && is_g1(G3{})), far_hi(2n, y, t, M.right(Nat.is_le(4n+bo, 7n+y), Nat.is_lt(7n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 7n+y) && Nat.is_lt(7n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} G3{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.North{}) && is_g1(G3{})), far_hi(3n, y, t, M.right(Nat.is_le(4n+bo, 8n+y), Nat.is_lt(8n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 8n+y) && Nat.is_lt(8n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G1{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.West{}) && is_g1(G1{})), far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G1{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.West{}) && is_g1(G1{})), far_lo(0n, x, l, M.left(Nat.is_le(4n+l, 3n+x), Nat.is_lt(3n+x, 4n+r), M.left(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G1{} Game.West{}:
      {==}
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G1{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.West{}) && is_g1(G1{})), far_lo(0n, x, l, M.left(Nat.is_le(4n+l, 3n+x), Nat.is_lt(3n+x, 4n+r), M.left(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G2{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.West{}) && is_g1(G2{})), far_lo(2n, x, l, M.left(Nat.is_le(4n+l, 1n+x), Nat.is_lt(1n+x, 4n+r), M.left(Nat.is_le(4n+l, 1n+x) && Nat.is_lt(1n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G2{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.West{}) && is_g1(G2{})), far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G2{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.West{}) && is_g1(G2{})), far_lo(0n, x, l, M.left(Nat.is_le(4n+l, 3n+x), Nat.is_lt(3n+x, 4n+r), M.left(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G2{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.West{}) && is_g1(G2{})), far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G3{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.West{}) && is_g1(G3{})), far_lo(3n, x, l, M.left(Nat.is_le(4n+l, x), Nat.is_lt(x, 4n+r), M.left(Nat.is_le(4n+l, x) && Nat.is_lt(x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G3{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.West{}) && is_g1(G3{})), far_lo(2n, x, l, M.left(Nat.is_le(4n+l, 1n+x), Nat.is_lt(1n+x, 4n+r), M.left(Nat.is_le(4n+l, 1n+x) && Nat.is_lt(1n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G3{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.West{}) && is_g1(G3{})), far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} G3{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.West{}) && is_g1(G3{})), far_lo(2n, x, l, M.left(Nat.is_le(4n+l, 1n+x), Nat.is_lt(1n+x, 4n+r), M.left(Nat.is_le(4n+l, 1n+x) && Nat.is_lt(1n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G1{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.South{}) && is_g1(G1{})), far_lo(0n, y, bo, M.left(Nat.is_le(4n+bo, 3n+y), Nat.is_lt(3n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G1{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.South{}) && is_g1(G1{})), far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G1{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.South{}) && is_g1(G1{})), far_lo(0n, y, bo, M.left(Nat.is_le(4n+bo, 3n+y), Nat.is_lt(3n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G1{} Game.South{}:
      {==}
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G2{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.South{}) && is_g1(G2{})), far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G2{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.South{}) && is_g1(G2{})), far_lo(2n, y, bo, M.left(Nat.is_le(4n+bo, 1n+y), Nat.is_lt(1n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 1n+y) && Nat.is_lt(1n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G2{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.South{}) && is_g1(G2{})), far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G2{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.South{}) && is_g1(G2{})), far_lo(0n, y, bo, M.left(Nat.is_le(4n+bo, 3n+y), Nat.is_lt(3n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G3{} Game.East{}:
      Empty.absurd(M.Yes(P.same_rot(Game.East{}, Game.South{}) && is_g1(G3{})), far_lo(2n, y, bo, M.left(Nat.is_le(4n+bo, 1n+y), Nat.is_lt(1n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 1n+y) && Nat.is_lt(1n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G3{} Game.North{}:
      Empty.absurd(M.Yes(P.same_rot(Game.North{}, Game.South{}) && is_g1(G3{})), far_lo(3n, y, bo, M.left(Nat.is_le(4n+bo, y), Nat.is_lt(y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, y) && Nat.is_lt(y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G3{} Game.West{}:
      Empty.absurd(M.Yes(P.same_rot(Game.West{}, Game.South{}) && is_g1(G3{})), far_lo(2n, y, bo, M.left(Nat.is_le(4n+bo, 1n+y), Nat.is_lt(1n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 1n+y) && Nat.is_lt(1n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} G3{} Game.South{}:
      Empty.absurd(M.Yes(P.same_rot(Game.South{}, Game.South{}) && is_g1(G3{})), far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))

# ---- One block a cell ----

def not_both_over(+t: B.Tile, +q: B.Tile, l: Game.Link, +h: M.Yes(over_link(t, l)), +g: M.Yes(over_link(q, l))) -> M.Yes(B.overlap(t, q)):
  match l:
    case Game.Link{+x, +y}:
      PF.shared(t, q, x, y, h, g)

def clear_at(ts: +List<B.Tile>, i: Nat, +t: B.Tile, +p: B.Tile, +e: At(ts, i, t), +h: M.Yes(B.clear_of(ts, p))) -> M.Yes(Bool.not(B.overlap(p, t))):
  match ts i:
    case Nil{} 0n:
      Empty.absurd(M.Yes(Bool.not(B.overlap(p, t))), no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(Bool.not(B.overlap(p, t))), no_some(t, e))
    case Con{+u, +r} 0n:
      %some_eq(u, t, e) : M.Yes(Bool.not(B.overlap(p, _)))
      M.left(Bool.not(B.overlap(p, u)), B.clear_of(r, p), h)
    case Con{+u, +r} 1n++j:
      clear_at(r, j, t, p, e, M.right(Bool.not(B.overlap(p, u)), B.clear_of(r, p), h))

def find_at(ts: +List<B.Tile>, l: Game.Link, +k: Nat) -> Maybe<&2, B.Spot>:
  match l:
    case Game.Link{+x, +y}:
      B.find(ts, k, x, y)

def hit_link(l: Game.Link, +u: B.Tile, +r: +List<B.Tile>, +k: Nat, +h: M.Yes(over_link(u, l))) -> {find_at(u <> r, l, k) == Some{B.Spot{k, u}} : Maybe<&2, B.Spot>}:
  match l:
    case Game.Link{+x, +y}:
      %Equal.sym(Bool, B.covers(u, x, y), True{}, h) : {B.hit(_, k, u, z => B.find(r, 1n+k, x, y)) == Some{B.Spot{k, u}} : Maybe<&2, B.Spot>}
      {==}

def miss_link(l: Game.Link, +u: B.Tile, +r: +List<B.Tile>, +k: Nat, +h: {over_link(u, l) == False{} : Bool}) -> {find_at(u <> r, l, k) == find_at(r, l, 1n+k) : Maybe<&2, B.Spot>}:
  match l:
    case Game.Link{+x, +y}:
      %Equal.sym(Bool, B.covers(u, x, y), False{}, h) : {B.hit(_, k, u, z => B.find(r, 1n+k, x, y)) == B.find(r, 1n+k, x, y) : Maybe<&2, B.Spot>}
      {==}

# The block that covers a cell is the one that is found there.
def found_is(ts: +List<B.Tile>, i: Nat, +k: Nat, +t: B.Tile, +l: Game.Link, +e: At(ts, i, t), +h: M.Yes(over_link(t, l)), +ap: M.Yes(B.apart(ts))) -> {find_at(ts, l, k) == Some{B.Spot{Nat.add(i, k), t}} : Maybe<&2, B.Spot>}:
  match ts i:
    case Nil{} 0n:
      Empty.absurd({find_at(Nil{}, l, k) == Some{B.Spot{Nat.add(0n, k), t}} : Maybe<&2, B.Spot>}, no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd({find_at(Nil{}, l, k) == Some{B.Spot{Nat.add(1n+j, k), t}} : Maybe<&2, B.Spot>}, no_some(t, e))
    case Con{+u, +r} 0n:
      %some_eq(u, t, e) : {find_at(u <> r, l, k) == Some{B.Spot{k, _}} : Maybe<&2, B.Spot>}
      hit_link(l, u, r, k, (%Equal.sym(B.Tile, u, t, some_eq(u, t, e)) : M.Yes(over_link(_, l))
        h))
    case Con{+u, +r} 1n++j:
      Equal.trans(Maybe<&2, B.Spot>, find_at(u <> r, l, k), find_at(r, l, 1n+k), Some{B.Spot{1n+Nat.add(j, k), t}},
        miss_link(l, u, r, k, Pl.refute(over_link(u, l), +v => Pl.not_yes(B.overlap(u, t), clear_at(r, j, t, u, e, M.left(B.clear_of(r, u), B.apart(r), ap)), not_both_over(u, t, l, v, h)))),
        (%A.add_succ(j, k) : {find_at(r, l, 1n+k) == Some{B.Spot{_, t}} : Maybe<&2, B.Spot>}
          found_is(r, j, {1n+k : Nat}, t, l, e, h, M.right(B.clear_of(r, u), B.apart(r), ap))))

def spot_no(m: Maybe<&2, B.Spot>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{B.Spot{k, t}}:
      k

# Two blocks that cover the same cell are one.
def one_block(+ts: +List<B.Tile>, +i: Nat, +j: Nat, +t: B.Tile, +q: B.Tile, +l: Game.Link, +ei: At(ts, i, t), +ej: At(ts, j, q), +hi: M.Yes(over_link(t, l)), +hj: M.Yes(over_link(q, l)), +ap: M.Yes(B.apart(ts))) -> {i == j : Nat}:
  %A.add_zero(i) : {_ == j : Nat}
  %A.add_zero(j) : {Nat.add(i, 0n) == _ : Nat}
  Equal.cong(Maybe<&2, B.Spot>, Nat, spot_no, Some{B.Spot{Nat.add(i, 0n), t}}, Some{B.Spot{Nat.add(j, 0n), q}},
    Equal.trans(Maybe<&2, B.Spot>, Some{B.Spot{Nat.add(i, 0n), t}}, find_at(ts, l, 0n), Some{B.Spot{Nat.add(j, 0n), q}},
      Equal.sym(Maybe<&2, B.Spot>, find_at(ts, l, 0n), Some{B.Spot{Nat.add(i, 0n), t}}, found_is(ts, i, 0n, t, l, ei, hi, ap)), found_is(ts, j, 0n, q, l, ej, hj, ap)))

# ---- The blocks outside ----

def InAt(-ins: +List<P.Inlet>, -n: Nat, -p: P.Inlet) -> Data:
  {List.get(&2, P.Inlet, ins, n) == Some{p} : Maybe<&2, P.Inlet>}

def OutAt(-outs: +List<P.Outlet>, -n: Nat, -o: P.Outlet) -> Data:
  {List.get(&2, P.Outlet, outs, n) == Some{o} : Maybe<&2, P.Outlet>}

def LeadAt(-ls: +List<B.Lead>, -n: Nat, -l: B.Lead) -> Data:
  {List.get(&2, B.Lead, ls, n) == Some{l} : Maybe<&2, B.Lead>}

# The block outside that hands to the inlet, if there is one.
def ext(e: B.Entry, +x: Nat, +y: Nat, +s: Game.Rot) -> Maybe<&2, B.Tile>:
  match e:
    case B.Direct{}:
      None{}
    case B.Pushed{b}:
      Some{B.outside(b, spot_out(x, y, s, G1{}), B.back(s), None{})}
    case B.Beamed{b}:
      Some{B.outside(b, spot_out(x, y, s, G2{}), B.back(s), Some{Game.Link{4n+x, 4n+y}})}

def entry_in(+us: +List<B.Tile>, p: P.Inlet) -> B.Entry:
  match p:
    case P.Inlet{+x, +y, +s, i, q}:
      B.entry_kind(B.find(us, 0n, 4n+x, 4n+y), s, q)

def ext_in(+us: +List<B.Tile>, p: P.Inlet) -> Maybe<&2, B.Tile>:
  match p:
    case P.Inlet{+x, +y, +s, i, q}:
      ext(B.entry_kind(B.find(us, 0n, 4n+x, 4n+y), s, q), x, y, s)

def lead_in(+us: +List<B.Tile>, p: P.Inlet, +n: Nat) -> B.Lead:
  match p:
    case P.Inlet{+x, +y, +s, i, +q}:
      PF.led_lead(PF.lead1(us, n, x, y, s, i, q))

def led_ext(e: B.Entry, -f: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +s: Game.Rot, -i: M.Item, -q: Rate.Rate) -> {PF.led_extra(B.led(e, f, k, 4n+x, 4n+y, s, i, q)) == ext(e, x, y, s) : Maybe<&2, B.Tile>}:
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{b}:
      {==}
    case B.Beamed{b}:
      {==}

def ExtraOf(-ins: +List<P.Inlet>, +us: +List<B.Tile>, -q: B.Tile) -> Type:
  &n:Nat -> (&p:P.Inlet -> (InAt(ins, n, p) & {ext_in(us, p) == Some{q} : Maybe<&2, B.Tile>}))

def extra_more(-u: P.Inlet, -r: +List<P.Inlet>, +us: +List<B.Tile>, -q: B.Tile, h: ExtraOf(r, us, q)) -> ExtraOf(u <> r, us, q):
  (n, a) = h
  (1n+n, a)

def extra_head(m: Maybe<&2, B.Tile>, j: Nat, +u: P.Inlet, +r: +List<P.Inlet>, +us: +List<B.Tile>, +es: +List<B.Tile>, +q: B.Tile, +em: {ext_in(us, u) == m : Maybe<&2, B.Tile>}, +e: At(B.cons_tile(m, es), j, q),
  ih: @i:Nat -> At(es, i, q) -> ExtraOf(r, us, q)) -> ExtraOf(u <> r, us, q):
  match m j:
    case None{} +j:
      extra_more(u, r, us, q, ih(j)(e))
    case Some{+t} 0n:
      (0n, (u, ({==}, Equal.trans(Maybe<&2, B.Tile>, ext_in(us, u), Some{t}, Some{q}, em, e))))
    case Some{t} 1n++i:
      extra_more(u, r, us, q, ih(i)(e))

# The blocks outside the inlets are those that `ext` names.
def extra_at(ins: +List<P.Inlet>, +us: +List<B.Tile>, +k: Nat, +j: Nat, +q: B.Tile, +e: At(B.extra_of(B.leads(ins, us, k)), j, q)) -> ExtraOf(ins, us, q):
  match ins:
    case Nil{}:
      Empty.absurd(ExtraOf(Nil{}, us, q), no_some(q, get_nil(j, q, e)))
    case Con{P.Inlet{+x, +y, +s, +i, +w}, +r}:
      +l = PF.lead1(us, k, x, y, s, i, w)
      +rest = B.leads(r, us, B.next(l, k))
      +en = B.entry_kind(B.find(us, 0n, 4n+x, 4n+y), s, w)
      +e1 = {(%PF.join_extra(l, k, rest) : At(_, j, q)
        e) : At(B.cons_tile(PF.led_extra(l), B.extra_of(rest)), j, q)}
      extra_head(ext(en, x, y, s), j, P.Inlet{x, y, s, i, w}, r, us, B.extra_of(rest), q, {==}, (%led_ext(en, B.find(us, 0n, 4n+x, 4n+y), k, x, y, s, i, w) : At(B.cons_tile(_, B.extra_of(rest)), j, q)
        e1), +a => +b => extra_at(r, us, B.next(l, k), a, q, b))

# The number of the block outside, if there is one.
def Numb(m: Maybe<&2, B.Tile>, -es: +List<B.Tile>, +k: Nat, -c: Nat) -> Type:
  match m:
    case None{}:
      Unit
    case Some{q}:
      &j:Nat -> ({c == Nat.add(j, k) : Nat} & At(es, j, q))

def LeadOf(-ins: +List<P.Inlet>, +us: +List<B.Tile>, +k: Nat, -es: +List<B.Tile>, -l: B.Lead) -> Type:
  &n:Nat -> (&p:P.Inlet -> (&c:Nat -> (InAt(ins, n, p) & ({l == lead_in(us, p, c) : B.Lead} & Numb(ext_in(us, p), es, k, c)))))

def numb_up(m: Maybe<&2, B.Tile>, -t: B.Tile, -es: +List<B.Tile>, +k: Nat, +c: Nat, h: Numb(m, es, 1n+k, c)) -> Numb(m, t <> es, k, c):
  match m:
    case None{}:
      Unit{}
    case Some{q}:
      (+j, more) = h
      (e, a) = more
      (1n+j, (Equal.trans(Nat, c, Nat.add(j, 1n+k), 1n+Nat.add(j, k), e, A.add_succ(j, k)), a))

def ext_next(m: Maybe<&2, B.Tile>, k: Nat) -> Nat:
  match m:
    case None{}:
      k
    case Some{t}:
      1n+k

def lead_more(x: Maybe<&2, B.Tile>, -u: P.Inlet, -r: +List<P.Inlet>, +us: +List<B.Tile>, +k: Nat, -es: +List<B.Tile>, -l: B.Lead, h: LeadOf(r, us, ext_next(x, k), es, l)) -> LeadOf(u <> r, us, k, B.cons_tile(x, es), l):
  match x:
    case None{}:
      (n, a) = h
      (1n+n, a)
    case Some{t}:
      (n, a) = h
      (+p, b) = a
      (+c, d) = b
      (e, f) = d
      (g, m) = f
      (1n+n, (p, (c, (e, (g, numb_up(ext_in(us, p), t, es, k, c, m))))))

def numb_head(m: Maybe<&2, B.Tile>, -es: +List<B.Tile>, +k: Nat) -> Numb(m, B.cons_tile(m, es), k, k):
  match m:
    case None{}:
      Unit{}
    case Some{q}:
      (0n, ({==}, {==}))

def next_ext(e: B.Entry, -f: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +s: Game.Rot, -i: M.Item, -q: Rate.Rate) -> {B.next(B.led(e, f, k, 4n+x, 4n+y, s, i, q), k) == ext_next(ext(e, x, y, s), k) : Nat}:
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{b}:
      {==}
    case B.Beamed{b}:
      {==}

def lead_or(m: Maybe<&2, B.Lead>, +t: B.Lead) -> B.Lead:
  match m:
    case None{}:
      t
    case Some{u}:
      u

def lead_eq(-a: B.Lead, +b: B.Lead, e: {Some{a} == Some{b} : Maybe<&2, B.Lead>}) -> {a == b : B.Lead}:
  Equal.cong(Maybe<&2, B.Lead>, B.Lead, m => lead_or(m, b), Some{a}, Some{b}, e)

def some_lead(m: Maybe<&2, B.Lead>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{l}:
      True{}

def no_lead(n: Nat, -l: B.Lead, e: LeadAt(Nil{}, n, l)) -> Empty:
  match n:
    case 0n:
      M.clash((%e : {some_lead(None{}) == some_lead(_) : Bool}
        {==}))
    case 1n+m:
      M.clash((%e : {some_lead(None{}) == some_lead(_) : Bool}
        {==}))

def lead_split(n: Nat, +p: P.Inlet, +r: +List<P.Inlet>, +us: +List<B.Tile>, +k: Nat, +l: B.Lead, +es: +List<B.Tile>, +ls: +List<B.Lead>, +h: B.Lead, +e: LeadAt(h <> ls, n, l), +eh: {lead_in(us, p, k) == h : B.Lead},
  ih: @m:Nat -> LeadAt(ls, m, l) -> LeadOf(r, us, ext_next(ext_in(us, p), k), es, l)) -> LeadOf(p <> r, us, k, B.cons_tile(ext_in(us, p), es), l):
  match n:
    case 0n:
      (0n, (p, (k, ({==}, (Equal.sym(B.Lead, lead_in(us, p, k), l, Equal.trans(B.Lead, lead_in(us, p, k), h, l, eh, lead_eq(h, l, e))), numb_head(ext_in(us, p), es, k))))))
    case 1n++m:
      lead_more(ext_in(us, p), p, r, us, k, es, l, ih(m)(e))

def lead_at(ins: +List<P.Inlet>, +us: +List<B.Tile>, +k: Nat, n: Nat, +l: B.Lead, +e: LeadAt(B.leads_of(B.leads(ins, us, k)), n, l)) -> LeadOf(ins, us, k, B.extra_of(B.leads(ins, us, k)), l):
  match ins:
    case Nil{}:
      Empty.absurd(LeadOf(Nil{}, us, k, B.extra_of(B.leads(Nil{}, us, k)), l), no_lead(n, l, e))
    case Con{P.Inlet{+x, +y, +s, +i, +w}, +r}:
      +p = {P.Inlet{x, y, s, i, w} : P.Inlet}
      +h = PF.lead1(us, k, x, y, s, i, w)
      +en = B.entry_kind(B.find(us, 0n, 4n+x, 4n+y), s, w)
      +fi = B.find(us, 0n, 4n+x, 4n+y)
      +rest = B.leads(r, us, B.next(h, k))
      +e1 = {(%PF.join_leads(h, k, rest) : LeadAt(_, n, l)
        e) : LeadAt(PF.led_lead(h) <> B.leads_of(rest), n, l)}
      %Equal.sym(+List<B.Tile>, B.extra_of(B.join(h, k, rest)), B.cons_tile(PF.led_extra(h), B.extra_of(rest)), PF.join_extra(h, k, rest)) : LeadOf(p <> r, us, k, _, l)
      %Equal.sym(Maybe<&2, B.Tile>, PF.led_extra(h), ext(en, x, y, s), led_ext(en, fi, k, x, y, s, i, w)) : LeadOf(p <> r, us, k, B.cons_tile(_, B.extra_of(rest)), l)
      lead_split(n, p, r, us, k, l, B.extra_of(rest), B.leads_of(rest), PF.led_lead(h), e1, {==},
        +m => +a => (%next_ext(en, fi, k, x, y, s, i, w) : LeadOf(r, us, _, B.extra_of(rest), l)
          lead_at(r, us, B.next(h, k), m, l, a)))

# ---- Grouped by item ----

def up_lead(-h: B.Lead, -r: +List<B.Lead>, -l: B.Lead, a: &i:Nat -> LeadAt(r, i, l)) -> (&i:Nat -> LeadAt(h <> r, i, l)):
  (i, e) = a
  (1n+i, e)

def keep_at(yes: Bool, n: Nat, +l: B.Lead, +h: B.Lead, -r: +List<B.Lead>, +g: +List<B.Lead>, +e: LeadAt(B.keep(yes, h, g), n, l), ih: @m:Nat -> LeadAt(g, m, l) -> (&i:Nat -> LeadAt(r, i, l))) -> (&i:Nat -> LeadAt(h <> r, i, l)):
  match yes n:
    case True{} 0n:
      (0n, e)
    case True{} 1n++m:
      up_lead(h, r, l, ih(m)(e))
    case False{} +n:
      up_lead(h, r, l, ih(n)(e))

def group_at(ls: +List<B.Lead>, +i: M.Item, +w: Bool, +n: Nat, +l: B.Lead, +e: LeadAt(B.group(ls, i, w), n, l)) -> (&m:Nat -> LeadAt(ls, m, l)):
  match ls:
    case Nil{}:
      Empty.absurd((&m:Nat -> LeadAt(Nil{}, m, l)), no_lead(n, l, e))
    case Con{+h, +r}:
      keep_at(Bool.not(Bool.xor(M.same_item(B.lead_item(h), i), w)), n, l, h, r, B.group(r, i, w), e, +m => +a => group_at(r, i, w, m, l, a))

def either_at(xs: +List<B.Lead>, n: Nat, +ys: +List<B.Lead>, +l: B.Lead, -Z: Type, +e: LeadAt(List.append(&2, B.Lead, xs, ys), n, l), f: @m:Nat -> LeadAt(xs, m, l) -> Z, g: @m:Nat -> LeadAt(ys, m, l) -> Z) -> Z:
  match xs n:
    case Nil{} n:
      g(n)(e)
    case Con{x, r} 0n:
      f(0n)(e)
    case Con{x, +r} 1n++m:
      either_at(r, m, ys, l, Z, e, k => a => f(1n+k)(a), g)

def grouped_at(+ls: +List<B.Lead>, +n: Nat, +l: B.Lead, +e: LeadAt(B.grouped(ls), n, l)) -> (&m:Nat -> LeadAt(ls, m, l)):
  +i = B.first_item(ls)
  either_at(B.group(ls, i, True{}), n, B.group(ls, i, False{}), l, (&m:Nat -> LeadAt(ls, m, l)), e, +m => +a => group_at(ls, i, True{}, m, l, a), +m => +a => group_at(ls, i, False{}, m, l, a))

def back_more(-h: B.Lead, -r: +List<B.Lead>, -q: B.Tile, a: &n:Nat -> (&l:B.Lead -> (LeadAt(r, n, l) & {PF.back_tile(l) == q : B.Tile}))) -> (&n:Nat -> (&l:B.Lead -> (LeadAt(h <> r, n, l) & {PF.back_tile(l) == q : B.Tile}))):
  (n, x) = a
  (1n+n, x)

def backs_at(ls: +List<B.Lead>, j: Nat, +q: B.Tile, +e: At(B.backs(ls), j, q)) -> (&n:Nat -> (&l:B.Lead -> (LeadAt(ls, n, l) & {PF.back_tile(l) == q : B.Tile}))):
  match ls j:
    case Nil{} +j:
      Empty.absurd((&n:Nat -> (&l:B.Lead -> (LeadAt(Nil{}, n, l) & {PF.back_tile(l) == q : B.Tile}))), no_some(q, get_nil(j, q, e)))
    case Con{B.Lead{+i, +en, +at, +d, +w}, r} 0n:
      (0n, (B.Lead{i, en, at, d, w}, ({==}, some_eq(B.outside(B.Conveyor{}, at, d, None{}), q, e))))
    case Con{B.Lead{+i, +en, +at, +d, +w}, +r} 1n++k:
      back_more(B.Lead{i, en, at, d, w}, r, q, backs_at(r, k, q, e))

def lead_entry(l: B.Lead) -> Maybe<&2, Nat>:
  match l:
    case B.Lead{i, e, at, d, w}:
      e

def lead_dir(l: B.Lead) -> Game.Rot:
  match l:
    case B.Lead{i, e, at, d, w}:
      d

def FedBy(-ls: +List<B.Lead>, +ts: +List<B.Tile>, +item: M.Item, +b: Stop) -> Type:
  &n:Nat -> (&l:B.Lead -> (LeadAt(ls, n, l) & M.Yes(M.same_item(B.lead_item(l), item) && fed_here(lead_entry(l), ts, lead_dir(l), b))))

def fed_more(-h: B.Lead, -r: +List<B.Lead>, +ts: +List<B.Tile>, +item: M.Item, +b: Stop, a: FedBy(r, ts, item, b)) -> FedBy(h <> r, ts, item, b):
  (n, x) = a
  (1n+n, x)

# A feed that enters at b is some inlet's.
def fed_lead(ls: +List<B.Lead>, +k: Nat, +ts: +List<B.Tile>, +item: M.Item, +b: Stop, +h: M.Yes(fed_at(B.feeds_of(ls, k), ts, item, b))) -> FedBy(ls, ts, item, b):
  match ls:
    case Nil{}:
      Empty.absurd(FedBy(Nil{}, ts, item, b), M.clash(h))
    case Con{B.Lead{+i, +en, +at, +d, +w}, +r}:
      +l = {B.Lead{i, en, at, d, w} : B.Lead}
      or_do(M.same_item(i, item) && fed_here(en, ts, d, b), fed_at(B.feeds_of(r, 1n+k), ts, item, b), FedBy(l <> r, ts, item, b), h,
        a => (0n, (l, ({==}, a))), +a => fed_more(l, r, ts, item, b, fed_lead(r, {1n+k : Nat}, ts, item, b, a)))

# ---- Outside the outlets ----

def out_tile(o: P.Outlet) -> B.Tile:
  match o:
    case P.Outlet{+x, +y, +d}:
      B.outside(B.Conveyor{}, spot_out(x, y, d, G1{}), d, None{})

def void_tile(o: P.Outlet, +g: Gap) -> B.Tile:
  match o:
    case P.Outlet{+x, +y, +d}:
      B.outside(B.Void{}, spot_out(x, y, d, g), d, None{})

def Drained(-outs: +List<P.Outlet>, -vs: +List<B.Tile>, -q: B.Tile) -> Type:
  &n:Nat -> (&o:P.Outlet -> (OutAt(outs, n, o) & ({out_tile(o) == q : B.Tile} & (&v:Nat -> At(vs, v, void_tile(o, G2{}))))))

def drained_more(-u: P.Outlet, -r: +List<P.Outlet>, -t: B.Tile, -vs: +List<B.Tile>, -q: B.Tile, x: Drained(r, vs, q)) -> Drained(u <> r, t <> vs, q):
  (n, a) = x
  (o, b) = a
  (f, g) = b
  (h, i) = g
  (v, k) = i
  (1n+n, (o, (f, (h, (1n+v, k)))))

def drain_go(c: Bool, j: Nat, rest: B.Drains, +x: Nat, +y: Nat, +d: Game.Rot, -r: +List<P.Outlet>, +q: B.Tile, +e: At(B.drain_extra(B.drain(c, 4n+x, 4n+y, d, rest)), j, q), ih: @i:Nat -> At(B.drain_extra(rest), i, q) -> Drained(r, B.voids_of(rest), q)) ->
    Drained(P.Outlet{x, y, d} <> r, B.voids_of(B.drain(c, 4n+x, 4n+y, d, rest)), q):
  match c j rest:
    case True{} +j B.Drains{+es, +vs}:
      drained_more(P.Outlet{x, y, d}, r, B.outside(B.Void{}, B.ahead(4n+x, 4n+y, d, 1n), d, None{}), vs, q, ih(j)(e))
    case False{} 0n B.Drains{+es, +vs}:
      (0n, (P.Outlet{x, y, d}, ({==}, (some_eq(B.outside(B.Conveyor{}, B.ahead(4n+x, 4n+y, d, 1n), d, None{}), q, e), (0n, {==})))))
    case False{} 1n++i B.Drains{+es, +vs}:
      drained_more(P.Outlet{x, y, d}, r, B.outside(B.Void{}, B.ahead(4n+x, 4n+y, d, 2n), d, None{}), vs, q, ih(i)(e))

def drain_at(outs: +List<P.Outlet>, +us: +List<B.Tile>, +j: Nat, +q: B.Tile, +e: At(B.drain_extra(B.drains(outs, us)), j, q)) -> Drained(outs, B.voids_of(B.drains(outs, us)), q):
  match outs:
    case Nil{}:
      Empty.absurd(Drained(Nil{}, Nil{}, q), no_some(q, get_nil(j, q, e)))
    case Con{P.Outlet{+x, +y, +d}, +r}:
      drain_go(B.faces_out(B.find(us, 0n, 4n+x, 4n+y), d), j, B.drains(r, us), x, y, d, r, q, e, +i => +a => drain_at(r, us, i, q, a))

def Voided(-outs: +List<P.Outlet>, -q: B.Tile) -> Type:
  &n:Nat -> (&o:P.Outlet -> (&g:Gap -> (OutAt(outs, n, o) & {void_tile(o, g) == q : B.Tile})))

def void_more(-u: P.Outlet, -r: +List<P.Outlet>, -q: B.Tile, a: Voided(r, q)) -> Voided(u <> r, q):
  (n, x) = a
  (1n+n, x)

def void_go(c: Bool, j: Nat, rest: B.Drains, +x: Nat, +y: Nat, +d: Game.Rot, -r: +List<P.Outlet>, +q: B.Tile, +e: At(B.voids_of(B.drain(c, 4n+x, 4n+y, d, rest)), j, q), ih: @i:Nat -> At(B.voids_of(rest), i, q) -> Voided(r, q)) ->
    Voided(P.Outlet{x, y, d} <> r, q):
  match c j rest:
    case True{} 0n B.Drains{+es, +vs}:
      (0n, (P.Outlet{x, y, d}, (G1{}, ({==}, some_eq(B.outside(B.Void{}, B.ahead(4n+x, 4n+y, d, 1n), d, None{}), q, e)))))
    case True{} 1n++i B.Drains{+es, +vs}:
      void_more(P.Outlet{x, y, d}, r, q, ih(i)(e))
    case False{} 0n B.Drains{+es, +vs}:
      (0n, (P.Outlet{x, y, d}, (G2{}, ({==}, some_eq(B.outside(B.Void{}, B.ahead(4n+x, 4n+y, d, 2n), d, None{}), q, e)))))
    case False{} 1n++i B.Drains{+es, +vs}:
      void_more(P.Outlet{x, y, d}, r, q, ih(i)(e))

def voids_at(outs: +List<P.Outlet>, +us: +List<B.Tile>, +j: Nat, +q: B.Tile, +e: At(B.voids_of(B.drains(outs, us)), j, q)) -> Voided(outs, q):
  match outs:
    case Nil{}:
      Empty.absurd(Voided(Nil{}, q), no_some(q, get_nil(j, q, e)))
    case Con{P.Outlet{+x, +y, +d}, +r}:
      void_go(B.faces_out(B.find(us, 0n, 4n+x, 4n+y), d), j, B.drains(r, us), x, y, d, r, q, e, +i => +a => voids_at(r, us, i, q, a))

# ---- The ports ----

def shift_one(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      B.Tile{b, 4n+x, 4n+y, rot, set, B.shift_to(to), B.shift_links(ls)}

def shift_at(ts: +List<B.Tile>, i: Nat, +t: B.Tile, +e: At(ts, i, t)) -> At(B.shift(ts), i, shift_one(t)):
  match ts i:
    case Nil{} 0n:
      Empty.absurd(At(Nil{}, 0n, shift_one(t)), no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(At(Nil{}, 1n+j, shift_one(t)), no_some(t, e))
    case Con{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}, r} 0n:
      Equal.cong(B.Tile, Maybe<&2, B.Tile>, u => Some{shift_one(u)}, B.Tile{b, x, y, rot, set, to, ls}, t, some_eq(B.Tile{b, x, y, rot, set, to, ls}, t, e))
    case Con{B.Tile{b, x, y, rot, set, to, ls}, +r} 1n++j:
      shift_at(r, j, t, e)

def shift_block(t: B.Tile) -> {B.block_of(shift_one(t)) == B.block_of(t) : B.Block}:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      {==}

def shift_over(t: B.Tile, +x: Nat, +y: Nat, h: M.Yes(B.covers(t, x, y))) -> M.Yes(over_link(shift_one(t), Game.Link{4n+x, 4n+y})):
  match t:
    case B.Tile{b, u, v, rot, set, to, ls}:
      h

# The block of the print that the port at x, y on side s stands on.
def Port(-us: +List<B.Tile>, -b: B.Bounds, +x: Nat, +y: Nat, -s: Game.Rot) -> Type:
  &i:Nat -> (&t:B.Tile -> (At(us, i, t) & (M.Yes(over_link(t, Game.Link{4n+x, 4n+y})) & (M.Yes(B.is_port(B.block_of(t))) & M.Yes(B.looks_out(b, x, y, s))))))

def port_of(+ts: +List<B.Tile>, -b: B.Bounds, +x: Nat, +y: Nat, -s: Game.Rot, h: PF.Stand(ts, b, x, y, s)) -> Port(B.shift(ts), b, x, y, s):
  (+i, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (c, h4) = h3
  (p, h5) = h4
  (o, h6) = h5
  (i, (shift_one(t), (shift_at(ts, i, t, e), (shift_over(t, x, y, c), ((%Equal.sym(B.Block, B.block_of(shift_one(t)), B.block_of(t), shift_block(t)) : M.Yes(B.is_port(_))
    p), o)))))

def in_x(p: P.Inlet) -> Nat:
  match p:
    case P.Inlet{x, y, s, i, q}:
      x

def in_y(p: P.Inlet) -> Nat:
  match p:
    case P.Inlet{x, y, s, i, q}:
      y

def in_side(p: P.Inlet) -> Game.Rot:
  match p:
    case P.Inlet{x, y, s, i, q}:
      s

def inlet_or(m: Maybe<&2, P.Inlet>, +t: P.Inlet) -> P.Inlet:
  match m:
    case None{}:
      t
    case Some{u}:
      u

def inlet_eq(-a: P.Inlet, +b: P.Inlet, e: {Some{a} == Some{b} : Maybe<&2, P.Inlet>}) -> {a == b : P.Inlet}:
  Equal.cong(Maybe<&2, P.Inlet>, P.Inlet, m => inlet_or(m, b), Some{a}, Some{b}, e)

def some_in(m: Maybe<&2, P.Inlet>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{l}:
      True{}

def no_in(n: Nat, -l: P.Inlet, e: InAt(Nil{}, n, l)) -> Empty:
  match n:
    case 0n:
      M.clash((%e : {some_in(None{}) == some_in(_) : Bool}
        {==}))
    case 1n+m:
      M.clash((%e : {some_in(None{}) == some_in(_) : Bool}
        {==}))

def in_port(ins: +List<P.Inlet>, n: Nat, +ts: +List<B.Tile>, +b: B.Bounds, +p: P.Inlet, +e: InAt(ins, n, p), +ok: M.Yes(B.inlets_ok(ins, ts, b))) -> Port(B.shift(ts), b, in_x(p), in_y(p), in_side(p)):
  match ins n:
    case Nil{} +n:
      Empty.absurd(Port(B.shift(ts), b, in_x(p), in_y(p), in_side(p)), no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +s, +i, +q}, r} 0n:
      %inlet_eq(P.Inlet{x, y, s, i, q}, p, e) : Port(B.shift(ts), b, in_x(_), in_y(_), in_side(_))
      port_of(ts, b, x, y, s, PF.stand_in(B.find(ts, 0n, x, y), ts, b, x, y, s, i, q, {==}, PF.found(ts, 0n, ts, x, y, {==}), M.left(B.inlet_at(B.find(ts, 0n, x, y), b, x, y, s, i, q), B.inlets_ok(r, ts, b), ok)))
    case Con{P.Inlet{+x, +y, +s, +i, +q}, +r} 1n++m:
      in_port(r, m, ts, b, p, e, M.right(B.inlet_at(B.find(ts, 0n, x, y), b, x, y, s, i, q), B.inlets_ok(r, ts, b), ok))

def out_x(o: P.Outlet) -> Nat:
  match o:
    case P.Outlet{x, y, s}:
      x

def out_y(o: P.Outlet) -> Nat:
  match o:
    case P.Outlet{x, y, s}:
      y

def out_side(o: P.Outlet) -> Game.Rot:
  match o:
    case P.Outlet{x, y, s}:
      s

def outlet_or(m: Maybe<&2, P.Outlet>, +t: P.Outlet) -> P.Outlet:
  match m:
    case None{}:
      t
    case Some{u}:
      u

def outlet_eq(-a: P.Outlet, +b: P.Outlet, e: {Some{a} == Some{b} : Maybe<&2, P.Outlet>}) -> {a == b : P.Outlet}:
  Equal.cong(Maybe<&2, P.Outlet>, P.Outlet, m => outlet_or(m, b), Some{a}, Some{b}, e)

def some_out(m: Maybe<&2, P.Outlet>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{l}:
      True{}

def no_out(n: Nat, -l: P.Outlet, e: OutAt(Nil{}, n, l)) -> Empty:
  match n:
    case 0n:
      M.clash((%e : {some_out(None{}) == some_out(_) : Bool}
        {==}))
    case 1n+m:
      M.clash((%e : {some_out(None{}) == some_out(_) : Bool}
        {==}))

def out_port(outs: +List<P.Outlet>, n: Nat, +ts: +List<B.Tile>, +b: B.Bounds, +o: P.Outlet, +e: OutAt(outs, n, o), +ok: M.Yes(B.outlets_ok(outs, ts, b))) -> Port(B.shift(ts), b, out_x(o), out_y(o), out_side(o)):
  match outs n:
    case Nil{} +n:
      Empty.absurd(Port(B.shift(ts), b, out_x(o), out_y(o), out_side(o)), no_out(n, o, e))
    case Con{P.Outlet{+x, +y, +s}, r} 0n:
      %outlet_eq(P.Outlet{x, y, s}, o, e) : Port(B.shift(ts), b, out_x(_), out_y(_), out_side(_))
      port_of(ts, b, x, y, s, PF.stand_out(B.find(ts, 0n, x, y), ts, b, x, y, s, {==}, PF.found(ts, 0n, ts, x, y, {==}), M.left(B.outlet_at(B.find(ts, 0n, x, y), b, x, y, s), B.outlets_ok(r, ts, b), ok)))
    case Con{P.Outlet{+x, +y, +s}, +r} 1n++m:
      out_port(r, m, ts, b, o, e, M.right(B.outlet_at(B.find(ts, 0n, x, y), b, x, y, s), B.outlets_ok(r, ts, b), ok))

# ---- The site as a list ----

def moved(+tiles: +List<B.Tile>) -> +List<B.Tile>:
  B.shift(tiles)

def extras(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>) -> +List<B.Tile>:
  B.extra_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))

def drawn_out(+tiles: +List<B.Tile>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  B.drain_extra(B.drains(outs, B.shift(tiles)))

def back_leads(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>) -> +List<B.Lead>:
  B.grouped(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles)))))

def sinks(+tiles: +List<B.Tile>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  B.voids_of(B.drains(outs, B.shift(tiles)))

def ground(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  List.append(&2, B.Tile, B.shift(tiles), List.append(&2, B.Tile, extras(tiles, ins), List.append(&2, B.Tile, drawn_out(tiles, outs),
    List.append(&2, B.Tile, B.backs(back_leads(tiles, ins)), sinks(tiles, outs)))))

# The blocks from here on are supply belts and sinks: nothing that is on a list.
def low(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Nat:
  Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(extras(tiles, ins)), B.tlen(drawn_out(tiles, outs))))

def feeds_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Feed>:
  B.feeds_of(back_leads(tiles, ins), low(tiles, ins, outs))

# What legality gives.
def World(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Data:
  M.Both(M.Yes(B.apart(ground(tiles, ins, outs))), M.Both(M.Yes(B.all_modelled(tiles)), M.Both(M.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), M.Yes(B.outlets_ok(outs, tiles, B.bounds(tiles))))))

def world_apart(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, w: World(tiles, ins, outs)) -> M.Yes(B.apart(ground(tiles, ins, outs))):
  (a, r) = w
  a

def world_model(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, w: World(tiles, ins, outs)) -> M.Yes(B.all_modelled(tiles)):
  (a, r) = w
  (b, c) = r
  b

def world_ins(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, w: World(tiles, ins, outs)) -> M.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))):
  (a, r) = w
  (b, c) = r
  (i, o) = c
  i

def world_outs(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, w: World(tiles, ins, outs)) -> M.Yes(B.outlets_ok(outs, tiles, B.bounds(tiles))):
  (a, r) = w
  (b, c) = r
  (i, o) = c
  o

def at_left(xs: +List<B.Tile>, i: Nat, -ys: +List<B.Tile>, +t: B.Tile, +e: At(xs, i, t)) -> At(List.append(&2, B.Tile, xs, ys), i, t):
  match xs i:
    case Nil{} 0n:
      Empty.absurd(At(ys, 0n, t), no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(At(ys, 1n+j, t), no_some(t, e))
    case Con{x, r} 0n:
      e
    case Con{x, +r} 1n+j:
      at_left(r, j, ys, t, e)

def at_right(xs: +List<B.Tile>, -ys: +List<B.Tile>, +j: Nat, -t: B.Tile, +e: At(ys, j, t)) -> At(List.append(&2, B.Tile, xs, ys), Nat.add(B.tlen(xs), j), t):
  match xs:
    case Nil{}:
      e
    case Con{x, +r}:
      at_right(r, ys, j, t, e)

def at_short(xs: +List<B.Tile>, i: Nat, +t: B.Tile, +e: At(xs, i, t)) -> M.Yes(Nat.is_lt(i, B.tlen(xs))):
  match xs i:
    case Nil{} 0n:
      Empty.absurd(M.Yes(Nat.is_lt(0n, 0n)), no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(Nat.is_lt(1n+j, 0n)), no_some(t, e))
    case Con{x, r} 0n:
      {==}
    case Con{x, +r} 1n+j:
      at_short(r, j, t, e)

def split_at(xs: +List<B.Tile>, i: Nat, +ys: +List<B.Tile>, +t: B.Tile, -Z: Nat -> Type, +e: At(List.append(&2, B.Tile, xs, ys), i, t), f: @u:Unit -> At(xs, i, t) -> Z(i), g: @j:Nat -> At(ys, j, t) -> {Nat.add(B.tlen(xs), j) == i : Nat} -> Z(i)) -> Z(i):
  match xs i:
    case Nil{} +i:
      g(i)(e)({==})
    case Con{x, r} 0n:
      f(Unit{})(e)
    case Con{x, +r} 1n++k:
      split_at(r, k, ys, t, z => Z(1n+z), e, u => a => f(u)(a), j => a => +q => g(j)(a)(Equal.cong(Nat, Nat, n => 1n+n, Nat.add(B.tlen(r), j), k, q)))

# ---- What an inlet is fed from ----

def belt_spot(m: Maybe<&2, B.Spot>, +s: Game.Rot) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, set, to, ls}}}:
      B.is_belt(b) && P.same_rot(rot, B.back(s))

# A belt just outside, or a bridge or phase conveyor two tiles away, or nothing before a belt that
# points in.
def entry_ok(e: B.Entry, +f: Maybe<&2, B.Spot>, +s: Game.Rot) -> Bool:
  match e:
    case B.Direct{}:
      belt_spot(f, s)
    case B.Pushed{b}:
      B.is_belt(b)
    case B.Beamed{b}:
      is_span(b)

def belt_entry_ok(a: Bool, b: B.Block, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +s: Game.Rot, +c: B.Block, +h: M.Yes(B.is_belt(c)), +g: M.Yes(B.is_belt(b)), +e: {P.same_rot(rot, B.back(s)) == a : Bool}) ->
    M.Yes(entry_ok(B.belt_entry(a, c), Some{B.Spot{k, B.Tile{b, x, y, rot, set, to, ls}}}, s)):
  match a:
    case True{}:
      M.joined(B.is_belt(b), P.same_rot(rot, B.back(s)), g, e)
    case False{}:
      h

def bridge_entry_ok(a: Bool, +c: B.Block, +f: Maybe<&2, B.Spot>, +s: Game.Rot, +h: M.Yes(is_span(c))) -> M.Yes(entry_ok(B.bridge_entry(a, c), f, s)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def entry_fine(f: Maybe<&2, B.Spot>, +s: Game.Rot, +q: Rate.Rate) -> M.Yes(entry_ok(B.entry_kind(f, s, q), f, s)):
  match f:
    case None{}:
      {==}
    case Some{B.Spot{+k, B.Tile{b, +x, +y, +rot, +set, +to, +ls}}}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          belt_entry_ok(P.same_rot(rot, B.back(s)), B.Conveyor{}, k, x, y, rot, set, to, ls, s, B.Conveyor{}, {==}, {==}, {==})
        case B.Titanium{}:
          belt_entry_ok(P.same_rot(rot, B.back(s)), B.Titanium{}, k, x, y, rot, set, to, ls, s, B.Titanium{}, {==}, {==}, {==})
        case B.Armored{}:
          belt_entry_ok(P.same_rot(rot, B.back(s)), B.Armored{}, k, x, y, rot, set, to, ls, s, B.Armored{}, {==}, {==}, {==})
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          bridge_entry_ok(B.no_link(to), B.Bridge{}, Some{B.Spot{k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}}}, s, {==})
        case B.Phase{}:
          bridge_entry_ok(B.no_link(to) || B.fast(q), B.Phase{}, Some{B.Spot{k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}}}, s, {==})
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def port_cell(+x: Nat, +y: Nat) -> Game.Link:
  Game.Link{4n+x, 4n+y}

def entry_in_ok(p: P.Inlet, +us: +List<B.Tile>) -> M.Yes(entry_ok(entry_in(us, p), find_at(us, port_cell(in_x(p), in_y(p)), 0n), in_side(p))):
  match p:
    case P.Inlet{+x, +y, +s, i, +q}:
      entry_fine(B.find(us, 0n, 4n+x, 4n+y), s, q)

def ext_is(p: P.Inlet, +us: +List<B.Tile>) -> {ext_in(us, p) == ext(entry_in(us, p), in_x(p), in_y(p), in_side(p)) : Maybe<&2, B.Tile>}:
  match p:
    case P.Inlet{x, y, s, i, q}:
      {==}

# The belt b outside an inlet, and the bridge or phase conveyor b.
def in_tile(+b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot) -> B.Tile:
  B.outside(b, spot_out(x, y, s, G1{}), B.back(s), None{})

def far_tile(+b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot) -> B.Tile:
  B.outside(b, spot_out(x, y, s, G2{}), B.back(s), Some{port_cell(x, y)})

def Ext(+x: Nat, +y: Nat, +s: Game.Rot, -q: B.Tile) -> Type:
  (&b:B.Block -> (M.Yes(B.is_belt(b)) & {in_tile(b, x, y, s) == q : B.Tile})) | (&b:B.Block -> (M.Yes(is_span(b)) & {far_tile(b, x, y, s) == q : B.Tile}))

def ext_view(e: B.Entry, -f: Maybe<&2, B.Spot>, +x: Nat, +y: Nat, +s: Game.Rot, +q: B.Tile, +ok: M.Yes(entry_ok(e, f, s)), +h: {ext(e, x, y, s) == Some{q} : Maybe<&2, B.Tile>}) -> Ext(x, y, s, q):
  match e:
    case B.Direct{}:
      Empty.absurd(Ext(x, y, s, q), no_some(q, h))
    case B.Pushed{+b}:
      Inl{(b, (ok, some_eq(in_tile(b, x, y, s), q, h)))}
    case B.Beamed{+b}:
      Inr{(b, (ok, some_eq(far_tile(b, x, y, s), q, h)))}

def ext_ways(+p: P.Inlet, +us: +List<B.Tile>, +q: B.Tile, +h: {ext_in(us, p) == Some{q} : Maybe<&2, B.Tile>}) -> Ext(in_x(p), in_y(p), in_side(p), q):
  ext_view(entry_in(us, p), find_at(us, port_cell(in_x(p), in_y(p)), 0n), in_x(p), in_y(p), in_side(p), q, entry_in_ok(p, us), (%ext_is(p, us) : {_ == Some{q} : Maybe<&2, B.Tile>}
    h))

# ---- The supply belts ----

def gap_of(e: B.Entry) -> Gap:
  match e:
    case B.Direct{}:
      G1{}
    case B.Pushed{b}:
      G2{}
    case B.Beamed{b}:
      G3{}

def back_go(e: B.Entry, -f: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +s: Game.Rot, -i: M.Item, -q: Rate.Rate) -> {PF.back_tile(PF.led_lead(B.led(e, f, k, 4n+x, 4n+y, s, i, q))) == B.outside(B.Conveyor{}, spot_out(x, y, s, gap_of(e)), B.back(s), None{}) : B.Tile}:
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{b}:
      {==}
    case B.Beamed{b}:
      {==}

def supply_tile(+x: Nat, +y: Nat, +s: Game.Rot, +g: Gap) -> B.Tile:
  B.outside(B.Conveyor{}, spot_out(x, y, s, g), B.back(s), None{})

def back_is(p: P.Inlet, +us: +List<B.Tile>, +c: Nat) -> {PF.back_tile(lead_in(us, p, c)) == supply_tile(in_x(p), in_y(p), in_side(p), gap_of(entry_in(us, p))) : B.Tile}:
  match p:
    case P.Inlet{+x, +y, +s, +i, +q}:
      back_go(B.entry_kind(B.find(us, 0n, 4n+x, 4n+y), s, q), B.find(us, 0n, 4n+x, 4n+y), c, x, y, s, i, q)

def same_link(a: Game.Link, b: Game.Link) -> Bool:
  match a b:
    case Game.Link{x, y} Game.Link{u, v}:
      Nat.is_eq(x, u) && Nat.is_eq(y, v)

def self_in(+a: Nat) -> M.Yes(M.inside(a, a, 1n)):
  M.joined(Nat.is_le(a, a), Nat.is_lt(a, Nat.add(a, 1n)), A.le_refl(a), (%Equal.sym(Nat, Nat.add(a, 1n), 1n+a, PF.add_one(a)) : M.Yes(Nat.is_lt(a, _))
    A.lt_succ(a)))

# A 1x1 block covers its own cell.
def self_over(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +one: {B.size(b) == 1n : Nat}) -> M.Yes(over_link(B.outside(b, l, r, to), l)):
  match l:
    case Game.Link{+x, +y}:
      %Equal.sym(Nat, B.size(b), 1n, one) : M.Yes(M.inside(x, x, _) && M.inside(y, y, _))
      M.joined(M.inside(x, x, 1n), M.inside(y, y, 1n), self_in(x), self_in(y))

def belt_one(b: B.Block, +h: M.Yes(B.is_belt(b))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.size(B.Smelter{}) == 1n : Nat}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 1n : Nat}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 1n : Nat}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 1n : Nat}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.size(B.Bridge{}) == 1n : Nat}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.size(B.Phase{}) == 1n : Nat}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 1n : Nat}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 1n : Nat}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 1n : Nat}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 1n : Nat}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 1n : Nat}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 1n : Nat}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == 1n : Nat}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 1n : Nat}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 1n : Nat}, M.clash(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}

def span_one(b: B.Block, +h: M.Yes(is_span(b))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.size(B.Smelter{}) == 1n : Nat}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 1n : Nat}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == 1n : Nat}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == 1n : Nat}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == 1n : Nat}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 1n : Nat}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 1n : Nat}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 1n : Nat}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 1n : Nat}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 1n : Nat}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 1n : Nat}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 1n : Nat}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 1n : Nat}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == 1n : Nat}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 1n : Nat}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 1n : Nat}, M.clash(h))
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}

def near_cell(s: Game.Rot, +x: Nat, +y: Nat) -> {step_link(spot_out(x, y, s, G1{}), B.back(s)) == port_cell(x, y) : Game.Link}:
  match s:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def mid_cell(s: Game.Rot, +x: Nat, +y: Nat) -> {step_link(spot_out(x, y, s, G2{}), B.back(s)) == spot_out(x, y, s, G1{}) : Game.Link}:
  match s:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def far_cell(s: Game.Rot, +x: Nat, +y: Nat) -> {step_link(spot_out(x, y, s, G3{}), B.back(s)) == spot_out(x, y, s, G2{}) : Game.Link}:
  match s:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def next_cell(s: Game.Rot, +x: Nat, +y: Nat) -> {step_link(spot_out(x, y, s, G1{}), s) == spot_out(x, y, s, G2{}) : Game.Link}:
  match s:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

# The block in front of a supply belt has a lower number than all supply belts.
def Ahead(+ts: +List<B.Tile>, +m: Nat, +l: Game.Link) -> Type:
  &k:Nat -> (&u:B.Tile -> (At(ts, k, u) & (M.Yes(over_link(u, l)) & M.Yes(Nat.is_lt(k, m)))))

def ahead_pack(+ts: +List<B.Tile>, +m: Nat, +l: Game.Link, +c: Nat, +q: B.Tile, a: At(ts, c, q) & M.Yes(Nat.is_lt(c, m)), +h: M.Yes(over_link(q, l))) -> Ahead(ts, m, l):
  (e, f) = a
  (c, (q, (e, (h, f))))

def ahead_go(e: B.Entry, +f: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +m: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +c: Nat, +ok: M.Yes(entry_ok(e, f, s)), own: Ahead(ts, m, port_cell(x, y)), out: @q:B.Tile -> {ext(e, x, y, s) == Some{q} : Maybe<&2, B.Tile>} -> (At(ts, c, q) & M.Yes(Nat.is_lt(c, m)))) -> Ahead(ts, m, step_link(spot_out(x, y, s, gap_of(e)), B.back(s))):
  match e:
    case B.Direct{}:
      %Equal.sym(Game.Link, step_link(spot_out(x, y, s, G1{}), B.back(s)), port_cell(x, y), near_cell(s, x, y)) : Ahead(ts, m, _)
      own
    case B.Pushed{+b}:
      %Equal.sym(Game.Link, step_link(spot_out(x, y, s, G2{}), B.back(s)), spot_out(x, y, s, G1{}), mid_cell(s, x, y)) : Ahead(ts, m, _)
      ahead_pack(ts, m, spot_out(x, y, s, G1{}), c, in_tile(b, x, y, s), out(in_tile(b, x, y, s))({==}), self_over(spot_out(x, y, s, G1{}), b, B.back(s), None{}, belt_one(b, ok)))
    case B.Beamed{+b}:
      %Equal.sym(Game.Link, step_link(spot_out(x, y, s, G3{}), B.back(s)), spot_out(x, y, s, G2{}), far_cell(s, x, y)) : Ahead(ts, m, _)
      ahead_pack(ts, m, spot_out(x, y, s, G2{}), c, far_tile(b, x, y, s), out(far_tile(b, x, y, s))({==}), self_over(spot_out(x, y, s, G2{}), b, B.back(s), Some{port_cell(x, y)}, span_one(b, ok)))

def lt_more(+a: Nat, +b: Nat, +c: Nat, +h: M.Yes(Nat.is_lt(a, b))) -> M.Yes(Nat.is_lt(a, Nat.add(b, c))):
  A.lt_le_trans(a, b, Nat.add(b, c), h, A.le_add_r(b, c))

def extra_low(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +e: At(extras(tiles, ins), j, q)) -> M.Yes(Nat.is_lt(Nat.add(B.tlen(B.shift(tiles)), j), low(tiles, ins, outs))):
  A.add_lt_add_l(B.tlen(B.shift(tiles)), j, Nat.add(B.tlen(extras(tiles, ins)), B.tlen(drawn_out(tiles, outs))), lt_more(j, B.tlen(extras(tiles, ins)), B.tlen(drawn_out(tiles, outs)), at_short(extras(tiles, ins), j, q, e)))

def drawn_low(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +e: At(drawn_out(tiles, outs), j, q)) -> M.Yes(Nat.is_lt(Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(extras(tiles, ins)), j)), low(tiles, ins, outs))):
  A.add_lt_add_l(B.tlen(B.shift(tiles)), Nat.add(B.tlen(extras(tiles, ins)), j), Nat.add(B.tlen(extras(tiles, ins)), B.tlen(drawn_out(tiles, outs))),
    A.add_lt_add_l(B.tlen(extras(tiles, ins)), j, B.tlen(drawn_out(tiles, outs)), at_short(drawn_out(tiles, outs), j, q, e)))

def back_high(+a: Nat, +b: Nat, +c: Nat, +j: Nat) -> M.Yes(Nat.is_le(Nat.add(a, Nat.add(b, c)), Nat.add(a, Nat.add(b, Nat.add(c, j))))):
  A.add_le_add_l(a, Nat.add(b, c), Nat.add(b, Nat.add(c, j)), A.add_le_add_l(b, c, Nat.add(c, j), A.le_add_r(c, j)))

def extra_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +e: At(extras(tiles, ins), j, q)) -> At(ground(tiles, ins, outs), Nat.add(B.tlen(B.shift(tiles)), j), q):
  +more = List.append(&2, B.Tile, drawn_out(tiles, outs), List.append(&2, B.Tile, B.backs(back_leads(tiles, ins)), sinks(tiles, outs)))
  at_right(B.shift(tiles), List.append(&2, B.Tile, extras(tiles, ins), more), j, q, at_left(extras(tiles, ins), j, more, q, e))

# An inlet's outside block has the number its feed enters at.
def Fits(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +n: Nat, +k: Nat, +c: Nat) -> Data:
  match m:
    case None{}:
      Unit
    case Some{q}:
      M.Both(At(ts, c, q), M.Both(M.Yes(Nat.is_lt(c, k)), M.Yes(Nat.is_le(n, c))))

def fits_of(m: Maybe<&2, B.Tile>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +c: Nat, h: Numb(m, extras(tiles, ins), B.tlen(B.shift(tiles)), c)) -> Fits(m, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), low(tiles, ins, outs), c):
  match m:
    case None{}:
      Unit{}
    case Some{+q}:
      (+j, r) = h
      (+e, +a) = r
      +n = B.tlen(B.shift(tiles))
      %Equal.sym(Nat, c, Nat.add(n, j), Equal.trans(Nat, c, Nat.add(j, n), Nat.add(n, j), e, A.add_comm(j, n))) : Fits(Some{q}, ground(tiles, ins, outs), n, low(tiles, ins, outs), _)
      (extra_here(tiles, ins, outs, j, q, a), (extra_low(tiles, ins, outs, j, q, a), A.le_add_r(n, j)))

def fits_get(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +n: Nat, +k: Nat, +c: Nat, +q: B.Tile, +e: {m == Some{q} : Maybe<&2, B.Tile>}, h: Fits(m, ts, n, k, c)) -> (At(ts, c, q) & M.Yes(Nat.is_lt(c, k))):
  match m:
    case None{}:
      Empty.absurd((At(ts, c, q) & M.Yes(Nat.is_lt(c, k))), no_some(q, e))
    case Some{+t}:
      (a, r) = h
      (b, z) = r
      ((%some_eq(t, q, e) : At(ts, c, _)
        a), b)

# ---- Every block of the site ----

# j is a belt outside an inlet; a bridge or phase conveyor outside one; a conveyor outside an
# outlet, with a sink in front; a supply belt; or a sink.
def BeltIn(+ins: +List<P.Inlet>, -q: B.Tile) -> Type:
  &n:Nat -> (&p:P.Inlet -> (InAt(ins, n, p) & (&b:B.Block -> (M.Yes(B.is_belt(b)) & {in_tile(b, in_x(p), in_y(p), in_side(p)) == q : B.Tile}))))

def SpanIn(+ins: +List<P.Inlet>, -q: B.Tile) -> Type:
  &n:Nat -> (&p:P.Inlet -> (InAt(ins, n, p) & (&b:B.Block -> (M.Yes(is_span(b)) & {far_tile(b, in_x(p), in_y(p), in_side(p)) == q : B.Tile}))))

def BeltOut(+outs: +List<P.Outlet>, +ts: +List<B.Tile>, -q: B.Tile) -> Type:
  &n:Nat -> (&o:P.Outlet -> (OutAt(outs, n, o) & ({out_tile(o) == q : B.Tile} & (&v:Nat -> At(ts, v, void_tile(o, G2{}))))))

def Supply(+ins: +List<P.Inlet>, +us: +List<B.Tile>, +ts: +List<B.Tile>, +m: Nat, -q: B.Tile) -> Type:
  &n:Nat -> (&p:P.Inlet -> (InAt(ins, n, p) & ({supply_tile(in_x(p), in_y(p), in_side(p), gap_of(entry_in(us, p))) == q : B.Tile} &
    Ahead(ts, m, step_link(spot_out(in_x(p), in_y(p), in_side(p), gap_of(entry_in(us, p))), B.back(in_side(p)))))))

def Role(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, -q: B.Tile) -> Type:
  (At(B.shift(tiles), j, q) & M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles))))) |
    ((M.Both(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), M.Yes(Nat.is_lt(j, low(tiles, ins, outs)))) & (BeltIn(ins, q) | (SpanIn(ins, q) | BeltOut(outs, ground(tiles, ins, outs), q)))) |
      ((M.Yes(Nat.is_le(low(tiles, ins, outs), j)) & Supply(ins, B.shift(tiles), ground(tiles, ins, outs), low(tiles, ins, outs), q)) | Voided(outs, q)))

def role_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +n: Nat, +p: P.Inlet, +e: InAt(ins, n, p), +lo: M.Both(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), M.Yes(Nat.is_lt(j, low(tiles, ins, outs)))), x: Ext(in_x(p), in_y(p), in_side(p), q)) -> Role(tiles, ins, outs, j, q):
  match x:
    case Inl{b}:
      Inr{Inl{(lo, Inl{(n, (p, (e, b)))})}}
    case Inr{b}:
      Inr{Inl{(lo, Inr{Inl{(n, (p, (e, b)))}})}}

def role_extra(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +lo: M.Both(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), M.Yes(Nat.is_lt(j, low(tiles, ins, outs)))), x: ExtraOf(ins, B.shift(tiles), q)) -> Role(tiles, ins, outs, j, q):
  (+n, a) = x
  (+p, b) = a
  (+e, +h) = b
  role_ext(tiles, ins, outs, j, q, n, p, e, lo, ext_ways(p, B.shift(tiles), q, h))

def role_drain(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +lo: M.Both(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), M.Yes(Nat.is_lt(j, low(tiles, ins, outs)))), x: Drained(outs, sinks(tiles, outs), q)) -> Role(tiles, ins, outs, j, q):
  (n, a) = x
  (+o, b) = a
  (e, c) = b
  (h, d) = c
  (+v, i) = d
  +us = B.shift(tiles)
  +bs = B.backs(back_leads(tiles, ins))
  +vs = sinks(tiles, outs)
  +k = Nat.add(B.tlen(us), Nat.add(B.tlen(extras(tiles, ins)), Nat.add(B.tlen(drawn_out(tiles, outs)), Nat.add(B.tlen(bs), v))))
  Inr{Inl{(lo, Inr{Inr{(n, (o, (e, (h, (k, at_right(us, List.append(&2, B.Tile, extras(tiles, ins), List.append(&2, B.Tile, drawn_out(tiles, outs), List.append(&2, B.Tile, bs, vs))), Nat.add(B.tlen(extras(tiles, ins)), Nat.add(B.tlen(drawn_out(tiles, outs)), Nat.add(B.tlen(bs), v))), void_tile(o, G2{}),
    at_right(extras(tiles, ins), List.append(&2, B.Tile, drawn_out(tiles, outs), List.append(&2, B.Tile, bs, vs)), Nat.add(B.tlen(drawn_out(tiles, outs)), Nat.add(B.tlen(bs), v)), void_tile(o, G2{}),
      at_right(drawn_out(tiles, outs), List.append(&2, B.Tile, bs, vs), Nat.add(B.tlen(bs), v), void_tile(o, G2{}), at_right(bs, vs, v, void_tile(o, G2{}), i)))))))))}})}}

def own_ahead(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, -b: B.Bounds, +x: Nat, +y: Nat, -s: Game.Rot, h: Port(B.shift(tiles), b, x, y, s)) -> Ahead(ground(tiles, ins, outs), low(tiles, ins, outs), port_cell(x, y)):
  (+i, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (c, h4) = h3
  +us = B.shift(tiles)
  (i, (t, (at_left(us, i, List.append(&2, B.Tile, extras(tiles, ins), List.append(&2, B.Tile, drawn_out(tiles, outs), List.append(&2, B.Tile, B.backs(back_leads(tiles, ins)), sinks(tiles, outs)))), t, e), (c, lt_more(i, B.tlen(us), Nat.add(B.tlen(extras(tiles, ins)), B.tlen(drawn_out(tiles, outs))), at_short(us, i, t, e))))))

# The inlet of a lead, with the number of its outside block.
def Fed(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, -l: B.Lead) -> Type:
  &n:Nat -> (&p:P.Inlet -> (&c:Nat -> (InAt(ins, n, p) & ({l == lead_in(B.shift(tiles), p, c) : B.Lead} & Fits(ext_in(B.shift(tiles), p), ground(tiles, ins, outs), B.tlen(B.shift(tiles)), low(tiles, ins, outs), c)))))

def fed_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, -l: B.Lead, h: LeadOf(ins, B.shift(tiles), B.tlen(B.shift(tiles)), extras(tiles, ins), l)) -> Fed(tiles, ins, outs, l):
  (n, a) = h
  (+p, b) = a
  (+c, d) = b
  (e, f) = d
  (g, m) = f
  (n, (p, (c, (e, (g, fits_of(ext_in(B.shift(tiles), p), tiles, ins, outs, c, m))))))

def lead_fed_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +l: B.Lead, h: &m:Nat -> LeadAt(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles)))), m, l)) -> Fed(tiles, ins, outs, l):
  (+m, e) = h
  fed_of(tiles, ins, outs, l, lead_at(ins, B.shift(tiles), B.tlen(B.shift(tiles)), m, l, e))

def lead_fed(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +n: Nat, +l: B.Lead, +e: LeadAt(back_leads(tiles, ins), n, l)) -> Fed(tiles, ins, outs, l):
  +us = B.shift(tiles)
  lead_fed_go(tiles, ins, outs, l, grouped_at(B.leads_of(B.leads(ins, us, B.tlen(us))), n, l, e))

def role_back(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +w: World(tiles, ins, outs), +hi: M.Yes(Nat.is_le(low(tiles, ins, outs), j)), +l: B.Lead, +h: {PF.back_tile(l) == q : B.Tile}, f: Fed(tiles, ins, outs, l)) -> Role(tiles, ins, outs, j, q):
  (+n, a) = f
  (+p, b) = a
  (+c, d) = b
  (+e, g) = d
  (+k, m) = g
  +us = B.shift(tiles)
  +en = entry_in(us, p)
  +t1 = Equal.trans(B.Tile, supply_tile(in_x(p), in_y(p), in_side(p), gap_of(en)), PF.back_tile(lead_in(us, p, c)), q, Equal.sym(B.Tile, PF.back_tile(lead_in(us, p, c)), supply_tile(in_x(p), in_y(p), in_side(p), gap_of(en)), back_is(p, us, c)),
    (%k : {PF.back_tile(_) == q : B.Tile}
      h))
  Inr{Inr{Inl{(hi, (n, (p, (e, (t1, ahead_go(en, find_at(us, port_cell(in_x(p), in_y(p)), 0n), ground(tiles, ins, outs), low(tiles, ins, outs), in_x(p), in_y(p), in_side(p), c, entry_in_ok(p, us),
    own_ahead(tiles, ins, outs, B.bounds(tiles), in_x(p), in_y(p), in_side(p), in_port(ins, n, tiles, B.bounds(tiles), p, e, world_ins(tiles, ins, outs, w))),
    +u => +z => fits_get(ext_in(us, p), ground(tiles, ins, outs), B.tlen(us), low(tiles, ins, outs), c, u, Equal.trans(Maybe<&2, B.Tile>, ext_in(us, p), ext(en, in_x(p), in_y(p), in_side(p)), Some{u}, ext_is(p, us), z), m)))))))}}}

def role_backs(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +w: World(tiles, ins, outs), +hi: M.Yes(Nat.is_le(low(tiles, ins, outs), j)), x: &n:Nat -> (&l:B.Lead -> (LeadAt(back_leads(tiles, ins), n, l) & {PF.back_tile(l) == q : B.Tile}))) -> Role(tiles, ins, outs, j, q):
  (+n, a) = x
  (+l, b) = a
  (+e, +h) = b
  role_back(tiles, ins, outs, j, q, w, hi, l, h, lead_fed(tiles, ins, outs, n, l, e))

# Every block of the site has a role.
def role(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +j: Nat, +q: B.Tile, +e: At(ground(tiles, ins, outs), j, q)) -> Role(tiles, ins, outs, j, q):
  +us = B.shift(tiles)
  +ex = extras(tiles, ins)
  +de = drawn_out(tiles, outs)
  +bs = B.backs(back_leads(tiles, ins))
  +vs = sinks(tiles, outs)
  +n = B.tlen(us)
  +lo = low(tiles, ins, outs)
  split_at(us, j, List.append(&2, B.Tile, ex, List.append(&2, B.Tile, de, List.append(&2, B.Tile, bs, vs))), q, i => Role(tiles, ins, outs, i, q), e, u => +a => Inl{(a, at_short(us, j, q, a))},
    +j1 => +e1 => +q1 => (%q1 : Role(tiles, ins, outs, _, q)
      split_at(ex, j1, List.append(&2, B.Tile, de, List.append(&2, B.Tile, bs, vs)), q, i => Role(tiles, ins, outs, Nat.add(n, i), q), e1, u => +a => role_extra(tiles, ins, outs, Nat.add(n, j1), q, (A.le_add_r(n, j1), extra_low(tiles, ins, outs, j1, q, a)), extra_at(ins, us, n, j1, q, a)),
        +j2 => +e2 => +q2 => (%q2 : Role(tiles, ins, outs, Nat.add(n, _), q)
          split_at(de, j2, List.append(&2, B.Tile, bs, vs), q, i => Role(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), i)), q), e2, u => +a => role_drain(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), j2)), q, (A.le_add_r(n, Nat.add(B.tlen(ex), j2)), drawn_low(tiles, ins, outs, j2, q, a)), drain_at(outs, us, j2, q, a)),
            +j3 => +e3 => +q3 => (%q3 : Role(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), _)), q)
              split_at(bs, j3, vs, q, i => Role(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), Nat.add(B.tlen(de), i))), q), e3,
                u => +a => role_backs(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), Nat.add(B.tlen(de), j3))), q, w, back_high(n, B.tlen(ex), B.tlen(de), j3), backs_at(back_leads(tiles, ins), j3, q, a)),
                +j4 => +e4 => +q4 => (%q4 : Role(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), Nat.add(B.tlen(de), _))), q)
                  Inr{Inr{Inr{voids_at(outs, us, j4, q, e4)}}}))))))))


# ---- Steps over the edge of the print ----

def is_source(+b: B.Block) -> Bool:
  is_oven_block(b) || B.stack_block(b)

def unloader_draws(from: B.Block, +set: Maybe<&2, M.Item>, +item: M.Item, +h: {is_source(from) == False{} : Bool}) -> {drawn_by(B.Unloader{}, from, set, item) == False{} : Bool}:
  match from:
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({H.lets(set, item) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, h)))
    case B.Plastanium{}:
      Empty.absurd({H.lets(set, item) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, h)))

# Nothing draws from a block that is no smelter and no plastanium conveyor.
def no_draw(+from: B.Block, t: B.Tile, +item: M.Item, +h: {is_source(from) == False{} : Bool}) -> {draws(from, t, item) == False{} : Bool}:
  match t:
    case B.Tile{b, x, y, rot, +set, to, ls}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}
        case B.Unloader{}:
          unloader_draws(from, set, item, h)

def fronts(s: Game.Rot, g: Gap, +x: Nat, +y: Nat, +d: Game.Rot, +t: B.Tile, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +one: {B.size(b) == 1n : Nat}, +h: M.Yes(H.on_side(B.touching(B.outside(b, spot_out(x, y, s, g), r, to), t), d))) -> M.Yes(over_link(t, step_link(spot_out(x, y, s, g), d))):
  match s g:
    case Game.East{} G1{}:
      front_of(t, d, b, 4n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.East{} G2{}:
      front_of(t, d, b, 5n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.East{} G3{}:
      front_of(t, d, b, 6n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.North{} G1{}:
      front_of(t, d, b, 3n+x, 4n+y, r, None{}, to, Nil{}, one, h)
    case Game.North{} G2{}:
      front_of(t, d, b, 3n+x, 5n+y, r, None{}, to, Nil{}, one, h)
    case Game.North{} G3{}:
      front_of(t, d, b, 3n+x, 6n+y, r, None{}, to, Nil{}, one, h)
    case Game.West{} G1{}:
      front_of(t, d, b, 2n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.West{} G2{}:
      front_of(t, d, b, 1n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.West{} G3{}:
      front_of(t, d, b, x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.South{} G1{}:
      front_of(t, d, b, 3n+x, 2n+y, r, None{}, to, Nil{}, one, h)
    case Game.South{} G2{}:
      front_of(t, d, b, 3n+x, 1n+y, r, None{}, to, Nil{}, one, h)
    case Game.South{} G3{}:
      front_of(t, d, b, 3n+x, y, r, None{}, to, Nil{}, one, h)

def rears(s: Game.Rot, g: Gap, +x: Nat, +y: Nat, +d: Game.Rot, +p: B.Tile, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +one: {B.size(b) == 1n : Nat}, +h: M.Yes(H.on_side(B.touching(p, B.outside(b, spot_out(x, y, s, g), r, to)), d))) -> M.Yes(over_link(p, step_link(spot_out(x, y, s, g), B.back(d)))):
  match s g:
    case Game.East{} G1{}:
      rear_of(p, d, b, 4n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.East{} G2{}:
      rear_of(p, d, b, 5n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.East{} G3{}:
      rear_of(p, d, b, 6n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.North{} G1{}:
      rear_of(p, d, b, 3n+x, 4n+y, r, None{}, to, Nil{}, one, h)
    case Game.North{} G2{}:
      rear_of(p, d, b, 3n+x, 5n+y, r, None{}, to, Nil{}, one, h)
    case Game.North{} G3{}:
      rear_of(p, d, b, 3n+x, 6n+y, r, None{}, to, Nil{}, one, h)
    case Game.West{} G1{}:
      rear_of(p, d, b, 2n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.West{} G2{}:
      rear_of(p, d, b, 1n+x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.West{} G3{}:
      rear_of(p, d, b, x, 3n+y, r, None{}, to, Nil{}, one, h)
    case Game.South{} G1{}:
      rear_of(p, d, b, 3n+x, 2n+y, r, None{}, to, Nil{}, one, h)
    case Game.South{} G2{}:
      rear_of(p, d, b, 3n+x, 1n+y, r, None{}, to, Nil{}, one, h)
    case Game.South{} G3{}:
      rear_of(p, d, b, 3n+x, y, r, None{}, to, Nil{}, one, h)

def no_side(-Z: Type, h: M.Yes(False{})) -> Z:
  Empty.absurd(Z, M.clash(h))

# What a step from a belt is.
def BeltStep(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +b: Stop, +m: Maybe<&2, Game.Rot>, +r: Game.Rot) -> Data:
  M.Both(M.Yes(H.on_side(m, r)), M.Both(M.Yes(takes(t, ts, r, True{}, item)), M.Yes(same_stop(arrive(B.block_of(t), j, r, n), b))))

def belt_way(m: Maybe<&2, Game.Rot>, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +b: Stop, +r: Game.Rot, +dr: Bool) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+out}:
      (same_stop(arrive(B.block_of(t), j, out, n), b) && shallow(b)) && ((P.same_rot(out, r) && takes(t, ts, out, True{}, item)) || dr)

def belt_out(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +b: Stop, +r: Game.Rot, +out: Game.Rot, +h: M.Yes((same_stop(arrive(B.block_of(t), j, out, n), b) && shallow(b)) && ((P.same_rot(out, r) && takes(t, ts, out, True{}, item)) || False{}))) ->
    BeltStep(t, ts, item, n, j, b, Some{out}, r):
  +x = same_stop(arrive(B.block_of(t), j, out, n), b)
  +g = P.same_rot(out, r) && takes(t, ts, out, True{}, item)
  +gh = {PF.or_false(g, M.right(x && shallow(b), g || False{}, h)) : M.Yes(g)}
  +rr = {M.left(P.same_rot(out, r), takes(t, ts, out, True{}, item), gh) : M.Yes(P.same_rot(out, r))}
  +eo = {rot_true(out, r, rr) : {out == r : Game.Rot}}
  (rr, ((%eo : M.Yes(takes(t, ts, _, True{}, item))
    M.right(P.same_rot(out, r), takes(t, ts, out, True{}, item), gh)), (%eo : M.Yes(same_stop(arrive(B.block_of(t), j, _, n), b))
    M.left(x, shallow(b), M.left(x && shallow(b), g || False{}, h)))))

def belt_side(m: Maybe<&2, Game.Rot>, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +b: Stop, +r: Game.Rot, +dr: Bool, +ed: {dr == False{} : Bool}, h: M.Yes(belt_way(m, t, ts, item, n, j, b, r, dr))) -> BeltStep(t, ts, item, n, j, b, m, r):
  match m:
    case None{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, b, None{}, r), M.clash(h))
    case Some{+out}:
      belt_out(t, ts, item, n, j, b, r, out, (%ed : M.Yes((same_stop(arrive(B.block_of(t), j, out, n), b) && shallow(b)) && ((P.same_rot(out, r) && takes(t, ts, out, True{}, item)) || _))
        h))

def conveyor_way(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +r: Game.Rot, h: M.Yes(by_side(m, B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, Stop{i, d, n}, j, v))) -> M.Yes(belt_way(m, t, ts, item, n, j, v, r, draws(B.Conveyor{}, t, item))):
  match m:
    case None{}:
      h
    case Some{out}:
      h

def titanium_way(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +r: Game.Rot, h: M.Yes(by_side(m, B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, Stop{i, d, n}, j, v))) -> M.Yes(belt_way(m, t, ts, item, n, j, v, r, draws(B.Titanium{}, t, item))):
  match m:
    case None{}:
      h
    case Some{out}:
      h

def armored_way(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +r: Game.Rot, h: M.Yes(by_side(m, B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, Stop{i, d, n}, j, v))) -> M.Yes(belt_way(m, t, ts, item, n, j, v, r, draws(B.Armored{}, t, item))):
  match m:
    case None{}:
      h
    case Some{out}:
      h

def belt_step(l: Game.Link, b: B.Block, +r: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +k: M.Yes(B.is_belt(b)), +h: M.Yes(hopped(B.outside(b, l, r, None{}), t, ts, item, Stop{i, d, n}, j, v))) ->
    BeltStep(t, ts, item, n, j, v, B.touching(B.outside(b, l, r, None{}), t), r):
  match l b:
    case Game.Link{+x, +y} B.Smelter{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Smelter{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Node{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Node{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Conveyor{}:
      belt_side(B.touching(B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t), t, ts, item, n, j, v, r, draws(B.Conveyor{}, t, item), no_draw(B.Conveyor{}, t, item, {==}), conveyor_way(B.touching(B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t), x, y, t, ts, item, i, d, n, j, v, r, PF.or_false(by_side(B.touching(B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t), B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, Stop{i, d, n}, j, v), h)))
    case Game.Link{+x, +y} B.Titanium{}:
      belt_side(B.touching(B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t), t, ts, item, n, j, v, r, draws(B.Titanium{}, t, item), no_draw(B.Titanium{}, t, item, {==}), titanium_way(B.touching(B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t), x, y, t, ts, item, i, d, n, j, v, r, PF.or_false(by_side(B.touching(B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t), B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, Stop{i, d, n}, j, v), h)))
    case Game.Link{+x, +y} B.Armored{}:
      belt_side(B.touching(B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t), t, ts, item, n, j, v, r, draws(B.Armored{}, t, item), no_draw(B.Armored{}, t, item, {==}), armored_way(B.touching(B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t), x, y, t, ts, item, i, d, n, j, v, r, PF.or_false(by_side(B.touching(B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t), B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, Stop{i, d, n}, j, v), h)))
    case Game.Link{+x, +y} B.Plastanium{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Plastanium{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Junction{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Junction{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Bridge{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Bridge{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Phase{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Phase{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Sorter{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Sorter{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Inverted{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Inverted{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Router{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Router{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Distributor{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Distributor{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Overflow{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Overflow{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Underflow{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Underflow{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Unloader{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Unloader{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Driver{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Driver{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Void{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Void{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))

# ---- From a bridge outside, and from a sink ----

def dead_side(m: Maybe<&2, Game.Rot>, +p: B.Tile, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, g: @o:Game.Rot -> {gives(p, ts, i, d, o, item) == False{} : Bool}, +dr: {draws(B.block_of(p), t, item) == False{} : Bool},
  +h: M.Yes(by_side(m, p, t, ts, item, Stop{i, d, n}, j, v))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{+out}:
      +ge = {g(out) : {gives(p, ts, i, d, out, item) == False{} : Bool}}
      +x = same_stop(arrive(B.block_of(t), j, out, n), v) && shallow(v)
      +e = {M.right(x, (gives(p, ts, i, d, out, item) && takes(t, ts, out, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), t, item), h) : M.Yes((gives(p, ts, i, d, out, item) && takes(t, ts, out, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), t, item))}
      M.clash((%ge : M.Yes(_ && takes(t, ts, out, B.is_belt(B.block_of(p)), item))
        PF.or_false(gives(p, ts, i, d, out, item) && takes(t, ts, out, B.is_belt(B.block_of(p)), item), (%dr : M.Yes((gives(p, ts, i, d, out, item) && takes(t, ts, out, B.is_belt(B.block_of(p)), item)) || _)
          e))))

def shut(a: Bool, -b: Bool, +h: M.Yes(Bool.not(a))) -> {(a && b) == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({(True{} && b) == False{} : Bool}, M.clash(h))
    case False{}:
      {==}

# The outside bridge has a valid link: then it hands on only there.
def span_step(l: Game.Link, b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +k: M.Yes(is_span(b)), +lk: M.Yes(Bool.not(no_way(B.link_way(ts, B.outside(b, l, r, to))))),
  +h: M.Yes(hopped(B.outside(b, l, r, to), t, ts, item, Stop{i, d, n}, j, v))) -> M.Yes(by_link(B.link_way(ts, B.outside(b, l, r, to)), v)):
  match l b:
    case Game.Link{+x, +y} B.Smelter{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Smelter{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Node{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Node{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Conveyor{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Conveyor{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Titanium{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Titanium{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Armored{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Armored{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Plastanium{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Plastanium{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Junction{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Junction{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Bridge{}:
      +p = {B.Tile{B.Bridge{}, x, y, r, None{}, to, Nil{}} : B.Tile}
      or_do(by_side(B.touching(p, t), p, t, ts, item, Stop{i, d, n}, j, v), by_link(B.link_way(ts, p), v) || False{}, M.Yes(by_link(B.link_way(ts, p), v)), h,
        a => Empty.absurd(M.Yes(by_link(B.link_way(ts, p), v)), dead_side(B.touching(p, t), p, t, ts, item, i, d, n, j, v, o => shut(no_way(B.link_way(ts, p)), B.bit(B.open_sides(ts, i), o), lk), no_draw(B.Bridge{}, t, item, {==}), a)),
        a => PF.or_false(by_link(B.link_way(ts, p), v), a))
    case Game.Link{+x, +y} B.Phase{}:
      +p = {B.Tile{B.Phase{}, x, y, r, None{}, to, Nil{}} : B.Tile}
      or_do(by_side(B.touching(p, t), p, t, ts, item, Stop{i, d, n}, j, v), by_link(B.link_way(ts, p), v) || False{}, M.Yes(by_link(B.link_way(ts, p), v)), h,
        a => Empty.absurd(M.Yes(by_link(B.link_way(ts, p), v)), dead_side(B.touching(p, t), p, t, ts, item, i, d, n, j, v, o => shut(no_way(B.link_way(ts, p)), B.bit(B.open_sides(ts, i), o), lk), no_draw(B.Phase{}, t, item, {==}), a)),
        a => PF.or_false(by_link(B.link_way(ts, p), v), a))
    case Game.Link{+x, +y} B.Sorter{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Sorter{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Inverted{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Inverted{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Router{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Router{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Distributor{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Distributor{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Overflow{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Overflow{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Underflow{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Underflow{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Unloader{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Unloader{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Driver{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Driver{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Void{}:
      Empty.absurd(M.Yes(by_link(B.link_way(ts, B.Tile{B.Void{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))

def void_step(l: Game.Link, +r: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +h: M.Yes(hopped(B.outside(B.Void{}, l, r, None{}), t, ts, item, Stop{i, d, n}, j, v))) -> Empty:
  match l:
    case Game.Link{+x, +y}:
      +p = {B.Tile{B.Void{}, x, y, r, None{}, None{}, Nil{}} : B.Tile}
      dead_side(B.touching(p, t), p, t, ts, item, i, d, n, j, v, o => {==}, no_draw(B.Void{}, t, item, {==}), PF.or_false(by_side(B.touching(p, t), p, t, ts, item, Stop{i, d, n}, j, v), h))

def hit_way(same: Bool, more: Bool, +k: Nat, +d: Game.Rot, +v: Stop, +qb: B.Block, f: M.Yes(same) -> M.Yes(is_span(qb)), h: M.Yes(by_link(B.way_or(same && more, B.Way{k, d}), v))) -> M.Both(M.Yes(is_span(qb)), M.Yes(same_stop(body(k), v))):
  match same more:
    case True{} True{}:
      (f({==}), h)
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(is_span(qb)), M.Yes(same_stop(body(k), v))), M.clash(h))
    case False{} more:
      Empty.absurd(M.Both(M.Yes(is_span(qb)), M.Yes(same_stop(body(k), v))), M.clash(h))

def hit_span(+b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +k: Nat, t: B.Tile, +v: Stop, h: M.Yes(by_link(B.link_hit(Some{B.Spot{k, t}}, b, x, y, tx, ty), v))) -> M.Both(M.Yes(is_span(B.block_of(t))), M.Yes(same_stop(body(k), v))):
  match t:
    case B.Tile{+qb, +qx, +qy, qr, qi, +qt, ql}:
      hit_way(B.same_span(b, qb), Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qt, x, y)))))), k, B.link_dir(x, y, tx, ty), v, qb, e => span_of(b, qb, e), h)

# The link of an outside bridge ends at the inlet's block.
def link_home(l: Game.Link, +b: B.Block, +r: Game.Rot, +x: Nat, +y: Nat, +ts: +List<B.Tile>, +i0: Nat, +t0: B.Tile, +v: Stop, +f: {find_at(ts, port_cell(x, y), 0n) == Some{B.Spot{i0, t0}} : Maybe<&2, B.Spot>}, +h: M.Yes(by_link(B.link_way(ts, B.outside(b, l, r, Some{port_cell(x, y)})), v))) ->
    M.Both(M.Yes(is_span(B.block_of(t0))), M.Yes(same_stop(body(i0), v))):
  match l:
    case Game.Link{+u, +w}:
      hit_span(b, u, w, 4n+x, 4n+y, i0, t0, v, (%f : M.Yes(by_link(B.link_hit(_, b, u, w, 4n+x, 4n+y), v))
        h))

# ---- From the print to the outside ----

# p, a block of the print, touches an outside block on its side d: that is the nearest one, and p
# stands on the port.
def Edge(+p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +d: Game.Rot) -> Data:
  M.Both(M.Yes(P.same_rot(d, s) && is_g1(g)), M.Yes(over_link(p, port_cell(x, y))))

def edge_fix(g: Gap, +p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +d: Game.Rot, +o: M.Yes(over_link(p, step_link(spot_out(x, y, s, g), B.back(d)))), +h: M.Yes(P.same_rot(d, s) && is_g1(g))) -> Edge(p, x, y, s, g, d):
  match g:
    case G1{}:
      (h, (%near_cell(s, x, y) : M.Yes(over_link(p, _))
        (%rot_true(d, s, M.left(P.same_rot(d, s), True{}, h)) : M.Yes(over_link(p, step_link(spot_out(x, y, s, G1{}), B.back(_))))
          o)))
    case G2{}:
      Empty.absurd(Edge(p, x, y, s, G2{}, d), M.clash(M.right(P.same_rot(d, s), False{}, h)))
    case G3{}:
      Empty.absurd(Edge(p, x, y, s, G3{}, d), M.clash(M.right(P.same_rot(d, s), False{}, h)))

def edge(+tiles: +List<B.Tile>, +i: Nat, +p: B.Tile, +e: At(B.shift(tiles), i, p), +x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +d: Game.Rot, +b: B.Block, +r: Game.Rot, +one: {B.size(b) == 1n : Nat}, +o: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)),
  +h: M.Yes(H.on_side(B.touching(p, B.outside(b, spot_out(x, y, s, g), r, None{})), d))) -> Edge(p, x, y, s, g, d):
  +c = {rears(s, g, x, y, d, p, b, r, None{}, one, h) : M.Yes(over_link(p, step_link(spot_out(x, y, s, g), B.back(d))))}
  edge_fix(g, p, x, y, s, d, c, rim(B.bounds(tiles), s, g, d, x, y, o, boxed(tiles, i, p, step_link(spot_out(x, y, s, g), B.back(d)), e, c)))

# The step from p to a block that is no bridge: through a side, or a whole stack.
def Touch(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot) -> Type:
  (&o:Game.Rot -> (M.Yes(H.on_side(B.touching(p, q), o)) & M.Yes((gives(p, ts, i, d, o, item) && takes(q, ts, o, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), q, item)))) |
    (M.Yes(B.stack_block(B.block_of(p))) & M.Yes(H.on_side(B.touching(p, q), B.rot_of(p))))

def side_touch(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +em: {B.touching(p, q) == m : Maybe<&2, Game.Rot>}, +h: M.Yes(by_side(m, p, q, ts, item, Stop{i, d, n}, j, v))) -> Touch(p, q, ts, item, i, d):
  match m:
    case None{}:
      Empty.absurd(Touch(p, q, ts, item, i, d), M.clash(h))
    case Some{+o}:
      Inl{(o, ((%Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, q), Some{o}, em) : M.Yes(H.on_side(_, o))
        H.same_rot_self(o)), M.right(same_stop(arrive(B.block_of(q), j, o, n), v) && shallow(v), (gives(p, ts, i, d, o, item) && takes(q, ts, o, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), q, item), h)))}

def at_same(-ts: +List<B.Tile>, -j: Nat, -q: B.Tile, +t: B.Tile, a: At(ts, j, q), b: At(ts, j, t)) -> {q == t : B.Tile}:
  some_eq(q, t, Equal.trans(Maybe<&2, B.Tile>, Some{q}, List.get(&2, B.Tile, ts, j), Some{t}, Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, j), Some{q}, a), b))

def stack_touch(m: Maybe<&2, Nat>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +j: Nat, +ej: At(ts, j, q), +so: M.Yes(H.side_ok(m, B.rot_of(p), ts, p)), +h: M.Yes(B.is_place(m, j))) -> M.Yes(H.on_side(B.touching(p, q), B.rot_of(p))):
  match m:
    case None{}:
      Empty.absurd(M.Yes(H.on_side(B.touching(p, q), B.rot_of(p))), M.clash(h))
    case Some{+k}:
      (%ej : M.Yes(H.touches(_, p, B.rot_of(p)))
        (%nat_true(k, j, h) : M.Yes(H.touches(List.get(&2, B.Tile, ts, _), p, B.rot_of(p)))
          so))

def no_link_to(m: Maybe<&2, B.Way>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +j: Nat, +v: Stop, +ej: At(ts, j, q), +ev: {at_of(v) == j : Nat}, +ns: {is_span(B.block_of(q)) == False{} : Bool}, +em: {B.link_way(ts, p) == m : Maybe<&2, B.Way>}, +h: M.Yes(by_link(m, v))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{B.Way{+k, +d}}:
      +kj = {Equal.trans(Nat, k, at_of(v), j, Equal.cong(Stop, Nat, at_of, Stop{k, Game.East{}, 0n}, v, stop_true(Stop{k, Game.East{}, 0n}, v, h)), ev) : {k == j : Nat}}
      M.clash((%ns : M.Yes(_)
        (%ej : M.Yes(span_at(_))
          (%kj : M.Yes(span_at(List.get(&2, B.Tile, ts, _)))
            link_target(ts, p, k, d, em)))))

def stacked_touch(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +j: Nat, +ej: At(ts, j, q), +a: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), j))) -> Touch(p, q, ts, item, i, d):
  Inr{(M.left(B.stack_block(B.block_of(p)), B.is_place(ahead_of(ts, p), j), a), stack_touch(ahead_of(ts, p), p, q, ts, j, ej, near_side(ts, p, B.rot_of(p)), M.right(B.stack_block(B.block_of(p)), B.is_place(ahead_of(ts, p), j), a)))}

def touch_ways(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +ej: At(ts, j, q), +ev: {at_of(v) == j : Nat}, +ns: {is_span(B.block_of(q)) == False{} : Bool}, +h: M.Yes(hopped(p, q, ts, item, Stop{i, d, n}, j, v))) -> Touch(p, q, ts, item, i, d):
  or_do(by_side(B.touching(p, q), p, q, ts, item, Stop{i, d, n}, j, v), by_link(B.link_way(ts, p), v) || by_stack(p, ts, j, v), Touch(p, q, ts, item, i, d), h,
    a => side_touch(B.touching(p, q), p, q, ts, item, i, d, n, j, v, {==}, a),
    b => or_do(by_link(B.link_way(ts, p), v), by_stack(p, ts, j, v), Touch(p, q, ts, item, i, d), b, a => Empty.absurd(Touch(p, q, ts, item, i, d), no_link_to(B.link_way(ts, p), p, q, ts, j, v, ej, ev, ns, {==}, a)),
      +a => stacked_touch(p, q, ts, item, i, d, j, ej, M.left(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), j), same_stop(Stop{j, Game.East{}, 0n}, v), a))))

def refuses(l: Game.Link, b: B.Block, s: Game.Rot, bl: Bool, +ts: +List<B.Tile>, +item: M.Item, +k: M.Yes(B.is_belt(b))) -> {takes(B.outside(b, l, B.back(s), None{}), ts, s, bl, item) == False{} : Bool}:
  match l b s bl:
    case Game.Link{x, y} B.Smelter{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Smelter{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Node{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Node{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Conveyor{} Game.East{} True{}:
      {==}
    case Game.Link{x, y} B.Conveyor{} Game.East{} False{}:
      {==}
    case Game.Link{x, y} B.Conveyor{} Game.North{} True{}:
      {==}
    case Game.Link{x, y} B.Conveyor{} Game.North{} False{}:
      {==}
    case Game.Link{x, y} B.Conveyor{} Game.West{} True{}:
      {==}
    case Game.Link{x, y} B.Conveyor{} Game.West{} False{}:
      {==}
    case Game.Link{x, y} B.Conveyor{} Game.South{} True{}:
      {==}
    case Game.Link{x, y} B.Conveyor{} Game.South{} False{}:
      {==}
    case Game.Link{x, y} B.Titanium{} Game.East{} True{}:
      {==}
    case Game.Link{x, y} B.Titanium{} Game.East{} False{}:
      {==}
    case Game.Link{x, y} B.Titanium{} Game.North{} True{}:
      {==}
    case Game.Link{x, y} B.Titanium{} Game.North{} False{}:
      {==}
    case Game.Link{x, y} B.Titanium{} Game.West{} True{}:
      {==}
    case Game.Link{x, y} B.Titanium{} Game.West{} False{}:
      {==}
    case Game.Link{x, y} B.Titanium{} Game.South{} True{}:
      {==}
    case Game.Link{x, y} B.Titanium{} Game.South{} False{}:
      {==}
    case Game.Link{x, y} B.Armored{} Game.East{} True{}:
      {==}
    case Game.Link{x, y} B.Armored{} Game.East{} False{}:
      {==}
    case Game.Link{x, y} B.Armored{} Game.North{} True{}:
      {==}
    case Game.Link{x, y} B.Armored{} Game.North{} False{}:
      {==}
    case Game.Link{x, y} B.Armored{} Game.West{} True{}:
      {==}
    case Game.Link{x, y} B.Armored{} Game.West{} False{}:
      {==}
    case Game.Link{x, y} B.Armored{} Game.South{} True{}:
      {==}
    case Game.Link{x, y} B.Armored{} Game.South{} False{}:
      {==}
    case Game.Link{x, y} B.Plastanium{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Plastanium{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Junction{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Junction{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Bridge{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Bridge{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Phase{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Phase{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Sorter{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Sorter{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Inverted{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Inverted{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Router{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Router{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Distributor{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Distributor{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Overflow{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Overflow{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Underflow{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Underflow{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Unloader{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Unloader{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Driver{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Driver{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))
    case Game.Link{x, y} B.Void{} +s +bl:
      Empty.absurd({takes(B.Tile{B.Void{}, x, y, B.back(s), None{}, None{}, Nil{}}, ts, s, bl, item) == False{} : Bool}, M.clash(k))

def is_unloader(b: B.Block) -> Bool:
  match b:
    case B.Unloader{}:
      True{}
    case o:
      False{}

def outside_block(l: Game.Link, -b: B.Block, -r: Game.Rot, -to: Maybe<&2, Game.Link>) -> {B.block_of(B.outside(b, l, r, to)) == b : B.Block}:
  match l:
    case Game.Link{x, y}:
      {==}

def belt_by(b: B.Block, -from: B.Block, +set: Maybe<&2, M.Item>, +item: M.Item, +k: M.Yes(Bool.not(is_unloader(b)))) -> {drawn_by(b, from, set, item) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Unloader{}:
      Empty.absurd({drawn_by(B.Unloader{}, from, set, item) == False{} : Bool}, M.clash(k))

def outside_draws(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +from: B.Block, +item: M.Item, +k: M.Yes(Bool.not(is_unloader(b)))) -> {draws(from, B.outside(b, l, r, to), item) == False{} : Bool}:
  match l:
    case Game.Link{x, y}:
      belt_by(b, from, None{}, item, k)

def belt_no_unloader(b: B.Block, +k: M.Yes(B.is_belt(b))) -> M.Yes(Bool.not(is_unloader(b))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(k))

def belt_no_span(b: B.Block, +k: M.Yes(B.is_belt(b))) -> {is_span(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Bridge{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(k))
    case B.Phase{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(k))

# No block of the print hands to a belt that points at it, but a plastanium conveyor on the port,
# which may hand it a stack.
def Pushes(+p: B.Tile, +x: Nat, +y: Nat, +g: Gap) -> Data:
  M.Both(M.Yes(is_g1(g)), M.Both(M.Yes(B.stack_block(B.block_of(p))), M.Yes(over_link(p, port_cell(x, y)))))

def push_side(+p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +w: Game.Rot, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +b: B.Block, +k: M.Yes(B.is_belt(b)), ed: Edge(p, x, y, s, g, w),
  +c: M.Yes((gives(p, ts, i, d, w, item) && takes(B.outside(b, spot_out(x, y, s, g), B.back(s), None{}), ts, w, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), B.outside(b, spot_out(x, y, s, g), B.back(s), None{}), item))) -> Pushes(p, x, y, g):
  (+a, v) = ed
  +q = B.outside(b, spot_out(x, y, s, g), B.back(s), None{})
  +bl = B.is_belt(B.block_of(p))
  Empty.absurd(Pushes(p, x, y, g), M.clash(M.right(gives(p, ts, i, d, w, item), False{},
    (%refuses(spot_out(x, y, s, g), b, s, bl, ts, item, k) : M.Yes(gives(p, ts, i, d, w, item) && _)
      (%rot_true(w, s, M.left(P.same_rot(w, s), is_g1(g), a)) : M.Yes(gives(p, ts, i, d, w, item) && takes(q, ts, _, bl, item))
        PF.or_false(gives(p, ts, i, d, w, item) && takes(q, ts, w, bl, item), (%outside_draws(spot_out(x, y, s, g), b, B.back(s), None{}, B.block_of(p), item, belt_no_unloader(b, k)) : M.Yes((gives(p, ts, i, d, w, item) && takes(q, ts, w, bl, item)) || _)
          c)))))))

def push_stack(+p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +w: Game.Rot, +f: M.Yes(B.stack_block(B.block_of(p))), ed: Edge(p, x, y, s, g, w)) -> Pushes(p, x, y, g):
  (+a, v) = ed
  (M.right(P.same_rot(w, s), is_g1(g), a), (f, v))

def push_in(+tiles: +List<B.Tile>, +ts: +List<B.Tile>, +i: Nat, +p: B.Tile, +e: At(B.shift(tiles), i, p), +x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +b: B.Block, +k: M.Yes(B.is_belt(b)), +item: M.Item, +d: Game.Rot, +o: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)),
  h: Touch(p, B.outside(b, spot_out(x, y, s, g), B.back(s), None{}), ts, item, i, d)) -> Pushes(p, x, y, g):
  match h:
    case Inl{a}:
      (+w, r) = a
      (t, c) = r
      push_side(p, x, y, s, g, w, ts, item, i, d, b, k, edge(tiles, i, p, e, x, y, s, g, w, b, B.back(s), belt_one(b, k), o, t), c)
    case Inr{a}:
      (+f, t) = a
      push_stack(p, x, y, s, g, B.rot_of(p), f, edge(tiles, i, p, e, x, y, s, g, B.rot_of(p), b, B.back(s), belt_one(b, k), o, t))

def stack_gives(p: B.Tile, +ts: +List<B.Tile>, +i: Nat, +d: Game.Rot, +o: Game.Rot, +item: M.Item, +h: M.Yes(B.stack_block(B.block_of(p)))) -> M.Yes(gives(p, ts, i, d, o, item)):
  match p:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Node{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Conveyor{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Titanium{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Armored{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Junction{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Bridge{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Phase{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Sorter{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Inverted{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Router{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Distributor{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Overflow{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Underflow{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Unloader{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Driver{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Yes(gives(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts, i, d, o, item)), M.clash(h))
        case B.Plastanium{}:
          {==}

# What a block of the print hands to the outside of an outlet leaves there.
def Lets(+p: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +x: Nat, +y: Nat, +s: Game.Rot) -> Data:
  M.Both(M.Yes(gives(p, ts, i, d, s, item)), M.Yes(over_link(p, port_cell(x, y))))

def lets_side(+p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +w: Game.Rot, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, ed: Edge(p, x, y, s, g, w), +c: M.Yes(gives(p, ts, i, d, w, item))) -> Lets(p, ts, item, i, d, x, y, s):
  (+a, v) = ed
  ((%rot_true(w, s, M.left(P.same_rot(w, s), is_g1(g), a)) : M.Yes(gives(p, ts, i, d, _, item))
    c), v)

def lets_stack(+p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +w: Game.Rot, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +f: M.Yes(B.stack_block(B.block_of(p))), ed: Edge(p, x, y, s, g, w)) -> Lets(p, ts, item, i, d, x, y, s):
  (a, v) = ed
  (stack_gives(p, ts, i, d, s, item, f), v)

def let_go(+tiles: +List<B.Tile>, +ts: +List<B.Tile>, +i: Nat, +p: B.Tile, +e: At(B.shift(tiles), i, p), +x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +b: B.Block, +r: Game.Rot, +one: {B.size(b) == 1n : Nat}, +k: M.Yes(Bool.not(is_unloader(b))), +item: M.Item, +d: Game.Rot, +o: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)),
  h: Touch(p, B.outside(b, spot_out(x, y, s, g), r, None{}), ts, item, i, d)) -> Lets(p, ts, item, i, d, x, y, s):
  match h:
    case Inl{a}:
      (+w, z) = a
      (t, c) = z
      +q = B.outside(b, spot_out(x, y, s, g), r, None{})
      +tk = takes(q, ts, w, B.is_belt(B.block_of(p)), item)
      lets_side(p, x, y, s, g, w, ts, item, i, d, edge(tiles, i, p, e, x, y, s, g, w, b, r, one, o, t), M.left(gives(p, ts, i, d, w, item), tk,
        PF.or_false(gives(p, ts, i, d, w, item) && tk, (%outside_draws(spot_out(x, y, s, g), b, r, None{}, B.block_of(p), item, k) : M.Yes((gives(p, ts, i, d, w, item) && tk) || _)
          c))))
    case Inr{a}:
      (+f, t) = a
      lets_stack(p, x, y, s, g, B.rot_of(p), ts, item, i, d, f, edge(tiles, i, p, e, x, y, s, g, B.rot_of(p), b, r, one, o, t))

# ---- Helpers for the walk ----

def off(+a: Nat, +b: Nat, -Z: Type, +x: M.Yes(Nat.is_lt(a, b)), +y: M.Yes(Nat.is_le(b, a))) -> Z:
  Empty.absurd(Z, M.clash(Equal.trans(Bool, False{}, Nat.is_lt(a, a), True{}, Equal.sym(Bool, Nat.is_lt(a, a), False{}, A.lt_irrefl(a)), A.lt_le_trans(a, b, a, x, y))))

def clear_left(xs: +List<B.Tile>, +ys: +List<B.Tile>, +p: B.Tile, +h: M.Yes(B.clear_of(List.append(&2, B.Tile, xs, ys), p))) -> M.Yes(B.clear_of(xs, p)):
  match xs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +more = B.clear_of(List.append(&2, B.Tile, r, ys), p)
      M.joined(Bool.not(B.overlap(p, q)), B.clear_of(r, p), M.left(Bool.not(B.overlap(p, q)), more, h), clear_left(r, ys, p, M.right(Bool.not(B.overlap(p, q)), more, h)))

def apart_left(xs: +List<B.Tile>, +ys: +List<B.Tile>, +h: M.Yes(B.apart(List.append(&2, B.Tile, xs, ys)))) -> M.Yes(B.apart(xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +rs = {List.append(&2, B.Tile, r, ys) : +List<B.Tile>}
      M.joined(B.clear_of(r, q), B.apart(r), clear_left(r, ys, q, M.left(B.clear_of(rs, q), B.apart(rs), h)), apart_left(r, ys, M.right(B.clear_of(rs, q), B.apart(rs), h)))

def found_at(+ts: +List<B.Tile>, +i: Nat, +t: B.Tile, +l: Game.Link, +e: At(ts, i, t), +h: M.Yes(over_link(t, l)), +ap: M.Yes(B.apart(ts))) -> {find_at(ts, l, 0n) == Some{B.Spot{i, t}} : Maybe<&2, B.Spot>}:
  %A.add_zero(i) : {find_at(ts, l, 0n) == Some{B.Spot{_, t}} : Maybe<&2, B.Spot>}
  found_is(ts, i, 0n, t, l, e, h, ap)

# The print's block that stands on a port.
def Stand(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot) -> Type:
  &i:Nat -> (&t:B.Tile -> (At(B.shift(tiles), i, t) & (At(ground(tiles, ins, outs), i, t) & (M.Yes(over_link(t, port_cell(x, y))) & (M.Yes(Nat.is_lt(i, B.tlen(B.shift(tiles)))) & (M.Yes(B.looks_out(B.bounds(tiles), x, y, s)) &
    ({find_at(B.shift(tiles), port_cell(x, y), 0n) == Some{B.Spot{i, t}} : Maybe<&2, B.Spot>} & {find_at(ground(tiles, ins, outs), port_cell(x, y), 0n) == Some{B.Spot{i, t}} : Maybe<&2, B.Spot>})))))))

def rim_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  List.append(&2, B.Tile, extras(tiles, ins), List.append(&2, B.Tile, drawn_out(tiles, outs), List.append(&2, B.Tile, B.backs(back_leads(tiles, ins)), sinks(tiles, outs))))

def stand(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +x: Nat, +y: Nat, +s: Game.Rot, h: Port(B.shift(tiles), B.bounds(tiles), x, y, s)) -> Stand(tiles, ins, outs, x, y, s):
  (+i, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c, h4) = h3
  (p, o) = h4
  +eg = {at_left(B.shift(tiles), i, rim_of(tiles, ins, outs), t, e) : At(ground(tiles, ins, outs), i, t)}
  (i, (t, (e, (eg, (c, (at_short(B.shift(tiles), i, t, e), (o, (found_at(B.shift(tiles), i, t, port_cell(x, y), e, c, apart_left(B.shift(tiles), rim_of(tiles, ins, outs), world_apart(tiles, ins, outs, w))), found_at(ground(tiles, ins, outs), i, t, port_cell(x, y), eg, c, world_apart(tiles, ins, outs, w))))))))))

def stand_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +e: InAt(ins, n, p)) -> Stand(tiles, ins, outs, in_x(p), in_y(p), in_side(p)):
  stand(tiles, ins, outs, w, in_x(p), in_y(p), in_side(p), in_port(ins, n, tiles, B.bounds(tiles), p, e, world_ins(tiles, ins, outs, w)))

def stand_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +n: Nat, +o: P.Outlet, +e: OutAt(outs, n, o)) -> Stand(tiles, ins, outs, out_x(o), out_y(o), out_side(o)):
  stand(tiles, ins, outs, w, out_x(o), out_y(o), out_side(o), out_port(outs, n, tiles, B.bounds(tiles), o, e, world_outs(tiles, ins, outs, w)))

def in_item(p: P.Inlet) -> M.Item:
  match p:
    case P.Inlet{x, y, s, i, q}:
      i

def enters_from(ins: +List<P.Inlet>, n: Nat, +p: P.Inlet, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +e: InAt(ins, n, p), +si: M.Yes(M.same_item(in_item(p), item)), +h: M.Yes(let_in(find_at(ts, port_cell(in_x(p), in_y(p)), 0n), ts, B.back(in_side(p)), item, a))) ->
    M.Yes(enters(ins, ts, item, a)):
  match ins n:
    case Nil{} +n:
      Empty.absurd(M.Yes(False{}), no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +s, +i, +q}, +r} 0n:
      +pq = {inlet_eq(P.Inlet{x, y, s, i, q}, p, e) : {P.Inlet{x, y, s, i, q} == p : P.Inlet}}
      +qp = {Equal.sym(P.Inlet, P.Inlet{x, y, s, i, q}, p, pq) : {p == P.Inlet{x, y, s, i, q} : P.Inlet}}
      or_l(M.same_item(i, item) && let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a), enters(r, ts, item, a),
        M.joined(M.same_item(i, item), let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a), (%qp : M.Yes(M.same_item(in_item(_), item))
          si), (%qp : M.Yes(let_in(find_at(ts, port_cell(in_x(_), in_y(_)), 0n), ts, B.back(in_side(_)), item, a))
          h)))
    case Con{P.Inlet{+x, +y, +s, +i, +q}, +r} 1n++k:
      or_r(M.same_item(i, item) && let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a), enters(r, ts, item, a), enters_from(r, k, p, ts, item, a, e, si, h))

def leaves_from(outs: +List<P.Outlet>, n: Nat, +o: P.Outlet, +ts: +List<B.Tile>, +a: Stop, +e: OutAt(outs, n, o), +h: M.Yes(let_out(find_at(ts, port_cell(out_x(o), out_y(o)), 0n), ts, out_side(o), a))) -> M.Yes(leaves(outs, ts, a)):
  match outs n:
    case Nil{} +n:
      Empty.absurd(M.Yes(False{}), no_out(n, o, e))
    case Con{P.Outlet{+x, +y, +s}, +r} 0n:
      +qp = {Equal.sym(P.Outlet, P.Outlet{x, y, s}, o, outlet_eq(P.Outlet{x, y, s}, o, e)) : {o == P.Outlet{x, y, s} : P.Outlet}}
      or_l(let_out(B.find(ts, 0n, 4n+x, 4n+y), ts, s, a), leaves(r, ts, a), (%qp : M.Yes(let_out(find_at(ts, port_cell(out_x(_), out_y(_)), 0n), ts, out_side(_), a))
        h))
    case Con{P.Outlet{+x, +y, +s}, +r} 1n++k:
      or_r(let_out(B.find(ts, 0n, 4n+x, 4n+y), ts, s, a), leaves(r, ts, a), leaves_from(r, k, o, ts, a, e, h))

# ---- Where a supply enters ----

# On a belt of the print; or on the outside block c of an inlet for the item.
def Fresh(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: Stop) -> Type:
  &n:Nat -> (&p:P.Inlet -> (&c:Nat -> (&q:B.Tile -> (InAt(ins, n, p) & (M.Yes(M.same_item(in_item(p), item)) & ({ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>} & (At(ground(tiles, ins, outs), c, q) &
    (M.Yes(Nat.is_lt(c, low(tiles, ins, outs))) & (M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), c)) & M.Yes(same_stop(arrive(B.block_of(q), c, B.back(in_side(p)), 0n), b)))))))))))

def Begin(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: Stop) -> Type:
  M.Both(M.Yes(enters(ins, ground(tiles, ins, outs), item, b)), M.Yes(Nat.is_lt(at_of(b), B.tlen(B.shift(tiles))))) | Fresh(tiles, ins, outs, item, b)

def belt_takes(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +s: Game.Rot, +h: M.Yes(belt_spot(Some{B.Spot{i, t}}, s))) -> M.Yes(takes(t, ts, B.back(s), True{}, item)):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b rot s:
        case B.Smelter{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Node{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.East{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.North{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.West{} Game.East{}:
          {==}
        case B.Conveyor{} Game.South{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.East{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.North{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.West{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.South{} Game.North{}:
          {==}
        case B.Conveyor{} Game.East{} Game.West{}:
          {==}
        case B.Conveyor{} Game.North{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.West{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.South{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.East{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.North{} Game.South{}:
          {==}
        case B.Conveyor{} Game.West{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Conveyor{} Game.South{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Conveyor{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.East{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.North{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.West{} Game.East{}:
          {==}
        case B.Titanium{} Game.South{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.East{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.North{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.West{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.South{} Game.North{}:
          {==}
        case B.Titanium{} Game.East{} Game.West{}:
          {==}
        case B.Titanium{} Game.North{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.West{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.South{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.East{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.North{} Game.South{}:
          {==}
        case B.Titanium{} Game.West{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Titanium{} Game.South{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Titanium{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.East{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.North{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.West{} Game.East{}:
          {==}
        case B.Armored{} Game.South{} Game.East{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.East{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.East{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.North{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.West{} Game.North{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.North{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.South{} Game.North{}:
          {==}
        case B.Armored{} Game.East{} Game.West{}:
          {==}
        case B.Armored{} Game.North{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.North{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.West{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.South{} Game.West{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.West{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.East{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.East{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.North{} Game.South{}:
          {==}
        case B.Armored{} Game.West{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.West{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Armored{} Game.South{} Game.South{}:
          Empty.absurd(M.Yes(takes(B.Tile{B.Armored{}, x, y, Game.South{}, set, to, ls}, ts, B.back(Game.South{}), True{}, item)), M.clash(h))
        case B.Plastanium{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Junction{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Bridge{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Phase{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Sorter{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Inverted{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Router{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Distributor{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Overflow{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Underflow{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Unloader{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Driver{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))
        case B.Void{} +rot +s:
          Empty.absurd(M.Yes(takes(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts, B.back(s), True{}, item)), M.clash(h))

def stop_at(+b: B.Block, +k: Nat, +d: Game.Rot, +n: Nat, +v: Stop, +h: M.Yes(same_stop(arrive(b, k, d, n), v))) -> {at_of(v) == k : Nat}:
  %stop_true(arrive(b, k, d, n), v, h) : {at_of(_) == k : Nat}
  at_arrive(b, k, d, n)

def begin_direct(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +b: Stop, +n: Nat, +p: P.Inlet, +e: InAt(ins, n, p), +si: M.Yes(M.same_item(in_item(p), item)), +bs: M.Yes(belt_spot(find_at(B.shift(tiles), port_cell(in_x(p), in_y(p)), 0n), in_side(p))),
  +fh: M.Yes(fed_here(B.spot_index(find_at(B.shift(tiles), port_cell(in_x(p), in_y(p)), 0n)), ground(tiles, ins, outs), B.back(in_side(p)), b)), h: Stand(tiles, ins, outs, in_x(p), in_y(p), in_side(p))) -> M.Both(M.Yes(enters(ins, ground(tiles, ins, outs), item, b)), M.Yes(Nat.is_lt(at_of(b), B.tlen(B.shift(tiles))))):
  (+i, h1) = h
  (+t, h2) = h1
  (eu, h3) = h2
  (+eg, h4) = h3
  (c, h5) = h4
  (lt, h6) = h5
  (o, h7) = h6
  (+fu, fg) = h7
  +bt = {(%fu : M.Yes(belt_spot(_, in_side(p)))
    bs) : M.Yes(belt_spot(Some{B.Spot{i, t}}, in_side(p)))}
  +ar = {(%eg : M.Yes(fed_stop(_, i, B.back(in_side(p)), b))
    (%fu : M.Yes(fed_here(B.spot_index(_), ground(tiles, ins, outs), B.back(in_side(p)), b))
      fh)) : M.Yes(same_stop(arrive(B.block_of(t), i, B.back(in_side(p)), 0n), b))}
  +tk = {belt_takes(t, ground(tiles, ins, outs), item, i, in_side(p), bt) : M.Yes(takes(t, ground(tiles, ins, outs), B.back(in_side(p)), True{}, item))}
  (enters_from(ins, n, p, ground(tiles, ins, outs), item, b, e, si, (%Equal.sym(Maybe<&2, B.Spot>, find_at(ground(tiles, ins, outs), port_cell(in_x(p), in_y(p)), 0n), Some{B.Spot{i, t}}, fg) : M.Yes(let_in(_, ground(tiles, ins, outs), B.back(in_side(p)), item, b))
    M.joined(same_stop(arrive(B.block_of(t), i, B.back(in_side(p)), 0n), b), is_span(B.block_of(t)) || takes(t, ground(tiles, ins, outs), B.back(in_side(p)), True{}, item), ar, or_r(is_span(B.block_of(t)), takes(t, ground(tiles, ins, outs), B.back(in_side(p)), True{}, item), tk)))),
    (%Equal.sym(Nat, at_of(b), i, stop_at(B.block_of(t), i, B.back(in_side(p)), 0n, b, ar)) : M.Yes(Nat.is_lt(_, B.tlen(B.shift(tiles))))
      lt))

def begin_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: Stop, +n: Nat, +p: P.Inlet, +e: InAt(ins, n, p), +si: M.Yes(M.same_item(in_item(p), item)), +c: Nat, +q: B.Tile, +eq: {ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>}, ft: Fits(Some{q}, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), low(tiles, ins, outs), c),
  +fh: M.Yes(fed_here(Some{c}, ground(tiles, ins, outs), B.back(in_side(p)), b))) -> Fresh(tiles, ins, outs, item, b):
  (+a, r) = ft
  (l, g) = r
  (n, (p, (c, (q, (e, (si, (eq, (a, (l, (g, (%a : M.Yes(fed_stop(_, c, B.back(in_side(p)), b))
    fh)))))))))))

def begin_go(en: B.Entry, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +b: Stop, +n: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +i: M.Item, +q: Rate.Rate, +e: InAt(ins, n, P.Inlet{x, y, s, i, q}), +c: Nat, +ok: M.Yes(entry_ok(en, find_at(B.shift(tiles), port_cell(x, y), 0n), s)),
  +ex: {ext_in(B.shift(tiles), P.Inlet{x, y, s, i, q}) == ext(en, x, y, s) : Maybe<&2, B.Tile>}, ft: Fits(ext(en, x, y, s), ground(tiles, ins, outs), B.tlen(B.shift(tiles)), low(tiles, ins, outs), c), +h: M.Yes(M.same_item(B.lead_item(PF.led_lead(B.led(en, find_at(B.shift(tiles), port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), item) &&
    fed_here(lead_entry(PF.led_lead(B.led(en, find_at(B.shift(tiles), port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), ground(tiles, ins, outs), lead_dir(PF.led_lead(B.led(en, find_at(B.shift(tiles), port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), b))) -> Begin(tiles, ins, outs, item, b):
  match en:
    case B.Direct{}:
      +fh = fed_here(B.spot_index(find_at(B.shift(tiles), port_cell(x, y), 0n)), ground(tiles, ins, outs), B.back(s), b)
      Inl{begin_direct(tiles, ins, outs, w, item, b, n, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), ok, M.right(M.same_item(i, item), fh, h), stand_in(tiles, ins, outs, w, n, P.Inlet{x, y, s, i, q}, e))}
    case B.Pushed{+k}:
      +fh = fed_here(Some{c}, ground(tiles, ins, outs), B.back(s), b)
      Inr{begin_ext(tiles, ins, outs, item, b, n, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), c, in_tile(k, x, y, s), ex, ft, M.right(M.same_item(i, item), fh, h))}
    case B.Beamed{+k}:
      +fh = fed_here(Some{c}, ground(tiles, ins, outs), B.back(s), b)
      Inr{begin_ext(tiles, ins, outs, item, b, n, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), c, far_tile(k, x, y, s), ex, ft, M.right(M.same_item(i, item), fh, h))}

def begin_in(p: P.Inlet, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +b: Stop, +n: Nat, +e: InAt(ins, n, p), +c: Nat, ft: Fits(ext_in(B.shift(tiles), p), ground(tiles, ins, outs), B.tlen(B.shift(tiles)), low(tiles, ins, outs), c), +h: M.Yes(M.same_item(B.lead_item(lead_in(B.shift(tiles), p, c)), item) && fed_here(lead_entry(lead_in(B.shift(tiles), p, c)), ground(tiles, ins, outs), lead_dir(lead_in(B.shift(tiles), p, c)), b))) -> Begin(tiles, ins, outs, item, b):
  match p:
    case P.Inlet{+x, +y, +s, +i, +q}:
      begin_go(B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), s, q), tiles, ins, outs, w, item, b, n, x, y, s, i, q, e, c, entry_fine(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), s, q), {==}, ft, h)

def begin_lead(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +b: Stop, +l: B.Lead, +h: M.Yes(M.same_item(B.lead_item(l), item) && fed_here(lead_entry(l), ground(tiles, ins, outs), lead_dir(l), b)), f: Fed(tiles, ins, outs, l)) -> Begin(tiles, ins, outs, item, b):
  (+n, a) = f
  (+p, r) = a
  (+c, d) = r
  (+e, g) = d
  (+k, m) = g
  begin_in(p, tiles, ins, outs, w, item, b, n, e, c, m, (%k : M.Yes(M.same_item(B.lead_item(_), item) && fed_here(lead_entry(_), ground(tiles, ins, outs), lead_dir(_), b))
    h))

def begin_fed(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +b: Stop, h: FedBy(back_leads(tiles, ins), ground(tiles, ins, outs), item, b)) -> Begin(tiles, ins, outs, item, b):
  (+n, a) = h
  (+l, r) = a
  (+e, +g) = r
  begin_lead(tiles, ins, outs, w, item, b, l, g, lead_fed(tiles, ins, outs, n, l, e))

# Every start of a supply.
def begins(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +b: Stop, +h: M.Yes(fed_at(feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, b))) -> Begin(tiles, ins, outs, item, b):
  begin_fed(tiles, ins, outs, w, item, b, fed_lead(back_leads(tiles, ins), low(tiles, ins, outs), ground(tiles, ins, outs), item, b, h))

# ---- Steps, by the role of the block they start from ----

def linked_at(+q: B.Tile, +ts: +List<B.Tile>) -> Bool:
  Bool.not(is_span(B.block_of(q))) || Bool.not(no_way(B.link_way(ts, q)))

def tidied(qs: +List<B.Tile>, +k: Nat, +n: Nat, +ts: +List<B.Tile>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, +r}:
      (Nat.is_lt(k, n) || linked_at(q, ts)) && tidied(r, 1n+k, n, ts)

# Every bridge and phase conveyor that stands outside the print has a link that holds. Only a phase
# conveyor of the print, on an inlet for more than 11 items a second, whose own link points at the
# spot two tiles outside that inlet, makes this false: each of the two then refuses the other.
def tidy(+d: B.Design) -> Bool:
  tidied(places(d), 0n, own(d), places(d))

def tidied_at(qs: +List<B.Tile>, j: Nat, +k: Nat, +n: Nat, +ts: +List<B.Tile>, +q: B.Tile, +e: At(qs, j, q), +h: M.Yes(tidied(qs, k, n, ts)), +ge: M.Yes(Nat.is_le(n, Nat.add(j, k)))) -> M.Yes(linked_at(q, ts)):
  match qs j:
    case Nil{} 0n:
      Empty.absurd(M.Yes(linked_at(q, ts)), no_some(q, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(linked_at(q, ts)), no_some(q, e))
    case Con{+u, +r} 0n:
      or_do(Nat.is_lt(k, n), linked_at(u, ts), M.Yes(linked_at(q, ts)), M.left(Nat.is_lt(k, n) || linked_at(u, ts), tidied(r, {1n+k : Nat}, n, ts), h), +x => off(k, n, M.Yes(linked_at(q, ts)), x, ge), x => (%some_eq(u, q, e) : M.Yes(linked_at(_, ts))
        x))
    case Con{+u, +r} 1n++j:
      tidied_at(r, j, {1n+k : Nat}, n, ts, q, e, M.right(Nat.is_lt(k, n) || linked_at(u, ts), tidied(r, {1n+k : Nat}, n, ts), h), (%Equal.sym(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), A.add_succ(j, k)) : M.Yes(Nat.is_le(n, _))
        ge))

def All(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Data:
  M.Both(World(tiles, ins, outs), M.Yes(tidied(ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))))

def world(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, a: All(tiles, ins, outs)) -> World(tiles, ins, outs):
  (w, t) = a
  w

def neat(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, a: All(tiles, ins, outs)) -> M.Yes(tidied(ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))):
  (w, t) = a
  t

def linked_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +a: All(tiles, ins, outs), +j: Nat, +q: B.Tile, +e: At(ground(tiles, ins, outs), j, q), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j))) -> M.Yes(linked_at(q, ground(tiles, ins, outs))):
  tidied_at(ground(tiles, ins, outs), j, 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs), q, e, neat(tiles, ins, outs, a), (%Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), _))
    ge))

def link_sure(+q: B.Tile, +ts: +List<B.Tile>, b: Bool, +e: {is_span(B.block_of(q)) == b : Bool}, +h: M.Yes(is_span(B.block_of(q))), +g: M.Yes(linked_at(q, ts))) -> M.Yes(Bool.not(no_way(B.link_way(ts, q)))):
  match b:
    case True{}:
      (%e : M.Yes(Bool.not(_) || Bool.not(no_way(B.link_way(ts, q))))
        g)
    case False{}:
      Empty.absurd(M.Yes(Bool.not(no_way(B.link_way(ts, q)))), M.clash((%e : M.Yes(_)
        h)))

# From a belt outside an inlet.
def FromBelt(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +v: Stop, +x: Nat, +y: Nat, +s: Game.Rot) -> Data:
  M.Both(M.Yes(over_link(t, port_cell(x, y))), M.Both(M.Yes(takes(t, ts, B.back(s), True{}, item)), M.Yes(same_stop(arrive(B.block_of(t), j, B.back(s), n), v))))

def from_belt_go(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +v: Stop, +x: Nat, +y: Nat, +s: Game.Rot, +b: B.Block, +one: {B.size(b) == 1n : Nat}, h: BeltStep(t, ts, item, n, j, v, B.touching(in_tile(b, x, y, s), t), B.back(s))) -> FromBelt(t, ts, item, n, j, v, x, y, s):
  (+o, r) = h
  ((%near_cell(s, x, y) : M.Yes(over_link(t, _))
    fronts(s, G1{}, x, y, B.back(s), t, b, B.back(s), None{}, one, o)), r)

def from_belt(+b: B.Block, +k: M.Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +h: M.Yes(hopped(in_tile(b, x, y, s), t, ts, item, Stop{i, d, n}, j, v))) -> FromBelt(t, ts, item, n, j, v, x, y, s):
  from_belt_go(t, ts, item, n, j, v, x, y, s, b, belt_one(b, k), belt_step(spot_out(x, y, s, G1{}), b, B.back(s), t, ts, item, i, d, n, j, v, k, h))

# Two blocks over one cell are one.
def same_tile(+ts: +List<B.Tile>, +i: Nat, +j: Nat, +t: B.Tile, +q: B.Tile, +l: Game.Link, +ei: At(ts, i, t), +ej: At(ts, j, q), +hi: M.Yes(over_link(t, l)), +hj: M.Yes(over_link(q, l)), +ap: M.Yes(B.apart(ts))) -> {t == q : B.Tile}:
  at_same(ts, j, t, q, (%one_block(ts, i, j, t, q, l, ei, ej, hi, hj, ap) : At(ts, _, t)
    ei), ej)

def void_nv(+o: P.Outlet, +g: Gap) -> M.Yes(is_void(B.block_of(void_tile(o, g)))):
  match o:
    case P.Outlet{x, y, d}:
      %Equal.sym(B.Block, B.block_of(B.outside(B.Void{}, spot_out(x, y, d, g), d, None{})), B.Void{}, outside_block(spot_out(x, y, d, g), B.Void{}, d, None{})) : M.Yes(is_void(_))
      {==}

def void_over(o: P.Outlet) -> M.Yes(over_link(void_tile(o, G2{}), spot_out(out_x(o), out_y(o), out_side(o), G2{}))):
  match o:
    case P.Outlet{+x, +y, +d}:
      self_over(spot_out(x, y, d, G2{}), B.Void{}, d, None{}, {==})

def out_same(o: P.Outlet) -> {out_tile(o) == B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}) : B.Tile}:
  match o:
    case P.Outlet{x, y, d}:
      {==}

def void_same(o: P.Outlet, +g: Gap) -> {void_tile(o, g) == B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}) : B.Tile}:
  match o:
    case P.Outlet{x, y, d}:
      {==}

def ahead_belt_go(+x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +r: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +v: Stop, h: BeltStep(t, ts, item, n, j, v, B.touching(B.outside(B.Conveyor{}, spot_out(x, y, s, g), r, None{}), t), r)) -> M.Yes(over_link(t, step_link(spot_out(x, y, s, g), r))):
  (+o, z) = h
  fronts(s, g, x, y, r, t, B.Conveyor{}, r, None{}, {==}, o)

def ahead_belt(+x: Nat, +y: Nat, +s: Game.Rot, +g: Gap, +r: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +h: M.Yes(hopped(B.outside(B.Conveyor{}, spot_out(x, y, s, g), r, None{}), t, ts, item, Stop{i, d, n}, j, v))) -> M.Yes(over_link(t, step_link(spot_out(x, y, s, g), r))):
  ahead_belt_go(x, y, s, g, r, t, ts, item, n, j, v, belt_step(spot_out(x, y, s, g), B.Conveyor{}, r, t, ts, item, i, d, n, j, v, {==}, h))

# The conveyor outside an outlet hands to a sink.
def from_out_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +c: B.Tile, x: BeltOut(outs, ground(tiles, ins, outs), c), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +t: B.Tile, +ej: At(ground(tiles, ins, outs), j, t), +h: M.Yes(hopped(c, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) -> M.Yes(is_void(B.block_of(t))):
  (n0, a) = x
  (+o, a1) = a
  (e, a2) = a1
  (+eo, a3) = a2
  (+k, ek) = a3
  +eqt = {Equal.trans(B.Tile, c, out_tile(o), B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}), Equal.sym(B.Tile, out_tile(o), c, eo), out_same(o)) : {c == B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}) : B.Tile}}
  +ov = {ahead_belt(out_x(o), out_y(o), out_side(o), G1{}, out_side(o), t, ground(tiles, ins, outs), item, i, d, n, j, v, (%eqt : M.Yes(hopped(_, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))
    h)) : M.Yes(over_link(t, step_link(spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o))))}
  (%same_tile(ground(tiles, ins, outs), k, j, void_tile(o, G2{}), t, spot_out(out_x(o), out_y(o), out_side(o), G2{}), ek, ej, void_over(o), (%next_cell(out_side(o), out_x(o), out_y(o)) : M.Yes(over_link(t, _))
    ov), world_apart(tiles, ins, outs, w)) : M.Yes(is_void(B.block_of(_)))
    void_nv(o, G2{}))

def from_void(+c: B.Tile, +ts: +List<B.Tile>, +outs: +List<P.Outlet>, x: Voided(outs, c), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +t: B.Tile, +h: M.Yes(hopped(c, t, ts, item, Stop{i, d, n}, j, v))) -> Empty:
  (n0, a) = x
  (+o, a1) = a
  (+g, a2) = a1
  (e, eo) = a2
  void_step(spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), t, ts, item, i, d, n, j, v, (%Equal.trans(B.Tile, c, void_tile(o, g), B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}), Equal.sym(B.Tile, void_tile(o, g), c, eo), void_same(o, g)) : M.Yes(hopped(_, t, ts, item, Stop{i, d, n}, j, v))
    h))

# Whatever stands on a port is the print's.
def is_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +x: Nat, +y: Nat, -s: Game.Rot, +j: Nat, +t: B.Tile, +ej: At(ground(tiles, ins, outs), j, t), +ov: M.Yes(over_link(t, port_cell(x, y))), h: Stand(tiles, ins, outs, x, y, s)) -> M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))):
  (+i, h1) = h
  (+u, h2) = h1
  (eu, h3) = h2
  (+eg, h4) = h3
  (+c, h5) = h4
  (lt, h6) = h5
  (%one_block(ground(tiles, ins, outs), i, j, u, t, port_cell(x, y), eg, ej, c, ov, world_apart(tiles, ins, outs, w)) : M.Yes(Nat.is_lt(_, B.tlen(B.shift(tiles))))
    lt)

# From the bridge or phase conveyor outside an inlet: to that inlet's block.
def FromSpan(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +t: B.Tile, +j: Nat, +v: Stop, +x: Nat, +y: Nat) -> Data:
  M.Both(M.Yes(is_span(B.block_of(t))), M.Both(M.Yes(same_stop(body(j), v)), M.Both(M.Yes(over_link(t, port_cell(x, y))), M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))))))

def span_done(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +t: B.Tile, +j: Nat, +v: Stop, +x: Nat, +y: Nat, +i: Nat, +u: B.Tile, +ei: At(ground(tiles, ins, outs), i, u), +ej: At(ground(tiles, ins, outs), j, t), +ev: {at_of(v) == j : Nat}, +c: M.Yes(over_link(u, port_cell(x, y))), +lt: M.Yes(Nat.is_lt(i, B.tlen(B.shift(tiles)))), h: M.Both(M.Yes(is_span(B.block_of(u))), M.Yes(same_stop(body(i), v)))) -> FromSpan(tiles, ins, outs, t, j, v, x, y):
  (sp, +sv) = h
  +ij = {Equal.trans(Nat, i, at_of(v), j, Equal.cong(Stop, Nat, at_of, body(i), v, stop_true(body(i), v, sv)), ev) : {i == j : Nat}}
  +ut = {at_same(ground(tiles, ins, outs), j, u, t, (%ij : At(ground(tiles, ins, outs), _, u)
    ei), ej) : {u == t : B.Tile}}
  ((%ut : M.Yes(is_span(B.block_of(_)))
    sp), ((%ij : M.Yes(same_stop(body(_), v))
    sv), ((%ut : M.Yes(over_link(_, port_cell(x, y)))
    c), (%ij : M.Yes(Nat.is_lt(_, B.tlen(B.shift(tiles))))
    lt))))

def span_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +item: M.Item, +j: Nat, +v: Stop, +ej: At(ground(tiles, ins, outs), j, t), +ev: {at_of(v) == j : Nat}, +h: M.Yes(by_link(B.link_way(ground(tiles, ins, outs), far_tile(b, x, y, s)), v)), st: Stand(tiles, ins, outs, x, y, s)) -> FromSpan(tiles, ins, outs, t, j, v, x, y):
  (+i, h1) = st
  (+u, h2) = h1
  (eu, h3) = h2
  (+eg, h4) = h3
  (+c, h5) = h4
  (+lt, h6) = h5
  (o, h7) = h6
  (fu, fg) = h7
  span_done(tiles, ins, outs, t, j, v, x, y, i, u, eg, ej, ev, c, lt, link_home(spot_out(x, y, s, G2{}), b, B.back(s), x, y, ground(tiles, ins, outs), i, u, v, fg, h))

def from_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +a: All(tiles, ins, outs), +b: B.Block, +k: M.Yes(is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +i: Nat, +ei: At(ground(tiles, ins, outs), i, far_tile(b, x, y, s)), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +t: B.Tile, +item: M.Item, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +ej: At(ground(tiles, ins, outs), j, t), +ev: {at_of(v) == j : Nat},
  +h: M.Yes(hopped(far_tile(b, x, y, s), t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v)), st: Stand(tiles, ins, outs, x, y, s)) -> FromSpan(tiles, ins, outs, t, j, v, x, y):
  +q = {far_tile(b, x, y, s) : B.Tile}
  +sp = {(%Equal.sym(B.Block, B.block_of(q), b, outside_block(spot_out(x, y, s, G2{}), b, B.back(s), Some{port_cell(x, y)})) : M.Yes(is_span(_))
    k) : M.Yes(is_span(B.block_of(q)))}
  span_go(tiles, ins, outs, b, x, y, s, t, item, j, v, ej, ev, span_step(spot_out(x, y, s, G2{}), b, B.back(s), Some{port_cell(x, y)}, t, ground(tiles, ins, outs), item, i, d, n, j, v, k, link_sure(q, ground(tiles, ins, outs), is_span(B.block_of(q)), {==}, sp, linked_out(tiles, ins, outs, a, i, q, ei, ge)), h), st)

# ---- Into the supply belts: never ----

def belt_no_stack(t: B.Tile, +i: Nat, +s: Game.Rot, +h: M.Yes(belt_spot(Some{B.Spot{i, t}}, s)), +g: M.Yes(B.stack_block(B.block_of(t)))) -> Empty:
  match t:
    case B.Tile{b, x, y, +rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          M.clash(g)
        case B.Node{}:
          M.clash(g)
        case B.Conveyor{}:
          M.clash(g)
        case B.Titanium{}:
          M.clash(g)
        case B.Armored{}:
          M.clash(g)
        case B.Junction{}:
          M.clash(g)
        case B.Bridge{}:
          M.clash(g)
        case B.Phase{}:
          M.clash(g)
        case B.Sorter{}:
          M.clash(g)
        case B.Inverted{}:
          M.clash(g)
        case B.Router{}:
          M.clash(g)
        case B.Distributor{}:
          M.clash(g)
        case B.Overflow{}:
          M.clash(g)
        case B.Underflow{}:
          M.clash(g)
        case B.Unloader{}:
          M.clash(g)
        case B.Driver{}:
          M.clash(g)
        case B.Void{}:
          M.clash(g)
        case B.Plastanium{}:
          M.clash(h)

def near_direct(en: B.Entry, -f: Maybe<&2, B.Spot>, -s: Game.Rot, +ok: M.Yes(entry_ok(en, f, s)), +h: M.Yes(is_g1(gap_of(en)))) -> M.Yes(belt_spot(f, s)):
  match en:
    case B.Direct{}:
      ok
    case B.Pushed{b}:
      Empty.absurd(M.Yes(belt_spot(f, s)), M.clash(h))
    case B.Beamed{b}:
      Empty.absurd(M.Yes(belt_spot(f, s)), M.clash(h))

def no_push(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: At(B.shift(tiles), i, t), +p: P.Inlet, h: Pushes(t, in_x(p), in_y(p), gap_of(entry_in(B.shift(tiles), p)))) -> Empty:
  (+g, r) = h
  (+f, c) = r
  belt_no_stack(t, i, in_side(p), (%found_at(B.shift(tiles), i, t, port_cell(in_x(p), in_y(p)), e, c, apart_left(B.shift(tiles), rim_of(tiles, ins, outs), world_apart(tiles, ins, outs, w))) : M.Yes(belt_spot(_, in_side(p)))
    near_direct(entry_in(B.shift(tiles), p), find_at(B.shift(tiles), port_cell(in_x(p), in_y(p)), 0n), in_side(p), entry_in_ok(p, B.shift(tiles)), g)), f)

def looks(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot, h: Stand(tiles, ins, outs, x, y, s)) -> M.Yes(B.looks_out(B.bounds(tiles), x, y, s)):
  (i, h1) = h
  (u, h2) = h1
  (eu, h3) = h2
  (eg, h4) = h3
  (c, h5) = h4
  (lt, h6) = h5
  (o, h7) = h6
  o

# The print hands nothing to a supply belt.
def own_supply(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: At(B.shift(tiles), i, t), +c: B.Tile, x: Supply(ins, B.shift(tiles), ground(tiles, ins, outs), low(tiles, ins, outs), c), +item: M.Item, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +ej: At(ground(tiles, ins, outs), j, c), +ev: {at_of(v) == j : Nat}, +h: M.Yes(hopped(t, c, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) -> Empty:
  (+n0, a) = x
  (+p, a1) = a
  (+ep, a2) = a1
  (+eq, a3) = a2
  +g = gap_of(entry_in(B.shift(tiles), p))
  +qe = {Equal.sym(B.Tile, supply_tile(in_x(p), in_y(p), in_side(p), g), c, eq) : {c == supply_tile(in_x(p), in_y(p), in_side(p), g) : B.Tile}}
  no_push(tiles, ins, outs, w, i, t, e, p, push_in(tiles, ground(tiles, ins, outs), i, t, e, in_x(p), in_y(p), in_side(p), g, B.Conveyor{}, {==}, item, d, looks(tiles, ins, outs, in_x(p), in_y(p), in_side(p), stand_in(tiles, ins, outs, w, n0, p, ep)),
    touch_ways(t, supply_tile(in_x(p), in_y(p), in_side(p), g), ground(tiles, ins, outs), item, i, d, n, j, v, (%qe : At(ground(tiles, ins, outs), j, _)
      ej), ev, (%Equal.sym(B.Block, B.block_of(supply_tile(in_x(p), in_y(p), in_side(p), g)), B.Conveyor{}, outside_block(spot_out(in_x(p), in_y(p), in_side(p), g), B.Conveyor{}, B.back(in_side(p)), None{})) : {is_span(_) == False{} : Bool}
        {==}), (%qe : M.Yes(hopped(t, _, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))
      h))))

# A supply belt hands to a block with a lower number than all supply belts.
def supply_low(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +c: B.Tile, x: Supply(ins, B.shift(tiles), ground(tiles, ins, outs), low(tiles, ins, outs), c), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +t: B.Tile, +ej: At(ground(tiles, ins, outs), j, t), +h: M.Yes(hopped(c, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) -> M.Yes(Nat.is_lt(j, low(tiles, ins, outs))):
  (n0, a) = x
  (+p, a1) = a
  (ep, a2) = a1
  (+eq, a3) = a2
  (+k, a4) = a3
  (+u, a5) = a4
  (+ek, a6) = a5
  (+ov, lt) = a6
  +g = gap_of(entry_in(B.shift(tiles), p))
  (%one_block(ground(tiles, ins, outs), k, j, u, t, step_link(spot_out(in_x(p), in_y(p), in_side(p), g), B.back(in_side(p))), ek, ej, ov,
    ahead_belt(in_x(p), in_y(p), in_side(p), g, B.back(in_side(p)), t, ground(tiles, ins, outs), item, i, d, n, j, v, (%Equal.sym(B.Tile, supply_tile(in_x(p), in_y(p), in_side(p), g), c, eq) : M.Yes(hopped(_, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))
      h)), world_apart(tiles, ins, outs, w)) : M.Yes(Nat.is_lt(_, low(tiles, ins, outs)))
    lt)

def belt_own_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +t: B.Tile, +item: M.Item, +n: Nat, +j: Nat, +v: Stop, +x: Nat, +y: Nat, +s: Game.Rot, +ej: At(ground(tiles, ins, outs), j, t), st: Stand(tiles, ins, outs, x, y, s), h: FromBelt(t, ground(tiles, ins, outs), item, n, j, v, x, y, s)) -> M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))):
  (+o, r) = h
  is_own(tiles, ins, outs, w, x, y, s, j, t, ej, o, st)

def belt_in_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +c: B.Tile, x: BeltIn(ins, c), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +t: B.Tile, +ej: At(ground(tiles, ins, outs), j, t), +h: M.Yes(hopped(c, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) -> M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))):
  (+n0, a) = x
  (+p, a1) = a
  (+ep, a2) = a1
  (+b, a3) = a2
  (+k, eq) = a3
  belt_own_go(tiles, ins, outs, w, t, item, n, j, v, in_x(p), in_y(p), in_side(p), ej, stand_in(tiles, ins, outs, w, n0, p, ep), from_belt(b, k, in_x(p), in_y(p), in_side(p), t, ground(tiles, ins, outs), item, i, d, n, j, v, (%Equal.sym(B.Tile, in_tile(b, in_x(p), in_y(p), in_side(p)), c, eq) : M.Yes(hopped(_, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))
    h)))

def span_own_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +t: B.Tile, +j: Nat, +v: Stop, +x: Nat, +y: Nat, h: FromSpan(tiles, ins, outs, t, j, v, x, y)) -> M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))):
  (a, h1) = h
  (b, h2) = h1
  (c, lt) = h2
  lt

def span_in_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +c: B.Tile, x: SpanIn(ins, c), +item: M.Item, +i: Nat, +ei: At(ground(tiles, ins, outs), i, c), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +t: B.Tile, +ej: At(ground(tiles, ins, outs), j, t), +ev: {at_of(v) == j : Nat}, +h: M.Yes(hopped(c, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) -> M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))):
  (+n0, a) = x
  (+p, a1) = a
  (+ep, a2) = a1
  (+b, a3) = a2
  (+k, eq) = a3
  +qe = {Equal.sym(B.Tile, far_tile(b, in_x(p), in_y(p), in_side(p)), c, eq) : {c == far_tile(b, in_x(p), in_y(p), in_side(p)) : B.Tile}}
  span_own_go(tiles, ins, outs, t, j, v, in_x(p), in_y(p), from_span(tiles, ins, outs, al, b, k, in_x(p), in_y(p), in_side(p), i, (%qe : At(ground(tiles, ins, outs), i, _)
    ei), ge, t, item, d, n, j, v, ej, ev, (%qe : M.Yes(hopped(_, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))
    h), stand_in(tiles, ins, outs, world(tiles, ins, outs, al), n0, p, ep)))

# ---- The next stop of a trail ----

def tile_do(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +k: Nat, +item: M.Item, +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +h: M.Yes(can_at(m, ts, k, item)), -Z: Type, go: @q:B.Tile -> At(ts, k, q) -> Z) -> Z:
  match m:
    case None{}:
      Empty.absurd(Z, M.clash(h))
    case Some{+q}:
      go(q)(e)

def step_from(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop, +h: M.Yes(step(ts, item, a, b))) -> M.Yes(carries(ts, item, a)):
  +c = carries(ts, item, a) && carries(ts, item, b)
  M.left(carries(ts, item, a), carries(ts, item, b), M.left(c, hop(List.get(&2, B.Tile, ts, at_of(a)), List.get(&2, B.Tile, ts, at_of(b)), ts, item, a, at_of(b), b), h))

def step_into(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop, +h: M.Yes(step(ts, item, a, b))) -> M.Yes(carries(ts, item, b)):
  +c = carries(ts, item, a) && carries(ts, item, b)
  M.right(carries(ts, item, a), carries(ts, item, b), M.left(c, hop(List.get(&2, B.Tile, ts, at_of(a)), List.get(&2, B.Tile, ts, at_of(b)), ts, item, a, at_of(b), b), h))

def step_hop(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop, +p: B.Tile, +q: B.Tile, +ep: At(ts, at_of(a), p), +eq: At(ts, at_of(b), q), +h: M.Yes(step(ts, item, a, b))) -> M.Yes(hopped(p, q, ts, item, a, at_of(b), b)):
  +c = carries(ts, item, a) && carries(ts, item, b)
  (%eq : M.Yes(hop(Some{p}, _, ts, item, a, at_of(b), b))
    (%ep : M.Yes(hop(_, List.get(&2, B.Tile, ts, at_of(b)), ts, item, a, at_of(b), b))
      M.right(c, hop(List.get(&2, B.Tile, ts, at_of(a)), List.get(&2, B.Tile, ts, at_of(b)), ts, item, a, at_of(b), b), h)))

def settled(+b: B.Block) -> Bool:
  Bool.not(is_gate(b)) && Bool.not(is_junction(b))

# Any but a gate, a sorter or a junction has only one stop.
def calm(+q: B.Tile, +v: Stop) -> Bool:
  Bool.not(settled(B.block_of(q))) || same_stop(body(at_of(v)), v)

def calm_body(+q: B.Tile, +j: Nat, +v: Stop, +h: M.Yes(same_stop(body(j), v))) -> M.Yes(calm(q, v)):
  or_r(Bool.not(settled(B.block_of(q))), same_stop(body(at_of(v)), v), (%stop_true(body(j), v, h) : M.Yes(same_stop(body(at_of(_)), _))
    stop_same(body(j))))

def calm_arrive(b: B.Block, +k: Nat, +d: Game.Rot, +n: Nat, +v: Stop, +h: M.Yes(same_stop(arrive(b, k, d, n), v))) -> M.Yes(Bool.not(settled(b)) || same_stop(body(at_of(v)), v)):
  match b:
    case B.Smelter{}:
      calm_body(B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Node{}:
      calm_body(B.Tile{B.Node{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Conveyor{}:
      calm_body(B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Titanium{}:
      calm_body(B.Tile{B.Titanium{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Armored{}:
      calm_body(B.Tile{B.Armored{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Plastanium{}:
      calm_body(B.Tile{B.Plastanium{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      calm_body(B.Tile{B.Bridge{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Phase{}:
      calm_body(B.Tile{B.Phase{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      calm_body(B.Tile{B.Router{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Distributor{}:
      calm_body(B.Tile{B.Distributor{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      calm_body(B.Tile{B.Unloader{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Driver{}:
      calm_body(B.Tile{B.Driver{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)
    case B.Void{}:
      calm_body(B.Tile{B.Void{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}, k, v, h)

def calm_side(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, a: Stop, +j: Nat, +v: Stop, +h: M.Yes(by_side(m, p, q, ts, item, a, j, v))) -> M.Yes(calm(q, v)):
  match m a:
    case None{} +a:
      Empty.absurd(M.Yes(calm(q, v)), M.clash(h))
    case Some{+o} Stop{+i, +d, +n}:
      +x = same_stop(arrive(B.block_of(q), j, o, n), v)
      calm_arrive(B.block_of(q), j, o, n, v, M.left(x, shallow(v), M.left(x && shallow(v), (gives(p, ts, i, d, o, item) && takes(q, ts, o, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), q, item), h)))

def calm_link(m: Maybe<&2, B.Way>, +q: B.Tile, +v: Stop, +h: M.Yes(by_link(m, v))) -> M.Yes(calm(q, v)):
  match m:
    case None{}:
      Empty.absurd(M.Yes(calm(q, v)), M.clash(h))
    case Some{B.Way{+k, d}}:
      calm_body(q, k, v, h)

def calm_hop(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +j: Nat, +v: Stop, +h: M.Yes(hopped(p, q, ts, item, a, j, v))) -> M.Yes(calm(q, v)):
  or_do(by_side(B.touching(p, q), p, q, ts, item, a, j, v), by_link(B.link_way(ts, p), v) || by_stack(p, ts, j, v), M.Yes(calm(q, v)), h, x => calm_side(B.touching(p, q), p, q, ts, item, a, j, v, x),
    y => or_do(by_link(B.link_way(ts, p), v), by_stack(p, ts, j, v), M.Yes(calm(q, v)), y, x => calm_link(B.link_way(ts, p), q, v, x), x => calm_body(q, j, v, M.right(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), j), same_stop(Stop{j, Game.East{}, 0n}, v), x))))

# A step to a stop v whose block is q.
def calm_step(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +v: Stop, +q: B.Tile, +eq: At(ts, at_of(v), q), +h: M.Yes(step(ts, item, a, v))) -> M.Yes(calm(q, v)):
  tile_do(List.get(&2, B.Tile, ts, at_of(a)), ts, at_of(a), item, {==}, step_from(ts, item, a, v, h), M.Yes(calm(q, v)), +p => +ep => calm_hop(p, q, ts, item, a, at_of(v), v, step_hop(ts, item, a, v, p, q, ep, eq, h)))

def calm_true(q: B.Tile, +v: Stop, +h: M.Yes(calm(q, v)), +g: M.Yes(B.stack_block(B.block_of(q)))) -> {body(at_of(v)) == v : Stop}:
  match q:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Node{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Conveyor{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Titanium{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Armored{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Junction{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Bridge{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Phase{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Sorter{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Inverted{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Router{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Distributor{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Overflow{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Underflow{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Unloader{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Driver{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Void{}:
          Empty.absurd({body(at_of(v)) == v : Stop}, M.clash(g))
        case B.Plastanium{}:
          stop_true(body(at_of(v)), v, h)

def calm_fed_go(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +k: Nat, +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +d: Game.Rot, +v: Stop, +q: B.Tile, +eq: At(ts, at_of(v), q), +h: M.Yes(fed_stop(m, k, d, v))) -> M.Yes(calm(q, v)):
  match m:
    case None{}:
      Empty.absurd(M.Yes(calm(q, v)), M.clash(h))
    case Some{+t}:
      (%at_same(ts, k, t, q, e, (%stop_at(B.block_of(t), k, d, 0n, v, h) : At(ts, _, q)
        eq)) : M.Yes(calm(_, v))
        calm_arrive(B.block_of(t), k, d, 0n, v, h))

def calm_fed(m: Maybe<&2, Nat>, +ts: +List<B.Tile>, +d: Game.Rot, +v: Stop, +q: B.Tile, +eq: At(ts, at_of(v), q), +h: M.Yes(fed_here(m, ts, d, v))) -> M.Yes(calm(q, v)):
  match m:
    case None{}:
      Empty.absurd(M.Yes(calm(q, v)), M.clash(h))
    case Some{+k}:
      calm_fed_go(List.get(&2, B.Tile, ts, k), ts, k, {==}, d, v, q, eq, h)

def calm_start(fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +v: Stop, +q: B.Tile, +eq: At(ts, at_of(v), q), +h: M.Yes(fed_at(fs, ts, item, v))) -> M.Yes(calm(q, v)):
  match fs:
    case Nil{}:
      Empty.absurd(M.Yes(calm(q, v)), M.clash(h))
    case Con{B.Feed{+en, +d, bk, +i, rt}, +r}:
      or_do(M.same_item(i, item) && fed_here(en, ts, d, v), fed_at(r, ts, item, v), M.Yes(calm(q, v)), h, x => calm_fed(en, ts, d, v, q, eq, M.right(M.same_item(i, item), fed_here(en, ts, d, v), x)), x => calm_start(r, ts, item, v, q, eq, x))

# ---- Along a trail ----

def Lives(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +r: +List<Stop>) -> Data:
  M.Yes(route(a <> r, on, ts, item) && start_at(last(a <> r), on, fs, ts, item))

def live_step(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop, +r: +List<Stop>, +h: Lives(on, fs, ts, item, a, b <> r)) -> M.Yes(along(on, ts, item, a, b)):
  M.left(along(on, ts, item, a, b), route(b <> r, on, ts, item), M.left(along(on, ts, item, a, b) && route(b <> r, on, ts, item), start_at(last(b <> r), on, fs, ts, item), h))

def live_rest(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop, +r: +List<Stop>, +h: Lives(on, fs, ts, item, a, b <> r)) -> Lives(on, fs, ts, item, b, r):
  +x = along(on, ts, item, a, b) && route(b <> r, on, ts, item)
  M.joined(route(b <> r, on, ts, item), start_at(last(b <> r), on, fs, ts, item), M.right(along(on, ts, item, a, b), route(b <> r, on, ts, item), M.left(x, start_at(last(b <> r), on, fs, ts, item), h)), M.right(x, start_at(last(b <> r), on, fs, ts, item), h))

def stay(+a: Stop, +ts: +List<B.Tile>, +n: Nat) -> Bool:
  Nat.is_lt(at_of(a), n) || span_at(List.get(&2, B.Tile, ts, at_of(a)))

def stays_more(a: Stop, +r: +List<Stop>, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(stay(a, ts, n)), +g: M.Yes(stays(r, ts, n))) -> M.Yes(stays(a <> r, ts, n)):
  match a:
    case Stop{+i, d, m}:
      M.joined(Nat.is_lt(i, n) || span_at(List.get(&2, B.Tile, ts, i)), stays(r, ts, n), h, g)

# on: the list leaves through an outlet. Else it enters through an inlet for the item.
def gone(m: Maybe<&2, Stop>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+a}:
      match on:
        case True{}:
          leaves(outs, ts, a)
        case False{}:
          enters(ins, ts, item, a)

# A list from a, that stays in the print.
def Found(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Stop) -> Type:
  &ys:+List<Stop> -> M.Both(M.Yes(route(a <> ys, on, ground(tiles, ins, outs), item) && stays(a <> ys, ground(tiles, ins, outs), B.tlen(B.shift(tiles)))), M.Yes(gone(last(a <> ys), on, ins, outs, ground(tiles, ins, outs), item)))

def found_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Stop, +s: M.Yes(stay(a, ground(tiles, ins, outs), B.tlen(B.shift(tiles)))), +g: M.Yes(gone(Some{a}, on, ins, outs, ground(tiles, ins, outs), item))) -> Found(tiles, ins, outs, on, item, a):
  (Nil{}, (stays_more(a, Nil{}, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), s, {==}), g))

def found_cons(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Stop, +b: Stop, +s: M.Yes(stay(a, ground(tiles, ins, outs), B.tlen(B.shift(tiles)))), +h: M.Yes(along(on, ground(tiles, ins, outs), item, a, b)), f: Found(tiles, ins, outs, on, item, b)) -> Found(tiles, ins, outs, on, item, a):
  (+ys, r) = f
  (+x, g) = r
  +ro = route(b <> ys, on, ground(tiles, ins, outs), item)
  +sy = stays(b <> ys, ground(tiles, ins, outs), B.tlen(B.shift(tiles)))
  (b <> ys, (M.joined(along(on, ground(tiles, ins, outs), item, a, b) && ro, stays(a <> (b <> ys), ground(tiles, ins, outs), B.tlen(B.shift(tiles))), M.joined(along(on, ground(tiles, ins, outs), item, a, b), ro, h, M.left(ro, sy, x)), stays_more(a, b <> ys, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), s, M.right(ro, sy, x))), g))

def own_stay(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +a: Stop, +t: B.Tile, +e: At(B.shift(tiles), at_of(a), t)) -> M.Yes(stay(a, ground(tiles, ins, outs), B.tlen(B.shift(tiles)))):
  or_l(Nat.is_lt(at_of(a), B.tlen(B.shift(tiles))), span_at(List.get(&2, B.Tile, ground(tiles, ins, outs), at_of(a))), at_short(B.shift(tiles), at_of(a), t, e))

def in_site(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat, +t: B.Tile, +e: At(B.shift(tiles), i, t)) -> At(ground(tiles, ins, outs), i, t):
  at_left(B.shift(tiles), i, rim_of(tiles, ins, outs), t, e)

def calm_is(+q: B.Tile, +v: Stop, +h: M.Yes(calm(q, v)), +g: M.Yes(settled(B.block_of(q)))) -> {body(at_of(v)) == v : Stop}:
  or_do(Bool.not(settled(B.block_of(q))), same_stop(body(at_of(v)), v), {body(at_of(v)) == v : Stop}, h, x => Empty.absurd({body(at_of(v)) == v : Stop}, not_both(settled(B.block_of(q)), g, x)), y => stop_true(body(at_of(v)), v, y))

def belt_kind(b: B.Block, +k: M.Yes(B.is_belt(b))) -> M.Both(M.Yes(settled(b)), {is_void(b) == False{} : Bool}):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Smelter{})), {is_void(B.Smelter{}) == False{} : Bool}), M.clash(k))
    case B.Node{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Node{})), {is_void(B.Node{}) == False{} : Bool}), M.clash(k))
    case B.Plastanium{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Plastanium{})), {is_void(B.Plastanium{}) == False{} : Bool}), M.clash(k))
    case B.Junction{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Junction{})), {is_void(B.Junction{}) == False{} : Bool}), M.clash(k))
    case B.Bridge{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Bridge{})), {is_void(B.Bridge{}) == False{} : Bool}), M.clash(k))
    case B.Phase{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Phase{})), {is_void(B.Phase{}) == False{} : Bool}), M.clash(k))
    case B.Sorter{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Sorter{})), {is_void(B.Sorter{}) == False{} : Bool}), M.clash(k))
    case B.Inverted{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Inverted{})), {is_void(B.Inverted{}) == False{} : Bool}), M.clash(k))
    case B.Router{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Router{})), {is_void(B.Router{}) == False{} : Bool}), M.clash(k))
    case B.Distributor{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Distributor{})), {is_void(B.Distributor{}) == False{} : Bool}), M.clash(k))
    case B.Overflow{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Overflow{})), {is_void(B.Overflow{}) == False{} : Bool}), M.clash(k))
    case B.Underflow{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Underflow{})), {is_void(B.Underflow{}) == False{} : Bool}), M.clash(k))
    case B.Unloader{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Unloader{})), {is_void(B.Unloader{}) == False{} : Bool}), M.clash(k))
    case B.Driver{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Driver{})), {is_void(B.Driver{}) == False{} : Bool}), M.clash(k))
    case B.Void{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Void{})), {is_void(B.Void{}) == False{} : Bool}), M.clash(k))
    case B.Conveyor{}:
      ({==}, {==})
    case B.Titanium{}:
      ({==}, {==})
    case B.Armored{}:
      ({==}, {==})

def span_kind(b: B.Block, +k: M.Yes(is_span(b))) -> M.Both(M.Yes(settled(b)), {is_void(b) == False{} : Bool}):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Smelter{})), {is_void(B.Smelter{}) == False{} : Bool}), M.clash(k))
    case B.Node{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Node{})), {is_void(B.Node{}) == False{} : Bool}), M.clash(k))
    case B.Conveyor{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Conveyor{})), {is_void(B.Conveyor{}) == False{} : Bool}), M.clash(k))
    case B.Titanium{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Titanium{})), {is_void(B.Titanium{}) == False{} : Bool}), M.clash(k))
    case B.Armored{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Armored{})), {is_void(B.Armored{}) == False{} : Bool}), M.clash(k))
    case B.Plastanium{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Plastanium{})), {is_void(B.Plastanium{}) == False{} : Bool}), M.clash(k))
    case B.Junction{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Junction{})), {is_void(B.Junction{}) == False{} : Bool}), M.clash(k))
    case B.Sorter{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Sorter{})), {is_void(B.Sorter{}) == False{} : Bool}), M.clash(k))
    case B.Inverted{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Inverted{})), {is_void(B.Inverted{}) == False{} : Bool}), M.clash(k))
    case B.Router{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Router{})), {is_void(B.Router{}) == False{} : Bool}), M.clash(k))
    case B.Distributor{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Distributor{})), {is_void(B.Distributor{}) == False{} : Bool}), M.clash(k))
    case B.Overflow{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Overflow{})), {is_void(B.Overflow{}) == False{} : Bool}), M.clash(k))
    case B.Underflow{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Underflow{})), {is_void(B.Underflow{}) == False{} : Bool}), M.clash(k))
    case B.Unloader{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Unloader{})), {is_void(B.Unloader{}) == False{} : Bool}), M.clash(k))
    case B.Driver{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Driver{})), {is_void(B.Driver{}) == False{} : Bool}), M.clash(k))
    case B.Void{}:
      Empty.absurd(M.Both(M.Yes(settled(B.Void{})), {is_void(B.Void{}) == False{} : Bool}), M.clash(k))
    case B.Bridge{}:
      ({==}, {==})
    case B.Phase{}:
      ({==}, {==})

def stack_settled(b: B.Block, +k: M.Yes(B.stack_block(b))) -> M.Yes(settled(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(settled(B.Smelter{})), M.clash(k))
    case B.Node{}:
      Empty.absurd(M.Yes(settled(B.Node{})), M.clash(k))
    case B.Conveyor{}:
      Empty.absurd(M.Yes(settled(B.Conveyor{})), M.clash(k))
    case B.Titanium{}:
      Empty.absurd(M.Yes(settled(B.Titanium{})), M.clash(k))
    case B.Armored{}:
      Empty.absurd(M.Yes(settled(B.Armored{})), M.clash(k))
    case B.Junction{}:
      Empty.absurd(M.Yes(settled(B.Junction{})), M.clash(k))
    case B.Bridge{}:
      Empty.absurd(M.Yes(settled(B.Bridge{})), M.clash(k))
    case B.Phase{}:
      Empty.absurd(M.Yes(settled(B.Phase{})), M.clash(k))
    case B.Sorter{}:
      Empty.absurd(M.Yes(settled(B.Sorter{})), M.clash(k))
    case B.Inverted{}:
      Empty.absurd(M.Yes(settled(B.Inverted{})), M.clash(k))
    case B.Router{}:
      Empty.absurd(M.Yes(settled(B.Router{})), M.clash(k))
    case B.Distributor{}:
      Empty.absurd(M.Yes(settled(B.Distributor{})), M.clash(k))
    case B.Overflow{}:
      Empty.absurd(M.Yes(settled(B.Overflow{})), M.clash(k))
    case B.Underflow{}:
      Empty.absurd(M.Yes(settled(B.Underflow{})), M.clash(k))
    case B.Unloader{}:
      Empty.absurd(M.Yes(settled(B.Unloader{})), M.clash(k))
    case B.Driver{}:
      Empty.absurd(M.Yes(settled(B.Driver{})), M.clash(k))
    case B.Void{}:
      Empty.absurd(M.Yes(settled(B.Void{})), M.clash(k))
    case B.Plastanium{}:
      {==}

def kind_a(-b: B.Block, h: M.Both(M.Yes(settled(b)), {is_void(b) == False{} : Bool})) -> M.Yes(settled(b)):
  (x, y) = h
  x

def kind_b(-b: B.Block, h: M.Both(M.Yes(settled(b)), {is_void(b) == False{} : Bool})) -> {is_void(b) == False{} : Bool}:
  (x, y) = h
  y

def in_block(+b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot) -> {B.block_of(in_tile(b, x, y, s)) == b : B.Block}:
  outside_block(spot_out(x, y, s, G1{}), b, B.back(s), None{})

def far_block(+b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot) -> {B.block_of(far_tile(b, x, y, s)) == b : B.Block}:
  outside_block(spot_out(x, y, s, G2{}), b, B.back(s), Some{port_cell(x, y)})

def not_void(-b: Bool, +a: {b == False{} : Bool}, +h: M.Yes(b)) -> Empty:
  M.clash((%a : M.Yes(_)
    h))

def both_a(-A: Data, -C: Data, h: M.Both(A, C)) -> A:
  (x, y) = h
  x

def both_b(-A: Data, -C: Data, h: M.Both(A, C)) -> C:
  (x, y) = h
  y

def low_high(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), low(tiles, ins, outs))):
  A.le_add_r(B.tlen(B.shift(tiles)), Nat.add(B.tlen(extras(tiles, ins)), B.tlen(drawn_out(tiles, outs))))

def fresh_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: Stop, h: Fresh(tiles, ins, outs, item, b)) -> M.Both(M.Yes(Nat.is_lt(at_of(b), low(tiles, ins, outs))), M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), at_of(b)))):
  (n, h1) = h
  (+p, h2) = h1
  (+c, h3) = h2
  (+q, h4) = h3
  (e, h5) = h4
  (si, h6) = h5
  (eq, h7) = h6
  (a, h8) = h7
  (+lt, h9) = h8
  (+ge, sa) = h9
  %Equal.sym(Nat, at_of(b), c, stop_at(B.block_of(q), c, B.back(in_side(p)), 0n, b, sa)) : M.Both(M.Yes(Nat.is_lt(_, low(tiles, ins, outs))), M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), _)))
  (lt, ge)

def begin_low(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: Stop, +item: M.Item, h: Begin(tiles, ins, outs, item, b)) -> M.Yes(Nat.is_lt(at_of(b), low(tiles, ins, outs))):
  match h:
    case Inl{x}:
      (e, lt) = x
      A.lt_le_trans(at_of(b), B.tlen(B.shift(tiles)), low(tiles, ins, outs), lt, low_high(tiles, ins, outs))
    case Inr{f}:
      both_a(M.Yes(Nat.is_lt(at_of(b), low(tiles, ins, outs))), M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), at_of(b))), fresh_at(tiles, ins, outs, item, b, f))

def before_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +b: Stop, +tb: B.Tile, +eb: At(ground(tiles, ins, outs), at_of(b), tb), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), at_of(b))), +nv: {is_void(B.block_of(tb)) == False{} : Bool}, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, tb, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(b), b)),
  +lo: M.Both(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), M.Yes(Nat.is_lt(i, low(tiles, ins, outs)))), k: BeltIn(ins, t) | (SpanIn(ins, t) | BeltOut(outs, ground(tiles, ins, outs), t))) -> Empty:
  match k:
    case Inl{z}:
      off(at_of(b), B.tlen(B.shift(tiles)), Empty, belt_in_own(tiles, ins, outs, world(tiles, ins, outs, al), t, z, item, i, d, n, at_of(b), b, tb, eb, h), nb)
    case Inr{Inl{z}}:
      off(at_of(b), B.tlen(B.shift(tiles)), Empty, span_in_own(tiles, ins, outs, al, t, z, item, i, e, both_a(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), M.Yes(Nat.is_lt(i, low(tiles, ins, outs))), lo), d, n, at_of(b), b, tb, eb, {==}, h), nb)
    case Inr{Inr{z}}:
      not_void(is_void(B.block_of(tb)), nv, from_out_belt(tiles, ins, outs, world(tiles, ins, outs, al), t, z, item, i, d, n, at_of(b), b, tb, eb, h))

def is_conveyor_supply(+c: B.Tile, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, x: Supply(ins, B.shift(tiles), ground(tiles, ins, outs), low(tiles, ins, outs), c)) -> {is_void(B.block_of(c)) == False{} : Bool}:
  (n0, a) = x
  (+p, a1) = a
  (ep, a2) = a1
  (eq, a3) = a2
  (%eq : {is_void(B.block_of(_)) == False{} : Bool}
    (%Equal.sym(B.Block, B.block_of(supply_tile(in_x(p), in_y(p), in_side(p), gap_of(entry_in(B.shift(tiles), p)))), B.Conveyor{}, outside_block(spot_out(in_x(p), in_y(p), in_side(p), gap_of(entry_in(B.shift(tiles), p))), B.Conveyor{}, B.back(in_side(p)), None{})) : {is_void(_) == False{} : Bool}
      {==}))

def sup_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +c: Stop, +tc: B.Tile, +ec: At(ground(tiles, ins, outs), at_of(c), tc), +hi: M.Yes(Nat.is_le(low(tiles, ins, outs), at_of(c))), x: Supply(ins, B.shift(tiles), ground(tiles, ins, outs), low(tiles, ins, outs), tc), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, tc, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(c), c)),
  +lo: M.Both(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), M.Yes(Nat.is_lt(i, low(tiles, ins, outs)))), k: BeltIn(ins, t) | (SpanIn(ins, t) | BeltOut(outs, ground(tiles, ins, outs), t))) -> Empty:
  before_side(tiles, ins, outs, al, item, c, tc, ec, A.le_trans(B.tlen(B.shift(tiles)), low(tiles, ins, outs), at_of(c), low_high(tiles, ins, outs), hi), is_conveyor_supply(tc, tiles, ins, outs, x), i, d, n, t, e, h, lo, k)

def sup_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +c: Stop, +tc: B.Tile, +ec: At(ground(tiles, ins, outs), at_of(c), tc), +hi: M.Yes(Nat.is_le(low(tiles, ins, outs), at_of(c))), x: Supply(ins, B.shift(tiles), ground(tiles, ins, outs), low(tiles, ins, outs), tc), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, tc, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(c), c)), r: Role(tiles, ins, outs, i, t)) -> Empty:
  match r:
    case Inl{z}:
      (eu, lt) = z
      own_supply(tiles, ins, outs, world(tiles, ins, outs, al), i, t, eu, tc, x, item, d, n, at_of(c), c, ec, {==}, h)
    case Inr{Inl{z}}:
      (lo, k) = z
      sup_side(tiles, ins, outs, al, item, c, tc, ec, hi, x, i, d, n, t, e, h, lo, k)
    case Inr{Inr{Inl{z}}}:
      (hj, k) = z
      off(at_of(c), low(tiles, ins, outs), Empty, supply_low(tiles, ins, outs, world(tiles, ins, outs, al), t, k, item, i, d, n, at_of(c), c, tc, ec, h), hi)
    case Inr{Inr{Inr{k}}}:
      from_void(t, ground(tiles, ins, outs), outs, k, item, i, d, n, at_of(c), c, tc, h)

# No trail reaches a supply belt.
def never_supply(r: +List<Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +c: Stop, +tc: B.Tile, +ec: At(ground(tiles, ins, outs), at_of(c), tc), +hi: M.Yes(Nat.is_le(low(tiles, ins, outs), at_of(c))), x: Supply(ins, B.shift(tiles), ground(tiles, ins, outs), low(tiles, ins, outs), tc), +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, c, r)) -> Empty:
  match r:
    case Nil{}:
      off(at_of(c), low(tiles, ins, outs), Empty, begin_low(tiles, ins, outs, c, item, begins(tiles, ins, outs, world(tiles, ins, outs, al), item, c, l)), hi)
    case Con{Stop{+i, +d, +n}, +r2}:
      +h = {live_step(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, c, Stop{i, d, n}, r2, l) : M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, c))}
      tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), i), ground(tiles, ins, outs), i, item, {==}, step_from(ground(tiles, ins, outs), item, Stop{i, d, n}, c, h), Empty, +t => +e => sup_go(tiles, ins, outs, al, item, c, tc, ec, hi, x, i, d, n, t, e, step_hop(ground(tiles, ins, outs), item, Stop{i, d, n}, c, t, tc, e, ec, h), role(tiles, ins, outs, world(tiles, ins, outs, al), i, t, e)))

# What comes before an outside block that is no sink: a block of the print.
def before_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +b: Stop, +tb: B.Tile, +eb: At(ground(tiles, ins, outs), at_of(b), tb), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), at_of(b))), +nv: {is_void(B.block_of(tb)) == False{} : Bool}, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t),
  +r: +List<Stop>, +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, Stop{i, d, n}, r), +h: M.Yes(hopped(t, tb, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(b), b)), x: Role(tiles, ins, outs, i, t)) -> At(B.shift(tiles), i, t):
  match x:
    case Inl{z}:
      (eu, lt) = z
      eu
    case Inr{Inl{z}}:
      (lo, k) = z
      Empty.absurd(At(B.shift(tiles), i, t), before_side(tiles, ins, outs, al, item, b, tb, eb, nb, nv, i, d, n, t, e, h, lo, k))
    case Inr{Inr{Inl{z}}}:
      (hj, k) = z
      Empty.absurd(At(B.shift(tiles), i, t), never_supply(r, tiles, ins, outs, al, item, Stop{i, d, n}, t, e, hj, k, l))
    case Inr{Inr{Inr{k}}}:
      Empty.absurd(At(B.shift(tiles), i, t), from_void(t, ground(tiles, ins, outs), outs, k, item, i, d, n, at_of(b), b, tb, h))

# Where an outside block that is no sink has the item from.
def Source(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: Stop) -> Type:
  Fresh(tiles, ins, outs, item, b) | (&i:Nat -> (&d:Game.Rot -> (&n:Nat -> (&t:B.Tile -> (At(B.shift(tiles), i, t) & (M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, b)) & (M.Yes(calm(t, Stop{i, d, n})) & Found(tiles, ins, outs, False{}, item, Stop{i, d, n}))))))))

def source_pick(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: Stop, +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), at_of(b))), h: Begin(tiles, ins, outs, item, b)) -> Source(tiles, ins, outs, item, b):
  match h:
    case Inl{z}:
      (en, lt) = z
      off(at_of(b), B.tlen(B.shift(tiles)), Source(tiles, ins, outs, item, b), lt, nb)
    case Inr{f}:
      Inl{f}

def source_nil(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +b: Stop, +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, b, Nil{}), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), at_of(b)))) -> Source(tiles, ins, outs, item, b):
  source_pick(tiles, ins, outs, item, b, nb, begins(tiles, ins, outs, w, item, b, l))

def calm_back(r: +List<Stop>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +v: Stop, +q: B.Tile, +eq: At(ts, at_of(v), q), +l: Lives(False{}, fs, ts, item, v, r)) -> M.Yes(calm(q, v)):
  match r:
    case Nil{}:
      calm_start(fs, ts, item, v, q, eq, l)
    case Con{+e, +r2}:
      calm_step(ts, item, e, v, q, eq, live_step(False{}, fs, ts, item, v, e, r2, l))

def source_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: Stop, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +r: +List<Stop>, +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, Stop{i, d, n}, r), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, b)), +eu: At(B.shift(tiles), i, t),
  ih: @e:At(B.shift(tiles), i, t) -> Found(tiles, ins, outs, False{}, item, Stop{i, d, n})) -> Source(tiles, ins, outs, item, b):
  Inr{(i, (d, (n, (t, (eu, (h, (calm_back(r, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, Stop{i, d, n}, t, e, l), ih(eu))))))))}

def source_cons(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +b: Stop, +tb: B.Tile, +eb: At(ground(tiles, ins, outs), at_of(b), tb), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +r: +List<Stop>, +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, Stop{i, d, n}, r), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, b)),
  ih: @e:At(B.shift(tiles), i, t) -> Found(tiles, ins, outs, False{}, item, Stop{i, d, n}), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), at_of(b))), +nv: {is_void(B.block_of(tb)) == False{} : Bool}) -> Source(tiles, ins, outs, item, b):
  source_own(tiles, ins, outs, item, b, i, d, n, t, e, r, l, h, before_go(tiles, ins, outs, al, item, b, tb, eb, nb, nv, i, d, n, t, e, r, l, step_hop(ground(tiles, ins, outs), item, Stop{i, d, n}, b, t, tb, e, eb, h), role(tiles, ins, outs, world(tiles, ins, outs, al), i, t, e)), ih)

# From the outside block of an inlet for the item into the print.
def fresh_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +si: M.Yes(M.same_item(in_item(p), item)), h: FromBelt(ta, ground(tiles, ins, outs), item, 0n, at_of(a), a, in_x(p), in_y(p), in_side(p))) -> Found(tiles, ins, outs, False{}, item, a):
  (+o, r) = h
  (+tk, sa) = r
  +eg = {in_site(tiles, ins, outs, at_of(a), ta, ea) : At(ground(tiles, ins, outs), at_of(a), ta)}
  found_one(tiles, ins, outs, False{}, item, a, own_stay(tiles, ins, outs, a, ta, ea), enters_from(ins, n0, p, ground(tiles, ins, outs), item, a, ep, si, (%Equal.sym(Maybe<&2, B.Spot>, find_at(ground(tiles, ins, outs), port_cell(in_x(p), in_y(p)), 0n), Some{B.Spot{at_of(a), ta}}, found_at(ground(tiles, ins, outs), at_of(a), ta, port_cell(in_x(p), in_y(p)), eg, o, world_apart(tiles, ins, outs, w))) : M.Yes(let_in(_, ground(tiles, ins, outs), B.back(in_side(p)), item, a))
    M.joined(same_stop(arrive(B.block_of(ta), at_of(a), B.back(in_side(p)), 0n), a), is_span(B.block_of(ta)) || takes(ta, ground(tiles, ins, outs), B.back(in_side(p)), True{}, item), sa, or_r(is_span(B.block_of(ta)), takes(ta, ground(tiles, ins, outs), B.back(in_side(p)), True{}, item), tk)))))

def span_arrive(b: B.Block, +h: M.Yes(is_span(b)), -k: Nat, -d: Game.Rot) -> {arrive(b, k, d, 0n) == body(k) : Stop}:
  match b:
    case B.Smelter{}:
      Empty.absurd({arrive(B.Smelter{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Node{}:
      Empty.absurd({arrive(B.Node{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({arrive(B.Conveyor{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({arrive(B.Titanium{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({arrive(B.Armored{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({arrive(B.Plastanium{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({arrive(B.Junction{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({arrive(B.Sorter{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({arrive(B.Inverted{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Router{}:
      Empty.absurd({arrive(B.Router{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({arrive(B.Distributor{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({arrive(B.Overflow{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({arrive(B.Underflow{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({arrive(B.Unloader{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({arrive(B.Driver{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Void{}:
      Empty.absurd({arrive(B.Void{}, k, d, 0n) == body(k) : Stop}, M.clash(h))
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}

def fresh_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +si: M.Yes(M.same_item(in_item(p), item)), h: FromSpan(tiles, ins, outs, ta, at_of(a), a, in_x(p), in_y(p))) -> Found(tiles, ins, outs, False{}, item, a):
  (+sp, r) = h
  (+sa, r2) = r
  (+o, lt) = r2
  +eg = {in_site(tiles, ins, outs, at_of(a), ta, ea) : At(ground(tiles, ins, outs), at_of(a), ta)}
  found_one(tiles, ins, outs, False{}, item, a, own_stay(tiles, ins, outs, a, ta, ea), enters_from(ins, n0, p, ground(tiles, ins, outs), item, a, ep, si, (%Equal.sym(Maybe<&2, B.Spot>, find_at(ground(tiles, ins, outs), port_cell(in_x(p), in_y(p)), 0n), Some{B.Spot{at_of(a), ta}}, found_at(ground(tiles, ins, outs), at_of(a), ta, port_cell(in_x(p), in_y(p)), eg, o, world_apart(tiles, ins, outs, w))) : M.Yes(let_in(_, ground(tiles, ins, outs), B.back(in_side(p)), item, a))
    M.joined(same_stop(arrive(B.block_of(ta), at_of(a), B.back(in_side(p)), 0n), a), is_span(B.block_of(ta)) || takes(ta, ground(tiles, ins, outs), B.back(in_side(p)), True{}, item),
      (%Equal.sym(Stop, arrive(B.block_of(ta), at_of(a), B.back(in_side(p)), 0n), body(at_of(a)), span_arrive(B.block_of(ta), sp, at_of(a), B.back(in_side(p)))) : M.Yes(same_stop(_, a))
        sa), or_l(is_span(B.block_of(ta)), takes(ta, ground(tiles, ins, outs), B.back(in_side(p)), True{}, item), sp)))))

def deep_of(a: Stop) -> Nat:
  match a:
    case Stop{i, d, n}:
      n

def fresh_belt_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +h: M.Yes(hopped(t, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a)), +cb: M.Yes(calm(t, Stop{i, d, n})),
  +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +si: M.Yes(M.same_item(in_item(p), item)), +b: B.Block, +k: M.Yes(B.is_belt(b)), +eq: {in_tile(b, in_x(p), in_y(p), in_side(p)) == t : B.Tile}) -> Found(tiles, ins, outs, False{}, item, a):
  +qe = {Equal.sym(B.Tile, in_tile(b, in_x(p), in_y(p), in_side(p)), t, eq) : {t == in_tile(b, in_x(p), in_y(p), in_side(p)) : B.Tile}}
  +st = {(%eq : M.Yes(settled(B.block_of(_)))
    (%Equal.sym(B.Block, B.block_of(in_tile(b, in_x(p), in_y(p), in_side(p))), b, in_block(b, in_x(p), in_y(p), in_side(p))) : M.Yes(settled(_))
      kind_a(b, belt_kind(b, k)))) : M.Yes(settled(B.block_of(t)))}
  +dn = {Equal.cong(Stop, Nat, deep_of, Stop{i, d, n}, body(i), Equal.sym(Stop, body(i), Stop{i, d, n}, calm_is(t, Stop{i, d, n}, cb, st))) : {n == 0n : Nat}}
  fresh_belt(tiles, ins, outs, w, item, a, ta, ea, n0, p, ep, si, (%dn : FromBelt(ta, ground(tiles, ins, outs), item, _, at_of(a), a, in_x(p), in_y(p), in_side(p))
    from_belt(b, k, in_x(p), in_y(p), in_side(p), ta, ground(tiles, ins, outs), item, i, d, n, at_of(a), a, (%qe : M.Yes(hopped(_, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a))
      h))))

def fresh_span_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)),
  +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +si: M.Yes(M.same_item(in_item(p), item)), +b: B.Block, +k: M.Yes(is_span(b)), +eq: {far_tile(b, in_x(p), in_y(p), in_side(p)) == t : B.Tile}) -> Found(tiles, ins, outs, False{}, item, a):
  +qe = {Equal.sym(B.Tile, far_tile(b, in_x(p), in_y(p), in_side(p)), t, eq) : {t == far_tile(b, in_x(p), in_y(p), in_side(p)) : B.Tile}}
  fresh_span(tiles, ins, outs, world(tiles, ins, outs, al), item, a, ta, ea, n0, p, ep, si, from_span(tiles, ins, outs, al, b, k, in_x(p), in_y(p), in_side(p), i, (%qe : At(ground(tiles, ins, outs), i, _)
    e), nb, ta, item, d, n, at_of(a), a, in_site(tiles, ins, outs, at_of(a), ta, ea), {==}, (%qe : M.Yes(hopped(_, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a))
    h), stand_in(tiles, ins, outs, world(tiles, ins, outs, al), n0, p, ep)))

def fresh_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a)), +cb: M.Yes(calm(t, Stop{i, d, n})), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)),
  +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +si: M.Yes(M.same_item(in_item(p), item)), x: Ext(in_x(p), in_y(p), in_side(p), t)) -> Found(tiles, ins, outs, False{}, item, a):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+k, eq) = z1
      fresh_belt_in(tiles, ins, outs, world(tiles, ins, outs, al), item, a, ta, ea, i, d, n, t, h, cb, n0, p, ep, si, b, k, eq)
    case Inr{z}:
      (+b, z1) = z
      (+k, eq) = z1
      fresh_span_in(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, n0, p, ep, si, b, k, eq)

def fresh_same(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)),
  +n0: Nat, +p: P.Inlet, +c: Nat, +q: B.Tile, +ep: InAt(ins, n0, p), +si: M.Yes(M.same_item(in_item(p), item)), +eq: {ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>}, +ec: At(ground(tiles, ins, outs), c, q), +sa: M.Yes(same_stop(arrive(B.block_of(q), c, B.back(in_side(p)), 0n), Stop{i, d, n}))) -> Found(tiles, ins, outs, False{}, item, a):
  +qt = {at_same(ground(tiles, ins, outs), i, q, t, (%Equal.sym(Nat, i, c, stop_at(B.block_of(q), c, B.back(in_side(p)), 0n, Stop{i, d, n}, sa)) : At(ground(tiles, ins, outs), _, q)
    ec), e) : {q == t : B.Tile}}
  fresh_ext(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, (%qt : M.Yes(calm(_, Stop{i, d, n}))
    calm_arrive(B.block_of(q), c, B.back(in_side(p)), 0n, Stop{i, d, n}, sa)), nb, n0, p, ep, si, ext_ways(p, B.shift(tiles), t, (%qt : {ext_in(B.shift(tiles), p) == Some{_} : Maybe<&2, B.Tile>}
      eq)))

def fresh_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), f: Fresh(tiles, ins, outs, item, Stop{i, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
  (+n0, h1) = f
  (+p, h2) = h1
  (+c, h3) = h2
  (+q, h4) = h3
  (+ep, h5) = h4
  (+si, h6) = h5
  (+eq, h7) = h6
  (+ec, h8) = h7
  (lt, h9) = h8
  (ge, h10) = h9
  fresh_same(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, n0, p, c, q, ep, si, eq, ec, h10)

# ---- The walk back to an inlet ----

# A plastanium conveyor on a port that hands to the belt pointing at it gets its stack back: the
# two steps cancel.
def loop_same(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +x: Nat, +y: Nat, +i: Nat, +t: B.Tile, +ei: At(ground(tiles, ins, outs), i, t), +v: Stop, +ev: {at_of(v) == i : Nat}, +cv: M.Yes(calm(t, v)), +f: M.Yes(B.stack_block(B.block_of(t))), +o: M.Yes(over_link(t, port_cell(x, y))), +a: Stop, +ta: B.Tile, +ea: At(ground(tiles, ins, outs), at_of(a), ta), +ca: M.Yes(calm(ta, a)),
  +oa: M.Yes(over_link(ta, port_cell(x, y)))) -> {v == a : Stop}:
  +ij = {one_block(ground(tiles, ins, outs), i, at_of(a), t, ta, port_cell(x, y), ei, ea, o, oa, world_apart(tiles, ins, outs, w)) : {i == at_of(a) : Nat}}
  +tt = {same_tile(ground(tiles, ins, outs), i, at_of(a), t, ta, port_cell(x, y), ei, ea, o, oa, world_apart(tiles, ins, outs, w)) : {t == ta : B.Tile}}
  +vb = {calm_is(t, v, cv, stack_settled(B.block_of(t), f)) : {body(at_of(v)) == v : Stop}}
  +ab = {calm_is(ta, a, ca, (%tt : M.Yes(settled(B.block_of(_)))
    stack_settled(B.block_of(t), f))) : {body(at_of(a)) == a : Stop}}
  Equal.trans(Stop, v, body(at_of(v)), a, Equal.sym(Stop, body(at_of(v)), v, vb), Equal.trans(Stop, body(at_of(v)), body(at_of(a)), a, Equal.cong(Nat, Stop, body, at_of(v), at_of(a), Equal.trans(Nat, at_of(v), i, at_of(a), ev, ij)), ab))

def push_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +eu: At(B.shift(tiles), i, t), +item: M.Item, +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +b: B.Block, +k: M.Yes(B.is_belt(b)), +v: Stop, +ev: At(ground(tiles, ins, outs), at_of(v), in_tile(b, in_x(p), in_y(p), in_side(p))),
  +h: M.Yes(hopped(t, in_tile(b, in_x(p), in_y(p), in_side(p)), ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(v), v))) -> Pushes(t, in_x(p), in_y(p), G1{}):
  push_in(tiles, ground(tiles, ins, outs), i, t, eu, in_x(p), in_y(p), in_side(p), G1{}, b, k, item, d, looks(tiles, ins, outs, in_x(p), in_y(p), in_side(p), stand_in(tiles, ins, outs, w, n0, p, ep)),
    touch_ways(t, in_tile(b, in_x(p), in_y(p), in_side(p)), ground(tiles, ins, outs), item, i, d, n, at_of(v), v, ev, {==}, (%Equal.sym(B.Block, B.block_of(in_tile(b, in_x(p), in_y(p), in_side(p))), b, in_block(b, in_x(p), in_y(p), in_side(p))) : {is_span(_) == False{} : Bool}
      belt_no_span(b, k)), h))

def back_loop(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(ground(tiles, ins, outs), at_of(a), ta), +ca: M.Yes(calm(ta, a)), +j: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), j, t), +c: M.Yes(calm(t, Stop{j, d, n})), +x: Nat, +y: Nat, +s: Game.Rot, +m: Nat, ps: Pushes(t, x, y, G1{}),
  h: FromBelt(ta, ground(tiles, ins, outs), item, m, at_of(a), a, x, y, s), f: Found(tiles, ins, outs, False{}, item, Stop{j, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
  (g, r) = ps
  (+k, o) = r
  (oa, r2) = h
  (%loop_same(tiles, ins, outs, w, x, y, j, t, e, Stop{j, d, n}, {==}, c, k, o, a, ta, ea, ca, oa) : Found(tiles, ins, outs, False{}, item, _)
    f)

def back_belt_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +b: B.Block, +k: M.Yes(B.is_belt(b)),
  +eq: {in_tile(b, in_x(p), in_y(p), in_side(p)) == t : B.Tile}, +eg: At(ground(tiles, ins, outs), at_of(a), ta), +hp: M.Yes(hopped(t, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a)), x: Source(tiles, ins, outs, item, Stop{i, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
  match x:
    case Inl{f}:
      fresh_go(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, hp, nb, f)
    case Inr{z}:
      (+j, z1) = z
      (+d2, z2) = z1
      (+n2, z3) = z2
      (+t2, z4) = z3
      (+e2, z5) = z4
      (+h2, z6) = z5
      (+c2, f2) = z6
      +qe = {Equal.sym(B.Tile, in_tile(b, in_x(p), in_y(p), in_side(p)), t, eq) : {t == in_tile(b, in_x(p), in_y(p), in_side(p)) : B.Tile}}
      +w = world(tiles, ins, outs, al)
      +eg2 = {in_site(tiles, ins, outs, j, t2, e2) : At(ground(tiles, ins, outs), j, t2)}
      back_loop(tiles, ins, outs, w, item, a, ta, eg, calm_step(ground(tiles, ins, outs), item, Stop{i, d, n}, a, ta, eg, h), j, d2, n2, t2, eg2, c2, in_x(p), in_y(p), in_side(p), n, push_of(tiles, ins, outs, w, j, d2, n2, t2, e2, item, n0, p, ep, b, k, Stop{i, d, n}, (%qe : At(ground(tiles, ins, outs), i, _)
        e), (%qe : M.Yes(hopped(t2, _, ground(tiles, ins, outs), item, Stop{j, d2, n2}, i, Stop{i, d, n}))
          step_hop(ground(tiles, ins, outs), item, Stop{j, d2, n2}, Stop{i, d, n}, t2, t, eg2, e, h2))),
        from_belt(b, k, in_x(p), in_y(p), in_side(p), ta, ground(tiles, ins, outs), item, i, d, n, at_of(a), a, (%qe : M.Yes(hopped(_, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a))
          hp)), f2)

def back_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +b: B.Block, +k: M.Yes(B.is_belt(b)),
  +eq: {in_tile(b, in_x(p), in_y(p), in_side(p)) == t : B.Tile}, x: Source(tiles, ins, outs, item, Stop{i, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
  +eg = {in_site(tiles, ins, outs, at_of(a), ta, ea) : At(ground(tiles, ins, outs), at_of(a), ta)}
  +hp = {step_hop(ground(tiles, ins, outs), item, Stop{i, d, n}, a, t, ta, e, eg, h) : M.Yes(hopped(t, ta, ground(tiles, ins, outs), item, Stop{i, d, n}, at_of(a), a))}
  back_belt_on(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, n0, p, ep, b, k, eq, eg, hp, x)

def span_stay(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +sp: M.Yes(is_span(B.block_of(t)))) -> M.Yes(stay(Stop{i, d, n}, ground(tiles, ins, outs), B.tlen(B.shift(tiles)))):
  or_r(Nat.is_lt(i, B.tlen(B.shift(tiles))), span_at(List.get(&2, B.Tile, ground(tiles, ins, outs), i)), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ground(tiles, ins, outs), i), Some{t}, e) : M.Yes(span_at(_))
    sp))

def back_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +sp: M.Yes(is_span(B.block_of(t))), x: Source(tiles, ins, outs, item, Stop{i, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
  match x:
    case Inl{f}:
      fresh_go(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, step_hop(ground(tiles, ins, outs), item, Stop{i, d, n}, a, t, ta, e, in_site(tiles, ins, outs, at_of(a), ta, ea), h), nb, f)
    case Inr{z}:
      (+j, z1) = z
      (+d2, z2) = z1
      (+n2, z3) = z2
      (t2, z4) = z3
      (e2, z5) = z4
      (h2, z6) = z5
      (c2, f2) = z6
      found_cons(tiles, ins, outs, False{}, item, a, Stop{i, d, n}, own_stay(tiles, ins, outs, a, ta, ea), h, found_cons(tiles, ins, outs, False{}, item, Stop{i, d, n}, Stop{j, d2, n2}, span_stay(tiles, ins, outs, i, d, n, t, e, sp), h2, f2))

def Asks(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile) -> Type:
  @nb:M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)) -> @nv:{is_void(B.block_of(t)) == False{} : Bool} -> Source(tiles, ins, outs, item, Stop{i, d, n})

def solid_tile(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +h: M.Yes(B.modelled(b) || B.idle_driver(B.Tile{b, x, y, rot, set, to, ls}))) -> {is_void(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))

# No block of the print is a sink.
def solid_at(ts: +List<B.Tile>, i: Nat, +t: B.Tile, +e: At(B.shift(ts), i, t), +h: M.Yes(B.all_modelled(ts))) -> {is_void(B.block_of(t)) == False{} : Bool}:
  match ts i:
    case Nil{} 0n:
      Empty.absurd({is_void(B.block_of(t)) == False{} : Bool}, no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd({is_void(B.block_of(t)) == False{} : Bool}, no_some(t, e))
    case Con{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}, +r} 0n:
      +u = {B.Tile{b, x, y, rot, set, to, ls} : B.Tile}
      (%some_eq(shift_one(u), t, e) : {is_void(B.block_of(_)) == False{} : Bool}
        solid_tile(b, x, y, rot, set, to, ls, M.left(B.modelled(b) || B.idle_driver(u), B.all_modelled(r), h)))
    case Con{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}, +r} 1n++j:
      solid_at(r, j, t, e, M.right(B.modelled(b) || B.idle_driver(B.Tile{b, x, y, rot, set, to, ls}), B.all_modelled(r), h))

def own_sink(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: At(B.shift(tiles), i, t), +h: M.Yes(is_void(B.block_of(t)))) -> Empty:
  not_void(is_void(B.block_of(t)), solid_at(tiles, i, t, e, world_model(tiles, ins, outs, w)), h)

def in_solid(+b: B.Block, +k: M.Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, eq: {in_tile(b, x, y, s) == t : B.Tile}) -> {is_void(B.block_of(t)) == False{} : Bool}:
  (%eq : {is_void(B.block_of(_)) == False{} : Bool}
    (%Equal.sym(B.Block, B.block_of(in_tile(b, x, y, s)), b, in_block(b, x, y, s)) : {is_void(_) == False{} : Bool}
      kind_b(b, belt_kind(b, k))))

def far_solid(+b: B.Block, +k: M.Yes(is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, eq: {far_tile(b, x, y, s) == t : B.Tile}) -> {is_void(B.block_of(t)) == False{} : Bool}:
  (%eq : {is_void(B.block_of(_)) == False{} : Bool}
    (%Equal.sym(B.Block, B.block_of(far_tile(b, x, y, s)), b, far_block(b, x, y, s)) : {is_void(_) == False{} : Bool}
      kind_b(b, span_kind(b, k))))

def far_spans(+b: B.Block, +k: M.Yes(is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, eq: {far_tile(b, x, y, s) == t : B.Tile}) -> M.Yes(is_span(B.block_of(t))):
  (%eq : M.Yes(is_span(B.block_of(_)))
    (%Equal.sym(B.Block, B.block_of(far_tile(b, x, y, s)), b, far_block(b, x, y, s)) : M.Yes(is_span(_))
      k))

def back_belt_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), src: Asks(tiles, ins, outs, item, i, d, n, t),
  +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +b: B.Block, +k: M.Yes(B.is_belt(b)), +eq: {in_tile(b, in_x(p), in_y(p), in_side(p)) == t : B.Tile}) -> Found(tiles, ins, outs, False{}, item, a):
  back_belt(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, n0, p, ep, b, k, eq, src(nb)(in_solid(b, k, in_x(p), in_y(p), in_side(p), t, eq)))

def back_span_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), src: Asks(tiles, ins, outs, item, i, d, n, t),
  +p: P.Inlet, +b: B.Block, +k: M.Yes(is_span(b)), +eq: {far_tile(b, in_x(p), in_y(p), in_side(p)) == t : B.Tile}) -> Found(tiles, ins, outs, False{}, item, a):
  back_span(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, far_spans(b, k, in_x(p), in_y(p), in_side(p), t, eq), src(nb)(far_solid(b, k, in_x(p), in_y(p), in_side(p), t, eq)))

def back_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), src: Asks(tiles, ins, outs, item, i, d, n, t),
  x: BeltIn(ins, t) | (SpanIn(ins, t) | BeltOut(outs, ground(tiles, ins, outs), t))) -> Found(tiles, ins, outs, False{}, item, a):
  match x:
    case Inl{z}:
      (+n0, z1) = z
      (+p, z2) = z1
      (+ep, z3) = z2
      (+b, z4) = z3
      (+k, z5) = z4
      back_belt_go(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, src, n0, p, ep, b, k, z5)
    case Inr{Inl{z}}:
      (n0, z1) = z
      (+p, z2) = z1
      (ep, z3) = z2
      (+b, z4) = z3
      (+k, z5) = z4
      back_span_go(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, src, p, b, k, z5)
    case Inr{Inr{z}}:
      Empty.absurd(Found(tiles, ins, outs, False{}, item, a), own_sink(tiles, ins, outs, world(tiles, ins, outs, al), at_of(a), ta, ea, from_out_belt(tiles, ins, outs, world(tiles, ins, outs, al), t, z, item, i, d, n, at_of(a), a, ta, in_site(tiles, ins, outs, at_of(a), ta, ea), step_hop(ground(tiles, ins, outs), item, Stop{i, d, n}, a, t, ta, e, in_site(tiles, ins, outs, at_of(a), ta, ea), h))))

def back_turn(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, a)), +r: +List<Stop>, +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, Stop{i, d, n}, r),
  ih: @e:At(B.shift(tiles), i, t) -> Found(tiles, ins, outs, False{}, item, Stop{i, d, n}), src: Asks(tiles, ins, outs, item, i, d, n, t), x: Role(tiles, ins, outs, i, t)) -> Found(tiles, ins, outs, False{}, item, a):
  match x:
    case Inl{z}:
      (eu, lt) = z
      found_cons(tiles, ins, outs, False{}, item, a, Stop{i, d, n}, own_stay(tiles, ins, outs, a, ta, ea), h, ih(eu))
    case Inr{Inl{z}}:
      (lo, k) = z
      back_side(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, both_a(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), M.Yes(Nat.is_lt(i, low(tiles, ins, outs))), lo), src, k)
    case Inr{Inr{Inl{z}}}:
      (hj, k) = z
      Empty.absurd(Found(tiles, ins, outs, False{}, item, a), never_supply(r, tiles, ins, outs, al, item, Stop{i, d, n}, t, e, hj, k, l))
    case Inr{Inr{Inr{k}}}:
      Empty.absurd(Found(tiles, ins, outs, False{}, item, a), from_void(t, ground(tiles, ins, outs), outs, k, item, i, d, n, at_of(a), a, ta, step_hop(ground(tiles, ins, outs), item, Stop{i, d, n}, a, t, ta, e, in_site(tiles, ins, outs, at_of(a), ta, ea), h)))

def back_end_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), h: Begin(tiles, ins, outs, item, a)) -> Found(tiles, ins, outs, False{}, item, a):
  match h:
    case Inl{z}:
      (en, lt) = z
      found_one(tiles, ins, outs, False{}, item, a, own_stay(tiles, ins, outs, a, ta, ea), en)
    case Inr{f}:
      off(at_of(a), B.tlen(B.shift(tiles)), Found(tiles, ins, outs, False{}, item, a), at_short(B.shift(tiles), at_of(a), ta, ea), both_b(M.Yes(Nat.is_lt(at_of(a), low(tiles, ins, outs))), M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), at_of(a))), fresh_at(tiles, ins, outs, item, a, f)))

def back_end(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, Nil{})) -> Found(tiles, ins, outs, False{}, item, a):
  back_end_go(tiles, ins, outs, item, a, ta, ea, begins(tiles, ins, outs, world(tiles, ins, outs, al), item, a, l))

# A trail of a supply gives a list from a back to an inlet.
def back_walk(r: +List<Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, r)) -> Found(tiles, ins, outs, False{}, item, a):
  match r:
    case Nil{}:
      back_end(tiles, ins, outs, al, item, a, ta, ea, l)
    case Con{Stop{+i, +d, +n}, r1}:
      match r1:
        case Nil{}:
          +b = {Stop{i, d, n} : Stop}
          +h = {live_step(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, b, Nil{}, l) : M.Yes(step(ground(tiles, ins, outs), item, b, a))}
          +lb = {live_rest(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, b, Nil{}, l) : Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, b, Nil{})}
          tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), i), ground(tiles, ins, outs), i, item, {==}, step_from(ground(tiles, ins, outs), item, b, a, h), Found(tiles, ins, outs, False{}, item, a), +t => +e => back_turn(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, Nil{}, lb,
            +eu => back_end(tiles, ins, outs, al, item, b, t, eu, lb), +nb => +nv => source_nil(tiles, ins, outs, world(tiles, ins, outs, al), item, b, lb, nb), role(tiles, ins, outs, world(tiles, ins, outs, al), i, t, e)))
        case Con{Stop{+i2, +d2, +n2}, +r2}:
          +b = {Stop{i, d, n} : Stop}
          +c = {Stop{i2, d2, n2} : Stop}
          +h = {live_step(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, b, c <> r2, l) : M.Yes(step(ground(tiles, ins, outs), item, b, a))}
          +lb = {live_rest(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, b, c <> r2, l) : Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, b, c <> r2)}
          +h2 = {live_step(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, b, c, r2, lb) : M.Yes(step(ground(tiles, ins, outs), item, c, b))}
          +lc = {live_rest(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, b, c, r2, lb) : Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, c, r2)}
          tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), i), ground(tiles, ins, outs), i, item, {==}, step_from(ground(tiles, ins, outs), item, b, a, h), Found(tiles, ins, outs, False{}, item, a), +t => +e => back_turn(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, c <> r2, lb,
            +eu => back_walk(Stop{i2, d2, n2} <> r2, tiles, ins, outs, al, item, b, t, eu, lb),
            +nb => +nv => tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), i2), ground(tiles, ins, outs), i2, item, {==}, step_from(ground(tiles, ins, outs), item, c, b, h2), Source(tiles, ins, outs, item, b), +t2 => +e2 => source_cons(tiles, ins, outs, al, item, b, t, e, i2, d2, n2, t2, e2, r2, lc, h2, +eu2 => back_walk(r2, tiles, ins, outs, al, item, c, t2, eu2, lc), nb, nv)), role(tiles, ins, outs, world(tiles, ins, outs, al), i, t, e)))

# ---- The walk out to an outlet ----

def low_at(xs: +List<B.Tile>, i: Nat, +ys: +List<B.Tile>, +t: B.Tile, +e: At(List.append(&2, B.Tile, xs, ys), i, t), +h: M.Yes(Nat.is_lt(i, B.tlen(xs)))) -> At(xs, i, t):
  match xs i:
    case Nil{} 0n:
      Empty.absurd(At(Nil{}, 0n, t), M.clash(h))
    case Nil{} 1n+j:
      Empty.absurd(At(Nil{}, 1n+j, t), M.clash(h))
    case Con{x, r} 0n:
      e
    case Con{x, +r} 1n+j:
      low_at(r, j, ys, t, e, h)

def no_feeds() -> +List<B.Feed>:
  Nil{}

# The stop after an outside block that is no sink.
def Then(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: Stop) -> Type:
  &i:Nat -> (&d:Game.Rot -> (&n:Nat -> (&t:B.Tile -> (At(ground(tiles, ins, outs), i, t) & (M.Yes(step(ground(tiles, ins, outs), M.Silicon{}, b, Stop{i, d, n})) &
    (@e:At(B.shift(tiles), i, t) -> @c:M.Yes(calm(t, Stop{i, d, n})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n})))))))

def Later(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: Stop, +t: B.Tile) -> Type:
  @nv:{is_void(B.block_of(t)) == False{} : Bool} -> Then(tiles, ins, outs, b)

def out_loop(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +ca: M.Yes(calm(ta, a)), +j: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), j, t), +c: M.Yes(calm(t, Stop{j, d, n})), +x: Nat, +y: Nat, +s: Game.Rot, +m: Nat, ps: Pushes(ta, x, y, G1{}),
  h: FromBelt(t, ground(tiles, ins, outs), M.Silicon{}, m, j, Stop{j, d, n}, x, y, s), ih: @e:At(B.shift(tiles), j, t) -> @c:M.Yes(calm(t, Stop{j, d, n})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{j, d, n})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, a):
  (g, r) = ps
  (+k, o1) = r
  (+oa, r2) = h
  +o = {o1 : M.Yes(over_link(ta, port_cell(x, y)))}
  +eg = {in_site(tiles, ins, outs, at_of(a), ta, ea) : At(ground(tiles, ins, outs), at_of(a), ta)}
  +ij = {one_block(ground(tiles, ins, outs), at_of(a), j, ta, t, port_cell(x, y), eg, e, o, oa, world_apart(tiles, ins, outs, w)) : {at_of(a) == j : Nat}}
  +tt = {same_tile(ground(tiles, ins, outs), at_of(a), j, ta, t, port_cell(x, y), eg, e, o, oa, world_apart(tiles, ins, outs, w)) : {ta == t : B.Tile}}
  +av = {loop_same(tiles, ins, outs, w, x, y, at_of(a), ta, eg, a, {==}, ca, k, o, Stop{j, d, n}, t, e, c, oa) : {a == Stop{j, d, n} : Stop}}
  (%Equal.sym(Stop, a, Stop{j, d, n}, av) : Found(tiles, ins, outs, True{}, M.Silicon{}, _)
    ih((%ij : At(B.shift(tiles), _, t)
      (%tt : At(B.shift(tiles), at_of(a), _)
        ea)))(c))

def belt_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, b: Stop, +k0: B.Block, +k: M.Yes(B.is_belt(k0)), +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +j: Nat, +v: Stop, +h: M.Yes(hopped(in_tile(k0, x, y, s), t, ground(tiles, ins, outs), M.Silicon{}, b, j, v))) -> FromBelt(t, ground(tiles, ins, outs), M.Silicon{}, deep_of(b), j, v, x, y, s):
  match b:
    case Stop{+i, +d, +n}:
      from_belt(k0, k, x, y, s, t, ground(tiles, ins, outs), M.Silicon{}, i, d, n, j, v, h)

def out_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: At(B.shift(tiles), i, ta), +ca: M.Yes(calm(ta, Stop{i, d, n})), +b: Stop, +t: B.Tile, +e: At(ground(tiles, ins, outs), at_of(b), t), +hp: M.Yes(hopped(ta, t, ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, at_of(b), b)),
  +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +k0: B.Block, +k: M.Yes(B.is_belt(k0)), +eq: {in_tile(k0, in_x(p), in_y(p), in_side(p)) == t : B.Tile}, h: Then(tiles, ins, outs, b)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}):
  (+j, z1) = h
  (+d2, z2) = z1
  (+n2, z3) = z2
  (+t2, z4) = z3
  (+e2, z5) = z4
  (+h2, ih) = z5
  +qe = {Equal.sym(B.Tile, in_tile(k0, in_x(p), in_y(p), in_side(p)), t, eq) : {t == in_tile(k0, in_x(p), in_y(p), in_side(p)) : B.Tile}}
  +w = world(tiles, ins, outs, al)
  out_loop(tiles, ins, outs, w, Stop{i, d, n}, ta, ea, ca, j, d2, n2, t2, e2, calm_step(ground(tiles, ins, outs), M.Silicon{}, b, Stop{j, d2, n2}, t2, e2, h2), in_x(p), in_y(p), in_side(p), deep_of(b),
    push_of(tiles, ins, outs, w, i, d, n, ta, ea, M.Silicon{}, n0, p, ep, k0, k, b, (%qe : At(ground(tiles, ins, outs), at_of(b), _)
      e), (%qe : M.Yes(hopped(ta, _, ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, at_of(b), b))
        hp)), belt_on(tiles, ins, outs, b, k0, k, in_x(p), in_y(p), in_side(p), t2, j, Stop{j, d2, n2}, (%qe : M.Yes(hopped(_, t2, ground(tiles, ins, outs), M.Silicon{}, b, j, Stop{j, d2, n2}))
          step_hop(ground(tiles, ins, outs), M.Silicon{}, b, Stop{j, d2, n2}, t, t2, e, e2, h2))), ih)

def out_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), M.Silicon{}, a, Stop{i, d, n})), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +sp: M.Yes(is_span(B.block_of(t))), k: SpanIn(ins, t), th: Then(tiles, ins, outs, Stop{i, d, n})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, a):
  (+j, z1) = th
  (+d2, z2) = z1
  (+n2, z3) = z2
  (+t2, z4) = z3
  (+e2, z5) = z4
  (+h2, ih) = z5
  +lt = {span_in_own(tiles, ins, outs, al, t, k, M.Silicon{}, i, e, nb, d, n, j, Stop{j, d2, n2}, t2, e2, {==}, step_hop(ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, Stop{j, d2, n2}, t, t2, e, e2, h2)) : M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles))))}
  found_cons(tiles, ins, outs, True{}, M.Silicon{}, a, Stop{i, d, n}, own_stay(tiles, ins, outs, a, ta, ea), h, found_cons(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}, Stop{j, d2, n2}, span_stay(tiles, ins, outs, i, d, n, t, e, sp), h2,
    ih(low_at(B.shift(tiles), j, rim_of(tiles, ins, outs), t2, e2, lt))(calm_step(ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, Stop{j, d2, n2}, t2, e2, h2))))

# Silicon that is handed to the outside of an outlet leaves the print there.
def out_done(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: At(B.shift(tiles), i, ta), +n0: Nat, +o: P.Outlet, +eo: OutAt(outs, n0, o), h: Lets(ta, ground(tiles, ins, outs), M.Silicon{}, i, d, out_x(o), out_y(o), out_side(o))) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}):
  (+g, v) = h
  found_one(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}, own_stay(tiles, ins, outs, Stop{i, d, n}, ta, ea), leaves_from(outs, n0, o, ground(tiles, ins, outs), Stop{i, d, n}, eo,
    (%Equal.sym(Maybe<&2, B.Spot>, find_at(ground(tiles, ins, outs), port_cell(out_x(o), out_y(o)), 0n), Some{B.Spot{i, ta}}, found_at(ground(tiles, ins, outs), i, ta, port_cell(out_x(o), out_y(o)), in_site(tiles, ins, outs, i, ta, ea), v, world_apart(tiles, ins, outs, w))) : M.Yes(let_out(_, ground(tiles, ins, outs), out_side(o), Stop{i, d, n}))
      M.joined(Nat.is_eq(i, i), gives(ta, ground(tiles, ins, outs), i, d, out_side(o), M.Silicon{}), nat_same(i), g))))

def out_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: At(B.shift(tiles), i, ta), +n0: Nat, +o: P.Outlet, +eo: OutAt(outs, n0, o), +g: Gap, +b0: B.Block, +one: {B.size(b0) == 1n : Nat}, +nu: M.Yes(Bool.not(is_unloader(b0))), +ns: {is_span(b0) == False{} : Bool}, +b: Stop, +t: B.Tile, +e: At(ground(tiles, ins, outs), at_of(b), t),
  +hp: M.Yes(hopped(ta, t, ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, at_of(b), b)), +qe: {t == B.outside(b0, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}) : B.Tile}) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}):
  +q = {B.outside(b0, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}) : B.Tile}
  out_done(tiles, ins, outs, w, i, d, n, ta, ea, n0, o, eo, let_go(tiles, ground(tiles, ins, outs), i, ta, ea, out_x(o), out_y(o), out_side(o), g, b0, out_side(o), one, nu, M.Silicon{}, d, looks(tiles, ins, outs, out_x(o), out_y(o), out_side(o), stand_out(tiles, ins, outs, w, n0, o, eo)),
    touch_ways(ta, q, ground(tiles, ins, outs), M.Silicon{}, i, d, n, at_of(b), b, (%qe : At(ground(tiles, ins, outs), at_of(b), _)
      e), {==}, (%Equal.sym(B.Block, B.block_of(q), b0, outside_block(spot_out(out_x(o), out_y(o), out_side(o), g), b0, out_side(o), None{})) : {is_span(_) == False{} : Bool}
        ns), (%qe : M.Yes(hopped(ta, _, ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, at_of(b), b))
      hp))))

def out_belt_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: At(B.shift(tiles), i, ta), +ca: M.Yes(calm(ta, Stop{i, d, n})), +b: Stop, +t: B.Tile, +e: At(ground(tiles, ins, outs), at_of(b), t), +hp: M.Yes(hopped(ta, t, ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, at_of(b), b)),
  +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +k0: B.Block, +k: M.Yes(B.is_belt(k0)), +eq: {in_tile(k0, in_x(p), in_y(p), in_side(p)) == t : B.Tile}, nx: Later(tiles, ins, outs, b, t)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}):
  out_belt(tiles, ins, outs, al, i, d, n, ta, ea, ca, b, t, e, hp, n0, p, ep, k0, k, eq, nx(in_solid(k0, k, in_x(p), in_y(p), in_side(p), t, eq)))

def out_span_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +h: M.Yes(step(ground(tiles, ins, outs), M.Silicon{}, a, Stop{i, d, n})), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)),
  +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +b: B.Block, +k: M.Yes(is_span(b)), +eq: {far_tile(b, in_x(p), in_y(p), in_side(p)) == t : B.Tile}, nx: Later(tiles, ins, outs, Stop{i, d, n}, t)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, a):
  out_span(tiles, ins, outs, al, a, ta, ea, i, d, n, t, e, h, nb, far_spans(b, k, in_x(p), in_y(p), in_side(p), t, eq), (n0, (p, (ep, (b, (k, eq))))), nx(far_solid(b, k, in_x(p), in_y(p), in_side(p), t, eq)))

def out_side_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: At(B.shift(tiles), i, ta), +ca: M.Yes(calm(ta, Stop{i, d, n})), +j: Nat, +d2: Game.Rot, +n2: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), j, t), +h: M.Yes(step(ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, Stop{j, d2, n2})),
  +hp: M.Yes(hopped(ta, t, ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, j, Stop{j, d2, n2})), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), nx: Later(tiles, ins, outs, Stop{j, d2, n2}, t), x: BeltIn(ins, t) | (SpanIn(ins, t) | BeltOut(outs, ground(tiles, ins, outs), t))) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}):
  match x:
    case Inl{z}:
      (+n0, z1) = z
      (+p, z2) = z1
      (+ep, z3) = z2
      (+b, z4) = z3
      (+k, z5) = z4
      out_belt_go(tiles, ins, outs, al, i, d, n, ta, ea, ca, Stop{j, d2, n2}, t, e, hp, n0, p, ep, b, k, z5, nx)
    case Inr{Inl{z}}:
      (+n0, z1) = z
      (+p, z2) = z1
      (+ep, z3) = z2
      (+b, z4) = z3
      (+k, z5) = z4
      out_span_go(tiles, ins, outs, al, Stop{i, d, n}, ta, ea, j, d2, n2, t, e, h, nb, n0, p, ep, b, k, z5, nx)
    case Inr{Inr{z}}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+eq, z4) = z3
      out_at(tiles, ins, outs, world(tiles, ins, outs, al), i, d, n, ta, ea, n0, o, eo, G1{}, B.Conveyor{}, {==}, {==}, {==}, Stop{j, d2, n2}, t, e, hp, Equal.trans(B.Tile, t, out_tile(o), B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}), Equal.sym(B.Tile, out_tile(o), t, eq), out_same(o)))

def out_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: At(B.shift(tiles), i, ta), +ca: M.Yes(calm(ta, Stop{i, d, n})), +j: Nat, +d2: Game.Rot, +n2: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), j, t), +h: M.Yes(step(ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, Stop{j, d2, n2})),
  +hp: M.Yes(hopped(ta, t, ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, j, Stop{j, d2, n2})), ih: @e:At(B.shift(tiles), j, t) -> @c:M.Yes(calm(t, Stop{j, d2, n2})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{j, d2, n2}), nx: Later(tiles, ins, outs, Stop{j, d2, n2}, t), x: Role(tiles, ins, outs, j, t)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}):
  match x:
    case Inl{z}:
      (eu, lt) = z
      found_cons(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}, Stop{j, d2, n2}, own_stay(tiles, ins, outs, Stop{i, d, n}, ta, ea), h, ih(eu)(calm_step(ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, Stop{j, d2, n2}, t, e, h)))
    case Inr{Inl{z}}:
      (lo, k) = z
      out_side_go(tiles, ins, outs, al, i, d, n, ta, ea, ca, j, d2, n2, t, e, h, hp, both_a(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), M.Yes(Nat.is_lt(j, low(tiles, ins, outs))), lo), nx, k)
    case Inr{Inr{Inl{z}}}:
      (hj, k) = z
      Empty.absurd(Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}), own_supply(tiles, ins, outs, world(tiles, ins, outs, al), i, ta, ea, t, k, M.Silicon{}, d, n, j, Stop{j, d2, n2}, e, {==}, hp))
    case Inr{Inr{Inr{z}}}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, eq) = z3
      out_at(tiles, ins, outs, world(tiles, ins, outs, al), i, d, n, ta, ea, n0, o, eo, g, B.Void{}, {==}, {==}, {==}, Stop{j, d2, n2}, t, e, hp, Equal.trans(B.Tile, t, void_tile(o, g), B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}), Equal.sym(B.Tile, void_tile(o, g), t, eq), void_same(o, g)))

def ends_void(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: Stop, +t: B.Tile, +e: At(ground(tiles, ins, outs), at_of(b), t), +l: Lives(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, b, Nil{})) -> M.Yes(is_void(B.block_of(t))):
  (%e : M.Yes(void_at(_))
    l)

def out_end(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +a: Stop, +ta: B.Tile, +ea: At(B.shift(tiles), at_of(a), ta), +l: Lives(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, a, Nil{})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, a):
  Empty.absurd(Found(tiles, ins, outs, True{}, M.Silicon{}, a), own_sink(tiles, ins, outs, world(tiles, ins, outs, al), at_of(a), ta, ea, ends_void(tiles, ins, outs, a, ta, in_site(tiles, ins, outs, at_of(a), ta, ea), l)))

# A trail of silicon gives a list from a to an outlet.
def out_walk(r: +List<Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: At(B.shift(tiles), i, ta), +ca: M.Yes(calm(ta, Stop{i, d, n})), +l: Lives(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, Stop{i, d, n}, r)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, Stop{i, d, n}):
  match r:
    case Nil{}:
      out_end(tiles, ins, outs, al, Stop{i, d, n}, ta, ea, l)
    case Con{Stop{+j, +d2, +n2}, r1}:
      match r1:
        case Nil{}:
          +a = {Stop{i, d, n} : Stop}
          +b = {Stop{j, d2, n2} : Stop}
          +h = {live_step(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, a, b, Nil{}, l) : M.Yes(step(ground(tiles, ins, outs), M.Silicon{}, a, b))}
          +lb = {live_rest(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, a, b, Nil{}, l) : Lives(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, b, Nil{})}
          tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), j), ground(tiles, ins, outs), j, M.Silicon{}, {==}, step_into(ground(tiles, ins, outs), M.Silicon{}, a, b, h), Found(tiles, ins, outs, True{}, M.Silicon{}, a), +t => +e => out_go(tiles, ins, outs, al, i, d, n, ta, ea, ca, j, d2, n2, t, e, h, step_hop(ground(tiles, ins, outs), M.Silicon{}, a, b, ta, t, in_site(tiles, ins, outs, i, ta, ea), e, h),
            +eu => c => out_end(tiles, ins, outs, al, b, t, eu, lb), +nv => Empty.absurd(Then(tiles, ins, outs, b), not_void(is_void(B.block_of(t)), nv, ends_void(tiles, ins, outs, b, t, e, lb))), role(tiles, ins, outs, world(tiles, ins, outs, al), j, t, e)))
        case Con{Stop{+j2, +d3, +n3}, +r2}:
          +a = {Stop{i, d, n} : Stop}
          +b = {Stop{j, d2, n2} : Stop}
          +c = {Stop{j2, d3, n3} : Stop}
          +h = {live_step(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, a, b, c <> r2, l) : M.Yes(step(ground(tiles, ins, outs), M.Silicon{}, a, b))}
          +lb = {live_rest(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, a, b, c <> r2, l) : Lives(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, b, c <> r2)}
          +h2 = {live_step(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, b, c, r2, lb) : M.Yes(step(ground(tiles, ins, outs), M.Silicon{}, b, c))}
          +lc = {live_rest(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, b, c, r2, lb) : Lives(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, c, r2)}
          tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), j), ground(tiles, ins, outs), j, M.Silicon{}, {==}, step_into(ground(tiles, ins, outs), M.Silicon{}, a, b, h), Found(tiles, ins, outs, True{}, M.Silicon{}, a), +t => +e => out_go(tiles, ins, outs, al, i, d, n, ta, ea, ca, j, d2, n2, t, e, h, step_hop(ground(tiles, ins, outs), M.Silicon{}, a, b, ta, t, in_site(tiles, ins, outs, i, ta, ea), e, h),
            +eu => +cb => out_walk(Stop{j2, d3, n3} <> r2, tiles, ins, outs, al, j, d2, n2, t, eu, cb, lb),
            +nv => tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), j2), ground(tiles, ins, outs), j2, M.Silicon{}, {==}, step_into(ground(tiles, ins, outs), M.Silicon{}, b, c, h2), Then(tiles, ins, outs, b), +t2 => +e2 => (j2, (d3, (n3, (t2, (e2, (h2, +eu2 => +cc => out_walk(r2, tiles, ins, outs, al, j2, d3, n3, t2, eu2, cc, lc)))))))), role(tiles, ins, outs, world(tiles, ins, outs, al), j, t, e)))

# ---- The lists of a maker ----

def trail_of(xs: +List<Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +b: Stop, +so: M.Yes(all_sound(xs, on, fs, ts, item)), +h: M.Yes(has(xs, b))) -> (&r:+List<Stop> -> Lives(on, fs, ts, item, b, r)):
  match xs:
    case Nil{}:
      Empty.absurd((&r:+List<Stop> -> Lives(on, fs, ts, item, b, r)), M.clash(h))
    case Con{Trail{+c, +r}, +more}:
      +one = sound(Trail{c, r}, on, fs, ts, item)
      or_do(same_stop(c, b), has(more, b), (&r:+List<Stop> -> Lives(on, fs, ts, item, b, r)), h,
        +x => (r, (%stop_true(c, b, x) : Lives(on, fs, ts, item, _, r)
          M.left(one, all_sound(more, on, fs, ts, item), so))), +x => trail_of(more, on, fs, ts, item, b, M.right(one, all_sound(more, on, fs, ts, item), so), x))

def reached(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +b: Stop, +h: M.Yes(has(reach(on, fs, ts, item), b))) -> (&r:+List<Stop> -> Lives(on, fs, ts, item, b, r)):
  trail_of(reach(on, fs, ts, item), on, fs, ts, item, b, reach_sound(on, fs, ts, item), h)

# For any design at all, and with nothing said about where a list runs: every maker has a trail of
# coal and one of sand that start where a supply enters the site, and one of silicon to a sink.
# Between, only steps.
def Trailed(+d: B.Design, +i: Nat) -> Type:
  (&r:+List<Stop> -> Lives(False{}, feeds(d), places(d), M.Coal{}, body(i), r)) & ((&r:+List<Stop> -> Lives(False{}, feeds(d), places(d), M.Sand{}, body(i), r)) & (&r:+List<Stop> -> Lives(True{}, Nil{}, places(d), M.Silicon{}, body(i), r)))

def maker_lit(+d: B.Design, +i: Nat, +h: M.Yes(maker(d, i))) -> M.Yes(lit(List.get(&2, B.Part, parts(d), i))):
  M.left(lit(List.get(&2, B.Part, parts(d), i)), has(reach(False{}, feeds(d), places(d), M.Coal{}), body(i)) && (has(reach(False{}, feeds(d), places(d), M.Sand{}), body(i)) && has(reach(True{}, Nil{}, places(d), M.Silicon{}), body(i))), h)

def trailed(+d: B.Design, +i: Nat, +h: M.Yes(maker(d, i))) -> Trailed(d, i):
  +l = lit(List.get(&2, B.Part, parts(d), i))
  +c = has(reach(False{}, feeds(d), places(d), M.Coal{}), body(i))
  +s = has(reach(False{}, feeds(d), places(d), M.Sand{}), body(i))
  +o = has(reach(True{}, Nil{}, places(d), M.Silicon{}), body(i))
  +r = {M.right(l, c && (s && o), h) : M.Yes(c && (s && o))}
  (reached(False{}, feeds(d), places(d), M.Coal{}, body(i), M.left(c, s && o, r)), (reached(False{}, feeds(d), places(d), M.Sand{}, body(i), M.left(s, o, M.right(c, s && o, r))),
    reached(True{}, Nil{}, places(d), M.Silicon{}, body(i), M.right(s, o, M.right(c, s && o, r)))))

# ---- A maker is one of the print's smelters ----

def lit_block(b: B.Block, any: Bool, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +h: M.Yes(lit(Some{full_part(any, ts, on, k, B.Tile{b, x, y, rot, set, to, ls})}))) -> M.Yes(is_oven_block(b)):
  match b any:
    case B.Smelter{} True{}:
      {==}
    case B.Smelter{} False{}:
      {==}
    case B.Node{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Phase{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def lit_smelter(t: B.Tile, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +h: M.Yes(lit(Some{full_part(B.has_tray(ts), ts, on, k, t)}))) -> M.Yes(is_oven_block(B.block_of(t))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      lit_block(b, B.has_tray(ts), x, y, rot, set, to, ls, ts, on, k, h)

def not_oven_a(b: B.Block, +k: M.Yes(B.is_belt(b))) -> {is_oven_block(b) == False{} : Bool}:
  match b:
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({is_oven_block(B.Smelter{}) == False{} : Bool}, M.clash(k))

def not_oven_b(b: B.Block, +k: M.Yes(is_span(b))) -> {is_oven_block(b) == False{} : Bool}:
  match b:
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({is_oven_block(B.Smelter{}) == False{} : Bool}, M.clash(k))

def oven_no(+l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +t: B.Tile, eq: {B.outside(b, l, r, to) == t : B.Tile}, +n: {is_oven_block(b) == False{} : Bool}, +h: M.Yes(is_oven_block(B.block_of(t)))) -> Empty:
  M.clash((%n : M.Yes(_)
    (%outside_block(l, b, r, to) : M.Yes(is_oven_block(_))
      (%Equal.sym(B.Tile, B.outside(b, l, r, to), t, eq) : M.Yes(is_oven_block(B.block_of(_)))
        h))))

def oven_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +t: B.Tile, +h: M.Yes(is_oven_block(B.block_of(t))), x: BeltIn(ins, t) | (SpanIn(ins, t) | BeltOut(outs, ground(tiles, ins, outs), t))) -> Empty:
  match x:
    case Inl{z}:
      (n0, z1) = z
      (+p, z2) = z1
      (ep, z3) = z2
      (+b, z4) = z3
      (k, eq) = z4
      oven_no(spot_out(in_x(p), in_y(p), in_side(p), G1{}), b, B.back(in_side(p)), None{}, t, eq, not_oven_a(b, k), h)
    case Inr{Inl{z}}:
      (n0, z1) = z
      (+p, z2) = z1
      (ep, z3) = z2
      (+b, z4) = z3
      (k, eq) = z4
      oven_no(spot_out(in_x(p), in_y(p), in_side(p), G2{}), b, B.back(in_side(p)), Some{port_cell(in_x(p), in_y(p))}, t, eq, not_oven_b(b, k), h)
    case Inr{Inr{z}}:
      (n0, z1) = z
      (+o, z2) = z1
      (eo, z3) = z2
      (eq, z4) = z3
      oven_no(spot_out(out_x(o), out_y(o), out_side(o), G1{}), B.Conveyor{}, out_side(o), None{}, t, Equal.trans(B.Tile, B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}), out_tile(o), t, Equal.sym(B.Tile, out_tile(o), B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}), out_same(o)), eq), {==}, h)

def oven_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat, +t: B.Tile, +h: M.Yes(is_oven_block(B.block_of(t))), x: Role(tiles, ins, outs, i, t)) -> At(B.shift(tiles), i, t):
  match x:
    case Inl{z}:
      (e, lt) = z
      e
    case Inr{Inl{z}}:
      (lo, k) = z
      Empty.absurd(At(B.shift(tiles), i, t), oven_side(tiles, ins, outs, t, h, k))
    case Inr{Inr{Inl{z}}}:
      (hj, z0) = z
      (n0, z1) = z0
      (+p, z2) = z1
      (ep, z3) = z2
      (eq, z4) = z3
      Empty.absurd(At(B.shift(tiles), i, t), oven_no(spot_out(in_x(p), in_y(p), in_side(p), gap_of(entry_in(B.shift(tiles), p))), B.Conveyor{}, B.back(in_side(p)), None{}, t, eq, {==}, h))
    case Inr{Inr{Inr{z}}}:
      (n0, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (eo, eq) = z3
      Empty.absurd(At(B.shift(tiles), i, t), oven_no(spot_out(out_x(o), out_y(o), out_side(o), g), B.Void{}, out_side(o), None{}, t, Equal.trans(B.Tile, B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}), void_tile(o, g), t, Equal.sym(B.Tile, void_tile(o, g), B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}), void_same(o, g)), eq), {==}, h))

def stands_here(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +k: Nat, +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +dir: Game.Rot, +a: Stop, +h: M.Yes(fed_stop(m, k, dir, a)), -Z: Type, go: @t:B.Tile -> At(ts, at_of(a), t) -> Z) -> Z:
  match m:
    case None{}:
      Empty.absurd(Z, M.clash(h))
    case Some{+t}:
      go(t)((%Equal.sym(Nat, at_of(a), k, stop_at(B.block_of(t), k, dir, 0n, a, h)) : At(ts, _, t)
        e))

def stands_feed(en: Maybe<&2, Nat>, +ts: +List<B.Tile>, +dir: Game.Rot, +a: Stop, +h: M.Yes(fed_here(en, ts, dir, a)), -Z: Type, go: @t:B.Tile -> At(ts, at_of(a), t) -> Z) -> Z:
  match en:
    case None{}:
      Empty.absurd(Z, M.clash(h))
    case Some{+k}:
      stands_here(List.get(&2, B.Tile, ts, k), ts, k, {==}, dir, a, h, Z, go)

def either(a: Bool, -b: Bool, +h: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{h}

def stands_or(en: Maybe<&2, Nat>, +i: M.Item, +dir: Game.Rot, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, -c: Bool, -Z: Type, go: @t:B.Tile -> At(ts, at_of(a), t) -> Z, more: M.Yes(c) -> (@t:B.Tile -> At(ts, at_of(a), t) -> Z) -> Z, x: M.Yes(M.same_item(i, item) && fed_here(en, ts, dir, a)) | M.Yes(c)) -> Z:
  match x:
    case Inl{+h}:
      stands_feed(en, ts, dir, a, M.right(M.same_item(i, item), fed_here(en, ts, dir, a), h), Z, go)
    case Inr{h}:
      more(h)(go)

def stands_begin(fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +h: M.Yes(fed_at(fs, ts, item, a)), -Z: Type, go: @t:B.Tile -> At(ts, at_of(a), t) -> Z) -> Z:
  match fs:
    case Nil{}:
      Empty.absurd(Z, M.clash(h))
    case Con{B.Feed{+en, +dir, bk, +i, rt}, +r}:
      stands_or(en, i, dir, ts, item, a, fed_at(r, ts, item, a), Z, go, +x => g => stands_begin(r, ts, item, a, x, Z, g), either(M.same_item(i, item) && fed_here(en, ts, dir, a), fed_at(r, ts, item, a), h))

# Where a trail of a supply stands, there is a block.
def stands(r: +List<Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +a: Stop, +l: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, r), -Z: Type, go: @t:B.Tile -> At(ground(tiles, ins, outs), at_of(a), t) -> Z) -> Z:
  match r:
    case Nil{}:
      stands_begin(feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, l, Z, go)
    case Con{+b, +r2}:
      tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), at_of(a)), ground(tiles, ins, outs), at_of(a), item, {==}, step_into(ground(tiles, ins, outs), item, b, a, live_step(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), item, a, b, r2, l)), Z, go)

# ---- Found lists, as the statement has them ----

def gone_in(m: Maybe<&2, Stop>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +item: M.Item, +g: M.Yes(gone(m, False{}, ins, outs, ground(tiles, ins, outs), item))) -> M.Yes(enters_at(m, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, item)):
  match m:
    case None{}:
      g
    case Some{a}:
      g

def gone_out(m: Maybe<&2, Stop>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: M.Yes(gone(m, True{}, ins, outs, ground(tiles, ins, outs), M.Silicon{}))) -> M.Yes(leaves_at(m, B.Design{B.Layout{w, h, tiles}, ins, outs, grid})):
  match m:
    case None{}:
      g
    case Some{a}:
      g

def as_brought(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +item: M.Item, +i: Nat, f: Found(tiles, ins, outs, False{}, item, body(i))) -> (&xs:+List<Stop> -> M.Yes(brought(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, item, i, xs))):
  (+ys, z) = f
  (+rs, g) = z
  +d = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
  +xs = {body(i) <> ys : +List<Stop>}
  (xs, M.joined(is_first(first(xs), i) && enters_at(last(xs), d, item), route(xs, False{}, places(d), item) && stays(xs, places(d), own(d)), M.joined(is_first(first(xs), i), enters_at(last(xs), d, item), stop_same(body(i)), gone_in(last(xs), w, h, tiles, ins, outs, grid, item, g)),
    (%shift_len(tiles) : M.Yes(route(xs, False{}, ground(tiles, ins, outs), item) && stays(xs, ground(tiles, ins, outs), _))
      rs)))

def as_carried(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, f: Found(tiles, ins, outs, True{}, M.Silicon{}, body(i))) -> (&xs:+List<Stop> -> M.Yes(carried(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i, xs))):
  (+ys, z) = f
  (+rs, g) = z
  +d = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
  +xs = {body(i) <> ys : +List<Stop>}
  (xs, M.joined(is_first(first(xs), i) && leaves_at(last(xs), d), route(xs, True{}, places(d), M.Silicon{}) && stays(xs, places(d), own(d)), M.joined(is_first(first(xs), i), leaves_at(last(xs), d), stop_same(body(i)), gone_out(last(xs), w, h, tiles, ins, outs, grid, g)),
    (%shift_len(tiles) : M.Yes(route(xs, True{}, ground(tiles, ins, outs), M.Silicon{}) && stays(xs, ground(tiles, ins, outs), _))
      rs)))

def all_of(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, q: Rate.Request, +lg: M.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, q)), +td: M.Yes(tidy(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))) -> All(tiles, ins, outs):
  match q:
    case Rate.Request{+wa, +cb, +sb}:
      +b = B.bounds(tiles)
      +d0 = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
      +t6 = Rate.is_le(P.total(ins, M.Coal{}), cb) && (Rate.is_le(P.total(ins, M.Sand{}), sb) && (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))
      +t5 = B.outlets_ok(outs, tiles, b) && t6
      +t4 = B.inlets_ok(ins, tiles, b) && t5
      +t3 = B.some_outlet(outs) && t4
      +t2 = Nat.is_lt(0n, B.smelters(tiles)) && t3
      +x4 = {M.right(B.some_outlet(outs), t4, M.right(Nat.is_lt(0n, B.smelters(tiles)), t3, M.right(B.box_ok(b), t2, M.right(B.placed(d0), B.box_ok(b) && t2, lg)))) : M.Yes(t4)}
      +pl = {M.left(B.placed(d0), B.box_ok(b) && t2, lg) : M.Yes(B.placed(d0))}
      ((M.right(B.all_modelled(tiles), B.apart(ground(tiles, ins, outs)), pl), (M.left(B.all_modelled(tiles), B.apart(ground(tiles, ins, outs)), pl), (M.left(B.inlets_ok(ins, tiles, b), t5, x4), M.left(B.outlets_ok(outs, tiles, b), t6, M.right(B.inlets_ok(ins, tiles, b), t5, x4))))),
        (%Equal.sym(Nat, B.tlen(B.shift(tiles)), List.length(&2, B.Tile, tiles), shift_len(tiles)) : M.Yes(tidied(ground(tiles, ins, outs), 0n, _, ground(tiles, ins, outs)))
          td))

# The three lists of block i, from the walks.
def Founds(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat) -> Type:
  Found(tiles, ins, outs, False{}, M.Coal{}, body(i)) & (Found(tiles, ins, outs, False{}, M.Sand{}, body(i)) & Found(tiles, ins, outs, True{}, M.Silicon{}, body(i)))

def lists_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: At(B.shift(tiles), i, t), +cs: +List<Stop>, +lc: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), M.Coal{}, body(i), cs), +ss: +List<Stop>, +ls: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), M.Sand{}, body(i), ss), +os: +List<Stop>,
  +lo: Lives(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, body(i), os)) -> Founds(tiles, ins, outs, i):
  (back_walk(cs, tiles, ins, outs, al, M.Coal{}, body(i), t, e, lc), (back_walk(ss, tiles, ins, outs, al, M.Sand{}, body(i), t, e, ls), out_walk(os, tiles, ins, outs, al, i, Game.East{}, 0n, t, e, calm_body(t, i, body(i), stop_same(body(i))), lo)))

def as_chained(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, f: Founds(tiles, ins, outs, i)) -> Chained(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i):
  (a, r) = f
  (b, c) = r
  (as_brought(w, h, tiles, ins, outs, grid, M.Coal{}, i, a), (as_brought(w, h, tiles, ins, outs, grid, M.Sand{}, i, b), as_carried(w, h, tiles, ins, outs, grid, i, c)))

def own_tile(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: All(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +lt: M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i)))) -> At(B.shift(tiles), i, t):
  +on = B.power(ground(tiles, ins, outs), B.grid_nodes(grid, B.shift(tiles)), B.grid_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles)))))
  oven_own(tiles, ins, outs, i, t, lit_smelter(t, ground(tiles, ins, outs), on, i, (%part_here(ground(tiles, ins, outs), on, i, t, e) : M.Yes(lit(_))
    lt)), role(tiles, ins, outs, world(tiles, ins, outs, al), i, t, e))

def lists_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: All(tiles, ins, outs), +i: Nat, +lt: M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i))), +cs: +List<Stop>, +lc: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), M.Coal{}, body(i), cs), +ss: +List<Stop>, +ls: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), M.Sand{}, body(i), ss),
  +os: +List<Stop>, +lo: Lives(True{}, no_feeds(), ground(tiles, ins, outs), M.Silicon{}, body(i), os)) -> Founds(tiles, ins, outs, i):
  stands(cs, tiles, ins, outs, M.Coal{}, body(i), lc, Founds(tiles, ins, outs, i), +t => +e => lists_of(tiles, ins, outs, al, i, t, own_tile(w, h, tiles, ins, outs, grid, al, i, t, e, lt), cs, lc, ss, ls, os, lo))

def lists_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: All(tiles, ins, outs), +i: Nat, +lt: M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i))), x: Trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i)) -> Founds(tiles, ins, outs, i):
  (a, r) = x
  (+cs, lc) = a
  (b, c) = r
  (+ss, ls) = b
  (+os, lo) = c
  lists_at(w, h, tiles, ins, outs, grid, al, i, lt, cs, lc, ss, ls, os, lo)

# Every maker of a legal, tidy design has its three lists.
def chained(d: B.Design, +q: Rate.Request, +i: Nat, +lg: M.Yes(B.legal(d, q)), +td: M.Yes(tidy(d)), +m: M.Yes(maker(d, i))) -> Chained(d, i):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +d0 = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
      as_chained(w, h, tiles, ins, outs, grid, i, lists_go(w, h, tiles, ins, outs, grid, all_of(w, h, tiles, ins, outs, grid, q, lg, td), i, maker_lit(d0, i, m), trailed(d0, i, m)))

# The statement, for every tidy design.
def chains_go(+q: Rate.Request, +d: B.Design, +n: Nat, +td: M.Yes(tidy(d)), w: Worked(q, d, n)) -> Chains(q, d, n):
  (+lg, am) = w
  (am, +i => +m => chained(d, M.split(q, Nat.sub(n, 1n)), i, lg, td, m))

def chains(+q: Rate.Request, +d: B.Design, +n: Nat, +td: M.Yes(tidy(d)), w: L.works(q, d, n)) -> Chains(q, d, n):
  chains_go(q, d, n, td, worked(q, d, n, w))

# What this file proves. For a design that is not tidy, `trailed` still gives the three trails.
def Goal() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> M.Yes(tidy(d)) -> L.works(q, d, n) -> Chains(q, d, n)

def goal() -> Goal():
  q => d => n => td => w => chains(q, d, n, td, w)

# ---- When a design is not tidy ----

def aims(to: Maybe<&2, Game.Link>, l: Game.Link) -> Bool:
  match l:
    case Game.Link{x, y}:
      B.points_at(to, x, y)

def crossed_at(m: Maybe<&2, B.Spot>, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{B.Spot{k, B.Tile{b, tx, ty, rot, set, to, ls}}}:
      B.is_phase(b) && (B.fast(rate) && aims(to, spot_out(x, y, s, G2{})))

def crossed_in(ins: +List<P.Inlet>, +ts: +List<B.Tile>) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{+x, +y, +s, i, +rate}, r}:
      crossed_at(find_at(ts, port_cell(x, y), 0n), x, y, s, rate) || crossed_in(r, ts)

# Some inlet for more than 11 items a second is on a phase conveyor whose own link points at the
# spot two tiles outside that inlet.
def crossed(+d: B.Design) -> Bool:
  crossed_in(L.inlets(d), places(d))

def dist_up(a: Nat) -> {B.dist(2n+a, a) == 2n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+b:
      dist_up(b)

def dist_down(a: Nat) -> {B.dist(a, 2n+a) == 2n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+b:
      dist_down(b)

def dist_none(a: Nat) -> {B.dist(a, a) == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+b:
      dist_none(b)

def one_cell(+a: Nat, +p: Nat, +h: M.Yes(M.inside(a, p, 1n))) -> M.Yes(Nat.is_eq(p, a)):
  +le = {M.left(Nat.is_le(p, a), Nat.is_lt(a, Nat.add(p, 1n)), h) : M.Yes(Nat.is_le(p, a))}
  +lt = {M.right(Nat.is_le(p, a), Nat.is_lt(a, Nat.add(p, 1n)), h) : M.Yes(Nat.is_lt(a, Nat.add(p, 1n)))}
  (%A.le_antisym(p, a, le, A.succ_le_of_lt(a, 1n+p, (%PF.add_one(p) : M.Yes(Nat.is_lt(a, _))
    lt))) : M.Yes(Nat.is_eq(p, _))
    nat_same(p))

def way_holds(b: Bool, -w: B.Way, +h: M.Yes(b)) -> M.Yes(Bool.not(no_way(B.way_or(b, w)))):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def link_fits(+b: B.Block, +k: M.Yes(B.same_span(b, b)), +qx: Nat, +qy: Nat, +to: Maybe<&2, Game.Link>, +i: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +sx: Nat, +sy: Nat, +px: Nat, +py: Nat, +cx: M.Yes(M.inside(px, qx, 1n)), +cy: M.Yes(M.inside(py, qy, 1n)),
  +al: M.Yes(Nat.is_eq(sx, px) || Nat.is_eq(sy, py)), +dx: M.Yes(Nat.is_le(B.dist(sx, px), B.reach(b))), +dy: M.Yes(Nat.is_le(B.dist(sy, py), B.reach(b))), +np: M.Yes(Bool.not(B.points_at(to, sx, sy)))) -> M.Yes(Bool.not(no_way(B.link_hit(Some{B.Spot{i, B.Tile{b, qx, qy, rot, set, to, ls}}}, b, sx, sy, px, py)))):
  +a6 = Bool.not(B.points_at(to, sx, sy))
  +a5 = Nat.is_le(B.dist(sy, py), B.reach(b)) && a6
  +a4 = Nat.is_le(B.dist(sx, px), B.reach(b)) && a5
  +a3 = (Nat.is_eq(sx, px) || Nat.is_eq(sy, py)) && a4
  +a2 = Nat.is_eq(qy, py) && a3
  way_holds(B.same_span(b, b) && (Nat.is_eq(qx, px) && a2), B.Way{i, B.link_dir(sx, sy, px, py)}, M.joined(B.same_span(b, b), Nat.is_eq(qx, px) && a2, k, M.joined(Nat.is_eq(qx, px), a2, one_cell(px, qx, cx), M.joined(Nat.is_eq(qy, py), a3, one_cell(py, qy, cy),
    M.joined(Nat.is_eq(sx, px) || Nat.is_eq(sy, py), a4, al, M.joined(Nat.is_le(B.dist(sx, px), B.reach(b)), a5, dx, M.joined(Nat.is_le(B.dist(sy, py), B.reach(b)), a6, dy, np)))))))

def within(+n: Nat, +m: Nat, +r: Nat, +e: {n == m : Nat}, +h: M.Yes(Nat.is_le(m, r))) -> M.Yes(Nat.is_le(n, r)):
  %Equal.sym(Nat, n, m, e) : M.Yes(Nat.is_le(_, r))
  h

def bridge_holds(s: Game.Rot, +x: Nat, +y: Nat, +qx: Nat, +qy: Nat, +to: Maybe<&2, Game.Link>, +i: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +f: {find_at(ts, port_cell(x, y), 0n) == Some{B.Spot{i, B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}}} : Maybe<&2, B.Spot>},
  +c: M.Yes(over_link(B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}, port_cell(x, y))), +np: M.Yes(Bool.not(aims(to, spot_out(x, y, s, G2{}))))) -> M.Yes(linked_at(far_tile(B.Bridge{}, x, y, s), ts)):
  match s:
    case Game.East{}:
      %Equal.sym(Maybe<&2, B.Spot>, find_at(ts, port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}}}, f) : M.Yes(Bool.not(no_way(B.link_hit(_, B.Bridge{}, 6n+x, 4n+y, 4n+x, 4n+y))))
      link_fits(B.Bridge{}, {==}, qx, qy, to, i, rot, set, ls, 6n+x, 4n+y, 4n+x, 4n+y, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), or_r(Nat.is_eq(6n+x, 4n+x), Nat.is_eq(4n+y, 4n+y), nat_same(4n+y)),
        within(B.dist(6n+x, 4n+x), 2n, 4n, dist_up(4n+x), {==}), within(B.dist(4n+y, 4n+y), 0n, 4n, dist_none(4n+y), {==}), np)
    case Game.North{}:
      %Equal.sym(Maybe<&2, B.Spot>, find_at(ts, port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}}}, f) : M.Yes(Bool.not(no_way(B.link_hit(_, B.Bridge{}, 4n+x, 6n+y, 4n+x, 4n+y))))
      link_fits(B.Bridge{}, {==}, qx, qy, to, i, rot, set, ls, 4n+x, 6n+y, 4n+x, 4n+y, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), or_l(Nat.is_eq(4n+x, 4n+x), Nat.is_eq(6n+y, 4n+y), nat_same(4n+x)),
        within(B.dist(4n+x, 4n+x), 0n, 4n, dist_none(4n+x), {==}), within(B.dist(6n+y, 4n+y), 2n, 4n, dist_up(4n+y), {==}), np)
    case Game.West{}:
      %Equal.sym(Maybe<&2, B.Spot>, find_at(ts, port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}}}, f) : M.Yes(Bool.not(no_way(B.link_hit(_, B.Bridge{}, 2n+x, 4n+y, 4n+x, 4n+y))))
      link_fits(B.Bridge{}, {==}, qx, qy, to, i, rot, set, ls, 2n+x, 4n+y, 4n+x, 4n+y, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), or_r(Nat.is_eq(2n+x, 4n+x), Nat.is_eq(4n+y, 4n+y), nat_same(4n+y)),
        within(B.dist(2n+x, 4n+x), 2n, 4n, dist_down(2n+x), {==}), within(B.dist(4n+y, 4n+y), 0n, 4n, dist_none(4n+y), {==}), np)
    case Game.South{}:
      %Equal.sym(Maybe<&2, B.Spot>, find_at(ts, port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}}}, f) : M.Yes(Bool.not(no_way(B.link_hit(_, B.Bridge{}, 4n+x, 2n+y, 4n+x, 4n+y))))
      link_fits(B.Bridge{}, {==}, qx, qy, to, i, rot, set, ls, 4n+x, 2n+y, 4n+x, 4n+y, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), or_l(Nat.is_eq(4n+x, 4n+x), Nat.is_eq(2n+y, 4n+y), nat_same(4n+x)),
        within(B.dist(4n+x, 4n+x), 0n, 4n, dist_none(4n+x), {==}), within(B.dist(2n+y, 4n+y), 2n, 4n, dist_down(2n+y), {==}), np)

def phase_holds(s: Game.Rot, +x: Nat, +y: Nat, +qx: Nat, +qy: Nat, +to: Maybe<&2, Game.Link>, +i: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +f: {find_at(ts, port_cell(x, y), 0n) == Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}} : Maybe<&2, B.Spot>},
  +c: M.Yes(over_link(B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}, port_cell(x, y))), +np: M.Yes(Bool.not(aims(to, spot_out(x, y, s, G2{}))))) -> M.Yes(linked_at(far_tile(B.Phase{}, x, y, s), ts)):
  match s:
    case Game.East{}:
      %Equal.sym(Maybe<&2, B.Spot>, find_at(ts, port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}}, f) : M.Yes(Bool.not(no_way(B.link_hit(_, B.Phase{}, 6n+x, 4n+y, 4n+x, 4n+y))))
      link_fits(B.Phase{}, {==}, qx, qy, to, i, rot, set, ls, 6n+x, 4n+y, 4n+x, 4n+y, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), or_r(Nat.is_eq(6n+x, 4n+x), Nat.is_eq(4n+y, 4n+y), nat_same(4n+y)),
        within(B.dist(6n+x, 4n+x), 2n, 12n, dist_up(4n+x), {==}), within(B.dist(4n+y, 4n+y), 0n, 12n, dist_none(4n+y), {==}), np)
    case Game.North{}:
      %Equal.sym(Maybe<&2, B.Spot>, find_at(ts, port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}}, f) : M.Yes(Bool.not(no_way(B.link_hit(_, B.Phase{}, 4n+x, 6n+y, 4n+x, 4n+y))))
      link_fits(B.Phase{}, {==}, qx, qy, to, i, rot, set, ls, 4n+x, 6n+y, 4n+x, 4n+y, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), or_l(Nat.is_eq(4n+x, 4n+x), Nat.is_eq(6n+y, 4n+y), nat_same(4n+x)),
        within(B.dist(4n+x, 4n+x), 0n, 12n, dist_none(4n+x), {==}), within(B.dist(6n+y, 4n+y), 2n, 12n, dist_up(4n+y), {==}), np)
    case Game.West{}:
      %Equal.sym(Maybe<&2, B.Spot>, find_at(ts, port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}}, f) : M.Yes(Bool.not(no_way(B.link_hit(_, B.Phase{}, 2n+x, 4n+y, 4n+x, 4n+y))))
      link_fits(B.Phase{}, {==}, qx, qy, to, i, rot, set, ls, 2n+x, 4n+y, 4n+x, 4n+y, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), or_r(Nat.is_eq(2n+x, 4n+x), Nat.is_eq(4n+y, 4n+y), nat_same(4n+y)),
        within(B.dist(2n+x, 4n+x), 2n, 12n, dist_down(2n+x), {==}), within(B.dist(4n+y, 4n+y), 0n, 12n, dist_none(4n+y), {==}), np)
    case Game.South{}:
      %Equal.sym(Maybe<&2, B.Spot>, find_at(ts, port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}}, f) : M.Yes(Bool.not(no_way(B.link_hit(_, B.Phase{}, 4n+x, 2n+y, 4n+x, 4n+y))))
      link_fits(B.Phase{}, {==}, qx, qy, to, i, rot, set, ls, 4n+x, 2n+y, 4n+x, 4n+y, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), c), or_l(Nat.is_eq(4n+x, 4n+x), Nat.is_eq(2n+y, 4n+y), nat_same(4n+x)),
        within(B.dist(4n+x, 4n+x), 0n, 12n, dist_none(4n+x), {==}), within(B.dist(2n+y, 4n+y), 2n, 12n, dist_down(2n+y), {==}), np)

def aims_none(l: Game.Link) -> M.Yes(Bool.not(aims(None{}, l))):
  match l:
    case Game.Link{x, y}:
      {==}

def not_l(a: Bool, -b: Bool, +h: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(a)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def not_r(a: Bool, +b: Bool, +h: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(b)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(Bool.not(b)), M.clash(h))
    case False{}:
      h

def belt_linked(+b: B.Block, +k: M.Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +ts: +List<B.Tile>, +q: B.Tile, +h: {Some{in_tile(b, x, y, s)} == Some{q} : Maybe<&2, B.Tile>}) -> M.Yes(linked_at(q, ts)):
  (%some_eq(in_tile(b, x, y, s), q, h) : M.Yes(linked_at(_, ts))
    or_l(Bool.not(is_span(B.block_of(in_tile(b, x, y, s)))), Bool.not(no_way(B.link_way(ts, in_tile(b, x, y, s)))), (%Equal.sym(B.Block, B.block_of(in_tile(b, x, y, s)), b, in_block(b, x, y, s)) : M.Yes(Bool.not(is_span(_)))
      (%Equal.sym(Bool, is_span(b), False{}, belt_no_span(b, k)) : M.Yes(Bool.not(_))
        {==}))))

def belt_case(a: Bool, +b: B.Block, +k: M.Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +ts: +List<B.Tile>, +q: B.Tile, +h: {ext(B.belt_entry(a, b), x, y, s) == Some{q} : Maybe<&2, B.Tile>}) -> M.Yes(linked_at(q, ts)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(linked_at(q, ts)), no_some(q, h))
    case False{}:
      belt_linked(b, k, x, y, s, ts, q, h)

def bridge_case(to: Maybe<&2, Game.Link>, +x: Nat, +y: Nat, +s: Game.Rot, +qx: Nat, +qy: Nat, +i: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +q: B.Tile, +f: {find_at(ts, port_cell(x, y), 0n) == Some{B.Spot{i, B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}}} : Maybe<&2, B.Spot>},
  +c: M.Yes(over_link(B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}, port_cell(x, y))), +h: {ext(B.bridge_entry(B.no_link(to), B.Bridge{}), x, y, s) == Some{q} : Maybe<&2, B.Tile>}) -> M.Yes(linked_at(q, ts)):
  match to:
    case None{}:
      (%some_eq(far_tile(B.Bridge{}, x, y, s), q, h) : M.Yes(linked_at(_, ts))
        bridge_holds(s, x, y, qx, qy, None{}, i, rot, set, ls, ts, f, c, aims_none(spot_out(x, y, s, G2{}))))
    case Some{l}:
      belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)

def phase_case(to: Maybe<&2, Game.Link>, fa: Bool, +x: Nat, +y: Nat, +s: Game.Rot, +qx: Nat, +qy: Nat, +i: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +q: B.Tile, +f: {find_at(ts, port_cell(x, y), 0n) == Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}} : Maybe<&2, B.Spot>},
  +c: M.Yes(over_link(B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}, port_cell(x, y))), +np: M.Yes(Bool.not(fa && aims(to, spot_out(x, y, s, G2{})))), +h: {ext(B.bridge_entry(B.no_link(to) || fa, B.Phase{}), x, y, s) == Some{q} : Maybe<&2, B.Tile>}) -> M.Yes(linked_at(q, ts)):
  match to fa:
    case None{} fa:
      (%some_eq(far_tile(B.Phase{}, x, y, s), q, h) : M.Yes(linked_at(_, ts))
        phase_holds(s, x, y, qx, qy, None{}, i, rot, set, ls, ts, f, c, aims_none(spot_out(x, y, s, G2{}))))
    case Some{+l} True{}:
      (%some_eq(far_tile(B.Phase{}, x, y, s), q, h) : M.Yes(linked_at(_, ts))
        phase_holds(s, x, y, qx, qy, Some{l}, i, rot, set, ls, ts, f, c, np))
    case Some{+l} False{}:
      belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)

def ext_case(t: B.Tile, +i: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +ts: +List<B.Tile>, +q: B.Tile, +f: {find_at(ts, port_cell(x, y), 0n) == Some{B.Spot{i, t}} : Maybe<&2, B.Spot>}, +c: M.Yes(over_link(t, port_cell(x, y))), +np: M.Yes(Bool.not(crossed_at(Some{B.Spot{i, t}}, x, y, s, rate))),
  +h: {ext(B.entry_kind(Some{B.Spot{i, t}}, s, rate), x, y, s) == Some{q} : Maybe<&2, B.Tile>}) -> M.Yes(linked_at(q, ts)):
  match t:
    case B.Tile{b, +qx, +qy, +rot, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Node{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Conveyor{}:
          belt_case(P.same_rot(rot, B.back(s)), B.Conveyor{}, {==}, x, y, s, ts, q, h)
        case B.Titanium{}:
          belt_case(P.same_rot(rot, B.back(s)), B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Armored{}:
          belt_case(P.same_rot(rot, B.back(s)), B.Armored{}, {==}, x, y, s, ts, q, h)
        case B.Plastanium{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Junction{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Bridge{}:
          bridge_case(to, x, y, s, qx, qy, i, rot, set, ls, ts, q, f, c, h)
        case B.Phase{}:
          phase_case(to, B.fast(rate), x, y, s, qx, qy, i, rot, set, ls, ts, q, f, c, np, h)
        case B.Sorter{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Inverted{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Router{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Distributor{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Overflow{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Underflow{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Unloader{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Driver{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)
        case B.Void{}:
          belt_linked(B.Titanium{}, {==}, x, y, s, ts, q, h)

def ext_linked(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot, +it: M.Item, +rate: Rate.Rate, +q: B.Tile, +h: {ext_in(B.shift(tiles), P.Inlet{x, y, s, it, rate}) == Some{q} : Maybe<&2, B.Tile>}, +np: M.Yes(Bool.not(crossed_at(find_at(ground(tiles, ins, outs), port_cell(x, y), 0n), x, y, s, rate))), st: Stand(tiles, ins, outs, x, y, s)) -> M.Yes(linked_at(q, ground(tiles, ins, outs))):
  (+i, h1) = st
  (+u, h2) = h1
  (eu, h3) = h2
  (eg, h4) = h3
  (+c, h5) = h4
  (lt, h6) = h5
  (o, h7) = h6
  (+fu, f0) = h7
  +fg = {f0 : {find_at(ground(tiles, ins, outs), port_cell(x, y), 0n) == Some{B.Spot{i, u}} : Maybe<&2, B.Spot>}}
  ext_case(u, i, x, y, s, rate, ground(tiles, ins, outs), q, fg, c, (%fg : M.Yes(Bool.not(crossed_at(_, x, y, s, rate)))
    np), (%fu : {ext(B.entry_kind(_, s, rate), x, y, s) == Some{q} : Maybe<&2, B.Tile>}
      h))

def in_rate(p: P.Inlet) -> Rate.Rate:
  match p:
    case P.Inlet{x, y, s, i, q}:
      q

def crossed_one(+p: P.Inlet, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +s: Game.Rot, +it: M.Item, +rate: Rate.Rate, eq: {p == P.Inlet{x, y, s, it, rate} : P.Inlet}, +h: M.Yes(Bool.not(crossed_at(find_at(ts, port_cell(in_x(p), in_y(p)), 0n), in_x(p), in_y(p), in_side(p), in_rate(p))))) -> M.Yes(Bool.not(crossed_at(find_at(ts, port_cell(x, y), 0n), x, y, s, rate))):
  (%eq : M.Yes(Bool.not(crossed_at(find_at(ts, port_cell(in_x(_), in_y(_)), 0n), in_x(_), in_y(_), in_side(_), in_rate(_))))
    h)

def crossed_none(ins: +List<P.Inlet>, n: Nat, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +s: Game.Rot, +it: M.Item, +rate: Rate.Rate, +e: InAt(ins, n, P.Inlet{x, y, s, it, rate}), +h: M.Yes(Bool.not(crossed_in(ins, ts)))) -> M.Yes(Bool.not(crossed_at(find_at(ts, port_cell(x, y), 0n), x, y, s, rate))):
  match ins n:
    case Nil{} +n:
      Empty.absurd(M.Yes(Bool.not(crossed_at(find_at(ts, port_cell(x, y), 0n), x, y, s, rate))), no_in(n, P.Inlet{x, y, s, it, rate}, e))
    case Con{P.Inlet{+x0, +y0, +s0, +i0, +r0}, +r} 0n:
      crossed_one(P.Inlet{x0, y0, s0, i0, r0}, ts, x, y, s, it, rate, inlet_eq(P.Inlet{x0, y0, s0, i0, r0}, P.Inlet{x, y, s, it, rate}, e), not_l(crossed_at(find_at(ts, port_cell(x0, y0), 0n), x0, y0, s0, r0), crossed_in(r, ts), h))
    case Con{P.Inlet{+x0, +y0, +s0, +i0, +r0}, +r} 1n++m:
      crossed_none(r, m, ts, x, y, s, it, rate, e, not_r(crossed_at(find_at(ts, port_cell(x0, y0), 0n), x0, y0, s0, r0), crossed_in(r, ts), h))

def extra_linked(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +q: B.Tile, +nc: M.Yes(Bool.not(crossed_in(ins, ground(tiles, ins, outs)))), +n: Nat, p: P.Inlet, +e: InAt(ins, n, p), +h: {ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>}) -> M.Yes(linked_at(q, ground(tiles, ins, outs))):
  match p:
    case P.Inlet{+x, +y, +s, +it, +rate}:
      ext_linked(tiles, ins, outs, x, y, s, it, rate, q, h, crossed_none(ins, n, ground(tiles, ins, outs), x, y, s, it, rate, e, nc), stand_in(tiles, ins, outs, w, n, P.Inlet{x, y, s, it, rate}, e))

def fresh_linked(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +q: B.Tile, +nc: M.Yes(Bool.not(crossed_in(ins, ground(tiles, ins, outs)))), h: ExtraOf(ins, B.shift(tiles), q)) -> M.Yes(linked_at(q, ground(tiles, ins, outs))):
  (+n, a) = h
  (+p, b) = a
  (+e, g) = b
  extra_linked(tiles, ins, outs, w, q, nc, n, p, e, g)

def plain_linked(+l: Game.Link, +b: B.Block, +r: Game.Rot, +ts: +List<B.Tile>, +q: B.Tile, eq: {B.outside(b, l, r, None{}) == q : B.Tile}, +n: {is_span(b) == False{} : Bool}) -> M.Yes(linked_at(q, ts)):
  (%eq : M.Yes(linked_at(_, ts))
    or_l(Bool.not(is_span(B.block_of(B.outside(b, l, r, None{})))), Bool.not(no_way(B.link_way(ts, B.outside(b, l, r, None{})))), (%Equal.sym(B.Block, B.block_of(B.outside(b, l, r, None{})), b, outside_block(l, b, r, None{})) : M.Yes(Bool.not(is_span(_)))
      (%Equal.sym(Bool, is_span(b), False{}, n) : M.Yes(Bool.not(_))
        {==}))))

def drain_linked(+outs: +List<P.Outlet>, -vs: +List<B.Tile>, +ts: +List<B.Tile>, +q: B.Tile, h: Drained(outs, vs, q)) -> M.Yes(linked_at(q, ts)):
  (n, a) = h
  (+o, b) = a
  (e, c) = b
  (eq, d) = c
  plain_linked(spot_out(out_x(o), out_y(o), out_side(o), G1{}), B.Conveyor{}, out_side(o), ts, q, Equal.trans(B.Tile, B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}), out_tile(o), q, Equal.sym(B.Tile, out_tile(o), B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}), out_same(o)), eq), {==})

def back_linked(l: B.Lead, +ts: +List<B.Tile>, +q: B.Tile, +h: {PF.back_tile(l) == q : B.Tile}) -> M.Yes(linked_at(q, ts)):
  match l:
    case B.Lead{i, en, +at, +dir, w}:
      plain_linked(at, B.Conveyor{}, dir, ts, q, h, {==})

def backs_linked(+ls: +List<B.Lead>, +ts: +List<B.Tile>, +q: B.Tile, h: &n:Nat -> (&l:B.Lead -> (LeadAt(ls, n, l) & {PF.back_tile(l) == q : B.Tile}))) -> M.Yes(linked_at(q, ts)):
  (n, a) = h
  (+l, b) = a
  (e, g) = b
  back_linked(l, ts, q, g)

def sink_linked(+outs: +List<P.Outlet>, +ts: +List<B.Tile>, +q: B.Tile, h: Voided(outs, q)) -> M.Yes(linked_at(q, ts)):
  (n, a) = h
  (+o, b) = a
  (+g, c) = b
  (e, eq) = c
  plain_linked(spot_out(out_x(o), out_y(o), out_side(o), g), B.Void{}, out_side(o), ts, q, Equal.trans(B.Tile, B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}), void_tile(o, g), q, Equal.sym(B.Tile, void_tile(o, g), B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}), void_same(o, g)), eq), {==})

# Every block outside has its link, if no inlet is crossed.
def out_linked(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +nc: M.Yes(Bool.not(crossed_in(ins, ground(tiles, ins, outs)))), +j: Nat, +q: B.Tile, +e: At(ground(tiles, ins, outs), j, q), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j))) -> M.Yes(linked_at(q, ground(tiles, ins, outs))):
  +us = B.shift(tiles)
  +ex = extras(tiles, ins)
  +de = drawn_out(tiles, outs)
  +bs = B.backs(back_leads(tiles, ins))
  +vs = sinks(tiles, outs)
  split_at(us, j, List.append(&2, B.Tile, ex, List.append(&2, B.Tile, de, List.append(&2, B.Tile, bs, vs))), q, i => M.Yes(linked_at(q, ground(tiles, ins, outs))), e, u => +a => off(j, B.tlen(B.shift(tiles)), M.Yes(linked_at(q, ground(tiles, ins, outs))), at_short(us, j, q, a), ge),
    +j1 => +e1 => q1 => split_at(ex, j1, List.append(&2, B.Tile, de, List.append(&2, B.Tile, bs, vs)), q, i => M.Yes(linked_at(q, ground(tiles, ins, outs))), e1, u => +a => fresh_linked(tiles, ins, outs, w, q, nc, extra_at(ins, us, B.tlen(B.shift(tiles)), j1, q, a)),
      +j2 => +e2 => q2 => split_at(de, j2, List.append(&2, B.Tile, bs, vs), q, i => M.Yes(linked_at(q, ground(tiles, ins, outs))), e2, u => +a => drain_linked(outs, vs, ground(tiles, ins, outs), q, drain_at(outs, us, j2, q, a)),
        +j3 => +e3 => q3 => split_at(bs, j3, vs, q, i => M.Yes(linked_at(q, ground(tiles, ins, outs))), e3, u => +a => backs_linked(back_leads(tiles, ins), ground(tiles, ins, outs), q, backs_at(back_leads(tiles, ins), j3, q, a)), +j4 => +e4 => q4 => sink_linked(outs, ground(tiles, ins, outs), q, voids_at(outs, us, j4, q, e4))))))

def Loose(+qs: +List<B.Tile>, +k: Nat, +n: Nat, +ts: +List<B.Tile>) -> Type:
  &j:Nat -> (&q:B.Tile -> (At(qs, j, q) & (M.Yes(Nat.is_le(n, Nat.add(j, k))) & {linked_at(q, ts) == False{} : Bool})))

def loose_more(+u: B.Tile, +r: +List<B.Tile>, +k: Nat, +n: Nat, +ts: +List<B.Tile>, h: Loose(r, 1n+k, n, ts)) -> Loose(u <> r, k, n, ts):
  (+j, a) = h
  (+q, b) = a
  (e, c) = b
  (ge, f) = c
  (1n+j, (q, (e, ((%A.add_succ(j, k) : M.Yes(Nat.is_le(n, _))
    ge), f))))

def bool_or(b: Bool) -> M.Yes(b) | {b == False{} : Bool}:
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{{==}}

def tidied_more(+u: B.Tile, +r: +List<B.Tile>, +k: Nat, +n: Nat, +ts: +List<B.Tile>, a: M.Yes(linked_at(u, ts)) | {linked_at(u, ts) == False{} : Bool}, b: M.Yes(Nat.is_lt(k, n)) | {Nat.is_lt(k, n) == False{} : Bool}, m: M.Yes(tidied(r, 1n+k, n, ts)) | Loose(r, 1n+k, n, ts)) -> M.Yes(tidied(u <> r, k, n, ts)) | Loose(u <> r, k, n, ts):
  match a b m:
    case a b Inr{l}:
      Inr{loose_more(u, r, k, n, ts, l)}
    case Inl{x} b Inl{t}:
      Inl{M.joined(Nat.is_lt(k, n) || linked_at(u, ts), tidied(r, 1n+k, n, ts), or_r(Nat.is_lt(k, n), linked_at(u, ts), x), t)}
    case Inr{x} Inl{y} Inl{t}:
      Inl{M.joined(Nat.is_lt(k, n) || linked_at(u, ts), tidied(r, 1n+k, n, ts), or_l(Nat.is_lt(k, n), linked_at(u, ts), y), t)}
    case Inr{x} Inr{y} Inl{t}:
      Inr{(0n, (u, ({==}, (A.le_of_lt_false(k, n, y), x))))}

def tidied_or(qs: +List<B.Tile>, +k: Nat, +n: Nat, +ts: +List<B.Tile>) -> M.Yes(tidied(qs, k, n, ts)) | Loose(qs, k, n, ts):
  match qs:
    case Nil{}:
      Inl{{==}}
    case Con{+u, +r}:
      tidied_more(u, r, k, n, ts, bool_or(linked_at(u, ts)), bool_or(Nat.is_lt(k, n)), tidied_or(r, {1n+k : Nat}, n, ts))

def loose_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +nc: M.Yes(Bool.not(crossed_in(ins, ground(tiles, ins, outs)))), h: Loose(ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))) -> Empty:
  (+j, a) = h
  (+q, b) = a
  (+e, c) = b
  (ge, f) = c
  not_void(linked_at(q, ground(tiles, ins, outs)), f, out_linked(tiles, ins, outs, w, nc, j, q, e, (%A.add_zero(j) : M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), _))
    ge)))

def tidied_all(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +nc: M.Yes(Bool.not(crossed_in(ins, ground(tiles, ins, outs)))), h: M.Yes(tidied(ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))) | Loose(ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))) -> M.Yes(tidied(ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))):
  match h:
    case Inl{t}:
      t
    case Inr{l}:
      Empty.absurd(M.Yes(tidied(ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))), loose_no(tiles, ins, outs, w, nc, l))

def world_of(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, q: Rate.Request, +lg: M.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, q))) -> World(tiles, ins, outs):
  match q:
    case Rate.Request{+wa, +cb, +sb}:
      +b = B.bounds(tiles)
      +d0 = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
      +t6 = Rate.is_le(P.total(ins, M.Coal{}), cb) && (Rate.is_le(P.total(ins, M.Sand{}), sb) && (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))
      +t5 = B.outlets_ok(outs, tiles, b) && t6
      +t4 = B.inlets_ok(ins, tiles, b) && t5
      +t3 = B.some_outlet(outs) && t4
      +t2 = Nat.is_lt(0n, B.smelters(tiles)) && t3
      +x4 = {M.right(B.some_outlet(outs), t4, M.right(Nat.is_lt(0n, B.smelters(tiles)), t3, M.right(B.box_ok(b), t2, M.right(B.placed(d0), B.box_ok(b) && t2, lg)))) : M.Yes(t4)}
      +pl = {M.left(B.placed(d0), B.box_ok(b) && t2, lg) : M.Yes(B.placed(d0))}
      (M.right(B.all_modelled(tiles), B.apart(ground(tiles, ins, outs)), pl), (M.left(B.all_modelled(tiles), B.apart(ground(tiles, ins, outs)), pl), (M.left(B.inlets_ok(ins, tiles, b), t5, x4), M.left(B.outlets_ok(outs, tiles, b), t6, M.right(B.inlets_ok(ins, tiles, b), t5, x4)))))

# A legal design that is not tidy has a crossed inlet.
def tidy_uncrossed(d: B.Design, +q: Rate.Request, +lg: M.Yes(B.legal(d, q)), +nc: M.Yes(Bool.not(crossed(d)))) -> M.Yes(tidy(d)):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      (%shift_len(tiles) : M.Yes(tidied(ground(tiles, ins, outs), 0n, _, ground(tiles, ins, outs)))
        tidied_all(tiles, ins, outs, world_of(w, h, tiles, ins, outs, grid, q, lg), nc, tidied_or(ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))))

def chains_open(+q: Rate.Request, +d: B.Design, +n: Nat, +nc: M.Yes(Bool.not(crossed(d))), +w: Worked(q, d, n)) -> Chains(q, d, n):
  chains_go(q, d, n, tidy_uncrossed(d, M.split(q, Nat.sub(n, 1n)), both_a(M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))), w), nc), w)

# The statement, for every design without a crossed inlet.
def chains_uncrossed(+q: Rate.Request, +d: B.Design, +n: Nat, +nc: M.Yes(Bool.not(crossed(d))), w: L.works(q, d, n)) -> Chains(q, d, n):
  chains_open(q, d, n, nc, worked(q, d, n, w))


# ---- Lists of distinct blocks ----
# What a limit for small prints needs: a list of block numbers without repeats. Where an item
# passes a block twice, the blocks between are left out, so directions are no longer followed.

# Mover: a block of the print that is no smelter and no node. Oven: a smelter. Far: the bridge or
# phase conveyor outside an inlet. Idle: never on a list.
type Letter is Data:
  Mover{}
  Oven{}
  Far{}
  Idle{}

def block_letter(b: B.Block) -> Letter:
  match b:
    case B.Smelter{}:
      Oven{}
    case B.Node{}:
      Idle{}
    case o:
      Mover{}

def letter_in(mine: Bool, m: Maybe<&2, B.Tile>) -> Letter:
  match mine m:
    case True{} Some{t}:
      block_letter(B.block_of(t))
    case False{} Some{t}:
      Far{}
    case mine None{}:
      Idle{}

# n: how many of the places ts are the print's own.
def letter(+k: Nat, +n: Nat, +ts: +List<B.Tile>) -> Letter:
  letter_in(Nat.is_lt(k, n), List.get(&2, B.Tile, ts, k))

def gives_some(+p: B.Tile, +ts: +List<B.Tile>, +i: Nat, +out: Game.Rot, +item: M.Item) -> Bool:
  gives(p, ts, i, Game.East{}, out, item) || (gives(p, ts, i, Game.North{}, out, item) || (gives(p, ts, i, Game.West{}, out, item) || gives(p, ts, i, Game.South{}, out, item)))

def meets(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+out}:
      (gives_some(p, ts, i, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || draws(B.block_of(p), q, item)

def linked_to(w: Maybe<&2, B.Way>, j: Nat) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{B.Way{k, d}}:
      Nat.is_eq(k, j)

# Block i hands the item to block j: through a side, along its link, or as a stack.
def joins(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +j: Nat) -> Bool:
  meets(B.touching(p, q), p, q, ts, item, i) || (linked_to(B.link_way(ts, p), j) || (B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), j)))

def joined_at(p: Maybe<&2, B.Tile>, q: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +j: Nat) -> Bool:
  match p q:
    case Some{+p} Some{+q}:
      joins(p, q, ts, item, i, j)
    case _ _:
      False{}

# Which kinds of blocks can hand on to which.
def suits(a: Letter, b: Letter) -> Bool:
  match a b:
    case Mover{} b:
      True{}
    case Oven{} Mover{}:
      True{}
    case Oven{} Idle{}:
      True{}
    case Oven{} Oven{}:
      False{}
    case Oven{} Far{}:
      False{}
    case Far{} Mover{}:
      True{}
    case Far{} Idle{}:
      True{}
    case Far{} Oven{}:
      False{}
    case Far{} Far{}:
      False{}
    case Idle{} b:
      False{}

def hands(+ts: +List<B.Tile>, +n: Nat, +item: M.Item, +i: Nat, +j: Nat) -> Bool:
  joined_at(List.get(&2, B.Tile, ts, i), List.get(&2, B.Tile, ts, j), ts, item, i, j) && suits(letter(i, n, ts), letter(j, n, ts))

def hands_on(on: Bool, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +i: Nat, +j: Nat) -> Bool:
  match on:
    case True{}:
      hands(ts, n, item, i, j)
    case False{}:
      hands(ts, n, item, j, i)

# Block k stands on an inlet for the item and takes from it.
def in_here(m: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, +item: M.Item, +k: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{B.Spot{i, +t}}:
      Nat.is_eq(i, k) && (is_span(B.block_of(t)) || takes(t, ts, dir, True{}, item))

def in_block_at(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item, +k: Nat) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{+x, +y, +s, i, rate}, r}:
      (M.same_item(i, item) && in_here(find_at(ts, port_cell(x, y), 0n), ts, B.back(s), item, k)) || in_block_at(r, ts, item, k)

# Block k stands on an outlet and gives silicon to it.
def out_here(m: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, +k: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{B.Spot{+i, +t}}:
      Nat.is_eq(i, k) && gives_some(t, ts, i, dir, M.Silicon{})

def out_block_at(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +k: Nat) -> Bool:
  match outs:
    case Nil{}:
      False{}
    case Con{P.Outlet{+x, +y, +s}, r}:
      out_here(find_at(ts, port_cell(x, y), 0n), ts, s, k) || out_block_at(r, ts, k)

def is_mover(a: Letter) -> Bool:
  match a:
    case Mover{}:
      True{}
    case Oven{}:
      False{}
    case Far{}:
      False{}
    case Idle{}:
      False{}

def alive(a: Letter) -> Bool:
  match a:
    case Mover{}:
      True{}
    case Oven{}:
      True{}
    case Far{}:
      True{}
    case Idle{}:
      False{}

def port_here(on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +item: M.Item, +k: Nat) -> Bool:
  match on:
    case True{}:
      out_block_at(outs, ts, k)
    case False{}:
      in_block_at(ins, ts, item, k)

def among(ks: +List<Nat>, +k: Nat) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{j, r}:
      Nat.is_eq(j, k) || among(r, k)

# No repeats; each hands on to the next (on: the way the item goes; else the next to it); the last is
# a mover on a port.
def good(ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{+a, r}:
      match r:
        case Nil{}:
          port_here(on, ins, outs, ts, item, a) && is_mover(letter(a, n, ts))
        case Con{+b, +s}:
          (hands_on(on, ts, n, item, a, b) && alive(letter(a, n, ts))) && (Bool.not(among(b <> s, a)) && good(b <> s, on, ins, outs, ts, n, item))

def heads(ks: +List<Nat>, i: Nat) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{j, r}:
      Nat.is_eq(j, i)

# ks leads from smelter i to a port: coal or sand read backwards, silicon read forwards.
def short(+d: B.Design, +on: Bool, +item: M.Item, +i: Nat, +ks: +List<Nat>) -> Bool:
  heads(ks, i) && good(ks, on, L.inlets(d), outlets(d), places(d), own(d), item)

def Shorts(+d: B.Design, +i: Nat) -> Type:
  (&ks:+List<Nat> -> M.Yes(short(d, False{}, M.Coal{}, i, ks))) & ((&ks:+List<Nat> -> M.Yes(short(d, False{}, M.Sand{}, i, ks))) & (&ks:+List<Nat> -> M.Yes(short(d, True{}, M.Silicon{}, i, ks))))

# ---- Leaving out what lies between two visits ----

def Good(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Nat) -> Type:
  &ks:+List<Nat> -> M.Yes(good(a <> ks, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))

def good_from(ks: +List<Nat>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Nat, +h: M.Yes(good(ks, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item)), +m: M.Yes(among(ks, a))) -> Good(tiles, ins, outs, on, item, a):
  match ks:
    case Nil{}:
      Empty.absurd(Good(tiles, ins, outs, on, item, a), M.clash(h))
    case Con{+b, r}:
      match r:
        case Nil{}:
          (Nil{}, (%nat_true(b, a, PF.or_false(Nat.is_eq(b, a), m)) : M.Yes(good(_ <> Nil{}, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))
            h))
        case Con{+c, +s}:
          +x = hands_on(on, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, b, c) && alive(letter(b, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))
          +y = Bool.not(among(c <> s, b)) && good(c <> s, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item)
          or_do(Nat.is_eq(b, a), among(c <> s, a), Good(tiles, ins, outs, on, item, a), m, +e => (c <> s, (%nat_true(b, a, e) : M.Yes(good(_ <> (c <> s), on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))
            h)), +e => good_from(c <> s, tiles, ins, outs, on, item, a, M.right(Bool.not(among(c <> s, b)), good(c <> s, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item), M.right(x, y, h)), e))

def good_new(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Nat, +b: Nat, +ks: +List<Nat>, seen: Bool, +e: {among(b <> ks, a) == seen : Bool}, +p: M.Yes(hands_on(on, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, a, b)), +l: M.Yes(alive(letter(a, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))), +h: M.Yes(good(b <> ks, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))) -> Good(tiles, ins, outs, on, item, a):
  match seen:
    case True{}:
      good_from(b <> ks, tiles, ins, outs, on, item, a, h, e)
    case False{}:
      (b <> ks, M.joined(hands_on(on, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, a, b) && alive(letter(a, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))), Bool.not(among(b <> ks, a)) && good(b <> ks, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item), M.joined(hands_on(on, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, a, b), alive(letter(a, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))), p, l),
        M.joined(Bool.not(among(b <> ks, a)), good(b <> ks, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item), (%Equal.sym(Bool, among(b <> ks, a), False{}, e) : M.Yes(Bool.not(_))
          {==}), h)))

def good_cons(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Nat, +b: Nat, +p: M.Yes(hands_on(on, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, a, b)), +l: M.Yes(alive(letter(a, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))), f: Good(tiles, ins, outs, on, item, b)) -> Good(tiles, ins, outs, on, item, a):
  (+ks, h) = f
  good_new(tiles, ins, outs, on, item, a, b, ks, among(b <> ks, a), {==}, p, l, h)

# ---- From steps to hand-overs ----

def some_dir(d: Game.Rot, +p: B.Tile, +ts: +List<B.Tile>, +i: Nat, +out: Game.Rot, +item: M.Item, +h: M.Yes(gives(p, ts, i, d, out, item))) -> M.Yes(gives_some(p, ts, i, out, item)):
  match d:
    case Game.East{}:
      or_l(gives(p, ts, i, Game.East{}, out, item), gives(p, ts, i, Game.North{}, out, item) || (gives(p, ts, i, Game.West{}, out, item) || gives(p, ts, i, Game.South{}, out, item)), h)
    case Game.North{}:
      or_r(gives(p, ts, i, Game.East{}, out, item), gives(p, ts, i, Game.North{}, out, item) || (gives(p, ts, i, Game.West{}, out, item) || gives(p, ts, i, Game.South{}, out, item)), or_l(gives(p, ts, i, Game.North{}, out, item), gives(p, ts, i, Game.West{}, out, item) || gives(p, ts, i, Game.South{}, out, item), h))
    case Game.West{}:
      or_r(gives(p, ts, i, Game.East{}, out, item), gives(p, ts, i, Game.North{}, out, item) || (gives(p, ts, i, Game.West{}, out, item) || gives(p, ts, i, Game.South{}, out, item)), or_r(gives(p, ts, i, Game.North{}, out, item), gives(p, ts, i, Game.West{}, out, item) || gives(p, ts, i, Game.South{}, out, item), or_l(gives(p, ts, i, Game.West{}, out, item), gives(p, ts, i, Game.South{}, out, item), h)))
    case Game.South{}:
      or_r(gives(p, ts, i, Game.East{}, out, item), gives(p, ts, i, Game.North{}, out, item) || (gives(p, ts, i, Game.West{}, out, item) || gives(p, ts, i, Game.South{}, out, item)), or_r(gives(p, ts, i, Game.North{}, out, item), gives(p, ts, i, Game.West{}, out, item) || gives(p, ts, i, Game.South{}, out, item), or_r(gives(p, ts, i, Game.West{}, out, item), gives(p, ts, i, Game.South{}, out, item), h)))

def side_meets(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +h: M.Yes(by_side(m, p, q, ts, item, Stop{i, d, n}, j, v))) -> M.Yes(meets(m, p, q, ts, item, i)):
  match m:
    case None{}:
      h
    case Some{+o}:
      +t = takes(q, ts, o, B.is_belt(B.block_of(p)), item)
      +g = gives(p, ts, i, d, o, item)
      +dr = draws(B.block_of(p), q, item)
      or_do(g && t, dr, M.Yes((gives_some(p, ts, i, o, item) && t) || dr), M.right(same_stop(arrive(B.block_of(q), j, o, n), v) && shallow(v), (g && t) || dr, h),
        +x => or_l(gives_some(p, ts, i, o, item) && t, dr, M.joined(gives_some(p, ts, i, o, item), t, some_dir(d, p, ts, i, o, item, M.left(g, t, x)), M.right(g, t, x))), +x => or_r(gives_some(p, ts, i, o, item) && t, dr, x))

def link_meets(m: Maybe<&2, B.Way>, +v: Stop, +j: Nat, +ev: {at_of(v) == j : Nat}, +h: M.Yes(by_link(m, v))) -> M.Yes(linked_to(m, j)):
  match m:
    case None{}:
      h
    case Some{B.Way{+k, d}}:
      (%ev : M.Yes(Nat.is_eq(k, _))
        (%stop_true(body(k), v, h) : M.Yes(Nat.is_eq(k, at_of(_)))
          nat_same(k)))

def hop_joins(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +ev: {at_of(v) == j : Nat}, +h: M.Yes(hopped(p, q, ts, item, Stop{i, d, n}, j, v))) -> M.Yes(joins(p, q, ts, item, i, j)):
  +a = meets(B.touching(p, q), p, q, ts, item, i)
  +b = linked_to(B.link_way(ts, p), j)
  +c = B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), j)
  or_do(by_side(B.touching(p, q), p, q, ts, item, Stop{i, d, n}, j, v), by_link(B.link_way(ts, p), v) || by_stack(p, ts, j, v), M.Yes(a || (b || c)), h, +x => or_l(a, b || c, side_meets(B.touching(p, q), p, q, ts, item, i, d, n, j, v, x)),
    +y => or_do(by_link(B.link_way(ts, p), v), by_stack(p, ts, j, v), M.Yes(a || (b || c)), y, +x => or_r(a, b || c, or_l(b, c, link_meets(B.link_way(ts, p), v, j, ev, x))), +x => or_r(a, b || c, or_r(b, c, M.left(c, same_stop(Stop{j, Game.East{}, 0n}, v), x)))))

# Only a bridge or phase conveyor has a link.
def from_way(same: Bool, more: Bool, +k: Nat, +d: Game.Rot, +v: Stop, +b: B.Block, f: M.Yes(same) -> M.Yes(is_span(b)), h: M.Yes(by_link(B.way_or(same && more, B.Way{k, d}), v))) -> M.Yes(is_span(b)):
  match same more:
    case True{} True{}:
      f({==})
    case True{} False{}:
      Empty.absurd(M.Yes(is_span(b)), M.clash(h))
    case False{} more:
      Empty.absurd(M.Yes(is_span(b)), M.clash(h))

def span_from(a: B.Block, b: B.Block, h: M.Yes(B.same_span(a, b))) -> M.Yes(is_span(a)):
  match a:
    case B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}

def from_hit(m: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +v: Stop, h: M.Yes(by_link(B.link_hit(m, b, x, y, tx, ty), v))) -> M.Yes(is_span(b)):
  match m:
    case None{}:
      Empty.absurd(M.Yes(is_span(b)), M.clash(h))
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, qr, qi, +qt, ql}}}:
      from_way(B.same_span(b, qb), Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qt, x, y)))))), k, B.link_dir(x, y, tx, ty), v, b, e => span_from(b, qb, e), h)

def link_owner(p: B.Tile, +ts: +List<B.Tile>, +v: Stop, +h: M.Yes(by_link(B.link_way(ts, p), v))) -> M.Yes(is_span(B.block_of(p))):
  match p:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      match to:
        case None{}:
          Empty.absurd(M.Yes(is_span(b)), M.clash(h))
        case Some{Game.Link{+tx, +ty}}:
          from_hit(B.find(ts, 0n, tx, ty), b, x, y, tx, ty, v, h)

# A block without a link and that is no plastanium conveyor hands on through a side only.
def only_side(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +j: Nat, +v: Stop, +ns: {is_span(B.block_of(p)) == False{} : Bool}, +nt: {B.stack_block(B.block_of(p)) == False{} : Bool}, +h: M.Yes(hopped(p, q, ts, item, a, j, v))) -> M.Yes(by_side(B.touching(p, q), p, q, ts, item, a, j, v)):
  or_do(by_side(B.touching(p, q), p, q, ts, item, a, j, v), by_link(B.link_way(ts, p), v) || by_stack(p, ts, j, v), M.Yes(by_side(B.touching(p, q), p, q, ts, item, a, j, v)), h, x => x,
    +y => Empty.absurd(M.Yes(by_side(B.touching(p, q), p, q, ts, item, a, j, v)), or_do(by_link(B.link_way(ts, p), v), by_stack(p, ts, j, v), Empty, y, +x => not_void(is_span(B.block_of(p)), ns, link_owner(p, ts, v, x)),
      +x => not_void(B.stack_block(B.block_of(p)), nt, M.left(B.stack_block(B.block_of(p)), B.is_place(ahead_of(ts, p), j), M.left(B.stack_block(B.block_of(p)) && B.is_place(ahead_of(ts, p), j), same_stop(Stop{j, Game.East{}, 0n}, v), x))))))

def raw_or(item: M.Item, +a: M.Yes(M.same_item(item, M.Silicon{})), +b: M.Yes(H.raw(item))) -> Empty:
  match item:
    case M.Coal{}:
      M.clash(a)
    case M.Sand{}:
      M.clash(a)
    case M.Silicon{}:
      M.clash(b)

def ovens_side(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +x2: Nat, +y2: Nat, +r2: Game.Rot, +set2: Maybe<&2, M.Item>, +to2: Maybe<&2, Game.Link>, +ls2: +List<Game.Link>, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop,
  +h: M.Yes(by_side(m, B.Tile{B.Smelter{}, x, y, r, set, to, ls}, B.Tile{B.Smelter{}, x2, y2, r2, set2, to2, ls2}, ts, item, Stop{i, d, n}, j, v))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{+o}:
      +g = M.same_item(item, M.Silicon{}) && H.raw(item)
      +k = {PF.or_false(g, M.right(same_stop(Stop{j, Game.East{}, 0n}, v) && shallow(v), g || False{}, h)) : M.Yes(g)}
      raw_or(item, M.left(M.same_item(item, M.Silicon{}), H.raw(item), k), M.right(M.same_item(item, M.Silicon{}), H.raw(item), k))

# A smelter hands nothing to a smelter.
def oven_oven(+x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +h: M.Yes(hopped(B.Tile{B.Smelter{}, x, y, r, set, to, ls}, q, ts, item, Stop{i, d, n}, j, v))) ->
    M.Yes(suits(Oven{}, block_letter(B.block_of(q)))):
  match q:
    case B.Tile{b, +x2, +y2, +r2, +set2, +to2, +ls2}:
      match b:
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}
        case B.Smelter{}:
          Empty.absurd(M.Yes(False{}), ovens_side(B.touching(B.Tile{B.Smelter{}, x, y, r, set, to, ls}, B.Tile{B.Smelter{}, x2, y2, r2, set2, to2, ls2}), x, y, r, set, to, ls, x2, y2, r2, set2, to2, ls2, ts, item, i, d, n, j, v, only_side(B.Tile{B.Smelter{}, x, y, r, set, to, ls}, B.Tile{B.Smelter{}, x2, y2, r2, set2, to2, ls2}, ts, item, Stop{i, d, n}, j, v, {==}, {==}, h)))

# A node hands on nothing.
def node_none(+x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +h: M.Yes(hopped(B.Tile{B.Node{}, x, y, r, set, to, ls}, q, ts, item, Stop{i, d, n}, j, v))) -> Empty:
  +p = {B.Tile{B.Node{}, x, y, r, set, to, ls} : B.Tile}
  dead_side(B.touching(p, q), p, q, ts, item, i, d, n, j, v, o => {==}, no_draw(B.Node{}, q, item, {==}), only_side(p, q, ts, item, Stop{i, d, n}, j, v, {==}, {==}, h))

def own_suits(p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +h: M.Yes(hopped(p, q, ts, item, Stop{i, d, n}, j, v))) -> M.Yes(suits(block_letter(B.block_of(p)), block_letter(B.block_of(q)))):
  match p:
    case B.Tile{b, +x, +y, +r, +set, +to, +ls}:
      match b:
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}
        case B.Smelter{}:
          oven_oven(x, y, r, set, to, ls, q, ts, item, i, d, n, j, v, h)
        case B.Node{}:
          Empty.absurd(M.Yes(False{}), node_none(x, y, r, set, to, ls, q, ts, item, i, d, n, j, v, h))

# No block of the print touches the bridge or phase conveyor outside an inlet.
def no_far_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +i: Nat, +p: B.Tile, +e: At(B.shift(tiles), i, p), +n0: Nat, +pi: P.Inlet, +ep: InAt(ins, n0, pi), +b: B.Block, +k: M.Yes(is_span(b)), +o: Game.Rot, +h: M.Yes(H.on_side(B.touching(p, far_tile(b, in_x(pi), in_y(pi), in_side(pi))), o))) -> Empty:
  +x = in_x(pi)
  +y = in_y(pi)
  +s = in_side(pi)
  +c = {rears(s, G2{}, x, y, o, p, b, B.back(s), Some{port_cell(x, y)}, span_one(b, k), h) : M.Yes(over_link(p, step_link(spot_out(x, y, s, G2{}), B.back(o))))}
  M.clash(M.right(P.same_rot(o, s), False{}, rim(B.bounds(tiles), s, G2{}, o, x, y, looks(tiles, ins, outs, x, y, s, stand_in(tiles, ins, outs, w, n0, pi, ep)), boxed(tiles, i, p, step_link(spot_out(x, y, s, G2{}), B.back(o)), e, c))))

def far_side_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), m: Maybe<&2, Game.Rot>, +i: Nat, +p: B.Tile, +e: At(B.shift(tiles), i, p), +n0: Nat, +pi: P.Inlet, +ep: InAt(ins, n0, pi), +b: B.Block, +k: M.Yes(is_span(b)), +em: {B.touching(p, far_tile(b, in_x(pi), in_y(pi), in_side(pi))) == m : Maybe<&2, Game.Rot>}, +q: B.Tile, +item: M.Item, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop,
  +h: M.Yes(by_side(m, p, q, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{+o}:
      no_far_side(tiles, ins, outs, w, i, p, e, n0, pi, ep, b, k, o, (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, far_tile(b, in_x(pi), in_y(pi), in_side(pi))), Some{o}, em) : M.Yes(H.on_side(_, o))
        H.same_rot_self(o)))

def far_kind(b: B.Block, f: {is_span(b) == False{} : Bool} -> {B.stack_block(b) == False{} : Bool} -> Empty) -> M.Yes(suits(block_letter(b), Far{})):
  match b:
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      Empty.absurd(M.Yes(False{}), f({==})({==}))
    case B.Node{}:
      Empty.absurd(M.Yes(False{}), f({==})({==}))

def far_suits(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +p: B.Tile, +i: Nat, +e: At(B.shift(tiles), i, p), +n0: Nat, +pi: P.Inlet, +ep: InAt(ins, n0, pi), +b: B.Block, +k: M.Yes(is_span(b)), +item: M.Item, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop,
  +h: M.Yes(hopped(p, far_tile(b, in_x(pi), in_y(pi), in_side(pi)), ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) -> M.Yes(suits(block_letter(B.block_of(p)), Far{})):
  far_kind(B.block_of(p), +ns => +nt => far_side_no(tiles, ins, outs, w, B.touching(p, far_tile(b, in_x(pi), in_y(pi), in_side(pi))), i, p, e, n0, pi, ep, b, k, {==}, far_tile(b, in_x(pi), in_y(pi), in_side(pi)), item, d, n, j, v,
    only_side(p, far_tile(b, in_x(pi), in_y(pi), in_side(pi)), ground(tiles, ins, outs), item, Stop{i, d, n}, j, v, ns, nt, h)))

# ---- Where the stops of a found list stand ----

# On a block of the print; or on the bridge or phase conveyor outside an inlet.
def Place(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile) -> Type:
  At(B.shift(tiles), k, t) | (M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)) & SpanIn(ins, t))

def own_letter(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile, +e: At(B.shift(tiles), k, t)) -> {letter(k, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == block_letter(B.block_of(t)) : Letter}:
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ground(tiles, ins, outs), k), Some{t}, in_site(tiles, ins, outs, k, t, e)) : {letter_in(Nat.is_lt(k, B.tlen(B.shift(tiles))), _) == block_letter(B.block_of(t)) : Letter}
  %Equal.sym(Bool, Nat.is_lt(k, B.tlen(B.shift(tiles))), True{}, at_short(B.shift(tiles), k, t, e)) : {letter_in(_, Some{t}) == block_letter(B.block_of(t)) : Letter}
  {==}

def far_letter(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k))) -> {letter(k, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Far{} : Letter}:
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ground(tiles, ins, outs), k), Some{t}, e) : {letter_in(Nat.is_lt(k, B.tlen(B.shift(tiles))), _) == Far{} : Letter}
  %Equal.sym(Bool, Nat.is_lt(k, B.tlen(B.shift(tiles))), False{}, Pl.refute(Nat.is_lt(k, B.tlen(B.shift(tiles))), +x => A.lt_not_le(k, B.tlen(B.shift(tiles)), x, ge))) : {letter_in(_, Some{t}) == Far{} : Letter}
  {==}

def span_mover(b: B.Block, +h: M.Yes(is_span(b))) -> {block_letter(b) == Mover{} : Letter}:
  match b:
    case B.Smelter{}:
      Empty.absurd({block_letter(B.Smelter{}) == Mover{} : Letter}, M.clash(h))
    case B.Node{}:
      Empty.absurd({block_letter(B.Node{}) == Mover{} : Letter}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({block_letter(B.Conveyor{}) == Mover{} : Letter}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({block_letter(B.Titanium{}) == Mover{} : Letter}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({block_letter(B.Armored{}) == Mover{} : Letter}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({block_letter(B.Plastanium{}) == Mover{} : Letter}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({block_letter(B.Junction{}) == Mover{} : Letter}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({block_letter(B.Sorter{}) == Mover{} : Letter}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({block_letter(B.Inverted{}) == Mover{} : Letter}, M.clash(h))
    case B.Router{}:
      Empty.absurd({block_letter(B.Router{}) == Mover{} : Letter}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({block_letter(B.Distributor{}) == Mover{} : Letter}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({block_letter(B.Overflow{}) == Mover{} : Letter}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({block_letter(B.Underflow{}) == Mover{} : Letter}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({block_letter(B.Unloader{}) == Mover{} : Letter}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({block_letter(B.Driver{}) == Mover{} : Letter}, M.clash(h))
    case B.Void{}:
      Empty.absurd({block_letter(B.Void{}) == Mover{} : Letter}, M.clash(h))
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}

def lands_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, -t: B.Tile, -j: Nat, -v: Stop, -x: Nat, -y: Nat, h: FromSpan(tiles, ins, outs, t, j, v, x, y)) -> M.Both(M.Yes(is_span(B.block_of(t))), M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles))))):
  (a, r) = h
  (b, r2) = r
  (c, lt) = r2
  (a, lt)

def far_lands_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +c: B.Tile, +n0: Nat, +p: P.Inlet, +ep: InAt(ins, n0, p), +b: B.Block, +k: M.Yes(is_span(b)), +eq: {far_tile(b, in_x(p), in_y(p), in_side(p)) == c : B.Tile}, +item: M.Item, +i: Nat, +ei: At(ground(tiles, ins, outs), i, c), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +t: B.Tile, +ej: At(ground(tiles, ins, outs), j, t), +ev: {at_of(v) == j : Nat}, +h: M.Yes(hopped(c, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) ->
    M.Both(M.Yes(is_span(B.block_of(t))), M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles))))):
  +qe = {Equal.sym(B.Tile, far_tile(b, in_x(p), in_y(p), in_side(p)), c, eq) : {c == far_tile(b, in_x(p), in_y(p), in_side(p)) : B.Tile}}
  lands_span(tiles, ins, outs, t, j, v, in_x(p), in_y(p), from_span(tiles, ins, outs, al, b, k, in_x(p), in_y(p), in_side(p), i, (%qe : At(ground(tiles, ins, outs), i, _)
    ei), ge, t, item, d, n, j, v, ej, ev, (%qe : M.Yes(hopped(_, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))
    h), stand_in(tiles, ins, outs, world(tiles, ins, outs, al), n0, p, ep)))

def far_suits_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +p: B.Tile, +i: Nat, +e: At(B.shift(tiles), i, p), +q: B.Tile, x: SpanIn(ins, q), +item: M.Item, +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +h: M.Yes(hopped(p, q, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) -> M.Yes(suits(block_letter(B.block_of(p)), Far{})):
  (+n0, a) = x
  (+pi, a1) = a
  (+ep, a2) = a1
  (+b, a3) = a2
  (+k, eq) = a3
  far_suits(tiles, ins, outs, w, p, i, e, n0, pi, ep, b, k, item, d, n, j, v, (%Equal.sym(B.Tile, far_tile(b, in_x(pi), in_y(pi), in_side(pi)), q, eq) : M.Yes(hopped(p, _, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))
    h))

def far_lands(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +c: B.Tile, x: SpanIn(ins, c), +item: M.Item, +i: Nat, +ei: At(ground(tiles, ins, outs), i, c), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +d: Game.Rot, +n: Nat, +j: Nat, +v: Stop, +t: B.Tile, +ej: At(ground(tiles, ins, outs), j, t), +ev: {at_of(v) == j : Nat}, +h: M.Yes(hopped(c, t, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v))) ->
    M.Both(M.Yes(is_span(B.block_of(t))), M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles))))):
  (+n0, a) = x
  (+p, a1) = a
  (+ep, a2) = a1
  (+b, a3) = a2
  (+k, eq) = a3
  far_lands_go(tiles, ins, outs, al, c, n0, p, ep, b, k, eq, item, i, ei, ge, d, n, j, v, t, ej, ev, h)

def far_first(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +p: B.Tile, +ei: At(ground(tiles, ins, outs), i, p), +j: Nat, +v: Stop, +ev: {at_of(v) == j : Nat}, +q: B.Tile, +ej: At(ground(tiles, ins, outs), j, q), +h: M.Yes(hopped(p, q, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v)), z: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)) & SpanIn(ins, p), b: Place(tiles, ins, outs, j, q)) -> M.Yes(suits(letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))):
  (+ge, x) = z
  match b:
    case Inl{+f}:
      %Equal.sym(Letter, letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), Far{}, far_letter(tiles, ins, outs, i, p, ei, ge)) : M.Yes(suits(_, letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))))
      %Equal.sym(Letter, letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), block_letter(B.block_of(q)), own_letter(tiles, ins, outs, j, q, f)) : M.Yes(suits(Far{}, _))
      %Equal.sym(Letter, block_letter(B.block_of(q)), Mover{}, span_mover(B.block_of(q), both_a(M.Yes(is_span(B.block_of(q))), M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))), far_lands(tiles, ins, outs, al, p, x, item, i, ei, ge, d, n, j, v, q, ej, ev, h)))) : M.Yes(suits(Far{}, _))
      {==}
    case Inr{z2}:
      (+gf, x2) = z2
      off(j, B.tlen(B.shift(tiles)), M.Yes(suits(letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))), both_b(M.Yes(is_span(B.block_of(q))), M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))), far_lands(tiles, ins, outs, al, p, x, item, i, ei, ge, d, n, j, v, q, ej, ev, h)), gf)


# The kinds of the two blocks of a step suit each other.
def step_suits(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +p: B.Tile, +ei: At(ground(tiles, ins, outs), i, p), +j: Nat, +v: Stop, +ev: {at_of(v) == j : Nat}, +q: B.Tile, +ej: At(ground(tiles, ins, outs), j, q), +h: M.Yes(hopped(p, q, ground(tiles, ins, outs), item, Stop{i, d, n}, j, v)), a: Place(tiles, ins, outs, i, p), b: Place(tiles, ins, outs, j, q)) -> M.Yes(suits(letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))):
  match a b:
    case Inl{+e} Inl{+f}:
      %Equal.sym(Letter, letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), block_letter(B.block_of(p)), own_letter(tiles, ins, outs, i, p, e)) : M.Yes(suits(_, letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))))
      %Equal.sym(Letter, letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), block_letter(B.block_of(q)), own_letter(tiles, ins, outs, j, q, f)) : M.Yes(suits(block_letter(B.block_of(p)), _))
      own_suits(p, q, ground(tiles, ins, outs), item, i, d, n, j, v, h)
    case Inl{+e} Inr{z}:
      (+ge, x) = z
      %Equal.sym(Letter, letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), block_letter(B.block_of(p)), own_letter(tiles, ins, outs, i, p, e)) : M.Yes(suits(_, letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))))
      %Equal.sym(Letter, letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), Far{}, far_letter(tiles, ins, outs, j, q, ej, ge)) : M.Yes(suits(block_letter(B.block_of(p)), _))
      far_suits_in(tiles, ins, outs, world(tiles, ins, outs, al), p, i, e, q, x, item, d, n, j, v, h)
    case Inr{z} b:
      far_first(tiles, ins, outs, al, item, i, d, n, p, ei, j, v, ev, q, ej, h, z, b)

def giver_alive(a: Letter, -b: Letter, +h: M.Yes(suits(a, b))) -> M.Yes(alive(a)):
  match a:
    case Mover{}:
      {==}
    case Oven{}:
      {==}
    case Far{}:
      {==}
    case Idle{}:
      h

# ---- From the found lists to lists of distinct blocks ----

def plain_no_span(+l: Game.Link, +b: B.Block, +r: Game.Rot, -q: B.Tile, eq: {B.outside(b, l, r, None{}) == q : B.Tile}, +n: {is_span(b) == False{} : Bool}) -> {is_span(B.block_of(q)) == False{} : Bool}:
  (%eq : {is_span(B.block_of(_)) == False{} : Bool}
    (%Equal.sym(B.Block, B.block_of(B.outside(b, l, r, None{})), b, outside_block(l, b, r, None{})) : {is_span(_) == False{} : Bool}
      n))

def place_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile, +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +sp: M.Yes(is_span(B.block_of(t))), x: BeltIn(ins, t) | (SpanIn(ins, t) | BeltOut(outs, ground(tiles, ins, outs), t))) -> Place(tiles, ins, outs, k, t):
  match x:
    case Inl{z}:
      (n0, z1) = z
      (+p, z2) = z1
      (ep, z3) = z2
      (+b, z4) = z3
      (+kb, eq) = z4
      Empty.absurd(Place(tiles, ins, outs, k, t), not_void(is_span(B.block_of(t)), plain_no_span(spot_out(in_x(p), in_y(p), in_side(p), G1{}), b, B.back(in_side(p)), t, eq, belt_no_span(b, kb)), sp))
    case Inr{Inl{z}}:
      Inr{(ge, z)}
    case Inr{Inr{z}}:
      (n0, z1) = z
      (+o, z2) = z1
      (eo, z3) = z2
      (eq, z4) = z3
      Empty.absurd(Place(tiles, ins, outs, k, t), not_void(is_span(B.block_of(t)), plain_no_span(spot_out(out_x(o), out_y(o), out_side(o), G1{}), B.Conveyor{}, out_side(o), t, Equal.trans(B.Tile, B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}), out_tile(o), t, Equal.sym(B.Tile, out_tile(o), B.outside(B.Conveyor{}, spot_out(out_x(o), out_y(o), out_side(o), G1{}), out_side(o), None{}), out_same(o)), eq), {==}), sp))

def place_role(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile, +sp: M.Yes(is_span(B.block_of(t))), x: Role(tiles, ins, outs, k, t)) -> Place(tiles, ins, outs, k, t):
  match x:
    case Inl{z}:
      (e, lt) = z
      Inl{e}
    case Inr{Inl{z}}:
      (lo, y) = z
      place_side(tiles, ins, outs, k, t, both_a(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), M.Yes(Nat.is_lt(k, low(tiles, ins, outs))), lo), sp, y)
    case Inr{Inr{Inl{z}}}:
      (hj, z0) = z
      (n0, z1) = z0
      (+p, z2) = z1
      (ep, z3) = z2
      (eq, z4) = z3
      Empty.absurd(Place(tiles, ins, outs, k, t), not_void(is_span(B.block_of(t)), plain_no_span(spot_out(in_x(p), in_y(p), in_side(p), gap_of(entry_in(B.shift(tiles), p))), B.Conveyor{}, B.back(in_side(p)), t, eq, {==}), sp))
    case Inr{Inr{Inr{z}}}:
      (n0, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (eo, eq) = z3
      Empty.absurd(Place(tiles, ins, outs, k, t), not_void(is_span(B.block_of(t)), plain_no_span(spot_out(out_x(o), out_y(o), out_side(o), g), B.Void{}, out_side(o), t, Equal.trans(B.Tile, B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}), void_tile(o, g), t, Equal.sym(B.Tile, void_tile(o, g), B.outside(B.Void{}, spot_out(out_x(o), out_y(o), out_side(o), g), out_side(o), None{}), void_same(o, g)), eq), {==}), sp))

def place_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +k: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), k, t), +h: M.Yes(Nat.is_lt(k, B.tlen(B.shift(tiles))) || span_at(List.get(&2, B.Tile, ground(tiles, ins, outs), k)))) -> Place(tiles, ins, outs, k, t):
  or_do(Nat.is_lt(k, B.tlen(B.shift(tiles))), span_at(List.get(&2, B.Tile, ground(tiles, ins, outs), k)), Place(tiles, ins, outs, k, t), h, +x => Inl{low_at(B.shift(tiles), k, rim_of(tiles, ins, outs), t, e, x)}, +x => place_role(tiles, ins, outs, k, t, (%e : M.Yes(span_at(_))
    x), role(tiles, ins, outs, world(tiles, ins, outs, al), k, t, e)))

# What a step of a found list gives: the hand-over, and that the giver is alive.
def Passed(+on: Bool, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +i: Nat, +j: Nat) -> Data:
  M.Both(M.Yes(hands_on(on, ts, n, item, i, j)), M.Both(M.Yes(alive(letter(i, n, ts))), M.Yes(on || alive(letter(j, n, ts)))))

def hand_step(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +p: B.Tile, +ei: At(ground(tiles, ins, outs), i, p), +j: Nat, +d2: Game.Rot, +n2: Nat, +q: B.Tile, +ej: At(ground(tiles, ins, outs), j, q), +h: M.Yes(step(ground(tiles, ins, outs), item, Stop{i, d, n}, Stop{j, d2, n2})), a: Place(tiles, ins, outs, i, p), b: Place(tiles, ins, outs, j, q)) -> M.Yes(hands(ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, i, j)):
  +hp = {step_hop(ground(tiles, ins, outs), item, Stop{i, d, n}, Stop{j, d2, n2}, p, q, ei, ej, h) : M.Yes(hopped(p, q, ground(tiles, ins, outs), item, Stop{i, d, n}, j, Stop{j, d2, n2}))}
  M.joined(joined_at(List.get(&2, B.Tile, ground(tiles, ins, outs), i), List.get(&2, B.Tile, ground(tiles, ins, outs), j), ground(tiles, ins, outs), item, i, j), suits(letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))),
    (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ground(tiles, ins, outs), i), Some{p}, ei) : M.Yes(joined_at(_, List.get(&2, B.Tile, ground(tiles, ins, outs), j), ground(tiles, ins, outs), item, i, j))
      (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ground(tiles, ins, outs), j), Some{q}, ej) : M.Yes(joined_at(Some{p}, _, ground(tiles, ins, outs), item, i, j))
        hop_joins(p, q, ground(tiles, ins, outs), item, i, d, n, j, Stop{j, d2, n2}, {==}, hp))), step_suits(tiles, ins, outs, al, item, i, d, n, p, ei, j, Stop{j, d2, n2}, {==}, q, ej, hp, a, b))

def giver_of(+ts: +List<B.Tile>, +n: Nat, +item: M.Item, +i: Nat, +j: Nat, +h: M.Yes(hands(ts, n, item, i, j))) -> M.Yes(alive(letter(i, n, ts))):
  giver_alive(letter(i, n, ts), letter(j, n, ts), M.right(joined_at(List.get(&2, B.Tile, ts, i), List.get(&2, B.Tile, ts, j), ts, item, i, j), suits(letter(i, n, ts), letter(j, n, ts)), h))

def passes(on: Bool, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +p: B.Tile, +ei: At(ground(tiles, ins, outs), i, p), +j: Nat, +d2: Game.Rot, +n2: Nat, +q: B.Tile, +ej: At(ground(tiles, ins, outs), j, q), +h: M.Yes(along(on, ground(tiles, ins, outs), item, Stop{i, d, n}, Stop{j, d2, n2})), a: Place(tiles, ins, outs, i, p), b: Place(tiles, ins, outs, j, q),
  +la: M.Yes(on || alive(letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))))) -> Passed(on, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, i, j):
  match on:
    case True{}:
      +x = {hand_step(tiles, ins, outs, al, item, i, d, n, p, ei, j, d2, n2, q, ej, h, a, b) : M.Yes(hands(ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, i, j))}
      (x, (giver_of(ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, i, j, x), {==}))
    case False{}:
      +x = {hand_step(tiles, ins, outs, al, item, j, d2, n2, q, ej, i, d, n, p, ei, h, b, a) : M.Yes(hands(ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, j, i))}
      (x, (la, giver_of(ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, j, i, x)))

# ---- The end of a list ----

def EntersBy(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop) -> Type:
  &n:Nat -> (&p:P.Inlet -> (InAt(ins, n, p) & M.Yes(let_in(find_at(ts, port_cell(in_x(p), in_y(p)), 0n), ts, B.back(in_side(p)), item, a))))

def enters_later(+p0: P.Inlet, +r: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, h: EntersBy(r, ts, item, a)) -> EntersBy(p0 <> r, ts, item, a):
  (+n, b) = h
  (+p, c) = b
  (1n+n, (p, c))

def enters_by(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +h: M.Yes(enters(ins, ts, item, a))) -> EntersBy(ins, ts, item, a):
  match ins:
    case Nil{}:
      Empty.absurd(EntersBy(Nil{}, ts, item, a), M.clash(h))
    case Con{P.Inlet{+x, +y, +s, +i, +q}, +r}:
      +l = let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a)
      or_do(M.same_item(i, item) && l, enters(r, ts, item, a), EntersBy(P.Inlet{x, y, s, i, q} <> r, ts, item, a), h, +z => (0n, (P.Inlet{x, y, s, i, q}, ({==}, M.right(M.same_item(i, item), l, z)))),
        +z => enters_later(P.Inlet{x, y, s, i, q}, r, ts, item, a, enters_by(r, ts, item, a, z)))

def LeavesBy(+outs: +List<P.Outlet>, +ts: +List<B.Tile>, +a: Stop) -> Type:
  &n:Nat -> (&o:P.Outlet -> (OutAt(outs, n, o) & M.Yes(let_out(find_at(ts, port_cell(out_x(o), out_y(o)), 0n), ts, out_side(o), a))))

def leaves_later(+p0: P.Outlet, +r: +List<P.Outlet>, +ts: +List<B.Tile>, +a: Stop, h: LeavesBy(r, ts, a)) -> LeavesBy(p0 <> r, ts, a):
  (+n, b) = h
  (+p, c) = b
  (1n+n, (p, c))

def leaves_by(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +a: Stop, +h: M.Yes(leaves(outs, ts, a))) -> LeavesBy(outs, ts, a):
  match outs:
    case Nil{}:
      Empty.absurd(LeavesBy(Nil{}, ts, a), M.clash(h))
    case Con{P.Outlet{+x, +y, +s}, +r}:
      or_do(let_out(B.find(ts, 0n, 4n+x, 4n+y), ts, s, a), leaves(r, ts, a), LeavesBy(P.Outlet{x, y, s} <> r, ts, a), h, +z => (0n, (P.Outlet{x, y, s}, ({==}, z))), +z => leaves_later(P.Outlet{x, y, s}, r, ts, a, leaves_by(r, ts, a, z)))

def port_mover(b: B.Block, +h: M.Yes(B.is_port(b))) -> {block_letter(b) == Mover{} : Letter}:
  match b:
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({Oven{} == Mover{} : Letter}, M.clash(h))
    case B.Node{}:
      Empty.absurd({Idle{} == Mover{} : Letter}, M.clash(h))

def in_at(+i: Nat, +t: B.Tile, +ts: +List<B.Tile>, +dir: Game.Rot, +item: M.Item, +a: Stop, +h: M.Yes(let_in(Some{B.Spot{i, t}}, ts, dir, item, a))) -> {at_of(a) == i : Nat}:
  stop_at(B.block_of(t), i, dir, 0n, a, M.left(same_stop(arrive(B.block_of(t), i, dir, 0n), a), is_span(B.block_of(t)) || takes(t, ts, dir, True{}, item), h))

def out_at_is(+i: Nat, +t: B.Tile, +ts: +List<B.Tile>, +dir: Game.Rot, a: Stop, +h: M.Yes(let_out(Some{B.Spot{i, t}}, ts, dir, a))) -> {at_of(a) == i : Nat}:
  match a:
    case Stop{+k, +d, n}:
      Equal.sym(Nat, i, k, nat_true(i, k, M.left(Nat.is_eq(i, k), gives(t, ts, i, d, dir, M.Silicon{}), h)))

# The block on the port cell is a mover of the print.
def port_letter(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), -b: B.Bounds, +x: Nat, +y: Nat, -s: Game.Rot, +a: Stop, P_: Port(B.shift(tiles), b, x, y, s), f: @i:Nat -> @t:B.Tile -> {find_at(ground(tiles, ins, outs), port_cell(x, y), 0n) == Some{B.Spot{i, t}} : Maybe<&2, B.Spot>} -> {at_of(a) == i : Nat}) -> {letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Mover{} : Letter}:
  (+i, h1) = P_
  (+t, h2) = h1
  (+e, h3) = h2
  (+c, h4) = h3
  (+ip, lo) = h4
  %Equal.sym(Nat, at_of(a), i, f(i)(t)(found_at(ground(tiles, ins, outs), i, t, port_cell(x, y), in_site(tiles, ins, outs, i, t, e), c, world_apart(tiles, ins, outs, w)))) : {letter(_, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Mover{} : Letter}
  Equal.trans(Letter, letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), block_letter(B.block_of(t)), Mover{}, own_letter(tiles, ins, outs, i, t, e), port_mover(B.block_of(t), ip))

def in_letter_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +a: Stop, +n: Nat, +p: P.Inlet, +e: InAt(ins, n, p), +l: M.Yes(let_in(find_at(ground(tiles, ins, outs), port_cell(in_x(p), in_y(p)), 0n), ground(tiles, ins, outs), B.back(in_side(p)), item, a))) -> {letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Mover{} : Letter}:
  port_letter(tiles, ins, outs, w, B.bounds(tiles), in_x(p), in_y(p), in_side(p), a, in_port(ins, n, tiles, B.bounds(tiles), p, e, world_ins(tiles, ins, outs, w)), +i => +t => f => in_at(i, t, ground(tiles, ins, outs), B.back(in_side(p)), item, a, (%f : M.Yes(let_in(_, ground(tiles, ins, outs), B.back(in_side(p)), item, a))
    l)))

def in_letter(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +a: Stop, h: EntersBy(ins, ground(tiles, ins, outs), item, a)) -> {letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Mover{} : Letter}:
  (+n, b) = h
  (+p, c) = b
  (+e, l) = c
  in_letter_go(tiles, ins, outs, w, item, a, n, p, e, l)

def out_letter_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +a: Stop, +n: Nat, +o: P.Outlet, +e: OutAt(outs, n, o), +l: M.Yes(let_out(find_at(ground(tiles, ins, outs), port_cell(out_x(o), out_y(o)), 0n), ground(tiles, ins, outs), out_side(o), a))) -> {letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Mover{} : Letter}:
  port_letter(tiles, ins, outs, w, B.bounds(tiles), out_x(o), out_y(o), out_side(o), a, out_port(outs, n, tiles, B.bounds(tiles), o, e, world_outs(tiles, ins, outs, w)), +i => +t => f => out_at_is(i, t, ground(tiles, ins, outs), out_side(o), a, (%f : M.Yes(let_out(_, ground(tiles, ins, outs), out_side(o), a))
    l)))

def out_letter(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +a: Stop, h: LeavesBy(outs, ground(tiles, ins, outs), a)) -> {letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Mover{} : Letter}:
  (+n, b) = h
  (+o, c) = b
  (+e, l) = c
  out_letter_go(tiles, ins, outs, w, a, n, o, e, l)

def in_here_of(m: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, +item: M.Item, +a: Stop, +h: M.Yes(let_in(m, ts, dir, item, a))) -> M.Yes(in_here(m, ts, dir, item, at_of(a))):
  match m:
    case None{}:
      h
    case Some{B.Spot{+i, +t}}:
      M.joined(Nat.is_eq(i, at_of(a)), is_span(B.block_of(t)) || takes(t, ts, dir, True{}, item), (%Equal.sym(Nat, at_of(a), i, in_at(i, t, ts, dir, item, a, h)) : M.Yes(Nat.is_eq(i, _))
        nat_same(i)), M.right(same_stop(arrive(B.block_of(t), i, dir, 0n), a), is_span(B.block_of(t)) || takes(t, ts, dir, True{}, item), h))

def in_block_of(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +h: M.Yes(enters(ins, ts, item, a))) -> M.Yes(in_block_at(ins, ts, item, at_of(a))):
  match ins:
    case Nil{}:
      h
    case Con{P.Inlet{+x, +y, +s, +i, q}, +r}:
      +si = M.same_item(i, item)
      +l = let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a)
      +k = in_here(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, at_of(a))
      or_do(si && l, enters(r, ts, item, a), M.Yes((si && k) || in_block_at(r, ts, item, at_of(a))), h, +z => or_l(si && k, in_block_at(r, ts, item, at_of(a)), M.joined(si, k, M.left(si, l, z), in_here_of(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a, M.right(si, l, z)))),
        +z => or_r(si && k, in_block_at(r, ts, item, at_of(a)), in_block_of(r, ts, item, a, z)))

def out_here_of(m: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, a: Stop, +h: M.Yes(let_out(m, ts, dir, a))) -> M.Yes(out_here(m, ts, dir, at_of(a))):
  match m a:
    case None{} a:
      h
    case Some{B.Spot{+i, +t}} Stop{+k, +d, n}:
      +g = gives(t, ts, i, d, dir, M.Silicon{})
      M.joined(Nat.is_eq(i, k), gives_some(t, ts, i, dir, M.Silicon{}), M.left(Nat.is_eq(i, k), g, h), some_dir(d, t, ts, i, dir, M.Silicon{}, M.right(Nat.is_eq(i, k), g, h)))

def out_block_of(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +a: Stop, +h: M.Yes(leaves(outs, ts, a))) -> M.Yes(out_block_at(outs, ts, at_of(a))):
  match outs:
    case Nil{}:
      h
    case Con{P.Outlet{+x, +y, +s}, +r}:
      +l = let_out(B.find(ts, 0n, 4n+x, 4n+y), ts, s, a)
      +k = out_here(B.find(ts, 0n, 4n+x, 4n+y), ts, s, at_of(a))
      or_do(l, leaves(r, ts, a), M.Yes(k || out_block_at(r, ts, at_of(a))), h, +z => or_l(k, out_block_at(r, ts, at_of(a)), out_here_of(B.find(ts, 0n, 4n+x, 4n+y), ts, s, a, z)), +z => or_r(k, out_block_at(r, ts, at_of(a)), out_block_of(r, ts, a, z)))

def good_end(on: Bool, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: World(tiles, ins, outs), +item: M.Item, +a: Stop, +g: M.Yes(gone(Some{a}, on, ins, outs, ground(tiles, ins, outs), item))) -> M.Yes(port_here(on, ins, outs, ground(tiles, ins, outs), item, at_of(a)) && is_mover(letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))):
  match on:
    case True{}:
      M.joined(out_block_at(outs, ground(tiles, ins, outs), at_of(a)), is_mover(letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs))), out_block_of(outs, ground(tiles, ins, outs), a, g), (%Equal.sym(Letter, letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), Mover{}, out_letter(tiles, ins, outs, w, a, leaves_by(outs, ground(tiles, ins, outs), a, g))) : M.Yes(is_mover(_))
        {==}))
    case False{}:
      M.joined(in_block_at(ins, ground(tiles, ins, outs), item, at_of(a)), is_mover(letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs))), in_block_of(ins, ground(tiles, ins, outs), item, a, g), (%Equal.sym(Letter, letter(at_of(a), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), Mover{}, in_letter(tiles, ins, outs, w, item, a, enters_by(ins, ground(tiles, ins, outs), item, a, g))) : M.Yes(is_mover(_))
        {==}))

def other_carries(on: Bool, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop, +h: M.Yes(along(on, ts, item, a, b))) -> M.Yes(carries(ts, item, b)):
  match on:
    case True{}:
      step_into(ts, item, a, b, h)
    case False{}:
      step_from(ts, item, b, a, h)

def good_pass(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +i: Nat, +j: Nat, p: Passed(on, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, i, j), f: M.Yes(on || alive(letter(j, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))) -> Good(tiles, ins, outs, on, item, j)) -> Good(tiles, ins, outs, on, item, i):
  (x, r) = p
  (y, z) = r
  good_cons(tiles, ins, outs, on, item, i, j, x, y, f(z))

# A found list, without its repeats.
def good_of(ys: +List<Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +on: Bool, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +la: M.Yes(on || alive(letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))), +h: M.Yes(route(Stop{i, d, n} <> ys, on, ground(tiles, ins, outs), item)), +s: M.Yes(stays(Stop{i, d, n} <> ys, ground(tiles, ins, outs), B.tlen(B.shift(tiles)))),
  +g: M.Yes(gone(last(Stop{i, d, n} <> ys), on, ins, outs, ground(tiles, ins, outs), item))) -> Good(tiles, ins, outs, on, item, i):
  match ys:
    case Nil{}:
      (Nil{}, good_end(on, tiles, ins, outs, world(tiles, ins, outs, al), item, Stop{i, d, n}, g))
    case Con{Stop{+j, +d2, +n2}, +r}:
      +a = {Stop{i, d, n} : Stop}
      +b = {Stop{j, d2, n2} : Stop}
      +st = {M.left(along(on, ground(tiles, ins, outs), item, a, b), route(b <> r, on, ground(tiles, ins, outs), item), h) : M.Yes(along(on, ground(tiles, ins, outs), item, a, b))}
      +rs = {M.right(along(on, ground(tiles, ins, outs), item, a, b), route(b <> r, on, ground(tiles, ins, outs), item), h) : M.Yes(route(b <> r, on, ground(tiles, ins, outs), item))}
      +sa = Nat.is_lt(i, B.tlen(B.shift(tiles))) || span_at(List.get(&2, B.Tile, ground(tiles, ins, outs), i))
      +sr = {M.right(sa, stays(b <> r, ground(tiles, ins, outs), B.tlen(B.shift(tiles))), s) : M.Yes(stays(b <> r, ground(tiles, ins, outs), B.tlen(B.shift(tiles))))}
      tile_do(List.get(&2, B.Tile, ground(tiles, ins, outs), j), ground(tiles, ins, outs), j, item, {==}, other_carries(on, ground(tiles, ins, outs), item, a, b, st), Good(tiles, ins, outs, on, item, i), +q => +eq => good_pass(tiles, ins, outs, on, item, i, j, passes(on, tiles, ins, outs, al, item, i, d, n, t, e, j, d2, n2, q, eq, st, place_of(tiles, ins, outs, al, i, t, e, M.left(sa, stays(b <> r, ground(tiles, ins, outs), B.tlen(B.shift(tiles))), s)),
        place_of(tiles, ins, outs, al, j, q, eq, M.left(Nat.is_lt(j, B.tlen(B.shift(tiles))) || span_at(List.get(&2, B.Tile, ground(tiles, ins, outs), j)), stays(r, ground(tiles, ins, outs), B.tlen(B.shift(tiles))), sr)), la), +lb => good_of(r, tiles, ins, outs, al, on, item, j, d2, n2, q, eq, lb, rs, sr, g)))

def good_found(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +on: Bool, +item: M.Item, +i: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +la: M.Yes(on || alive(letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)))), f: Found(tiles, ins, outs, on, item, body(i))) -> Good(tiles, ins, outs, on, item, i):
  (+ys, z) = f
  (+rs, g) = z
  good_of(ys, tiles, ins, outs, al, on, item, i, Game.East{}, 0n, t, e, la, M.left(route(body(i) <> ys, on, ground(tiles, ins, outs), item), stays(body(i) <> ys, ground(tiles, ins, outs), B.tlen(B.shift(tiles))), rs), M.right(route(body(i) <> ys, on, ground(tiles, ins, outs), item), stays(body(i) <> ys, ground(tiles, ins, outs), B.tlen(B.shift(tiles))), rs), g)

def Goods(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat) -> Type:
  Good(tiles, ins, outs, False{}, M.Coal{}, i) & (Good(tiles, ins, outs, False{}, M.Sand{}, i) & Good(tiles, ins, outs, True{}, M.Silicon{}, i))

def oven_alive(b: B.Block, +h: M.Yes(is_oven_block(b))) -> M.Yes(alive(block_letter(b))):
  match b:
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      {==}
    case B.Node{}:
      h

def oven_letter(b: B.Block, +h: M.Yes(is_oven_block(b))) -> {block_letter(b) == Oven{} : Letter}:
  match b:
    case B.Node{}:
      Empty.absurd({block_letter(B.Node{}) == Oven{} : Letter}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({block_letter(B.Conveyor{}) == Oven{} : Letter}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({block_letter(B.Titanium{}) == Oven{} : Letter}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({block_letter(B.Armored{}) == Oven{} : Letter}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({block_letter(B.Plastanium{}) == Oven{} : Letter}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({block_letter(B.Junction{}) == Oven{} : Letter}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({block_letter(B.Bridge{}) == Oven{} : Letter}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({block_letter(B.Phase{}) == Oven{} : Letter}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({block_letter(B.Sorter{}) == Oven{} : Letter}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({block_letter(B.Inverted{}) == Oven{} : Letter}, M.clash(h))
    case B.Router{}:
      Empty.absurd({block_letter(B.Router{}) == Oven{} : Letter}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({block_letter(B.Distributor{}) == Oven{} : Letter}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({block_letter(B.Overflow{}) == Oven{} : Letter}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({block_letter(B.Underflow{}) == Oven{} : Letter}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({block_letter(B.Unloader{}) == Oven{} : Letter}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({block_letter(B.Driver{}) == Oven{} : Letter}, M.clash(h))
    case B.Void{}:
      Empty.absurd({block_letter(B.Void{}) == Oven{} : Letter}, M.clash(h))
    case B.Smelter{}:
      {==}

def goods_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: All(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: At(B.shift(tiles), i, t), +ov: M.Yes(is_oven_block(B.block_of(t))), f: Founds(tiles, ins, outs, i)) -> Goods(tiles, ins, outs, i):
  (a, r) = f
  (b, c) = r
  +eg = {in_site(tiles, ins, outs, i, t, e) : At(ground(tiles, ins, outs), i, t)}
  +la = {(%Equal.sym(Letter, letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), block_letter(B.block_of(t)), own_letter(tiles, ins, outs, i, t, e)) : M.Yes(alive(_))
    oven_alive(B.block_of(t), ov)) : M.Yes(alive(letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs))))}
  (good_found(tiles, ins, outs, al, False{}, M.Coal{}, i, t, eg, la, a), (good_found(tiles, ins, outs, al, False{}, M.Sand{}, i, t, eg, la, b), good_found(tiles, ins, outs, al, True{}, M.Silicon{}, i, t, eg, {==}, c)))

# ---- At most so many movers ----

def tally(ks: +List<Nat>, +n: Nat, +ts: +List<B.Tile>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, r}:
      Nat.add(M.ones(is_mover(letter(k, n, ts))), tally(r, n, ts))

def below(ks: +List<Nat>, +m: Nat, +n: Nat, +ts: +List<B.Tile>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{+k, r}:
      Nat.add(M.ones(Nat.is_lt(k, m) && is_mover(letter(k, n, ts))), below(r, m, n, ts))

def movers_to(m: Nat, +n: Nat, +ts: +List<B.Tile>) -> Nat:
  match m:
    case 0n:
      0n
    case 1n++k:
      Nat.add(M.ones(is_mover(letter(k, n, ts))), movers_to(k, n, ts))

# How many of the print's blocks are neither smelter nor node.
def movers(+d: B.Design) -> Nat:
  movers_to(own(d), own(d), places(d))

def apart_all(ks: +List<Nat>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+k, +r}:
      Bool.not(among(r, k)) && apart_all(r)

def good_apart(ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good(ks, on, ins, outs, ts, n, item))) -> M.Yes(apart_all(ks)):
  match ks:
    case Nil{}:
      {==}
    case Con{+a, r}:
      match r:
        case Nil{}:
          {==}
        case Con{+b, +s}:
          +x = hands_on(on, ts, n, item, a, b) && alive(letter(a, n, ts))
          +y = {M.right(x, Bool.not(among(b <> s, a)) && good(b <> s, on, ins, outs, ts, n, item), h) : M.Yes(Bool.not(among(b <> s, a)) && good(b <> s, on, ins, outs, ts, n, item))}
          M.joined(Bool.not(among(b <> s, a)), apart_all(b <> s), M.left(Bool.not(among(b <> s, a)), good(b <> s, on, ins, outs, ts, n, item), y), good_apart(b <> s, on, ins, outs, ts, n, item, M.right(Bool.not(among(b <> s, a)), good(b <> s, on, ins, outs, ts, n, item), y)))

def lt_nothing(k: Nat) -> {Nat.is_lt(k, 0n) == False{} : Bool}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

def lt_other(k: Nat, m: Nat, +h: M.Yes(Bool.not(Nat.is_eq(k, m)))) -> {Nat.is_lt(k, 1n+m) == Nat.is_lt(k, m) : Bool}:
  match k m:
    case 0n 0n:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case 0n 1n+m:
      {==}
    case 1n++k 0n:
      lt_nothing(k)
    case 1n+k 1n+m:
      lt_other(k, m, h)

def below_none(ks: +List<Nat>, +m: Nat, +n: Nat, +ts: +List<B.Tile>, +h: M.Yes(Bool.not(among(ks, m)))) -> {below(ks, 1n+m, n, ts) == below(ks, m, n, ts) : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      +q = M.ones(Nat.is_lt(k, m) && is_mover(letter(k, n, ts)))
      %Equal.sym(Bool, Nat.is_lt(k, 1n+m), Nat.is_lt(k, m), lt_other(k, m, not_l(Nat.is_eq(k, m), among(r, m), h))) : {Nat.add(M.ones(_ && is_mover(letter(k, n, ts))), below(r, 1n+m, n, ts)) == Nat.add(q, below(r, m, n, ts)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(q, z), below(r, 1n+m, n, ts), below(r, m, n, ts), below_none(r, m, n, ts, not_r(Nat.is_eq(k, m), among(r, m), h)))

def ones_and(a: Bool, +b: Bool) -> M.Yes(Nat.is_le(M.ones(a && b), M.ones(b))):
  match a:
    case True{}:
      A.le_refl(M.ones(b))
    case False{}:
      A.zero_le(M.ones(b))

def below_head(+k: Nat, +r: +List<Nat>, +m: Nat, +n: Nat, +ts: +List<B.Tile>, x: M.Yes(Nat.is_eq(k, m)) | {Nat.is_eq(k, m) == False{} : Bool}, +h: M.Yes(Bool.not(among(r, k))), +ih: M.Yes(Nat.is_le(below(r, 1n+m, n, ts), Nat.add(M.ones(is_mover(letter(m, n, ts))), below(r, m, n, ts))))) ->
    M.Yes(Nat.is_le(below(k <> r, 1n+m, n, ts), Nat.add(M.ones(is_mover(letter(m, n, ts))), below(k <> r, m, n, ts)))):
  match x:
    case Inl{e}:
      %nat_true(k, m, e) : M.Yes(Nat.is_le(below(k <> r, 1n+_, n, ts), Nat.add(M.ones(is_mover(letter(_, n, ts))), below(k <> r, _, n, ts))))
      +a = M.ones(Nat.is_lt(k, 1n+k) && is_mover(letter(k, n, ts)))
      +b = M.ones(is_mover(letter(k, n, ts)))
      +c = M.ones(Nat.is_lt(k, k) && is_mover(letter(k, n, ts)))
      %Equal.sym(Nat, below(r, 1n+k, n, ts), below(r, k, n, ts), below_none(r, k, n, ts, h)) : M.Yes(Nat.is_le(Nat.add(a, _), Nat.add(b, Nat.add(c, below(r, k, n, ts)))))
      A.add_le_add(a, b, below(r, k, n, ts), Nat.add(c, below(r, k, n, ts)), ones_and(Nat.is_lt(k, 1n+k), is_mover(letter(k, n, ts))), A.le_add_l(c, below(r, k, n, ts)))
    case Inr{e}:
      +v = is_mover(letter(k, n, ts))
      +a = M.ones(Nat.is_lt(k, m) && v)
      +b = M.ones(is_mover(letter(m, n, ts)))
      %Equal.sym(Bool, Nat.is_lt(k, 1n+m), Nat.is_lt(k, m), lt_other(k, m, (%Equal.sym(Bool, Nat.is_eq(k, m), False{}, e) : M.Yes(Bool.not(_))
        {==}))) : M.Yes(Nat.is_le(Nat.add(M.ones(_ && v), below(r, 1n+m, n, ts)), Nat.add(b, Nat.add(a, below(r, m, n, ts)))))
      %A.add_left_comm(a, b, below(r, m, n, ts)) : M.Yes(Nat.is_le(Nat.add(a, below(r, 1n+m, n, ts)), _))
      A.add_le_add_l(a, below(r, 1n+m, n, ts), Nat.add(b, below(r, m, n, ts)), ih)

def below_step(ks: +List<Nat>, +m: Nat, +n: Nat, +ts: +List<B.Tile>, +h: M.Yes(apart_all(ks))) -> M.Yes(Nat.is_le(below(ks, 1n+m, n, ts), Nat.add(M.ones(is_mover(letter(m, n, ts))), below(ks, m, n, ts)))):
  match ks:
    case Nil{}:
      A.zero_le(Nat.add(M.ones(is_mover(letter(m, n, ts))), 0n))
    case Con{+k, +r}:
      below_head(k, r, m, n, ts, bool_or(Nat.is_eq(k, m)), M.left(Bool.not(among(r, k)), apart_all(r), h), below_step(r, m, n, ts, M.right(Bool.not(among(r, k)), apart_all(r), h)))

def below_zero_go(+k: Nat, +r: +List<Nat>, +n: Nat, +ts: +List<B.Tile>, +h: {below(r, 0n, n, ts) == 0n : Nat}) -> {below(k <> r, 0n, n, ts) == 0n : Nat}:
  %Equal.sym(Bool, Nat.is_lt(k, 0n), False{}, lt_nothing(k)) : {Nat.add(M.ones(_ && is_mover(letter(k, n, ts))), below(r, 0n, n, ts)) == 0n : Nat}
  h

def below_zero(ks: +List<Nat>, +n: Nat, +ts: +List<B.Tile>) -> {below(ks, 0n, n, ts) == 0n : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      below_zero_go(k, r, n, ts, below_zero(r, n, ts))

def below_all(m: Nat, +ks: +List<Nat>, +n: Nat, +ts: +List<B.Tile>, +h: M.Yes(apart_all(ks))) -> M.Yes(Nat.is_le(below(ks, m, n, ts), movers_to(m, n, ts))):
  match m:
    case 0n:
      %Equal.sym(Nat, below(ks, 0n, n, ts), 0n, below_zero(ks, n, ts)) : M.Yes(Nat.is_le(_, 0n))
      {==}
    case 1n++k:
      +o = M.ones(is_mover(letter(k, n, ts)))
      A.le_trans(below(ks, 1n+k, n, ts), Nat.add(o, below(ks, k, n, ts)), Nat.add(o, movers_to(k, n, ts)), below_step(ks, k, n, ts, h), A.add_le_add_l(o, below(ks, k, n, ts), movers_to(k, n, ts), below_all(k, ks, n, ts, h)))

def mover_own(b: Bool, m: Maybe<&2, B.Tile>) -> {M.ones(is_mover(letter_in(b, m))) == M.ones(b && is_mover(letter_in(b, m))) : Nat}:
  match b m:
    case True{} m:
      {==}
    case False{} Some{t}:
      {==}
    case False{} None{}:
      {==}

def tally_below(ks: +List<Nat>, +n: Nat, +ts: +List<B.Tile>) -> {tally(ks, n, ts) == below(ks, n, n, ts) : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      +a = M.ones(is_mover(letter(k, n, ts)))
      %mover_own(Nat.is_lt(k, n), List.get(&2, B.Tile, ts, k)) : {Nat.add(a, tally(r, n, ts)) == Nat.add(_, below(r, n, n, ts)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(a, z), tally(r, n, ts), below(r, n, n, ts), tally_below(r, n, ts))

# A good list has at most as many movers as the print.
def good_tally(+ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good(ks, on, ins, outs, ts, n, item))) -> M.Yes(Nat.is_le(tally(ks, n, ts), movers_to(n, n, ts))):
  %Equal.sym(Nat, tally(ks, n, ts), below(ks, n, n, ts), tally_below(ks, n, ts)) : M.Yes(Nat.is_le(_, movers_to(n, n, ts)))
  below_all(n, ks, n, ts, good_apart(ks, on, ins, outs, ts, n, item, h))

# ---- The shapes ----

# The kinds of the blocks of a list.
def word(ks: +List<Nat>, +n: Nat, +ts: +List<B.Tile>) -> +List<Letter>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      letter(k, n, ts) <> word(r, n, ts)

# Of two blocks in a row at least one is a mover; the last is a mover.
def wordy(ls: +List<Letter>) -> Bool:
  match ls:
    case Nil{}:
      False{}
    case Con{+a, r}:
      match r:
        case Nil{}:
          is_mover(a)
        case Con{+b, s}:
          (alive(a) && (is_mover(a) || is_mover(b))) && wordy(b <> s)

def moving(ls: +List<Letter>) -> Nat:
  match ls:
    case Nil{}:
      0n
    case Con{a, r}:
      Nat.add(M.ones(is_mover(a)), moving(r))

def same_letter(a: Letter, b: Letter) -> Bool:
  match a b:
    case Mover{} Mover{}:
      True{}
    case Oven{} Oven{}:
      True{}
    case Far{} Far{}:
      True{}
    case Idle{} Idle{}:
      True{}
    case _ _:
      False{}

def same_word(a: +List<Letter>, b: +List<Letter>) -> Bool:
  match a b:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{y, s}:
      same_letter(x, y) && same_word(r, s)
    case _ _:
      False{}

def one_of(+a: +List<Letter>, bs: +List<+List<Letter>>) -> Bool:
  match bs:
    case Nil{}:
      False{}
    case Con{b, r}:
      same_word(a, b) || one_of(a, r)

# With at most three movers, what follows the smelter on a list: the thirteen shapes.
def shapes() -> +List<+List<Letter>>:
  (Mover{} <> Nil{}) <> ((Mover{} <> (Mover{} <> Nil{})) <> ((Mover{} <> (Oven{} <> (Mover{} <> Nil{}))) <> ((Mover{} <> (Far{} <> (Mover{} <> Nil{}))) <> ((Mover{} <> (Mover{} <> (Mover{} <> Nil{}))) <> ((Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> Nil{})))) <> ((Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> Nil{})))) <> ((Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> Nil{})))) <> ((Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> Nil{}))))) <> ((Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> Nil{}))))) <> ((Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> Nil{})))) <> ((Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> Nil{}))))) <> ((Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> Nil{}))))) <> Nil{}))))))))))))

def shaped(ls: +List<Letter>, +h: M.Yes(wordy(Oven{} <> ls)), +t: M.Yes(Nat.is_le(moving(ls), 3n))) -> M.Yes(one_of(ls, shapes())):
  match ls:
    case Nil{}:
      Empty.absurd(M.Yes(one_of(Nil{}, shapes())), M.clash(h))
    case Con{a0, r0}:
      match a0:
        case Mover{}:
          match r0:
            case Nil{}:
              {==}
            case Con{a1, r1}:
              match a1:
                case Mover{}:
                  match r1:
                    case Nil{}:
                      {==}
                    case Con{a2, r2}:
                      match a2:
                        case Mover{}:
                          match r2:
                            case Nil{}:
                              {==}
                            case Con{a3, r3}:
                              match a3:
                                case Mover{}:
                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Mover{} <> r3))), shapes())), M.clash(t))
                                case Oven{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Oven{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> r4)))), shapes())), M.clash(t))
                                        case Oven{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Oven{} <> r4)))), shapes())), M.clash(h))
                                        case Far{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Far{} <> r4)))), shapes())), M.clash(h))
                                        case Idle{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Idle{} <> r4)))), shapes())), M.clash(h))
                                case Far{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Far{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> r4)))), shapes())), M.clash(t))
                                        case Oven{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Far{} <> (Oven{} <> r4)))), shapes())), M.clash(h))
                                        case Far{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Far{} <> (Far{} <> r4)))), shapes())), M.clash(h))
                                        case Idle{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Far{} <> (Idle{} <> r4)))), shapes())), M.clash(h))
                                case Idle{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Idle{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{b, s}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Mover{} <> (Idle{} <> (b <> s)))), shapes())), M.clash(h))
                        case Oven{}:
                          match r2:
                            case Nil{}:
                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> Nil{})), shapes())), M.clash(h))
                            case Con{a3, r3}:
                              match a3:
                                case Mover{}:
                                  match r3:
                                    case Nil{}:
                                      {==}
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> r4)))), shapes())), M.clash(t))
                                        case Oven{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Oven{} <> r5))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Far{} <> r5))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Idle{} <> r5))))), shapes())), M.clash(h))
                                        case Far{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Oven{} <> r5))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Far{} <> r5))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Idle{} <> r5))))), shapes())), M.clash(h))
                                        case Idle{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Idle{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{b, s}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Idle{} <> (b <> s))))), shapes())), M.clash(h))
                                case Oven{}:
                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Oven{} <> r3))), shapes())), M.clash(h))
                                case Far{}:
                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Far{} <> r3))), shapes())), M.clash(h))
                                case Idle{}:
                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Oven{} <> (Idle{} <> r3))), shapes())), M.clash(h))
                        case Far{}:
                          match r2:
                            case Nil{}:
                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> Nil{})), shapes())), M.clash(h))
                            case Con{a3, r3}:
                              match a3:
                                case Mover{}:
                                  match r3:
                                    case Nil{}:
                                      {==}
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> r4)))), shapes())), M.clash(t))
                                        case Oven{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Oven{} <> r5))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Far{} <> r5))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Idle{} <> r5))))), shapes())), M.clash(h))
                                        case Far{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Oven{} <> r5))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Far{} <> r5))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Idle{} <> r5))))), shapes())), M.clash(h))
                                        case Idle{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Idle{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{b, s}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> (Idle{} <> (b <> s))))), shapes())), M.clash(h))
                                case Oven{}:
                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Oven{} <> r3))), shapes())), M.clash(h))
                                case Far{}:
                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Far{} <> r3))), shapes())), M.clash(h))
                                case Idle{}:
                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Far{} <> (Idle{} <> r3))), shapes())), M.clash(h))
                        case Idle{}:
                          match r2:
                            case Nil{}:
                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Idle{} <> Nil{})), shapes())), M.clash(h))
                            case Con{b, s}:
                              Empty.absurd(M.Yes(one_of(Mover{} <> (Mover{} <> (Idle{} <> (b <> s))), shapes())), M.clash(h))
                case Oven{}:
                  match r1:
                    case Nil{}:
                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> Nil{}), shapes())), M.clash(h))
                    case Con{a2, r2}:
                      match a2:
                        case Mover{}:
                          match r2:
                            case Nil{}:
                              {==}
                            case Con{a3, r3}:
                              match a3:
                                case Mover{}:
                                  match r3:
                                    case Nil{}:
                                      {==}
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Mover{} <> r4)))), shapes())), M.clash(t))
                                        case Oven{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Oven{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Oven{} <> r5))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Far{} <> r5))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Idle{} <> r5))))), shapes())), M.clash(h))
                                        case Far{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Far{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Far{} <> (Oven{} <> r5))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Far{} <> (Far{} <> r5))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Far{} <> (Idle{} <> r5))))), shapes())), M.clash(h))
                                        case Idle{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Idle{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{b, s}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> (Idle{} <> (b <> s))))), shapes())), M.clash(h))
                                case Oven{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          match r4:
                                            case Nil{}:
                                              {==}
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{a6, r6}:
                                                      match a6:
                                                        case Mover{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> r6)))))), shapes())), M.clash(t))
                                                        case Oven{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Oven{} <> r6)))))), shapes())), M.clash(h))
                                                        case Far{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Far{} <> r6)))))), shapes())), M.clash(h))
                                                        case Idle{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Idle{} <> r6)))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{a6, r6}:
                                                      match a6:
                                                        case Mover{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> r6)))))), shapes())), M.clash(t))
                                                        case Oven{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Oven{} <> r6)))))), shapes())), M.clash(h))
                                                        case Far{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Far{} <> r6)))))), shapes())), M.clash(h))
                                                        case Idle{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Idle{} <> r6)))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Idle{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{b, s}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Idle{} <> (b <> s)))))), shapes())), M.clash(h))
                                        case Oven{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Oven{} <> r4)))), shapes())), M.clash(h))
                                        case Far{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Far{} <> r4)))), shapes())), M.clash(h))
                                        case Idle{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Idle{} <> r4)))), shapes())), M.clash(h))
                                case Far{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          match r4:
                                            case Nil{}:
                                              {==}
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{a6, r6}:
                                                      match a6:
                                                        case Mover{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> r6)))))), shapes())), M.clash(t))
                                                        case Oven{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Oven{} <> r6)))))), shapes())), M.clash(h))
                                                        case Far{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Far{} <> r6)))))), shapes())), M.clash(h))
                                                        case Idle{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Idle{} <> r6)))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{a6, r6}:
                                                      match a6:
                                                        case Mover{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> r6)))))), shapes())), M.clash(t))
                                                        case Oven{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Oven{} <> r6)))))), shapes())), M.clash(h))
                                                        case Far{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Far{} <> r6)))))), shapes())), M.clash(h))
                                                        case Idle{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Idle{} <> r6)))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Idle{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{b, s}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> (Idle{} <> (b <> s)))))), shapes())), M.clash(h))
                                        case Oven{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Oven{} <> r4)))), shapes())), M.clash(h))
                                        case Far{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Far{} <> r4)))), shapes())), M.clash(h))
                                        case Idle{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Idle{} <> r4)))), shapes())), M.clash(h))
                                case Idle{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Idle{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{b, s}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Mover{} <> (Idle{} <> (b <> s)))), shapes())), M.clash(h))
                        case Oven{}:
                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Oven{} <> r2)), shapes())), M.clash(h))
                        case Far{}:
                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Far{} <> r2)), shapes())), M.clash(h))
                        case Idle{}:
                          Empty.absurd(M.Yes(one_of(Mover{} <> (Oven{} <> (Idle{} <> r2)), shapes())), M.clash(h))
                case Far{}:
                  match r1:
                    case Nil{}:
                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> Nil{}), shapes())), M.clash(h))
                    case Con{a2, r2}:
                      match a2:
                        case Mover{}:
                          match r2:
                            case Nil{}:
                              {==}
                            case Con{a3, r3}:
                              match a3:
                                case Mover{}:
                                  match r3:
                                    case Nil{}:
                                      {==}
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Mover{} <> r4)))), shapes())), M.clash(t))
                                        case Oven{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Oven{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Oven{} <> r5))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Far{} <> r5))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Oven{} <> (Idle{} <> r5))))), shapes())), M.clash(h))
                                        case Far{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Far{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Far{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Far{} <> (Oven{} <> r5))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Far{} <> (Far{} <> r5))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Far{} <> (Idle{} <> r5))))), shapes())), M.clash(h))
                                        case Idle{}:
                                          match r4:
                                            case Nil{}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Idle{} <> Nil{})))), shapes())), M.clash(h))
                                            case Con{b, s}:
                                              Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> (Idle{} <> (b <> s))))), shapes())), M.clash(h))
                                case Oven{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          match r4:
                                            case Nil{}:
                                              {==}
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{a6, r6}:
                                                      match a6:
                                                        case Mover{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Mover{} <> r6)))))), shapes())), M.clash(t))
                                                        case Oven{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Oven{} <> r6)))))), shapes())), M.clash(h))
                                                        case Far{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Far{} <> r6)))))), shapes())), M.clash(h))
                                                        case Idle{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Oven{} <> (Idle{} <> r6)))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{a6, r6}:
                                                      match a6:
                                                        case Mover{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Mover{} <> r6)))))), shapes())), M.clash(t))
                                                        case Oven{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Oven{} <> r6)))))), shapes())), M.clash(h))
                                                        case Far{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Far{} <> r6)))))), shapes())), M.clash(h))
                                                        case Idle{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Far{} <> (Idle{} <> r6)))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Idle{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{b, s}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> (Idle{} <> (b <> s)))))), shapes())), M.clash(h))
                                        case Oven{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Oven{} <> r4)))), shapes())), M.clash(h))
                                        case Far{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Far{} <> r4)))), shapes())), M.clash(h))
                                        case Idle{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Idle{} <> r4)))), shapes())), M.clash(h))
                                case Far{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{a4, r4}:
                                      match a4:
                                        case Mover{}:
                                          match r4:
                                            case Nil{}:
                                              {==}
                                            case Con{a5, r5}:
                                              match a5:
                                                case Mover{}:
                                                  Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Mover{} <> r5))))), shapes())), M.clash(t))
                                                case Oven{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{a6, r6}:
                                                      match a6:
                                                        case Mover{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Mover{} <> r6)))))), shapes())), M.clash(t))
                                                        case Oven{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Oven{} <> r6)))))), shapes())), M.clash(h))
                                                        case Far{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Far{} <> r6)))))), shapes())), M.clash(h))
                                                        case Idle{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Oven{} <> (Idle{} <> r6)))))), shapes())), M.clash(h))
                                                case Far{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{a6, r6}:
                                                      match a6:
                                                        case Mover{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> r6)))))), shapes())), M.clash(t))
                                                        case Oven{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Oven{} <> r6)))))), shapes())), M.clash(h))
                                                        case Far{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Far{} <> r6)))))), shapes())), M.clash(h))
                                                        case Idle{}:
                                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Idle{} <> r6)))))), shapes())), M.clash(h))
                                                case Idle{}:
                                                  match r5:
                                                    case Nil{}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Idle{} <> Nil{}))))), shapes())), M.clash(h))
                                                    case Con{b, s}:
                                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Mover{} <> (Idle{} <> (b <> s)))))), shapes())), M.clash(h))
                                        case Oven{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Oven{} <> r4)))), shapes())), M.clash(h))
                                        case Far{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Far{} <> r4)))), shapes())), M.clash(h))
                                        case Idle{}:
                                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Far{} <> (Idle{} <> r4)))), shapes())), M.clash(h))
                                case Idle{}:
                                  match r3:
                                    case Nil{}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Idle{} <> Nil{}))), shapes())), M.clash(h))
                                    case Con{b, s}:
                                      Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Mover{} <> (Idle{} <> (b <> s)))), shapes())), M.clash(h))
                        case Oven{}:
                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Oven{} <> r2)), shapes())), M.clash(h))
                        case Far{}:
                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Far{} <> r2)), shapes())), M.clash(h))
                        case Idle{}:
                          Empty.absurd(M.Yes(one_of(Mover{} <> (Far{} <> (Idle{} <> r2)), shapes())), M.clash(h))
                case Idle{}:
                  match r1:
                    case Nil{}:
                      Empty.absurd(M.Yes(one_of(Mover{} <> (Idle{} <> Nil{}), shapes())), M.clash(h))
                    case Con{b, s}:
                      Empty.absurd(M.Yes(one_of(Mover{} <> (Idle{} <> (b <> s)), shapes())), M.clash(h))
        case Oven{}:
          Empty.absurd(M.Yes(one_of(Oven{} <> r0, shapes())), M.clash(h))
        case Far{}:
          Empty.absurd(M.Yes(one_of(Far{} <> r0, shapes())), M.clash(h))
        case Idle{}:
          Empty.absurd(M.Yes(one_of(Idle{} <> r0, shapes())), M.clash(h))

def suits_mover(a: Letter, b: Letter, +h: M.Yes(suits(a, b)), +l: M.Yes(alive(b))) -> M.Yes(is_mover(a) || is_mover(b)):
  match a b:
    case Mover{} Mover{}:
      {==}
    case Mover{} Oven{}:
      {==}
    case Mover{} Far{}:
      {==}
    case Mover{} Idle{}:
      {==}
    case Oven{} Mover{}:
      {==}
    case Oven{} Oven{}:
      h
    case Oven{} Far{}:
      h
    case Oven{} Idle{}:
      l
    case Far{} Mover{}:
      {==}
    case Far{} Oven{}:
      h
    case Far{} Far{}:
      h
    case Far{} Idle{}:
      l
    case Idle{} Mover{}:
      {==}
    case Idle{} Oven{}:
      h
    case Idle{} Far{}:
      h
    case Idle{} Idle{}:
      l

def swap_or(a: Bool, b: Bool, +h: M.Yes(a || b)) -> M.Yes(b || a):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      h

def mover_alive(a: Letter, +h: M.Yes(is_mover(a))) -> M.Yes(alive(a)):
  match a:
    case Mover{}:
      {==}
    case Oven{}:
      {==}
    case Far{}:
      {==}
    case Idle{}:
      h

def on_mover(on: Bool, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +a: Nat, +b: Nat, +h: M.Yes(hands_on(on, ts, n, item, a, b)), +la: M.Yes(alive(letter(a, n, ts))), +lb: M.Yes(alive(letter(b, n, ts)))) -> M.Yes(is_mover(letter(a, n, ts)) || is_mover(letter(b, n, ts))):
  match on:
    case True{}:
      suits_mover(letter(a, n, ts), letter(b, n, ts), M.right(joined_at(List.get(&2, B.Tile, ts, a), List.get(&2, B.Tile, ts, b), ts, item, a, b), suits(letter(a, n, ts), letter(b, n, ts)), h), lb)
    case False{}:
      swap_or(is_mover(letter(b, n, ts)), is_mover(letter(a, n, ts)), suits_mover(letter(b, n, ts), letter(a, n, ts), M.right(joined_at(List.get(&2, B.Tile, ts, b), List.get(&2, B.Tile, ts, a), ts, item, b, a), suits(letter(b, n, ts), letter(a, n, ts)), h), la))

def good_head(+b: Nat, s: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good(b <> s, on, ins, outs, ts, n, item))) -> M.Yes(alive(letter(b, n, ts))):
  match s:
    case Nil{}:
      mover_alive(letter(b, n, ts), M.right(port_here(on, ins, outs, ts, item, b), is_mover(letter(b, n, ts)), h))
    case Con{+c, +r}:
      M.right(hands_on(on, ts, n, item, b, c), alive(letter(b, n, ts)), M.left(hands_on(on, ts, n, item, b, c) && alive(letter(b, n, ts)), Bool.not(among(c <> r, b)) && good(c <> r, on, ins, outs, ts, n, item), h))

def good_wordy(ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good(ks, on, ins, outs, ts, n, item))) -> M.Yes(wordy(word(ks, n, ts))):
  match ks:
    case Nil{}:
      h
    case Con{+a, r}:
      match r:
        case Nil{}:
          M.right(port_here(on, ins, outs, ts, item, a), is_mover(letter(a, n, ts)), h)
        case Con{+b, +s}:
          +g = good(b <> s, on, ins, outs, ts, n, item)
          +x = hands_on(on, ts, n, item, a, b) && alive(letter(a, n, ts))
          +hx = {M.left(x, Bool.not(among(b <> s, a)) && g, h) : M.Yes(x)}
          +hg = {M.right(Bool.not(among(b <> s, a)), g, M.right(x, Bool.not(among(b <> s, a)) && g, h)) : M.Yes(g)}
          +la = {M.right(hands_on(on, ts, n, item, a, b), alive(letter(a, n, ts)), hx) : M.Yes(alive(letter(a, n, ts)))}
          M.joined(alive(letter(a, n, ts)) && (is_mover(letter(a, n, ts)) || is_mover(letter(b, n, ts))), wordy(word(b <> s, n, ts)), M.joined(alive(letter(a, n, ts)), is_mover(letter(a, n, ts)) || is_mover(letter(b, n, ts)), la,
            on_mover(on, ts, n, item, a, b, M.left(hands_on(on, ts, n, item, a, b), alive(letter(a, n, ts)), hx), la, good_head(b, s, on, ins, outs, ts, n, item, hg))), good_wordy(b <> s, on, ins, outs, ts, n, item, hg))

def moving_word(ks: +List<Nat>, +n: Nat, +ts: +List<B.Tile>) -> {moving(word(ks, n, ts)) == tally(ks, n, ts) : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(is_mover(letter(k, n, ts))), z), moving(word(r, n, ts)), tally(r, n, ts), moving_word(r, n, ts))

def tail(ks: +List<Nat>) -> +List<Nat>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      r

# A list of a print with at most three movers has one of the thirteen shapes.
def good_shaped(+i: Nat, +ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good(i <> ks, on, ins, outs, ts, n, item)), +ov: {letter(i, n, ts) == Oven{} : Letter}, +few: M.Yes(Nat.is_le(movers_to(n, n, ts), 3n))) -> M.Yes(one_of(word(ks, n, ts), shapes())):
  shaped(word(ks, n, ts), (%ov : M.Yes(wordy(_ <> word(ks, n, ts)))
    good_wordy(i <> ks, on, ins, outs, ts, n, item, h)), (%Equal.sym(Nat, moving(word(ks, n, ts)), tally(ks, n, ts), moving_word(ks, n, ts)) : M.Yes(Nat.is_le(_, 3n))
      (%ov : M.Yes(Nat.is_le(Nat.add(M.ones(is_mover(_)), tally(ks, n, ts)), 3n))
        A.le_trans(tally(i <> ks, n, ts), movers_to(n, n, ts), 3n, good_tally(i <> ks, on, ins, outs, ts, n, item, h), few))))

# ---- For designs ----

def Few(+d: B.Design, +on: Bool, +item: M.Item, +i: Nat) -> Type:
  &ks:+List<Nat> -> M.Both(M.Yes(short(d, on, item, i, ks)), M.Yes(one_of(word(tail(ks), own(d), places(d)), shapes())))

def as_short(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +on: Bool, +item: M.Item, +i: Nat, g: Good(tiles, ins, outs, on, item, i)) -> (&ks:+List<Nat> -> M.Yes(short(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, on, item, i, ks))):
  (+ks, x) = g
  (i <> ks, M.joined(heads(i <> ks, i), good(i <> ks, on, ins, outs, ground(tiles, ins, outs), own(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), item), nat_same(i), (%shift_len(tiles) : M.Yes(good(i <> ks, on, ins, outs, ground(tiles, ins, outs), _, item))
    x)))

def as_shorts(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, g: Goods(tiles, ins, outs, i)) -> Shorts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i):
  (a, r) = g
  (b, c) = r
  (as_short(w, h, tiles, ins, outs, grid, False{}, M.Coal{}, i, a), (as_short(w, h, tiles, ins, outs, grid, False{}, M.Sand{}, i, b), as_short(w, h, tiles, ins, outs, grid, True{}, M.Silicon{}, i, c)))

def maker_oven(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +t: B.Tile, +e: At(ground(tiles, ins, outs), i, t), +lt: M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i)))) -> M.Yes(is_oven_block(B.block_of(t))):
  +on = B.power(ground(tiles, ins, outs), B.grid_nodes(grid, B.shift(tiles)), B.grid_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles)))))
  lit_smelter(t, ground(tiles, ins, outs), on, i, (%part_here(ground(tiles, ins, outs), on, i, t, e) : M.Yes(lit(_))
    lt))

def goods_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: All(tiles, ins, outs), +i: Nat, +lt: M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i))), +cs: +List<Stop>, +lc: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), M.Coal{}, body(i), cs), f: Founds(tiles, ins, outs, i)) -> Goods(tiles, ins, outs, i):
  stands(cs, tiles, ins, outs, M.Coal{}, body(i), lc, Goods(tiles, ins, outs, i), +t => +e => goods_of(tiles, ins, outs, al, i, t, own_tile(w, h, tiles, ins, outs, grid, al, i, t, e, lt), maker_oven(w, h, tiles, ins, outs, grid, i, t, e, lt), f))

def goods_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: All(tiles, ins, outs), +i: Nat, +lt: M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i))), x: Trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i), f: Founds(tiles, ins, outs, i)) -> Goods(tiles, ins, outs, i):
  (a, r) = x
  (+cs, lc) = a
  goods_at(w, h, tiles, ins, outs, grid, al, i, lt, cs, lc, f)

# Every maker of a legal, tidy design has its three lists of distinct blocks.
def shorts(d: B.Design, +q: Rate.Request, +i: Nat, +lg: M.Yes(B.legal(d, q)), +td: M.Yes(tidy(d)), +m: M.Yes(maker(d, i))) -> Shorts(d, i):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +d0 = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
      +al = {all_of(w, h, tiles, ins, outs, grid, q, lg, td) : All(tiles, ins, outs)}
      as_shorts(w, h, tiles, ins, outs, grid, i, goods_go(w, h, tiles, ins, outs, grid, al, i, maker_lit(d0, i, m), trailed(d0, i, m), lists_go(w, h, tiles, ins, outs, grid, al, i, maker_lit(d0, i, m), trailed(d0, i, m))))

def few_list(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +on: Bool, +item: M.Item, +i: Nat, +ov: {letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Oven{} : Letter}, +few: M.Yes(Nat.is_le(movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), 3n)), +ks: +List<Nat>, +x: M.Yes(good(i <> ks, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))) -> Few(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, on, item, i):
  (i <> ks, (M.joined(heads(i <> ks, i), good(i <> ks, on, ins, outs, ground(tiles, ins, outs), own(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), item), nat_same(i), (%shift_len(tiles) : M.Yes(good(i <> ks, on, ins, outs, ground(tiles, ins, outs), _, item))
    x)), (%shift_len(tiles) : M.Yes(one_of(word(ks, _, ground(tiles, ins, outs)), shapes()))
    good_shaped(i, ks, on, ins, outs, ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, x, ov, few))))

def as_few(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +on: Bool, +item: M.Item, +i: Nat, +ov: {letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Oven{} : Letter}, +few: M.Yes(Nat.is_le(movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), 3n)), g: Good(tiles, ins, outs, on, item, i)) -> Few(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, on, item, i):
  (+ks, x) = g
  few_list(w, h, tiles, ins, outs, grid, on, item, i, ov, few, ks, x)

def Fews(+d: B.Design, +i: Nat) -> Type:
  Few(d, False{}, M.Coal{}, i) & (Few(d, False{}, M.Sand{}, i) & Few(d, True{}, M.Silicon{}, i))

def as_fews(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +ov: {letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Oven{} : Letter}, +few: M.Yes(Nat.is_le(movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), 3n)), g: Goods(tiles, ins, outs, i)) -> Fews(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i):
  (a, r) = g
  (b, c) = r
  (as_few(w, h, tiles, ins, outs, grid, False{}, M.Coal{}, i, ov, few, a), (as_few(w, h, tiles, ins, outs, grid, False{}, M.Sand{}, i, ov, few, b), as_few(w, h, tiles, ins, outs, grid, True{}, M.Silicon{}, i, ov, few, c)))

def oven_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat, +t: B.Tile, +e: At(B.shift(tiles), i, t), +ov: M.Yes(is_oven_block(B.block_of(t)))) -> {letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)) == Oven{} : Letter}:
  Equal.trans(Letter, letter(i, B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), block_letter(B.block_of(t)), Oven{}, own_letter(tiles, ins, outs, i, t, e), oven_letter(B.block_of(t), ov))

def fews_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: All(tiles, ins, outs), +i: Nat, +lt: M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i))), +few: M.Yes(Nat.is_le(movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), 3n)), +cs: +List<Stop>, +lc: Lives(False{}, feeds_here(tiles, ins, outs), ground(tiles, ins, outs), M.Coal{}, body(i), cs), g: Goods(tiles, ins, outs, i)) -> Fews(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i):
  stands(cs, tiles, ins, outs, M.Coal{}, body(i), lc, Fews(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i), +t => +e => as_fews(w, h, tiles, ins, outs, grid, i, oven_at(tiles, ins, outs, i, t, own_tile(w, h, tiles, ins, outs, grid, al, i, t, e, lt), maker_oven(w, h, tiles, ins, outs, grid, i, t, e, lt)), few, g))

def fews_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: All(tiles, ins, outs), +i: Nat, +lt: M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i))), +few: M.Yes(Nat.is_le(movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), ground(tiles, ins, outs)), 3n)), x: Trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i), g: Goods(tiles, ins, outs, i)) -> Fews(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i):
  (a, r) = x
  (+cs, lc) = a
  fews_at(w, h, tiles, ins, outs, grid, al, i, lt, few, cs, lc, g)

# With at most three movers, every list of a maker has one of the thirteen shapes.
def fews(d: B.Design, +q: Rate.Request, +i: Nat, +lg: M.Yes(B.legal(d, q)), +td: M.Yes(tidy(d)), +few: M.Yes(Nat.is_le(movers(d), 3n)), +m: M.Yes(maker(d, i))) -> Fews(d, i):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +d0 = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
      +al = {all_of(w, h, tiles, ins, outs, grid, q, lg, td) : All(tiles, ins, outs)}
      +lt = {maker_lit(d0, i, m) : M.Yes(lit(List.get(&2, B.Part, parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i)))}
      fews_go(w, h, tiles, ins, outs, grid, al, i, lt, (%Equal.sym(Nat, B.tlen(B.shift(tiles)), own(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), shift_len(tiles)) : M.Yes(Nat.is_le(movers_to(_, _, ground(tiles, ins, outs)), 3n))
        few), trailed(d0, i, m), goods_go(w, h, tiles, ins, outs, grid, al, i, lt, trailed(d0, i, m), lists_go(w, h, tiles, ins, outs, grid, al, i, lt, trailed(d0, i, m))))

# The same from the law, for every design without a crossed inlet.
def legal_of(+q: Rate.Request, +d: B.Design, +n: Nat, +w: Worked(q, d, n)) -> M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))):
  both_a(M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))), w)

def shorts_open(+q: Rate.Request, +d: B.Design, +n: Nat, +nc: M.Yes(Bool.not(crossed(d))), +w: Worked(q, d, n), +i: Nat, +m: M.Yes(maker(d, i))) -> Shorts(d, i):
  shorts(d, M.split(q, Nat.sub(n, 1n)), i, legal_of(q, d, n, w), tidy_uncrossed(d, M.split(q, Nat.sub(n, 1n)), legal_of(q, d, n, w), nc), m)

def shorts_uncrossed(+q: Rate.Request, +d: B.Design, +n: Nat, +nc: M.Yes(Bool.not(crossed(d))), w: L.works(q, d, n), +i: Nat, +m: M.Yes(maker(d, i))) -> Shorts(d, i):
  shorts_open(q, d, n, nc, worked(q, d, n, w), i, m)

def fews_open(+q: Rate.Request, +d: B.Design, +n: Nat, +nc: M.Yes(Bool.not(crossed(d))), +few: M.Yes(Nat.is_le(movers(d), 3n)), +w: Worked(q, d, n), +i: Nat, +m: M.Yes(maker(d, i))) -> Fews(d, i):
  fews(d, M.split(q, Nat.sub(n, 1n)), i, legal_of(q, d, n, w), tidy_uncrossed(d, M.split(q, Nat.sub(n, 1n)), legal_of(q, d, n, w), nc), few, m)

def fews_uncrossed(+q: Rate.Request, +d: B.Design, +n: Nat, +nc: M.Yes(Bool.not(crossed(d))), +few: M.Yes(Nat.is_le(movers(d), 3n)), w: L.works(q, d, n), +i: Nat, +m: M.Yes(maker(d, i))) -> Fews(d, i):
  fews_open(q, d, n, nc, few, worked(q, d, n, w), i, m)
