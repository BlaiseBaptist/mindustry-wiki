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

def is_none(c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      False{}

def none_some(+c: B.Cell, +e: {None{} == Some{c} : Maybe<&2, B.Cell>}) -> Empty:
  M.clash((%e : M.Yes(is_none(_))
    {==}))

def set_get(cs: +List<B.Cell>, i: Nat, +c: B.Cell, +d: B.Cell, +e: {List.get(&2, B.Cell, cs, i) == Some{c} : Maybe<&2, B.Cell>}) ->
    {List.get(&2, B.Cell, List.set(&2, B.Cell, cs, i, d), i) == Some{d} : Maybe<&2, B.Cell>}:
  match cs i:
    case Nil{} i:
      Empty.absurd({None{} == Some{d} : Maybe<&2, B.Cell>}, none_some(c, e))
    case Con{+a, +r} 0n:
      {==}
    case Con{+a, +r} 1n++j:
      set_get(r, j, c, d, e)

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

# ---- A bridge end that hands its first item to a belt out ----

# Nothing is marked.
def quiet(+q: H.Kinds) -> Bool:
  Bool.not(H.allow(q, M.Coal{})) && (Bool.not(H.allow(q, M.Sand{})) && Bool.not(H.allow(q, M.Silicon{})))

def spot(x: M.Exit) -> U32:
  match x:
    case M.Into{k, side}:
      M.entry(side)
    case o:
      0

# A bridge can hand an item to a belt that it meets like this, and the item reaches the end of the belt.
def enters(x: M.Exit, armored: Bool, +k: Nat, +speed: U32) -> Bool:
  match x:
    case M.Into{z, +side}:
      (Bool.not(armored) || Bool.not(side)) && W.soon(k, speed, M.entry(side))
    case o:
      False{}

def yes_eq(b: Bool, +c: Bool, e: M.Yes(b && c)) -> {True{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))

def belt_gets(x: M.Exit, armored: Bool, +k: Nat, +speed: U32, +it: M.Item, +low: U32, +en: M.Yes(enters(x, armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{}))) ->
    {B.belt_take(x, armored, False{}, M.Empty{}, it, low) == Some{B.Belt{M.One{it, spot(x)}, low, 0n}} : Maybe<&2, B.Cell>}:
  match x armored:
    case M.Wall{} +a:
      Empty.absurd({None{} == Some{B.Belt{M.One{it, 0}, low, 0n}} : Maybe<&2, B.Cell>}, M.clash(en))
    case M.Sink{} +a:
      Empty.absurd({None{} == Some{B.Belt{M.One{it, 0}, low, 0n}} : Maybe<&2, B.Cell>}, M.clash(en))
    case M.Into{z, False{}} False{}:
      %yes_eq(M.open(low, False{}), M.open(low, True{}), room) : {B.belt_in(_ && True{}, M.Empty{}, it, M.entry(False{}), low) == Some{B.Belt{M.One{it, M.entry(False{})}, low, 0n}} : Maybe<&2, B.Cell>}
      {==}
    case M.Into{z, False{}} True{}:
      %yes_eq(M.open(low, False{}), M.open(low, True{}), room) : {B.belt_in(_ && True{}, M.Empty{}, it, M.entry(False{}), low) == Some{B.Belt{M.One{it, M.entry(False{})}, low, 0n}} : Maybe<&2, B.Cell>}
      {==}
    case M.Into{z, True{}} False{}:
      %Equal.sym(Bool, M.open(low, True{}), True{}, M.right(M.open(low, False{}), M.open(low, True{}), room)) :
        {B.belt_in(_ && True{}, M.Empty{}, it, M.entry(True{}), low) == Some{B.Belt{M.One{it, M.entry(True{})}, low, 0n}} : Maybe<&2, B.Cell>}
      {==}
    case M.Into{z, True{}} True{}:
      Empty.absurd({B.belt_in(M.open(low, True{}) && False{}, M.Empty{}, it, M.entry(True{}), low) == Some{B.Belt{M.One{it, M.entry(True{})}, low, 0n}} : Maybe<&2, B.Cell>}, M.clash(en))

def enters_soon(x: M.Exit, armored: Bool, +k: Nat, +speed: U32, +en: M.Yes(enters(x, armored, k, speed))) -> M.Yes(W.soon(k, speed, spot(x))):
  match x:
    case M.Into{z, +side}:
      M.right(Bool.not(armored) || Bool.not(side), W.soon(k, speed, M.entry(side)), en)
    case M.Wall{}:
      H.no_yes(M.Yes(W.soon(k, speed, 0)), en)
    case M.Sink{}:
      H.no_yes(M.Yes(W.soon(k, speed, 0)), en)

def dones(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      done

def todos(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      todo

# The new cell of a block that is in the order, or is put into it.
def fresh(w: B.Work, +y: W.Eye, +j: Nat, +d: B.Cell, +woke: Bool, +c0: B.Cell, +ec: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c0} : Maybe<&2, B.Cell>},
  +l: M.Yes(W.lined(False{}, j, List.get(&2, B.Cell, B.cells_of(w), j), dones(w), todos(w))), +h: M.Yes(W.eye(y, Some{d})),
  +n: M.Yes(Bool.not(B.asleep(List.get(&2, B.Cell, B.cells_of(w), j))) || woke)) -> M.Yes(W.placed(False{}, y, j, B.put(j, d, woke, w))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +new = List.get(&2, B.Cell, List.set(&2, B.Cell, cells, j, d), j)
      M.joined(W.eye(y, new), W.lined(False{}, j, new, done, M.wake(woke, j, todo)),
        (%Equal.sym(Maybe<&2, B.Cell>, new, Some{d}, set_get(cells, j, c0, d, ec)) : M.Yes(W.eye(y, _))
        h),
        W.line_set(True{}, False{}, cells, done, todo, j, d, woke, j, M.nat_same(j), l, n))

def placed_line(w: B.Work, +y: W.Eye, +j: Nat, +h: M.Yes(W.placed(False{}, y, j, w))) -> M.Yes(W.lined(False{}, j, List.get(&2, B.Cell, B.cells_of(w), j), dones(w), todos(w))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      M.right(W.eye(y, List.get(&2, B.Cell, cells, j)), W.lined(False{}, j, List.get(&2, B.Cell, cells, j), done, todo), h)

# The item is on the belt now.
def lands_on(+parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +e: Nat, +it: M.Item, +w: B.Work, +low: U32, +nap: Nat,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>},
  +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{})), +ri: M.Yes(H.raw(it)),
  +l: M.Yes(W.lined(False{}, o, List.get(&2, B.Cell, B.cells_of(w), o), dones(w), todos(w)))) ->
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.hand(3n, parts, t, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, B.cells_of(w), o), dir, B.plain(e), it, w))):
  +x = M.meet(0n, dir, rot)
  +woke = B.asleep(Some{B.Belt{M.Empty{}, low, nap}})
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), Some{B.Track{speed, armored, rot, Some{v}, False{}}}, eo) :
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.hand(3n, parts, t, Some{o}, _, List.get(&2, B.Cell, B.cells_of(w), o), dir, B.plain(e), it, w)))
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), o), Some{B.Belt{M.Empty{}, low, nap}}, ec) :
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.hand(3n, parts, t, Some{o}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, _, dir, B.plain(e), it, w)))
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_take(x, armored, False{}, M.Empty{}, it, low), Some{B.Belt{M.One{it, spot(x)}, low, 0n}}, belt_gets(x, armored, k, speed, it, low, en, room)) :
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.stored(_, woke, Some{o}, w)))
  fresh(w, W.Lead{k, speed}, o, B.Belt{M.One{it, spot(x)}, low, 0n}, woke, B.Belt{M.Empty{}, low, nap}, ec, l,
    M.joined(H.raw(it), W.soon(k, speed, spot(x)), ri, enters_soon(x, armored, k, speed, en)),
    (%Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), o), Some{B.Belt{M.Empty{}, low, nap}}, ec) : M.Yes(Bool.not(B.asleep(_)) || woke)
    W.not_or(woke)))

def takes_it(+parts: +List<B.Part>, +cells: +List<B.Cell>, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +e: Nat, +it: M.Item, +low: U32, +nap: Nat,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, cells, o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>},
  +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{}))) ->
    M.Yes(B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), it)):
  +x = M.meet(0n, dir, rot)
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), Some{B.Track{speed, armored, rot, Some{v}, False{}}}, eo) :
    M.Yes(B.accepts(3n, parts, cells, Some{o}, _, List.get(&2, B.Cell, cells, o), dir, B.plain(e), it))
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, cells, o), Some{B.Belt{M.Empty{}, low, nap}}, ec) :
    M.Yes(B.accepts(3n, parts, cells, Some{o}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, _, dir, B.plain(e), it))
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_take(x, armored, False{}, M.Empty{}, it, low), Some{B.Belt{M.One{it, spot(x)}, low, 0n}}, belt_gets(x, armored, k, speed, it, low, en, room)) :
    M.Yes(B.taken(_))
  {==}

# Coal or sand in the bridge end goes to that belt.
def first_goes(+parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +e: Nat, +it: M.Item, +w: B.Work, +low: U32, +nap: Nat,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>},
  +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{})), +ri: M.Yes(H.raw(it)),
  +l: M.Yes(W.lined(False{}, o, List.get(&2, B.Cell, B.cells_of(w), o), dones(w), todos(w))), +ne: {Nat.is_eq(e, o) == False{} : Bool},
  +more: +List<B.Way>, +off: B.Offer, +hw: {B.wants(parts, B.cells_of(w), B.plain(e), off, B.Way{o, dir}) == Some{it} : Maybe<&2, M.Item>},
  +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +buffer: +List<B.Parcel>, +count: Nat) ->
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.settle(e, B.out_go(B.unload(parts, t, e, B.Way{o, dir} <> more, 0n, off, w), sand, coal, silicon, tk, 0n, buffer, count, w)))):
  +cells = B.cells_of(w)
  +f = B.plain(e)
  %Equal.sym(Maybe<&2, M.Item>, B.wants(parts, cells, f, off, B.Way{o, dir}), Some{it}, hw) :
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.settle(e, B.out_go(B.emit(B.or_early(B.found(_, B.Way{o, dir}, 0n, u => B.seek(more, 1n, 0n, True{}, parts, cells, f, off)), B.Way{o, dir} <> more, 0n, parts, cells, f, off), parts, t, f, w),
      sand, coal, silicon, tk, 0n, buffer, count, w))))
  +u = B.hand(3n, parts, t, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, f, it, w)
  W.settle_seen(B.Moved{B.stock_less(it, sand, coal, silicon, tk, 1n, buffer, count), u}, e, W.Place{False{}}, W.Lead{k, speed}, o, ne,
    lands_on(parts, t, o, v, k, speed, armored, rot, dir, e, it, w, low, nap, eo, ec, en, room, ri, l))

def and_no(a: Bool) -> {False{} == (a && False{}) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def none_due(now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides, way: B.Way) ->
    {B.due(now, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}, way) == None{} : Maybe<&2, M.Item>}:
  match now way:
    case False{} way:
      {==}
    case True{} B.Way{+to, +dir}:
      +ok = B.bit(open, dir) && True{}
      %and_no(ok) : {B.first3(_, _, _) == None{} : Maybe<&2, M.Item>}
      {==}

def none_seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides) ->
    {B.seek(ways, k, turn, late, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}) == None{} : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +off = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
      +now = Bool.not(Bool.xor(Nat.is_le(turn, k), late))
      %Equal.sym(Maybe<&2, M.Item>, B.due(now, parts, cells, f, off, way), None{}, none_due(now, parts, cells, f, open, way)) :
        {B.found(_, way, k, u => B.seek(rest, 1n+k, turn, late, parts, cells, f, off)) == None{} : Maybe<&2, B.Found>}
      none_seek(rest, 1n+k, turn, late, parts, cells, f, open)

# An empty bridge end does nothing.
def none_goes(+parts: +List<B.Part>, +t: B.Tick, +e: Nat, +near: +List<B.Way>, +open: B.Sides, +w: B.Work, +tk: M.Item, +buffer: +List<B.Parcel>, +count: Nat) ->
    {B.out_go(B.unload(parts, t, e, near, 0n, B.Offer{False{}, False{}, False{}, open, None{}}, w), 0n, 0n, 0n, tk, 0n, buffer, count, w) == B.Moved{B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, False{}}, w} : B.Moved}:
  +off = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
  +cells = B.cells_of(w)
  +f = B.plain(e)
  %Equal.sym(Maybe<&2, B.Found>, B.seek(near, 0n, 0n, True{}, parts, cells, f, off), None{}, none_seek(near, 0n, 0n, True{}, parts, cells, f, open)) :
    {B.out_go(B.emit(B.or_early(_, near, 0n, parts, cells, f, off), parts, t, f, w), 0n, 0n, 0n, tk, 0n, buffer, count, w) == B.Moved{B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, False{}}, w} : B.Moved}
  %Equal.sym(Maybe<&2, B.Found>, B.seek(near, 0n, 0n, False{}, parts, cells, f, off), None{}, none_seek(near, 0n, 0n, False{}, parts, cells, f, open)) :
    {B.out_go(B.emit(_, parts, t, f, w), 0n, 0n, 0n, tk, 0n, buffer, count, w) == B.Moved{B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, False{}}, w} : B.Moved}
  {==}

# ---- One update ----

# Every block but e hands on only what is marked.
def sends_but(ps: +List<B.Part>, ks: +List<H.Mark>, +i: Nat, +e: Nat, +parts: +List<B.Part>, +ms: +List<H.Mark>) -> Bool:
  match ps ks:
    case Nil{} Nil{}:
      True{}
    case Con{p, r} Con{+m, s}:
      (Nat.is_eq(i, e) || H.sends(parts, ms, i, p, m)) && sends_but(r, s, 1n+i, e, parts, ms)
    case _ _:
      False{}

def or_no(a: Bool, -b: Bool, +f: {a == False{} : Bool}, e: M.Yes(a || b)) -> M.Yes(b):
  match a:
    case True{}:
      Empty.absurd(M.Yes(b), M.clash(Equal.sym(Bool, True{}, False{}, f)))
    case False{}:
      e

def send_but(ps: +List<B.Part>, ks: +List<H.Mark>, i: Nat, +j: Nat, +e: Nat, +parts: +List<B.Part>, +ms: +List<H.Mark>, +ne: {Nat.is_eq(Nat.add(i, j), e) == False{} : Bool}, +h: M.Yes(sends_but(ps, ks, j, e, parts, ms))) ->
    M.Yes(H.send1(List.get(&2, B.Part, ps, i), List.get(&2, H.Mark, ks, i), Nat.add(i, j), parts, ms)):
  match ps ks i:
    case Nil{} Nil{} i:
      {==}
    case Con{+p, +r} Con{+m, +s} 0n:
      or_no(Nat.is_eq(j, e), H.sends(parts, ms, j, p, m), ne, M.left(Nat.is_eq(j, e) || H.sends(parts, ms, j, p, m), sends_but(r, s, 1n+j, e, parts, ms), h))
    case Con{+p, +r} Con{+m, +s} 1n++n:
      %A.add_succ(n, j) : M.Yes(H.send1(List.get(&2, B.Part, r, n), List.get(&2, H.Mark, s, n), _, parts, ms))
      send_but(r, s, n, 1n+j, e, parts, ms,
        (%Equal.sym(Nat, Nat.add(n, 1n+j), 1n+Nat.add(n, j), A.add_succ(n, j)) : {Nat.is_eq(_, e) == False{} : Bool}
        ne), M.right(Nat.is_eq(j, e) || H.sends(parts, ms, j, p, m), sends_but(r, s, 1n+j, e, parts, ms), h))
    case Nil{} Con{m, s} i:
      Empty.absurd(M.Yes(H.send1(None{}, List.get(&2, H.Mark, Con{m, s}, i), Nat.add(i, j), parts, ms)), M.clash(h))
    case Con{p, r} Nil{} i:
      Empty.absurd(M.Yes(H.send1(List.get(&2, B.Part, Con{p, r}, i), None{}, Nat.add(i, j), parts, ms)), M.clash(h))

