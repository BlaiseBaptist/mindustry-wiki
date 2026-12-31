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
import ./Chain.bend as C

# Chain once more, with one thing sharper: a plastanium conveyor takes from a block beside it, or from an inlet, only if
# it loads. Chain lets it take whenever it faces one or is faced by one. explore/rest/gen/gen_load.py writes this file: it
# holds only what depends on `takes`, the rest is used from Chain. The laws at the end are the same as there.

def is_xy(t: B.Tile, +x: Nat, +y: Nat) -> Bool:
  match t:
    case B.Tile{b, u, v, rot, set, to, links}:
      Nat.is_eq(u, x) && Nat.is_eq(v, y)

def xy_of(m: Maybe<&2, B.Tile>, +x: Nat, +y: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      is_xy(t, x, y)

# Some block at x, y loads.
def loads_xy(ds: +List<B.Dock>, qs: +List<B.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ds qs:
    case Con{d, r} Con{t, s}:
      (B.loads(d) && is_xy(t, x, y)) || loads_xy(r, s, x, y)
    case _ _:
      False{}

def loads_in(ds: +List<B.Dock>, qs: +List<B.Tile>, i: Nat, +t: B.Tile, +x: Nat, +y: Nat, +e: C.At(qs, i, t), +s: M.Yes(is_xy(t, x, y)), +h: M.Yes(B.loads(B.dock_get(List.get(&2, B.Dock, ds, i))))) -> M.Yes(loads_xy(ds, qs, x, y)):
  match ds qs i:
    case Nil{} qs 0n:
      Empty.absurd(M.Yes(loads_xy(Nil{}, qs, x, y)), M.clash(h))
    case Nil{} qs 1n+j:
      Empty.absurd(M.Yes(loads_xy(Nil{}, qs, x, y)), M.clash(h))
    case Con{d, r} Nil{} 0n:
      Empty.absurd(M.Yes(False{}), C.no_some(t, e))
    case Con{d, r} Nil{} 1n+j:
      Empty.absurd(M.Yes(False{}), C.no_some(t, e))
    case Con{+d, +r} Con{+u, +q} 0n:
      C.or_l(B.loads(d) && is_xy(u, x, y), loads_xy(r, q, x, y), M.joined(B.loads(d), is_xy(u, x, y), h, (%Equal.sym(Maybe<&2, B.Tile>, Some{u}, Some{t}, e) : M.Yes(xy_of(_, x, y)) s)))
    case Con{+d, +r} Con{+u, +q} 1n+j:
      C.or_r(B.loads(d) && is_xy(u, x, y), loads_xy(r, q, x, y), loads_in(r, q, j, t, x, y, e, s, h))

def loads_at(+ts: +List<B.Tile>, +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(ts, k, B.Tile{b, x, y, rot, set, to, ls}),
    +h: M.Yes(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})))) -> M.Yes(loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y)):
  loads_in(B.docks_of(B.docks(ts, Nil{})), ts, k, B.Tile{b, x, y, rot, set, to, ls}, x, y, e, M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y)), h)

# The tile t takes the item, moving in dir, from a block that touches it. belt: that block is a
# conveyor (not plastanium).
def takes(t: B.Tile, +ts: +List<B.Tile>, +dir: Game.Rot, +belt: Bool, +item: M.Item) -> Bool:
  match t:
    case B.Tile{b, +x, +y, +rot, set, to, links}:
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
          loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y)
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

# Through the side `side` of p, which q touches.
def by_side(side: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, a: C.Stop, +j: Nat, +b: C.Stop) -> Bool:
  match side:
    case None{}:
      False{}
    case Some{+out}:
      match a:
        case C.Stop{+i, +in, +n}:
          (C.same_stop(C.arrive(B.block_of(q), j, out, n), b) && C.shallow(b)) &&
            ((C.gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) ||
              C.draws(B.block_of(p), q, item))

def hop(p: Maybe<&2, B.Tile>, q: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +j: Nat, +b: C.Stop) -> Bool:
  match p q:
    case Some{+p} Some{+q}:
      by_side(B.touching(p, q), p, q, ts, item, a, j, b) || (C.by_link(B.link_way(ts, p), b) || C.by_stack(p, ts, j, b))
    case _ _:
      False{}

# One step: the item goes from a to b, a block that touches a, or the end of a's link, and both
# can carry it.
def step(+ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop) -> Bool:
  (C.carries(ts, item, a) && C.carries(ts, item, b)) &&
    hop(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, C.at_of(b), b)

# ---- Lists ----

# on: xs is read the way the item goes. Else it is read backwards, the last block first.
def along(on: Bool, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop) -> Bool:
  match on:
    case True{}:
      step(ts, item, a, b)
    case False{}:
      step(ts, item, b, a)

def route(xs: +List<C.Stop>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+a, rest}:
      match rest:
        case Nil{}:
          True{}
        case Con{+b, r}:
          along(on, ts, item, a, b) && route(b <> r, on, ts, item)

# The item enters the print at a: a stands on an inlet for it, and takes from that side (a
# bridge or phase conveyor takes from outside along a link too).
def let_in(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, +item: M.Item, +a: C.Stop) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{B.Spot{k, +t}}:
      C.same_stop(C.arrive(B.block_of(t), k, dir, 0n), a) && (C.is_span(B.block_of(t)) || takes(t, ts, dir, True{}, item))

def enters(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{x, y, +from, i, rate}, rest}:
      (M.same_item(i, item) && let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(from), item, a)) || enters(rest, ts, item, a)

def enters_at(a: Maybe<&2, C.Stop>, +d: B.Design, +item: M.Item) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{a}:
      enters(L.inlets(d), C.places(d), item, a)

# xs leads the item from an inlet to block i. Read backwards: block i first, the inlet last.
def brought(+d: B.Design, +item: M.Item, +i: Nat, +xs: +List<C.Stop>) -> Bool:
  (C.is_first(C.first(xs), i) && enters_at(C.last(xs), d, item)) && (route(xs, False{}, C.places(d), item) && C.stays(xs, C.places(d), C.own(d)))

# xs leads silicon from block i to an outlet: block i first, the outlet last.
def carried(+d: B.Design, +i: Nat, +xs: +List<C.Stop>) -> Bool:
  (C.is_first(C.first(xs), i) && C.leaves_at(C.last(xs), d)) && (route(xs, True{}, C.places(d), M.Silicon{}) && C.stays(xs, C.places(d), C.own(d)))

# Block i has all three lists.
def Chained(+d: B.Design, +i: Nat) -> Type:
  (&xs:+List<C.Stop> -> M.Yes(brought(d, M.Coal{}, i, xs))) & ((&xs:+List<C.Stop> -> M.Yes(brought(d, M.Sand{}, i, xs))) &
    (&xs:+List<C.Stop> -> M.Yes(carried(d, i, xs))))

# ---- Searching ----
# A trail is a list whose head is the stop that was found and whose last is a start; each stop
# comes `along` from the one after it. Trails of coal and sand start where a feed enters and
# read backwards; trails of silicon to an outlet start at the outside's sinks and read forwards.

# The first of the trails that the stop b can be put on.
def hit(fs: +List<C.Trail>, +b: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Maybe<&2, C.Trail>:
  match fs:
    case Nil{}:
      None{}
    case Con{C.Trail{+h, +r}, more}:
      C.hit_if(along(on, ts, item, b, h), C.Trail{b, h <> r}, u => hit(more, b, on, ts, item))

# Which of the stops not yet found are one step from the front.
def sieve(bs: +List<C.Stop>, +front: +List<C.Trail>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> C.Sieve:
  match bs:
    case Nil{}:
      C.Sieve{Nil{}, Nil{}}
    case Con{+b, more}:
      C.sort_in(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item))

def grow(fuel: Nat, s: C.Sieve, +found: +List<C.Trail>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> +List<C.Trail>:
  match fuel s:
    case 0n C.Sieve{new, rest}:
      found
    case 1n+p C.Sieve{+new, +rest}:
      grow(p, sieve(rest, new, on, ts, item), List.append(&2, C.Trail, new, found), on, ts, item)

# All trails.
def reach(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> +List<C.Trail>:
  +bs = C.stops(ts, 0n)
  grow(1n+List.length(&2, C.Stop, bs), C.begin(bs, on, fs, ts, item), Nil{}, on, ts, item)

# ---- The lists of a block ----

# Block i is a smelter with power, and coal, sand and a way out are found for it.
def maker(+d: B.Design, +i: Nat) -> Bool:
  C.lit(List.get(&2, B.Part, C.parts(d), i)) && (C.has(reach(False{}, C.feeds(d), C.places(d), M.Coal{}), C.body(i)) &&
    (C.has(reach(False{}, C.feeds(d), C.places(d), M.Sand{}), C.body(i)) && C.has(reach(True{}, Nil{}, C.places(d), M.Silicon{}), C.body(i))))

def count(+d: B.Design, n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++i:
      Nat.add(M.ones(maker(d, i)), count(d, i))

def makers(d: B.Design) -> Nat:
  +e = d
  count(e, C.own(e))

# ---- The statement ----

# A design that works has enough makers for the request, and every maker has its three lists.
# With something wanted there is at least one.
def Chains(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))) & (@i:Nat -> M.Yes(maker(d, i)) -> Chained(d, i))

# ---- The search finds only trails, and misses none ----

# A route, that ends at a start.
def sound(t: C.Trail, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match t:
    case C.Trail{+h, +r}:
      route(h <> r, on, ts, item) && C.start_at(C.last(h <> r), on, fs, ts, item)

def all_sound(xs: +List<C.Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{t, r}:
      sound(t, on, fs, ts, item) && all_sound(r, on, fs, ts, item)

def sound_opt(t: Maybe<&2, C.Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match t:
    case None{}:
      True{}
    case Some{t}:
      sound(t, on, fs, ts, item)

def hit_sound(yes: Bool, +b: C.Stop, +h: C.Stop, +r: +List<C.Stop>, more: @u:Unit -> Maybe<&2, C.Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item,
  +e: {along(on, ts, item, b, h) == yes : Bool}, +s: M.Yes(sound(C.Trail{h, r}, on, fs, ts, item)), k: M.Yes(sound_opt(more(Unit{}), on, fs, ts, item))) ->
    M.Yes(sound_opt(C.hit_if(yes, C.Trail{b, h <> r}, more), on, fs, ts, item)):
  match yes:
    case True{}:
      M.joined(along(on, ts, item, b, h) && route(h <> r, on, ts, item), C.start_at(C.last(h <> r), on, fs, ts, item),
        M.joined(along(on, ts, item, b, h), route(h <> r, on, ts, item), e, M.left(route(h <> r, on, ts, item), C.start_at(C.last(h <> r), on, fs, ts, item), s)),
        M.right(route(h <> r, on, ts, item), C.start_at(C.last(h <> r), on, fs, ts, item), s))
    case False{}:
      k

def hits_sound(front: +List<C.Trail>, +b: C.Stop, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +s: M.Yes(all_sound(front, on, fs, ts, item))) ->
    M.Yes(sound_opt(hit(front, b, on, ts, item), on, fs, ts, item)):
  match front:
    case Nil{}:
      {==}
    case Con{C.Trail{+h, +r}, +more}:
      hit_sound(along(on, ts, item, b, h), b, h, r, u => hit(more, b, on, ts, item), on, fs, ts, item, {==},
        M.left(sound(C.Trail{h, r}, on, fs, ts, item), all_sound(more, on, fs, ts, item), s),
        hits_sound(more, b, on, fs, ts, item, M.right(sound(C.Trail{h, r}, on, fs, ts, item), all_sound(more, on, fs, ts, item), s)))

def sort_sound(t: Maybe<&2, C.Trail>, -b: C.Stop, s: C.Sieve, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: M.Yes(sound_opt(t, on, fs, ts, item)),
  +k: M.Yes(all_sound(C.new_of(s), on, fs, ts, item))) -> M.Yes(all_sound(C.new_of(C.sort_in(t, b, s)), on, fs, ts, item)):
  match t s:
    case None{} C.Sieve{new, rest}:
      k
    case Some{+t} C.Sieve{+new, rest}:
      M.joined(sound(t, on, fs, ts, item), all_sound(new, on, fs, ts, item), a, k)

def sieve_sound(bs: +List<C.Stop>, +front: +List<C.Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +s: M.Yes(all_sound(front, on, fs, ts, item))) ->
    M.Yes(all_sound(C.new_of(sieve(bs, front, on, ts, item)), on, fs, ts, item)):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      sort_sound(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item), on, fs, ts, item, hits_sound(front, b, on, fs, ts, item, s),
        sieve_sound(more, front, on, fs, ts, item, s))

def begun_sound(yes: Bool, +b: C.Stop, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +e: {C.start(on, fs, ts, item, b) == yes : Bool}) ->
    M.Yes(sound_opt(C.begin_if(yes, b), on, fs, ts, item)):
  match yes:
    case True{}:
      e
    case False{}:
      {==}

def begin_sound(bs: +List<C.Stop>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(all_sound(C.new_of(C.begin(bs, on, fs, ts, item)), on, fs, ts, item)):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      sort_sound(C.begin_if(C.start(on, fs, ts, item, b), b), b, C.begin(more, on, fs, ts, item), on, fs, ts, item, begun_sound(C.start(on, fs, ts, item, b), b, on, fs, ts, item, {==}),
        begin_sound(more, on, fs, ts, item))

def join_sound(xs: +List<C.Trail>, +ys: +List<C.Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: M.Yes(all_sound(xs, on, fs, ts, item)), +b: M.Yes(all_sound(ys, on, fs, ts, item))) ->
    M.Yes(all_sound(List.append(&2, C.Trail, xs, ys), on, fs, ts, item)):
  match xs:
    case Nil{}:
      b
    case Con{+t, +r}:
      M.joined(sound(t, on, fs, ts, item), all_sound(List.append(&2, C.Trail, r, ys), on, fs, ts, item), M.left(sound(t, on, fs, ts, item), all_sound(r, on, fs, ts, item), a),
        join_sound(r, ys, on, fs, ts, item, M.right(sound(t, on, fs, ts, item), all_sound(r, on, fs, ts, item), a), b))

def grow_sound(fuel: Nat, s: C.Sieve, +found: +List<C.Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: M.Yes(all_sound(C.new_of(s), on, fs, ts, item)),
  +b: M.Yes(all_sound(found, on, fs, ts, item))) -> M.Yes(all_sound(grow(fuel, s, found, on, ts, item), on, fs, ts, item)):
  match fuel s:
    case 0n C.Sieve{new, rest}:
      b
    case 1n+p C.Sieve{+new, +rest}:
      grow_sound(p, sieve(rest, new, on, ts, item), List.append(&2, C.Trail, new, found), on, fs, ts, item, sieve_sound(rest, new, on, fs, ts, item, a),
        join_sound(new, found, on, fs, ts, item, a, b))

def reach_sound(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(all_sound(reach(on, fs, ts, item), on, fs, ts, item)):
  +bs = C.stops(ts, 0n)
  grow_sound({1n+List.length(&2, C.Stop, bs) : Nat}, C.begin(bs, on, fs, ts, item), Nil{}, on, fs, ts, item, begin_sound(bs, on, fs, ts, item), {==})

# No trail found is one step from v.
def free(xs: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{C.Trail{h, t}, r}:
      Bool.not(along(on, ts, item, v, h)) && free(r, v, on, ts, item)

def hits_or(front: +List<C.Trail>, +b: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(C.told(hit(front, b, on, ts, item), b, free(front, b, on, ts, item))):
  match front:
    case Nil{}:
      {==}
    case Con{C.Trail{+h, +r}, +more}:
      C.hit_or(along(on, ts, item, b, h), b, h <> r, u => hit(more, b, on, ts, item), free(more, b, on, ts, item), hits_or(more, b, on, ts, item))

def sieve_due(bs: +List<C.Stop>, +front: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +m: M.Yes(C.mem(bs, v))) ->
    M.Yes(C.due(sieve(bs, front, on, ts, item), v, free(front, v, on, ts, item))):
  match bs:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(m))
    case Con{+b, +more}:
      +z = free(front, v, on, ts, item)
      C.or_do(C.same_stop(b, v), C.mem(more, v), M.Yes(C.due(C.sort_in(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item)), v, z)), m,
        x => (%Equal.sym(C.Stop, b, v, C.stop_true(b, v, x)) : M.Yes(C.due(C.sort_in(hit(front, _, on, ts, item), _, sieve(more, front, on, ts, item)), v, z))
          C.due_here(hit(front, v, on, ts, item), v, sieve(more, front, on, ts, item), z, hits_or(front, v, on, ts, item))),
        y => C.due_more(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item), v, z, sieve_due(more, front, v, on, ts, item, y)))

def free_join(xs: +List<C.Trail>, +ys: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +a: M.Yes(free(xs, v, on, ts, item)), +b: M.Yes(free(ys, v, on, ts, item))) ->
    M.Yes(free(List.append(&2, C.Trail, xs, ys), v, on, ts, item)):
  match xs:
    case Nil{}:
      b
    case Con{C.Trail{+h, +t}, +r}:
      M.joined(Bool.not(along(on, ts, item, v, h)), free(List.append(&2, C.Trail, r, ys), v, on, ts, item), M.left(Bool.not(along(on, ts, item, v, h)), free(r, v, on, ts, item), a),
        free_join(r, ys, v, on, ts, item, M.right(Bool.not(along(on, ts, item, v, h)), free(r, v, on, ts, item), a), b))

# ---- The search ends in time ----

def sieve_fewer(bs: +List<C.Stop>, +front: +List<C.Trail>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> M.Yes(C.fewer(sieve(bs, front, on, ts, item), C.slen(bs))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      C.fewer_more(hit(front, b, on, ts, item), b, sieve(more, front, on, ts, item), C.slen(more), sieve_fewer(more, front, on, ts, item))

def sieve_none(bs: +List<C.Stop>, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> {sieve(bs, Nil{}, on, ts, item) == C.Sieve{Nil{}, bs} : C.Sieve}:
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +more}:
      Equal.cong(C.Sieve, C.Sieve, s => C.sort_in(None{}, b, s), sieve(more, Nil{}, on, ts, item), C.Sieve{Nil{}, more}, sieve_none(more, on, ts, item))

def next_fuel(new: +List<C.Trail>, +rest: +List<C.Stop>, +p: Nat, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(C.fuelled(C.Sieve{new, rest}, 1n+p))) ->
    M.Yes(C.fuelled(sieve(rest, new, on, ts, item), p)):
  match new:
    case Nil{}:
      %Equal.sym(C.Sieve, sieve(rest, Nil{}, on, ts, item), C.Sieve{Nil{}, rest}, sieve_none(rest, on, ts, item)) : M.Yes(C.fuelled(_, p))
      {==}
    case Con{+t, +r}:
      C.fewer_fuel(sieve(rest, Con{t, r}, on, ts, item), C.slen(rest), p, sieve_fewer(rest, Con{t, r}, on, ts, item), h)

# ---- What the search leaves out ----

# v is new, or found, or waits with none of the found one step from it.
def told_of(s: C.Sieve, +found: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match s:
    case C.Sieve{new, rest}:
      (C.has(new, v) || C.has(found, v)) || (C.mem(rest, v) && free(found, v, on, ts, item))

def found_due(s: C.Sieve, +found: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(C.due(s, v, free(found, v, on, ts, item)))) -> M.Yes(told_of(s, found, v, on, ts, item)):
  match s:
    case C.Sieve{+new, +rest}:
      +w = C.mem(rest, v) && free(found, v, on, ts, item)
      C.or_do(C.has(new, v), w, M.Yes((C.has(new, v) || C.has(found, v)) || w), h, x => C.or_l(C.has(new, v) || C.has(found, v), w, C.or_l(C.has(new, v), C.has(found, v), x)),
        y => C.or_r(C.has(new, v) || C.has(found, v), w, y))

def found_old(s: C.Sieve, +found: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(C.has(found, v))) -> M.Yes(told_of(s, found, v, on, ts, item)):
  match s:
    case C.Sieve{+new, +rest}:
      C.or_l(C.has(new, v) || C.has(found, v), C.mem(rest, v) && free(found, v, on, ts, item), C.or_r(C.has(new, v), C.has(found, v), h))

def next_told(+new: +List<C.Trail>, +rest: +List<C.Stop>, +found: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(told_of(C.Sieve{new, rest}, found, v, on, ts, item))) ->
    M.Yes(told_of(sieve(rest, new, on, ts, item), List.append(&2, C.Trail, new, found), v, on, ts, item)):
  +all = List.append(&2, C.Trail, new, found)
  +s = sieve(rest, new, on, ts, item)
  C.or_do(C.has(new, v) || C.has(found, v), C.mem(rest, v) && free(found, v, on, ts, item), M.Yes(told_of(s, all, v, on, ts, item)), h,
    x => found_old(s, all, v, on, ts, item, C.has_join(new, found, v, x)),
    +y => found_due(s, all, v, on, ts, item, C.due_z(s, v, free(new, v, on, ts, item), free(all, v, on, ts, item), sieve_due(rest, new, v, on, ts, item, M.left(C.mem(rest, v), free(found, v, on, ts, item), y)),
      H.imp_fn(free(new, v, on, ts, item), free(all, v, on, ts, item), f => free_join(new, found, v, on, ts, item, f, M.right(C.mem(rest, v), free(found, v, on, ts, item), y))))))

def last_told(new: +List<C.Trail>, +rest: +List<C.Stop>, +found: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +f: M.Yes(C.fuelled(C.Sieve{new, rest}, 0n)),
  +h: M.Yes(told_of(C.Sieve{new, rest}, found, v, on, ts, item))) -> M.Yes(C.has(found, v) || free(found, v, on, ts, item)):
  match new:
    case Nil{}:
      C.or_do(C.has(found, v), C.mem(rest, v) && free(found, v, on, ts, item), M.Yes(C.has(found, v) || free(found, v, on, ts, item)), h, x => C.or_l(C.has(found, v), free(found, v, on, ts, item), x),
        y => C.or_r(C.has(found, v), free(found, v, on, ts, item), M.right(C.mem(rest, v), free(found, v, on, ts, item), y)))
    case Con{t, r}:
      Empty.absurd(M.Yes(C.has(found, v) || free(found, v, on, ts, item)), M.clash(f))

def grow_told(fuel: Nat, s: C.Sieve, +found: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +f: M.Yes(C.fuelled(s, fuel)), +h: M.Yes(told_of(s, found, v, on, ts, item))) ->
    M.Yes(C.has(grow(fuel, s, found, on, ts, item), v) || free(grow(fuel, s, found, on, ts, item), v, on, ts, item)):
  match fuel s:
    case 0n C.Sieve{+new, +rest}:
      last_told(new, rest, found, v, on, ts, item, f, h)
    case 1n++p C.Sieve{+new, +rest}:
      grow_told(p, sieve(rest, new, on, ts, item), List.append(&2, C.Trail, new, found), v, on, ts, item, next_fuel(new, rest, p, on, ts, item, f), next_told(new, rest, found, v, on, ts, item, h))

# What was found stays found.
def grow_keeps(fuel: Nat, s: C.Sieve, +found: +List<C.Trail>, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +f: M.Yes(C.fuelled(s, fuel)), +h: M.Yes(C.has(C.new_of(s), v) || C.has(found, v))) ->
    M.Yes(C.has(grow(fuel, s, found, on, ts, item), v)):
  match fuel s:
    case 0n C.Sieve{+new, +rest}:
      C.last_kept(new, rest, found, v, f, h)
    case 1n++p C.Sieve{+new, +rest}:
      +all = List.append(&2, C.Trail, new, found)
      grow_keeps(p, sieve(rest, new, on, ts, item), all, v, on, ts, item, next_fuel(new, rest, p, on, ts, item, f), C.or_r(C.has(C.new_of(sieve(rest, new, on, ts, item)), v), C.has(all, v), C.has_join(new, found, v, h)))

def reach_told(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +v: C.Stop, +m: M.Yes(C.mem(C.stops(ts, 0n), v))) ->
    M.Yes(C.has(reach(on, fs, ts, item), v) || free(reach(on, fs, ts, item), v, on, ts, item)):
  +bs = C.stops(ts, 0n)
  +s = C.begin(bs, on, fs, ts, item)
  grow_told({1n+C.slen(bs) : Nat}, s, Nil{}, v, on, ts, item, C.begin_fuel(on, fs, ts, item),
    found_due(s, Nil{}, v, on, ts, item, C.due_z(s, v, Bool.not(C.start(on, fs, ts, item, v)), True{}, C.begin_due(bs, v, on, fs, ts, item, m), H.imp_mk(Bool.not(C.start(on, fs, ts, item, v)), True{}, {==}))))

# Every start is found.
def reach_start(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +v: C.Stop, +m: M.Yes(C.mem(C.stops(ts, 0n), v)), +h: M.Yes(C.start(on, fs, ts, item, v))) -> M.Yes(C.has(reach(on, fs, ts, item), v)):
  +bs = C.stops(ts, 0n)
  +s = C.begin(bs, on, fs, ts, item)
  grow_keeps({1n+C.slen(bs) : Nat}, s, Nil{}, v, on, ts, item, C.begin_fuel(on, fs, ts, item), C.due_new(s, v, C.start(on, fs, ts, item, v), C.begin_due(bs, v, on, fs, ts, item, m), h))

def free_no(xs: +List<C.Trail>, +a: C.Stop, +v: C.Stop, +on: Bool, +ts: +List<B.Tile>, +item: M.Item, +h: M.Yes(C.has(xs, a)), +e: M.Yes(along(on, ts, item, v, a)), +f: M.Yes(free(xs, v, on, ts, item))) -> Empty:
  match xs:
    case Nil{}:
      M.clash(h)
    case Con{C.Trail{+b, +t}, +r}:
      C.or_do(C.same_stop(b, a), C.has(r, a), Empty, h,
        x => C.not_both(along(on, ts, item, v, a), e, (%C.stop_true(b, a, x) : M.Yes(Bool.not(along(on, ts, item, v, _)))
          M.left(Bool.not(along(on, ts, item, v, b)), free(r, v, on, ts, item), f))),
        y => free_no(r, a, v, on, ts, item, y, e, M.right(Bool.not(along(on, ts, item, v, b)), free(r, v, on, ts, item), f)))

# What is one step from a found stop is found.
def reach_closed(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +v: C.Stop, +m: M.Yes(C.mem(C.stops(ts, 0n), v)), +h: M.Yes(C.has(reach(on, fs, ts, item), a)),
  +e: M.Yes(along(on, ts, item, v, a))) -> M.Yes(C.has(reach(on, fs, ts, item), v)):
  +r = reach(on, fs, ts, item)
  C.or_do(C.has(r, v), free(r, v, on, ts, item), M.Yes(C.has(r, v)), reach_told(on, fs, ts, item, v, m), x => x, f => Empty.absurd(M.Yes(C.has(r, v)), free_no(r, a, v, on, ts, item, h, e, f)))

# ---- The marks of the reached stops ----

# The item may stand at s; c: its worth where it comes from (only silicon that can still leave
# is worth anything).
def came(+ts: +List<B.Tile>, +fs: +List<B.Feed>, item: M.Item, +s: C.Stop, +c: Nat) -> Bool:
  match item:
    case M.Coal{}:
      C.has(reach(False{}, fs, ts, M.Coal{}), s)
    case M.Sand{}:
      C.has(reach(False{}, fs, ts, M.Sand{}), s)
    case M.Silicon{}:
      H.imp(C.has(reach(True{}, Nil{}, ts, M.Silicon{}), s), Nat.is_le(1n, c))

def okay(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +item: M.Item, +s: C.Stop, +c: Nat) -> Bool:
  C.carries(ts, item, s) && came(ts, fs, item, s, c)

def kinds(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: C.Stop) -> H.Kinds:
  H.Kinds{C.carries(ts, M.Coal{}, s) && C.has(reach(False{}, fs, ts, M.Coal{}), s), C.carries(ts, M.Sand{}, s) && C.has(reach(False{}, fs, ts, M.Sand{}), s),
    C.carries(ts, M.Silicon{}, s), Bool.not(C.has(reach(True{}, Nil{}, ts, M.Silicon{}), s))}

def mark_of(b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat) -> H.Mark:
  match b:
    case B.Junction{}:
      H.Mark{kinds(ts, fs, C.Stop{k, Game.East{}, 0n}), kinds(ts, fs, C.Stop{k, Game.North{}, 0n}), kinds(ts, fs, C.Stop{k, Game.West{}, 0n}), kinds(ts, fs, C.Stop{k, Game.South{}, 0n})}
    case B.Sorter{}:
      C.any_mark()
    case B.Inverted{}:
      C.any_mark()
    case B.Overflow{}:
      C.any_mark()
    case B.Underflow{}:
      C.any_mark()
    case B.Node{}:
      C.any_mark()
    case B.Driver{}:
      C.any_mark()
    case o:
      C.same_all(kinds(ts, fs, C.body(k)))

def marks_from(qs: +List<B.Tile>, +k: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>) -> +List<H.Mark>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      mark_of(B.block_of(t), ts, fs, k) <> marks_from(r, 1n+k, ts, fs)

def marks(+ts: +List<B.Tile>, +fs: +List<B.Feed>) -> +List<H.Mark>:
  marks_from(ts, 0n, ts, fs)

# ---- Block k of the site and its part ----

def mark_some(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat) -> Maybe<&2, H.Mark>:
  match m:
    case None{}:
      None{}
    case Some{t}:
      Some{mark_of(B.block_of(t), ts, fs, k)}

def mark_get(qs: +List<B.Tile>, i: Nat, +k: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +t: B.Tile, +e: C.At(qs, i, t)) ->
    {List.get(&2, H.Mark, marks_from(qs, k, ts, fs), i) == Some{mark_of(B.block_of(t), ts, fs, Nat.add(i, k))} : Maybe<&2, H.Mark>}:
  match qs i:
    case Nil{} 0n:
      Empty.absurd({List.get(&2, H.Mark, Nil{}, 0n) == Some{mark_of(B.block_of(t), ts, fs, k)} : Maybe<&2, H.Mark>}, C.no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd({List.get(&2, H.Mark, Nil{}, 1n+j) == Some{mark_of(B.block_of(t), ts, fs, 1n+Nat.add(j, k))} : Maybe<&2, H.Mark>}, C.no_some(t, e))
    case Con{+q, r} 0n:
      Equal.cong(Maybe<&2, B.Tile>, Maybe<&2, H.Mark>, m => mark_some(m, ts, fs, k), Some{q}, Some{t}, e)
    case Con{q, +r} 1n++j:
      %A.add_succ(j, k) : {List.get(&2, H.Mark, marks_from(r, 1n+k, ts, fs), j) == Some{mark_of(B.block_of(t), ts, fs, _)} : Maybe<&2, H.Mark>}
      mark_get(r, j, {1n+k : Nat}, ts, fs, t, e)

def mark_here(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, +t: B.Tile, +e: C.At(ts, k, t)) -> {List.get(&2, H.Mark, marks(ts, fs), k) == Some{mark_of(B.block_of(t), ts, fs, k)} : Maybe<&2, H.Mark>}:
  %A.add_zero(k) : {List.get(&2, H.Mark, marks_from(ts, 0n, ts, fs), k) == Some{mark_of(B.block_of(t), ts, fs, _)} : Maybe<&2, H.Mark>}
  mark_get(ts, k, 0n, ts, fs, t, e)

def step_to(+ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +s: M.Yes(step(ts, item, a, b))) -> M.Yes(C.carries(ts, item, b)):
  +h = hop(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, C.at_of(b), b)
  M.right(C.carries(ts, item, a), C.carries(ts, item, b), M.left(C.carries(ts, item, a) && C.carries(ts, item, b), h, s))

# ---- What is one step from an item's place is its place too ----

def okay_step(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +a: C.Stop, +b: C.Stop, +c: Nat, +ia: C.Is(ts, a), +ib: C.Is(ts, b), +h: M.Yes(okay(ts, fs, item, a, c)), +s: M.Yes(step(ts, item, a, b))) ->
    M.Yes(okay(ts, fs, item, b, c)):
  match item:
    case M.Coal{}:
      M.joined(C.carries(ts, M.Coal{}, b), C.has(reach(False{}, fs, ts, M.Coal{}), b), step_to(ts, M.Coal{}, a, b, s),
        reach_closed(False{}, fs, ts, M.Coal{}, a, b, ib, M.right(C.carries(ts, M.Coal{}, a), C.has(reach(False{}, fs, ts, M.Coal{}), a), h), s))
    case M.Sand{}:
      M.joined(C.carries(ts, M.Sand{}, b), C.has(reach(False{}, fs, ts, M.Sand{}), b), step_to(ts, M.Sand{}, a, b, s),
        reach_closed(False{}, fs, ts, M.Sand{}, a, b, ib, M.right(C.carries(ts, M.Sand{}, a), C.has(reach(False{}, fs, ts, M.Sand{}), a), h), s))
    case M.Silicon{}:
      +r = reach(True{}, Nil{}, ts, M.Silicon{})
      M.joined(C.carries(ts, M.Silicon{}, b), H.imp(C.has(r, b), Nat.is_le(1n, c)), step_to(ts, M.Silicon{}, a, b, s),
        H.imp_fn(C.has(r, b), Nat.is_le(1n, c), x => H.imp_get(C.has(r, a), Nat.is_le(1n, c), M.right(C.carries(ts, M.Silicon{}, a), H.imp(C.has(r, a), Nat.is_le(1n, c)), h),
          reach_closed(True{}, Nil{}, ts, M.Silicon{}, b, a, ia, x, s))))

# ---- Marks and places ----

def okay_land(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: C.Stop, +c: Nat, +h: M.Yes(okay(ts, fs, item, s, c))) -> M.Yes(H.land(kinds(ts, fs, s), item, c)):
  match item:
    case M.Coal{}:
      M.joined(C.carries(ts, M.Coal{}, s) && C.has(reach(False{}, fs, ts, M.Coal{}), s), Nat.is_le(0n, c), h, A.zero_le(c))
    case M.Sand{}:
      M.joined(C.carries(ts, M.Sand{}, s) && C.has(reach(False{}, fs, ts, M.Sand{}), s), Nat.is_le(0n, c), h, A.zero_le(c))
    case M.Silicon{}:
      +r = C.has(reach(True{}, Nil{}, ts, M.Silicon{}), s)
      M.joined(C.carries(ts, M.Silicon{}, s), Nat.is_le(M.ones(Bool.not(Bool.not(r))), c), M.left(C.carries(ts, M.Silicon{}, s), H.imp(r, Nat.is_le(1n, c)), h),
        C.le_self(r, c, M.right(C.carries(ts, M.Silicon{}, s), H.imp(r, Nat.is_le(1n, c)), h)))

def marked_okay(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: C.Stop, +h: M.Yes(H.allow(kinds(ts, fs, s), item))) -> M.Yes(okay(ts, fs, item, s, H.worth(kinds(ts, fs, s), item))):
  match item:
    case M.Coal{}:
      h
    case M.Sand{}:
      h
    case M.Silicon{}:
      +r = C.has(reach(True{}, Nil{}, ts, M.Silicon{}), s)
      M.joined(C.carries(ts, M.Silicon{}, s), H.imp(r, Nat.is_le(1n, M.ones(Bool.not(Bool.not(r))))), h, C.self_worth(r))

# The marks k stand for places at s.
def fine(+k: H.Kinds, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: C.Stop) -> Bool:
  H.per(k, okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{})), okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{})), okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{})))

def kinds_fine(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: C.Stop) -> M.Yes(fine(kinds(ts, fs, s), ts, fs, s)):
  +k = kinds(ts, fs, s)
  C.three(H.imp(H.allow(k, M.Coal{}), okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{}))), H.imp(H.allow(k, M.Sand{}), okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{}))), H.imp(H.allow(k, M.Silicon{}), okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{}))),
    H.imp_fn(H.allow(k, M.Coal{}), okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{})), h => marked_okay(M.Coal{}, ts, fs, s, h)),
    H.imp_fn(H.allow(k, M.Sand{}), okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{})), h => marked_okay(M.Sand{}, ts, fs, s, h)),
    H.imp_fn(H.allow(k, M.Silicon{}), okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{})), h => marked_okay(M.Silicon{}, ts, fs, s, h)))

