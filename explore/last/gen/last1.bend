import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastFrame.bend as W
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T
import ./Final.bend as F
import ../Inventory.bend as I
import ./SharedSize.bend as S
import ./Yield.bend as Y
import ./PortFacts.bend as PF
import ./Place.bend as Pl

# Why four needed smelters don't fit in 11 x 2: coal or sand gets out.
#
# The end of a bridge or phase conveyor hands an item to the first neighbour that takes it, starting
# at the first one in an order that is a matter of luck. If that one is a belt out of the print, and
# the first thing to arrive is coal or sand, it leaves. That belt runs on to the outside, so the print
# faults, whatever the order of the tiles.

# ---- An item on a belt that ends outside ----

def soon_more(k: Nat, +speed: U32, +p: U32, +e: M.Yes(W.soon(k, speed, p))) -> M.Yes(W.soon(1n+k, speed, p)):
  match k:
    case 0n:
      W.or_left(U32.is_le(M.one(), M.lead(p, speed, M.one())), W.soon(0n, speed, M.lead(p, speed, M.one())), e)
    case 1n++j:
      +p2 = M.lead(p, speed, M.one())
      +end = U32.is_le(M.one(), p2)
      W.or_else(end, W.soon(j, speed, p2), M.Yes(end || W.soon(1n+j, speed, p2)), e,
        a => W.or_left(end, W.soon(1n+j, speed, p2), a),
        b => W.or_right(end, W.soon(1n+j, speed, p2), soon_more(j, speed, p2, b)))

def heads_more(l: M.Load, +k: Nat, +speed: U32, +e: M.Yes(W.heads(l, k, speed))) -> M.Yes(W.heads(l, 1n+k, speed)):
  match l:
    case M.Empty{}:
      e
    case M.One{+a, +p}:
      M.joined(H.raw(a), W.soon(1n+k, speed, p), M.left(H.raw(a), W.soon(k, speed, p), e), soon_more(k, speed, p, M.right(H.raw(a), W.soon(k, speed, p), e)))
    case M.Two{+a, +p, b, q}:
      M.joined(H.raw(a), W.soon(1n+k, speed, p), M.left(H.raw(a), W.soon(k, speed, p), e), soon_more(k, speed, p, M.right(H.raw(a), W.soon(k, speed, p), e)))
    case M.Three{+a, +p, b, q, c, r}:
      M.joined(H.raw(a), W.soon(1n+k, speed, p), M.left(H.raw(a), W.soon(k, speed, p), e), soon_more(k, speed, p, M.right(H.raw(a), W.soon(k, speed, p), e)))

def eye_more(c: Maybe<&2, B.Cell>, +k: Nat, +speed: U32, +e: M.Yes(W.eye(W.Lead{k, speed}, c))) -> M.Yes(W.eye(W.Lead{1n+k, speed}, c)):
  match c:
    case None{}:
      e
    case Some{B.Belt{+load, low, +nap}}:
      M.joined(Nat.is_eq(nap, 0n), W.heads(load, 1n+k, speed), M.left(Nat.is_eq(nap, 0n), W.heads(load, k, speed), e),
        heads_more(load, k, speed, M.right(Nat.is_eq(nap, 0n), W.heads(load, k, speed), e)))
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      e
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      e
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      e
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      e
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      e
    case Some{B.Lift{+z0, +z1, +z2}}:
      e
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      e
    case Some{B.Still{}}:
      e

def later_seen(w: B.Work, +now: Bool, +k: Nat, +speed: U32, +j: Nat, +e: M.Yes(W.placed(now, W.Lead{k, speed}, j, w))) -> M.Yes(W.placed(now, W.Lead{1n+k, speed}, j, w)):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      +l = W.lined(now, j, c, done, todo)
      M.joined(W.eye(W.Lead{1n+k, speed}, c), l, eye_more(c, k, speed, M.left(W.eye(W.Lead{k, speed}, c), l, e)), M.right(W.eye(W.Lead{k, speed}, c), l, e))

# A fault, or coal or sand at the head of the belt o, which reaches the outside within 1 + k updates.
def bad(+k: Nat, +speed: U32, +o: Nat, +w: B.Work) -> Bool:
  W.broken(w) || W.placed(False{}, W.Lead{k, speed}, o, w)