# Handover's visit_ok asks this of every block; only the one updated matters.
def visit_kept(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, mk: Maybe<&2, H.Mark>, w: B.Work, +parts: +List<B.Part>, +ms: +List<H.Mark>, +t: B.Tick, +i: Nat,
  +hw: M.Yes(H.sane(parts, ms, w)),
  +ep: {List.get(&2, B.Part, parts, i) == part : Maybe<&2, B.Part>}, +em: {List.get(&2, H.Mark, ms, i) == mk : Maybe<&2, H.Mark>},
  +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == cell : Maybe<&2, B.Cell>}, +f: M.Yes(H.fits(part, mk, cell, i, parts, ms)), +sd: M.Yes(H.send1(part, mk, i, parts, ms))) ->
    H.Turn(parts, ms, w, H.due_at(parts, ms, i), B.visit(cell, part, parts, t, i, w)):
  match cell part mk w:
    case None{} +part +mk B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      H.turn_none(parts, ms, cells, done, todo, sold, wrong, lost, i, hw)
    case Some{+c} Some{+p} Some{+m} +w:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : H.Turn(parts, ms, w, H.due_of(_, List.get(&2, H.Mark, ms, i)), B.visit(Some{c}, Some{p}, parts, t, i, w))
      %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, ms, i), Some{m}, em) : H.Turn(parts, ms, w, H.due_of(Some{p}, _), B.visit(Some{c}, Some{p}, parts, t, i, w))
      +z = {(%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : {H.old_mass(_, List.get(&2, H.Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
        %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, ms, i), Some{m}, em) : {H.old_mass(Some{p}, _, List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
        %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{c}, ec) : {H.old_mass(Some{p}, Some{m}, _) == H.mass(p, m, c) : Nat}
        {==}) : {H.mass_at(parts, ms, B.cells_of(w), i) == H.mass(p, m, c) : Nat}}
      H.settle_ok(B.update(Some{p}, c, parts, t, i, w), parts, ms, i, p, m, w, H.mass(p, m, c), ep, em, z, H.update_ok(p, m, c, parts, ms, t, i, w, hw, f, sd, z))
    case Some{+c} None{} None{} +w:
      H.no_yes(H.Turn(parts, ms, w, H.due_at(parts, ms, i), B.visit(Some{c}, None{}, parts, t, i, w)), f)
    case Some{+c} None{} Some{+m} +w:
      H.no_yes(H.Turn(parts, ms, w, H.due_at(parts, ms, i), B.visit(Some{c}, None{}, parts, t, i, w)), f)
    case Some{+c} Some{+p} None{} +w:
      H.no_yes(H.Turn(parts, ms, w, H.due_at(parts, ms, i), B.visit(Some{c}, Some{p}, parts, t, i, w)), f)

# What stands in the cell of block i weighs what the marks say.
def weighs(+parts: +List<B.Part>, +ms: +List<H.Mark>, +w: B.Work, +i: Nat, +p: B.Part, +m: H.Mark, +c: B.Cell, +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>},
  +em: {List.get(&2, H.Mark, ms, i) == Some{m} : Maybe<&2, H.Mark>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}) -> {H.mass_at(parts, ms, B.cells_of(w), i) == H.mass(p, m, c) : Nat}:
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : {H.old_mass(_, List.get(&2, H.Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, ms, i), Some{m}, em) : {H.old_mass(Some{p}, _, List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{c}, ec) : {H.old_mass(Some{p}, Some{m}, _) == H.mass(p, m, c) : Nat}
  {==}

def holds_at(+parts: +List<B.Part>, +ms: +List<H.Mark>, +w: B.Work, +i: Nat, +p: B.Part, +m: H.Mark, +c: B.Cell, +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>},
  +em: {List.get(&2, H.Mark, ms, i) == Some{m} : Maybe<&2, H.Mark>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +hw: M.Yes(H.sane(parts, ms, w))) -> M.Yes(H.hold(parts, ms, i, p, m, c)):
  %ec : M.Yes(H.fits(Some{p}, Some{m}, _, i, parts, ms))
  %em : M.Yes(H.fits(Some{p}, _, List.get(&2, B.Cell, B.cells_of(w), i), i, parts, ms))
  %ep : M.Yes(H.fits(_, List.get(&2, H.Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i), i, parts, ms))
  H.fine_in(parts, ms, w, i, hw)

def not_and(b: Bool, a: M.Yes(b), n: M.Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(n)
    case False{}:
      M.clash(a)

def quiet_no(a: M.Item, +q: H.Kinds, +h: M.Yes(H.allow(q, a)), +n: M.Yes(quiet(q))) -> Empty:
  match a:
    case M.Coal{}:
      not_and(H.allow(q, M.Coal{}), h, M.left(Bool.not(H.allow(q, M.Coal{})), Bool.not(H.allow(q, M.Sand{})) && Bool.not(H.allow(q, M.Silicon{})), n))
    case M.Sand{}:
      not_and(H.allow(q, M.Sand{}), h, M.left(Bool.not(H.allow(q, M.Sand{})), Bool.not(H.allow(q, M.Silicon{})), M.right(Bool.not(H.allow(q, M.Coal{})), Bool.not(H.allow(q, M.Sand{})) && Bool.not(H.allow(q, M.Silicon{})), n)))
    case M.Silicon{}:
      not_and(H.allow(q, M.Silicon{}), h, M.right(Bool.not(H.allow(q, M.Sand{})), Bool.not(H.allow(q, M.Silicon{})), M.right(Bool.not(H.allow(q, M.Coal{})), Bool.not(H.allow(q, M.Sand{})) && Bool.not(H.allow(q, M.Silicon{})), n)))

# An unmarked belt is empty.
def quiet_load(l: M.Load, +q: H.Kinds, +h: M.Yes(H.load_ok(q, l)), +n: M.Yes(quiet(q))) -> {l == M.Empty{} : M.Load}:
  match l:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, quiet_no(a, q, h, n))
    case M.Two{+a, +p, +b, +r}:
      Empty.absurd({M.Two{a, p, b, r} == M.Empty{} : M.Load}, quiet_no(a, q, M.left(H.allow(q, a), H.allow(q, b), h), n))
    case M.Three{+a, +p, +b, +r, +c, +s}:
      Empty.absurd({M.Three{a, p, b, r, c, s} == M.Empty{} : M.Load}, quiet_no(a, q, M.left(H.allow(q, a), H.allow(q, b) && H.allow(q, c), h), n))

# No silicon where none is marked.
def no_silicon(s: Nat, +q: H.Kinds, +coal: Nat, +sand: Nat, +h: M.Yes(H.store_ok(q, coal, sand, s)), +n: {H.allow(q, M.Silicon{}) == False{} : Bool}) -> {s == 0n : Nat}:
  match s:
    case 0n:
      {==}
    case 1n++p:
      +a = H.imp(H.some(coal), H.allow(q, M.Coal{}))
      +b = H.imp(H.some(sand), H.allow(q, M.Sand{}))
      Empty.absurd({1n+p == 0n : Nat}, M.clash(Equal.trans(Bool, False{}, H.allow(q, M.Silicon{}), True{}, Equal.sym(Bool, H.allow(q, M.Silicon{}), False{}, n),
        M.right(b, H.allow(q, M.Silicon{}), M.right(a, b && H.allow(q, M.Silicon{}), h)))))


# ---- Bad stays bad through a pass ----

def next_ne(i: Nat) -> {Nat.is_eq(i, 1n+i) == False{} : Bool}:
  match i:
    case 0n:
      {==}
    case 1n+p:
      next_ne(p)

def visit_broken(+cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h: M.Yes(W.broken(w))) -> M.Yes(W.broken(B.visit(cell, part, parts, t, i, w))):
  W.visit_seen(cell, part, parts, t, i, w, W.Broken{}, W.Room{}, 1n+i, next_ne(i), h)

def run_broken(fuel: Nat, w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +h: M.Yes(W.broken(w))) -> M.Yes(W.broken(B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 0n B.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      {==}
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      run_broken(f, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1), parts, t,
        visit_broken(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, h))

# Another block's turn is over: j is still in the order.
def popped(now: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +y: W.Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool},
  +h: M.Yes(W.placed(now, y, j, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}))) -> M.Yes(W.placed(now, y, j, B.Work{cells, done, rest, sold, wrong, lost})):
  (%ne : M.Yes(W.eye(y, List.get(&2, B.Cell, cells, j)) && ((_ || B.has_nat(rest, j)) || (Bool.not(now) && (B.asleep(List.get(&2, B.Cell, cells, j)) || B.has_nat(done, j)))))
    h)

# The lead item at the belt's own turn.
def own_turn(+k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +t: B.Tick, +w: B.Work, +h: M.Yes(W.eye(W.Lead{k, speed}, List.get(&2, B.Cell, B.cells_of(w), o)))) ->
    M.Yes(next(k, speed, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), o), List.get(&2, B.Part, parts, o), parts, t, o, w))):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), Some{B.Track{speed, armored, rot, Some{v}, False{}}}, eo) :
    M.Yes(next(k, speed, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), o), _, parts, t, o, w)))
  lead_visit(List.get(&2, B.Cell, B.cells_of(w), o), k, speed, parts, t, o, v, armored, rot, w, {==}, ev, h)

def turn_at(+i: Nat, +k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +t: B.Tick, +w: B.Work, +same: M.Yes(Nat.is_eq(i, o)), +h: M.Yes(W.eye(W.Lead{k, speed}, List.get(&2, B.Cell, B.cells_of(w), o)))) ->
    M.Yes(next(k, speed, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), parts, t, i, w))):
  %Equal.sym(Nat, i, o, M.nat_sound(i, o, same)) : M.Yes(next(k, speed, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), _), List.get(&2, B.Part, parts, _), parts, t, _, w)))
  own_turn(k, parts, o, v, speed, armored, rot, eo, ev, t, w, h)

def bad_visit(same: Bool, +k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +e: {Nat.is_eq(i, o) == same : Bool},
  +h: M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}))) ->
    M.Yes(bad(k, speed, o, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match same:
    case True{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      next_bad(k, speed, o, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1),
        turn_at(i, k, parts, o, v, speed, armored, rot, eo, ev, t, w1, e, W.placed_eye(B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, False{}, W.Lead{k, speed}, o, h)))
    case False{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +u = B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1)
      W.or_right(W.broken(u), W.placed(False{}, W.Lead{k, speed}, o, u),
        W.visit_seen(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, W.Place{False{}}, W.Lead{k, speed}, o, e, popped(False{}, cells, done, i, rest, sold, wrong, lost, W.Lead{k, speed}, o, e, h)))

def run_bad(fuel: Nat, w: B.Work, +k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +t: B.Tick, +h: M.Yes(bad(k, speed, o, w))) -> M.Yes(bad(k, speed, o, B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 0n B.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      {==}
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w0 = {B.Work{cells, done, Con{i, rest}, sold, wrong, lost} : B.Work}
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +u = B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1)
      run_bad(f, u, k, parts, o, v, speed, armored, rot, eo, ev, t, W.or_else(W.broken(w0), W.placed(False{}, W.Lead{k, speed}, o, w0), M.Yes(bad(k, speed, o, u)), h,
        a => W.or_left(W.broken(u), W.placed(False{}, W.Lead{k, speed}, o, u), visit_broken(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, a)),
        +b => bad_visit(Nat.is_eq(i, o), k, parts, o, v, speed, armored, rot, eo, ev, t, cells, done, i, rest, sold, wrong, lost, {==}, b)))

def run_next(k: Nat, +fuel: Nat, +w: B.Work, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +t: B.Tick, +h: M.Yes(next(k, speed, o, w))) -> M.Yes(next(k, speed, o, B.run(fuel, parts, t, w))):
  match k:
    case 0n:
      run_broken(fuel, w, parts, t, h)
    case 1n++j:
      run_bad(fuel, w, j, parts, o, v, speed, armored, rot, eo, ev, t, h)

def hit_step(same: Bool, +f: Nat, +k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +e: {Nat.is_eq(i, o) == same : Bool},
  +h: M.Yes(W.placed(True{}, W.Lead{k, speed}, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost})),
  more: @u:B.Work -> M.Yes(W.placed(True{}, W.Lead{k, speed}, o, u)) -> M.Yes(next(k, speed, o, B.run(f, parts, t, u)))) ->
    M.Yes(next(k, speed, o, B.run(f, parts, t, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})))):
  match same:
    case True{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      run_next(k, f, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1), parts, o, v, speed, armored, rot, eo, ev, t,
        turn_at(i, k, parts, o, v, speed, armored, rot, eo, ev, t, w1, e, W.placed_eye(B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, True{}, W.Lead{k, speed}, o, h)))
    case False{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      more(B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1),
        W.visit_seen(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, W.Place{True{}}, W.Lead{k, speed}, o, e, popped(True{}, cells, done, i, rest, sold, wrong, lost, W.Lead{k, speed}, o, e, h)))

# The belt is still to be updated in this tick: at the end of it the item is one update further.
def run_hit(fuel: Nat, w: B.Work, +k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +t: B.Tick, +h: M.Yes(W.placed(True{}, W.Lead{k, speed}, o, w))) -> M.Yes(next(k, speed, o, B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      H.no_yes(M.Yes(next(k, speed, o, B.Work{cells, done, Nil{}, sold, wrong, lost})), M.right(W.eye(W.Lead{k, speed}, List.get(&2, B.Cell, cells, o)), False{}, h))
    case 0n B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      next_broken(k, speed, o, B.Work{cells, done, Con{i, rest}, sold, wrong, True{}}, {==})
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      H.no_yes(M.Yes(next(k, speed, o, B.Work{cells, done, Nil{}, sold, wrong, lost})), M.right(W.eye(W.Lead{k, speed}, List.get(&2, B.Cell, cells, o)), False{}, h))
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      hit_step(Nat.is_eq(i, o), f, k, parts, o, v, speed, armored, rot, eo, ev, t, cells, done, i, rest, sold, wrong, lost, {==}, h,
        u => +g => run_hit(f, u, k, parts, o, v, speed, armored, rot, eo, ev, t, g))

# ---- Feeding ----

def Filled_seen(f: B.Fill, +now: W.Mode, +y: W.Eye, +j: Nat) -> Data:
  match f:
    case B.Fill{level, count, +w}:
      M.Yes(W.seen(now, y, j, w))

def fed_seen(got: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +now: W.Mode, +y: W.Eye, +j: Nat, +h: M.Yes(W.seen(now, y, j, w)), g: W.Maybe_seen(got, now, y, j)) -> Filled_seen(B.fed(got, level, unit, count, w), now, y, j):
  match got:
    case None{}:
      h
    case Some{+v}:
      g

def fill_seen(n: Nat, f: B.Fill, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +now: W.Mode, +y: W.Eye, +j: Nat, +h: Filled_seen(f, now, y, j)) ->
    Filled_seen(B.fill.go(n, parts, t, entry, dir, back, unit, item, f), now, y, j):
  match n:
    case 0n:
      h
    case 1n++p:
      match f:
        case B.Fill{+level, +count, +w}:
          +got = B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w)
          fill_seen(p, B.fed(got, level, unit, count, w), parts, t, entry, dir, back, unit, item, now, y, j,
            fed_seen(got, level, unit, count, w, now, y, j, h, W.ripe_seen(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, now, y, j, h)))

def capped_seen(f: B.Fill, +unit: Nat, +now: W.Mode, +y: W.Eye, +j: Nat, h: Filled_seen(f, now, y, j)) -> Filled_seen(B.capped(unit, f), now, y, j):
  match f:
    case B.Fill{level, count, w}:
      h

def absorb_seen(f: B.Fill, acc: B.Pour, item: M.Item, +now: W.Mode, +y: W.Eye, +j: Nat, h: Filled_seen(f, now, y, j)) -> M.Yes(W.seen(now, y, j, B.work_of(B.absorb(f, acc, item)))):
  match f acc item:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      h

def pour_seen(fs: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +now: W.Mode, +y: W.Eye, +j: Nat, +h: M.Yes(W.seen(now, y, j, B.work_of(acc)))) ->
    M.Yes(W.seen(now, y, j, B.work_of(B.pour(fs, parts, t, levels, acc)))):
  match fs:
    case Nil{}:
      h
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +rest}:
      +f = {B.Feed{entry, dir, back, item, rate} : B.Feed}
      +w = B.work_of(acc)
      +begin = {B.Fill{Nat.add(Rate.num(rate), P.head0(levels)), 0n, w} : B.Fill}
      pour_seen(rest, parts, t, P.tail0(levels), B.absorb(B.fill(f, parts, t, P.head0(levels), w), acc, item), now, y, j,
        absorb_seen(B.fill(f, parts, t, P.head0(levels), w), acc, item, now, y, j,
          capped_seen(B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, begin), Rate.den(rate), now, y, j,
            fill_seen(6n, begin, parts, t, entry, dir, back, Rate.den(rate), item, now, y, j, h))))

# ---- A bad machine faults ----