def output_fine(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: C.Stop) -> M.Yes(fine(H.output(kinds(ts, fs, s)), ts, fs, s)):
  +k = kinds(ts, fs, s)
  H.imp_fn(H.allow(k, M.Silicon{}), okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{})), h => marked_okay(M.Silicon{}, ts, fs, s, h))

# ---- A plastanium conveyor that loads faces one ----

def hopped(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +j: Nat, +b: C.Stop) -> Bool:
  by_side(B.touching(p, q), p, q, ts, item, a, j, b) || (C.by_link(B.link_way(ts, p), b) || C.by_stack(p, ts, j, b))

def step_known(+ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +i: Nat, +j: Nat, +p: B.Tile, +q: B.Tile, +ei: C.At(ts, i, p), +ej: C.At(ts, j, q), +xa: {C.at_of(a) == i : Nat}, +xb: {C.at_of(b) == j : Nat},
  +ca: M.Yes(C.carries(ts, item, a)), +cb: M.Yes(C.can_at(Some{q}, ts, j, item)), +h: M.Yes(hopped(p, q, ts, item, a, j, b))) -> M.Yes(step(ts, item, a, b)):
  M.joined(C.carries(ts, item, a) && C.carries(ts, item, b), hop(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, C.at_of(b), b),
    M.joined(C.carries(ts, item, a), C.carries(ts, item, b), ca,
      (%Equal.sym(Nat, C.at_of(b), j, xb) : M.Yes(C.can_at(List.get(&2, B.Tile, ts, _), ts, _, item))
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, j), Some{q}, ej) : M.Yes(C.can_at(_, ts, j, item))
          cb))),
    (%Equal.sym(Nat, C.at_of(b), j, xb) : M.Yes(hop(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, _), ts, item, a, _, b))
      (%Equal.sym(Nat, C.at_of(a), i, xa) : M.Yes(hop(List.get(&2, B.Tile, ts, _), List.get(&2, B.Tile, ts, j), ts, item, a, j, b))
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, i), Some{p}, ei) : M.Yes(hop(_, List.get(&2, B.Tile, ts, j), ts, item, a, j, b))
          (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, j), Some{q}, ej) : M.Yes(hop(Some{p}, _, ts, item, a, j, b))
            h)))))

def side_hop(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +in: Game.Rot, +n: Nat, +j: Nat, +out: Game.Rot, +t: M.Yes(H.on_side(B.touching(p, q), out)),
  +sh: M.Yes(C.shallow(C.arrive(B.block_of(q), j, out, n))),
  +h: M.Yes((C.gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), q, item))) -> M.Yes(hopped(p, q, ts, item, C.Stop{i, in, n}, j, C.arrive(B.block_of(q), j, out, n))):
  +b = C.arrive(B.block_of(q), j, out, n)
  C.or_l(by_side(B.touching(p, q), p, q, ts, item, C.Stop{i, in, n}, j, b), C.by_link(B.link_way(ts, p), b) || C.by_stack(p, ts, j, b),
    (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, q), Some{out}, C.side_is(B.touching(p, q), out, t)) : M.Yes(by_side(_, p, q, ts, item, C.Stop{i, in, n}, j, b))
      M.joined(C.same_stop(b, b) && C.shallow(b), (C.gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), q, item),
        M.joined(C.same_stop(b, b), C.shallow(b), C.stop_same(b), sh), h)))

# From block i, on its side `out`, to block j.
def side_step(+ts: +List<B.Tile>, +item: M.Item, +i: Nat, +in: Game.Rot, +n: Nat, +j: Nat, +p: B.Tile, +q: B.Tile, +ei: C.At(ts, i, p), +ej: C.At(ts, j, q), +out: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(p, q), out)), +sh: M.Yes(C.shallow(C.arrive(B.block_of(q), j, out, n))), +ca: M.Yes(C.carries(ts, item, C.Stop{i, in, n})), +cb: M.Yes(C.can_at(Some{q}, ts, j, item)),
  +h: M.Yes((C.gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), q, item))) -> M.Yes(step(ts, item, C.Stop{i, in, n}, C.arrive(B.block_of(q), j, out, n))):
  step_known(ts, item, C.Stop{i, in, n}, C.arrive(B.block_of(q), j, out, n), i, j, p, q, ei, ej, {==}, C.at_arrive(B.block_of(q), j, out, n), ca, cb, side_hop(p, q, ts, item, i, in, n, j, out, t, sh, h))

# ---- Where a handed item lands ----

def landed(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, +t: B.Tile, +e: C.At(ts, k, t), +lane: Game.Rot, +s: C.Stop, +item: M.Item, +c: Nat,
  +q: {kinds(ts, fs, s) == H.slot(mark_of(B.block_of(t), ts, fs, k), lane) : H.Kinds}, +ok: M.Yes(okay(ts, fs, item, s, c))) -> M.Yes(H.lands(List.get(&2, H.Mark, marks(ts, fs), k), lane, item, c)):
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), k), Some{mark_of(B.block_of(t), ts, fs, k)}, mark_here(ts, fs, k, t, e)) : M.Yes(H.lands(_, lane, item, c))
  %q : M.Yes(H.land(_, item, c))
  okay_land(item, ts, fs, s, c, ok)

def cross_slot(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, d: Game.Rot) -> {kinds(ts, fs, C.Stop{k, d, 0n}) == H.slot(mark_of(B.Junction{}, ts, fs, k), d) : H.Kinds}:
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

# What a call to spill asks for, once the block that is handed to is known.
def Spills(+p: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +part: Maybe<&2, B.Part>, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat) -> Data:
  M.Yes(H.spill(1n+p, C.site_parts(ts, on), marks(ts, fs), Some{k}, part, out, f, item, c))

def part_in(+p: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat,
  +e: C.At(ts, k, B.Tile{b, x, y, rot, set, to, ls}), +h: {B.stack_block(b) == False{} : Bool}, +g: Spills(p, ts, fs, on, k, Some{C.raw_part(ts, on, k, B.Tile{b, x, y, rot, set, to, ls})}, out, f, item, c)) ->
    Spills(p, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c):
  +t = {B.Tile{b, x, y, rot, set, to, ls} : B.Tile}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), k), Some{C.full_part(B.has_tray(ts), ts, on, k, t)}, C.part_here(ts, on, k, t, e)) : Spills(p, ts, fs, on, k, _, out, f, item, c)
  %Equal.sym(B.Part, C.full_part(B.has_tray(ts), ts, on, k, t), C.raw_part(ts, on, k, t), C.plain_part(B.has_tray(ts), b, x, y, rot, set, to, ls, ts, on, k, h)) : Spills(p, ts, fs, on, k, Some{_}, out, f, item, c)
  g

# The item arrives at the block, if the block takes and can carry it.
def Arrives(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, +t: B.Tile, +out: Game.Rot, +n: Nat, +f: B.From, +item: M.Item, +c: Nat) -> Type:
  M.Yes(takes(t, ts, out, B.belt_of(f), item) && (C.can(B.block_of(t), t, ts, k, item) && C.shallow(C.arrive(B.block_of(t), k, out, n)))) -> M.Yes(okay(ts, fs, item, C.arrive(B.block_of(t), k, out, n), c))

# From a sorter or gate at k it goes on.
def Onward(+p: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +t: B.Tile, +in: Game.Rot, +n: Nat, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat) -> Type:
  @kind:B.Valve -> C.Is(ts, C.Stop{k, in, 1n+n}) -> M.Yes(okay(ts, fs, item, C.Stop{k, in, 1n+n}, c)) -> M.Yes(C.gives(t, ts, k, in, out, item)) -> {False{} == B.is_belt(B.block_of(t)) : Bool} ->
    M.Yes(H.spill(p, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, t)), out), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, t)), out)), out, B.onward(Some{k}, kind, f), item, c))

def sink_worth(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +s: C.Stop, +c: Nat, +iv: C.Is(ts, s), +v: M.Yes(C.void_at(List.get(&2, B.Tile, ts, C.at_of(s)))), +ok: M.Yes(okay(ts, fs, item, s, c))) -> M.Yes(H.raw(item) || Nat.is_le(1n, c)):
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      +r = C.has(reach(True{}, Nil{}, ts, M.Silicon{}), s)
      H.imp_get(r, Nat.is_le(1n, c), M.right(C.carries(ts, M.Silicon{}, s), H.imp(r, Nat.is_le(1n, c)), ok), reach_start(True{}, Nil{}, ts, M.Silicon{}, s, iv, v))

def stack_part_in(any: Bool, +p: Nat, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
  +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +e: C.At(ts, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}), arr: Arrives(ts, fs, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, out, n, f, item, c)) ->
    Spills(p, ts, fs, on, k, Some{C.full_part(any, ts, on, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls})}, out, f, item, c):
  match any:
    case False{}:
      {==}
    case True{}:
      +t = {B.Tile{B.Plastanium{}, x, y, rot, set, to, ls} : B.Tile}
      +d = B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})
      +w = Bool.not(B.is_place(C.ahead_of(ts, t), B.index_of(f)))
      H.unless(B.loads(d) && w, H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), +h => landed(ts, fs, k, t, e, Game.East{}, C.body(k), item, c, {==},
        arr(M.joined(loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), C.can(B.Plastanium{}, t, ts, k, item) && True{}, loads_at(ts, k, B.Plastanium{}, x, y, rot, set, to, ls, e, M.left(B.loads(d), w, h)),
          C.and_true(C.can(B.Plastanium{}, t, ts, k, item), C.or_l(B.is_tray(ts, C.ahead_of(ts, t)), C.pushed(ts, ts, k), C.loads_face(ts, k, t, e, M.left(B.loads(d), w, h))))))))

def stack_block_in(+p: Nat, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
  +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +e: C.At(ts, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}), arr: Arrives(ts, fs, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, out, n, f, item, c)) ->
    Spills(p, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c):
  +t = {B.Tile{B.Plastanium{}, x, y, rot, set, to, ls} : B.Tile}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), k), Some{C.full_part(B.has_tray(ts), ts, on, k, t)}, C.part_here(ts, on, k, t, e)) : Spills(p, ts, fs, on, k, _, out, f, item, c)
  stack_part_in(B.has_tray(ts), p, n, ts, fs, on, k, x, y, rot, set, to, ls, out, f, item, c, e, arr)

def reach_block(b: B.Block, p: Nat, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
  +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +e: C.At(ts, k, B.Tile{b, x, y, rot, set, to, ls}), +lf: {False{} == B.link_of(f) : Bool}, +dn: M.Yes(Nat.is_le(Nat.add(p, n), 2n)),
  arr: Arrives(ts, fs, k, B.Tile{b, x, y, rot, set, to, ls}, out, n, f, item, c),
  ga: Onward(p, ts, fs, on, k, B.Tile{b, x, y, rot, set, to, ls}, out, n, out, f, item, c),
  gb: Onward(p, ts, fs, on, k, B.Tile{b, x, y, rot, set, to, ls}, out, n, B.right(out), f, item, c),
  gc: Onward(p, ts, fs, on, k, B.Tile{b, x, y, rot, set, to, ls}, out, n, B.left(out), f, item, c)) ->
    Spills(p, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c):
  match b p:
    case B.Smelter{} +p:
      part_in(p, ts, fs, on, k, B.Smelter{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, arr(C.and3(takes(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, h, {==})))))
    case B.Node{} +p:
      part_in(p, ts, fs, on, k, B.Node{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Conveyor{} +p:
      part_in(p, ts, fs, on, k, B.Conveyor{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, arr(C.and3(takes(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, C.met(out, rot, B.belt_of(f), h), {==})))))
    case B.Titanium{} +p:
      part_in(p, ts, fs, on, k, B.Titanium{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Titanium{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, arr(C.and3(takes(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, C.met(out, rot, B.belt_of(f), h), {==})))))
    case B.Armored{} +p:
      part_in(p, ts, fs, on, k, B.Armored{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Armored{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, arr(C.and3(takes(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, C.met_side(out, rot, B.belt_of(f), h), {==})))))
    case B.Plastanium{} +p:
      stack_block_in(p, n, ts, fs, on, k, x, y, rot, set, to, ls, out, f, item, c, e, arr)
    case B.Junction{} +p:
      part_in(p, ts, fs, on, k, B.Junction{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Junction{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), out, item, c), h => landed(ts, fs, k, B.Tile{B.Junction{}, x, y, rot, set, to, ls}, e, out, C.Stop{k, out, 0n}, item, c, cross_slot(ts, fs, k, out), arr(C.and3(takes(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, {==}, {==})))))
    case B.Bridge{} +p:
      part_in(p, ts, fs, on, k, B.Bridge{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, arr(C.and3(takes(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, (%Equal.sym(Bool, False{}, B.link_of(f), lf) : M.Yes(_ || B.not_ahead(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), out))
        h), {==})))))
    case B.Phase{} +p:
      part_in(p, ts, fs, on, k, B.Phase{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, arr(C.and3(takes(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, (%Equal.sym(Bool, False{}, B.link_of(f), lf) : M.Yes(_ || B.not_ahead(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), out))
        h), {==})))))
    case B.Sorter{} 0n:
      part_in(0n, ts, fs, on, k, B.Sorter{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, C.end_sort(B.straight(B.Sort{}, set, item)))
    case B.Sorter{} 1n++q:
      +sh = {C.one_more(q, n, dn) : M.Yes(Nat.is_le(1n+n, 2n))}
      +iv = {C.arrive_is(ts, k, B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, e, out, n, sh) : C.Is(ts, C.Stop{k, out, 1n+n})}
      +ok = {arr(sh) : M.Yes(okay(ts, fs, item, C.Stop{k, out, 1n+n}, c))}
      part_in(1n+q, ts, fs, on, k, B.Sorter{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, C.ways_sort(B.straight(B.Sort{}, set, item), out, H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), out), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), out)), out, B.onward(Some{k}, B.Sort{}, f), item, c), H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), B.right(out)), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), B.right(out))), B.right(out), B.onward(Some{k}, B.Sort{}, f), item, c), H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), B.left(out)), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls})), B.left(out))), B.left(out), B.onward(Some{k}, B.Sort{}, f), item, c), u => ga(B.Sort{})(iv)(ok)(u)({==}), u => gb(B.Sort{})(iv)(ok)(u)({==}), u => gc(B.Sort{})(iv)(ok)(u)({==})))
    case B.Inverted{} 0n:
      part_in(0n, ts, fs, on, k, B.Inverted{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, C.end_invert(B.straight(B.Invert{}, set, item)))
    case B.Inverted{} 1n++q:
      +sh = {C.one_more(q, n, dn) : M.Yes(Nat.is_le(1n+n, 2n))}
      +iv = {C.arrive_is(ts, k, B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, e, out, n, sh) : C.Is(ts, C.Stop{k, out, 1n+n})}
      +ok = {arr(sh) : M.Yes(okay(ts, fs, item, C.Stop{k, out, 1n+n}, c))}
      part_in(1n+q, ts, fs, on, k, B.Inverted{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, C.ways_invert(B.straight(B.Invert{}, set, item), out, H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), out), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), out)), out, B.onward(Some{k}, B.Invert{}, f), item, c), H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), B.right(out)), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), B.right(out))), B.right(out), B.onward(Some{k}, B.Invert{}, f), item, c), H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), B.left(out)), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls})), B.left(out))), B.left(out), B.onward(Some{k}, B.Invert{}, f), item, c), u => ga(B.Invert{})(iv)(ok)(u)({==}), u => gb(B.Invert{})(iv)(ok)(u)({==}), u => gc(B.Invert{})(iv)(ok)(u)({==})))
    case B.Router{} +p:
      part_in(p, ts, fs, on, k, B.Router{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Router{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Router{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, arr(C.and3(takes(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, {==}, {==})))))
    case B.Distributor{} +p:
      part_in(p, ts, fs, on, k, B.Distributor{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, H.unless(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Distributor{}, x, y, rot, set, to, ls})}, out, f, item), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), h => landed(ts, fs, k, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, arr(C.and3(takes(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts, out, B.belt_of(f), item), True{}, {==}, {==})))))
    case B.Overflow{} 0n:
      part_in(0n, ts, fs, on, k, B.Overflow{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Overflow{} 1n++q:
      +sh = {C.one_more(q, n, dn) : M.Yes(Nat.is_le(1n+n, 2n))}
      +iv = {C.arrive_is(ts, k, B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, e, out, n, sh) : C.Is(ts, C.Stop{k, out, 1n+n})}
      +ok = {arr(sh) : M.Yes(okay(ts, fs, item, C.Stop{k, out, 1n+n}, c))}
      part_in(1n+q, ts, fs, on, k, B.Overflow{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, C.three(H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), out), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), out)), out, B.onward(Some{k}, B.Over{}, f), item, c), H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), B.right(out)), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), B.right(out))), B.right(out), B.onward(Some{k}, B.Over{}, f), item, c), H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), B.left(out)), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls})), B.left(out))), B.left(out), B.onward(Some{k}, B.Over{}, f), item, c), ga(B.Over{})(iv)(ok)(C.or_l(P.same_rot(out, out), C.turns(out, out), H.same_rot_self(out)))({==}), gb(B.Over{})(iv)(ok)(C.or_r(P.same_rot(B.right(out), out), C.turns(out, B.right(out)), C.right_turn(out)))({==}), gc(B.Over{})(iv)(ok)(C.or_r(P.same_rot(B.left(out), out), C.turns(out, B.left(out)), C.left_turn(out)))({==})))
    case B.Underflow{} 0n:
      part_in(0n, ts, fs, on, k, B.Underflow{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Underflow{} 1n++q:
      +sh = {C.one_more(q, n, dn) : M.Yes(Nat.is_le(1n+n, 2n))}
      +iv = {C.arrive_is(ts, k, B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, e, out, n, sh) : C.Is(ts, C.Stop{k, out, 1n+n})}
      +ok = {arr(sh) : M.Yes(okay(ts, fs, item, C.Stop{k, out, 1n+n}, c))}
      part_in(1n+q, ts, fs, on, k, B.Underflow{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, C.three(H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), out), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), out)), out, B.onward(Some{k}, B.Under{}, f), item, c), H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), B.right(out)), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), B.right(out))), B.right(out), B.onward(Some{k}, B.Under{}, f), item, c), H.spill(1n+q, C.site_parts(ts, on), marks(ts, fs), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), B.left(out)), B.part_at(C.site_parts(ts, on), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls})), B.left(out))), B.left(out), B.onward(Some{k}, B.Under{}, f), item, c), ga(B.Under{})(iv)(ok)(C.or_l(P.same_rot(out, out), C.turns(out, out), H.same_rot_self(out)))({==}), gb(B.Under{})(iv)(ok)(C.or_r(P.same_rot(B.right(out), out), C.turns(out, B.right(out)), C.right_turn(out)))({==}), gc(B.Under{})(iv)(ok)(C.or_r(P.same_rot(B.left(out), out), C.turns(out, B.left(out)), C.left_turn(out)))({==})))
    case B.Unloader{} +p:
      part_in(p, ts, fs, on, k, B.Unloader{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Driver{} +p:
      part_in(p, ts, fs, on, k, B.Driver{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, {==})
    case B.Void{} +p:
      +ok = {arr({==}) : M.Yes(okay(ts, fs, item, C.body(k), c))}
      part_in(p, ts, fs, on, k, B.Void{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, M.joined(H.raw(item) || Nat.is_le(1n, c), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c), sink_worth(item, ts, fs, C.body(k), c, C.arrive_is(ts, k, B.Tile{B.Void{}, x, y, rot, set, to, ls}, e, out, n, {==}), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{B.Tile{B.Void{}, x, y, rot, set, to, ls}}, e) : M.Yes(C.void_at(_))
          {==}), ok), landed(ts, fs, k, B.Tile{B.Void{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, ok)))

# ---- Following an item ----

def reach_tile(t: B.Tile, p: Nat, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +e: C.At(ts, k, t), +lf: {False{} == B.link_of(f) : Bool}, +dn: M.Yes(Nat.is_le(Nat.add(p, n), 2n)),
  arr: Arrives(ts, fs, k, t, out, n, f, item, c), ga: Onward(p, ts, fs, on, k, t, out, n, out, f, item, c), gb: Onward(p, ts, fs, on, k, t, out, n, B.right(out), f, item, c), gc: Onward(p, ts, fs, on, k, t, out, n, B.left(out), f, item, c)) ->
    Spills(p, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      reach_block(b, p, n, ts, fs, on, k, x, y, rot, set, to, ls, out, f, item, c, e, lf, dn, arr, ga, gb, gc)

# The step to a block that takes the item.
def step_in(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +in: Game.Rot, +n: Nat, +k: Nat, +q: B.Tile, +ek: C.At(ts, k, q), +out: Game.Rot, +t: M.Yes(H.on_side(B.touching(p, q), out)), +f: B.From, +item: M.Item, +c: Nat,
  +ia: C.Is(ts, C.Stop{i, in, n}), +ok: M.Yes(okay(ts, fs, item, C.Stop{i, in, n}, c)), +g: M.Yes(C.gives(p, ts, i, in, out, item)), +bf: {B.is_belt(B.block_of(p)) == B.belt_of(f) : Bool},
  +h: M.Yes(takes(q, ts, out, B.belt_of(f), item) && (C.can(B.block_of(q), q, ts, k, item) && C.shallow(C.arrive(B.block_of(q), k, out, n))))) -> M.Yes(okay(ts, fs, item, C.arrive(B.block_of(q), k, out, n), c)):
  +tk = takes(q, ts, out, B.belt_of(f), item)
  +cn = C.can(B.block_of(q), q, ts, k, item)
  +sw = C.shallow(C.arrive(B.block_of(q), k, out, n))
  +sh = {M.right(cn, sw, M.right(tk, cn && sw, h)) : M.Yes(sw)}
  okay_step(item, ts, fs, C.Stop{i, in, n}, C.arrive(B.block_of(q), k, out, n), c, ia, C.arrive_is(ts, k, q, ek, out, n, sh), ok,
    side_step(ts, item, i, in, n, k, p, q, ei, ek, out, t, sh, M.left(C.carries(ts, item, C.Stop{i, in, n}), came(ts, fs, item, C.Stop{i, in, n}, c), ok), M.left(cn, sw, M.right(tk, cn && sw, h)),
      C.or_l(C.gives(p, ts, i, in, out, item) && takes(q, ts, out, B.is_belt(B.block_of(p)), item), C.draws(B.block_of(p), q, item),
        M.joined(C.gives(p, ts, i, in, out, item), takes(q, ts, out, B.is_belt(B.block_of(p)), item), g,
          (%Equal.sym(Bool, B.is_belt(B.block_of(p)), B.belt_of(f), bf) : M.Yes(takes(q, ts, out, _, item))
            M.left(tk, cn && sw, h))))))

def follow(fuel: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +in: Game.Rot, +n: Nat, to: Maybe<&2, Nat>, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat,
  +ia: C.Is(ts, C.Stop{i, in, n}), +ok: M.Yes(okay(ts, fs, item, C.Stop{i, in, n}, c)), +g: M.Yes(C.gives(p, ts, i, in, out, item)), +so: M.Yes(H.side_ok(to, out, ts, p)), +lf: {False{} == B.link_of(f) : Bool},
  +bf: {B.is_belt(B.block_of(p)) == B.belt_of(f) : Bool}, +dn: M.Yes(Nat.is_le(Nat.add(fuel, n), 3n))) ->
    M.Yes(H.spill(fuel, C.site_parts(ts, on), marks(ts, fs), to, B.part_at(C.site_parts(ts, on), to), out, f, item, c)):
  match fuel to:
    case 0n to:
      {==}
    case 1n+q None{}:
      {==}
    case 1n++q Some{+k}:
      C.seek(List.get(&2, B.Tile, ts, k), ts, k, {==}, p, out, so, Spills(q, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c),
        +t => +ek => +tc => reach_tile(t, q, n, ts, fs, on, k, out, f, item, c, ek, lf, dn, h => step_in(ts, fs, i, p, ei, in, n, k, t, ek, out, tc, f, item, c, ia, ok, g, bf, h),
          kind => +iv => +o => +gv => +bv => follow(q, ts, fs, on, k, t, ek, out, {1n+n : Nat}, B.pick4(B.four(B.near(ts, 0n, t)), out), out, B.onward(Some{k}, kind, f), item, c, iv, o, gv, C.near_side(ts, t, out), {==},
            Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), C.less_fuel(q, n, dn)),
          kind => +iv => +o => +gv => +bv => follow(q, ts, fs, on, k, t, ek, out, {1n+n : Nat}, B.pick4(B.four(B.near(ts, 0n, t)), B.right(out)), B.right(out), B.onward(Some{k}, kind, f), item, c, iv, o, gv, C.near_side(ts, t, B.right(out)), {==},
            Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), C.less_fuel(q, n, dn)),
          kind => +iv => +o => +gv => +bv => follow(q, ts, fs, on, k, t, ek, out, {1n+n : Nat}, B.pick4(B.four(B.near(ts, 0n, t)), B.left(out)), B.left(out), B.onward(Some{k}, kind, f), item, c, iv, o, gv, C.near_side(ts, t, B.left(out)), {==},
            Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), C.less_fuel(q, n, dn))))

# ---- What a block hands on ----

def flow_of(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: H.Kinds, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) -> Bool:
  H.flow(C.site_parts(ts, on), marks(ts, fs), k, to, dir, f)

def flows(+k: H.Kinds, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +in: Game.Rot, +to: Maybe<&2, Nat>, +out: Game.Rot, +f: B.From, +ia: C.Is(ts, C.Stop{i, in, 0n}), +fk: M.Yes(fine(k, ts, fs, C.Stop{i, in, 0n})),
  +g: M.Yes(C.gives_kinds(k, p, ts, i, in, out)), +so: M.Yes(H.side_ok(to, out, ts, p)), +lf: {False{} == B.link_of(f) : Bool}, +bf: {B.is_belt(B.block_of(p)) == B.belt_of(f) : Bool}) -> M.Yes(flow_of(ts, fs, on, k, to, out, f)):
  +s = {C.Stop{i, in, 0n} : C.Stop}
  +P = C.site_parts(ts, on)
  +S = marks(ts, fs)
  +oc = okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{}))
  +os = okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{}))
  +oi = okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{}))
  +gc = C.gives(p, ts, i, in, out, M.Coal{})
  +gs = C.gives(p, ts, i, in, out, M.Sand{})
  +gi = C.gives(p, ts, i, in, out, M.Silicon{})
  C.per_three(k, H.flow1(P, S, k, to, out, f, M.Coal{}), H.flow1(P, S, k, to, out, f, M.Sand{}), H.flow1(P, S, k, to, out, f, M.Silicon{}),
    +a => follow(3n, ts, fs, on, i, p, ei, in, 0n, to, out, f, M.Coal{}, H.worth(k, M.Coal{}), ia, H.per_get(k, M.Coal{}, oc, os, oi, fk, a), H.per_get(k, M.Coal{}, gc, gs, gi, g, a), so, lf, bf, {==}),
    +a => follow(3n, ts, fs, on, i, p, ei, in, 0n, to, out, f, M.Sand{}, H.worth(k, M.Sand{}), ia, H.per_get(k, M.Sand{}, oc, os, oi, fk, a), H.per_get(k, M.Sand{}, gc, gs, gi, g, a), so, lf, bf, {==}),
    +a => follow(3n, ts, fs, on, i, p, ei, in, 0n, to, out, f, M.Silicon{}, H.worth(k, M.Silicon{}), ia, H.per_get(k, M.Silicon{}, oc, os, oi, fk, a), H.per_get(k, M.Silicon{}, gc, gs, gi, g, a), so, lf, bf, {==}))