# The same after one more update of o.
def next(k: Nat, +speed: U32, +o: Nat, +w: B.Work) -> Bool:
  match k:
    case 0n:
      W.broken(w)
    case 1n++j:
      bad(j, speed, o, w)

def next_broken(k: Nat, +speed: U32, +o: Nat, +w: B.Work, +h: M.Yes(W.broken(w))) -> M.Yes(next(k, speed, o, w)):
  match k:
    case 0n:
      h
    case 1n++j:
      W.or_left(W.broken(w), W.placed(False{}, W.Lead{j, speed}, o, w), h)

def next_bad(k: Nat, +speed: U32, +o: Nat, +w: B.Work, +h: M.Yes(next(k, speed, o, w))) -> M.Yes(bad(k, speed, o, w)):
  match k:
    case 0n:
      W.or_left(W.broken(w), W.placed(False{}, W.Lead{0n, speed}, o, w), h)
    case 1n++j:
      W.or_else(W.broken(w), W.placed(False{}, W.Lead{j, speed}, o, w), M.Yes(bad(1n+j, speed, o, w)), h,
        a => W.or_left(W.broken(w), W.placed(False{}, W.Lead{1n+j, speed}, o, w), a),
        b => W.or_right(W.broken(w), W.placed(False{}, W.Lead{1n+j, speed}, o, w), later_seen(w, False{}, j, speed, o, b)))

def settle_broken(r: B.Moved, +i: Nat, h: W.Moved_seen(r, W.Broken{}, W.Room{}, 0n)) -> M.Yes(W.broken(B.settle(i, r))):
  match r:
    case B.Moved{+c, +v}:
      W.requeue_broken(B.cell_asleep(c), c, i, v, h)

def set_get(cs: +List<B.Cell>, i: Nat, +c: B.Cell, +d: B.Cell, +e: {List.get(&2, B.Cell, cs, i) == Some{c} : Maybe<&2, B.Cell>}) ->
    {List.get(&2, B.Cell, List.set(&2, B.Cell, cs, i, d), i) == Some{d} : Maybe<&2, B.Cell>}:
  match cs i:
    case Nil{} i:
      Empty.absurd({None{} == Some{d} : Maybe<&2, B.Cell>}, none_some(c, e))
    case Con{+a, +r} 0n:
      {==}
    case Con{+a, +r} 1n++j:
      set_get(r, j, c, d, e)

def is_none(c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      False{}

def none_some(+c: B.Cell, +e: {None{} == Some{c} : Maybe<&2, B.Cell>}) -> Empty:
  M.clash((%e : M.Yes(is_none(_))
    {==}))

def sleeps(c: B.Cell) -> {B.cell_asleep(c) == B.asleep(Some{c}) : Bool}:
  match c:
    case B.Belt{+z0, +z1, +z2}:
      {==}
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      {==}
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      {==}
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      {==}
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      {==}
    case B.Flips{+z0, +z1, +z2, +z3}:
      {==}
    case B.Lift{+z0, +z1, +z2}:
      {==}
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      {==}
    case B.Still{}:
      {==}

# Block i after its own update: it is done with, or asleep.
def own_placed(gone: Bool, +c: B.Cell, +i: Nat, v: B.Work, +y: W.Eye, +c0: B.Cell, +ec: {List.get(&2, B.Cell, B.cells_of(v), i) == Some{c0} : Maybe<&2, B.Cell>},
  +h: M.Yes(W.eye(y, Some{c})), +g: {B.asleep(Some{c}) == gone : Bool}) -> M.Yes(W.placed(False{}, y, i, B.requeue(gone, c, i, v))):
  match gone v:
    case True{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), i), Some{c}, set_get(cells, i, c0, c, ec)) :
        M.Yes(W.eye(y, _) && W.lined(False{}, i, _, done, M.swap(todo)))
      M.joined(W.eye(y, Some{c}), W.lined(False{}, i, Some{c}, done, M.swap(todo)), h,
        W.or_right(B.has_nat(M.swap(todo), i), B.asleep(Some{c}) || B.has_nat(done, i), W.or_left(B.asleep(Some{c}), B.has_nat(done, i), g)))
    case False{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), i), Some{c}, set_get(cells, i, c0, c, ec)) :
        M.Yes(W.eye(y, _) && W.lined(False{}, i, _, i <> done, todo))
      +own = {Nat.is_eq(i, i) || B.has_nat(done, i) : Bool}
      M.joined(W.eye(y, Some{c}), W.lined(False{}, i, Some{c}, i <> done, todo), h,
        W.or_right(B.has_nat(todo, i), B.asleep(Some{c}) || own, W.or_right(B.asleep(Some{c}), own, W.or_left(Nat.is_eq(i, i), B.has_nat(done, i), M.nat_same(i)))))