def faulted(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

def stays(p: B.Pour, clock: Nat, m: B.Plant) -> M.Yes(faulted(B.after(m, B.close(p, clock, True{})))):
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def nothing(p: B.Pour, clock: Nat) -> {M.silicon_in(B.report_of(B.close(p, clock, True{}))) == 0n : Nat}:
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def still_faulted(x: B.Live, +e: M.Yes(faulted(x))) -> M.Yes(faulted(B.step(x))):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))
      %Equal.sym(Bool, fault, True{}, e) : M.Yes(faulted(B.after(B.Plant{parts, feeds}, B.close(p, now, _))))
      stays(p, now, B.Plant{parts, feeds})

def badly(+k: Nat, +speed: U32, +o: Nat, x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault || W.placed(False{}, W.Lead{k, speed}, o, B.Work{cells, Nil{}, order, 0n, False{}, False{}})

def nextly(k: Nat, +speed: U32, +o: Nat, +x: B.Live) -> Bool:
  match k:
    case 0n:
      faulted(x)
    case 1n++j:
      badly(j, speed, o, x)

def fault_badly(+k: Nat, +speed: U32, +o: Nat, x: B.Live, +h: M.Yes(faulted(x))) -> M.Yes(badly(k, speed, o, x)):
  match x:
    case B.Live{m, B.State{+cells, +order, levels, clock, warm, +fault}}:
      W.or_left(fault, W.placed(False{}, W.Lead{k, speed}, o, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), h)

def fault_nextly(k: Nat, +speed: U32, +o: Nat, +x: B.Live, +h: M.Yes(faulted(x))) -> M.Yes(nextly(k, speed, o, x)):
  match k:
    case 0n:
      h
    case 1n++j:
      fault_badly(j, speed, o, x, h)

def nextly_badly(k: Nat, +speed: U32, +o: Nat, x: B.Live, +h: M.Yes(nextly(k, speed, o, x))) -> M.Yes(badly(k, speed, o, x)):
  match k x:
    case 0n +x:
      fault_badly(0n, speed, o, x, h)
    case 1n++j B.Live{m, B.State{+cells, +order, levels, clock, warm, +fault}}:
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      W.or_else(fault, W.placed(False{}, W.Lead{j, speed}, o, w), M.Yes(fault || W.placed(False{}, W.Lead{1n+j, speed}, o, w)), h,
        a => W.or_left(fault, W.placed(False{}, W.Lead{1n+j, speed}, o, w), a),
        b => W.or_right(fault, W.placed(False{}, W.Lead{1n+j, speed}, o, w), later_seen(w, False{}, j, speed, o, b)))

# At the end of a tick the order is what was done with and what is left.
def reorder(+cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +y: W.Eye, +j: Nat, +h: M.Yes(W.placed(False{}, y, j, B.Work{cells, done, todo, sold, wrong, lost}))) ->
    M.Yes(W.placed(False{}, y, j, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, todo), 0n, False{}, False{}})):
  +c = List.get(&2, B.Cell, cells, j)
  +new = B.has_nat(List.reverse.go(&2, Nat, done, todo), j)
  M.joined(W.eye(y, c), new || (B.asleep(c) || False{}), M.left(W.eye(y, c), W.lined(False{}, j, c, done, todo), h),
    W.or_else(B.has_nat(todo, j), B.asleep(c) || B.has_nat(done, j), M.Yes(new || (B.asleep(c) || False{})), M.right(W.eye(y, c), W.lined(False{}, j, c, done, todo), h),
      a => W.or_left(new, B.asleep(c) || False{}, W.has_rev(done, todo, j, W.or_right(B.has_nat(done, j), B.has_nat(todo, j), a))),
      b => W.or_else(B.asleep(c), B.has_nat(done, j), M.Yes(new || (B.asleep(c) || False{})), b,
        s => W.or_right(new, B.asleep(c) || False{}, W.or_left(B.asleep(c), False{}, s)),
        d => W.or_left(new, B.asleep(c) || False{}, W.has_rev(done, todo, j, W.or_left(B.has_nat(done, j), B.has_nat(todo, j), d))))))

def close_bad(p: B.Pour, +k: Nat, +speed: U32, +o: Nat, +clock: Nat, +fault: Bool, +m: B.Plant, +h: M.Yes(bad(k, speed, o, B.work_of(p)))) -> M.Yes(badly(k, speed, o, B.after(m, B.close(p, clock, fault)))):
  match p:
    case B.Pour{levels, coal, sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      +f2 = {fault || (lost || wrong) : Bool}
      +w2 = {B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, todo), 0n, False{}, False{}} : B.Work}
      W.or_else(lost || wrong, W.placed(False{}, W.Lead{k, speed}, o, B.Work{cells, done, todo, sold, wrong, lost}), M.Yes(f2 || W.placed(False{}, W.Lead{k, speed}, o, w2)), h,
        a => W.or_left(f2, W.placed(False{}, W.Lead{k, speed}, o, w2), W.or_right(fault, lost || wrong, a)),
        +b => W.or_right(f2, W.placed(False{}, W.Lead{k, speed}, o, w2), reorder(cells, done, todo, sold, wrong, lost, W.Lead{k, speed}, o, b)))

def close_broken(p: B.Pour, +clock: Nat, +fault: Bool, +m: B.Plant, +h: M.Yes(W.broken(B.work_of(p)))) -> M.Yes(faulted(B.after(m, B.close(p, clock, fault)))):
  match p:
    case B.Pour{levels, coal, sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      W.or_right(fault, lost || wrong, h)

def close_next(k: Nat, +p: B.Pour, +speed: U32, +o: Nat, +clock: Nat, +fault: Bool, +m: B.Plant, +h: M.Yes(next(k, speed, o, B.work_of(p)))) -> M.Yes(nextly(k, speed, o, B.after(m, B.close(p, clock, fault)))):
  match k:
    case 0n:
      close_broken(p, clock, fault, m, h)
    case 1n++j:
      close_bad(p, j, speed, o, clock, fault, m, h)

def ran_hit(p: B.Pour, +k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +t: B.Tick, +h: M.Yes(W.placed(True{}, W.Lead{k, speed}, o, B.work_of(p)))) -> M.Yes(next(k, speed, o, B.work_of(B.ran(parts, t, p)))):
  match p:
    case B.Pour{levels, coal, sand, +w}:
      run_hit(Nat.mul(4n, List.length(&2, B.Part, parts)), w, k, parts, o, v, speed, armored, rot, eo, ev, t, h)

def zero_awake(nap: Nat, +load: M.Load, +low: U32, +z: M.Yes(Nat.is_eq(nap, 0n)), +b: M.Yes(B.asleep(Some{B.Belt{load, low, nap}}) || False{})) -> Empty:
  match nap:
    case 0n:
      M.clash(b)
    case 1n+p:
      M.clash(z)

# A belt with an item at its head is awake.
def awake(c: Maybe<&2, B.Cell>, +k: Nat, +speed: U32, +in: Bool, +h: M.Yes(W.eye(W.Lead{k, speed}, c)), +l: M.Yes(in || (B.asleep(c) || False{}))) -> M.Yes(in || False{}):
  match c:
    case Some{B.Belt{+load, +low, +nap}}:
      W.or_else(in, B.asleep(Some{B.Belt{load, low, nap}}) || False{}, M.Yes(in || False{}), l,
        a => W.or_left(in, False{}, a),
        +b => Empty.absurd(M.Yes(in || False{}), zero_awake(nap, load, low, M.left(Nat.is_eq(nap, 0n), W.heads(load, k, speed), h), b)))
    case None{}:
      H.no_yes(M.Yes(in || False{}), h)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(in || False{}), h)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      H.no_yes(M.Yes(in || False{}), h)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(in || False{}), h)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      H.no_yes(M.Yes(in || False{}), h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(in || False{}), h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(in || False{}), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(M.Yes(in || False{}), h)
    case Some{B.Still{}}:
      H.no_yes(M.Yes(in || False{}), h)

def lead_step(+k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +feeds: +List<B.Feed>, s: B.State, +h: M.Yes(badly(k, speed, o, B.Live{B.Plant{parts, feeds}, s}))) -> M.Yes(nextly(k, speed, o, B.step(B.Live{B.Plant{parts, feeds}, s}))):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +x = {B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}} : B.Live}
      +w0 = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p0 = {B.Pour{Nil{}, 0n, 0n, w0} : B.Pour}
      +p1 = B.pour(feeds, parts, t, levels, p0)
      +c = List.get(&2, B.Cell, cells, o)
      W.or_else(fault, W.placed(False{}, W.Lead{k, speed}, o, w0), M.Yes(nextly(k, speed, o, B.step(x))), h,
        +a => fault_nextly(k, speed, o, B.step(x), still_faulted(x, a)),
        +b => close_next(k, B.ran(parts, t, p1), speed, o, now, fault, B.Plant{parts, feeds}, ran_hit(p1, k, parts, o, v, speed, armored, rot, eo, ev, t,
          pour_seen(feeds, parts, t, levels, p0, W.Place{True{}}, W.Lead{k, speed}, o,
            M.joined(W.eye(W.Lead{k, speed}, c), B.has_nat(order, o) || False{}, M.left(W.eye(W.Lead{k, speed}, c), W.lined(False{}, o, c, Nil{}, order), b),
              awake(c, k, speed, B.has_nat(order, o), M.left(W.eye(W.Lead{k, speed}, c), W.lined(False{}, o, c, Nil{}, order), b), M.right(W.eye(W.Lead{k, speed}, c), W.lined(False{}, o, c, Nil{}, order), b)))))))

# From a bad machine on, a fault comes in 1 + k ticks at the latest, and stays.
def after_with(r: B.After, +m: B.Plant, +n: Nat, +k: Nat, +speed: U32, +o: Nat, +h: M.Yes(badly(k, speed, o, B.after(m, r))), ih: @s:B.State -> M.Yes(badly(k, speed, o, B.Live{m, s})) -> M.Yes(faulted(C.run(~B.Live, ~B.step, n, B.Live{m, s})))) ->
    M.Yes(faulted(C.run(~B.Live, ~B.step, n, B.after(m, r)))):
  match r:
    case B.After{+s, rep}:
      ih(s, h)

def soon_faults(k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +feeds: +List<B.Feed>) -> @s:B.State -> M.Yes(badly(k, speed, o, B.Live{B.Plant{parts, feeds}, s})) -> M.Yes(faulted(C.run(~B.Live, ~B.step, 1n+k, B.Live{B.Plant{parts, feeds}, s}))):
  match k:
    case 0n:
      s => +h => lead_step(0n, parts, o, v, speed, armored, rot, eo, ev, feeds, s, h)
    case 1n++j:
      +s => +h => after_with(B.tick(B.Plant{parts, feeds}, s), B.Plant{parts, feeds}, 1n+j, j, speed, o, lead_step(1n+j, parts, o, v, speed, armored, rot, eo, ev, feeds, s, h), soon_faults(j, parts, o, v, speed, armored, rot, eo, ev, feeds))

def bad_faults(n: Nat, +k: Nat, +parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +feeds: +List<B.Feed>) -> @s:B.State -> M.Yes(badly(k, speed, o, B.Live{B.Plant{parts, feeds}, s})) -> M.Yes(faulted(C.run(~B.Live, ~B.step, Nat.add(n, 1n+k), B.Live{B.Plant{parts, feeds}, s}))):
  match n:
    case 0n:
      soon_faults(k, parts, o, v, speed, armored, rot, eo, ev, feeds)
    case 1n++p:
      +s => +h => after_with(B.tick(B.Plant{parts, feeds}, s), B.Plant{parts, feeds}, Nat.add(p, 1n+k), k, speed, o,
        nextly_badly(k, speed, o, B.step(B.Live{B.Plant{parts, feeds}, s}), lead_step(k, parts, o, v, speed, armored, rot, eo, ev, feeds, s, h)), bad_faults(p, k, parts, o, v, speed, armored, rot, eo, ev, feeds))

# ---- While nothing goes wrong ----

def no_true(b: Bool, +c: Bool, +e: {c == False{} : Bool}, f: M.Yes(b) -> M.Yes(c)) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(Equal.trans(Bool, False{}, c, True{}, Equal.sym(Bool, c, False{}, e), f({==}))))
    case False{}:
      {==}

def both_ways(+b: Bool, +e: {b == False{} : Bool}, +h: M.Yes(b)) -> Empty:
  M.clash(Equal.trans(Bool, False{}, b, True{}, Equal.sym(Bool, b, False{}, e), h))

# The unmarked belt o at its own turn stays empty.
def quiet_turn(cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<H.Mark>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +mo: H.Mark, +t: B.Tick, +w: B.Work,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>}, +qo: M.Yes(quiet(H.main_of(mo))),
  +hw: M.Yes(H.sane(parts, ms, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == cell : Maybe<&2, B.Cell>}, +h: M.Yes(W.eye(W.Room{}, cell))) ->
    M.Yes(W.placed(False{}, W.Room{}, o, B.visit(cell, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))):
  match cell:
    case Some{B.Belt{+load, +low, +nap}}:
      +l = {quiet_load(load, H.main_of(mo), M.right(Bool.not(H.is_oven(B.Track{speed, armored, rot, Some{v}, False{}})), H.load_ok(H.main_of(mo), load), holds_at(parts, ms, w, o, B.Track{speed, armored, rot, Some{v}, False{}}, mo, B.Belt{load, low, nap}, eo, ko, ec, hw)), qo) : {load == M.Empty{} : M.Load}}
      %Equal.sym(M.Load, load, M.Empty{}, l) : M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Belt{_, low, nap}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w)))
      own_seen(B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, o, w, W.Room{}, B.Belt{load, low, nap}, ec, {==})
    case None{}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(None{}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Smelt{z0, z1, z2, z3, z4}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Lanes{z0, z1, z2, z3, z4}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Flips{z0, z1, z2, z3}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Lift{z0, z1, z2}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)
    case Some{B.Still{}}:
      H.no_yes(M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Still{}}, Some{B.Track{speed, armored, rot, Some{v}, False{}}}, parts, t, o, w))), h)

# ---- The bridge end's own turn ----

# The belt o is empty with room, whatever cell it has.
def with_belt(cell: Maybe<&2, B.Cell>, -G: Data, +parts: +List<B.Part>, +ms: +List<H.Mark>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +mo: H.Mark, +w: B.Work,
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>}, +qo: M.Yes(quiet(H.main_of(mo))),
  +hw: M.Yes(H.sane(parts, ms, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == cell : Maybe<&2, B.Cell>}, +h: M.Yes(W.eye(W.Room{}, cell)),
  g: @low:U32 -> @nap:Nat -> {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>} -> M.Yes(M.open(low, False{}) && M.open(low, True{})) -> G) -> G:
  match cell:
    case Some{B.Belt{+load, +low, +nap}}:
      +l = {quiet_load(load, H.main_of(mo), M.right(Bool.not(H.is_oven(B.Track{speed, armored, rot, Some{v}, False{}})), H.load_ok(H.main_of(mo), load), holds_at(parts, ms, w, o, B.Track{speed, armored, rot, Some{v}, False{}}, mo, B.Belt{load, low, nap}, eo, ko, ec, hw)), qo) : {load == M.Empty{} : M.Load}}
      g(low, nap, (%l : {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{_, low, nap}} : Maybe<&2, B.Cell>}
        ec), (%l : M.Yes(W.roomy(_, low))
        h))
    case None{}:
      H.no_yes(G, h)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(G, h)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      H.no_yes(G, h)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(G, h)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      H.no_yes(G, h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(G, h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(G, h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(G, h)
    case Some{B.Still{}}:
      H.no_yes(G, h)

def wants_sand(+parts: +List<B.Part>, +cells: +List<B.Cell>, +o: Nat, +e: Nat, +dir: Game.Rot, +open: B.Sides, +cl: Bool, +si: Bool, +op: M.Yes(B.bit(open, dir)),
  +a: M.Yes(B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Sand{}))) ->
    {B.wants(parts, cells, B.plain(e), B.Offer{True{}, cl, si, open, None{}}, B.Way{o, dir}) == Some{M.Sand{}} : Maybe<&2, M.Item>}:
  +ok = B.bit(open, dir) && True{}
  +c = {ok && (cl && B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Coal{})) : Bool}
  +i = {ok && (si && B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Silicon{})) : Bool}
  +acc = B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Sand{})
  %Equal.sym(Bool, B.bit(open, dir), True{}, op) : {B.first3((_ && True{}) && acc, c, i) == Some{M.Sand{}} : Maybe<&2, M.Item>}
  %Equal.sym(Bool, acc, True{}, a) : {B.first3(_, c, i) == Some{M.Sand{}} : Maybe<&2, M.Item>}
  {==}

