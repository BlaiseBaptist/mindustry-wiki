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

# What one update does while nothing went wrong.
def Good(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +i: Nat, +u: B.Work) -> Data:
  M.Both(H.Turn(parts, ms, w, H.due_at(parts, ms, i), u), M.Both(M.Yes(W.placed(False{}, W.Turn{}, e, u)), M.Yes(W.placed(False{}, W.Room{}, o, u))))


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