def own_seen(+c: B.Cell, +i: Nat, +v: B.Work, +y: W.Eye, +c0: B.Cell, +ec: {List.get(&2, B.Cell, B.cells_of(v), i) == Some{c0} : Maybe<&2, B.Cell>},
  +h: M.Yes(W.eye(y, Some{c}))) -> M.Yes(W.placed(False{}, y, i, B.settle(i, B.Moved{c, v}))):
  %Equal.sym(Bool, B.cell_asleep(c), B.asleep(Some{c}), sleeps(c)) : M.Yes(W.placed(False{}, y, i, B.requeue(_, c, i, v)))
  own_placed(B.asleep(Some{c}), c, i, v, y, c0, ec, h, {==})

# The outside takes anything.
def sink_gives(+parts: +List<B.Part>, +t: B.Tick, +v: Nat, +dir: Game.Rot, +f: B.From, +a: M.Item, +w: B.Work,
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}) -> {B.give(parts, t, Some{v}, dir, f, a, w) == Some{B.ship(a, w)} : Maybe<&2, B.Work>}:
  +c = List.get(&2, B.Cell, B.cells_of(w), v)
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, v), Some{B.Sink{}}, ev) :
    {B.sent(B.accepts(3n, parts, B.cells_of(w), Some{v}, _, c, dir, f, a), parts, t, Some{v}, dir, f, a, w) == Some{B.ship(a, w)} : Maybe<&2, B.Work>}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, v), Some{B.Sink{}}, ev) :
    {Some{B.hand(3n, parts, t, Some{v}, _, c, dir, f, a, w)} == Some{B.ship(a, w)} : Maybe<&2, B.Work>}
  {==}

def ship_raw(a: M.Item, w: B.Work, +h: M.Yes(H.raw(a))) -> M.Yes(W.broken(B.ship(a, w))):
  match a w:
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      W.or_right(lost, True{}, {==})
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      W.or_right(lost, True{}, {==})
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      Empty.absurd(M.Yes(lost || wrong), M.clash(h))

# The item at the head of the belt o has come to p, the end of it or not.
def stay_next(k: Nat, +speed: U32, +p: U32, +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == False{} : Bool}, +h: M.Yes(W.soon(k, speed, p)), +a: M.Item, +ra: M.Yes(H.raw(a)),
  +c: B.Cell, +o: Nat, +w: B.Work, +c0: B.Cell, +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{c0} : Maybe<&2, B.Cell>},
  hc: @j:Nat -> {W.eye(W.Lead{j, speed}, Some{c}) == (H.raw(a) && W.soon(j, speed, M.lead(p, speed, M.one()))) : Bool}) -> M.Yes(next(k, speed, o, B.settle(o, B.Moved{c, w}))):
  match k:
    case 0n:
      Empty.absurd(M.Yes(W.broken(B.settle(o, B.Moved{c, w}))), M.clash(Equal.trans(Bool, False{}, U32.is_le(M.one(), M.lead(p, speed, M.one())), True{}, Equal.sym(Bool, U32.is_le(M.one(), M.lead(p, speed, M.one())), False{}, e), h)))
    case 1n++j:
      +p2 = M.lead(p, speed, M.one())
      +u = B.settle(o, B.Moved{c, w})
      W.or_right(W.broken(u), W.placed(False{}, W.Lead{j, speed}, o, u), own_seen(c, o, w, W.Lead{j, speed}, c0, ec,
        (%Equal.sym(Bool, W.eye(W.Lead{j, speed}, Some{c}), H.raw(a) && W.soon(j, speed, p2), hc(j)) : M.Yes(_)
        M.joined(H.raw(a), W.soon(j, speed, p2), ra, (%e : M.Yes(_ || W.soon(j, speed, p2))
          h)))))