def wants_coal(+parts: +List<B.Part>, +cells: +List<B.Cell>, +o: Nat, +e: Nat, +dir: Game.Rot, +open: B.Sides, +si: Bool, +op: M.Yes(B.bit(open, dir)),
  +a: M.Yes(B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Coal{}))) ->
    {B.wants(parts, cells, B.plain(e), B.Offer{False{}, True{}, si, open, None{}}, B.Way{o, dir}) == Some{M.Coal{}} : Maybe<&2, M.Item>}:
  +ok = B.bit(open, dir) && True{}
  +i = {ok && (si && B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Silicon{})) : Bool}
  +acc = B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Coal{})
  %and_no(ok) : {B.first3(_, ok && acc, i) == Some{M.Coal{}} : Maybe<&2, M.Item>}
  %Equal.sym(Bool, B.bit(open, dir), True{}, op) : {B.first3(False{}, (_ && True{}) && acc, i) == Some{M.Coal{}} : Maybe<&2, M.Item>}
  %Equal.sym(Bool, acc, True{}, a) : {B.first3(False{}, _, i) == Some{M.Coal{}} : Maybe<&2, M.Item>}
  {==}

def end_goes(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +w: B.Work, turn: Nat, sand: Nat, coal: Nat, silicon: Nat, +tk: M.Item, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +low: U32, +nap: Nat,
  +hw: M.Yes(H.sane(parts, ms, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), e) == Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}} : Maybe<&2, B.Cell>}, +ht: M.Yes(Nat.is_eq(turn, 0n)),
  +eb: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>}, +room: M.Yes(M.open(low, False{}) && M.open(low, True{})), +po: M.Yes(W.placed(False{}, W.Room{}, o, w)),
  +nb: {bad(k, speed, o, B.visit(Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)) == False{} : Bool}) ->
    M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)),
      M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))):
  match turn sand coal silicon:
    case 1n++z +sand +coal +silicon:
      Empty.absurd(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Stock{sand, coal, silicon, tk, 1n+z, buffer, count, had}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)),
        M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Stock{sand, coal, silicon, tk, 1n+z, buffer, count, had}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), M.clash(ht))
    case 0n 1n++z +coal +silicon:
      +u = B.visit(Some{B.Stock{1n+z, coal, silicon, tk, 0n, buffer, count, had}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)
      Empty.absurd(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), u), M.Yes(W.placed(False{}, W.Turn{}, e, u))),
        both_ways(bad(k, speed, o, u), nb, W.or_right(W.broken(u), W.placed(False{}, W.Lead{k, speed}, o, u),
          first_goes(parts, t, o, v, k, speed, armored, rot, dir, e, M.Sand{}, w, low, nap, eo, eb, en, room, {==}, placed_line(w, W.Room{}, o, po), ne, more, B.Offer{True{}, B.has(coal), B.has(silicon), open, None{}},
            wants_sand(parts, B.cells_of(w), o, e, dir, open, B.has(coal), B.has(silicon), op, takes_it(parts, B.cells_of(w), o, v, k, speed, armored, rot, dir, e, M.Sand{}, low, nap, eo, eb, en, room)),
            1n+z, coal, silicon, tk, buffer, count))))
    case 0n 0n 1n++z +silicon:
      +u = B.visit(Some{B.Stock{0n, 1n+z, silicon, tk, 0n, buffer, count, had}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)
      Empty.absurd(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), u), M.Yes(W.placed(False{}, W.Turn{}, e, u))),
        both_ways(bad(k, speed, o, u), nb, W.or_right(W.broken(u), W.placed(False{}, W.Lead{k, speed}, o, u),
          first_goes(parts, t, o, v, k, speed, armored, rot, dir, e, M.Coal{}, w, low, nap, eo, eb, en, room, {==}, placed_line(w, W.Room{}, o, po), ne, more, B.Offer{False{}, True{}, B.has(silicon), open, None{}},
            wants_coal(parts, B.cells_of(w), o, e, dir, open, B.has(silicon), op, takes_it(parts, B.cells_of(w), o, v, k, speed, armored, rot, dir, e, M.Coal{}, low, nap, eo, eb, en, room)),
            0n, 1n+z, silicon, tk, buffer, count))))
    case 0n 0n 0n 1n++z:
      +u = B.visit(Some{B.Stock{0n, 0n, 1n+z, tk, 0n, buffer, count, had}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)
      +hc = holds_at(parts, ms, w, e, B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, B.Stock{0n, 0n, 1n+z, tk, 0n, buffer, count, had}, ee, ke, ec, hw)
      Empty.absurd(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), u), M.Yes(W.placed(False{}, W.Turn{}, e, u))),
        both_ways(H.allow(H.main_of(me), M.Silicon{}), qe, M.left(H.allow(H.main_of(me), M.Silicon{}), H.queue_ok(H.main_of(me), buffer), hc)))
    case 0n 0n 0n 0n:
      +c = {B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, had} : B.Cell}
      +d = {B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, False{}} : B.Cell}
      +hc = {holds_at(parts, ms, w, e, B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, c, ee, ke, ec, hw) : M.Yes(H.hold(parts, ms, e, B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, c))}
      %Equal.sym(B.Moved, B.out_go(B.unload(parts, t, e, B.Way{o, dir} <> more, 0n, B.Offer{False{}, False{}, False{}, open, None{}}, w), 0n, 0n, 0n, tk, 0n, buffer, count, w), B.Moved{d, w},
        none_goes(parts, t, e, B.Way{o, dir} <> more, open, w, tk, buffer, count)) :
        M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.settle(e, _)), M.Yes(W.placed(False{}, W.Turn{}, e, B.settle(e, _))))
      (H.settle_ok(B.Moved{d, w}, parts, ms, e, B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, w, H.mass(B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, c), ee, ke, weighs(parts, ms, w, e, B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, c, ee, ke, ec),
          H.kept_same(parts, ms, e, B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, w, Nat.add(H.mass(B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, c), H.pay(B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me)), d, hw, hc, A.le_add_r(H.mass(B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me, c), H.pay(B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}, me)))),
        own_seen(d, e, w, W.Turn{}, c, ec, {==}))

def end_turn(cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +w: B.Work,
  +hw: M.Yes(H.sane(parts, ms, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), e) == cell : Maybe<&2, B.Cell>}, +h: M.Yes(W.eye(W.Turn{}, cell)), +po: M.Yes(W.placed(False{}, W.Room{}, o, w)),
  +nb: {bad(k, speed, o, B.visit(cell, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)) == False{} : Bool}) ->
    M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(cell, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(cell, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))):
  match cell:
    case Some{B.Stock{+sand, +coal, +silicon, +tk, +turn, +buffer, +count, +had}}:
      +c = {B.Stock{sand, coal, silicon, tk, turn, buffer, count, had} : B.Cell}
      with_belt(List.get(&2, B.Cell, B.cells_of(w), o), M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{c}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{c}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))),
        parts, ms, o, v, speed, armored, rot, mo, w, eo, ko, qo, hw, {==}, W.placed_eye(w, False{}, W.Room{}, o, po),
        +low => +nap => +eb => +room => end_goes(parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, w, turn, sand, coal, silicon, tk, buffer, count, had, low, nap, hw, ec, h, eb, room, po, nb))
    case None{}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(None{}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(None{}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)
    case Some{B.Belt{+z0, +z1, +z2}}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Belt{z0, z1, z2}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Belt{z0, z1, z2}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Smelt{z0, z1, z2, z3, z4}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Smelt{z0, z1, z2, z3, z4}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Lanes{z0, z1, z2, z3, z4}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Lanes{z0, z1, z2, z3, z4}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Flips{z0, z1, z2, z3}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Flips{z0, z1, z2, z3}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Lift{z0, z1, z2}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Lift{z0, z1, z2}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)
    case Some{B.Still{}}:
      H.no_yes(M.Both(H.Turn(parts, ms, w, H.due_of(Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, Some{me}), B.visit(Some{B.Still{}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Still{}}, Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}}, parts, t, e, w)))), h)

# ---- Any turn ----

# What one update does while nothing went wrong.
def Good(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +i: Nat, +u: B.Work) -> Data:
  M.Both(H.Turn(parts, ms, w, H.due_at(parts, ms, i), u), M.Both(M.Yes(W.placed(False{}, W.Turn{}, e, u)), M.Yes(W.placed(False{}, W.Room{}, o, u))))

def see(+parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> B.Work:
  B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), parts, t, i, w)

def end_parts(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +u: B.Work, +d: Nat, +ed: {d == H.due_at(parts, ms, e) : Nat},
  a: M.Both(H.Turn(parts, ms, w, d, u), M.Yes(W.placed(False{}, W.Turn{}, e, u))), +po: M.Yes(W.placed(False{}, W.Room{}, o, u))) -> Good(parts, ms, e, o, w, e, u):
  (t1, p1) = a
  ((%ed : H.Turn(parts, ms, w, _, u)
    t1), (p1, po))

def end_good(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +w: B.Work, +hw: M.Yes(H.sane(parts, ms, w)), +he: M.Yes(W.eye(W.Turn{}, List.get(&2, B.Cell, B.cells_of(w), e))), +po: M.Yes(W.placed(False{}, W.Room{}, o, w)),
  +nb: {bad(k, speed, o, see(parts, t, e, w)) == False{} : Bool}) -> Good(parts, ms, e, o, w, e, see(parts, t, e, w)):
  +cell = List.get(&2, B.Cell, B.cells_of(w), e)
  +part = {Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>}
  +sp = {Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, e), part, ee) : {part == List.get(&2, B.Part, parts, e) : Maybe<&2, B.Part>}}
  +a = {end_turn(cell, parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, w, hw, {==}, he, po,
      (%ee : {bad(k, speed, o, B.visit(cell, _, parts, t, e, w)) == False{} : Bool}
      nb)) : M.Both(H.Turn(parts, ms, w, H.due_of(part, Some{me}), B.visit(cell, part, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(cell, part, parts, t, e, w))))}
  end_parts(parts, ms, e, o, w, see(parts, t, e, w), H.due_of(List.get(&2, B.Part, parts, e), Some{me}),
    (%Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, ms, e), Some{me}, ke) : {H.due_of(List.get(&2, B.Part, parts, e), Some{me}) == H.due_of(List.get(&2, B.Part, parts, e), _) : Nat}
      {==}),
    (%sp : M.Both(H.Turn(parts, ms, w, H.due_of(_, Some{me}), B.visit(cell, _, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(cell, _, parts, t, e, w))))
      a),
    W.visit_seen(cell, List.get(&2, B.Part, parts, e), parts, t, e, w, W.Place{False{}}, W.Room{}, o, ne, po))

def other_turn(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +w: B.Work, +i: Nat, +hw: M.Yes(H.sane(parts, ms, w)), +ni: {Nat.is_eq(i, e) == False{} : Bool}) -> H.Turn(parts, ms, w, H.due_at(parts, ms, i), see(parts, t, i, w)):
  visit_kept(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), List.get(&2, H.Mark, ms, i), w, parts, ms, t, i, hw, {==}, {==}, {==}, H.fine_in(parts, ms, w, i, hw),
    (%A.add_zero(i) : M.Yes(H.send1(List.get(&2, B.Part, parts, i), List.get(&2, H.Mark, ms, i), _, parts, ms))
    send_but(parts, ms, i, 0n, e, parts, ms, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : {Nat.is_eq(_, e) == False{} : Bool}
      ni), sb)))

def belt_good(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +w: B.Work, +hw: M.Yes(H.sane(parts, ms, w)), +ho: M.Yes(W.eye(W.Room{}, List.get(&2, B.Cell, B.cells_of(w), o)))) -> M.Yes(W.placed(False{}, W.Room{}, o, see(parts, t, o, w))):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), Some{B.Track{speed, armored, rot, Some{v}, False{}}}, eo) : M.Yes(W.placed(False{}, W.Room{}, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), o), _, parts, t, o, w)))
  quiet_turn(List.get(&2, B.Cell, B.cells_of(w), o), parts, ms, o, v, speed, armored, rot, mo, t, w, eo, ko, qo, hw, {==}, ho)