def arounds(ways: +List<B.Way>, +k: H.Kinds, +open: B.Sides, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +f: B.From, +ia: C.Is(ts, C.body(i)), +fk: M.Yes(fine(k, ts, fs, C.body(i))),
  +g: M.Yes(C.gives_open(k, p, ts, i, open)), +be: M.Yes(H.beside(ways, ts, p)), +lf: {False{} == B.link_of(f) : Bool}, +bf: {B.is_belt(B.block_of(p)) == B.belt_of(f) : Bool}) ->
    M.Yes(H.around(ways, open, C.site_parts(ts, on), marks(ts, fs), k, f)):
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +rest}:
      +tc = H.touches(List.get(&2, B.Tile, ts, to), p, dir)
      M.joined(H.imp(B.bit(open, dir), flow_of(ts, fs, on, k, Some{to}, dir, f)), H.around(rest, open, C.site_parts(ts, on), marks(ts, fs), k, f),
        H.imp_fn(B.bit(open, dir), flow_of(ts, fs, on, k, Some{to}, dir, f), h => flows(k, ts, fs, on, i, p, ei, Game.East{}, Some{to}, dir, f, ia, fk, H.imp_get(B.bit(open, dir), C.gives_kinds(k, p, ts, i, Game.East{}, dir), C.open_at(k, p, ts, i, open, dir, g), h),
          M.left(tc, H.beside(rest, ts, p), be), lf, bf)),
        arounds(rest, k, open, ts, fs, on, i, p, ei, f, ia, fk, g, M.right(tc, H.beside(rest, ts, p), be), lf, bf))

def link_block(b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat,
  +e: C.At(ts, k, B.Tile{b, x, y, rot, set, to, ls}), +sp: M.Yes(C.is_span(b)), +ok: M.Yes(okay(ts, fs, item, C.body(k), c))) -> Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c):
  match b:
    case B.Smelter{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Node{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Conveyor{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Titanium{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Armored{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Plastanium{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Junction{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Sorter{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Inverted{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Router{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Distributor{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Overflow{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Underflow{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Unloader{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Driver{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Void{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case B.Bridge{}:
      part_in(2n, ts, fs, on, k, B.Bridge{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, C.or_r(Bool.not(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls})}, out, f, item)), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c),
        landed(ts, fs, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, ok)))
    case B.Phase{}:
      part_in(2n, ts, fs, on, k, B.Phase{}, x, y, rot, set, to, ls, out, f, item, c, e, {==}, C.or_r(Bool.not(H.admits(Some{C.raw_part(ts, on, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls})}, out, f, item)), H.lands(List.get(&2, H.Mark, marks(ts, fs), k), Game.East{}, item, c),
        landed(ts, fs, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, Game.East{}, C.body(k), item, c, {==}, ok)))

def link_tile(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +k: Nat, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +w: {B.link_way(ts, p) == Some{B.Way{k, out}} : Maybe<&2, B.Way>},
  +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +sp: M.Yes(C.span_at(m)), +ia: C.Is(ts, C.body(i)), +ok: M.Yes(okay(ts, fs, item, C.body(i), c))) -> Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c):
  match m:
    case None{}:
      Empty.absurd(Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c), M.clash(sp))
    case Some{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}}:
      +q = {B.Tile{b, x, y, rot, set, to, ls} : B.Tile}
      link_block(b, ts, fs, on, k, x, y, rot, set, to, ls, out, f, item, c, e, sp,
        okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.span_is(b, ts, k, x, y, rot, set, to, ls, e, sp), ok,
          step_known(ts, item, C.body(i), C.body(k), i, k, p, q, ei, e, {==}, {==}, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), C.span_can(b, q, ts, k, item, sp),
            C.or_r(by_side(B.touching(p, q), p, q, ts, item, C.body(i), k, C.body(k)), C.by_link(B.link_way(ts, p), C.body(k)) || C.by_stack(p, ts, k, C.body(k)),
              C.or_l(C.by_link(B.link_way(ts, p), C.body(k)), C.by_stack(p, ts, k, C.body(k)),
                (%Equal.sym(Maybe<&2, B.Way>, B.link_way(ts, p), Some{B.Way{k, out}}, w) : M.Yes(C.by_link(_, C.body(k)))
                  C.stop_same(C.body(k))))))))

def link_spill(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +k: Nat, +out: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +w: {B.link_way(ts, p) == Some{B.Way{k, out}} : Maybe<&2, B.Way>},
  +ia: C.Is(ts, C.body(i)), +ok: M.Yes(okay(ts, fs, item, C.body(i), c))) -> Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), out, f, item, c):
  link_tile(List.get(&2, B.Tile, ts, k), ts, fs, on, i, p, ei, k, out, f, item, c, w, {==}, C.link_target(ts, p, k, out, w), ia, ok)

def link_flow(+k: H.Kinds, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +to: Nat, +out: Game.Rot, +f: B.From, +ia: C.Is(ts, C.body(i)), +fk: M.Yes(fine(k, ts, fs, C.body(i))),
  +w: {B.link_way(ts, p) == Some{B.Way{to, out}} : Maybe<&2, B.Way>}) -> M.Yes(flow_of(ts, fs, on, k, Some{to}, out, f)):
  +s = {C.body(i) : C.Stop}
  +P = C.site_parts(ts, on)
  +S = marks(ts, fs)
  +oc = okay(ts, fs, M.Coal{}, s, H.worth(k, M.Coal{}))
  +os = okay(ts, fs, M.Sand{}, s, H.worth(k, M.Sand{}))
  +oi = okay(ts, fs, M.Silicon{}, s, H.worth(k, M.Silicon{}))
  C.per_three(k, H.flow1(P, S, k, Some{to}, out, f, M.Coal{}), H.flow1(P, S, k, Some{to}, out, f, M.Sand{}), H.flow1(P, S, k, Some{to}, out, f, M.Silicon{}),
    +a => link_spill(ts, fs, on, i, p, ei, to, out, f, M.Coal{}, H.worth(k, M.Coal{}), w, ia, H.per_get(k, M.Coal{}, oc, os, oi, fk, a)),
    +a => link_spill(ts, fs, on, i, p, ei, to, out, f, M.Sand{}, H.worth(k, M.Sand{}), w, ia, H.per_get(k, M.Sand{}, oc, os, oi, fk, a)),
    +a => link_spill(ts, fs, on, i, p, ei, to, out, f, M.Silicon{}, H.worth(k, M.Silicon{}), w, ia, H.per_get(k, M.Silicon{}, oc, os, oi, fk, a)))

# ---- A whole stack ----

def stack_step(+ts: +List<B.Tile>, +item: M.Item, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +k: Nat, +q: B.Tile, +ek: C.At(ts, k, q), +ca: M.Yes(C.carries(ts, item, C.body(i))), +h: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), k))) -> M.Yes(step(ts, item, C.body(i), C.body(k))):
  step_known(ts, item, C.body(i), C.body(k), i, k, p, q, ei, ek, {==}, {==}, ca, C.can_pushed(B.block_of(q), q, ts, k, item, C.pushed_here(ts, i, ts, k, p, ei, h)),
    C.or_r(by_side(B.touching(p, q), p, q, ts, item, C.body(i), k, C.body(k)), C.by_link(B.link_way(ts, p), C.body(k)) || C.by_stack(p, ts, k, C.body(k)),
      C.or_r(C.by_link(B.link_way(ts, p), C.body(k)), C.by_stack(p, ts, k, C.body(k)),
        M.joined(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), k), C.same_stop(C.body(k), C.body(k)), h, C.stop_same(C.body(k))))))

def shunt_block(b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +k: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +item: M.Item, +c: Nat, +ek: C.At(ts, k, B.Tile{b, x, y, rot, set, to, ls}),
  +h: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), k)), +ia: C.Is(ts, C.body(i)), +ok: M.Yes(okay(ts, fs, item, C.body(i), c))) -> M.Yes(H.land(H.main_of(mark_of(b, ts, fs, k)), item, c)):
  match b:
    case B.Smelter{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Node{}:
      C.free_land(item, c)
    case B.Conveyor{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Titanium{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Armored{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Plastanium{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Junction{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Bridge{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Phase{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Sorter{}:
      C.free_land(item, c)
    case B.Inverted{}:
      C.free_land(item, c)
    case B.Router{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Router{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Router{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Distributor{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Overflow{}:
      C.free_land(item, c)
    case B.Underflow{}:
      C.free_land(item, c)
    case B.Unloader{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))
    case B.Driver{}:
      C.free_land(item, c)
    case B.Void{}:
      okay_land(item, ts, fs, C.body(k), c, okay_step(item, ts, fs, C.body(i), C.body(k), c, ia, C.arrive_is(ts, k, B.Tile{B.Void{}, x, y, rot, set, to, ls}, ek, Game.East{}, 0n, {==}), ok,
        stack_step(ts, item, i, p, ei, k, B.Tile{B.Void{}, x, y, rot, set, to, ls}, ek, M.left(C.carries(ts, item, C.body(i)), came(ts, fs, item, C.body(i), c), ok), h)))

def shunt_tile(q: B.Tile, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +k: Nat, +item: M.Item, +c: Nat, +ek: C.At(ts, k, q),
  +h: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), k)), +ia: C.Is(ts, C.body(i)), +ok: M.Yes(okay(ts, fs, item, C.body(i), c))) -> M.Yes(H.land(H.main_of(mark_of(B.block_of(q), ts, fs, k)), item, c)):
  match q:
    case B.Tile{b, x, y, rot, set, to, ls}:
      shunt_block(b, ts, fs, i, p, ei, k, x, y, rot, set, to, ls, item, c, ek, h, ia, ok)

def shunts(front: Maybe<&2, Nat>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +p: B.Tile, +ei: C.At(ts, i, p), +sb: M.Yes(B.stack_block(B.block_of(p))), +ia: C.Is(ts, C.body(i)), +w: {C.ahead_of(ts, p) == front : Maybe<&2, Nat>}, +so: M.Yes(H.side_ok(front, B.rot_of(p), ts, p))) ->
    M.Yes(H.shunt(kinds(ts, fs, C.body(i)), H.mark_at(marks(ts, fs), front))):
  match front:
    case None{}:
      {==}
    case Some{+k}:
      +s = {C.body(i) : C.Stop}
      +K = kinds(ts, fs, s)
      +h = {M.joined(B.stack_block(B.block_of(p)), B.is_place(C.ahead_of(ts, p), k), sb, C.place_same(C.ahead_of(ts, p), k, w)) : M.Yes(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), k))}
      C.seek(List.get(&2, B.Tile, ts, k), ts, k, {==}, p, B.rot_of(p), so, M.Yes(H.shunt(K, List.get(&2, H.Mark, marks(ts, fs), k))),
        +q => +ek => tc => (%Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), k), Some{mark_of(B.block_of(q), ts, fs, k)}, mark_here(ts, fs, k, q, ek)) : M.Yes(H.shunt(K, _))
          C.per_three(K, H.land(H.main_of(mark_of(B.block_of(q), ts, fs, k)), M.Coal{}, H.worth(K, M.Coal{})), H.land(H.main_of(mark_of(B.block_of(q), ts, fs, k)), M.Sand{}, H.worth(K, M.Sand{})),
            H.land(H.main_of(mark_of(B.block_of(q), ts, fs, k)), M.Silicon{}, H.worth(K, M.Silicon{})),
            a => shunt_tile(q, ts, fs, i, p, ei, k, M.Coal{}, H.worth(K, M.Coal{}), ek, h, ia, marked_okay(M.Coal{}, ts, fs, s, a)),
            a => shunt_tile(q, ts, fs, i, p, ei, k, M.Sand{}, H.worth(K, M.Sand{}), ek, h, ia, marked_okay(M.Sand{}, ts, fs, s, a)),
            a => shunt_tile(q, ts, fs, i, p, ei, k, M.Silicon{}, H.worth(K, M.Silicon{}), ek, h, ia, marked_okay(M.Silicon{}, ts, fs, s, a)))))

# ---- Each block hands on only to its marks ----

def Sends(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +part: B.Part, +m: H.Mark) -> Data:
  M.Yes(H.sends(C.site_parts(ts, on), marks(ts, fs), i, part, m))

def sends_bridge(w: Maybe<&2, B.Way>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +pw: Bool, +e: C.At(ts, i, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), +ew: {B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}) == w : Maybe<&2, B.Way>}) ->
    Sends(ts, fs, on, i, B.Span{False{}, pw, w, B.open_sides(ts, i), B.near(ts, 0n, B.Tile{B.Bridge{}, x, y, rot, set, to, ls})}, C.same_all(kinds(ts, fs, C.body(i)))):
  match w:
    case None{}:
      +p = {B.Tile{B.Bridge{}, x, y, rot, set, to, ls} : B.Tile}
      +k = kinds(ts, fs, C.body(i))
      +nw = {C.no_way_at(ts, p, ew) : M.Yes(C.no_way(B.link_way(ts, p)))}
      +op = B.open_sides(ts, i)
      arounds(B.near(ts, 0n, p), k, op, ts, fs, on, i, p, e, B.plain(i), C.arrive_is(ts, i, p, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)),
        C.four_and(H.imp(B.bit(op, Game.East{}), C.gives_kinds(k, p, ts, i, Game.East{}, Game.East{})), H.imp(B.bit(op, Game.North{}), C.gives_kinds(k, p, ts, i, Game.East{}, Game.North{})), H.imp(B.bit(op, Game.West{}), C.gives_kinds(k, p, ts, i, Game.East{}, Game.West{})), H.imp(B.bit(op, Game.South{}), C.gives_kinds(k, p, ts, i, Game.East{}, Game.South{})),
          C.span_gives(k, C.no_way(B.link_way(ts, p)), B.bit(op, Game.East{}), nw), C.span_gives(k, C.no_way(B.link_way(ts, p)), B.bit(op, Game.North{}), nw), C.span_gives(k, C.no_way(B.link_way(ts, p)), B.bit(op, Game.West{}), nw), C.span_gives(k, C.no_way(B.link_way(ts, p)), B.bit(op, Game.South{}), nw)),
        H.near_touches(ts, p), {==}, {==})
    case Some{B.Way{+j, +d}}:
      link_flow(kinds(ts, fs, C.body(i)), ts, fs, on, i, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, j, d, B.linked(i), C.arrive_is(ts, i, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)), ew)

def sends_phase(w: Maybe<&2, B.Way>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +pw: Bool, +e: C.At(ts, i, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), +ew: {B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}) == w : Maybe<&2, B.Way>}) ->
    Sends(ts, fs, on, i, B.Span{True{}, pw, w, B.open_sides(ts, i), B.near(ts, 0n, B.Tile{B.Phase{}, x, y, rot, set, to, ls})}, C.same_all(kinds(ts, fs, C.body(i)))):
  match w:
    case None{}:
      +p = {B.Tile{B.Phase{}, x, y, rot, set, to, ls} : B.Tile}
      +k = kinds(ts, fs, C.body(i))
      +nw = {C.no_way_at(ts, p, ew) : M.Yes(C.no_way(B.link_way(ts, p)))}
      +op = B.open_sides(ts, i)
      arounds(B.near(ts, 0n, p), k, op, ts, fs, on, i, p, e, B.plain(i), C.arrive_is(ts, i, p, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)),
        C.four_and(H.imp(B.bit(op, Game.East{}), C.gives_kinds(k, p, ts, i, Game.East{}, Game.East{})), H.imp(B.bit(op, Game.North{}), C.gives_kinds(k, p, ts, i, Game.East{}, Game.North{})), H.imp(B.bit(op, Game.West{}), C.gives_kinds(k, p, ts, i, Game.East{}, Game.West{})), H.imp(B.bit(op, Game.South{}), C.gives_kinds(k, p, ts, i, Game.East{}, Game.South{})),
          C.span_gives(k, C.no_way(B.link_way(ts, p)), B.bit(op, Game.East{}), nw), C.span_gives(k, C.no_way(B.link_way(ts, p)), B.bit(op, Game.North{}), nw), C.span_gives(k, C.no_way(B.link_way(ts, p)), B.bit(op, Game.West{}), nw), C.span_gives(k, C.no_way(B.link_way(ts, p)), B.bit(op, Game.South{}), nw)),
        H.near_touches(ts, p), {==}, {==})
    case Some{B.Way{+j, +d}}:
      link_flow(kinds(ts, fs, C.body(i)), ts, fs, on, i, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, j, d, B.linked(i), C.arrive_is(ts, i, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)), ew)

def stack_sends(any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(ts, i, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls})) ->
    Sends(ts, fs, on, i, C.full_part(any, ts, on, i, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}), C.same_all(kinds(ts, fs, C.body(i)))):
  match any:
    case False{}:
      {==}
    case True{}:
      +p = {B.Tile{B.Plastanium{}, x, y, rot, set, to, ls} : B.Tile}
      +k = kinds(ts, fs, C.body(i))
      +d = B.unloads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{i}))
      +ia = {C.arrive_is(ts, i, p, e, Game.East{}, 0n, {==}) : C.Is(ts, C.body(i))}
      +ar = H.around(B.near(ts, 0n, p), B.all_sides(), C.site_parts(ts, on), marks(ts, fs), k, B.plain(i))
      +sh = H.shunt(k, H.mark_at(marks(ts, fs), C.ahead_of(ts, p)))
      M.joined(H.imp(d, ar), d || sh,
        H.imp_mk(d, ar, arounds(B.near(ts, 0n, p), k, B.all_sides(), ts, fs, on, i, p, e, B.plain(i), ia, kinds_fine(ts, fs, C.body(i)), C.give_all(k, p, ts, i, C.per_yes(k), C.per_yes(k), C.per_yes(k), C.per_yes(k)), H.near_touches(ts, p), {==}, {==})),
        C.or_r(d, sh, shunts(C.ahead_of(ts, p), ts, fs, i, p, e, {==}, ia, {==}, C.near_side(ts, p, rot))))

def oven_sends(+on1: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(ts, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})) ->
    Sends(ts, fs, on, i, B.Oven{on1, 1, 40, B.near(ts, 0n, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})}, C.same_all(kinds(ts, fs, C.body(i)))):
  +p = {B.Tile{B.Smelter{}, x, y, rot, set, to, ls} : B.Tile}
  +k = kinds(ts, fs, C.body(i))
  +o = H.output(k)
  +cs = C.carries(ts, M.Silicon{}, C.body(i))
  +g = {C.per_last(cs) : M.Yes(H.imp(cs, True{}))}
  M.joined(H.imp(H.fed(on1, k), cs), H.around(B.near(ts, 0n, p), B.all_sides(), C.site_parts(ts, on), marks(ts, fs), o, B.plain(i)),
    H.imp_mk(H.fed(on1, k), cs, (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, i), Some{p}, e) : M.Yes(C.can_at(_, ts, i, M.Silicon{}))
      {==})),
    arounds(B.near(ts, 0n, p), o, B.all_sides(), ts, fs, on, i, p, e, B.plain(i), C.arrive_is(ts, i, p, e, Game.East{}, 0n, {==}), output_fine(ts, fs, C.body(i)), C.give_all(o, p, ts, i, g, g, g, g), H.near_touches(ts, p), {==}, {==}))

def cross_flow(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(ts, i, B.Tile{B.Junction{}, x, y, rot, set, to, ls}), +d: Game.Rot) ->
    M.Yes(flow_of(ts, fs, on, kinds(ts, fs, C.Stop{i, d, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), d), d, B.plain(i))):
  +p = {B.Tile{B.Junction{}, x, y, rot, set, to, ls} : B.Tile}
  +k = kinds(ts, fs, C.Stop{i, d, 0n})
  +r = {H.same_rot_self(d) : M.Yes(P.same_rot(d, d))}
  flows(k, ts, fs, on, i, p, e, d, B.pick4(B.four(B.near(ts, 0n, p)), d), d, B.plain(i), C.arrive_is(ts, i, p, e, d, 0n, {==}), kinds_fine(ts, fs, C.Stop{i, d, 0n}), C.per_all(k, P.same_rot(d, d), P.same_rot(d, d), P.same_rot(d, d), r, r, r), C.near_side(ts, p, d), {==}, {==})

def raw_sends(any: Bool, b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +h: {B.stack_block(b) == False{} : Bool}, +g: Sends(ts, fs, on, i, C.raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i))) ->
    Sends(ts, fs, on, i, C.full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i)):
  %Equal.sym(B.Part, C.full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), C.raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), C.plain_part(any, b, x, y, rot, set, to, ls, ts, on, i, h)) : Sends(ts, fs, on, i, _, mark_of(b, ts, fs, i))
  g