def gone_broken(+parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +a: M.Item, +w: B.Work, +ra: M.Yes(H.raw(a)),
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}) ->
    {B.exits(True{}, parts, t, B.Lane{o, Some{v}, rot}, a, w) == Some{B.ship(a, w)} : Maybe<&2, B.Work>}:
  sink_gives(parts, t, v, rot, B.From{o, True{}, False{}, False{}, False{}, False{}}, a, w, ev)

def lead_one(end: Bool, +k: Nat, +speed: U32, +p: U32, +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == end : Bool}, +h: M.Yes(W.soon(k, speed, p)), +a: M.Item, +ra: M.Yes(H.raw(a)),
  +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +c0: B.Cell, +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{c0} : Maybe<&2, B.Cell>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}) ->
    M.Yes(next(k, speed, o, B.settle(o, B.one.go(B.exits(end, parts, t, B.Lane{o, Some{v}, rot}, a, w), a, M.lead(p, speed, M.one()), w)))):
  match end:
    case True{}:
      +p2 = M.lead(p, speed, M.one())
      %Equal.sym(Maybe<&2, B.Work>, B.exits(True{}, parts, t, B.Lane{o, Some{v}, rot}, a, w), Some{B.ship(a, w)}, gone_broken(parts, t, o, v, rot, a, w, ra, ev)) :
        M.Yes(next(k, speed, o, B.settle(o, B.one.go(_, a, p2, w))))
      +r = B.one.go(Some{B.ship(a, w)}, a, p2, w)
      next_broken(k, speed, o, B.settle(o, r), settle_broken(r, o, ship_raw(a, w, ra)))
    case False{}:
      +p2 = M.lead(p, speed, M.one())
      stay_next(k, speed, p, e, h, a, ra, B.Belt{M.One{a, p2}, p2, 0n}, o, w, c0, ec, j => {==})

def lead_two(end: Bool, +k: Nat, +speed: U32, +p: U32, +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == end : Bool}, +h: M.Yes(W.soon(k, speed, p)), +a: M.Item, +ra: M.Yes(H.raw(a)), +b: M.Item, +q: U32,
  +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +c0: B.Cell, +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{c0} : Maybe<&2, B.Cell>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}) ->
    M.Yes(next(k, speed, o, B.settle(o, B.two.go(B.exits(end, parts, t, B.Lane{o, Some{v}, rot}, a, w), a, M.lead(p, speed, M.one()), b, q, speed, M.one(), parts, t, B.Lane{o, Some{v}, rot}, w)))):
  match end:
    case True{}:
      +p2 = M.lead(p, speed, M.one())
      +ln = {B.Lane{o, Some{v}, rot} : B.Lane}
      %Equal.sym(Maybe<&2, B.Work>, B.exits(True{}, parts, t, ln, a, w), Some{B.ship(a, w)}, gone_broken(parts, t, o, v, rot, a, w, ra, ev)) :
        M.Yes(next(k, speed, o, B.settle(o, B.two.go(_, a, p2, b, q, speed, M.one(), parts, t, ln, w))))
      +r = B.move1(b, M.lead(q, speed, M.one()), parts, t, ln, B.ship(a, w))
      next_broken(k, speed, o, B.settle(o, r), settle_broken(r, o, W.move1_seen(b, M.lead(q, speed, M.one()), parts, t, ln, B.ship(a, w), W.Broken{}, W.Room{}, 0n, ship_raw(a, w, ra))))
    case False{}:
      +p2 = M.lead(p, speed, M.one())
      +q1 = M.follow(q, p2, speed, M.one())
      stay_next(k, speed, p, e, h, a, ra, B.Belt{M.Two{a, p2, b, q1}, M.lower(p2, q1), 0n}, o, w, c0, ec, j => {==})