def belt_part(same: Bool, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +eq: {Nat.is_eq(i, o) == same : Bool},
  +hw: M.Yes(H.sane(parts, ms, B.Work{cells, done, rest, sold, wrong, lost})), +po: M.Yes(W.placed(False{}, W.Room{}, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}))) ->
    M.Yes(W.placed(False{}, W.Room{}, o, see(parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match same:
    case True{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      %Equal.sym(Nat, i, o, M.nat_sound(i, o, eq)) : M.Yes(W.placed(False{}, W.Room{}, o, see(parts, t, _, w1)))
      belt_good(parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, w1, hw, W.placed_eye(B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, False{}, W.Room{}, o, po))
    case False{}:
      W.visit_seen(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, W.Place{False{}}, W.Room{}, o, eq, popped(False{}, cells, done, i, rest, sold, wrong, lost, W.Room{}, o, eq, po))

def good_turn(same: Bool, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +eq: {Nat.is_eq(i, e) == same : Bool},
  +hw: M.Yes(H.sane(parts, ms, B.Work{cells, done, rest, sold, wrong, lost})), +pe: M.Yes(W.placed(False{}, W.Turn{}, e, B.Work{cells, done, Con{i, rest}, sold, wrong, lost})),
  +po: M.Yes(W.placed(False{}, W.Room{}, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost})),
  +nb: {bad(k, speed, o, see(parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})) == False{} : Bool}) ->
    Good(parts, ms, e, o, B.Work{cells, done, rest, sold, wrong, lost}, i, see(parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match same:
    case True{}:
      +w0 = {B.Work{cells, done, Con{i, rest}, sold, wrong, lost} : B.Work}
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +ie = {M.nat_sound(i, e, eq) : {i == e : Nat}}
      +po1 = {popped(False{}, cells, done, i, rest, sold, wrong, lost, W.Room{}, o, (%Equal.sym(Nat, i, e, ie) : {Nat.is_eq(_, o) == False{} : Bool}
        ne), po) : M.Yes(W.placed(False{}, W.Room{}, o, w1))}
      %Equal.sym(Nat, i, e, ie) : Good(parts, ms, e, o, w1, _, see(parts, t, _, w1))
      end_good(parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, w1, hw, W.placed_eye(w0, False{}, W.Turn{}, e, pe), po1, (%ie : {bad(k, speed, o, see(parts, t, _, w1)) == False{} : Bool}
        nb))
    case False{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      (other_turn(parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, w1, i, hw, eq),
        (W.visit_seen(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, W.Place{False{}}, W.Turn{}, e, eq, popped(False{}, cells, done, i, rest, sold, wrong, lost, W.Turn{}, e, eq, pe)),
          belt_part(Nat.is_eq(i, o), parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, cells, done, i, rest, sold, wrong, lost, {==}, hw, po)))

# ---- A pass, a tick ----

def Fine(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +u: B.Work) -> Data:
  M.Both(H.Pass(parts, ms, w, u), M.Both(M.Yes(W.placed(False{}, W.Turn{}, e, u)), M.Yes(W.placed(False{}, W.Room{}, o, u))))

def fine_join(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +v: B.Work, +u: B.Work,
  a: H.Turn(parts, ms, B.Work{cells, done, rest, sold, wrong, lost}, H.due_at(parts, ms, i), v), r: Fine(parts, ms, e, o, v, u)) -> Fine(parts, ms, e, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, u):
  (b, s) = r
  (H.pass_turn(parts, ms, cells, done, rest, i, sold, wrong, lost, v, u, a, b), s)

def fine_more(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +v: B.Work, +u: B.Work,
  g: Good(parts, ms, e, o, B.Work{cells, done, rest, sold, wrong, lost}, i, v),
  more: M.Yes(H.sane(parts, ms, v)) -> M.Yes(W.placed(False{}, W.Turn{}, e, v)) -> M.Yes(W.placed(False{}, W.Room{}, o, v)) -> Fine(parts, ms, e, o, v, u)) ->
    Fine(parts, ms, e, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, u):
  (+a, r) = g
  (pe, po) = r
  fine_join(parts, ms, e, o, cells, done, i, rest, sold, wrong, lost, v, u, a, more(H.turn_sane(parts, ms, B.Work{cells, done, rest, sold, wrong, lost}, H.due_at(parts, ms, i), v, a), pe, po))

def fine_then(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +v: B.Work, +u: B.Work, a: H.Pass(parts, ms, w, v), r: Fine(parts, ms, e, o, v, u)) -> Fine(parts, ms, e, o, w, u):
  (b, s) = r
  (H.pass_then(parts, ms, w, v, u, a, b), s)

def run_good(fuel: Nat, w: B.Work, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +hw: M.Yes(H.sane(parts, ms, w)), +pe: M.Yes(W.placed(False{}, W.Turn{}, e, w)), +po: M.Yes(W.placed(False{}, W.Room{}, o, w)),
  +nb: {bad(k, speed, o, B.run(fuel, parts, t, w)) == False{} : Bool}) -> Fine(parts, ms, e, o, w, B.run(fuel, parts, t, w)):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (H.pass_none(parts, ms, B.Work{cells, done, Nil{}, sold, wrong, lost}, hw), (pe, po))
    case 0n B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      Empty.absurd(Fine(parts, ms, e, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, B.Work{cells, done, Con{i, rest}, sold, wrong, True{}}), M.clash(Equal.sym(Bool, True{}, False{}, nb)))
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (H.pass_none(parts, ms, B.Work{cells, done, Nil{}, sold, wrong, lost}, hw), (pe, po))
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +u = see(parts, t, i, w1)
      +nu = {no_true(bad(k, speed, o, u), bad(k, speed, o, B.run(f, parts, t, u)), nb, +b => run_bad(f, u, k, parts, o, v, speed, armored, rot, eo, ev, t, b)) : {bad(k, speed, o, u) == False{} : Bool}}
      fine_more(parts, ms, e, o, cells, done, i, rest, sold, wrong, lost, u, B.run(f, parts, t, u),
        good_turn(Nat.is_eq(i, e), parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, cells, done, i, rest, sold, wrong, lost, {==}, hw, pe, po, nu),
        +a => +b => +c => run_good(f, u, parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, a, b, c, nb))

def ran_good(p: B.Pour, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +t: B.Tick, +w0: B.Work, +a: H.Pass(parts, ms, w0, B.work_of(p)), +pe: M.Yes(W.placed(False{}, W.Turn{}, e, B.work_of(p))), +po: M.Yes(W.placed(False{}, W.Room{}, o, B.work_of(p))),
  +nb: {bad(k, speed, o, B.work_of(B.ran(parts, t, p))) == False{} : Bool}) -> Fine(parts, ms, e, o, w0, B.work_of(B.ran(parts, t, p))):
  match p:
    case B.Pour{levels, coal, sand, +w}:
      +n = Nat.mul(4n, List.length(&2, B.Part, parts))
      fine_then(parts, ms, e, o, w0, w, B.run(n, parts, t, w), a, run_good(n, w, parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, H.pass_sane(parts, ms, w0, w, a), pe, po, nb))

def begins(s: B.State) -> B.Work:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      B.Work{cells, Nil{}, order, 0n, False{}, False{}}

def After_seen(r: B.After, +y: W.Eye, +j: Nat) -> Data:
  match r:
    case B.After{+s, rep}:
      M.Yes(W.placed(False{}, y, j, begins(s)))

def close_seen(p: B.Pour, +clock: Nat, +fault: Bool, +y: W.Eye, +j: Nat, +h: M.Yes(W.placed(False{}, y, j, B.work_of(p)))) -> After_seen(B.close(p, clock, fault), y, j):
  match p:
    case B.Pour{levels, coal, sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      reorder(cells, done, todo, sold, wrong, lost, y, j, h)

def Told(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +have: Nat, +makers: Nat, +r: B.After) -> Data:
  M.Both(H.Ticked(parts, ms, have, makers, r), M.Both(After_seen(r, W.Turn{}, e), After_seen(r, W.Room{}, o)))

def close_told(+p: B.Pour, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +fault: Bool,
  r: Fine(parts, ms, e, o, B.Work{cells, Nil{}, order, 0n, False{}, False{}}, B.work_of(p))) -> Told(parts, ms, e, o, H.weight(parts, ms, cells, None{}), H.tally(order, parts, ms), B.close(p, clock, fault)):
  (a, q) = r
  (pe, po) = q
  (H.close_ok(p, parts, ms, cells, order, clock, fault, a), (close_seen(p, clock, fault, W.Turn{}, e, pe), close_seen(p, clock, fault, W.Room{}, o, po)))

def tick_good(s: B.State, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +feeds: +List<B.Feed>, +fd: M.Yes(H.feeds_in(feeds, parts, ms)), +n: Nat, +h: M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)),
  +pe: M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))), +po: M.Yes(W.placed(False{}, W.Room{}, o, begins(s))),
  +cl: {faulted(C.run(~B.Live, ~B.step, Nat.add(n, 1n+k), B.after(B.Plant{parts, feeds}, B.tick(B.Plant{parts, feeds}, s)))) == False{} : Bool}) ->
    Told(parts, ms, e, o, H.weight(parts, ms, H.cells_in(s), None{}), H.tally(H.order_in(s), parts, ms), B.tick(B.Plant{parts, feeds}, s)):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +m = {B.Plant{parts, feeds} : B.Plant}
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +w0 = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +p0 = {B.Pour{Nil{}, 0n, 0n, w0} : B.Pour}
      +p1 = B.pour(feeds, parts, t, levels, p0)
      +p2 = B.ran(parts, t, p1)
      +nb = {no_true(bad(k, speed, o, B.work_of(p2)), faulted(C.run(~B.Live, ~B.step, Nat.add(n, 1n+k), B.after(m, B.close(p2, now, fault)))), cl,
        +b => after_with(B.close(p2, now, fault), m, Nat.add(n, 1n+k), k, speed, o, close_bad(p2, k, speed, o, now, fault, m, b), bad_faults(n, k, parts, o, v, speed, armored, rot, eo, ev, feeds))) : {bad(k, speed, o, B.work_of(p2)) == False{} : Bool}}
      close_told(p2, parts, ms, e, o, cells, order, now, fault, ran_good(p1, parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, t, w0, H.pour_ok(feeds, parts, ms, t, levels, p0, w0, fd, H.pass_none(parts, ms, w0, h)),
        pour_seen(feeds, parts, t, levels, p0, W.Place{False{}}, W.Turn{}, e, pe), pour_seen(feeds, parts, t, levels, p0, W.Place{False{}}, W.Room{}, o, po), nb))

# ---- Through time ----

def told_paid(r: B.After, +m: B.Plant, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +u: Nat, +p: Nat, +n: Nat, +have: Nat, +makers: Nat, +le: T.Le(makers, u),
  a: Told(H.parts_of(m), ms, e, o, have, makers, r), +cl: {faulted(C.run(~B.Live, ~B.step, n, B.after(m, r))) == False{} : Bool},
  ih: @s:B.State -> M.Yes(H.holds(H.parts_of(m), ms, H.cells_in(s), 0n, H.parts_of(m), ms)) -> M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))) -> M.Yes(W.placed(False{}, W.Room{}, o, begins(s))) ->
    T.Le(H.tally(H.order_in(s), H.parts_of(m), ms), u) -> {faulted(C.run(~B.Live, ~B.step, n, B.Live{m, s})) == False{} : Bool} -> H.Paid(m, ms, u, p, s)) ->
    T.Le(Nat.mul(40n, Nat.add(M.silicon_in(B.report_of(r)), C.made(~B.Live, ~B.step, ~B.silicon, p, B.after(m, r)))), Nat.add(have, Nat.add(u, Nat.mul(p, u)))):
  match r:
    case B.After{B.State{+cells, +order, +levels, +clock, +warm, +fault}, M.Report{+silicon, +coal, +sand}}:
      (tk, b) = a
      (h, a2) = tk
      (+e1, o1) = a2
      (pe, po) = b
      +s = {B.State{cells, order, levels, clock, warm, fault} : B.State}
      +rest = {ih(s, h, pe, po, A.le_trans(H.tally(order, H.parts_of(m), ms), makers, u, o1, le), cl) : H.Paid(m, ms, u, p, s)}
      T.lin(T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
        [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{5n}}, T.Plus{T.V{2n}, T.V{6n}}}, T.Claim{T.Times{40n, T.V{1n}}, T.Plus{T.V{5n}, T.V{4n}}}, T.Claim{T.V{6n}, T.V{3n}}],
        [silicon, C.made(~B.Live, ~B.step, ~B.silicon, p, B.Live{m, s}), have, u, Nat.mul(p, u), H.weight(H.parts_of(m), ms, cells, None{}), makers],
        (e1, (rest, (le, Unit{}))), {==})

def paid_good(t: Nat, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +feeds: +List<B.Feed>, +fd: M.Yes(H.feeds_in(feeds, parts, ms)), +u: Nat) ->
    @s:B.State -> M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)) -> M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))) -> M.Yes(W.placed(False{}, W.Room{}, o, begins(s))) ->
      T.Le(H.tally(H.order_in(s), parts, ms), u) -> {faulted(C.run(~B.Live, ~B.step, Nat.add(t, 1n+k), B.Live{B.Plant{parts, feeds}, s})) == False{} : Bool} -> H.Paid(B.Plant{parts, feeds}, ms, u, t, s):
  match t:
    case 0n:
      s => h => pe => po => l => cl => A.zero_le(Nat.add(H.weight(parts, ms, H.cells_in(s), None{}), 0n))
    case 1n++p:
      +s => +h => +pe => +po => +l => +cl => told_paid(B.tick(B.Plant{parts, feeds}, s), B.Plant{parts, feeds}, ms, e, o, u, p, Nat.add(p, 1n+k), H.weight(parts, ms, H.cells_in(s), None{}), H.tally(H.order_in(s), parts, ms), l,
        tick_good(s, parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, feeds, fd, p, h, pe, po, cl), cl, paid_good(p, parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, feeds, fd, u))

# ---- The rate of a print with such a bridge end ----

def none_sold(x: B.Live, +e: M.Yes(faulted(x))) -> {B.silicon(x) == 0n : Nat}:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))
      %Equal.sym(Bool, fault, True{}, e) : {M.silicon_in(B.report_of(B.close(p, now, _))) == 0n : Nat}
      nothing(p, now)

def dead(t: Nat, +x: B.Live, +e: M.Yes(faulted(x))) -> {C.made(~B.Live, ~B.step, ~B.silicon, t, x) == 0n : Nat}:
  match t:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, B.silicon(x), 0n, none_sold(x, e)) : {Nat.add(_, C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x))) == 0n : Nat}
      dead(p, B.step(x), still_faulted(x, e))

# After a fault at tick k, no horizon has more than the first k ticks made.
def capped(k: Nat, t: Nat, +x: B.Live, +e: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x)))) ->
    T.Le(C.made(~B.Live, ~B.step, ~B.silicon, t, x), C.made(~B.Live, ~B.step, ~B.silicon, k, x)):
  match k t:
    case 0n +t:
      %Equal.sym(Nat, C.made(~B.Live, ~B.step, ~B.silicon, t, x), 0n, dead(t, x, e)) : T.Le(_, 0n)
      {==}
    case 1n++j 0n:
      A.zero_le(C.made(~B.Live, ~B.step, ~B.silicon, 1n+j, x))
    case 1n++j 1n++u:
      A.add_le_add_l(B.silicon(x), C.made(~B.Live, ~B.step, ~B.silicon, u, B.step(x)), C.made(~B.Live, ~B.step, ~B.silicon, j, B.step(x)), capped(j, u, B.step(x), e))

def not_zero(n: Nat, a: M.Yes(Nat.is_lt(0n, n)), b: M.Yes(Nat.is_le(n, 0n))) -> Empty:
  match n:
    case 0n:
      M.clash(a)
    case 1n+p:
      M.clash(b)

# No rate above 0 is kept up by a machine that faults at some tick k.
def fault_stops(+x: B.Live, +r: Rate.Rate, +n: Nat, +k: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), +e: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x))),
    claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), x)) -> Empty:
  (+c, all) = claim
  +dn = Nat.mul(Rate.den(r), n)
  +top = Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, k, x)), c)
  not_zero(Rate.num(r), want, H.slope(Nat.is_le(Rate.num(r), 0n), Rate.num(r), 0n, top, {==},
    +t => A.le_trans(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), c), top,
      T.as_le(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), c), all(t)),
      A.add_le_add_r(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, k, x)), c,
        A.mul_le_mul_l(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x), C.made(~B.Live, ~B.step, ~B.silicon, k, x), capped(k, t, x, e))))))

def fault_ends(+x: B.Live, +r: Rate.Rate, +n: Nat, +k: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), +e: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x))),
    d: Service.delivers(~B.Live, ~B.step, ~B.silicon, r, x, n)) -> Empty:
  fault_stops(x, r, n, k, want, e, Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, d))

# ---- Full supply is always allowed ----

# What the outside may bring at most: what the inlet's block carries.
def most(s: Maybe<&2, B.Spot>) -> Rate.Rate:
  match s:
    case None{}:
      Rate.Rate{0n, 0n}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      B.carries(b)

def tops(ins: +List<P.Inlet>, +tiles: +List<B.Tile>) -> +List<Rate.Rate>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      most(B.find(tiles, 0n, x, y)) <> tops(rest, tiles)

# The design with every inlet at that rate.
def filled(+d: B.Design) -> B.Design:
  L.supplied(d, tops(L.inlets(d), B.tiles_of(d)))

def takes_most(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, +e: M.Yes(B.inlet_at(s, b, x, y, from, item, rate))) ->
    M.Yes(L.takes(s, most(s)) && Rate.is_le(rate, most(s))):
  match s:
    case None{}:
      Empty.absurd(M.Yes(False{}), M.clash(e))
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}}:
      M.joined(Rate.is_le(B.carries(blk), B.carries(blk)), Rate.is_le(rate, B.carries(blk)),
        A.le_refl(Nat.mul(Rate.num(B.carries(blk)), Rate.den(B.carries(blk)))),
        M.right(B.is_input(item), Rate.is_le(rate, B.carries(blk)),
          M.right(B.looks_out(b, x, y, from), B.is_input(item) && Rate.is_le(rate, B.carries(blk)),
            M.right(B.is_port(blk), B.looks_out(b, x, y, from) && (B.is_input(item) && Rate.is_le(rate, B.carries(blk))), e))))

def offers_most(ins: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +b: B.Bounds, +e: M.Yes(B.inlets_ok(ins, tiles, b))) ->
    M.Yes(L.offer(ins, tops(ins, tiles), before, tiles, q)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest}:
      +s = B.find(tiles, 0n, x, y)
      +r = most(s)
      +both = takes_most(s, b, x, y, from, item, old, M.left(B.inlet_at(s, b, x, y, from, item, old), B.inlets_ok(rest, tiles, b), e))
      +spare = Rate.is_le(L.use(q, item), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item))
      +more = L.offer(rest, tops(rest, tiles), P.Inlet{x, y, from, item, old} <> before, tiles, q)
      M.joined(L.takes(s, r), (Rate.is_le(old, r) || spare) && more, M.left(L.takes(s, r), Rate.is_le(old, r), both),
        M.joined(Rate.is_le(old, r) || spare, more, W.or_left(Rate.is_le(old, r), spare, M.right(L.takes(s, r), Rate.is_le(old, r), both)),
          offers_most(rest, P.Inlet{x, y, from, item, old} <> before, tiles, q, b,
            M.right(B.inlet_at(s, b, x, y, from, item, old), B.inlets_ok(rest, tiles, b), e))))

def inlets_legal(d: B.Design, q: Rate.Request, +e: M.Yes(B.ports_ok(d, q))) -> M.Yes(B.inlets_ok(L.inlets(d), B.tiles_of(d), B.bounds(B.tiles_of(d)))):
  match d q:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, +grid} Rate.Request{wanted, +coal, +sand}:
      +b = B.bounds(tiles)
      +t5 = {Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) &&
        (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))) : Bool}
      +t4 = {B.inlets_ok(ins, tiles, b) && (B.outlets_ok(outs, tiles, b) && t5) : Bool}
      M.left(B.inlets_ok(ins, tiles, b), B.outlets_ok(outs, tiles, b) && t5,
        M.right(B.some_outlet(outs), t4, M.right(Nat.is_lt(0n, B.smelters(tiles)), B.some_outlet(outs) && t4,
          M.right(B.box_ok(b), Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(outs) && t4), e))))

def offers_full(+d: B.Design, +q: Rate.Request, +e: M.Yes(B.legal(d, q))) -> M.Yes(L.offers(d, tops(L.inlets(d), B.tiles_of(d)), q)):
  offers_most(L.inlets(d), Nil{}, B.tiles_of(d), q, B.bounds(B.tiles_of(d)), inlets_legal(d, q, M.right(B.placed(d), B.ports_ok(d, q), e)))