def block_sends(b: B.Block, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(ts, i, B.Tile{b, x, y, rot, set, to, ls})) ->
    Sends(ts, fs, on, i, C.full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i)):
  match b:
    case B.Smelter{}:
      raw_sends(any, B.Smelter{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, oven_sends(B.bool_at(on, i), ts, fs, on, i, x, y, rot, set, to, ls, e))
    case B.Node{}:
      raw_sends(any, B.Node{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Conveyor{}:
      raw_sends(any, B.Conveyor{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, flows(kinds(ts, fs, C.body(i)), ts, fs, on, i, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, e, Game.East{}, B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls})), rot), rot, B.From{i, True{}, False{}, False{}, False{}, False{}}, C.arrive_is(ts, i, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)), C.per_all(kinds(ts, fs, C.body(i)), P.same_rot(rot, rot), P.same_rot(rot, rot), P.same_rot(rot, rot), H.same_rot_self(rot), H.same_rot_self(rot), H.same_rot_self(rot)), C.near_side(ts, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, rot), {==}, {==}))
    case B.Titanium{}:
      raw_sends(any, B.Titanium{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, flows(kinds(ts, fs, C.body(i)), ts, fs, on, i, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, e, Game.East{}, B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Titanium{}, x, y, rot, set, to, ls})), rot), rot, B.From{i, True{}, False{}, False{}, False{}, False{}}, C.arrive_is(ts, i, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)), C.per_all(kinds(ts, fs, C.body(i)), P.same_rot(rot, rot), P.same_rot(rot, rot), P.same_rot(rot, rot), H.same_rot_self(rot), H.same_rot_self(rot), H.same_rot_self(rot)), C.near_side(ts, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, rot), {==}, {==}))
    case B.Armored{}:
      raw_sends(any, B.Armored{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, flows(kinds(ts, fs, C.body(i)), ts, fs, on, i, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, e, Game.East{}, B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Armored{}, x, y, rot, set, to, ls})), rot), rot, B.From{i, True{}, False{}, False{}, False{}, False{}}, C.arrive_is(ts, i, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)), C.per_all(kinds(ts, fs, C.body(i)), P.same_rot(rot, rot), P.same_rot(rot, rot), P.same_rot(rot, rot), H.same_rot_self(rot), H.same_rot_self(rot), H.same_rot_self(rot)), C.near_side(ts, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, rot), {==}, {==}))
    case B.Plastanium{}:
      stack_sends(any, ts, fs, on, i, x, y, rot, set, to, ls, e)
    case B.Junction{}:
      raw_sends(any, B.Junction{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, C.four_and(flow_of(ts, fs, on, kinds(ts, fs, C.Stop{i, Game.East{}, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), Game.East{}), Game.East{}, B.plain(i)), flow_of(ts, fs, on, kinds(ts, fs, C.Stop{i, Game.North{}, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), Game.North{}), Game.North{}, B.plain(i)), flow_of(ts, fs, on, kinds(ts, fs, C.Stop{i, Game.West{}, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), Game.West{}), Game.West{}, B.plain(i)), flow_of(ts, fs, on, kinds(ts, fs, C.Stop{i, Game.South{}, 0n}), B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Junction{}, x, y, rot, set, to, ls})), Game.South{}), Game.South{}, B.plain(i)), cross_flow(ts, fs, on, i, x, y, rot, set, to, ls, e, Game.East{}), cross_flow(ts, fs, on, i, x, y, rot, set, to, ls, e, Game.North{}), cross_flow(ts, fs, on, i, x, y, rot, set, to, ls, e, Game.West{}), cross_flow(ts, fs, on, i, x, y, rot, set, to, ls, e, Game.South{})))
    case B.Bridge{}:
      raw_sends(any, B.Bridge{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, sends_bridge(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), ts, fs, on, i, x, y, rot, set, to, ls, B.bool_at(on, i), e, {==}))
    case B.Phase{}:
      raw_sends(any, B.Phase{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, sends_phase(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), ts, fs, on, i, x, y, rot, set, to, ls, B.bool_at(on, i), e, {==}))
    case B.Sorter{}:
      raw_sends(any, B.Sorter{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Inverted{}:
      raw_sends(any, B.Inverted{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, {==})
    case B.Router{}:
      raw_sends(any, B.Router{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, arounds(B.near(ts, 0n, B.Tile{B.Router{}, x, y, rot, set, to, ls}), kinds(ts, fs, C.body(i)), B.all_sides(), ts, fs, on, i, B.Tile{B.Router{}, x, y, rot, set, to, ls}, e, B.plain(i), C.arrive_is(ts, i, B.Tile{B.Router{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)), C.give_all(kinds(ts, fs, C.body(i)), B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts, i, C.per_yes(kinds(ts, fs, C.body(i))), C.per_yes(kinds(ts, fs, C.body(i))), C.per_yes(kinds(ts, fs, C.body(i))), C.per_yes(kinds(ts, fs, C.body(i)))), H.near_touches(ts, B.Tile{B.Router{}, x, y, rot, set, to, ls}), {==}, {==}))
    case B.Distributor{}:
      raw_sends(any, B.Distributor{}, ts, fs, on, i, x, y, rot, set, to, ls, {==}, arounds(B.near(ts, 0n, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}), kinds(ts, fs, C.body(i)), B.all_sides(), ts, fs, on, i, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, e, B.plain(i), C.arrive_is(ts, i, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, e, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)), C.give_all(kinds(ts, fs, C.body(i)), B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts, i, C.per_yes(kinds(ts, fs, C.body(i))), C.per_yes(kinds(ts, fs, C.body(i))), C.per_yes(kinds(ts, fs, C.body(i))), C.per_yes(kinds(ts, fs, C.body(i)))), H.near_touches(ts, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}), {==}, {==}))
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

def pull_step(+ts: +List<B.Tile>, +item: M.Item, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: C.At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +q: B.Tile, +ek: C.At(ts, k, q), +dir: Game.Rot, +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, q), dir)),
  +ls1: M.Yes(H.lets(set, item)), +ca: M.Yes(C.carries(ts, item, C.body(k))), +dr: M.Yes(C.draws(B.block_of(q), B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item))) -> M.Yes(step(ts, item, C.body(k), C.body(i))):
  +p = {B.Tile{B.Unloader{}, x, y, rot, set, to, ls} : B.Tile}
  C.turned_side(B.touching(q, p), PF.side_flip(p, q, C.is_side_of(B.touching(p, q), dir, t)), M.Yes(step(ts, item, C.body(k), C.body(i))),
    +d => +td => side_step(ts, item, k, Game.East{}, 0n, i, q, p, ek, ei, d, td, {==}, ca, C.or_l(H.lets(set, item), C.pushed(ts, ts, i), ls1),
      C.or_r(C.gives(q, ts, k, Game.East{}, d, item) && takes(p, ts, d, B.is_belt(B.block_of(q)), item), C.draws(B.block_of(q), p, item), dr)))

def Pulls(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +k: Nat, +set: Maybe<&2, M.Item>, +i: Nat, +item: M.Item, +part: Maybe<&2, B.Part>) -> Data:
  M.Yes(H.imp(H.lets(set, item) && H.source(part), H.drawn(List.get(&2, H.Mark, marks(ts, fs), k), kinds(ts, fs, C.body(i)), item)))

def pull_land(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +item: M.Item, +k: Nat, +i: Nat, +ik: C.Is(ts, C.body(k)), +ii: C.Is(ts, C.body(i)), +a: M.Yes(H.allow(kinds(ts, fs, C.body(k)), item)), st: M.Yes(C.carries(ts, item, C.body(k))) -> M.Yes(step(ts, item, C.body(k), C.body(i)))) ->
    M.Yes(H.land(kinds(ts, fs, C.body(i)), item, H.worth(kinds(ts, fs, C.body(k)), item))):
  +c = H.worth(kinds(ts, fs, C.body(k)), item)
  +ok = {marked_okay(item, ts, fs, C.body(k), a) : M.Yes(okay(ts, fs, item, C.body(k), c))}
  okay_land(item, ts, fs, C.body(i), c, okay_step(item, ts, fs, C.body(k), C.body(i), c, ik, ii, ok, st(M.left(C.carries(ts, item, C.body(k)), came(ts, fs, item, C.body(k), c), ok))))

# From a smelter.
def pull_smelter(+part: Maybe<&2, B.Part>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: C.At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +ek: C.At(ts, k, B.Tile{B.Smelter{}, qx, qy, qr, qs, qt, ql}), +dir: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, B.Tile{B.Smelter{}, qx, qy, qr, qs, qt, ql}), dir)), +item: M.Item) -> Pulls(ts, fs, k, set, i, item, part):
  +q = {B.Tile{B.Smelter{}, qx, qy, qr, qs, qt, ql} : B.Tile}
  +K = kinds(ts, fs, C.body(k))
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), k), Some{mark_of(B.Smelter{}, ts, fs, k)}, mark_here(ts, fs, k, q, ek)) : M.Yes(H.imp(H.lets(set, item) && H.source(part), H.drawn(_, kinds(ts, fs, C.body(i)), item)))
  H.imp_fn(H.lets(set, item) && H.source(part), H.imp(H.allow(K, item), H.land(kinds(ts, fs, C.body(i)), item, H.worth(K, item))), +h => H.imp_fn(H.allow(K, item), H.land(kinds(ts, fs, C.body(i)), item, H.worth(K, item)),
    +a => pull_land(ts, fs, item, k, i, C.arrive_is(ts, k, q, ek, Game.East{}, 0n, {==}), C.arrive_is(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ei, Game.East{}, 0n, {==}), a,
      ca => pull_step(ts, item, i, x, y, rot, set, to, ls, ei, k, q, ek, dir, t, M.left(H.lets(set, item), H.source(part), h), ca, M.left(H.lets(set, item), H.source(part), h)))))

# From a plastanium conveyor.
def pull_plastanium(+part: Maybe<&2, B.Part>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: C.At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +ek: C.At(ts, k, B.Tile{B.Plastanium{}, qx, qy, qr, qs, qt, ql}), +dir: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, B.Tile{B.Plastanium{}, qx, qy, qr, qs, qt, ql}), dir)), +item: M.Item) -> Pulls(ts, fs, k, set, i, item, part):
  +q = {B.Tile{B.Plastanium{}, qx, qy, qr, qs, qt, ql} : B.Tile}
  +K = kinds(ts, fs, C.body(k))
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), k), Some{mark_of(B.Plastanium{}, ts, fs, k)}, mark_here(ts, fs, k, q, ek)) : M.Yes(H.imp(H.lets(set, item) && H.source(part), H.drawn(_, kinds(ts, fs, C.body(i)), item)))
  H.imp_fn(H.lets(set, item) && H.source(part), H.imp(H.allow(K, item), H.land(kinds(ts, fs, C.body(i)), item, H.worth(K, item))), +h => H.imp_fn(H.allow(K, item), H.land(kinds(ts, fs, C.body(i)), item, H.worth(K, item)),
    +a => pull_land(ts, fs, item, k, i, C.arrive_is(ts, k, q, ek, Game.East{}, 0n, {==}), C.arrive_is(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ei, Game.East{}, 0n, {==}), a,
      ca => pull_step(ts, item, i, x, y, rot, set, to, ls, ei, k, q, ek, dir, t, M.left(H.lets(set, item), H.source(part), h), ca, M.left(H.lets(set, item), H.source(part), h)))))

# Nothing is drawn from any other block.
def pull_none(any: Bool, b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Nat, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +item: M.Item, +h: {B.stack_block(b) == False{} : Bool}, +n: {H.source(Some{C.raw_part(ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql})}) == False{} : Bool}) ->
    Pulls(ts, fs, k, set, i, item, Some{C.full_part(any, ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql})}):
  +dr = H.drawn(List.get(&2, H.Mark, marks(ts, fs), k), kinds(ts, fs, C.body(i)), item)
  %Equal.sym(B.Part, C.full_part(any, ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql}), C.raw_part(ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql}), C.plain_part(any, b, qx, qy, qr, qs, qt, ql, ts, on, k, h)) : Pulls(ts, fs, k, set, i, item, Some{_})
  %Equal.sym(Bool, H.source(Some{C.raw_part(ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql})}), False{}, n) : M.Yes(H.imp(H.lets(set, item) && _, dr))
  C.not_let(H.lets(set, item), dr)

def pull_block(b: B.Block, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: C.At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +ek: C.At(ts, k, B.Tile{b, qx, qy, qr, qs, qt, ql}), +dir: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, B.Tile{b, qx, qy, qr, qs, qt, ql}), dir)), +item: M.Item) -> Pulls(ts, fs, k, set, i, item, Some{C.full_part(any, ts, on, k, B.Tile{b, qx, qy, qr, qs, qt, ql})}):
  match b:
    case B.Smelter{}:
      pull_smelter(Some{C.full_part(any, ts, on, k, B.Tile{B.Smelter{}, qx, qy, qr, qs, qt, ql})}, ts, fs, i, x, y, rot, set, to, ls, ei, k, qx, qy, qr, qs, qt, ql, ek, dir, t, item)
    case B.Node{}:
      pull_none(any, B.Node{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Conveyor{}:
      pull_none(any, B.Conveyor{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Titanium{}:
      pull_none(any, B.Titanium{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Armored{}:
      pull_none(any, B.Armored{}, ts, fs, on, i, set, k, qx, qy, qr, qs, qt, ql, item, {==}, {==})
    case B.Plastanium{}:
      pull_plastanium(Some{C.full_part(any, ts, on, k, B.Tile{B.Plastanium{}, qx, qy, qr, qs, qt, ql})}, ts, fs, i, x, y, rot, set, to, ls, ei, k, qx, qy, qr, qs, qt, ql, ek, dir, t, item)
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

def pull_tile(q: B.Tile, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: C.At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +ek: C.At(ts, k, q), +dir: Game.Rot,
  +t: M.Yes(H.on_side(B.touching(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, q), dir)), +item: M.Item) -> Pulls(ts, fs, k, set, i, item, Some{C.full_part(any, ts, on, k, q)}):
  match q:
    case B.Tile{b, qx, qy, qr, qs, qt, ql}:
      pull_block(b, any, ts, fs, on, i, x, y, rot, set, to, ls, ei, k, qx, qy, qr, qs, qt, ql, ek, dir, t, item)

def pull(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: C.At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +k: Nat, +dir: Game.Rot, +so: M.Yes(H.touches(List.get(&2, B.Tile, ts, k), B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, dir)), +item: M.Item) ->
    Pulls(ts, fs, k, set, i, item, List.get(&2, B.Part, C.site_parts(ts, on), k)):
  C.seek(List.get(&2, B.Tile, ts, k), ts, k, {==}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, dir, so, Pulls(ts, fs, k, set, i, item, List.get(&2, B.Part, C.site_parts(ts, on), k)),
    +q => +ek => +t => (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), k), Some{C.full_part(B.has_tray(ts), ts, on, k, q)}, C.part_here(ts, on, k, q, ek)) : Pulls(ts, fs, k, set, i, item, _)
      pull_tile(q, B.has_tray(ts), ts, fs, on, i, x, y, rot, set, to, ls, ei, k, ek, dir, t, item)))

def lift_ok(ws: +List<B.Way>, used: +List<Nat>, +all: +List<B.Partner>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ei: C.At(ts, i, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), +be: M.Yes(H.beside(ws, ts, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}))) ->
    M.Yes(H.partners_ok(B.ranks.go(B.partners(ws, used), all), C.site_parts(ts, on), marks(ts, fs), i, set, kinds(ts, fs, C.body(i)))):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +dir}, +rest}:
      +p = {B.Tile{B.Unloader{}, x, y, rot, set, to, ls} : B.Tile}
      +K = kinds(ts, fs, C.body(i))
      +P = C.site_parts(ts, on)
      +S = marks(ts, fs)
      +tc = H.touches(List.get(&2, B.Tile, ts, k), p, dir)
      +so = {M.left(tc, H.beside(rest, ts, p), be) : M.Yes(tc)}
      +pc = H.pulls(P, S, set, K, k, M.Coal{})
      +ps = H.pulls(P, S, set, K, k, M.Sand{})
      +pi = H.pulls(P, S, set, K, k, M.Silicon{})
      M.joined((pc && (ps && pi)) && flow_of(ts, fs, on, K, Some{k}, dir, B.plain(i)), H.partners_ok(B.ranks.go(B.partners(rest, P.tail0(used)), all), P, S, i, set, K),
        M.joined(pc && (ps && pi), flow_of(ts, fs, on, K, Some{k}, dir, B.plain(i)),
          C.three(pc, ps, pi, pull(ts, fs, on, i, x, y, rot, set, to, ls, ei, k, dir, so, M.Coal{}), pull(ts, fs, on, i, x, y, rot, set, to, ls, ei, k, dir, so, M.Sand{}), pull(ts, fs, on, i, x, y, rot, set, to, ls, ei, k, dir, so, M.Silicon{})),
          flows(K, ts, fs, on, i, p, ei, Game.East{}, Some{k}, dir, B.plain(i), C.arrive_is(ts, i, p, ei, Game.East{}, 0n, {==}), kinds_fine(ts, fs, C.body(i)), C.per_yes(K), so, {==}, {==})),
        lift_ok(rest, P.tail0(used), all, ts, fs, on, i, x, y, rot, set, to, ls, ei, M.right(tc, H.beside(rest, ts, p), be)))

# ---- All blocks ----

def tile_sends(t: B.Tile, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +e: C.At(ts, i, t)) -> Sends(ts, fs, on, i, C.full_part(any, ts, on, i, t), mark_of(B.block_of(t), ts, fs, i)):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      block_sends(b, any, ts, fs, on, i, x, y, rot, set, to, ls, e)

def sends_all(qs: +List<B.Tile>, +any: Bool, +i: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +e: {H.skip(i, ts) == qs : +List<B.Tile>}) ->
    M.Yes(H.all_send(C.fulls(qs, any, i, ts, on), marks_from(qs, i, ts, fs), i, C.site_parts(ts, on), marks(ts, fs))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      M.joined(H.sends(C.site_parts(ts, on), marks(ts, fs), i, C.full_part(any, ts, on, i, t), mark_of(B.block_of(t), ts, fs, i)), H.all_send(C.fulls(r, any, 1n+i, ts, on), marks_from(r, 1n+i, ts, fs), 1n+i, C.site_parts(ts, on), marks(ts, fs)),
        tile_sends(t, any, ts, fs, on, i, C.skip_at(ts, i, t, r, e)), sends_all(r, any, {1n+i : Nat}, ts, fs, on, C.skip_next(ts, i, t, r, e)))

# ---- At the start ----

def Holds(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +part: B.Part, +m: H.Mark, +c: B.Cell) -> Data:
  M.Yes(H.hold(C.site_parts(ts, on), marks(ts, fs), i, part, m, c))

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

def raw_holds(any: Bool, b: B.Block, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +c: B.Cell, +h: {B.stack_block(b) == False{} : Bool}, +g: Holds(ts, fs, on, i, C.raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i), c)) ->
    Holds(ts, fs, on, i, C.full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i), c):
  %Equal.sym(B.Part, C.full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), C.raw_part(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), C.plain_part(any, b, x, y, rot, set, to, ls, ts, on, i, h)) : Holds(ts, fs, on, i, _, mark_of(b, ts, fs, i), c)
  g

