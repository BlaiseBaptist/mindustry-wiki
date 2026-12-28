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

def hop(p: Maybe<&2, B.Tile>, q: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop) -> Bool:
  match p q:
    case Some{+p} Some{+q}:
      by_side(B.touching(p, q), p, q, ts, item, a, at_of(b), b) || (by_link(B.link_way(ts, p), b) || by_stack(p, ts, at_of(b), b))
    case _ _:
      False{}

# One step: the item goes from a to b, a block that touches a, or the end of a's link, and both
# can carry it.
def step(+ts: +List<B.Tile>, +item: M.Item, +a: Stop, +b: Stop) -> Bool:
  (carries(ts, item, a) && carries(ts, item, b)) &&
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