# ---- Leaks refute a design ----

def first_of(-X: Type, -Y: Type, p: X & Y) -> X:
  (a, b) = p
  a

def kept(+q: Rate.Request, +d: B.Design, +n: Nat, +rs: +List<Rate.Rate>, +ok: M.Yes(L.offers(d, rs, M.split(q, Nat.sub(n, 1n)))), +l: B.Luck, w: L.works(q, d, n)) ->
    Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), n):
  (legal, more) = w
  (own, any) = more
  first_of(Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), n),
    L.busy(B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), q, n), any(rs, ok, l))

# A design that works never faults, at any supply it may be offered and in any neighbour order.
def works_clean(+q: Rate.Request, +d: B.Design, +n: Nat, +want: H.Wanted(q), +rs: +List<Rate.Rate>, +ok: M.Yes(L.offers(d, rs, M.split(q, Nat.sub(n, 1n)))), +l: B.Luck, +k: Nat,
    +e: M.Yes(faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l})))), w: L.works(q, d, n)) -> Empty:
  fault_ends(B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), Rate.per_tick(T.wanted_of(q)), n, k, H.wanted_tick(T.wanted_of(q), want), e, kept(q, d, n, rs, ok, l, w))

# q asks n copies for more than three smelters each can make.
def Needs_four(+q: Rate.Request, +n: Nat) -> Data:
  {H.ample(Rate.per_tick(T.wanted_of(q)), n, 3n) == False{} : Bool}

def more_ample(+r: Rate.Rate, +n: Nat, +u: Nat, +v: Nat, +a: M.Yes(Nat.is_le(u, v)), +e: M.Yes(H.ample(r, n, u))) -> M.Yes(H.ample(r, n, v)):
  A.le_trans(Nat.mul(Rate.num(r), 40n), Nat.mul(Nat.mul(Rate.den(r), n), u), Nat.mul(Nat.mul(Rate.den(r), n), v), e,
    A.mul_le_mul_l(Nat.mul(Rate.den(r), n), u, v, a))

# At most three smelters can ever get coal and sand and be rid of their silicon.
def starved(+d: B.Design) -> Bool:
  H.certified(d) && Nat.is_le(H.makers(d), 3n)

def starved_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +e: M.Yes(starved(d)), w: L.works(q, d, n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  M.clash(Equal.trans(Bool, False{}, H.ample(r, n, 3n), True{}, Equal.sym(Bool, H.ample(r, n, 3n), False{}, four),
    more_ample(r, n, H.makers(d), 3n, M.right(H.certified(d), Nat.is_le(H.makers(d), 3n), e),
      H.works_ample(q, d, n, w, H.marks(B.init(B.job(d))), M.left(H.certified(d), Nat.is_le(H.makers(d), 3n), e)))))

# ---- Both tests as one ----

def not_both(b: Bool, e: M.Yes(b), f: {b == False{} : Bool}) -> Empty:
  match b:
    case True{}:
      A.true_false(f)
    case False{}:
      M.clash(e)

def needs_wanted(q: Rate.Request, +n: Nat, four: Needs_four(q, n)) -> H.Wanted(q):
  match q:
    case Rate.Request{Rate.Rate{0n, +p}, +coal, +sand}:
      +top = Nat.mul(Nat.mul(Rate.den(Rate.per_tick(Rate.Rate{0n, p})), n), 3n)
      Empty.absurd(H.Wanted(Rate.Request{Rate.Rate{0n, p}, coal, sand}), not_both(Nat.is_le(0n, top), A.zero_le(top), four))
    case Rate.Request{Rate.Rate{1n+m, p}, coal, sand}:
      {==}

# What a print that works delivers at full supply, for each luck.
def full_kept(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, w: L.works(q, d, n)) ->
    Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{filled(d), M.Nominal{}, l}), n):
  (+legal, more) = w
  +s = M.split(q, Nat.sub(n, 1n))
  kept(q, d, n, tops(L.inlets(d), B.tiles_of(d)), offers_full(d, s,
    M.left(B.legal(d, s), L.enough(L.inlets(d), M.Coal{}, L.use(s, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(s, M.Sand{})), legal)), l, (legal, more))


# H.slope at the one time it looks at.
def slope_one(b: Bool, +a: Nat, +c: Nat, +k: Nat, +e: {Nat.is_le(a, c) == b : Bool}, +at: T.Le(Nat.mul(a, 1n+k), Nat.add(Nat.mul(c, 1n+k), k))) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      +t = {1n+k : Nat}
      +more = {A.mul_le_mul(1n+c, a, t, t, A.le_of_covers(1n+c, a, Service.above(a, c, e)), A.le_refl(t)) : T.Le(Nat.add(t, Nat.mul(c, t)), Nat.mul(a, t))}
      H.no_yes(M.Yes(False{}), (%A.lt_irrefl(k) : M.Yes(_)
        A.lt_of_succ_le(k, k, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{0n}}}],
          [k, Nat.mul(c, t), Nat.mul(a, t)], (more, (at, Unit{})), {==}))))

# Either the machine faults at some time, and keeps no rate, or its smelters make what they can.
def by_then(b: Bool, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +feeds: +List<B.Feed>, +s: B.State, +fd: M.Yes(H.feeds_in(feeds, parts, ms)), +h: M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)),
  +pe: M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))), +po: M.Yes(W.placed(False{}, W.Room{}, o, begins(s))), +r: Rate.Rate, +n: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), +c: Nat, +mk: Nat, +el: {H.tally(H.order_in(s), parts, ms) == mk : Nat}, +big: Nat,
  +ebig: {big == Nat.add(Nat.mul(Nat.mul(Rate.den(r), n), H.weight(parts, ms, H.cells_in(s), None{})), Nat.mul(40n, c)) : Nat},
  +eb: {faulted(C.run(~B.Live, ~B.step, Nat.add(1n+big, 1n+k), B.Live{B.Plant{parts, feeds}, s})) == b : Bool},
  all: @t:Nat -> I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Nat.mul(Rate.den(r), n), C.made(~B.Live, ~B.step, ~B.silicon, t, B.Live{B.Plant{parts, feeds}, s})), c))) -> M.Yes(H.ample(r, n, mk)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(H.ample(r, n, mk)), fault_stops(B.Live{B.Plant{parts, feeds}, s}, r, n, Nat.add(1n+big, 1n+k), want, eb, (c, all)))
    case False{}:
      +x = {B.Live{B.Plant{parts, feeds}, s} : B.Live}
      +dn = Nat.mul(Rate.den(r), n)
      +t = {1n+big : Nat}
      +w = H.weight(parts, ms, H.cells_in(s), None{})
      +j = C.made(~B.Live, ~B.step, ~B.silicon, t, x)
      slope_one(H.ample(r, n, mk), Nat.mul(Rate.num(r), 40n), Nat.mul(dn, mk), big, {==},
        (%Equal.sym(Nat, big, Nat.add(Nat.mul(dn, w), Nat.mul(40n, c)), ebig) : T.Le(Nat.mul(Nat.mul(Rate.num(r), 40n), t), Nat.add(Nat.mul(Nat.mul(dn, mk), t), _))
        H.rate_at(Rate.num(r), dn, t, j, c, w, mk, T.as_le(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, j), c), all(t)),
          paid_good(t, parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, feeds, fd, mk, s, h, pe, po, (%el : T.Le(H.tally(H.order_in(s), parts, ms), _)
            A.le_refl(H.tally(H.order_in(s), parts, ms))), eb))))

# A print with such a bridge end sells what its other smelters make at most.
def end_ample(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}, +feeds: +List<B.Feed>, +s: B.State, +fd: M.Yes(H.feeds_in(feeds, parts, ms)), +h: M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)),
  +pe: M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))), +po: M.Yes(W.placed(False{}, W.Room{}, o, begins(s))), +r: Rate.Rate, +n: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), B.Live{B.Plant{parts, feeds}, s})) -> M.Yes(H.ample(r, n, H.tally(H.order_in(s), parts, ms))):
  (+c, all) = claim
  +big = Nat.add(Nat.mul(Nat.mul(Rate.den(r), n), H.weight(parts, ms, H.cells_in(s), None{})), Nat.mul(40n, c))
  by_then(faulted(C.run(~B.Live, ~B.step, Nat.add(1n+big, 1n+k), B.Live{B.Plant{parts, feeds}, s})), parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne, feeds, s, fd, h, pe, po, r, n, want, c, H.tally(H.order_in(s), parts, ms), {==}, big, {==}, {==}, all)

# ---- The test ----
# e: a bridge end without a link. ms: what each block may hold if e hands on nothing. The first
# neighbour of e is a belt that is unmarked and leads outside, and three smelters at most get both
# coal and sand and are rid of their silicon.

def goes_out(pv: Maybe<&2, B.Part>, a: Maybe<&2, H.Mark>, b: Maybe<&2, H.Mark>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat, +o: Nat, +dir: Game.Rot, +open: B.Sides, +speed: U32, +armored: Bool, +rot: Game.Rot) -> Bool:
  match pv a b:
    case Some{B.Sink{}} Some{+me} Some{+mo}:
      Bool.not(H.allow(H.main_of(me), M.Silicon{})) && (quiet(H.main_of(mo)) && (B.bit(open, dir) && (enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))))))))
    case _ _ _:
      False{}

def first_belt(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat, +o: Nat, +dir: Game.Rot, +open: B.Sides) -> Bool:
  match p:
    case Some{B.Track{+speed, +armored, +rot, front, aligned}}:
      match front aligned:
        case Some{+v} False{}:
          goes_out(List.get(&2, B.Part, parts, v), List.get(&2, H.Mark, ms, e), List.get(&2, H.Mark, ms, o), parts, feeds, s, ms, e, k, o, dir, open, speed, armored, rot)
        case _ _:
          False{}
    case q:
      False{}

def loose_end(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat) -> Bool:
  match p:
    case Some{B.Span{phase, powered, to, +open, near}}:
      match to near:
        case None{} Con{B.Way{+o, +dir}, more}:
          first_belt(List.get(&2, B.Part, parts, o), parts, feeds, s, ms, e, k, o, dir, open)
        case _ _:
          False{}
    case q:
      False{}

def not_yes(b: Bool, +e: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))
    case False{}:
      {==}

def goes_law(pv: Maybe<&2, B.Part>, a: Maybe<&2, H.Mark>, b: Maybe<&2, H.Mark>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat, +o: Nat, +v: Nat, +dir: Game.Rot, +open: B.Sides, +speed: U32, +armored: Bool, +rot: Game.Rot, +phase: Bool, +powered: Bool, +more: +List<B.Way>,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>}, +eo: {List.get(&2, B.Part, parts, o) == Some{B.Track{speed, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == pv : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == a : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == b : Maybe<&2, H.Mark>},
  +ok: M.Yes(goes_out(pv, a, b, parts, feeds, s, ms, e, k, o, dir, open, speed, armored, rot)), +r: Rate.Rate, +n: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), B.Live{B.Plant{parts, feeds}, s})) -> M.Yes(H.ample(r, n, 3n)):
  match pv a b:
    case Some{B.Sink{}} Some{+me} Some{+mo}:
      +c1 = {M.right(Bool.not(H.allow(H.main_of(me), M.Silicon{})), quiet(H.main_of(mo)) && (B.bit(open, dir) && (enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))))))), ok) : M.Yes(quiet(H.main_of(mo)) && (B.bit(open, dir) && (enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))))))))}
      +c2 = {M.right(quiet(H.main_of(mo)), B.bit(open, dir) && (enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))))))), c1) : M.Yes(B.bit(open, dir) && (enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))))))))}
      +c3 = {M.right(B.bit(open, dir), enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))))), c2) : M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))))))}
      +c4 = {M.right(enters(M.meet(0n, dir, rot), armored, k, speed), sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))))), c3) : M.Yes(sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))))))}
      +c5 = {M.right(sends_but(parts, ms, 0n, e, parts, ms), Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))), c4) : M.Yes(Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))))}
      +c6 = {M.right(Bool.not(Nat.is_eq(e, o)), H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))), c5) : M.Yes(H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))))}
      +c7 = {M.right(H.feeds_in(feeds, parts, ms), H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))), c6) : M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))}
      +c8 = {M.right(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms), W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))), c7) : M.Yes(W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))}
      +c9 = {M.right(W.placed(False{}, W.Turn{}, e, begins(s)), W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)), c8) : M.Yes(W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))}
      +c10 = {M.right(W.placed(False{}, W.Room{}, o, begins(s)), Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n), c9) : M.Yes(Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))}
      more_ample(r, n, H.tally(H.order_in(s), parts, ms), 3n, c10,
        end_ample(parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, not_yes(H.allow(H.main_of(me), M.Silicon{}), M.left(Bool.not(H.allow(H.main_of(me), M.Silicon{})), quiet(H.main_of(mo)) && (B.bit(open, dir) && (enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))))))), ok)), M.left(quiet(H.main_of(mo)), B.bit(open, dir) && (enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))))))), c1), M.left(B.bit(open, dir), enters(M.meet(0n, dir, rot), armored, k, speed) && (sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))))), c2), M.left(enters(M.meet(0n, dir, rot), armored, k, speed), sends_but(parts, ms, 0n, e, parts, ms) && (Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))))), c3), M.left(sends_but(parts, ms, 0n, e, parts, ms), Bool.not(Nat.is_eq(e, o)) && (H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))))), c4), not_yes(Nat.is_eq(e, o), M.left(Bool.not(Nat.is_eq(e, o)), H.feeds_in(feeds, parts, ms) && (H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))))), c5)),
          feeds, s, M.left(H.feeds_in(feeds, parts, ms), H.holds(parts, ms, H.cells_in(s), 0n, parts, ms) && (W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)))), c6), M.left(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms), W.placed(False{}, W.Turn{}, e, begins(s)) && (W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n))), c7), M.left(W.placed(False{}, W.Turn{}, e, begins(s)), W.placed(False{}, W.Room{}, o, begins(s)) && (Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)), c8), M.left(W.placed(False{}, W.Room{}, o, begins(s)), Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n), c9), r, n, want, claim))
    case Some{B.Sink{}} Some{+x} None{}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Sink{}} None{} +y:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case None{} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Oven{+x0, +x1, +x2, +x3}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Hub{+x0}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Cross{+x0}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Gate{+x0, +x1, +x2}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Lifter{+x0, +x1, +x2}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Stack{+x0, +x1, +x2}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Fixed{}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Span{+x0, +x1, +x2, +x3, +x4}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Track{+x0, +x1, +x2, +x3, +x4}} +y +z:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
def belt_law(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat, +o: Nat, +dir: Game.Rot, +open: B.Sides, +phase: Bool, +powered: Bool, +more: +List<B.Way>,
  +ee: {List.get(&2, B.Part, parts, e) == Some{B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}} : Maybe<&2, B.Part>}, +eo: {List.get(&2, B.Part, parts, o) == p : Maybe<&2, B.Part>}, +ok: M.Yes(first_belt(p, parts, feeds, s, ms, e, k, o, dir, open)), +r: Rate.Rate, +n: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), B.Live{B.Plant{parts, feeds}, s})) -> M.Yes(H.ample(r, n, 3n)):
  match p:
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match front aligned:
        case Some{+v} False{}:
          goes_law(List.get(&2, B.Part, parts, v), List.get(&2, H.Mark, ms, e), List.get(&2, H.Mark, ms, o), parts, feeds, s, ms, e, k, o, v, dir, open, speed, armored, rot, phase, powered, more, ee, eo, {==}, {==}, {==}, ok, r, n, want, claim)
        case Some{+v} True{}:
          H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
        case None{} False{}:
          H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
        case None{} True{}:
          H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case None{}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Oven{+x0, +x1, +x2, +x3}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Hub{+x0}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Cross{+x0}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Gate{+x0, +x1, +x2}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Lifter{+x0, +x1, +x2}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Stack{+x0, +x1, +x2}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Span{+x0, +x1, +x2, +x3, +x4}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Sink{}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