def block_holds(b: B.Block, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +used: +List<Nat>, +e: C.At(ts, i, B.Tile{b, x, y, rot, set, to, ls})) ->
    Holds(ts, fs, on, i, C.full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i), B.fresh(b, rot, B.near(ts, 0n, B.Tile{b, x, y, rot, set, to, ls}), used)):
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
      raw_holds(any, B.Sorter{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Sorter{}, rot, B.near(ts, 0n, B.Tile{B.Sorter{}, x, y, rot, set, to, ls}), used), {==}, flips_hold(rot, ts, fs, on, i, C.raw_part(ts, on, i, B.Tile{B.Sorter{}, x, y, rot, set, to, ls}), C.any_mark()))
    case B.Inverted{}:
      raw_holds(any, B.Inverted{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Inverted{}, rot, B.near(ts, 0n, B.Tile{B.Inverted{}, x, y, rot, set, to, ls}), used), {==}, flips_hold(rot, ts, fs, on, i, C.raw_part(ts, on, i, B.Tile{B.Inverted{}, x, y, rot, set, to, ls}), C.any_mark()))
    case B.Router{}:
      raw_holds(any, B.Router{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Router{}, rot, B.near(ts, 0n, B.Tile{B.Router{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Distributor{}:
      raw_holds(any, B.Distributor{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Distributor{}, rot, B.near(ts, 0n, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Overflow{}:
      raw_holds(any, B.Overflow{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Overflow{}, rot, B.near(ts, 0n, B.Tile{B.Overflow{}, x, y, rot, set, to, ls}), used), {==}, flips_hold(rot, ts, fs, on, i, C.raw_part(ts, on, i, B.Tile{B.Overflow{}, x, y, rot, set, to, ls}), C.any_mark()))
    case B.Underflow{}:
      raw_holds(any, B.Underflow{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Underflow{}, rot, B.near(ts, 0n, B.Tile{B.Underflow{}, x, y, rot, set, to, ls}), used), {==}, flips_hold(rot, ts, fs, on, i, C.raw_part(ts, on, i, B.Tile{B.Underflow{}, x, y, rot, set, to, ls}), C.any_mark()))
    case B.Unloader{}:
      raw_holds(any, B.Unloader{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Unloader{}, rot, B.near(ts, 0n, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), used), {==}, lift_ok(B.near(ts, 0n, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), used, B.partners(B.near(ts, 0n, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}), used), ts, fs, on, i, x, y, rot, set, to, ls, e, H.near_touches(ts, B.Tile{B.Unloader{}, x, y, rot, set, to, ls})))
    case B.Driver{}:
      raw_holds(any, B.Driver{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Driver{}, rot, B.near(ts, 0n, B.Tile{B.Driver{}, x, y, rot, set, to, ls}), used), {==}, {==})
    case B.Void{}:
      raw_holds(any, B.Void{}, ts, fs, on, i, x, y, rot, set, to, ls, B.fresh(B.Void{}, rot, B.near(ts, 0n, B.Tile{B.Void{}, x, y, rot, set, to, ls}), used), {==}, {==})

def tile_holds(t: B.Tile, +any: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +used: +List<Nat>, +e: C.At(ts, i, t)) ->
    Holds(ts, fs, on, i, C.full_part(any, ts, on, i, t), mark_of(B.block_of(t), ts, fs, i), B.fresh(B.block_of(t), B.rot_of(t), B.near(ts, 0n, t), used)):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      block_holds(b, any, ts, fs, on, i, x, y, rot, set, to, ls, used, e)

def holds_all(qs: +List<B.Tile>, +any: Bool, +i: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +used: +List<B.Row>, +e: {H.skip(i, ts) == qs : +List<B.Tile>}) ->
    M.Yes(H.holds(C.fulls(qs, any, i, ts, on), marks_from(qs, i, ts, fs), B.cells(qs, i, ts, Nil{}, used), i, C.site_parts(ts, on), marks(ts, fs))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +pt = C.full_part(any, ts, on, i, t)
      +mk = mark_of(B.block_of(t), ts, fs, i)
      +more = H.holds(C.fulls(r, any, 1n+i, ts, on), marks_from(r, 1n+i, ts, fs), B.cells(r, 1n+i, ts, Nil{}, used), 1n+i, C.site_parts(ts, on), marks(ts, fs))
      %Equal.sym(+List<Nat>, B.row_at(Nil{}, i), Nil{}, C.row_none(i)) : M.Yes(H.hold(C.site_parts(ts, on), marks(ts, fs), i, pt, mk, B.fresh(B.block_of(t), B.rot_of(t), B.permute(_, B.near(ts, 0n, t)), B.row_at(used, i))) && more)
      M.joined(H.hold(C.site_parts(ts, on), marks(ts, fs), i, pt, mk, B.fresh(B.block_of(t), B.rot_of(t), B.near(ts, 0n, t), B.row_at(used, i))), more,
        tile_holds(t, any, ts, fs, on, i, B.row_at(used, i), C.skip_at(ts, i, t, r, e)), holds_all(r, any, {1n+i : Nat}, ts, fs, on, used, C.skip_next(ts, i, t, r, e)))

# ---- Inlets ----

def fed_okay(item: M.Item, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +b: C.Stop, +iv: C.Is(ts, b), +ca: M.Yes(C.carries(ts, item, b)), +rw: M.Yes(H.raw(item)), +h: M.Yes(C.fed_at(fs, ts, item, b))) -> M.Yes(okay(ts, fs, item, b, 0n)):
  match item:
    case M.Coal{}:
      M.joined(C.carries(ts, M.Coal{}, b), C.has(reach(False{}, fs, ts, M.Coal{}), b), ca, reach_start(False{}, fs, ts, M.Coal{}, b, iv, h))
    case M.Sand{}:
      M.joined(C.carries(ts, M.Sand{}, b), C.has(reach(False{}, fs, ts, M.Sand{}), b), ca, reach_start(False{}, fs, ts, M.Sand{}, b, iv, h))
    case M.Silicon{}:
      Empty.absurd(M.Yes(okay(ts, fs, M.Silicon{}, b, 0n)), M.clash(rw))

def fed_tile(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +dir: Game.Rot, +back: Nat, +item: M.Item, +t: B.Tile, +e: C.At(ts, k, t), +rw: M.Yes(H.raw(item)), +h: M.Yes(C.fed_at(fs, ts, item, C.arrive(B.block_of(t), k, dir, 0n)))) ->
    Spills(2n, ts, fs, on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), dir, B.supply(back), item, 0n):
  +f = B.supply(back)
  +tk = takes(t, ts, dir, B.belt_of(f), item)
  +cn = C.can(B.block_of(t), t, ts, k, item)
  +sw = C.shallow(C.arrive(B.block_of(t), k, dir, 0n))
  reach_tile(t, 2n, 0n, ts, fs, on, k, dir, f, item, 0n, e, {==}, {==}, +a => fed_okay(item, ts, fs, C.arrive(B.block_of(t), k, dir, 0n), C.arrive_is(ts, k, t, e, dir, 0n, M.right(cn, sw, M.right(tk, cn && sw, a))),
      C.carry_arrive(ts, item, k, t, e, dir, 0n, M.left(cn, sw, M.right(tk, cn && sw, a))), rw, h),
    kind => +iv => +o => +gv => +bv => follow(2n, ts, fs, on, k, t, e, dir, 1n, B.pick4(B.four(B.near(ts, 0n, t)), dir), dir, B.onward(Some{k}, kind, f), item, 0n, iv, o, gv, C.near_side(ts, t, dir), {==}, Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), {==}),
    kind => +iv => +o => +gv => +bv => follow(2n, ts, fs, on, k, t, e, dir, 1n, B.pick4(B.four(B.near(ts, 0n, t)), B.right(dir)), B.right(dir), B.onward(Some{k}, kind, f), item, 0n, iv, o, gv, C.near_side(ts, t, B.right(dir)), {==}, Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), {==}),
    kind => +iv => +o => +gv => +bv => follow(2n, ts, fs, on, k, t, e, dir, 1n, B.pick4(B.four(B.near(ts, 0n, t)), B.left(dir)), B.left(dir), B.onward(Some{k}, kind, f), item, 0n, iv, o, gv, C.near_side(ts, t, B.left(dir)), {==}, Equal.sym(Bool, False{}, B.is_belt(B.block_of(t)), bv), {==}))

def fed_maybe(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +pre: +List<B.Feed>, +rest: +List<B.Feed>, +on: +List<Bool>, +k: Nat, +dir: Game.Rot, +back: Nat, +item: M.Item, +rate: Rate.Rate, +e: {List.get(&2, B.Tile, ts, k) == m : Maybe<&2, B.Tile>}, +rw: M.Yes(H.raw(item))) ->
    Spills(2n, ts, List.append(&2, B.Feed, pre, B.Feed{Some{k}, dir, back, item, rate} <> rest), on, k, List.get(&2, B.Part, C.site_parts(ts, on), k), dir, B.supply(back), item, 0n):
  match m:
    case None{}:
      +fs = List.append(&2, B.Feed, pre, B.Feed{Some{k}, dir, back, item, rate} <> rest)
      %Equal.sym(+List<B.Part>, C.site_parts(ts, on), C.fulls(ts, B.has_tray(ts), 0n, ts, on), C.fulls_are(B.has_tray(ts), ts, on)) : Spills(2n, ts, fs, on, k, List.get(&2, B.Part, _, k), dir, B.supply(back), item, 0n)
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.fulls(ts, B.has_tray(ts), 0n, ts, on), k), None{}, C.fulls_none(ts, k, B.has_tray(ts), 0n, ts, on, e)) : Spills(2n, ts, fs, on, k, _, dir, B.supply(back), item, 0n)
      {==}
    case Some{+t}:
      fed_tile(ts, List.append(&2, B.Feed, pre, B.Feed{Some{k}, dir, back, item, rate} <> rest), on, k, dir, back, item, t, e, rw, C.fed_in(pre, k, dir, back, item, rate, rest, ts, t, e))

def FedIn(+fs: +List<B.Feed>, +ts: +List<B.Tile>, +on: +List<Bool>, +all: +List<B.Feed>) -> Data:
  M.Yes(H.feeds_in(fs, C.site_parts(ts, on), marks(ts, all)))

def feeds_all(fs: +List<B.Feed>, +pre: +List<B.Feed>, +ts: +List<B.Tile>, +on: +List<Bool>, +rw: M.Yes(C.feeds_raw(fs))) -> FedIn(fs, ts, on, List.append(&2, B.Feed, pre, fs)):
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{None{}, +dir, +back, +item, +rate}, +rest}:
      +f = {B.Feed{None{}, dir, back, item, rate} : B.Feed}
      %C.app_one(pre, f, rest) : FedIn(rest, ts, on, _)
      feeds_all(rest, List.append(&2, B.Feed, pre, [f]), ts, on, M.right(H.raw(item), C.feeds_raw(rest), rw))
    case Con{B.Feed{Some{+k}, +dir, +back, +item, +rate}, +rest}:
      +f = {B.Feed{Some{k}, dir, back, item, rate} : B.Feed}
      +all = List.append(&2, B.Feed, pre, f <> rest)
      M.joined(H.spill(3n, C.site_parts(ts, on), marks(ts, all), Some{k}, List.get(&2, B.Part, C.site_parts(ts, on), k), dir, B.supply(back), item, 0n), H.feeds_in(rest, C.site_parts(ts, on), marks(ts, all)),
        fed_maybe(List.get(&2, B.Tile, ts, k), ts, pre, rest, on, k, dir, back, item, rate, {==}, M.left(H.raw(item), C.feeds_raw(rest), rw)),
        (%C.app_one(pre, f, rest) : FedIn(rest, ts, on, _)
          feeds_all(rest, List.append(&2, B.Feed, pre, [f]), ts, on, M.right(H.raw(item), C.feeds_raw(rest), rw))))

# ---- The certificate ----

def site_ok(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +used: +List<B.Row>, +rw: M.Yes(C.feeds_raw(fs))) ->
    M.Yes((H.all_send(C.site_parts(ts, on), marks(ts, fs), 0n, C.site_parts(ts, on), marks(ts, fs)) && H.feeds_in(fs, C.site_parts(ts, on), marks(ts, fs))) && H.holds(C.site_parts(ts, on), marks(ts, fs), B.cells(ts, 0n, ts, Nil{}, used), 0n, C.site_parts(ts, on), marks(ts, fs))):
  +P = C.site_parts(ts, on)
  +S = marks(ts, fs)
  +cs = B.cells(ts, 0n, ts, Nil{}, used)
  +q = Equal.sym(+List<B.Part>, P, C.fulls(ts, B.has_tray(ts), 0n, ts, on), C.fulls_are(B.has_tray(ts), ts, on))
  M.joined(H.all_send(P, S, 0n, P, S) && H.feeds_in(fs, P, S), H.holds(P, S, cs, 0n, P, S),
    M.joined(H.all_send(P, S, 0n, P, S), H.feeds_in(fs, P, S), (%q : M.Yes(H.all_send(_, S, 0n, P, S))
      sends_all(ts, B.has_tray(ts), 0n, ts, fs, on, {==})), feeds_all(fs, Nil{}, ts, on, rw)),
    (%q : M.Yes(H.holds(_, S, cs, 0n, P, S))
      holds_all(ts, B.has_tray(ts), 0n, ts, fs, on, used, {==})))

def design_marks(+d: B.Design) -> +List<H.Mark>:
  marks(C.places(d), C.feeds(d))

def site_certified(s: B.Site, +fault: Bool, +rw: M.Yes(C.feeds_raw(C.match_feeds(s)))) -> M.Yes(H.certifies(B.Live{B.plant_of(s, M.Nominal{}, B.no_luck()), B.start(s, B.no_luck(), fault)}, marks(B.places_of(s), C.match_feeds(s)))):
  match s:
    case B.Site{+ts, +fs, +ns, +own}:
      site_ok(ts, fs, B.power(ts, ns, own), Nil{}, rw)

# For every design whose inlets bring only coal and sand, the marks of the reached stops pass
# Handover's check.
def certified(+d: B.Design, +rw: M.Yes(C.feeds_raw(C.feeds(d)))) -> M.Yes(H.certifies(B.init(B.job(d)), design_marks(d))):
  site_certified(B.site(d), Bool.not(B.placed(d)) || B.dock_short(B.site(d), B.no_luck()), rw)

# ---- Every legal design ----

# No legal design is left out: the marks of the search are a certificate for each.
def legal_certified(+d: B.Design, +q: Rate.Request, +h: M.Yes(B.legal(d, q))) -> M.Yes(H.certifies(B.init(B.job(d)), design_marks(d))):
  certified(d, C.legal_feeds(d, q, h))

# ---- What the makers can pay for ----

def maker_at(+ps: +List<B.Part>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +i: Nat) -> Bool:
  C.lit(List.get(&2, B.Part, ps, i)) && (C.has(reach(False{}, fs, ts, M.Coal{}), C.body(i)) &&
    (C.has(reach(False{}, fs, ts, M.Sand{}), C.body(i)) && C.has(reach(True{}, Nil{}, ts, M.Silicon{}), C.body(i))))

def count_at(+ps: +List<B.Part>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++i:
      Nat.add(M.ones(maker_at(ps, fs, ts, i)), count_at(ps, fs, ts, i))

def count_is(+d: B.Design, n: Nat) -> {count_at(C.parts(d), C.feeds(d), C.places(d), n) == count(d, n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++i:
      Equal.cong(Nat, Nat, k => Nat.add(M.ones(maker(d, i)), k), count_at(C.parts(d), C.feeds(d), C.places(d), i), count(d, i), count_is(d, i))

# One smelter is worth one silicon a craft if it is a maker, else nothing; other blocks nothing.
def tile_pays(b: B.Block, +any: Bool, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +ep: {List.get(&2, B.Part, C.site_parts(ts, on), i) == Some{C.full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls})} : Maybe<&2, B.Part>}) ->
    T.Le(H.pay(C.full_part(any, ts, on, i, B.Tile{b, x, y, rot, set, to, ls}), mark_of(b, ts, fs, i)), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i))):
  match b:
    case B.Smelter{}:
      +rc = C.has(reach(False{}, fs, ts, M.Coal{}), C.body(i))
      +rs = C.has(reach(False{}, fs, ts, M.Sand{}), C.body(i))
      +ro = C.has(reach(True{}, Nil{}, ts, M.Silicon{}), C.body(i))
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), i), Some{C.full_part(any, ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})}, ep) : T.Le(H.pay(C.full_part(any, ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), mark_of(B.Smelter{}, ts, fs, i)), M.ones(C.lit(_) && (rc && (rs && ro))))
      %Equal.sym(B.Part, C.full_part(any, ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), C.raw_part(ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}), C.plain_part(any, B.Smelter{}, x, y, rot, set, to, ls, ts, on, i, {==})) : T.Le(H.pay(_, mark_of(B.Smelter{}, ts, fs, i)), M.ones(C.lit(Some{_}) && (rc && (rs && ro))))
      C.one_due(B.bool_at(on, i), C.carries(ts, M.Coal{}, C.body(i)), rc, C.carries(ts, M.Sand{}, C.body(i)), rs, ro)
    case B.Node{}:
      C.none_pays(B.Node{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Node{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Conveyor{}:
      C.none_pays(B.Conveyor{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Conveyor{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Titanium{}:
      C.none_pays(B.Titanium{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Titanium{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Armored{}:
      C.none_pays(B.Armored{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Armored{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Plastanium{}:
      C.none_pays(B.Plastanium{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Plastanium{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Junction{}:
      C.none_pays(B.Junction{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Junction{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Bridge{}:
      C.none_pays(B.Bridge{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Bridge{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Phase{}:
      C.none_pays(B.Phase{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Phase{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Sorter{}:
      C.none_pays(B.Sorter{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Sorter{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Inverted{}:
      C.none_pays(B.Inverted{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Inverted{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Router{}:
      C.none_pays(B.Router{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Router{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Distributor{}:
      C.none_pays(B.Distributor{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Distributor{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Overflow{}:
      C.none_pays(B.Overflow{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Overflow{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Underflow{}:
      C.none_pays(B.Underflow{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Underflow{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Unloader{}:
      C.none_pays(B.Unloader{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Unloader{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Driver{}:
      C.none_pays(B.Driver{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Driver{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})
    case B.Void{}:
      C.none_pays(B.Void{}, any, x, y, rot, set, to, ls, ts, on, i, mark_of(B.Void{}, ts, fs, i), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), {==})

def pays_here(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +t: B.Tile, +e: C.At(ts, i, t), +n: Nat, +h: T.Le(H.pay(C.full_part(B.has_tray(ts), ts, on, i, t), mark_of(B.block_of(t), ts, fs, i)), n)) ->
    T.Le(H.due_of(List.get(&2, B.Part, C.site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), n):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), i), Some{C.full_part(B.has_tray(ts), ts, on, i, t)}, C.part_here(ts, on, i, t, e)) : T.Le(H.due_of(_, List.get(&2, H.Mark, marks(ts, fs), i)), n)
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks(ts, fs), i), Some{mark_of(B.block_of(t), ts, fs, i)}, mark_here(ts, fs, i, t, e)) : T.Le(H.due_of(Some{C.full_part(B.has_tray(ts), ts, on, i, t)}, _), n)
  h

def tile_due(t: B.Tile, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +e: C.At(ts, i, t)) ->
    T.Le(H.due_of(List.get(&2, B.Part, C.site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), M.ones(maker_at(C.site_parts(ts, on), fs, ts, i))):
  match t:
    case B.Tile{+b, +x, +y, +rot, +set, +to, +ls}:
      pays_here(ts, fs, on, i, B.Tile{b, x, y, rot, set, to, ls}, e, M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), tile_pays(b, B.has_tray(ts), x, y, rot, set, to, ls, ts, fs, on, i, C.part_here(ts, on, i, B.Tile{b, x, y, rot, set, to, ls}, e)))

def light_due(t: B.Tile, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +e: C.At(ts, i, t), +h: M.Yes(Bool.not(PF.heavy(t)))) ->
    T.Le(H.due_of(List.get(&2, B.Part, C.site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), 0n):
  match t:
    case B.Tile{+b, +x, +y, +rot, +set, +to, +ls}:
      pays_here(ts, fs, on, i, B.Tile{b, x, y, rot, set, to, ls}, e, 0n, C.none_pays(b, B.has_tray(ts), x, y, rot, set, to, ls, ts, on, i, mark_of(b, ts, fs, i), 0n, C.light_free(b, h)))

def Dues(+ks: +List<Nat>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +n: Nat) -> Data:
  T.Le(H.tally(ks, C.site_parts(ts, on), marks(ts, fs)), n)

def cons_due(yes: Bool, +i: Nat, +ks: +List<Nat>, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +a: Nat, +n: Nat, +h: T.Le(H.due_of(List.get(&2, B.Part, C.site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), a),
  +g: Dues(ks, ts, fs, on, n)) -> Dues(B.cons_nat(yes, i, ks), ts, fs, on, Nat.add(a, n)):
  match yes:
    case True{}:
      A.add_le_add(H.due_of(List.get(&2, B.Part, C.site_parts(ts, on), i), List.get(&2, H.Mark, marks(ts, fs), i)), a, H.tally(ks, C.site_parts(ts, on), marks(ts, fs)), n, h, g)
    case False{}:
      A.le_trans(H.tally(ks, C.site_parts(ts, on), marks(ts, fs)), n, Nat.add(a, n), g, A.le_add_l(a, n))

def light_dues(qs: +List<B.Tile>, +i: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +e: {H.skip(i, ts) == qs : +List<B.Tile>}, +h: M.Yes(PF.light(qs))) -> Dues(B.order(qs, i), ts, fs, on, 0n):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      cons_due(B.updates(B.block_of(t)), i, B.order(r, 1n+i), ts, fs, on, 0n, 0n, light_due(t, ts, fs, on, i, C.skip_at(ts, i, t, r, e), M.left(Bool.not(PF.heavy(t)), PF.light(r), h)),
        light_dues(r, {1n+i : Nat}, ts, fs, on, C.skip_next(ts, i, t, r, e), M.right(Bool.not(PF.heavy(t)), PF.light(r), h)))

# How many of the blocks i, 1+i, .. (j of them) are makers.
def count_up(+ps: +List<B.Part>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, j: Nat, +i: Nat) -> Nat:
  match j:
    case 0n:
      0n
    case 1n+k:
      Nat.add(M.ones(maker_at(ps, fs, ts, i)), count_up(ps, fs, ts, k, 1n+i))

def own_dues(qs: +List<B.Tile>, +out: +List<B.Tile>, +i: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +e: {H.skip(i, ts) == List.append(&2, B.Tile, qs, out) : +List<B.Tile>}, +h: M.Yes(PF.light(out))) ->
    Dues(B.order(List.append(&2, B.Tile, qs, out), i), ts, fs, on, count_up(C.site_parts(ts, on), fs, ts, List.length(&2, B.Tile, qs), i)):
  match qs:
    case Nil{}:
      light_dues(out, i, ts, fs, on, e, h)
    case Con{+t, +r}:
      +l = List.append(&2, B.Tile, r, out)
      cons_due(B.updates(B.block_of(t)), i, B.order(l, 1n+i), ts, fs, on, M.ones(maker_at(C.site_parts(ts, on), fs, ts, i)), count_up(C.site_parts(ts, on), fs, ts, List.length(&2, B.Tile, r), 1n+i),
        tile_due(t, ts, fs, on, i, C.skip_at(ts, i, t, l, e)), own_dues(r, out, {1n+i : Nat}, ts, fs, on, C.skip_next(ts, i, t, l, e), h))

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

def makers_pay_at(d: B.Design) -> T.Le(H.makers_in(B.init(B.job(d)), design_marks(d)), count_at(C.parts(d), C.feeds(d), C.places(d), C.own(d))):
  match d:
    case B.Design{B.Layout{+w, +hi, +tiles}, +ins, +outs, +grid}:
      +us = B.shift(tiles)
      +out = PF.outer(ins, outs, us)
      +ts = List.append(&2, B.Tile, us, out)
      +fs = C.feeds(B.Design{B.Layout{w, hi, tiles}, ins, outs, grid})
      +on = B.power(ts, B.grid_nodes(grid, us), B.grid_of(B.leads(ins, us, B.tlen(us))))
      +ps = C.site_parts(ts, on)
      %C.shift_len(tiles) : Dues(B.order(ts, 0n), ts, fs, on, count_at(ps, fs, ts, _))
      %count_whole(ps, fs, ts, List.length(&2, B.Tile, us)) : Dues(B.order(ts, 0n), ts, fs, on, _)
      own_dues(us, out, 0n, ts, fs, on, {==}, PF.outer_light(ins, outs, us))

# The certificate's bound counts no block but the makers.
def makers_pay(+d: B.Design) -> T.Le(H.makers_in(B.init(B.job(d)), design_marks(d)), makers(d)):
  %count_is(d, C.own(d)) : T.Le(H.makers_in(B.init(B.job(d)), design_marks(d)), _)
  makers_pay_at(d)

# A design that works is legal, and has enough makers for the request.
def Worked(+q: Rate.Request, +d: B.Design, +n: Nat) -> Data:
  M.Both(M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))))

def worked(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) -> Worked(q, d, n):
  (+ok, more) = w
  +ms = design_marks(d)
  +k = M.split(q, Nat.sub(n, 1n))
  +l = {M.left(B.legal(d, k), L.enough(L.inlets(d), M.Coal{}, L.use(k, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(k, M.Sand{})), ok) : M.Yes(B.legal(d, k))}
  (l, C.ample_up(Rate.per_tick(T.wanted_of(q)), n, H.makers_in(B.init(B.job(d)), ms), makers(d), H.works_ample(q, d, n, (ok, more), ms, legal_certified(d, k, l)), makers_pay(d)))

# What a step from a belt is.
def BeltStep(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +b: C.Stop, +m: Maybe<&2, Game.Rot>, +r: Game.Rot) -> Data:
  M.Both(M.Yes(H.on_side(m, r)), M.Both(M.Yes(takes(t, ts, r, True{}, item)), M.Yes(C.same_stop(C.arrive(B.block_of(t), j, r, n), b))))

def belt_way(m: Maybe<&2, Game.Rot>, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +b: C.Stop, +r: Game.Rot, +dr: Bool) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+out}:
      (C.same_stop(C.arrive(B.block_of(t), j, out, n), b) && C.shallow(b)) && ((P.same_rot(out, r) && takes(t, ts, out, True{}, item)) || dr)

def belt_out(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +b: C.Stop, +r: Game.Rot, +out: Game.Rot, +h: M.Yes((C.same_stop(C.arrive(B.block_of(t), j, out, n), b) && C.shallow(b)) && ((P.same_rot(out, r) && takes(t, ts, out, True{}, item)) || False{}))) ->
    BeltStep(t, ts, item, n, j, b, Some{out}, r):
  +x = C.same_stop(C.arrive(B.block_of(t), j, out, n), b)
  +g = P.same_rot(out, r) && takes(t, ts, out, True{}, item)
  +gh = {PF.or_false(g, M.right(x && C.shallow(b), g || False{}, h)) : M.Yes(g)}
  +rr = {M.left(P.same_rot(out, r), takes(t, ts, out, True{}, item), gh) : M.Yes(P.same_rot(out, r))}
  +eo = {C.rot_true(out, r, rr) : {out == r : Game.Rot}}
  (rr, ((%eo : M.Yes(takes(t, ts, _, True{}, item))
    M.right(P.same_rot(out, r), takes(t, ts, out, True{}, item), gh)), (%eo : M.Yes(C.same_stop(C.arrive(B.block_of(t), j, _, n), b))
    M.left(x, C.shallow(b), M.left(x && C.shallow(b), g || False{}, h)))))

def belt_side(m: Maybe<&2, Game.Rot>, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +b: C.Stop, +r: Game.Rot, +dr: Bool, +ed: {dr == False{} : Bool}, h: M.Yes(belt_way(m, t, ts, item, n, j, b, r, dr))) -> BeltStep(t, ts, item, n, j, b, m, r):
  match m:
    case None{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, b, None{}, r), M.clash(h))
    case Some{+out}:
      belt_out(t, ts, item, n, j, b, r, out, (%ed : M.Yes((C.same_stop(C.arrive(B.block_of(t), j, out, n), b) && C.shallow(b)) && ((P.same_rot(out, r) && takes(t, ts, out, True{}, item)) || _))
        h))

def conveyor_way(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +r: Game.Rot, h: M.Yes(by_side(m, B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, C.Stop{i, d, n}, j, v))) -> M.Yes(belt_way(m, t, ts, item, n, j, v, r, C.draws(B.Conveyor{}, t, item))):
  match m:
    case None{}:
      h
    case Some{out}:
      h

def titanium_way(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +r: Game.Rot, h: M.Yes(by_side(m, B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, C.Stop{i, d, n}, j, v))) -> M.Yes(belt_way(m, t, ts, item, n, j, v, r, C.draws(B.Titanium{}, t, item))):
  match m:
    case None{}:
      h
    case Some{out}:
      h

def armored_way(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +r: Game.Rot, h: M.Yes(by_side(m, B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, C.Stop{i, d, n}, j, v))) -> M.Yes(belt_way(m, t, ts, item, n, j, v, r, C.draws(B.Armored{}, t, item))):
  match m:
    case None{}:
      h
    case Some{out}:
      h

def belt_step(l: Game.Link, b: B.Block, +r: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +k: M.Yes(B.is_belt(b)), +h: M.Yes(hopped(B.outside(b, l, r, None{}), t, ts, item, C.Stop{i, d, n}, j, v))) ->
    BeltStep(t, ts, item, n, j, v, B.touching(B.outside(b, l, r, None{}), t), r):
  match l b:
    case Game.Link{+x, +y} B.Smelter{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Smelter{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Node{}:
      Empty.absurd(BeltStep(t, ts, item, n, j, v, B.touching(B.Tile{B.Node{}, x, y, r, None{}, None{}, Nil{}}, t), r), M.clash(k))
    case Game.Link{+x, +y} B.Conveyor{}:
      belt_side(B.touching(B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t), t, ts, item, n, j, v, r, C.draws(B.Conveyor{}, t, item), C.no_draw(B.Conveyor{}, t, item, {==}), conveyor_way(B.touching(B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t), x, y, t, ts, item, i, d, n, j, v, r, PF.or_false(by_side(B.touching(B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t), B.Tile{B.Conveyor{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, C.Stop{i, d, n}, j, v), h)))
    case Game.Link{+x, +y} B.Titanium{}:
      belt_side(B.touching(B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t), t, ts, item, n, j, v, r, C.draws(B.Titanium{}, t, item), C.no_draw(B.Titanium{}, t, item, {==}), titanium_way(B.touching(B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t), x, y, t, ts, item, i, d, n, j, v, r, PF.or_false(by_side(B.touching(B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t), B.Tile{B.Titanium{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, C.Stop{i, d, n}, j, v), h)))
    case Game.Link{+x, +y} B.Armored{}:
      belt_side(B.touching(B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t), t, ts, item, n, j, v, r, C.draws(B.Armored{}, t, item), C.no_draw(B.Armored{}, t, item, {==}), armored_way(B.touching(B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t), x, y, t, ts, item, i, d, n, j, v, r, PF.or_false(by_side(B.touching(B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t), B.Tile{B.Armored{}, x, y, r, None{}, None{}, Nil{}}, t, ts, item, C.Stop{i, d, n}, j, v), h)))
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

def dead_side(m: Maybe<&2, Game.Rot>, +p: B.Tile, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, g: @o:Game.Rot -> {C.gives(p, ts, i, d, o, item) == False{} : Bool}, +dr: {C.draws(B.block_of(p), t, item) == False{} : Bool},
  +h: M.Yes(by_side(m, p, t, ts, item, C.Stop{i, d, n}, j, v))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{+out}:
      +ge = {g(out) : {C.gives(p, ts, i, d, out, item) == False{} : Bool}}
      +x = C.same_stop(C.arrive(B.block_of(t), j, out, n), v) && C.shallow(v)
      +e = {M.right(x, (C.gives(p, ts, i, d, out, item) && takes(t, ts, out, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), t, item), h) : M.Yes((C.gives(p, ts, i, d, out, item) && takes(t, ts, out, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), t, item))}
      M.clash((%ge : M.Yes(_ && takes(t, ts, out, B.is_belt(B.block_of(p)), item))
        PF.or_false(C.gives(p, ts, i, d, out, item) && takes(t, ts, out, B.is_belt(B.block_of(p)), item), (%dr : M.Yes((C.gives(p, ts, i, d, out, item) && takes(t, ts, out, B.is_belt(B.block_of(p)), item)) || _)
          e))))

# The outside bridge has a valid link: then it hands on only there.
def span_step(l: Game.Link, b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +k: M.Yes(C.is_span(b)), +lk: M.Yes(Bool.not(C.no_way(B.link_way(ts, B.outside(b, l, r, to))))),
  +h: M.Yes(hopped(B.outside(b, l, r, to), t, ts, item, C.Stop{i, d, n}, j, v))) -> M.Yes(C.by_link(B.link_way(ts, B.outside(b, l, r, to)), v)):
  match l b:
    case Game.Link{+x, +y} B.Smelter{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Smelter{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Node{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Node{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Conveyor{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Conveyor{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Titanium{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Titanium{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Armored{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Armored{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Plastanium{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Plastanium{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Junction{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Junction{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Bridge{}:
      +p = {B.Tile{B.Bridge{}, x, y, r, None{}, to, Nil{}} : B.Tile}
      C.or_do(by_side(B.touching(p, t), p, t, ts, item, C.Stop{i, d, n}, j, v), C.by_link(B.link_way(ts, p), v) || False{}, M.Yes(C.by_link(B.link_way(ts, p), v)), h,
        a => Empty.absurd(M.Yes(C.by_link(B.link_way(ts, p), v)), dead_side(B.touching(p, t), p, t, ts, item, i, d, n, j, v, o => C.shut(C.no_way(B.link_way(ts, p)), B.bit(B.open_sides(ts, i), o), lk), C.no_draw(B.Bridge{}, t, item, {==}), a)),
        a => PF.or_false(C.by_link(B.link_way(ts, p), v), a))
    case Game.Link{+x, +y} B.Phase{}:
      +p = {B.Tile{B.Phase{}, x, y, r, None{}, to, Nil{}} : B.Tile}
      C.or_do(by_side(B.touching(p, t), p, t, ts, item, C.Stop{i, d, n}, j, v), C.by_link(B.link_way(ts, p), v) || False{}, M.Yes(C.by_link(B.link_way(ts, p), v)), h,
        a => Empty.absurd(M.Yes(C.by_link(B.link_way(ts, p), v)), dead_side(B.touching(p, t), p, t, ts, item, i, d, n, j, v, o => C.shut(C.no_way(B.link_way(ts, p)), B.bit(B.open_sides(ts, i), o), lk), C.no_draw(B.Phase{}, t, item, {==}), a)),
        a => PF.or_false(C.by_link(B.link_way(ts, p), v), a))
    case Game.Link{+x, +y} B.Sorter{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Sorter{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Inverted{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Inverted{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Router{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Router{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Distributor{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Distributor{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Overflow{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Overflow{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Underflow{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Underflow{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Unloader{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Unloader{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Driver{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Driver{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))
    case Game.Link{+x, +y} B.Void{}:
      Empty.absurd(M.Yes(C.by_link(B.link_way(ts, B.Tile{B.Void{}, x, y, r, None{}, to, Nil{}}), v)), M.clash(k))

def void_step(l: Game.Link, +r: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +h: M.Yes(hopped(B.outside(B.Void{}, l, r, None{}), t, ts, item, C.Stop{i, d, n}, j, v))) -> Empty:
  match l:
    case Game.Link{+x, +y}:
      +p = {B.Tile{B.Void{}, x, y, r, None{}, None{}, Nil{}} : B.Tile}
      dead_side(B.touching(p, t), p, t, ts, item, i, d, n, j, v, o => {==}, C.no_draw(B.Void{}, t, item, {==}), PF.or_false(by_side(B.touching(p, t), p, t, ts, item, C.Stop{i, d, n}, j, v), h))

# The step from p to a block that is no bridge: through a side, or a whole stack.
def Touch(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot) -> Type:
  (&o:Game.Rot -> (M.Yes(H.on_side(B.touching(p, q), o)) & M.Yes((C.gives(p, ts, i, d, o, item) && takes(q, ts, o, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), q, item)))) |
    (M.Yes(B.stack_block(B.block_of(p))) & M.Yes(H.on_side(B.touching(p, q), B.rot_of(p))))

def side_touch(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +em: {B.touching(p, q) == m : Maybe<&2, Game.Rot>}, +h: M.Yes(by_side(m, p, q, ts, item, C.Stop{i, d, n}, j, v))) -> Touch(p, q, ts, item, i, d):
  match m:
    case None{}:
      Empty.absurd(Touch(p, q, ts, item, i, d), M.clash(h))
    case Some{+o}:
      Inl{(o, ((%Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, q), Some{o}, em) : M.Yes(H.on_side(_, o))
        H.same_rot_self(o)), M.right(C.same_stop(C.arrive(B.block_of(q), j, o, n), v) && C.shallow(v), (C.gives(p, ts, i, d, o, item) && takes(q, ts, o, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), q, item), h)))}

def stacked_touch(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +j: Nat, +ej: C.At(ts, j, q), +a: M.Yes(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), j))) -> Touch(p, q, ts, item, i, d):
  Inr{(M.left(B.stack_block(B.block_of(p)), B.is_place(C.ahead_of(ts, p), j), a), C.stack_touch(C.ahead_of(ts, p), p, q, ts, j, ej, C.near_side(ts, p, B.rot_of(p)), M.right(B.stack_block(B.block_of(p)), B.is_place(C.ahead_of(ts, p), j), a)))}

def touch_ways(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +ej: C.At(ts, j, q), +ev: {C.at_of(v) == j : Nat}, +ns: {C.is_span(B.block_of(q)) == False{} : Bool}, +h: M.Yes(hopped(p, q, ts, item, C.Stop{i, d, n}, j, v))) -> Touch(p, q, ts, item, i, d):
  C.or_do(by_side(B.touching(p, q), p, q, ts, item, C.Stop{i, d, n}, j, v), C.by_link(B.link_way(ts, p), v) || C.by_stack(p, ts, j, v), Touch(p, q, ts, item, i, d), h,
    a => side_touch(B.touching(p, q), p, q, ts, item, i, d, n, j, v, {==}, a),
    b => C.or_do(C.by_link(B.link_way(ts, p), v), C.by_stack(p, ts, j, v), Touch(p, q, ts, item, i, d), b, a => Empty.absurd(Touch(p, q, ts, item, i, d), C.no_link_to(B.link_way(ts, p), p, q, ts, j, v, ej, ev, ns, {==}, a)),
      +a => stacked_touch(p, q, ts, item, i, d, j, ej, M.left(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), j), C.same_stop(C.Stop{j, Game.East{}, 0n}, v), a))))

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

def push_side(+p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +w: Game.Rot, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +b: B.Block, +k: M.Yes(B.is_belt(b)), ed: C.Edge(p, x, y, s, g, w),
  +c: M.Yes((C.gives(p, ts, i, d, w, item) && takes(B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}), ts, w, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}), item))) -> C.Pushes(p, x, y, g):
  (+a, v) = ed
  +q = B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{})
  +bl = B.is_belt(B.block_of(p))
  Empty.absurd(C.Pushes(p, x, y, g), M.clash(M.right(C.gives(p, ts, i, d, w, item), False{},
    (%refuses(C.spot_out(x, y, s, g), b, s, bl, ts, item, k) : M.Yes(C.gives(p, ts, i, d, w, item) && _)
      (%C.rot_true(w, s, M.left(P.same_rot(w, s), C.is_g1(g), a)) : M.Yes(C.gives(p, ts, i, d, w, item) && takes(q, ts, _, bl, item))
        PF.or_false(C.gives(p, ts, i, d, w, item) && takes(q, ts, w, bl, item), (%C.outside_draws(C.spot_out(x, y, s, g), b, B.back(s), None{}, B.block_of(p), item, C.belt_no_unloader(b, k)) : M.Yes((C.gives(p, ts, i, d, w, item) && takes(q, ts, w, bl, item)) || _)
          c)))))))

def push_in(+tiles: +List<B.Tile>, +ts: +List<B.Tile>, +i: Nat, +p: B.Tile, +e: C.At(B.shift(tiles), i, p), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +b: B.Block, +k: M.Yes(B.is_belt(b)), +item: M.Item, +d: Game.Rot, +o: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)),
  h: Touch(p, B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}), ts, item, i, d)) -> C.Pushes(p, x, y, g):
  match h:
    case Inl{a}:
      (+w, r) = a
      (t, c) = r
      push_side(p, x, y, s, g, w, ts, item, i, d, b, k, C.edge(tiles, i, p, e, x, y, s, g, w, b, B.back(s), C.belt_one(b, k), o, t), c)
    case Inr{a}:
      (+f, t) = a
      C.push_stack(p, x, y, s, g, B.rot_of(p), f, C.edge(tiles, i, p, e, x, y, s, g, B.rot_of(p), b, B.back(s), C.belt_one(b, k), o, t))

def let_go(+tiles: +List<B.Tile>, +ts: +List<B.Tile>, +i: Nat, +p: B.Tile, +e: C.At(B.shift(tiles), i, p), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +b: B.Block, +r: Game.Rot, +one: {B.size(b) == 1n : Nat}, +k: M.Yes(Bool.not(C.is_unloader(b))), +item: M.Item, +d: Game.Rot, +o: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)),
  h: Touch(p, B.outside(b, C.spot_out(x, y, s, g), r, None{}), ts, item, i, d)) -> C.Lets(p, ts, item, i, d, x, y, s):
  match h:
    case Inl{a}:
      (+w, z) = a
      (t, c) = z
      +q = B.outside(b, C.spot_out(x, y, s, g), r, None{})
      +tk = takes(q, ts, w, B.is_belt(B.block_of(p)), item)
      C.lets_side(p, x, y, s, g, w, ts, item, i, d, C.edge(tiles, i, p, e, x, y, s, g, w, b, r, one, o, t), M.left(C.gives(p, ts, i, d, w, item), tk,
        PF.or_false(C.gives(p, ts, i, d, w, item) && tk, (%C.outside_draws(C.spot_out(x, y, s, g), b, r, None{}, B.block_of(p), item, k) : M.Yes((C.gives(p, ts, i, d, w, item) && tk) || _)
          c))))
    case Inr{a}:
      (+f, t) = a
      C.lets_stack(p, x, y, s, g, B.rot_of(p), ts, item, i, d, f, C.edge(tiles, i, p, e, x, y, s, g, B.rot_of(p), b, r, one, o, t))

# ---- Helpers for the walk ----

def enters_from(ins: +List<P.Inlet>, n: Nat, +p: P.Inlet, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +e: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +h: M.Yes(let_in(C.find_at(ts, C.port_cell(C.in_x(p), C.in_y(p)), 0n), ts, B.back(C.in_side(p)), item, a))) ->
    M.Yes(enters(ins, ts, item, a)):
  match ins n:
    case Nil{} +n:
      Empty.absurd(M.Yes(False{}), C.no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +s, +i, +q}, +r} 0n:
      +pq = {C.inlet_eq(P.Inlet{x, y, s, i, q}, p, e) : {P.Inlet{x, y, s, i, q} == p : P.Inlet}}
      +qp = {Equal.sym(P.Inlet, P.Inlet{x, y, s, i, q}, p, pq) : {p == P.Inlet{x, y, s, i, q} : P.Inlet}}
      C.or_l(M.same_item(i, item) && let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a), enters(r, ts, item, a),
        M.joined(M.same_item(i, item), let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a), (%qp : M.Yes(M.same_item(C.in_item(_), item))
          si), (%qp : M.Yes(let_in(C.find_at(ts, C.port_cell(C.in_x(_), C.in_y(_)), 0n), ts, B.back(C.in_side(_)), item, a))
          h)))
    case Con{P.Inlet{+x, +y, +s, +i, +q}, +r} 1n++k:
      C.or_r(M.same_item(i, item) && let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), item, a), enters(r, ts, item, a), enters_from(r, k, p, ts, item, a, e, si, h))

def Begin(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: C.Stop) -> Type:
  M.Both(M.Yes(enters(ins, C.ground(tiles, ins, outs), item, b)), M.Yes(Nat.is_lt(C.at_of(b), B.tlen(B.shift(tiles))))) | C.Fresh(tiles, ins, outs, item, b)

def belt_takes(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +s: Game.Rot, +h: M.Yes(C.belt_spot(Some{B.Spot{i, t}}, s))) -> M.Yes(takes(t, ts, B.back(s), True{}, item)):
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

def begin_direct(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +b: C.Stop, +n: Nat, +p: P.Inlet, +e: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +bs: M.Yes(C.belt_spot(C.find_at(B.shift(tiles), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_side(p))),
  +fh: M.Yes(C.fed_here(B.spot_index(C.find_at(B.shift(tiles), C.port_cell(C.in_x(p), C.in_y(p)), 0n)), C.ground(tiles, ins, outs), B.back(C.in_side(p)), b)), h: C.Stand(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p))) -> M.Both(M.Yes(enters(ins, C.ground(tiles, ins, outs), item, b)), M.Yes(Nat.is_lt(C.at_of(b), B.tlen(B.shift(tiles))))):
  (+i, h1) = h
  (+t, h2) = h1
  (eu, h3) = h2
  (+eg, h4) = h3
  (c, h5) = h4
  (lt, h6) = h5
  (o, h7) = h6
  (+fu, fg) = h7
  +bt = {(%fu : M.Yes(C.belt_spot(_, C.in_side(p)))
    bs) : M.Yes(C.belt_spot(Some{B.Spot{i, t}}, C.in_side(p)))}
  +ar = {(%eg : M.Yes(C.fed_stop(_, i, B.back(C.in_side(p)), b))
    (%fu : M.Yes(C.fed_here(B.spot_index(_), C.ground(tiles, ins, outs), B.back(C.in_side(p)), b))
      fh)) : M.Yes(C.same_stop(C.arrive(B.block_of(t), i, B.back(C.in_side(p)), 0n), b))}
  +tk = {belt_takes(t, C.ground(tiles, ins, outs), item, i, C.in_side(p), bt) : M.Yes(takes(t, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item))}
  (enters_from(ins, n, p, C.ground(tiles, ins, outs), item, b, e, si, (%Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{i, t}}, fg) : M.Yes(let_in(_, C.ground(tiles, ins, outs), B.back(C.in_side(p)), item, b))
    M.joined(C.same_stop(C.arrive(B.block_of(t), i, B.back(C.in_side(p)), 0n), b), C.is_span(B.block_of(t)) || takes(t, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), ar, C.or_r(C.is_span(B.block_of(t)), takes(t, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), tk)))),
    (%Equal.sym(Nat, C.at_of(b), i, C.stop_at(B.block_of(t), i, B.back(C.in_side(p)), 0n, b, ar)) : M.Yes(Nat.is_lt(_, B.tlen(B.shift(tiles))))
      lt))

def begin_go(en: B.Entry, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +b: C.Stop, +n: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +i: M.Item, +q: Rate.Rate, +e: C.InAt(ins, n, P.Inlet{x, y, s, i, q}), +c: Nat, +ok: M.Yes(C.entry_ok(en, C.find_at(B.shift(tiles), C.port_cell(x, y), 0n), s)),
  +ex: {C.ext_in(B.shift(tiles), P.Inlet{x, y, s, i, q}) == C.ext(en, x, y, s) : Maybe<&2, B.Tile>}, ft: C.Fits(C.ext(en, x, y, s), C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), C.low(tiles, ins, outs), c), +h: M.Yes(M.same_item(B.lead_item(PF.led_lead(B.led(en, C.find_at(B.shift(tiles), C.port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), item) &&
    C.fed_here(C.lead_entry(PF.led_lead(B.led(en, C.find_at(B.shift(tiles), C.port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), C.ground(tiles, ins, outs), C.lead_dir(PF.led_lead(B.led(en, C.find_at(B.shift(tiles), C.port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), b))) -> Begin(tiles, ins, outs, item, b):
  match en:
    case B.Direct{}:
      +fh = C.fed_here(B.spot_index(C.find_at(B.shift(tiles), C.port_cell(x, y), 0n)), C.ground(tiles, ins, outs), B.back(s), b)
      Inl{begin_direct(tiles, ins, outs, w, item, b, n, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), ok, M.right(M.same_item(i, item), fh, h), C.stand_in(tiles, ins, outs, w, n, P.Inlet{x, y, s, i, q}, e))}
    case B.Pushed{+k}:
      +fh = C.fed_here(Some{c}, C.ground(tiles, ins, outs), B.back(s), b)
      Inr{C.begin_ext(tiles, ins, outs, item, b, n, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), c, C.in_tile(k, x, y, s), ex, ft, M.right(M.same_item(i, item), fh, h))}
    case B.Beamed{+k}:
      +fh = C.fed_here(Some{c}, C.ground(tiles, ins, outs), B.back(s), b)
      Inr{C.begin_ext(tiles, ins, outs, item, b, n, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), c, C.far_tile(k, x, y, s), ex, ft, M.right(M.same_item(i, item), fh, h))}

def begin_in(p: P.Inlet, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +b: C.Stop, +n: Nat, +e: C.InAt(ins, n, p), +c: Nat, ft: C.Fits(C.ext_in(B.shift(tiles), p), C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), C.low(tiles, ins, outs), c), +h: M.Yes(M.same_item(B.lead_item(C.lead_in(B.shift(tiles), p, c)), item) && C.fed_here(C.lead_entry(C.lead_in(B.shift(tiles), p, c)), C.ground(tiles, ins, outs), C.lead_dir(C.lead_in(B.shift(tiles), p, c)), b))) -> Begin(tiles, ins, outs, item, b):
  match p:
    case P.Inlet{+x, +y, +s, +i, +q}:
      begin_go(B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), s, q), tiles, ins, outs, w, item, b, n, x, y, s, i, q, e, c, C.entry_fine(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), s, q), {==}, ft, h)

def begin_lead(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +b: C.Stop, +l: B.Lead, +h: M.Yes(M.same_item(B.lead_item(l), item) && C.fed_here(C.lead_entry(l), C.ground(tiles, ins, outs), C.lead_dir(l), b)), f: C.Fed(tiles, ins, outs, l)) -> Begin(tiles, ins, outs, item, b):
  (+n, a) = f
  (+p, r) = a
  (+c, d) = r
  (+e, g) = d
  (+k, m) = g
  begin_in(p, tiles, ins, outs, w, item, b, n, e, c, m, (%k : M.Yes(M.same_item(B.lead_item(_), item) && C.fed_here(C.lead_entry(_), C.ground(tiles, ins, outs), C.lead_dir(_), b))
    h))

def begin_fed(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +b: C.Stop, h: C.FedBy(C.back_leads(tiles, ins), C.ground(tiles, ins, outs), item, b)) -> Begin(tiles, ins, outs, item, b):
  (+n, a) = h
  (+l, r) = a
  (+e, +g) = r
  begin_lead(tiles, ins, outs, w, item, b, l, g, C.lead_fed(tiles, ins, outs, n, l, e))

# Every start of a supply.
def begins(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +b: C.Stop, +h: M.Yes(C.fed_at(C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, b))) -> Begin(tiles, ins, outs, item, b):
  begin_fed(tiles, ins, outs, w, item, b, C.fed_lead(C.back_leads(tiles, ins), C.low(tiles, ins, outs), C.ground(tiles, ins, outs), item, b, h))

# ---- Steps, by the role of the block they start from ----

# From a belt outside an inlet.
def FromBelt(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +v: C.Stop, +x: Nat, +y: Nat, +s: Game.Rot) -> Data:
  M.Both(M.Yes(C.over_link(t, C.port_cell(x, y))), M.Both(M.Yes(takes(t, ts, B.back(s), True{}, item)), M.Yes(C.same_stop(C.arrive(B.block_of(t), j, B.back(s), n), v))))

def from_belt_go(+t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +v: C.Stop, +x: Nat, +y: Nat, +s: Game.Rot, +b: B.Block, +one: {B.size(b) == 1n : Nat}, h: BeltStep(t, ts, item, n, j, v, B.touching(C.in_tile(b, x, y, s), t), B.back(s))) -> FromBelt(t, ts, item, n, j, v, x, y, s):
  (+o, r) = h
  ((%C.near_cell(s, x, y) : M.Yes(C.over_link(t, _))
    C.fronts(s, C.G1{}, x, y, B.back(s), t, b, B.back(s), None{}, one, o)), r)

def from_belt(+b: B.Block, +k: M.Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +h: M.Yes(hopped(C.in_tile(b, x, y, s), t, ts, item, C.Stop{i, d, n}, j, v))) -> FromBelt(t, ts, item, n, j, v, x, y, s):
  from_belt_go(t, ts, item, n, j, v, x, y, s, b, C.belt_one(b, k), belt_step(C.spot_out(x, y, s, C.G1{}), b, B.back(s), t, ts, item, i, d, n, j, v, k, h))

def ahead_belt_go(+x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +r: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +n: Nat, +j: Nat, +v: C.Stop, h: BeltStep(t, ts, item, n, j, v, B.touching(B.outside(B.Conveyor{}, C.spot_out(x, y, s, g), r, None{}), t), r)) -> M.Yes(C.over_link(t, C.step_link(C.spot_out(x, y, s, g), r))):
  (+o, z) = h
  C.fronts(s, g, x, y, r, t, B.Conveyor{}, r, None{}, {==}, o)

def ahead_belt(+x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +r: Game.Rot, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +h: M.Yes(hopped(B.outside(B.Conveyor{}, C.spot_out(x, y, s, g), r, None{}), t, ts, item, C.Stop{i, d, n}, j, v))) -> M.Yes(C.over_link(t, C.step_link(C.spot_out(x, y, s, g), r))):
  ahead_belt_go(x, y, s, g, r, t, ts, item, n, j, v, belt_step(C.spot_out(x, y, s, g), B.Conveyor{}, r, t, ts, item, i, d, n, j, v, {==}, h))

# The conveyor outside an outlet hands to a sink.
def from_out_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +c: B.Tile, x: C.BeltOut(outs, C.ground(tiles, ins, outs), c), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +t: B.Tile, +ej: C.At(C.ground(tiles, ins, outs), j, t), +h: M.Yes(hopped(c, t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))) -> M.Yes(C.is_void(B.block_of(t))):
  (n0, a) = x
  (+o, a1) = a
  (e, a2) = a1
  (+eo, a3) = a2
  (+k, ek) = a3
  +eqt = {Equal.trans(B.Tile, c, C.out_tile(o), B.outside(B.Conveyor{}, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), C.G1{}), C.out_side(o), None{}), Equal.sym(B.Tile, C.out_tile(o), c, eo), C.out_same(o)) : {c == B.outside(B.Conveyor{}, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), C.G1{}), C.out_side(o), None{}) : B.Tile}}
  +ov = {ahead_belt(C.out_x(o), C.out_y(o), C.out_side(o), C.G1{}, C.out_side(o), t, C.ground(tiles, ins, outs), item, i, d, n, j, v, (%eqt : M.Yes(hopped(_, t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))
    h)) : M.Yes(C.over_link(t, C.step_link(C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), C.G1{}), C.out_side(o))))}
  (%C.same_tile(C.ground(tiles, ins, outs), k, j, C.void_tile(o, C.G2{}), t, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), C.G2{}), ek, ej, C.void_over(o), (%C.next_cell(C.out_side(o), C.out_x(o), C.out_y(o)) : M.Yes(C.over_link(t, _))
    ov), C.world_apart(tiles, ins, outs, w)) : M.Yes(C.is_void(B.block_of(_)))
    C.void_nv(o, C.G2{}))

def from_void(+c: B.Tile, +ts: +List<B.Tile>, +outs: +List<P.Outlet>, x: C.Voided(outs, c), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +t: B.Tile, +h: M.Yes(hopped(c, t, ts, item, C.Stop{i, d, n}, j, v))) -> Empty:
  (n0, a) = x
  (+o, a1) = a
  (+g, a2) = a1
  (e, eo) = a2
  void_step(C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), t, ts, item, i, d, n, j, v, (%Equal.trans(B.Tile, c, C.void_tile(o, g), B.outside(B.Void{}, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}), Equal.sym(B.Tile, C.void_tile(o, g), c, eo), C.void_same(o, g)) : M.Yes(hopped(_, t, ts, item, C.Stop{i, d, n}, j, v))
    h))

def from_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +a: C.All(tiles, ins, outs), +b: B.Block, +k: M.Yes(C.is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +i: Nat, +ei: C.At(C.ground(tiles, ins, outs), i, C.far_tile(b, x, y, s)), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +t: B.Tile, +item: M.Item, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +ej: C.At(C.ground(tiles, ins, outs), j, t), +ev: {C.at_of(v) == j : Nat},
  +h: M.Yes(hopped(C.far_tile(b, x, y, s), t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v)), st: C.Stand(tiles, ins, outs, x, y, s)) -> C.FromSpan(tiles, ins, outs, t, j, v, x, y):
  +q = {C.far_tile(b, x, y, s) : B.Tile}
  +sp = {(%Equal.sym(B.Block, B.block_of(q), b, C.outside_block(C.spot_out(x, y, s, C.G2{}), b, B.back(s), Some{C.port_cell(x, y)})) : M.Yes(C.is_span(_))
    k) : M.Yes(C.is_span(B.block_of(q)))}
  C.span_go(tiles, ins, outs, b, x, y, s, t, item, j, v, ej, ev, span_step(C.spot_out(x, y, s, C.G2{}), b, B.back(s), Some{C.port_cell(x, y)}, t, C.ground(tiles, ins, outs), item, i, d, n, j, v, k, C.link_sure(q, C.ground(tiles, ins, outs), C.is_span(B.block_of(q)), {==}, sp, C.linked_out(tiles, ins, outs, a, i, q, ei, ge)), h), st)

# ---- Into the supply belts: never ----

# The print hands nothing to a supply belt.
def own_supply(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +c: B.Tile, x: C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, outs), C.low(tiles, ins, outs), c), +item: M.Item, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +ej: C.At(C.ground(tiles, ins, outs), j, c), +ev: {C.at_of(v) == j : Nat}, +h: M.Yes(hopped(t, c, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))) -> Empty:
  (+n0, a) = x
  (+p, a1) = a
  (+ep, a2) = a1
  (+eq, a3) = a2
  +g = C.gap_of(C.entry_in(B.shift(tiles), p))
  +qe = {Equal.sym(B.Tile, C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), g), c, eq) : {c == C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), g) : B.Tile}}
  C.no_push(tiles, ins, outs, w, i, t, e, p, push_in(tiles, C.ground(tiles, ins, outs), i, t, e, C.in_x(p), C.in_y(p), C.in_side(p), g, B.Conveyor{}, {==}, item, d, C.looks(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p), C.stand_in(tiles, ins, outs, w, n0, p, ep)),
    touch_ways(t, C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), g), C.ground(tiles, ins, outs), item, i, d, n, j, v, (%qe : C.At(C.ground(tiles, ins, outs), j, _)
      ej), ev, (%Equal.sym(B.Block, B.block_of(C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), g)), B.Conveyor{}, C.outside_block(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.Conveyor{}, B.back(C.in_side(p)), None{})) : {C.is_span(_) == False{} : Bool}
        {==}), (%qe : M.Yes(hopped(t, _, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))
      h))))

# A supply belt hands to a block with a lower number than all supply belts.
def supply_low(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +c: B.Tile, x: C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, outs), C.low(tiles, ins, outs), c), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +t: B.Tile, +ej: C.At(C.ground(tiles, ins, outs), j, t), +h: M.Yes(hopped(c, t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))) -> M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))):
  (n0, a) = x
  (+p, a1) = a
  (ep, a2) = a1
  (+eq, a3) = a2
  (+k, a4) = a3
  (+u, a5) = a4
  (+ek, a6) = a5
  (+ov, lt) = a6
  +g = C.gap_of(C.entry_in(B.shift(tiles), p))
  (%C.one_block(C.ground(tiles, ins, outs), k, j, u, t, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.back(C.in_side(p))), ek, ej, ov,
    ahead_belt(C.in_x(p), C.in_y(p), C.in_side(p), g, B.back(C.in_side(p)), t, C.ground(tiles, ins, outs), item, i, d, n, j, v, (%Equal.sym(B.Tile, C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), g), c, eq) : M.Yes(hopped(_, t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))
      h)), C.world_apart(tiles, ins, outs, w)) : M.Yes(Nat.is_lt(_, C.low(tiles, ins, outs)))
    lt)

def belt_own_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +t: B.Tile, +item: M.Item, +n: Nat, +j: Nat, +v: C.Stop, +x: Nat, +y: Nat, +s: Game.Rot, +ej: C.At(C.ground(tiles, ins, outs), j, t), st: C.Stand(tiles, ins, outs, x, y, s), h: FromBelt(t, C.ground(tiles, ins, outs), item, n, j, v, x, y, s)) -> M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))):
  (+o, r) = h
  C.is_own(tiles, ins, outs, w, x, y, s, j, t, ej, o, st)

def belt_in_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +c: B.Tile, x: C.BeltIn(ins, c), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +t: B.Tile, +ej: C.At(C.ground(tiles, ins, outs), j, t), +h: M.Yes(hopped(c, t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))) -> M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))):
  (+n0, a) = x
  (+p, a1) = a
  (+ep, a2) = a1
  (+b, a3) = a2
  (+k, eq) = a3
  belt_own_go(tiles, ins, outs, w, t, item, n, j, v, C.in_x(p), C.in_y(p), C.in_side(p), ej, C.stand_in(tiles, ins, outs, w, n0, p, ep), from_belt(b, k, C.in_x(p), C.in_y(p), C.in_side(p), t, C.ground(tiles, ins, outs), item, i, d, n, j, v, (%Equal.sym(B.Tile, C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), c, eq) : M.Yes(hopped(_, t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))
    h)))

def span_in_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +c: B.Tile, x: C.SpanIn(ins, c), +item: M.Item, +i: Nat, +ei: C.At(C.ground(tiles, ins, outs), i, c), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +t: B.Tile, +ej: C.At(C.ground(tiles, ins, outs), j, t), +ev: {C.at_of(v) == j : Nat}, +h: M.Yes(hopped(c, t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))) -> M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles)))):
  (+n0, a) = x
  (+p, a1) = a
  (+ep, a2) = a1
  (+b, a3) = a2
  (+k, eq) = a3
  +qe = {Equal.sym(B.Tile, C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), c, eq) : {c == C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}}
  C.span_own_go(tiles, ins, outs, t, j, v, C.in_x(p), C.in_y(p), from_span(tiles, ins, outs, al, b, k, C.in_x(p), C.in_y(p), C.in_side(p), i, (%qe : C.At(C.ground(tiles, ins, outs), i, _)
    ei), ge, t, item, d, n, j, v, ej, ev, (%qe : M.Yes(hopped(_, t, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))
    h), C.stand_in(tiles, ins, outs, C.world(tiles, ins, outs, al), n0, p, ep)))

# ---- The next stop of a trail ----

def step_from(+ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +h: M.Yes(step(ts, item, a, b))) -> M.Yes(C.carries(ts, item, a)):
  +c = C.carries(ts, item, a) && C.carries(ts, item, b)
  M.left(C.carries(ts, item, a), C.carries(ts, item, b), M.left(c, hop(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, C.at_of(b), b), h))

def step_into(+ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +h: M.Yes(step(ts, item, a, b))) -> M.Yes(C.carries(ts, item, b)):
  +c = C.carries(ts, item, a) && C.carries(ts, item, b)
  M.right(C.carries(ts, item, a), C.carries(ts, item, b), M.left(c, hop(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, C.at_of(b), b), h))

def step_hop(+ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +p: B.Tile, +q: B.Tile, +ep: C.At(ts, C.at_of(a), p), +eq: C.At(ts, C.at_of(b), q), +h: M.Yes(step(ts, item, a, b))) -> M.Yes(hopped(p, q, ts, item, a, C.at_of(b), b)):
  +c = C.carries(ts, item, a) && C.carries(ts, item, b)
  (%eq : M.Yes(hop(Some{p}, _, ts, item, a, C.at_of(b), b))
    (%ep : M.Yes(hop(_, List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, C.at_of(b), b))
      M.right(c, hop(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, C.at_of(b), b), h)))

def calm_side(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, a: C.Stop, +j: Nat, +v: C.Stop, +h: M.Yes(by_side(m, p, q, ts, item, a, j, v))) -> M.Yes(C.calm(q, v)):
  match m a:
    case None{} +a:
      Empty.absurd(M.Yes(C.calm(q, v)), M.clash(h))
    case Some{+o} C.Stop{+i, +d, +n}:
      +x = C.same_stop(C.arrive(B.block_of(q), j, o, n), v)
      C.calm_arrive(B.block_of(q), j, o, n, v, M.left(x, C.shallow(v), M.left(x && C.shallow(v), (C.gives(p, ts, i, d, o, item) && takes(q, ts, o, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), q, item), h)))

def calm_hop(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +j: Nat, +v: C.Stop, +h: M.Yes(hopped(p, q, ts, item, a, j, v))) -> M.Yes(C.calm(q, v)):
  C.or_do(by_side(B.touching(p, q), p, q, ts, item, a, j, v), C.by_link(B.link_way(ts, p), v) || C.by_stack(p, ts, j, v), M.Yes(C.calm(q, v)), h, x => calm_side(B.touching(p, q), p, q, ts, item, a, j, v, x),
    y => C.or_do(C.by_link(B.link_way(ts, p), v), C.by_stack(p, ts, j, v), M.Yes(C.calm(q, v)), y, x => C.calm_link(B.link_way(ts, p), q, v, x), x => C.calm_body(q, j, v, M.right(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), j), C.same_stop(C.Stop{j, Game.East{}, 0n}, v), x))))

# A step to a stop v whose block is q.
def calm_step(+ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +v: C.Stop, +q: B.Tile, +eq: C.At(ts, C.at_of(v), q), +h: M.Yes(step(ts, item, a, v))) -> M.Yes(C.calm(q, v)):
  C.tile_do(List.get(&2, B.Tile, ts, C.at_of(a)), ts, C.at_of(a), item, {==}, step_from(ts, item, a, v, h), M.Yes(C.calm(q, v)), +p => +ep => calm_hop(p, q, ts, item, a, C.at_of(v), v, step_hop(ts, item, a, v, p, q, ep, eq, h)))

def Lives(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +r: +List<C.Stop>) -> Data:
  M.Yes(route(a <> r, on, ts, item) && C.start_at(C.last(a <> r), on, fs, ts, item))

def live_step(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +r: +List<C.Stop>, +h: Lives(on, fs, ts, item, a, b <> r)) -> M.Yes(along(on, ts, item, a, b)):
  M.left(along(on, ts, item, a, b), route(b <> r, on, ts, item), M.left(along(on, ts, item, a, b) && route(b <> r, on, ts, item), C.start_at(C.last(b <> r), on, fs, ts, item), h))

def live_rest(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +r: +List<C.Stop>, +h: Lives(on, fs, ts, item, a, b <> r)) -> Lives(on, fs, ts, item, b, r):
  +x = along(on, ts, item, a, b) && route(b <> r, on, ts, item)
  M.joined(route(b <> r, on, ts, item), C.start_at(C.last(b <> r), on, fs, ts, item), M.right(along(on, ts, item, a, b), route(b <> r, on, ts, item), M.left(x, C.start_at(C.last(b <> r), on, fs, ts, item), h)), M.right(x, C.start_at(C.last(b <> r), on, fs, ts, item), h))

# on: the list leaves through an outlet. Else it enters through an inlet for the item.
def gone(m: Maybe<&2, C.Stop>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+a}:
      match on:
        case True{}:
          C.leaves(outs, ts, a)
        case False{}:
          enters(ins, ts, item, a)

# A list from a, that stays in the print.
def Found(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: C.Stop) -> Type:
  &ys:+List<C.Stop> -> M.Both(M.Yes(route(a <> ys, on, C.ground(tiles, ins, outs), item) && C.stays(a <> ys, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)))), M.Yes(gone(C.last(a <> ys), on, ins, outs, C.ground(tiles, ins, outs), item)))

def found_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: C.Stop, +s: M.Yes(C.stay(a, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)))), +g: M.Yes(gone(Some{a}, on, ins, outs, C.ground(tiles, ins, outs), item))) -> Found(tiles, ins, outs, on, item, a):
  (Nil{}, (C.stays_more(a, Nil{}, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), s, {==}), g))