def lead_three(end: Bool, +k: Nat, +speed: U32, +p: U32, +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == end : Bool}, +h: M.Yes(W.soon(k, speed, p)), +a: M.Item, +ra: M.Yes(H.raw(a)), +b: M.Item, +q: U32, +c: M.Item, +r: U32,
  +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +c0: B.Cell, +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{c0} : Maybe<&2, B.Cell>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}) ->
    M.Yes(next(k, speed, o, B.settle(o, B.three.go(B.exits(end, parts, t, B.Lane{o, Some{v}, rot}, a, w), a, M.lead(p, speed, M.one()), b, q, c, r, speed, M.one(), parts, t, B.Lane{o, Some{v}, rot}, w)))):
  match end:
    case True{}:
      +p2 = M.lead(p, speed, M.one())
      +ln = {B.Lane{o, Some{v}, rot} : B.Lane}
      %Equal.sym(Maybe<&2, B.Work>, B.exits(True{}, parts, t, ln, a, w), Some{B.ship(a, w)}, gone_broken(parts, t, o, v, rot, a, w, ra, ev)) :
        M.Yes(next(k, speed, o, B.settle(o, B.three.go(_, a, p2, b, q, c, r, speed, M.one(), parts, t, ln, w))))
      +m = B.move2(b, M.lead(q, speed, M.one()), c, r, speed, M.one(), parts, t, ln, B.ship(a, w))
      next_broken(k, speed, o, B.settle(o, m), settle_broken(m, o, W.move2_seen(b, M.lead(q, speed, M.one()), c, r, speed, M.one(), parts, t, ln, B.ship(a, w), W.Broken{}, W.Room{}, 0n, ship_raw(a, w, ra))))
    case False{}:
      +p2 = M.lead(p, speed, M.one())
      +q1 = M.follow(q, p2, speed, M.one())
      +r1 = M.follow(r, q1, speed, M.one())
      stay_next(k, speed, p, e, h, a, ra, B.Belt{M.Three{a, p2, b, q1, c, r1}, M.lower(M.lower(p2, q1), r1), 0n}, o, w, c0, ec, j => {==})

# One update of the belt o brings its first item, coal or sand, nearer to the outside, or outside.
def belt_visit(load: M.Load, +low: U32, +nap: Nat, +k: Nat, +speed: U32, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +armored: Bool, +rot: Game.Rot, +w: B.Work,
  +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{load, low, nap}} : Maybe<&2, B.Cell>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +h: M.Yes(W.heads(load, k, speed))) ->
    M.Yes(next(k, speed, o, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))):
  match load:
    case M.Empty{}:
      Empty.absurd(M.Yes(next(k, speed, o, B.visit(Some{B.Belt{M.Empty{}, low, nap}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), M.clash(h))
    case M.One{+a, +p}:
      lead_one(U32.is_le(M.one(), M.lead(p, speed, M.one())), k, speed, p, {==}, M.right(H.raw(a), W.soon(k, speed, p), h), a, M.left(H.raw(a), W.soon(k, speed, p), h), parts, t, o, v, rot, w, B.Belt{M.One{a, p}, low, nap}, ec, ev)
    case M.Two{+a, +p, +b, +q}:
      lead_two(U32.is_le(M.one(), M.lead(p, speed, M.one())), k, speed, p, {==}, M.right(H.raw(a), W.soon(k, speed, p), h), a, M.left(H.raw(a), W.soon(k, speed, p), h), b, q, parts, t, o, v, rot, w, B.Belt{M.Two{a, p, b, q}, low, nap}, ec, ev)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      lead_three(U32.is_le(M.one(), M.lead(p, speed, M.one())), k, speed, p, {==}, M.right(H.raw(a), W.soon(k, speed, p), h), a, M.left(H.raw(a), W.soon(k, speed, p), h), b, q, c, r, parts, t, o, v, rot, w, B.Belt{M.Three{a, p, b, q, c, r}, low, nap}, ec, ev)

def lead_visit(cell: Maybe<&2, B.Cell>, +k: Nat, +speed: U32, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +armored: Bool, +rot: Game.Rot, +w: B.Work,
  +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == cell : Maybe<&2, B.Cell>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +h: M.Yes(W.eye(W.Lead{k, speed}, cell))) ->
    M.Yes(next(k, speed, o, B.visit(cell, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))):
  match cell:
    case Some{B.Belt{+load, +low, +nap}}:
      belt_visit(load, low, nap, k, speed, parts, t, o, v, armored, rot, w, ec, ev, M.right(Nat.is_eq(nap, 0n), W.heads(load, k, speed), h))
    case None{}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(None{}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(Some{B.Smelt{z0, z1, z2, z3, z4}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(Some{B.Lanes{z0, z1, z2, z3, z4}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(Some{B.Flips{z0, z1, z2, z3}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(Some{B.Lift{z0, z1, z2}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Still{}}:
      H.no_yes(M.Yes(next(k, speed, o, B.visit(Some{B.Still{}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