def end_law(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat, +ee: {List.get(&2, B.Part, parts, e) == p : Maybe<&2, B.Part>}, +ok: M.Yes(loose_end(p, parts, feeds, s, ms, e, k)), +r: Rate.Rate, +n: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), B.Live{B.Plant{parts, feeds}, s})) -> M.Yes(H.ample(r, n, 3n)):
  match p:
    case Some{B.Span{+phase, +powered, +to, +open, +near}}:
      match to near:
        case None{} Con{B.Way{+o, +dir}, +more}:
          belt_law(List.get(&2, B.Part, parts, o), parts, feeds, s, ms, e, k, o, dir, open, phase, powered, more, ee, {==}, ok, r, n, want, claim)
        case None{} Nil{}:
          H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
        case Some{+l} Con{+w, +more}:
          H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
        case Some{+l} Nil{}:
          H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case None{}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Oven{+x0, +x1, +x2, +x3}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Hub{+x0}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Cross{+x0}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Gate{+x0, +x1, +x2}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Lifter{+x0, +x1, +x2}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Stack{+x0, +x1, +x2}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Track{+x0, +x1, +x2, +x3, +x4}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
    case Some{B.Sink{}}:
      H.no_yes(M.Yes(H.ample(r, n, 3n)), ok)
# The end e without neighbours, so that the marks are those of what comes past it.
def muted(p: B.Part) -> B.Part:
  match p:
    case B.Span{phase, powered, to, open, near}:
      B.Span{phase, powered, to, open, Nil{}}
    case o:
      o

def mute(ps: +List<B.Part>, e: Nat) -> +List<B.Part>:
  match ps e:
    case Nil{} e:
      Nil{}
    case Con{p, r} 0n:
      muted(p) <> r
    case Con{p, r} 1n+i:
      p <> mute(r, i)

def leaks(x: B.Live, +e: Nat, +k: Nat) -> Bool:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      loose_end(List.get(&2, B.Part, parts, e), parts, feeds, s, H.marks_of(mute(parts, e), feeds, H.cells_in(s)), e, k)

def leaks_ample(x: B.Live, +e: Nat, +k: Nat, +ok: M.Yes(leaks(x, e, k)), +r: Rate.Rate, +n: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), x)) -> M.Yes(H.ample(r, n, 3n)):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      end_law(List.get(&2, B.Part, parts, e), parts, feeds, s, H.marks_of(mute(parts, e), feeds, H.cells_in(s)), e, k, {==}, ok, r, n, want, claim)

# ---- Any design ----

# Block e starts with its neighbour number j; the others with their first.
def first_at(e: Nat, +j: Nat) -> +List<B.Row>:
  match e:
    case 0n:
      [B.Row{[j]}]
    case 1n+i:
      B.Row{Nil{}} <> first_at(i, j)

def luck_at(+e: Nat, +j: Nat) -> B.Luck:
  B.Luck{first_at(e, j), Nil{}}

# At full supply the end e lets its first item out by its neighbour j, 60 ticks later at most.
def leaky(+d: B.Design, +e: Nat, +j: Nat) -> Bool:
  leaks(B.init(B.Job{filled(d), M.Nominal{}, luck_at(e, j)}), e, 60n)

def leaky_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +e: Nat, +j: Nat, +ok: M.Yes(leaky(d, e, j)), w: L.works(q, d, n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  +x = B.init(B.Job{filled(d), M.Nominal{}, luck_at(e, j)})
  not_both(H.ample(r, n, 3n), leaks_ample(x, e, 60n, ok, r, n, H.wanted_tick(T.wanted_of(q), needs_wanted(q, n, four)),
    Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, full_kept(q, d, n, luck_at(e, j), w))), four)

def leaky_by(js: Nat, +d: B.Design, +e: Nat) -> Bool:
  match js:
    case 0n:
      False{}
    case 1n++j:
      leaky(d, e, j) || leaky_by(j, d, e)

def leaky_in(es: Nat, +d: B.Design) -> Bool:
  match es:
    case 0n:
      False{}
    case 1n++e:
      leaky_by(4n, d, e) || leaky_in(e, d)

# ---- Longer ways out, by a test run ----
# The laws above need no run. Where the raw item takes a longer way, one run that ends in a fault does.

def is_sink(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Sink{}}:
      True{}
    case o:
      False{}

def this_or(yes: Bool, a: +List<Nat>, b: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      a
    case False{}:
      b

# The number of the first neighbour that is the outside.
def out_of(ws: +List<B.Way>, +parts: +List<B.Part>, +i: Nat) -> +List<Nat>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{B.Way{to, dir}, r}:
      this_or(is_sink(List.get(&2, B.Part, parts, to)), [i], out_of(r, parts, 1n+i))

def ways_of(p: B.Part) -> +List<B.Way>:
  match p:
    case B.Hub{near}:
      near
    case B.Span{phase, powered, to, open, near}:
      near
    case o:
      Nil{}

def out_rows(ps: +List<B.Part>, +parts: +List<B.Part>) -> +List<B.Row>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      B.Row{out_of(ways_of(p), parts, 0n)} <> out_rows(r, parts)

def parts_in(m: B.Plant) -> +List<B.Part>:
  match m:
    case B.Plant{parts, feeds}:
      parts

# Routers and bridge ends serve the outside first.
def out_first(+d: B.Design) -> B.Luck:
  +ps = parts_in(B.compile(B.Job{filled(d), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))
  B.Luck{out_rows(ps, ps), Nil{}}

# Everything starts with its neighbour number j.
def same_rows(n: Nat, +j: Nat) -> +List<B.Row>:
  match n:
    case 0n:
      Nil{}
    case 1n+m:
      B.Row{[j]} <> same_rows(m, j)

def spills(+d: B.Design, +l: B.Luck) -> Bool:
  faulted(C.run(~B.Live, ~B.step, 1024n, B.init(B.Job{filled(d), M.Nominal{}, l})))

def spills_by(js: Nat, +d: B.Design) -> Bool:
  match js:
    case 0n:
      spills(d, out_first(d))
    case 1n++j:
      spills(d, B.Luck{same_rows(List.length(&2, B.Tile, B.tiles_of(d)), j), Nil{}}) || spills_by(j, d)

def spills_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +y: M.Yes(spills(d, l)), w: L.works(q, d, n)) -> Empty:
  fault_ends(B.init(B.Job{filled(d), M.Nominal{}, l}), Rate.per_tick(T.wanted_of(q)), n, 1024n, H.wanted_tick(T.wanted_of(q), needs_wanted(q, n, four)), y, full_kept(q, d, n, l, w))

def either(a: Bool, -b: Bool, -W: Type, w: W, e: M.Yes(a || b), f: M.Yes(a) -> W -> Empty, g: M.Yes(b) -> W -> Empty) -> Empty:
  match a:
    case True{}:
      f({==}, w)
    case False{}:
      g(e, w)

def spilt_fails(js: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +ok: M.Yes(spills_by(js, d)), w: L.works(q, d, n)) -> Empty:
  match js:
    case 0n:
      spills_fails(q, d, n, four, out_first(d), ok, w)
    case 1n++j:
      +l = {B.Luck{same_rows(List.length(&2, B.Tile, B.tiles_of(d)), j), Nil{}} : B.Luck}
      either(spills(d, l), spills_by(j, d), L.works(q, d, n), w, ok, +y => v => spills_fails(q, d, n, four, l, y, v), +y => v => spilt_fails(j, q, d, n, four, y, v))

# The quick test, and the whole one: the quick test or a test run ends in a fault. Both look at nothing but the design.
def quick(+d: B.Design) -> Bool:
  starved(d) || leaky_in(List.length(&2, B.Tile, B.tiles_of(d)), d)

def refuted(+d: B.Design) -> Bool:
  quick(d) || spills_by(4n, d)

def by_fails(js: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +e: Nat, +ok: M.Yes(leaky_by(js, d, e)), w: L.works(q, d, n)) -> Empty:
  match js:
    case 0n:
      M.clash(ok)
    case 1n++j:
      either(leaky(d, e, j), leaky_by(j, d, e), L.works(q, d, n), w, ok, +y => v => leaky_fails(q, d, n, four, e, j, y, v), +y => v => by_fails(j, q, d, n, four, e, y, v))

def in_fails(es: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +ok: M.Yes(leaky_in(es, d)), w: L.works(q, d, n)) -> Empty:
  match es:
    case 0n:
      M.clash(ok)
    case 1n++e:
      either(leaky_by(4n, d, e), leaky_in(e, d), L.works(q, d, n), w, ok, +y => v => by_fails(4n, q, d, n, four, e, y, v), +y => v => in_fails(e, q, d, n, four, y, v))

# A design that fails the quick test serves no request that needs four smelters a copy.
def quick_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +ok: M.Yes(quick(d)), w: L.works(q, d, n)) -> Empty:
  +m = List.length(&2, B.Tile, B.tiles_of(d))
  either(starved(d), leaky_in(m, d), L.works(q, d, n), w, ok, +y => v => starved_fails(q, d, n, four, y, v), +y => v => in_fails(m, q, d, n, four, y, v))

# Nor does one that fails the whole test.
def refuted_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +ok: M.Yes(refuted(d)), w: L.works(q, d, n)) -> Empty:
  either(quick(d), spills_by(4n, d), L.works(q, d, n), w, ok, +y => v => quick_fails(q, d, n, four, y, v), +y => v => spilt_fails(4n, q, d, n, four, y, v))

# ---- In stages ----
# The kernel can't compile a design and test it in one step. These laws take the compiled design x, its marks ms and
# the states of a run written out. a: at full supply d is full. b: full compiles to x.

def begun(+d: B.Design, +l: B.Luck, +s: B.Site, +p: B.Plant, +x: B.State, e: {B.site(d) == s : B.Site}, +ok: M.Yes(B.all_modelled(B.tiles_of(d)) && B.apart(B.places_of(s))),
    +docks: {B.dock_short(s, l) == False{} : Bool}, +plant: {B.plant_of(s, M.Nominal{}, l) == p : B.Plant}, +state: {B.start(s, l, False{}) == x : B.State}) ->
    {B.init(B.Job{d, M.Nominal{}, l}) == B.Live{p, x} : B.Live}:
  +y = B.all_modelled(B.tiles_of(d))
  %Equal.sym(B.Site, B.site(d), s, e) : {B.Live{B.plant_of(_, M.Nominal{}, l), B.start(_, l, Bool.not(y && B.apart(B.places_of(_))) || B.dock_short(_, l))} == B.Live{p, x} : B.Live}
  %Equal.sym(Bool, y && B.apart(B.places_of(s)), True{}, ok) : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, Bool.not(_) || B.dock_short(s, l))} == B.Live{p, x} : B.Live}
  %Equal.sym(Bool, B.dock_short(s, l), False{}, docks) : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, _)} == B.Live{p, x} : B.Live}
  %plant : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, False{})} == B.Live{_, x} : B.Live}
  %state : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, False{})} == B.Live{B.plant_of(s, M.Nominal{}, l), _} : B.Live}
  {==}

# a ticks from x lead to y, and b more to a fault.
def onward(+a: Nat, +b: Nat, +x: B.Live, +y: B.Live, e: {C.run(~B.Live, ~B.step, a, x) == y : B.Live}, f: M.Yes(faulted(C.run(~B.Live, ~B.step, b, y)))) ->
    M.Yes(faulted(C.run(~B.Live, ~B.step, Nat.add(a, b), x))):
  %Equal.sym(B.Live, C.run(~B.Live, ~B.step, Nat.add(a, b), x), C.run(~B.Live, ~B.step, b, C.run(~B.Live, ~B.step, a, x)), C.run_add(~B.Live, ~B.step, a, b, x)) : M.Yes(faulted(_))
  %Equal.sym(B.Live, C.run(~B.Live, ~B.step, a, x), y, e) : M.Yes(faulted(C.run(~B.Live, ~B.step, b, _)))
  f

def cut_off(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +full: B.Design, +x: B.Live, +ms: +List<H.Mark>,
    a: {filled(d) == full : B.Design}, b: {B.init(B.Job{full, M.Nominal{}, l}) == x : B.Live}, +ok: M.Yes(H.certifies(x, ms)), +few: M.Yes(Nat.is_le(H.makers_in(x, ms), 3n)), w: L.works(q, d, n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  not_both(H.ample(r, n, 3n), more_ample(r, n, H.makers_in(x, ms), 3n, few, H.delivers_ample(x, ms, r, n, ok, Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n,
    (%b : Service.delivers(~B.Live, ~B.step, ~B.silicon, r, _, n)
     %a : Service.delivers(~B.Live, ~B.step, ~B.silicon, r, B.init(B.Job{_, M.Nominal{}, l}), n)
     full_kept(q, d, n, l, w))))), four)

# A loose end e at the outlet, k ticks allowed. ms may be any marks that fit.
def end_off(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +full: B.Design, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat,
    a: {filled(d) == full : B.Design}, b: {B.init(B.Job{full, M.Nominal{}, l}) == B.Live{B.Plant{parts, feeds}, s} : B.Live}, +ok: M.Yes(loose_end(List.get(&2, B.Part, parts, e), parts, feeds, s, ms, e, k)), w: L.works(q, d, n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  not_both(H.ample(r, n, 3n), end_law(List.get(&2, B.Part, parts, e), parts, feeds, s, ms, e, k, {==}, ok, r, n, H.wanted_tick(T.wanted_of(q), needs_wanted(q, n, four)),
    Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, B.Live{B.Plant{parts, feeds}, s}, n,
      (%b : Service.delivers(~B.Live, ~B.step, ~B.silicon, r, _, n)
       %a : Service.delivers(~B.Live, ~B.step, ~B.silicon, r, B.init(B.Job{_, M.Nominal{}, l}), n)
       full_kept(q, d, n, l, w)))), four)

# A fault k ticks from x.
def run_off(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +full: B.Design, +x: B.Live, +k: Nat,
    a: {filled(d) == full : B.Design}, b: {B.init(B.Job{full, M.Nominal{}, l}) == x : B.Live}, +f: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x))), w: L.works(q, d, n)) -> Empty:
  fault_ends(x, Rate.per_tick(T.wanted_of(q)), n, k, H.wanted_tick(T.wanted_of(q), needs_wanted(q, n, four)), f,
    (%b : Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), _, n)
     %a : Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{_, M.Nominal{}, l}), n)
     full_kept(q, d, n, l, w)))

# ---- In units ----
# Thirty units of 0.05 silicon a second (Final.units) are one smelter, so a share of 91 needs four.

def both_double(+pp: Nat, +kk: Nat) -> {Nat.mul(Nat.mul(Nat.mul(90n, kk), pp), 2n) == Nat.mul(Nat.mul(Nat.mul(60n, pp), kk), 3n) : Nat}:
  +z = Nat.mul(pp, kk)
  %Equal.sym(Nat, Nat.mul(Nat.mul(90n, kk), pp), Nat.mul(90n, Nat.mul(kk, pp)), A.mul_assoc(90n, kk, pp)) : {Nat.mul(_, 2n) == Nat.mul(Nat.mul(Nat.mul(60n, pp), kk), 3n) : Nat}
  %A.mul_comm(pp, kk) : {Nat.mul(Nat.mul(90n, _), 2n) == Nat.mul(Nat.mul(Nat.mul(60n, pp), kk), 3n) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, pp), kk), Nat.mul(60n, z), A.mul_assoc(60n, pp, kk)) : {Nat.mul(Nat.mul(90n, z), 2n) == Nat.mul(_, 3n) : Nat}
  %A.mul_comm(2n, Nat.mul(90n, z)) : {_ == Nat.mul(Nat.mul(60n, z), 3n) : Nat}
  %A.mul_comm(3n, Nat.mul(60n, z)) : {Nat.mul(2n, Nat.mul(90n, z)) == _ : Nat}
  Equal.trans(Nat, Nat.mul(2n, Nat.mul(90n, z)), Nat.mul(180n, z), Nat.mul(3n, Nat.mul(60n, z)),
    Equal.sym(Nat, Nat.mul(180n, z), Nat.mul(2n, Nat.mul(90n, z)), A.mul_assoc(2n, 90n, z)), A.mul_assoc(3n, 60n, z))

def three_do(+a: Nat, +p: Nat, +c: Rate.Rate, +s: Rate.Rate, +k: Nat, +e: M.Yes(H.ample(Rate.per_tick(Rate.Rate{1n+a, p}), 1n+k, 3n))) ->
    M.Yes(Nat.is_le(F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), 90n)):
  +top = Nat.mul(Nat.mul(90n, 1n+k), 1n+p)
  %Equal.sym(Nat, F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), F.ceil(F.units(F.ask(a, p, c, s)), k), F.share_units(a, p, c, s, k)) : M.Yes(Nat.is_le(_, 90n))
  F.ceil_least(F.units(F.ask(a, p, c, s)), k, 90n, F.ceil_least(Nat.mul(1n+a, 20n), p, Nat.mul(90n, 1n+k),
    Rate.le_mul_cancel(Nat.mul(1n+a, 20n), top, 1n,
      (%Equal.sym(Nat, Nat.mul(Nat.mul(1n+a, 20n), 2n), Nat.mul(1n+a, 40n), A.mul_assoc(1n+a, 20n, 2n)) : M.Yes(Nat.is_le(_, Nat.mul(top, 2n)))
       %Equal.sym(Nat, Nat.mul(top, 2n), Nat.mul(Nat.mul(Nat.mul(60n, 1n+p), 1n+k), 3n), both_double(1n+p, 1n+k)) : M.Yes(Nat.is_le(Nat.mul(1n+a, 40n), _))
       e))))