def found_cons(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: C.Stop, +b: C.Stop, +s: M.Yes(C.stay(a, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)))), +h: M.Yes(along(on, C.ground(tiles, ins, outs), item, a, b)), f: Found(tiles, ins, outs, on, item, b)) -> Found(tiles, ins, outs, on, item, a):
  (+ys, r) = f
  (+x, g) = r
  +ro = route(b <> ys, on, C.ground(tiles, ins, outs), item)
  +sy = C.stays(b <> ys, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)))
  (b <> ys, (M.joined(along(on, C.ground(tiles, ins, outs), item, a, b) && ro, C.stays(a <> (b <> ys), C.ground(tiles, ins, outs), B.tlen(B.shift(tiles))), M.joined(along(on, C.ground(tiles, ins, outs), item, a, b), ro, h, M.left(ro, sy, x)), C.stays_more(a, b <> ys, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), s, M.right(ro, sy, x))), g))

def begin_low(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: C.Stop, +item: M.Item, h: Begin(tiles, ins, outs, item, b)) -> M.Yes(Nat.is_lt(C.at_of(b), C.low(tiles, ins, outs))):
  match h:
    case Inl{x}:
      (e, lt) = x
      A.lt_le_trans(C.at_of(b), B.tlen(B.shift(tiles)), C.low(tiles, ins, outs), lt, C.low_high(tiles, ins, outs))
    case Inr{f}:
      C.both_a(M.Yes(Nat.is_lt(C.at_of(b), C.low(tiles, ins, outs))), M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), C.at_of(b))), C.fresh_at(tiles, ins, outs, item, b, f))