def no_if(b: Bool, f: @+e:M.Yes(b) -> Empty) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, f({==}))
    case False{}:
      {==}

def share_four(+q: Rate.Request, +n: Nat, +want: H.Wanted(q), +pos: M.Yes(Nat.is_lt(0n, n)), +u: M.Yes(Nat.is_le(91n, F.units(M.split(q, Nat.sub(n, 1n)))))) -> Needs_four(q, n):
  match q n:
    case Rate.Request{Rate.Rate{0n, +p}, +c, +s} +n:
      Empty.absurd(Needs_four(Rate.Request{Rate.Rate{0n, p}, c, s}, n), M.clash(want))
    case Rate.Request{Rate.Rate{1n++a, +p}, +c, +s} 0n:
      Empty.absurd(Needs_four(F.ask(a, p, c, s), 0n), M.clash(pos))
    case Rate.Request{Rate.Rate{1n++a, +p}, +c, +s} 1n++k:
      no_if(H.ample(Rate.per_tick(Rate.Rate{1n+a, p}), 1n+k, 3n), +e =>
        M.clash(A.le_trans(91n, F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), 90n, u, three_do(a, p, c, s, k, e))))

# ---- What is left ----

# Every smelter of d is needed: one less cannot make the share of one of n copies (as Flow.All_needed).
def All_needed(+q: Rate.Request, +d: B.Design, +n: Nat) -> Data:
  M.Yes(Nat.is_le(1n+Nat.mul(30n, A.pred(S.smelters_of(d))), F.units(M.split(q, Nat.sub(n, 1n)))))

# None of the ten drawings with four smelters in 11x2 and 2x11 works if all four are needed (as Flow.Last).
def Last() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> All_needed(q, d, n) -> L.works(q, d, n) -> M.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Empty

# The same for the designs the test lets through.
def Rest() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> All_needed(q, d, n) -> L.works(q, d, n) -> M.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> {refuted(d) == False{} : Bool} -> Empty

# ---- A listed drawing has four smelters ----

def same_all(a: +List<S.Cell>, b: +List<S.Cell>, +e: M.Yes(S.same_cells(a, b))) -> {a == b : +List<S.Cell>}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+c, +r}:
      Empty.absurd({Nil{} == c <> r : +List<S.Cell>}, M.clash(e))
    case Con{+c, +r} Nil{}:
      Empty.absurd({c <> r == Nil{} : +List<S.Cell>}, M.clash(e))
    case Con{+c, +r} Con{+d, +s}:
      %S.same_eq(c, d, M.left(S.same(c, d), S.same_cells(r, s), e)) : {c <> r == _ <> s : +List<S.Cell>}
      Equal.cong(+List<S.Cell>, +List<S.Cell>, z => c <> z, r, s, same_all(r, s, M.right(S.same(c, d), S.same_cells(r, s), e)))

def once(cs: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, +r}:
      Bool.not(S.has(r, c)) && once(r)

def four_cells(+cs: +List<S.Cell>) -> Bool:
  Nat.is_le(4n, S.len(cs)) && once(cs)

def all_four(ds: +List<S.Drawing>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{S.Drawing{+cs}, r}:
      four_cells(cs) && all_four(r)

def listed_go(b: Bool, +cs: +List<S.Cell>, +r: +List<S.Drawing>, +ss: +List<S.Cell>, +a: M.Yes(four_cells(cs) && all_four(r)), +h: {S.same_cells(cs, ss) == b : Bool}, +e: M.Yes(b || S.listed(r, ss)),
    f: M.Yes(all_four(r)) -> M.Yes(S.listed(r, ss)) -> M.Yes(four_cells(ss))) -> M.Yes(four_cells(ss)):
  match b:
    case True{}:
      %same_all(cs, ss, h) : M.Yes(four_cells(_))
      M.left(four_cells(cs), all_four(r), a)
    case False{}:
      f(M.right(four_cells(cs), all_four(r), a), e)

def listed_four(ds: +List<S.Drawing>, +ss: +List<S.Cell>, +a: M.Yes(all_four(ds)), +e: M.Yes(S.listed(ds, ss))) -> M.Yes(four_cells(ss)):
  match ds:
    case Nil{}:
      H.no_yes(M.Yes(four_cells(ss)), e)
    case Con{S.Drawing{+cs}, +r}:
      listed_go(S.same_cells(cs, ss), cs, r, ss, a, {==}, e, x => y => listed_four(r, ss, x, y))

def joined(+x: Nat, +p: Nat, +i: Nat, +u: Nat, +y: M.Yes(Nat.is_eq(x, Nat.add(p, i))), +z: M.Yes(Nat.is_eq(x, Nat.add(p, u)))) -> M.Yes(Nat.is_eq(i, u)):
  A.is_eq_of_eq(i, u, A.add_cancel_l(p, i, u, Equal.trans(Nat, Nat.add(p, i), x, Nat.add(p, u), Equal.sym(Nat, x, Nat.add(p, i), A.eq_of_is_eq(x, Nat.add(p, i), y)), A.eq_of_is_eq(x, Nat.add(p, u), z))))

# A smelter has one corner.
def one_corner(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, d: S.Cell, +y: M.Yes(S.corner(t, p, q, c)), +z: M.Yes(S.corner(t, p, q, d))) -> M.Yes(S.same(c, d)):
  match t c d:
    case B.Tile{+b, +x, +w, +rr, +s, +o, +ls} S.Cell{+i, +j} S.Cell{+u, +v}:
      +y2 = {M.right(PF.smelts(b), Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(w, Nat.add(q, j)), y) : M.Yes(Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(w, Nat.add(q, j)))}
      +z2 = {M.right(PF.smelts(b), Nat.is_eq(x, Nat.add(p, u)) && Nat.is_eq(w, Nat.add(q, v)), z) : M.Yes(Nat.is_eq(x, Nat.add(p, u)) && Nat.is_eq(w, Nat.add(q, v)))}
      Pl.and_i(Nat.is_eq(i, u), Nat.is_eq(j, v),
        joined(x, p, i, u, M.left(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(w, Nat.add(q, j)), y2), M.left(Nat.is_eq(x, Nat.add(p, u)), Nat.is_eq(w, Nat.add(q, v)), z2)),
        joined(w, q, j, v, M.right(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(w, Nat.add(q, j)), y2), M.right(Nat.is_eq(x, Nat.add(p, u)), Nat.is_eq(w, Nat.add(q, v)), z2)))

def not_or_l(a: Bool, +b: Bool, +e: M.Yes(Bool.not(a || b))) -> {a == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))
    case False{}:
      {==}

def not_or_r(a: Bool, +b: Bool, +e: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(b)):
  match a:
    case True{}:
      H.no_yes(M.Yes(Bool.not(b)), e)
    case False{}:
      e

def else_go(b: Bool, +t: B.Tile, +p: Nat, +q: Nat, +c: S.Cell, +d: S.Cell, +r: +List<S.Cell>, +h: {S.corner(t, p, q, d) == b : Bool}, +y: M.Yes(S.corner(t, p, q, c)), +n: M.Yes(Bool.not(S.same(d, c) || S.has(r, c))),
    f: M.Yes(Bool.not(S.has(r, c))) -> M.Yes(Nat.is_le(S.cnt1(r, t, p, q), 0n))) -> M.Yes(Nat.is_le(Nat.add(PF.bit(b), S.cnt1(r, t, p, q)), 0n)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n+S.cnt1(r, t, p, q), 0n)), M.clash(Equal.trans(Bool, False{}, S.same(d, c), True{}, Equal.sym(Bool, S.same(d, c), False{}, not_or_l(S.same(d, c), S.has(r, c), n)), one_corner(t, p, q, d, c, h, y))))
    case False{}:
      f(not_or_r(S.same(d, c), S.has(r, c), n))

# Cells other than the corner c of t are no corners of t.
def none_else(cs: +List<S.Cell>, +t: B.Tile, +p: Nat, +q: Nat, +c: S.Cell, +y: M.Yes(S.corner(t, p, q, c)), +n: M.Yes(Bool.not(S.has(cs, c)))) -> M.Yes(Nat.is_le(S.cnt1(cs, t, p, q), 0n)):
  match cs:
    case Nil{}:
      {==}
    case Con{+d, +r}:
      else_go(S.corner(t, p, q, d), t, p, q, c, d, r, {==}, y, n, m => none_else(r, t, p, q, c, y, m))

def is_oven(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, +y: M.Yes(S.corner(t, p, q, c))) -> M.Yes(PF.sm(t)):
  match t c:
    case B.Tile{+b, +x, +w, +rr, +s, +o, +ls} S.Cell{+i, +j}:
      M.left(PF.smelts(b), Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(w, Nat.add(q, j)), y)

def cnt1_go(b: Bool, +t: B.Tile, +p: Nat, +q: Nat, +c: S.Cell, +r: +List<S.Cell>, +h: {S.corner(t, p, q, c) == b : Bool}, +n: M.Yes(Bool.not(S.has(r, c)) && once(r)),
    f: M.Yes(once(r)) -> M.Yes(Nat.is_le(S.cnt1(r, t, p, q), PF.bit(PF.sm(t))))) -> M.Yes(Nat.is_le(Nat.add(PF.bit(b), S.cnt1(r, t, p, q)), PF.bit(PF.sm(t)))):
  match b:
    case True{}:
      A.le_trans(1n+S.cnt1(r, t, p, q), 1n, PF.bit(PF.sm(t)), none_else(r, t, p, q, c, h, M.left(Bool.not(S.has(r, c)), once(r), n)), PF.bit_i(PF.sm(t), is_oven(t, p, q, c, h)))
    case False{}:
      f(M.right(Bool.not(S.has(r, c)), once(r), n))

def cnt1_most(cs: +List<S.Cell>, +t: B.Tile, +p: Nat, +q: Nat, +n: M.Yes(once(cs))) -> M.Yes(Nat.is_le(S.cnt1(cs, t, p, q), PF.bit(PF.sm(t)))):
  match cs:
    case Nil{}:
      A.zero_le(PF.bit(PF.sm(t)))
    case Con{+c, +r}:
      cnt1_go(S.corner(t, p, q, c), t, p, q, c, r, {==}, n, m => cnt1_most(r, t, p, q, m))

def bit_or(a: Bool, b: Bool) -> M.Yes(Nat.is_le(PF.bit(a || b), Nat.add(PF.bit(a), PF.bit(b)))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def cnt_split(cs: +List<S.Cell>, +t: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat) -> M.Yes(Nat.is_le(S.cnt(cs, t <> r, p, q), Nat.add(S.cnt1(cs, t, p, q), S.cnt(cs, r, p, q)))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +rest}:
      +x = {S.corner(t, p, q, c) : Bool}
      +z = {S.corner_at(r, p, q, c) : Bool}
      %Pl.swap4(PF.bit(x), PF.bit(z), S.cnt1(rest, t, p, q), S.cnt(rest, r, p, q)) : M.Yes(Nat.is_le(S.cnt(c <> rest, t <> r, p, q), _))
      A.add_le_add(PF.bit(x || z), Nat.add(PF.bit(x), PF.bit(z)), S.cnt(rest, t <> r, p, q), Nat.add(S.cnt1(rest, t, p, q), S.cnt(rest, r, p, q)), bit_or(x, z), cnt_split(rest, t, r, p, q))

def cnt_none(cs: +List<S.Cell>, +p: Nat, +q: Nat) -> M.Yes(Nat.is_le(S.cnt(cs, Nil{}, p, q), 0n)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      cnt_none(r, p, q)

# As many smelters as corners.
def cnt_most(us: +List<B.Tile>, +cs: +List<S.Cell>, +p: Nat, +q: Nat, +n: M.Yes(once(cs))) -> M.Yes(Nat.is_le(S.cnt(cs, us, p, q), PF.smelter_count(us))):
  match us:
    case Nil{}:
      cnt_none(cs, p, q)
    case Con{+t, +r}:
      A.le_trans(S.cnt(cs, t <> r, p, q), Nat.add(S.cnt1(cs, t, p, q), S.cnt(cs, r, p, q)), Nat.add(PF.bit(PF.sm(t)), PF.smelter_count(r)), cnt_split(cs, t, r, p, q),
        A.add_le_add(S.cnt1(cs, t, p, q), PF.bit(PF.sm(t)), S.cnt(cs, r, p, q), PF.smelter_count(r), cnt1_most(cs, t, p, q, n), cnt_most(r, cs, p, q, n)))

def every_cnt(ss: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +e: M.Yes(S.every(ss, us, p, q))) -> M.Yes(Nat.is_le(S.len(ss), S.cnt(ss, us, p, q))):
  match ss:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      A.add_le_add(1n, PF.bit(S.corner_at(us, p, q, c)), S.len(r), S.cnt(r, us, p, q), PF.bit_i(S.corner_at(us, p, q, c), M.left(S.corner_at(us, p, q, c), S.every(r, us, p, q), e)),
        every_cnt(r, us, p, q, M.right(S.corner_at(us, p, q, c), S.every(r, us, p, q), e)))

def four_stand(d: B.Design, +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d)))) -> M.Yes(Nat.is_le(4n, S.smelters_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +os, +grid}:
      +ss = S.drawing(ts)
      +f = {listed_four(S.left_22(), ss, {==}, e) : M.Yes(four_cells(ss))}
      %Equal.sym(Nat, B.smelters(ts), PF.smelter_count(ts), PF.smelters_are(ts)) : M.Yes(Nat.is_le(4n, _))
      %S.count_shift(ts) : M.Yes(Nat.is_le(4n, _))
      A.le_trans(4n, S.len(ss), PF.smelter_count(B.shift(ts)), M.left(Nat.is_le(4n, S.len(ss)), once(ss), f),
        A.le_trans(S.len(ss), S.cnt(ss, B.shift(ts), S.base_x(ts), S.base_y(ts)), PF.smelter_count(B.shift(ts)),
          every_cnt(ss, B.shift(ts), S.base_x(ts), S.base_y(ts), S.drawn(ts)),
          cnt_most(B.shift(ts), ss, S.base_x(ts), S.base_y(ts), M.right(Nat.is_le(4n, S.len(ss)), once(ss), f))))

# ---- The result ----

def same_want(q: Rate.Request, w: Y.Wants(q)) -> H.Wanted(q):
  match q:
    case Rate.Request{a, c, s}:
      w

def more_units(n: Nat, +u: Nat, +four: M.Yes(Nat.is_le(4n, n)), +e: M.Yes(Nat.is_le(1n+Nat.mul(30n, A.pred(n)), u))) -> M.Yes(Nat.is_le(91n, u)):
  match n:
    case 0n:
      H.no_yes(M.Yes(Nat.is_le(91n, u)), four)
    case 1n++m:
      A.le_trans(91n, 1n+Nat.mul(30n, m), u, A.mul_le_mul_l(30n, 3n, m, four), e)

# A listed drawing whose smelters are all needed asks more than three smelters a copy.
def needs_four(+q: Rate.Request, +d: B.Design, +n: Nat, +want: H.Wanted(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d)))) -> Needs_four(q, n):
  share_four(q, n, want, pos, more_units(S.smelters_of(d), F.units(M.split(q, Nat.sub(n, 1n))), four_stand(d, e), all))

# Last, for every design that fails the test: any blocks, tile order, inlet rates and place on the map.
def last_refuted(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: All_needed(q, d, n), w: L.works(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +ok: M.Yes(refuted(d))) -> Empty:
  refuted_fails(q, d, n, needs_four(q, d, n, same_want(q, want), pos, all, e), ok, w)

def last_go(b: Bool, +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: All_needed(q, d, n), w: L.works(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +h: {refuted(d) == b : Bool}, rest: Rest()) -> Empty:
  match b:
    case True{}:
      last_refuted(q, d, n, want, pos, all, w, e, h)
    case False{}:
      rest(q, d, n, want, pos, all, w, e, h)

# So Last is left only for designs that pass the test.
def last_from(rest: Rest()) -> Last():
  +q => +d => +n => +want => +pos => +all => w => +e => last_go(refuted(d), q, d, n, want, pos, all, w, e, {==}, rest)