def before_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +b: C.Stop, +tb: B.Tile, +eb: C.At(C.ground(tiles, ins, outs), C.at_of(b), tb), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), C.at_of(b))), +nv: {C.is_void(B.block_of(tb)) == False{} : Bool}, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, tb, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(b), b)),
  +lo: M.Both(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), M.Yes(Nat.is_lt(i, C.low(tiles, ins, outs)))), k: C.BeltIn(ins, t) | (C.SpanIn(ins, t) | C.BeltOut(outs, C.ground(tiles, ins, outs), t))) -> Empty:
  match k:
    case Inl{z}:
      C.off(C.at_of(b), B.tlen(B.shift(tiles)), Empty, belt_in_own(tiles, ins, outs, C.world(tiles, ins, outs, al), t, z, item, i, d, n, C.at_of(b), b, tb, eb, h), nb)
    case Inr{Inl{z}}:
      C.off(C.at_of(b), B.tlen(B.shift(tiles)), Empty, span_in_own(tiles, ins, outs, al, t, z, item, i, e, C.both_a(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), M.Yes(Nat.is_lt(i, C.low(tiles, ins, outs))), lo), d, n, C.at_of(b), b, tb, eb, {==}, h), nb)
    case Inr{Inr{z}}:
      C.not_void(C.is_void(B.block_of(tb)), nv, from_out_belt(tiles, ins, outs, C.world(tiles, ins, outs, al), t, z, item, i, d, n, C.at_of(b), b, tb, eb, h))

def sup_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +c: C.Stop, +tc: B.Tile, +ec: C.At(C.ground(tiles, ins, outs), C.at_of(c), tc), +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), C.at_of(c))), x: C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, outs), C.low(tiles, ins, outs), tc), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, tc, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(c), c)),
  +lo: M.Both(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), M.Yes(Nat.is_lt(i, C.low(tiles, ins, outs)))), k: C.BeltIn(ins, t) | (C.SpanIn(ins, t) | C.BeltOut(outs, C.ground(tiles, ins, outs), t))) -> Empty:
  before_side(tiles, ins, outs, al, item, c, tc, ec, A.le_trans(B.tlen(B.shift(tiles)), C.low(tiles, ins, outs), C.at_of(c), C.low_high(tiles, ins, outs), hi), C.is_conveyor_supply(tc, tiles, ins, outs, x), i, d, n, t, e, h, lo, k)

def sup_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +c: C.Stop, +tc: B.Tile, +ec: C.At(C.ground(tiles, ins, outs), C.at_of(c), tc), +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), C.at_of(c))), x: C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, outs), C.low(tiles, ins, outs), tc), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, tc, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(c), c)), r: C.Role(tiles, ins, outs, i, t)) -> Empty:
  match r:
    case Inl{z}:
      (eu, lt) = z
      own_supply(tiles, ins, outs, C.world(tiles, ins, outs, al), i, t, eu, tc, x, item, d, n, C.at_of(c), c, ec, {==}, h)
    case Inr{Inl{z}}:
      (lo, k) = z
      sup_side(tiles, ins, outs, al, item, c, tc, ec, hi, x, i, d, n, t, e, h, lo, k)
    case Inr{Inr{Inl{z}}}:
      (hj, k) = z
      C.off(C.at_of(c), C.low(tiles, ins, outs), Empty, supply_low(tiles, ins, outs, C.world(tiles, ins, outs, al), t, k, item, i, d, n, C.at_of(c), c, tc, ec, h), hi)
    case Inr{Inr{Inr{k}}}:
      from_void(t, C.ground(tiles, ins, outs), outs, k, item, i, d, n, C.at_of(c), c, tc, h)

# No trail reaches a supply belt.
def never_supply(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +c: C.Stop, +tc: B.Tile, +ec: C.At(C.ground(tiles, ins, outs), C.at_of(c), tc), +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), C.at_of(c))), x: C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, outs), C.low(tiles, ins, outs), tc), +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, c, r)) -> Empty:
  match r:
    case Nil{}:
      C.off(C.at_of(c), C.low(tiles, ins, outs), Empty, begin_low(tiles, ins, outs, c, item, begins(tiles, ins, outs, C.world(tiles, ins, outs, al), item, c, l)), hi)
    case Con{C.Stop{+i, +d, +n}, +r2}:
      +h = {live_step(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, c, C.Stop{i, d, n}, r2, l) : M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, c))}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), i), C.ground(tiles, ins, outs), i, item, {==}, step_from(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, c, h), Empty, +t => +e => sup_go(tiles, ins, outs, al, item, c, tc, ec, hi, x, i, d, n, t, e, step_hop(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, c, t, tc, e, ec, h), C.role(tiles, ins, outs, C.world(tiles, ins, outs, al), i, t, e)))

# What comes before an outside block that is no sink: a block of the print.
def before_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +b: C.Stop, +tb: B.Tile, +eb: C.At(C.ground(tiles, ins, outs), C.at_of(b), tb), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), C.at_of(b))), +nv: {C.is_void(B.block_of(tb)) == False{} : Bool}, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t),
  +r: +List<C.Stop>, +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, r), +h: M.Yes(hopped(t, tb, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(b), b)), x: C.Role(tiles, ins, outs, i, t)) -> C.At(B.shift(tiles), i, t):
  match x:
    case Inl{z}:
      (eu, lt) = z
      eu
    case Inr{Inl{z}}:
      (lo, k) = z
      Empty.absurd(C.At(B.shift(tiles), i, t), before_side(tiles, ins, outs, al, item, b, tb, eb, nb, nv, i, d, n, t, e, h, lo, k))
    case Inr{Inr{Inl{z}}}:
      (hj, k) = z
      Empty.absurd(C.At(B.shift(tiles), i, t), never_supply(r, tiles, ins, outs, al, item, C.Stop{i, d, n}, t, e, hj, k, l))
    case Inr{Inr{Inr{k}}}:
      Empty.absurd(C.At(B.shift(tiles), i, t), from_void(t, C.ground(tiles, ins, outs), outs, k, item, i, d, n, C.at_of(b), b, tb, h))

# Where an outside block that is no sink has the item from.
def Source(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: C.Stop) -> Type:
  C.Fresh(tiles, ins, outs, item, b) | (&i:Nat -> (&d:Game.Rot -> (&n:Nat -> (&t:B.Tile -> (C.At(B.shift(tiles), i, t) & (M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, b)) & (M.Yes(C.calm(t, C.Stop{i, d, n})) & Found(tiles, ins, outs, False{}, item, C.Stop{i, d, n}))))))))

def source_pick(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: C.Stop, +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), C.at_of(b))), h: Begin(tiles, ins, outs, item, b)) -> Source(tiles, ins, outs, item, b):
  match h:
    case Inl{z}:
      (en, lt) = z
      C.off(C.at_of(b), B.tlen(B.shift(tiles)), Source(tiles, ins, outs, item, b), lt, nb)
    case Inr{f}:
      Inl{f}

def source_nil(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +b: C.Stop, +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, b, Nil{}), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), C.at_of(b)))) -> Source(tiles, ins, outs, item, b):
  source_pick(tiles, ins, outs, item, b, nb, begins(tiles, ins, outs, w, item, b, l))

def calm_back(r: +List<C.Stop>, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +v: C.Stop, +q: B.Tile, +eq: C.At(ts, C.at_of(v), q), +l: Lives(False{}, fs, ts, item, v, r)) -> M.Yes(C.calm(q, v)):
  match r:
    case Nil{}:
      C.calm_start(fs, ts, item, v, q, eq, l)
    case Con{+e, +r2}:
      calm_step(ts, item, e, v, q, eq, live_step(False{}, fs, ts, item, v, e, r2, l))

def source_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: C.Stop, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +r: +List<C.Stop>, +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, r), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, b)), +eu: C.At(B.shift(tiles), i, t),
  ih: @e:C.At(B.shift(tiles), i, t) -> Found(tiles, ins, outs, False{}, item, C.Stop{i, d, n})) -> Source(tiles, ins, outs, item, b):
  Inr{(i, (d, (n, (t, (eu, (h, (calm_back(r, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, t, e, l), ih(eu))))))))}

def source_cons(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +b: C.Stop, +tb: B.Tile, +eb: C.At(C.ground(tiles, ins, outs), C.at_of(b), tb), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +r: +List<C.Stop>, +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, r), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, b)),
  ih: @e:C.At(B.shift(tiles), i, t) -> Found(tiles, ins, outs, False{}, item, C.Stop{i, d, n}), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), C.at_of(b))), +nv: {C.is_void(B.block_of(tb)) == False{} : Bool}) -> Source(tiles, ins, outs, item, b):
  source_own(tiles, ins, outs, item, b, i, d, n, t, e, r, l, h, before_go(tiles, ins, outs, al, item, b, tb, eb, nb, nv, i, d, n, t, e, r, l, step_hop(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, b, t, tb, e, eb, h), C.role(tiles, ins, outs, C.world(tiles, ins, outs, al), i, t, e)), ih)

# From the outside block of an inlet for the item into the print.
def fresh_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +si: M.Yes(M.same_item(C.in_item(p), item)), h: FromBelt(ta, C.ground(tiles, ins, outs), item, 0n, C.at_of(a), a, C.in_x(p), C.in_y(p), C.in_side(p))) -> Found(tiles, ins, outs, False{}, item, a):
  (+o, r) = h
  (+tk, sa) = r
  +eg = {C.in_site(tiles, ins, outs, C.at_of(a), ta, ea) : C.At(C.ground(tiles, ins, outs), C.at_of(a), ta)}
  found_one(tiles, ins, outs, False{}, item, a, C.own_stay(tiles, ins, outs, a, ta, ea), enters_from(ins, n0, p, C.ground(tiles, ins, outs), item, a, ep, si, (%Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{C.at_of(a), ta}}, C.found_at(C.ground(tiles, ins, outs), C.at_of(a), ta, C.port_cell(C.in_x(p), C.in_y(p)), eg, o, C.world_apart(tiles, ins, outs, w))) : M.Yes(let_in(_, C.ground(tiles, ins, outs), B.back(C.in_side(p)), item, a))
    M.joined(C.same_stop(C.arrive(B.block_of(ta), C.at_of(a), B.back(C.in_side(p)), 0n), a), C.is_span(B.block_of(ta)) || takes(ta, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), sa, C.or_r(C.is_span(B.block_of(ta)), takes(ta, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), tk)))))

def fresh_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +si: M.Yes(M.same_item(C.in_item(p), item)), h: C.FromSpan(tiles, ins, outs, ta, C.at_of(a), a, C.in_x(p), C.in_y(p))) -> Found(tiles, ins, outs, False{}, item, a):
  (+sp, r) = h
  (+sa, r2) = r
  (+o, lt) = r2
  +eg = {C.in_site(tiles, ins, outs, C.at_of(a), ta, ea) : C.At(C.ground(tiles, ins, outs), C.at_of(a), ta)}
  found_one(tiles, ins, outs, False{}, item, a, C.own_stay(tiles, ins, outs, a, ta, ea), enters_from(ins, n0, p, C.ground(tiles, ins, outs), item, a, ep, si, (%Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{C.at_of(a), ta}}, C.found_at(C.ground(tiles, ins, outs), C.at_of(a), ta, C.port_cell(C.in_x(p), C.in_y(p)), eg, o, C.world_apart(tiles, ins, outs, w))) : M.Yes(let_in(_, C.ground(tiles, ins, outs), B.back(C.in_side(p)), item, a))
    M.joined(C.same_stop(C.arrive(B.block_of(ta), C.at_of(a), B.back(C.in_side(p)), 0n), a), C.is_span(B.block_of(ta)) || takes(ta, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item),
      (%Equal.sym(C.Stop, C.arrive(B.block_of(ta), C.at_of(a), B.back(C.in_side(p)), 0n), C.body(C.at_of(a)), C.span_arrive(B.block_of(ta), sp, C.at_of(a), B.back(C.in_side(p)))) : M.Yes(C.same_stop(_, a))
        sa), C.or_l(C.is_span(B.block_of(ta)), takes(ta, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), sp)))))

def fresh_belt_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +h: M.Yes(hopped(t, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a)), +cb: M.Yes(C.calm(t, C.Stop{i, d, n})),
  +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +b: B.Block, +k: M.Yes(B.is_belt(b)), +eq: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> Found(tiles, ins, outs, False{}, item, a):
  +qe = {Equal.sym(B.Tile, C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), t, eq) : {t == C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}}
  +st = {(%eq : M.Yes(C.settled(B.block_of(_)))
    (%Equal.sym(B.Block, B.block_of(C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p))), b, C.in_block(b, C.in_x(p), C.in_y(p), C.in_side(p))) : M.Yes(C.settled(_))
      C.kind_a(b, C.belt_kind(b, k)))) : M.Yes(C.settled(B.block_of(t)))}
  +dn = {Equal.cong(C.Stop, Nat, C.deep_of, C.Stop{i, d, n}, C.body(i), Equal.sym(C.Stop, C.body(i), C.Stop{i, d, n}, C.calm_is(t, C.Stop{i, d, n}, cb, st))) : {n == 0n : Nat}}
  fresh_belt(tiles, ins, outs, w, item, a, ta, ea, n0, p, ep, si, (%dn : FromBelt(ta, C.ground(tiles, ins, outs), item, _, C.at_of(a), a, C.in_x(p), C.in_y(p), C.in_side(p))
    from_belt(b, k, C.in_x(p), C.in_y(p), C.in_side(p), ta, C.ground(tiles, ins, outs), item, i, d, n, C.at_of(a), a, (%qe : M.Yes(hopped(_, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a))
      h))))

def fresh_span_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)),
  +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +b: B.Block, +k: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> Found(tiles, ins, outs, False{}, item, a):
  +qe = {Equal.sym(B.Tile, C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), t, eq) : {t == C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}}
  fresh_span(tiles, ins, outs, C.world(tiles, ins, outs, al), item, a, ta, ea, n0, p, ep, si, from_span(tiles, ins, outs, al, b, k, C.in_x(p), C.in_y(p), C.in_side(p), i, (%qe : C.At(C.ground(tiles, ins, outs), i, _)
    e), nb, ta, item, d, n, C.at_of(a), a, C.in_site(tiles, ins, outs, C.at_of(a), ta, ea), {==}, (%qe : M.Yes(hopped(_, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a))
    h), C.stand_in(tiles, ins, outs, C.world(tiles, ins, outs, al), n0, p, ep)))

def fresh_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a)), +cb: M.Yes(C.calm(t, C.Stop{i, d, n})), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)),
  +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +si: M.Yes(M.same_item(C.in_item(p), item)), x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Found(tiles, ins, outs, False{}, item, a):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+k, eq) = z1
      fresh_belt_in(tiles, ins, outs, C.world(tiles, ins, outs, al), item, a, ta, ea, i, d, n, t, h, cb, n0, p, ep, si, b, k, eq)
    case Inr{z}:
      (+b, z1) = z
      (+k, eq) = z1
      fresh_span_in(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, n0, p, ep, si, b, k, eq)

def fresh_same(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)),
  +n0: Nat, +p: P.Inlet, +c: Nat, +q: B.Tile, +ep: C.InAt(ins, n0, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +eq: {C.ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>}, +ec: C.At(C.ground(tiles, ins, outs), c, q), +sa: M.Yes(C.same_stop(C.arrive(B.block_of(q), c, B.back(C.in_side(p)), 0n), C.Stop{i, d, n}))) -> Found(tiles, ins, outs, False{}, item, a):
  +qt = {C.at_same(C.ground(tiles, ins, outs), i, q, t, (%Equal.sym(Nat, i, c, C.stop_at(B.block_of(q), c, B.back(C.in_side(p)), 0n, C.Stop{i, d, n}, sa)) : C.At(C.ground(tiles, ins, outs), _, q)
    ec), e) : {q == t : B.Tile}}
  fresh_ext(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, (%qt : M.Yes(C.calm(_, C.Stop{i, d, n}))
    C.calm_arrive(B.block_of(q), c, B.back(C.in_side(p)), 0n, C.Stop{i, d, n}, sa)), nb, n0, p, ep, si, C.ext_ways(p, B.shift(tiles), t, (%qt : {C.ext_in(B.shift(tiles), p) == Some{_} : Maybe<&2, B.Tile>}
      eq)))

def fresh_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(hopped(t, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), f: C.Fresh(tiles, ins, outs, item, C.Stop{i, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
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

def push_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +eu: C.At(B.shift(tiles), i, t), +item: M.Item, +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +b: B.Block, +k: M.Yes(B.is_belt(b)), +v: C.Stop, +ev: C.At(C.ground(tiles, ins, outs), C.at_of(v), C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p))),
  +h: M.Yes(hopped(t, C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(v), v))) -> C.Pushes(t, C.in_x(p), C.in_y(p), C.G1{}):
  push_in(tiles, C.ground(tiles, ins, outs), i, t, eu, C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}, b, k, item, d, C.looks(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p), C.stand_in(tiles, ins, outs, w, n0, p, ep)),
    touch_ways(t, C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), C.ground(tiles, ins, outs), item, i, d, n, C.at_of(v), v, ev, {==}, (%Equal.sym(B.Block, B.block_of(C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p))), b, C.in_block(b, C.in_x(p), C.in_y(p), C.in_side(p))) : {C.is_span(_) == False{} : Bool}
      C.belt_no_span(b, k)), h))

def back_loop(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(C.ground(tiles, ins, outs), C.at_of(a), ta), +ca: M.Yes(C.calm(ta, a)), +j: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), j, t), +c: M.Yes(C.calm(t, C.Stop{j, d, n})), +x: Nat, +y: Nat, +s: Game.Rot, +m: Nat, ps: C.Pushes(t, x, y, C.G1{}),
  h: FromBelt(ta, C.ground(tiles, ins, outs), item, m, C.at_of(a), a, x, y, s), f: Found(tiles, ins, outs, False{}, item, C.Stop{j, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
  (g, r) = ps
  (+k, o) = r
  (oa, r2) = h
  (%C.loop_same(tiles, ins, outs, w, x, y, j, t, e, C.Stop{j, d, n}, {==}, c, k, o, a, ta, ea, ca, oa) : Found(tiles, ins, outs, False{}, item, _)
    f)

def back_belt_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +b: B.Block, +k: M.Yes(B.is_belt(b)),
  +eq: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +eg: C.At(C.ground(tiles, ins, outs), C.at_of(a), ta), +hp: M.Yes(hopped(t, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a)), x: Source(tiles, ins, outs, item, C.Stop{i, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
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
      +qe = {Equal.sym(B.Tile, C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), t, eq) : {t == C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}}
      +w = C.world(tiles, ins, outs, al)
      +eg2 = {C.in_site(tiles, ins, outs, j, t2, e2) : C.At(C.ground(tiles, ins, outs), j, t2)}
      back_loop(tiles, ins, outs, w, item, a, ta, eg, calm_step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a, ta, eg, h), j, d2, n2, t2, eg2, c2, C.in_x(p), C.in_y(p), C.in_side(p), n, push_of(tiles, ins, outs, w, j, d2, n2, t2, e2, item, n0, p, ep, b, k, C.Stop{i, d, n}, (%qe : C.At(C.ground(tiles, ins, outs), i, _)
        e), (%qe : M.Yes(hopped(t2, _, C.ground(tiles, ins, outs), item, C.Stop{j, d2, n2}, i, C.Stop{i, d, n}))
          step_hop(C.ground(tiles, ins, outs), item, C.Stop{j, d2, n2}, C.Stop{i, d, n}, t2, t, eg2, e, h2))),
        from_belt(b, k, C.in_x(p), C.in_y(p), C.in_side(p), ta, C.ground(tiles, ins, outs), item, i, d, n, C.at_of(a), a, (%qe : M.Yes(hopped(_, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a))
          hp)), f2)

def back_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +b: B.Block, +k: M.Yes(B.is_belt(b)),
  +eq: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, x: Source(tiles, ins, outs, item, C.Stop{i, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
  +eg = {C.in_site(tiles, ins, outs, C.at_of(a), ta, ea) : C.At(C.ground(tiles, ins, outs), C.at_of(a), ta)}
  +hp = {step_hop(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a, t, ta, e, eg, h) : M.Yes(hopped(t, ta, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, C.at_of(a), a))}
  back_belt_on(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, n0, p, ep, b, k, eq, eg, hp, x)

def back_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +sp: M.Yes(C.is_span(B.block_of(t))), x: Source(tiles, ins, outs, item, C.Stop{i, d, n})) -> Found(tiles, ins, outs, False{}, item, a):
  match x:
    case Inl{f}:
      fresh_go(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, step_hop(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a, t, ta, e, C.in_site(tiles, ins, outs, C.at_of(a), ta, ea), h), nb, f)
    case Inr{z}:
      (+j, z1) = z
      (+d2, z2) = z1
      (+n2, z3) = z2
      (t2, z4) = z3
      (e2, z5) = z4
      (h2, z6) = z5
      (c2, f2) = z6
      found_cons(tiles, ins, outs, False{}, item, a, C.Stop{i, d, n}, C.own_stay(tiles, ins, outs, a, ta, ea), h, found_cons(tiles, ins, outs, False{}, item, C.Stop{i, d, n}, C.Stop{j, d2, n2}, C.span_stay(tiles, ins, outs, i, d, n, t, e, sp), h2, f2))

def Asks(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile) -> Type:
  @nb:M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)) -> @nv:{C.is_void(B.block_of(t)) == False{} : Bool} -> Source(tiles, ins, outs, item, C.Stop{i, d, n})

def back_belt_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), src: Asks(tiles, ins, outs, item, i, d, n, t),
  +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +b: B.Block, +k: M.Yes(B.is_belt(b)), +eq: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> Found(tiles, ins, outs, False{}, item, a):
  back_belt(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, n0, p, ep, b, k, eq, src(nb)(C.in_solid(b, k, C.in_x(p), C.in_y(p), C.in_side(p), t, eq)))

def back_span_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), src: Asks(tiles, ins, outs, item, i, d, n, t),
  +p: P.Inlet, +b: B.Block, +k: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> Found(tiles, ins, outs, False{}, item, a):
  back_span(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, nb, C.far_spans(b, k, C.in_x(p), C.in_y(p), C.in_side(p), t, eq), src(nb)(C.far_solid(b, k, C.in_x(p), C.in_y(p), C.in_side(p), t, eq)))

def back_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a)), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), src: Asks(tiles, ins, outs, item, i, d, n, t),
  x: C.BeltIn(ins, t) | (C.SpanIn(ins, t) | C.BeltOut(outs, C.ground(tiles, ins, outs), t))) -> Found(tiles, ins, outs, False{}, item, a):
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
      Empty.absurd(Found(tiles, ins, outs, False{}, item, a), C.own_sink(tiles, ins, outs, C.world(tiles, ins, outs, al), C.at_of(a), ta, ea, from_out_belt(tiles, ins, outs, C.world(tiles, ins, outs, al), t, z, item, i, d, n, C.at_of(a), a, ta, C.in_site(tiles, ins, outs, C.at_of(a), ta, ea), step_hop(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a, t, ta, e, C.in_site(tiles, ins, outs, C.at_of(a), ta, ea), h))))

def back_turn(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a)), +r: +List<C.Stop>, +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, r),
  ih: @e:C.At(B.shift(tiles), i, t) -> Found(tiles, ins, outs, False{}, item, C.Stop{i, d, n}), src: Asks(tiles, ins, outs, item, i, d, n, t), x: C.Role(tiles, ins, outs, i, t)) -> Found(tiles, ins, outs, False{}, item, a):
  match x:
    case Inl{z}:
      (eu, lt) = z
      found_cons(tiles, ins, outs, False{}, item, a, C.Stop{i, d, n}, C.own_stay(tiles, ins, outs, a, ta, ea), h, ih(eu))
    case Inr{Inl{z}}:
      (lo, k) = z
      back_side(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, C.both_a(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), M.Yes(Nat.is_lt(i, C.low(tiles, ins, outs))), lo), src, k)
    case Inr{Inr{Inl{z}}}:
      (hj, k) = z
      Empty.absurd(Found(tiles, ins, outs, False{}, item, a), never_supply(r, tiles, ins, outs, al, item, C.Stop{i, d, n}, t, e, hj, k, l))
    case Inr{Inr{Inr{k}}}:
      Empty.absurd(Found(tiles, ins, outs, False{}, item, a), from_void(t, C.ground(tiles, ins, outs), outs, k, item, i, d, n, C.at_of(a), a, ta, step_hop(C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, a, t, ta, e, C.in_site(tiles, ins, outs, C.at_of(a), ta, ea), h)))

def back_end_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), h: Begin(tiles, ins, outs, item, a)) -> Found(tiles, ins, outs, False{}, item, a):
  match h:
    case Inl{z}:
      (en, lt) = z
      found_one(tiles, ins, outs, False{}, item, a, C.own_stay(tiles, ins, outs, a, ta, ea), en)
    case Inr{f}:
      C.off(C.at_of(a), B.tlen(B.shift(tiles)), Found(tiles, ins, outs, False{}, item, a), C.at_short(B.shift(tiles), C.at_of(a), ta, ea), C.both_b(M.Yes(Nat.is_lt(C.at_of(a), C.low(tiles, ins, outs))), M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), C.at_of(a))), C.fresh_at(tiles, ins, outs, item, a, f)))

def back_end(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, Nil{})) -> Found(tiles, ins, outs, False{}, item, a):
  back_end_go(tiles, ins, outs, item, a, ta, ea, begins(tiles, ins, outs, C.world(tiles, ins, outs, al), item, a, l))

# A trail of a supply gives a list from a back to an inlet.
def back_walk(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +item: M.Item, +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, r)) -> Found(tiles, ins, outs, False{}, item, a):
  match r:
    case Nil{}:
      back_end(tiles, ins, outs, al, item, a, ta, ea, l)
    case Con{C.Stop{+i, +d, +n}, r1}:
      match r1:
        case Nil{}:
          +b = {C.Stop{i, d, n} : C.Stop}
          +h = {live_step(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, Nil{}, l) : M.Yes(step(C.ground(tiles, ins, outs), item, b, a))}
          +lb = {live_rest(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, Nil{}, l) : Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, b, Nil{})}
          C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), i), C.ground(tiles, ins, outs), i, item, {==}, step_from(C.ground(tiles, ins, outs), item, b, a, h), Found(tiles, ins, outs, False{}, item, a), +t => +e => back_turn(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, Nil{}, lb,
            +eu => back_end(tiles, ins, outs, al, item, b, t, eu, lb), +nb => +nv => source_nil(tiles, ins, outs, C.world(tiles, ins, outs, al), item, b, lb, nb), C.role(tiles, ins, outs, C.world(tiles, ins, outs, al), i, t, e)))
        case Con{C.Stop{+i2, +d2, +n2}, +r2}:
          +b = {C.Stop{i, d, n} : C.Stop}
          +c = {C.Stop{i2, d2, n2} : C.Stop}
          +h = {live_step(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, c <> r2, l) : M.Yes(step(C.ground(tiles, ins, outs), item, b, a))}
          +lb = {live_rest(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, c <> r2, l) : Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, b, c <> r2)}
          +h2 = {live_step(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, b, c, r2, lb) : M.Yes(step(C.ground(tiles, ins, outs), item, c, b))}
          +lc = {live_rest(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, b, c, r2, lb) : Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, c, r2)}
          C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), i), C.ground(tiles, ins, outs), i, item, {==}, step_from(C.ground(tiles, ins, outs), item, b, a, h), Found(tiles, ins, outs, False{}, item, a), +t => +e => back_turn(tiles, ins, outs, al, item, a, ta, ea, i, d, n, t, e, h, c <> r2, lb,
            +eu => back_walk(C.Stop{i2, d2, n2} <> r2, tiles, ins, outs, al, item, b, t, eu, lb),
            +nb => +nv => C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), i2), C.ground(tiles, ins, outs), i2, item, {==}, step_from(C.ground(tiles, ins, outs), item, c, b, h2), Source(tiles, ins, outs, item, b), +t2 => +e2 => source_cons(tiles, ins, outs, al, item, b, t, e, i2, d2, n2, t2, e2, r2, lc, h2, +eu2 => back_walk(r2, tiles, ins, outs, al, item, c, t2, eu2, lc), nb, nv)), C.role(tiles, ins, outs, C.world(tiles, ins, outs, al), i, t, e)))

# ---- The walk out to an outlet ----

# The stop after an outside block that is no sink.
def Then(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: C.Stop) -> Type:
  &i:Nat -> (&d:Game.Rot -> (&n:Nat -> (&t:B.Tile -> (C.At(C.ground(tiles, ins, outs), i, t) & (M.Yes(step(C.ground(tiles, ins, outs), M.Silicon{}, b, C.Stop{i, d, n})) &
    (@e:C.At(B.shift(tiles), i, t) -> @c:M.Yes(C.calm(t, C.Stop{i, d, n})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n})))))))

def Later(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: C.Stop, +t: B.Tile) -> Type:
  @nv:{C.is_void(B.block_of(t)) == False{} : Bool} -> Then(tiles, ins, outs, b)

def out_loop(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +ca: M.Yes(C.calm(ta, a)), +j: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), j, t), +c: M.Yes(C.calm(t, C.Stop{j, d, n})), +x: Nat, +y: Nat, +s: Game.Rot, +m: Nat, ps: C.Pushes(ta, x, y, C.G1{}),
  h: FromBelt(t, C.ground(tiles, ins, outs), M.Silicon{}, m, j, C.Stop{j, d, n}, x, y, s), ih: @e:C.At(B.shift(tiles), j, t) -> @c:M.Yes(C.calm(t, C.Stop{j, d, n})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{j, d, n})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, a):
  (g, r) = ps
  (+k, o1) = r
  (+oa, r2) = h
  +o = {o1 : M.Yes(C.over_link(ta, C.port_cell(x, y)))}
  +eg = {C.in_site(tiles, ins, outs, C.at_of(a), ta, ea) : C.At(C.ground(tiles, ins, outs), C.at_of(a), ta)}
  +ij = {C.one_block(C.ground(tiles, ins, outs), C.at_of(a), j, ta, t, C.port_cell(x, y), eg, e, o, oa, C.world_apart(tiles, ins, outs, w)) : {C.at_of(a) == j : Nat}}
  +tt = {C.same_tile(C.ground(tiles, ins, outs), C.at_of(a), j, ta, t, C.port_cell(x, y), eg, e, o, oa, C.world_apart(tiles, ins, outs, w)) : {ta == t : B.Tile}}
  +av = {C.loop_same(tiles, ins, outs, w, x, y, C.at_of(a), ta, eg, a, {==}, ca, k, o, C.Stop{j, d, n}, t, e, c, oa) : {a == C.Stop{j, d, n} : C.Stop}}
  (%Equal.sym(C.Stop, a, C.Stop{j, d, n}, av) : Found(tiles, ins, outs, True{}, M.Silicon{}, _)
    ih((%ij : C.At(B.shift(tiles), _, t)
      (%tt : C.At(B.shift(tiles), C.at_of(a), _)
        ea)))(c))

def belt_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, b: C.Stop, +k0: B.Block, +k: M.Yes(B.is_belt(k0)), +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +j: Nat, +v: C.Stop, +h: M.Yes(hopped(C.in_tile(k0, x, y, s), t, C.ground(tiles, ins, outs), M.Silicon{}, b, j, v))) -> FromBelt(t, C.ground(tiles, ins, outs), M.Silicon{}, C.deep_of(b), j, v, x, y, s):
  match b:
    case C.Stop{+i, +d, +n}:
      from_belt(k0, k, x, y, s, t, C.ground(tiles, ins, outs), M.Silicon{}, i, d, n, j, v, h)

def out_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: C.At(B.shift(tiles), i, ta), +ca: M.Yes(C.calm(ta, C.Stop{i, d, n})), +b: C.Stop, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), C.at_of(b), t), +hp: M.Yes(hopped(ta, t, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.at_of(b), b)),
  +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +k0: B.Block, +k: M.Yes(B.is_belt(k0)), +eq: {C.in_tile(k0, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, h: Then(tiles, ins, outs, b)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}):
  (+j, z1) = h
  (+d2, z2) = z1
  (+n2, z3) = z2
  (+t2, z4) = z3
  (+e2, z5) = z4
  (+h2, ih) = z5
  +qe = {Equal.sym(B.Tile, C.in_tile(k0, C.in_x(p), C.in_y(p), C.in_side(p)), t, eq) : {t == C.in_tile(k0, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}}
  +w = C.world(tiles, ins, outs, al)
  out_loop(tiles, ins, outs, w, C.Stop{i, d, n}, ta, ea, ca, j, d2, n2, t2, e2, calm_step(C.ground(tiles, ins, outs), M.Silicon{}, b, C.Stop{j, d2, n2}, t2, e2, h2), C.in_x(p), C.in_y(p), C.in_side(p), C.deep_of(b),
    push_of(tiles, ins, outs, w, i, d, n, ta, ea, M.Silicon{}, n0, p, ep, k0, k, b, (%qe : C.At(C.ground(tiles, ins, outs), C.at_of(b), _)
      e), (%qe : M.Yes(hopped(ta, _, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.at_of(b), b))
        hp)), belt_on(tiles, ins, outs, b, k0, k, C.in_x(p), C.in_y(p), C.in_side(p), t2, j, C.Stop{j, d2, n2}, (%qe : M.Yes(hopped(_, t2, C.ground(tiles, ins, outs), M.Silicon{}, b, j, C.Stop{j, d2, n2}))
          step_hop(C.ground(tiles, ins, outs), M.Silicon{}, b, C.Stop{j, d2, n2}, t, t2, e, e2, h2))), ih)

def out_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), M.Silicon{}, a, C.Stop{i, d, n})), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)), +sp: M.Yes(C.is_span(B.block_of(t))), k: C.SpanIn(ins, t), th: Then(tiles, ins, outs, C.Stop{i, d, n})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, a):
  (+j, z1) = th
  (+d2, z2) = z1
  (+n2, z3) = z2
  (+t2, z4) = z3
  (+e2, z5) = z4
  (+h2, ih) = z5
  +lt = {span_in_own(tiles, ins, outs, al, t, k, M.Silicon{}, i, e, nb, d, n, j, C.Stop{j, d2, n2}, t2, e2, {==}, step_hop(C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.Stop{j, d2, n2}, t, t2, e, e2, h2)) : M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles))))}
  found_cons(tiles, ins, outs, True{}, M.Silicon{}, a, C.Stop{i, d, n}, C.own_stay(tiles, ins, outs, a, ta, ea), h, found_cons(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}, C.Stop{j, d2, n2}, C.span_stay(tiles, ins, outs, i, d, n, t, e, sp), h2,
    ih(C.low_at(B.shift(tiles), j, C.rim_of(tiles, ins, outs), t2, e2, lt))(calm_step(C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.Stop{j, d2, n2}, t2, e2, h2))))

# Silicon that is handed to the outside of an outlet leaves the print there.
def out_done(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: C.At(B.shift(tiles), i, ta), +n0: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n0, o), h: C.Lets(ta, C.ground(tiles, ins, outs), M.Silicon{}, i, d, C.out_x(o), C.out_y(o), C.out_side(o))) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}):
  (+g, v) = h
  found_one(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}, C.own_stay(tiles, ins, outs, C.Stop{i, d, n}, ta, ea), C.leaves_from(outs, n0, o, C.ground(tiles, ins, outs), C.Stop{i, d, n}, eo,
    (%Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.out_x(o), C.out_y(o)), 0n), Some{B.Spot{i, ta}}, C.found_at(C.ground(tiles, ins, outs), i, ta, C.port_cell(C.out_x(o), C.out_y(o)), C.in_site(tiles, ins, outs, i, ta, ea), v, C.world_apart(tiles, ins, outs, w))) : M.Yes(C.let_out(_, C.ground(tiles, ins, outs), C.out_side(o), C.Stop{i, d, n}))
      M.joined(Nat.is_eq(i, i), C.gives(ta, C.ground(tiles, ins, outs), i, d, C.out_side(o), M.Silicon{}), C.nat_same(i), g))))

def out_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: C.At(B.shift(tiles), i, ta), +n0: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n0, o), +g: C.Gap, +b0: B.Block, +one: {B.size(b0) == 1n : Nat}, +nu: M.Yes(Bool.not(C.is_unloader(b0))), +ns: {C.is_span(b0) == False{} : Bool}, +b: C.Stop, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), C.at_of(b), t),
  +hp: M.Yes(hopped(ta, t, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.at_of(b), b)), +qe: {t == B.outside(b0, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) : B.Tile}) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}):
  +q = {B.outside(b0, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) : B.Tile}
  out_done(tiles, ins, outs, w, i, d, n, ta, ea, n0, o, eo, let_go(tiles, C.ground(tiles, ins, outs), i, ta, ea, C.out_x(o), C.out_y(o), C.out_side(o), g, b0, C.out_side(o), one, nu, M.Silicon{}, d, C.looks(tiles, ins, outs, C.out_x(o), C.out_y(o), C.out_side(o), C.stand_out(tiles, ins, outs, w, n0, o, eo)),
    touch_ways(ta, q, C.ground(tiles, ins, outs), M.Silicon{}, i, d, n, C.at_of(b), b, (%qe : C.At(C.ground(tiles, ins, outs), C.at_of(b), _)
      e), {==}, (%Equal.sym(B.Block, B.block_of(q), b0, C.outside_block(C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), b0, C.out_side(o), None{})) : {C.is_span(_) == False{} : Bool}
        ns), (%qe : M.Yes(hopped(ta, _, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.at_of(b), b))
      hp))))

def out_belt_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: C.At(B.shift(tiles), i, ta), +ca: M.Yes(C.calm(ta, C.Stop{i, d, n})), +b: C.Stop, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), C.at_of(b), t), +hp: M.Yes(hopped(ta, t, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.at_of(b), b)),
  +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +k0: B.Block, +k: M.Yes(B.is_belt(k0)), +eq: {C.in_tile(k0, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, nx: Later(tiles, ins, outs, b, t)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}):
  out_belt(tiles, ins, outs, al, i, d, n, ta, ea, ca, b, t, e, hp, n0, p, ep, k0, k, eq, nx(C.in_solid(k0, k, C.in_x(p), C.in_y(p), C.in_side(p), t, eq)))

def out_span_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +h: M.Yes(step(C.ground(tiles, ins, outs), M.Silicon{}, a, C.Stop{i, d, n})), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), i)),
  +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), +b: B.Block, +k: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, nx: Later(tiles, ins, outs, C.Stop{i, d, n}, t)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, a):
  out_span(tiles, ins, outs, al, a, ta, ea, i, d, n, t, e, h, nb, C.far_spans(b, k, C.in_x(p), C.in_y(p), C.in_side(p), t, eq), (n0, (p, (ep, (b, (k, eq))))), nx(C.far_solid(b, k, C.in_x(p), C.in_y(p), C.in_side(p), t, eq)))

def out_side_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: C.At(B.shift(tiles), i, ta), +ca: M.Yes(C.calm(ta, C.Stop{i, d, n})), +j: Nat, +d2: Game.Rot, +n2: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), j, t), +h: M.Yes(step(C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.Stop{j, d2, n2})),
  +hp: M.Yes(hopped(ta, t, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, C.Stop{j, d2, n2})), +nb: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), nx: Later(tiles, ins, outs, C.Stop{j, d2, n2}, t), x: C.BeltIn(ins, t) | (C.SpanIn(ins, t) | C.BeltOut(outs, C.ground(tiles, ins, outs), t))) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}):
  match x:
    case Inl{z}:
      (+n0, z1) = z
      (+p, z2) = z1
      (+ep, z3) = z2
      (+b, z4) = z3
      (+k, z5) = z4
      out_belt_go(tiles, ins, outs, al, i, d, n, ta, ea, ca, C.Stop{j, d2, n2}, t, e, hp, n0, p, ep, b, k, z5, nx)
    case Inr{Inl{z}}:
      (+n0, z1) = z
      (+p, z2) = z1
      (+ep, z3) = z2
      (+b, z4) = z3
      (+k, z5) = z4
      out_span_go(tiles, ins, outs, al, C.Stop{i, d, n}, ta, ea, j, d2, n2, t, e, h, nb, n0, p, ep, b, k, z5, nx)
    case Inr{Inr{z}}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+eq, z4) = z3
      out_at(tiles, ins, outs, C.world(tiles, ins, outs, al), i, d, n, ta, ea, n0, o, eo, C.G1{}, B.Conveyor{}, {==}, {==}, {==}, C.Stop{j, d2, n2}, t, e, hp, Equal.trans(B.Tile, t, C.out_tile(o), B.outside(B.Conveyor{}, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), C.G1{}), C.out_side(o), None{}), Equal.sym(B.Tile, C.out_tile(o), t, eq), C.out_same(o)))

def out_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: C.At(B.shift(tiles), i, ta), +ca: M.Yes(C.calm(ta, C.Stop{i, d, n})), +j: Nat, +d2: Game.Rot, +n2: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), j, t), +h: M.Yes(step(C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.Stop{j, d2, n2})),
  +hp: M.Yes(hopped(ta, t, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, C.Stop{j, d2, n2})), ih: @e:C.At(B.shift(tiles), j, t) -> @c:M.Yes(C.calm(t, C.Stop{j, d2, n2})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{j, d2, n2}), nx: Later(tiles, ins, outs, C.Stop{j, d2, n2}, t), x: C.Role(tiles, ins, outs, j, t)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}):
  match x:
    case Inl{z}:
      (eu, lt) = z
      found_cons(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}, C.Stop{j, d2, n2}, C.own_stay(tiles, ins, outs, C.Stop{i, d, n}, ta, ea), h, ih(eu)(calm_step(C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, C.Stop{j, d2, n2}, t, e, h)))
    case Inr{Inl{z}}:
      (lo, k) = z
      out_side_go(tiles, ins, outs, al, i, d, n, ta, ea, ca, j, d2, n2, t, e, h, hp, C.both_a(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))), lo), nx, k)
    case Inr{Inr{Inl{z}}}:
      (hj, k) = z
      Empty.absurd(Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}), own_supply(tiles, ins, outs, C.world(tiles, ins, outs, al), i, ta, ea, t, k, M.Silicon{}, d, n, j, C.Stop{j, d2, n2}, e, {==}, hp))
    case Inr{Inr{Inr{z}}}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, eq) = z3
      out_at(tiles, ins, outs, C.world(tiles, ins, outs, al), i, d, n, ta, ea, n0, o, eo, g, B.Void{}, {==}, {==}, {==}, C.Stop{j, d2, n2}, t, e, hp, Equal.trans(B.Tile, t, C.void_tile(o, g), B.outside(B.Void{}, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}), Equal.sym(B.Tile, C.void_tile(o, g), t, eq), C.void_same(o, g)))

def ends_void(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +b: C.Stop, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), C.at_of(b), t), +l: Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, b, Nil{})) -> M.Yes(C.is_void(B.block_of(t))):
  (%e : M.Yes(C.void_at(_))
    l)

def out_end(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +a: C.Stop, +ta: B.Tile, +ea: C.At(B.shift(tiles), C.at_of(a), ta), +l: Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, a, Nil{})) -> Found(tiles, ins, outs, True{}, M.Silicon{}, a):
  Empty.absurd(Found(tiles, ins, outs, True{}, M.Silicon{}, a), C.own_sink(tiles, ins, outs, C.world(tiles, ins, outs, al), C.at_of(a), ta, ea, ends_void(tiles, ins, outs, a, ta, C.in_site(tiles, ins, outs, C.at_of(a), ta, ea), l)))

# A trail of silicon gives a list from a to an outlet.
def out_walk(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +ta: B.Tile, +ea: C.At(B.shift(tiles), i, ta), +ca: M.Yes(C.calm(ta, C.Stop{i, d, n})), +l: Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, r)) -> Found(tiles, ins, outs, True{}, M.Silicon{}, C.Stop{i, d, n}):
  match r:
    case Nil{}:
      out_end(tiles, ins, outs, al, C.Stop{i, d, n}, ta, ea, l)
    case Con{C.Stop{+j, +d2, +n2}, r1}:
      match r1:
        case Nil{}:
          +a = {C.Stop{i, d, n} : C.Stop}
          +b = {C.Stop{j, d2, n2} : C.Stop}
          +h = {live_step(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, a, b, Nil{}, l) : M.Yes(step(C.ground(tiles, ins, outs), M.Silicon{}, a, b))}
          +lb = {live_rest(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, a, b, Nil{}, l) : Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, b, Nil{})}
          C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), j, M.Silicon{}, {==}, step_into(C.ground(tiles, ins, outs), M.Silicon{}, a, b, h), Found(tiles, ins, outs, True{}, M.Silicon{}, a), +t => +e => out_go(tiles, ins, outs, al, i, d, n, ta, ea, ca, j, d2, n2, t, e, h, step_hop(C.ground(tiles, ins, outs), M.Silicon{}, a, b, ta, t, C.in_site(tiles, ins, outs, i, ta, ea), e, h),
            +eu => c => out_end(tiles, ins, outs, al, b, t, eu, lb), +nv => Empty.absurd(Then(tiles, ins, outs, b), C.not_void(C.is_void(B.block_of(t)), nv, ends_void(tiles, ins, outs, b, t, e, lb))), C.role(tiles, ins, outs, C.world(tiles, ins, outs, al), j, t, e)))
        case Con{C.Stop{+j2, +d3, +n3}, +r2}:
          +a = {C.Stop{i, d, n} : C.Stop}
          +b = {C.Stop{j, d2, n2} : C.Stop}
          +c = {C.Stop{j2, d3, n3} : C.Stop}
          +h = {live_step(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, a, b, c <> r2, l) : M.Yes(step(C.ground(tiles, ins, outs), M.Silicon{}, a, b))}
          +lb = {live_rest(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, a, b, c <> r2, l) : Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, b, c <> r2)}
          +h2 = {live_step(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, b, c, r2, lb) : M.Yes(step(C.ground(tiles, ins, outs), M.Silicon{}, b, c))}
          +lc = {live_rest(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, b, c, r2, lb) : Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, c, r2)}
          C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), j, M.Silicon{}, {==}, step_into(C.ground(tiles, ins, outs), M.Silicon{}, a, b, h), Found(tiles, ins, outs, True{}, M.Silicon{}, a), +t => +e => out_go(tiles, ins, outs, al, i, d, n, ta, ea, ca, j, d2, n2, t, e, h, step_hop(C.ground(tiles, ins, outs), M.Silicon{}, a, b, ta, t, C.in_site(tiles, ins, outs, i, ta, ea), e, h),
            +eu => +cb => out_walk(C.Stop{j2, d3, n3} <> r2, tiles, ins, outs, al, j, d2, n2, t, eu, cb, lb),
            +nv => C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), j2), C.ground(tiles, ins, outs), j2, M.Silicon{}, {==}, step_into(C.ground(tiles, ins, outs), M.Silicon{}, b, c, h2), Then(tiles, ins, outs, b), +t2 => +e2 => (j2, (d3, (n3, (t2, (e2, (h2, +eu2 => +cc => out_walk(r2, tiles, ins, outs, al, j2, d3, n3, t2, eu2, cc, lc)))))))), C.role(tiles, ins, outs, C.world(tiles, ins, outs, al), j, t, e)))

# ---- The lists of a maker ----

def trail_of(xs: +List<C.Trail>, +on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +b: C.Stop, +so: M.Yes(all_sound(xs, on, fs, ts, item)), +h: M.Yes(C.has(xs, b))) -> (&r:+List<C.Stop> -> Lives(on, fs, ts, item, b, r)):
  match xs:
    case Nil{}:
      Empty.absurd((&r:+List<C.Stop> -> Lives(on, fs, ts, item, b, r)), M.clash(h))
    case Con{C.Trail{+c, +r}, +more}:
      +one = sound(C.Trail{c, r}, on, fs, ts, item)
      C.or_do(C.same_stop(c, b), C.has(more, b), (&r:+List<C.Stop> -> Lives(on, fs, ts, item, b, r)), h,
        +x => (r, (%C.stop_true(c, b, x) : Lives(on, fs, ts, item, _, r)
          M.left(one, all_sound(more, on, fs, ts, item), so))), +x => trail_of(more, on, fs, ts, item, b, M.right(one, all_sound(more, on, fs, ts, item), so), x))

def reached(+on: Bool, +fs: +List<B.Feed>, +ts: +List<B.Tile>, +item: M.Item, +b: C.Stop, +h: M.Yes(C.has(reach(on, fs, ts, item), b))) -> (&r:+List<C.Stop> -> Lives(on, fs, ts, item, b, r)):
  trail_of(reach(on, fs, ts, item), on, fs, ts, item, b, reach_sound(on, fs, ts, item), h)

# For any design at all, and with nothing said about where a list runs: every maker has a trail of
# coal and one of sand that start where a supply enters the site, and one of silicon to a sink.
# Between, only steps.
def Trailed(+d: B.Design, +i: Nat) -> Type:
  (&r:+List<C.Stop> -> Lives(False{}, C.feeds(d), C.places(d), M.Coal{}, C.body(i), r)) & ((&r:+List<C.Stop> -> Lives(False{}, C.feeds(d), C.places(d), M.Sand{}, C.body(i), r)) & (&r:+List<C.Stop> -> Lives(True{}, Nil{}, C.places(d), M.Silicon{}, C.body(i), r)))

def maker_lit(+d: B.Design, +i: Nat, +h: M.Yes(maker(d, i))) -> M.Yes(C.lit(List.get(&2, B.Part, C.parts(d), i))):
  M.left(C.lit(List.get(&2, B.Part, C.parts(d), i)), C.has(reach(False{}, C.feeds(d), C.places(d), M.Coal{}), C.body(i)) && (C.has(reach(False{}, C.feeds(d), C.places(d), M.Sand{}), C.body(i)) && C.has(reach(True{}, Nil{}, C.places(d), M.Silicon{}), C.body(i))), h)

def trailed(+d: B.Design, +i: Nat, +h: M.Yes(maker(d, i))) -> Trailed(d, i):
  +l = C.lit(List.get(&2, B.Part, C.parts(d), i))
  +c = C.has(reach(False{}, C.feeds(d), C.places(d), M.Coal{}), C.body(i))
  +s = C.has(reach(False{}, C.feeds(d), C.places(d), M.Sand{}), C.body(i))
  +o = C.has(reach(True{}, Nil{}, C.places(d), M.Silicon{}), C.body(i))
  +r = {M.right(l, c && (s && o), h) : M.Yes(c && (s && o))}
  (reached(False{}, C.feeds(d), C.places(d), M.Coal{}, C.body(i), M.left(c, s && o, r)), (reached(False{}, C.feeds(d), C.places(d), M.Sand{}, C.body(i), M.left(s, o, M.right(c, s && o, r))),
    reached(True{}, Nil{}, C.places(d), M.Silicon{}, C.body(i), M.right(s, o, M.right(c, s && o, r)))))

# ---- A maker is one of the print's smelters ----

# Where a trail of a supply stands, there is a block.
def stands(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +a: C.Stop, +l: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, r), -Z: Type, go: @t:B.Tile -> C.At(C.ground(tiles, ins, outs), C.at_of(a), t) -> Z) -> Z:
  match r:
    case Nil{}:
      C.stands_begin(C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, l, Z, go)
    case Con{+b, +r2}:
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), C.at_of(a)), C.ground(tiles, ins, outs), C.at_of(a), item, {==}, step_into(C.ground(tiles, ins, outs), item, b, a, live_step(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, r2, l)), Z, go)

# ---- Found lists, as the statement has them ----

def gone_in(m: Maybe<&2, C.Stop>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +item: M.Item, +g: M.Yes(gone(m, False{}, ins, outs, C.ground(tiles, ins, outs), item))) -> M.Yes(enters_at(m, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, item)):
  match m:
    case None{}:
      g
    case Some{a}:
      g

def gone_out(m: Maybe<&2, C.Stop>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: M.Yes(gone(m, True{}, ins, outs, C.ground(tiles, ins, outs), M.Silicon{}))) -> M.Yes(C.leaves_at(m, B.Design{B.Layout{w, h, tiles}, ins, outs, grid})):
  match m:
    case None{}:
      g
    case Some{a}:
      g

def as_brought(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +item: M.Item, +i: Nat, f: Found(tiles, ins, outs, False{}, item, C.body(i))) -> (&xs:+List<C.Stop> -> M.Yes(brought(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, item, i, xs))):
  (+ys, z) = f
  (+rs, g) = z
  +d = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
  +xs = {C.body(i) <> ys : +List<C.Stop>}
  (xs, M.joined(C.is_first(C.first(xs), i) && enters_at(C.last(xs), d, item), route(xs, False{}, C.places(d), item) && C.stays(xs, C.places(d), C.own(d)), M.joined(C.is_first(C.first(xs), i), enters_at(C.last(xs), d, item), C.stop_same(C.body(i)), gone_in(C.last(xs), w, h, tiles, ins, outs, grid, item, g)),
    (%C.shift_len(tiles) : M.Yes(route(xs, False{}, C.ground(tiles, ins, outs), item) && C.stays(xs, C.ground(tiles, ins, outs), _))
      rs)))

def as_carried(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, f: Found(tiles, ins, outs, True{}, M.Silicon{}, C.body(i))) -> (&xs:+List<C.Stop> -> M.Yes(carried(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i, xs))):
  (+ys, z) = f
  (+rs, g) = z
  +d = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
  +xs = {C.body(i) <> ys : +List<C.Stop>}
  (xs, M.joined(C.is_first(C.first(xs), i) && C.leaves_at(C.last(xs), d), route(xs, True{}, C.places(d), M.Silicon{}) && C.stays(xs, C.places(d), C.own(d)), M.joined(C.is_first(C.first(xs), i), C.leaves_at(C.last(xs), d), C.stop_same(C.body(i)), gone_out(C.last(xs), w, h, tiles, ins, outs, grid, g)),
    (%C.shift_len(tiles) : M.Yes(route(xs, True{}, C.ground(tiles, ins, outs), M.Silicon{}) && C.stays(xs, C.ground(tiles, ins, outs), _))
      rs)))

# The three lists of block i, from the walks.
def Founds(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat) -> Type:
  Found(tiles, ins, outs, False{}, M.Coal{}, C.body(i)) & (Found(tiles, ins, outs, False{}, M.Sand{}, C.body(i)) & Found(tiles, ins, outs, True{}, M.Silicon{}, C.body(i)))

def lists_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +al: C.All(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +cs: +List<C.Stop>, +lc: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Coal{}, C.body(i), cs), +ss: +List<C.Stop>, +ls: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Sand{}, C.body(i), ss), +os: +List<C.Stop>,
  +lo: Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.body(i), os)) -> Founds(tiles, ins, outs, i):
  (back_walk(cs, tiles, ins, outs, al, M.Coal{}, C.body(i), t, e, lc), (back_walk(ss, tiles, ins, outs, al, M.Sand{}, C.body(i), t, e, ls), out_walk(os, tiles, ins, outs, al, i, Game.East{}, 0n, t, e, C.calm_body(t, i, C.body(i), C.stop_same(C.body(i))), lo)))

def as_chained(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, f: Founds(tiles, ins, outs, i)) -> Chained(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i):
  (a, r) = f
  (b, c) = r
  (as_brought(w, h, tiles, ins, outs, grid, M.Coal{}, i, a), (as_brought(w, h, tiles, ins, outs, grid, M.Sand{}, i, b), as_carried(w, h, tiles, ins, outs, grid, i, c)))

def lists_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: C.All(tiles, ins, outs), +i: Nat, +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i))), +cs: +List<C.Stop>, +lc: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Coal{}, C.body(i), cs), +ss: +List<C.Stop>, +ls: Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Sand{}, C.body(i), ss),
  +os: +List<C.Stop>, +lo: Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.body(i), os)) -> Founds(tiles, ins, outs, i):
  stands(cs, tiles, ins, outs, M.Coal{}, C.body(i), lc, Founds(tiles, ins, outs, i), +t => +e => lists_of(tiles, ins, outs, al, i, t, C.own_tile(w, h, tiles, ins, outs, grid, al, i, t, e, lt), cs, lc, ss, ls, os, lo))

def lists_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +al: C.All(tiles, ins, outs), +i: Nat, +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), i))), x: Trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, i)) -> Founds(tiles, ins, outs, i):
  (a, r) = x
  (+cs, lc) = a
  (b, c) = r
  (+ss, ls) = b
  (+os, lo) = c
  lists_at(w, h, tiles, ins, outs, grid, al, i, lt, cs, lc, ss, ls, os, lo)

# Every maker of a legal, tidy design has its three lists.
def chained(d: B.Design, +q: Rate.Request, +i: Nat, +lg: M.Yes(B.legal(d, q)), +td: M.Yes(C.tidy(d)), +m: M.Yes(maker(d, i))) -> Chained(d, i):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +d0 = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
      as_chained(w, h, tiles, ins, outs, grid, i, lists_go(w, h, tiles, ins, outs, grid, C.all_of(w, h, tiles, ins, outs, grid, q, lg, td), i, maker_lit(d0, i, m), trailed(d0, i, m)))

# The statement, for every tidy design.
def chains_go(+q: Rate.Request, +d: B.Design, +n: Nat, +td: M.Yes(C.tidy(d)), w: Worked(q, d, n)) -> Chains(q, d, n):
  (+lg, am) = w
  (am, +i => +m => chained(d, M.split(q, Nat.sub(n, 1n)), i, lg, td, m))

def chains_open(+q: Rate.Request, +d: B.Design, +n: Nat, +nc: M.Yes(Bool.not(C.crossed(d))), +w: Worked(q, d, n)) -> Chains(q, d, n):
  chains_go(q, d, n, C.tidy_uncrossed(d, M.split(q, Nat.sub(n, 1n)), C.both_a(M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))), w), nc), w)

# The statement, for every design without a crossed inlet.
def chains_uncrossed(+q: Rate.Request, +d: B.Design, +n: Nat, +nc: M.Yes(Bool.not(C.crossed(d))), w: L.works(q, d, n)) -> Chains(q, d, n):
  chains_open(q, d, n, nc, worked(q, d, n, w))


# ---- Lists of distinct blocks ----
# What a limit for small prints needs: a list of block numbers without repeats. Where an item
# passes a block twice, the blocks between are left out, so directions are no longer followed.
