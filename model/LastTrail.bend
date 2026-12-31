import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./Last.bend as Last
import ./LastFrame.bend as W
import ./LastLead.bend as V
import ./LastQuiet.bend as Q
import ./LastSplit.bend as S
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# A trail lets a raw item out in the first 39 ticks (LastSplit), whatever the order of the updates.
#
# At any time the furthest block of the trail that holds an item is the lead. Its first update with
# enough of its count behind it hands the item to the next block, which then is the lead, however the
# other blocks are updated in between.

# ---- What is watched in the blocks of a trail ----

def kind_part(p: Maybe<&2, B.Part>) -> Nat:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      0n
    case Some{B.Span{phase, powered, to, open, near}}:
      1n
    case Some{B.Hub{near}}:
      2n
    case o:
      3n

def speed_part(p: Maybe<&2, B.Part>) -> U32:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      speed
    case o:
      M.one()

# The block a router hands to first.
def skip_part(p: Maybe<&2, B.Part>, i: Nat) -> Nat:
  match p:
    case Some{B.Hub{Con{B.Way{to, dir}, more}}}:
      to
    case o:
      i

def or_seven(slow: Bool, k: Nat) -> Nat:
  match slow:
    case True{}:
      k
    case False{}:
      7n

# How much of its count block p may have before it when it still hands on within 1 + k updates:
# 7 is all there can be, for blocks that hand on at their first update.
def width(+parts: +List<B.Part>, p: Maybe<&2, B.Part>, k: Nat) -> Nat:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      k
    case Some{B.Hub{Con{B.Way{to, dir}, more}}}:
      or_seven(B.slow(List.get(&2, B.Part, parts, to)), k)
    case Some{B.Span{phase, powered, Some{w}, open, near}}:
      k
    case o:
      7n

def furthest(p: Maybe<&2, B.Part>, far: Nat) -> Nat:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      far
    case o:
      60n

# The last belt of a trail gets 60 updates (far), more than there are.
def count(+parts: +List<B.Part>, last: S.Pace, +p: Maybe<&2, B.Part>) -> Nat:
  match last:
    case S.Pace{True{}, far}:
      furthest(p, far)
    case S.Pace{False{}, +far}:
      A.pred(S.wait(far, parts, p))

def ready(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +i: Nat) -> V.Eye:
  V.Unused{kind_part(p), width(parts, p, count(parts, last, p)), speed_part(p), skip_part(p, i)}

def full(+parts: +List<B.Part>, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat) -> V.Eye:
  V.Bearing{kind_part(p), width(parts, p, k), speed_part(p), skip_part(p, i)}

def vacant(c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Belt{M.Empty{}, low, nap}}:
      True{}
    case Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}:
      True{}
    case Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}:
      True{}
    case o:
      False{}

# A block of a trail that holds an item is as good as full: what was said of its first item is enough.
# w: 7 for a router, 2 or more for a bridge.
def wide(+y: Nat, +w: Nat) -> Bool:
  (H.imp(Nat.is_eq(y, 1n), Nat.is_le(2n, w))) && H.imp(Nat.is_eq(y, 2n), Nat.is_le(7n, w))

def le_more(+a: Nat, +w: Nat, +n: Nat, +h: M.Yes(Nat.is_le(a, w))) -> M.Yes(Nat.is_le(a, Nat.add(w, n))):
  A.le_trans(a, w, Nat.add(w, n), h, A.le_add_r(w, n))

def filled_stock(sand: Nat, coal: Nat, silicon: Nat, +w: Nat, +speed: U32, +skip: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool,
  +n: M.Yes(Bool.not(vacant(Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}}))), +sl: M.Yes(H.imp(H.some(silicon), False{})),
  +t: M.Yes(Nat.is_eq(turn, 0n)), +wd: M.Yes(Nat.is_le(2n, w))) -> M.Yes(V.view(V.Bearing{1n, w, speed, skip}, Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}})):
  match sand coal silicon:
    case 0n 0n 0n:
      H.no_yes(M.Yes(V.view(V.Bearing{1n, w, speed, skip}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}})), n)
    case 0n 0n 1n++c:
      H.no_yes(M.Yes(V.view(V.Bearing{1n, w, speed, skip}, Some{B.Stock{0n, 0n, 1n+c, take, turn, buffer, count, had}})), sl)
    case 0n 1n++b +c:
      M.joined(Nat.is_eq(turn, 0n), Nat.is_le(2n, Nat.add(w, Nat.add(count, M.ones(had)))), t, le_more(2n, w, Nat.add(count, M.ones(had)), wd))
    case 1n++a +b +c:
      M.joined(Nat.is_eq(turn, 0n), Nat.is_le(2n, Nat.add(w, Nat.add(count, M.ones(had)))), t, le_more(2n, w, Nat.add(count, M.ones(had)), wd))

def filled_belt(load: M.Load, +low: U32, +nap: Nat, +w: Nat, +speed: U32, +skip: Nat, +n: M.Yes(Bool.not(vacant(Some{B.Belt{load, low, nap}}))), +h: M.Yes(V.view(V.Unused{0n, w, speed, skip}, Some{B.Belt{load, low, nap}}))) ->
    M.Yes(V.view(V.Bearing{0n, w, speed, skip}, Some{B.Belt{load, low, nap}})):
  match load:
    case M.Empty{}:
      H.no_yes(M.Yes(V.view(V.Bearing{0n, w, speed, skip}, Some{B.Belt{M.Empty{}, low, nap}})), n)
    case M.One{a, p}:
      h
    case M.Two{a, p, b, q}:
      h
    case M.Three{a, p, b, q, c, r}:
      h

def filled_held(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: Nat, +speed: U32, +skip: Nat, +n: M.Yes(Bool.not(vacant(Some{B.Held{held, from, gate, age, sand, coal, silicon}}))),
  +h: M.Yes(V.unturned(from, gate, sand, coal, skip)), +wd: M.Yes(Nat.is_le(7n, w))) -> M.Yes(V.view(V.Bearing{2n, w, speed, skip}, Some{B.Held{held, from, gate, age, sand, coal, silicon}})):
  match held:
    case None{}:
      H.no_yes(M.Yes(V.view(V.Bearing{2n, w, speed, skip}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}})), n)
    case Some{+i}:
      M.joined(V.unturned(from, gate, sand, coal, skip), Nat.is_le(7n, Nat.add(w, age)), h, le_more(7n, w, age, wd))

def no_silicon(c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}}:
      H.imp(H.some(silicon), False{})
    case o:
      True{}

def filled_kind(y: Nat, +n: Nat, +e: M.Yes(Nat.is_eq(y, n))) -> {n == y : Nat}:
  Equal.sym(Nat, y, n, M.nat_sound(y, n, e))

# Ready and not vacant: it holds its first item.
def filled(c: Maybe<&2, B.Cell>, +y: Nat, +w: Nat, +speed: U32, +skip: Nat, +wd: M.Yes(wide(y, w)), +n: M.Yes(Bool.not(vacant(c))), +sl: M.Yes(no_silicon(c)), +h: M.Yes(V.eye(V.Unused{y, w, speed, skip}, c))) ->
    M.Yes(V.eye(V.Bearing{y, w, speed, skip}, c)):
  match c:
    case Some{B.Belt{+load, +low, +nap}}:
      +v = V.view(V.Unused{y, w, speed, skip}, Some{B.Belt{load, low, nap}})
      M.joined(Nat.is_eq(y, 0n), V.view(V.Bearing{y, w, speed, skip}, Some{B.Belt{load, low, nap}}), M.left(Nat.is_eq(y, 0n), v, h), filled_belt(load, low, nap, w, speed, skip, n, M.right(Nat.is_eq(y, 0n), v, h)))
    case Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      +e = {M.left(Nat.is_eq(y, 1n), Nat.is_eq(turn, 0n), h) : M.Yes(Nat.is_eq(y, 1n))}
      M.joined(Nat.is_eq(y, 1n), V.view(V.Bearing{y, w, speed, skip}, Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}}), e,
        filled_stock(sand, coal, silicon, w, speed, skip, take, turn, buffer, count, had, n, sl, M.right(Nat.is_eq(y, 1n), Nat.is_eq(turn, 0n), h),
          H.imp_get(Nat.is_eq(y, 1n), Nat.is_le(2n, w), M.left(H.imp(Nat.is_eq(y, 1n), Nat.is_le(2n, w)), H.imp(Nat.is_eq(y, 2n), Nat.is_le(7n, w)), wd), e)))
    case Some{B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}}:
      +u = V.unturned(from, gate, sand, coal, skip)
      +e = {M.left(Nat.is_eq(y, 2n), u, h) : M.Yes(Nat.is_eq(y, 2n))}
      M.joined(Nat.is_eq(y, 2n), V.view(V.Bearing{y, w, speed, skip}, Some{B.Held{held, from, gate, age, sand, coal, silicon}}), e,
        filled_held(held, from, gate, age, sand, coal, silicon, w, speed, skip, n, M.right(Nat.is_eq(y, 2n), u, h),
          H.imp_get(Nat.is_eq(y, 2n), Nat.is_le(7n, w), M.right(H.imp(Nat.is_eq(y, 1n), Nat.is_le(2n, w)), H.imp(Nat.is_eq(y, 2n), Nat.is_le(7n, w)), wd), e)))
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, Some{B.Smelt{z0, z1, z2, z3, z4}})), M.right(Nat.is_eq(y, 3n), False{}, h))
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, Some{B.Lanes{z0, z1, z2, z3, z4}})), M.right(Nat.is_eq(y, 3n), False{}, h))
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, Some{B.Flips{z0, z1, z2, z3}})), M.right(Nat.is_eq(y, 3n), False{}, h))
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, Some{B.Lift{z0, z1, z2}})), M.right(Nat.is_eq(y, 3n), False{}, h))
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, Some{B.Tray{z0, z1, z2, z3, z4, z5}})), M.right(Nat.is_eq(y, 3n), False{}, h))
    case Some{B.Still{}}:
      H.no_yes(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, Some{B.Still{}})), M.right(Nat.is_eq(y, 3n), False{}, h))
    case None{}:
      H.no_yes(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, None{})), M.right(Nat.is_eq(y, 3n), False{}, h))


# ---- A vacant block takes the item ----

def Fills(got: Maybe<&2, B.Cell>) -> Data:
  match got:
    case None{}:
      Empty
    case Some{+d}:
      M.Yes(Bool.not(vacant(Some{d})) && no_silicon(Some{d}))

def fill_in(free: Bool, +it: M.Item, +at: U32, +low: U32, +h: M.Yes(free)) -> Fills(B.belt_in(free, M.Empty{}, it, at, low)):
  match free:
    case True{}:
      {==}
    case False{}:
      M.clash(h)

def open_side(side: Bool, +low: U32, +h: M.Yes(M.open(low, False{}) && M.open(low, True{}))) -> M.Yes(M.open(low, side)):
  match side:
    case False{}:
      M.left(M.open(low, False{}), M.open(low, True{}), h)
    case True{}:
      M.right(M.open(low, False{}), M.open(low, True{}), h)

def side_ok(a: Bool, belt: Bool, +s: Bool, +h: M.Yes(Bool.not(a) || Bool.not(s))) -> M.Yes(Bool.not(a) || (belt || Bool.not(s))):
  match a belt:
    case False{} belt:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      h

def belt_fills(x: M.Exit, +armored: Bool, +belt: Bool, +k: Nat, +speed: U32, +it: M.Item, +low: U32, +en: M.Yes(Last.enters(x, armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{}))) ->
    Fills(B.belt_take(x, armored, belt, M.Empty{}, it, low)):
  match x:
    case M.Into{z, +side}:
      +g = {Bool.not(armored) || (belt || Bool.not(side)) : Bool}
      fill_in(M.open(low, side) && g, it, M.entry(side), low,
        M.joined(M.open(low, side), g, open_side(side, low, room), side_ok(armored, belt, side, M.left(Bool.not(armored) || Bool.not(side), W.soon(k, speed, M.entry(side)), en))))
    case M.Wall{}:
      M.clash(en)
    case M.Sink{}:
      M.clash(en)

def or_first(a: Bool, +h: M.Yes(a || False{})) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def and_no(a: Bool, +h: M.Yes(a && False{})) -> Empty:
  match a:
    case True{}:
      M.clash(h)
    case False{}:
      M.clash(h)

def stock_fills(ok: Bool, it: M.Item, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +h: M.Yes(ok), +r: M.Yes(H.raw(it))) -> Fills(B.guard(ok, B.stock_add(it, 0n, 0n, 0n, take, turn, buffer, count, had))):
  match ok it:
    case False{} it:
      M.clash(h)
    case True{} M.Sand{}:
      {==}
    case True{} M.Coal{}:
      {==}
    case True{} M.Silicon{}:
      r

def is_gate(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Gate{kind, item, near}}:
      True{}
    case o:
      False{}

# Neither a gate, which hands on, nor the outside.
def holder(+p: Maybe<&2, B.Part>) -> Bool:
  Bool.not(is_gate(p)) && Bool.not(S.is_sink(p))

def or_else_no(+a: Bool, b: Bool, +h: M.Yes(a || (b && False{}))) -> M.Yes(a || False{}):
  match b:
    case True{}:
      h
    case False{}:
      h

def vacant_fills(cell: Maybe<&2, B.Cell>, p: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +w: Nat, +speed: U32, +skip: Nat, +o: M.Yes(holder(p)), +rs: M.Yes(S.rests(p, dir, f)),
  +r: M.Yes(H.raw(it)), +va: M.Yes(vacant(cell)), +h: M.Yes(V.eye(V.Unused{kind_part(p), w, speed, skip}, cell))) -> Fills(B.take(p, cell, dir, f, it, tock)):
  match cell:
    case Some{B.Belt{M.Empty{}, +low, +nap}}:
      match p:
        case Some{B.Track{+q0, +q1, +q2, +q3, False{}}}:
          belt_fills(M.meet(0n, dir, q2), q1, B.belt_of(f), 60n, q0, it, low, rs, or_first(V.bare(M.Empty{}, low), or_else_no(V.bare(M.Empty{}, low), Nat.is_eq(nap, 0n), h)))
        case Some{B.Track{+q0, +q1, +q2, +q3, True{}}}:
          H.no_yes(Fills(B.take(Some{B.Track{q0, q1, q2, q3, True{}}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), rs)
        case None{}:
          H.no_yes(Fills(B.take(None{}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          H.no_yes(Fills(B.take(Some{B.Oven{q0, q1, q2, q3}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Hub{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Hub{q0}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Cross{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Cross{q0}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          H.no_yes(Fills(B.take(Some{B.Span{q0, q1, q2, q3, q4}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Gate{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Gate{q0, q1, q2}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Lifter{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Lifter{q0, q1, q2}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Stack{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Stack{q0, q1, q2}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Sink{}}:
          H.no_yes(Fills(B.take(Some{B.Sink{}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Fixed{}}:
          H.no_yes(Fills(B.take(Some{B.Fixed{}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
    case Some{B.Stock{0n, 0n, 0n, +take, +turn, +buffer, +count, +had}}:
      match p:
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          stock_fills(B.link_of(f) || B.not_ahead(q2, dir), it, take, turn, buffer, count, had, rs, r)
        case None{}:
          H.no_yes(Fills(B.take(None{}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          H.no_yes(Fills(B.take(Some{B.Track{q0, q1, q2, q3, q4}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          H.no_yes(Fills(B.take(Some{B.Oven{q0, q1, q2, q3}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Hub{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Hub{q0}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Cross{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Cross{q0}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Gate{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Gate{q0, q1, q2}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Lifter{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Lifter{q0, q1, q2}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Stack{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Stack{q0, q1, q2}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Sink{}}:
          H.no_yes(Fills(B.take(Some{B.Sink{}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Fixed{}}:
          H.no_yes(Fills(B.take(Some{B.Fixed{}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
    case Some{B.Held{None{}, +from, +gate, +age, +sand, +coal, +silicon}}:
      match p:
        case Some{B.Hub{+q0}}:
          {==}
        case None{}:
          H.no_yes(Fills(B.take(None{}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          H.no_yes(Fills(B.take(Some{B.Track{q0, q1, q2, q3, q4}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          H.no_yes(Fills(B.take(Some{B.Oven{q0, q1, q2, q3}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Cross{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Cross{q0}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          H.no_yes(Fills(B.take(Some{B.Span{q0, q1, q2, q3, q4}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Gate{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Gate{q0, q1, q2}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Lifter{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Lifter{q0, q1, q2}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Stack{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Stack{q0, q1, q2}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Sink{}}:
          H.no_yes(Fills(B.take(Some{B.Sink{}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Fixed{}}:
          H.no_yes(Fills(B.take(Some{B.Fixed{}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
    case None{}:
      H.no_yes(Fills(B.take(p, None{}, dir, f, it, tock)), va)
    case Some{B.Belt{M.One{+a, +x}, +low, +nap}}:
      H.no_yes(Fills(B.take(p, Some{B.Belt{M.One{a, x}, low, nap}}, dir, f, it, tock)), va)
    case Some{B.Belt{M.Two{+a, +x, +b, +z}, +low, +nap}}:
      H.no_yes(Fills(B.take(p, Some{B.Belt{M.Two{a, x, b, z}, low, nap}}, dir, f, it, tock)), va)
    case Some{B.Belt{M.Three{+a, +x, +b, +z, +c, +r3}, +low, +nap}}:
      H.no_yes(Fills(B.take(p, Some{B.Belt{M.Three{a, x, b, z, c, r3}, low, nap}}, dir, f, it, tock)), va)
    case Some{B.Stock{1n++a, +b, +c, +take, +turn, +buffer, +count, +had}}:
      H.no_yes(Fills(B.take(p, Some{B.Stock{1n+a, b, c, take, turn, buffer, count, had}}, dir, f, it, tock)), va)
    case Some{B.Stock{0n, 1n++b, +c, +take, +turn, +buffer, +count, +had}}:
      H.no_yes(Fills(B.take(p, Some{B.Stock{0n, 1n+b, c, take, turn, buffer, count, had}}, dir, f, it, tock)), va)
    case Some{B.Stock{0n, 0n, 1n++c, +take, +turn, +buffer, +count, +had}}:
      H.no_yes(Fills(B.take(p, Some{B.Stock{0n, 0n, 1n+c, take, turn, buffer, count, had}}, dir, f, it, tock)), va)
    case Some{B.Held{Some{+i}, +from, +gate, +age, +sand, +coal, +silicon}}:
      H.no_yes(Fills(B.take(p, Some{B.Held{Some{i}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), va)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Fills(B.take(p, Some{B.Smelt{z0, z1, z2, z3, z4}}, dir, f, it, tock)), va)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Fills(B.take(p, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, tock)), va)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(Fills(B.take(p, Some{B.Flips{z0, z1, z2, z3}}, dir, f, it, tock)), va)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(Fills(B.take(p, Some{B.Lift{z0, z1, z2}}, dir, f, it, tock)), va)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(Fills(B.take(p, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, tock)), va)
    case Some{B.Still{}}:
      H.no_yes(Fills(B.take(p, Some{B.Still{}}, dir, f, it, tock)), va)

def Taken(got: Maybe<&2, B.Cell>, +y: Nat, +w: Nat, +speed: U32, +skip: Nat) -> Data:
  match got:
    case None{}:
      Empty
    case Some{+d}:
      M.Both(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, Some{d})), {B.asleep(Some{d}) == False{} : Bool})

# From vacant and ready to full.
def took(got: Maybe<&2, B.Cell>, +y: Nat, +w: Nat, +speed: U32, +skip: Nat, +wd: M.Yes(wide(y, w)), +a: Fills(got), b: V.Looks(got, V.Unused{y, w, speed, skip})) -> Taken(got, y, w, speed, skip):
  match got:
    case None{}:
      a
    case Some{+d}:
      (+e, s) = b
      +n = Bool.not(vacant(Some{d}))
      (filled(Some{d}, y, w, speed, skip, wd, M.left(n, no_silicon(Some{d}), a), M.right(n, no_silicon(Some{d}), a), e), s)

# ---- The new cell stands in block j ----

def joined2(+a: Bool, +b: Bool, x: M.Yes(a), y: M.Yes(b)) -> M.Yes(a && b):
  M.joined(a, b, x, y)

def new_placed(w: B.Work, +l: V.Line, +y0: V.Eye, +y: V.Eye, +j: Nat, +d: B.Cell, +h: M.Yes(V.placed(l, y0, j, w)), +e: M.Yes(V.eye(y, Some{d})), +s: {B.asleep(Some{d}) == False{} : Bool}) ->
    M.Yes(V.placed(l, y, j, B.put(j, d, B.asleep(List.get(&2, B.Cell, B.cells_of(w), j)), w))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      +ln = V.lined(l, B.asleep(c), V.tally(done, j), V.tally(todo, j))
      +woke = B.asleep(c)
      +ts = M.wake(woke, j, todo)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, j, d), j), Some{d}, V.get_same(cells, j, d, j, A.is_eq_refl(j), y0, M.left(V.eye(y0, c), ln, h))) :
        M.Yes(V.eye(y, _) && V.lined(l, B.asleep(_), V.tally(done, j), V.tally(ts, j)))
      %Equal.sym(Bool, B.asleep(Some{d}), False{}, s) : M.Yes(V.eye(y, Some{d}) && V.lined(l, _, V.tally(done, j), V.tally(ts, j)))
      %Equal.sym(Nat, V.tally(ts, j), Nat.add(M.ones(woke && Nat.is_eq(j, j)), V.tally(todo, j)), V.tally_wake(woke, todo, j, j)) : M.Yes(V.eye(y, Some{d}) && V.lined(l, False{}, V.tally(done, j), _))
      %Equal.sym(Bool, Nat.is_eq(j, j), True{}, A.is_eq_refl(j)) : M.Yes(V.eye(y, Some{d}) && V.lined(l, False{}, V.tally(done, j), Nat.add(M.ones(woke && _), V.tally(todo, j))))
      %Equal.sym(Bool, woke && True{}, woke, V.and_true(woke)) : M.Yes(V.eye(y, Some{d}) && V.lined(l, False{}, V.tally(done, j), Nat.add(M.ones(_), V.tally(todo, j))))
      joined2(V.eye(y, Some{d}), V.lined(l, False{}, V.tally(done, j), Nat.add(M.ones(woke), V.tally(todo, j))), e, V.line_woke(l, woke, V.tally(done, j), V.tally(todo, j), M.right(V.eye(y0, c), ln, h)))

# ---- An item is handed to the next block of the trail ----

# The next block of the trail can take an item: it is the outside, or it is ready and holds nothing.
def free(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +w: B.Work) -> Bool:
  S.is_sink(p) || (V.placed(V.Somewhere{}, ready(parts, last, p, j), j, w) && vacant(List.get(&2, B.Cell, B.cells_of(w), j)))

# It has got it: a fault if it is the outside.
def lit(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +w: B.Work) -> Bool:
  W.broken(w) || V.placed(V.Somewhere{}, full(parts, p, j, count(parts, last, p)), j, w)

def wide_seven(b: Bool, +k: Nat, +h: M.Yes(H.imp(b, Nat.is_le(7n, k)))) -> M.Yes(Nat.is_le(7n, or_seven(b, k))):
  match b:
    case True{}:
      h
    case False{}:
      {==}

def last_or(last: Bool, n: Nat) -> Nat:
  match last:
    case True{}:
      60n
    case False{}:
      n

def wide_hub(last: Bool, b: Bool) -> M.Yes(Nat.is_le(7n, or_seven(b, last_or(last, A.pred(S.eight(b)))))):
  match last b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def wide_ready(p: Maybe<&2, B.Part>, last: S.Pace, +parts: +List<B.Part>) -> M.Yes(wide(kind_part(p), width(parts, p, count(parts, last, p)))):
  match p last:
    case Some{B.Span{phase, powered, Some{w}, open, near}} S.Pace{True{}, +far}:
      {==}
    case Some{B.Span{phase, powered, Some{w}, open, near}} S.Pace{False{}, +far}:
      {==}
    case Some{B.Span{phase, powered, None{}, open, near}} S.Pace{+end, +far}:
      {==}
    case Some{B.Hub{Nil{}}} S.Pace{+end, +far}:
      {==}
    case Some{B.Hub{Con{B.Way{+to, dir}, more}}} S.Pace{True{}, +far}:
      wide_hub(True{}, B.slow(List.get(&2, B.Part, parts, to)))
    case Some{B.Hub{Con{B.Way{+to, dir}, more}}} S.Pace{False{}, +far}:
      wide_hub(False{}, B.slow(List.get(&2, B.Part, parts, to)))
    case None{} S.Pace{+end, +far}:
      {==}
    case Some{B.Track{a, b, c, d, e}} S.Pace{+end, +far}:
      {==}
    case Some{B.Oven{a, b, c, d}} S.Pace{+end, +far}:
      {==}
    case Some{B.Cross{a}} S.Pace{+end, +far}:
      {==}
    case Some{B.Gate{a, b, c}} S.Pace{+end, +far}:
      {==}
    case Some{B.Lifter{a, b, c}} S.Pace{+end, +far}:
      {==}
    case Some{B.Stack{a, b, c}} S.Pace{+end, +far}:
      {==}
    case Some{B.Sink{}} S.Pace{+end, +far}:
      {==}
    case Some{B.Fixed{}} S.Pace{+end, +far}:
      {==}

def put_lit(got: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +w: B.Work, +h: M.Yes(V.placed(V.Somewhere{}, ready(parts, last, p, j), j, w)),
  +t: Taken(got, kind_part(p), width(parts, p, count(parts, last, p)), speed_part(p), skip_part(p, j))) -> M.Yes(lit(parts, last, p, j, B.stored(got, B.asleep(List.get(&2, B.Cell, B.cells_of(w), j)), Some{j}, w))):
  match got:
    case None{}:
      Empty.absurd(M.Yes(lit(parts, last, p, j, B.lose(w))), t)
    case Some{+d}:
      (+e, +s) = t
      +y = full(parts, p, j, count(parts, last, p))
      +u = B.put(j, d, B.asleep(List.get(&2, B.Cell, B.cells_of(w), j)), w)
      W.or_right(W.broken(u), V.placed(V.Somewhere{}, y, j, u), new_placed(w, V.Somewhere{}, ready(parts, last, p, j), y, j, d, h, e, s))

def got_some(got: Maybe<&2, B.Cell>, h: Fills(got)) -> M.Yes(B.taken(got)):
  match got:
    case None{}:
      Empty.absurd(M.Yes(False{}), h)
    case Some{d}:
      {==}

def same_node(+j: Nat, +w: B.Work, +cell: Maybe<&2, B.Cell>, +ec: {cell == List.get(&2, B.Cell, B.cells_of(w), j) : Maybe<&2, B.Cell>}) -> {List.get(&2, B.Cell, B.cells_of(w), j) == cell : Maybe<&2, B.Cell>}:
  Equal.sym(Maybe<&2, B.Cell>, cell, List.get(&2, B.Cell, B.cells_of(w), j), ec)

# What happens at the block that keeps the item.
def Rested(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +w: B.Work) -> Data:
  M.Both(M.Yes(B.taken(B.take(p, cell, dir, f, it, False{}))), M.Yes(lit(parts, last, p, j, B.stored(B.take(p, cell, dir, f, it, tock), B.asleep(cell), Some{j}, w))))

def rest_end(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +w: B.Work,
  +o: M.Yes(holder(p)), +rs: M.Yes(S.rests(p, dir, f)), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, p, j))), +cf: M.Yes(V.fair(ready(parts, last, p, j), f)),
  +ec: {List.get(&2, B.Cell, B.cells_of(w), j) == cell : Maybe<&2, B.Cell>}, +hp: M.Yes(V.placed(V.Somewhere{}, ready(parts, last, p, j), j, w)), +va: M.Yes(vacant(cell))) -> Rested(parts, last, p, j, cell, dir, f, it, tock, w):
  +y = ready(parts, last, p, j)
  +wd = width(parts, p, count(parts, last, p))
  +e = {(%ec : M.Yes(V.eye(y, _))
    V.placed_eye(w, V.Somewhere{}, y, j, hp)) : M.Yes(V.eye(y, cell))}
  (got_some(B.take(p, cell, dir, f, it, False{}), vacant_fills(cell, p, dir, f, it, False{}, wd, speed_part(p), skip_part(p, j), o, rs, r, va, e)),
    (%ec : M.Yes(lit(parts, last, p, j, B.stored(B.take(p, cell, dir, f, it, tock), B.asleep(_), Some{j}, w)))
    put_lit(B.take(p, cell, dir, f, it, tock), parts, last, p, j, w, hp,
      took(B.take(p, cell, dir, f, it, tock), kind_part(p), wd, speed_part(p), skip_part(p, j), wide_ready(p, last, parts), vacant_fills(cell, p, dir, f, it, tock, wd, speed_part(p), skip_part(p, j), o, rs, r, va, e),
        V.take_eye(cell, p, dir, f, it, tock, y, e, M.right(Bool.not(V.overflow(B.part_at(parts, V.skip_of(y)))), V.swift(y), np), cf)))))

# ---- Gates and sorters on the way ----

def gated(n: Nat, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++j:
      (Bool.not(is_gate(List.get(&2, B.Part, parts, j))) || V.placed(V.Midway{}, V.Turns{}, j, w)) && gated(j, parts, w)

def gated_or(same: Bool, +i: Nat, +j: Nat, +parts: +List<B.Part>, +w: B.Work, +e: {Nat.is_eq(i, j) == same : Bool}, +l: M.Yes(Nat.is_lt(i, 1n+j)),
  +h: M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, j))) || V.placed(V.Midway{}, V.Turns{}, j, w)),
  more: M.Yes(Nat.is_lt(i, j)) -> M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, i))) || V.placed(V.Midway{}, V.Turns{}, i, w))) ->
    M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, i))) || V.placed(V.Midway{}, V.Turns{}, i, w)):
  match same:
    case True{}:
      %Equal.sym(Nat, i, j, M.nat_sound(i, j, e)) : M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, _))) || V.placed(V.Midway{}, V.Turns{}, _, w))
      h
    case False{}:
      more(Q.lt_not_eq(i, j, l, e))

def gated_get(n: Nat, +i: Nat, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(gated(n, parts, w)), +l: M.Yes(Nat.is_lt(i, n))) -> M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, i))) || V.placed(V.Midway{}, V.Turns{}, i, w)):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, i))) || V.placed(V.Midway{}, V.Turns{}, i, w)), A.not_lt_zero(i, l))
    case 1n++j:
      +a = {Bool.not(is_gate(List.get(&2, B.Part, parts, j))) || V.placed(V.Midway{}, V.Turns{}, j, w) : Bool}
      gated_or(Nat.is_eq(i, j), i, j, parts, w, {==}, l, M.left(a, gated(j, parts, w), h), k => gated_get(j, i, parts, w, M.right(a, gated(j, parts, w), h), k))

# A gate's cell holds its flip bits.
def gate_cell(+i: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)),
  +ep: {List.get(&2, B.Part, parts, i) == Some{B.Gate{kind, set, near}} : Maybe<&2, B.Part>}) -> M.Yes(V.view(V.Turns{}, List.get(&2, B.Cell, B.cells_of(w), i))):
  V.placed_eye(w, V.Midway{}, V.Turns{}, i,
    (%ep : M.Yes(Bool.not(is_gate(_)) || V.placed(V.Midway{}, V.Turns{}, i, w))
    gated_get(List.length(&2, B.Part, parts), i, parts, w, h, Q.in_list(parts, i, B.Gate{kind, set, near}, ep))))

def track_shut(x: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +it: M.Item, +low: U32, +h: M.Yes(Bool.not(S.meets(x)))) -> {B.taken(B.belt_take(x, armored, belt, load, it, low)) == False{} : Bool}:
  match x:
    case M.Into{k, side}:
      H.no_yes({B.taken(B.belt_take(M.Into{k, side}, armored, belt, load, it, low)) == False{} : Bool}, h)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def guard_shut(a: Bool, b: Bool, +c: B.Cell, +h: M.Yes(Bool.not(b))) -> {B.taken(B.guard(a && (False{} || b), c)) == False{} : Bool}:
  match a b:
    case True{} False{}:
      {==}
    case False{} b:
      {==}
    case True{} True{}:
      H.no_yes({True{} == False{} : Bool}, h)


# What is shut never takes anything from a gate.
def shut_no(p: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +g: Maybe<&2, Nat>, +kind: B.Valve, +f: B.From, +it: M.Item, +h: M.Yes(S.shuts(p, dir))) ->
    {B.accepts(fuel, parts, cells, me, p, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}:
  match p cell fuel:
    case p cell 0n:
      {==}
    case None{} cell 1n+n:
      {==}
    case Some{B.Lifter{a, b, c}} cell 1n+n:
      {==}
    case Some{B.Fixed{}} cell 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} None{} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Belt{+z0, +z1, +z2}} 1n+n:
      track_shut(M.meet(0n, dir, q2), q1, False{}, z0, it, z1, h)
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Flips{+z0, +z1, +z2, +z3}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Lift{+z0, +z1, +z2}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Still{}} 1n+n:
      {==}
    case Some{B.Oven{+q0, +q1, +q2, +q3}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Oven{q0, q1, q2, q3}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Hub{+q0}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Hub{q0}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Cross{+q0}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Cross{q0}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} None{} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Belt{+z0, +z1, +z2}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} 1n+n:
      guard_shut(Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n), B.not_ahead(q2, dir), B.stock_add(it, z0, z1, z2, z3, z4, z5, z6, z7), h)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Flips{+z0, +z1, +z2, +z3}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Lift{+z0, +z1, +z2}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Still{}} 1n+n:
      {==}
    case Some{B.Gate{+q0, +q1, +q2}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Gate{q0, q1, q2}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Sink{}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Sink{}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Stack{+q0, +q1, +q2}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Stack{q0, q1, q2}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)

# ---- An item lands in the next block, behind at most two gates ----

def some_rot(m: Maybe<&2, Game.Rot>, d: Game.Rot) -> Game.Rot:
  match m:
    case Some{x}:
      x
    case None{}:
      d

def same_turn(+a: Game.Rot, +d: Game.Rot, +e: {Some{a} == Some{d} : Maybe<&2, Game.Rot>}) -> {a == d : Game.Rot}:
  Equal.cong(Maybe<&2, Game.Rot>, Game.Rot, m => some_rot(m, a), Some{a}, Some{d}, e)

def yes_to(b: Bool, +h: M.Yes(b)) -> {b == True{} : Bool}:
  h

def rot_eq(a: Game.Rot, b: Game.Rot, +h: M.Yes(P.same_rot(a, b))) -> {b == a : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      H.no_yes({Game.North{} == Game.East{} : Game.Rot}, h)
    case Game.East{} Game.West{}:
      H.no_yes({Game.West{} == Game.East{} : Game.Rot}, h)
    case Game.East{} Game.South{}:
      H.no_yes({Game.South{} == Game.East{} : Game.Rot}, h)
    case Game.North{} Game.East{}:
      H.no_yes({Game.East{} == Game.North{} : Game.Rot}, h)
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      H.no_yes({Game.West{} == Game.North{} : Game.Rot}, h)
    case Game.North{} Game.South{}:
      H.no_yes({Game.South{} == Game.North{} : Game.Rot}, h)
    case Game.West{} Game.East{}:
      H.no_yes({Game.East{} == Game.West{} : Game.Rot}, h)
    case Game.West{} Game.North{}:
      H.no_yes({Game.North{} == Game.West{} : Game.Rot}, h)
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      H.no_yes({Game.South{} == Game.West{} : Game.Rot}, h)
    case Game.South{} Game.East{}:
      H.no_yes({Game.East{} == Game.South{} : Game.Rot}, h)
    case Game.South{} Game.North{}:
      H.no_yes({Game.North{} == Game.South{} : Game.Rot}, h)
    case Game.South{} Game.West{}:
      H.no_yes({Game.West{} == Game.South{} : Game.Rot}, h)
    case Game.South{} Game.South{}:
      {==}

def rot_self(a: Game.Rot) -> M.Yes(P.same_rot(a, a)):
  match a:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def not_yes(a: Bool, +h: M.Yes(Bool.not(a))) -> {a == False{} : Bool}:
  match a:
    case True{}:
      H.no_yes({True{} == False{} : Bool}, h)
    case False{}:
      {==}

def asked(+z: Game.Rot, +d: Game.Rot, +a: Bool, +q: {z == d : Game.Rot}, +h: M.Yes(H.imp(P.same_rot(z, d), a))) -> {a == True{} : Bool}:
  H.imp_get(P.same_rot(z, d), a, h, (%q : M.Yes(P.same_rot(z, _))
    rot_self(z)))

def is_turn(m: Maybe<&2, Game.Rot>) -> Bool:
  match m:
    case Some{x}:
      True{}
    case None{}:
      False{}

def no_turn(+d: Game.Rot, +e: {None{} == Some{d} : Maybe<&2, Game.Rot>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, Game.Rot>, Bool, m => is_turn(m), None{}, Some{d}, e))

# The side a gate has to take, when only one of the two can.
def side_under(r: Bool, l: Bool, +dir: Game.Rot, +d: Game.Rot, +a: Bool, +b: Bool, +okf: Bool, +at: Bool, +e: {S.side(r, l, dir) == Some{d} : Maybe<&2, Game.Rot>},
  +na: M.Yes(H.imp(r, Bool.not(a))), +nb: M.Yes(H.imp(l, Bool.not(b))), +ya: M.Yes(H.imp(P.same_rot(B.right(dir), d), a)), +yb: M.Yes(H.imp(P.same_rot(B.left(dir), d), b))) ->
    {B.or_front(B.split(B.left(dir), b, B.right(dir), a, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}:
  match r l:
    case True{} l:
      +q = same_turn(B.left(dir), d, e)
      %Equal.sym(Bool, a, False{}, not_yes(a, na)) : {B.or_front(B.split(B.left(dir), b, B.right(dir), _, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}
      %Equal.sym(Bool, b, True{}, asked(B.left(dir), d, b, q, yb)) : {B.or_front(B.split(B.left(dir), _, B.right(dir), False{}, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}
      Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, B.left(dir), d, q)
    case False{} True{}:
      +q = same_turn(B.right(dir), d, e)
      %Equal.sym(Bool, b, False{}, not_yes(b, nb)) : {B.or_front(B.split(B.left(dir), _, B.right(dir), a, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}
      %Equal.sym(Bool, a, True{}, asked(B.right(dir), d, a, q, ya)) : {B.or_front(B.split(B.left(dir), False{}, B.right(dir), _, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}
      Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, B.right(dir), d, q)
    case False{} False{}:
      Empty.absurd({B.or_front(B.split(B.left(dir), b, B.right(dir), a, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}, no_turn(d, e))

def side_sort(r: Bool, l: Bool, +dir: Game.Rot, +d: Game.Rot, +a: Bool, +b: Bool, +at: Bool, +e: {S.side(r, l, dir) == Some{d} : Maybe<&2, Game.Rot>},
  +na: M.Yes(H.imp(r, Bool.not(a))), +nb: M.Yes(H.imp(l, Bool.not(b))), +ya: M.Yes(H.imp(P.same_rot(B.right(dir), d), a)), +yb: M.Yes(H.imp(P.same_rot(B.left(dir), d), b))) ->
    {B.split(B.right(dir), a, B.left(dir), b, dir, at) == B.Go{d, None{}} : B.Pick}:
  match r l:
    case True{} l:
      +q = same_turn(B.left(dir), d, e)
      %Equal.sym(Bool, a, False{}, not_yes(a, na)) : {B.split(B.right(dir), _, B.left(dir), b, dir, at) == B.Go{d, None{}} : B.Pick}
      %Equal.sym(Bool, b, True{}, asked(B.left(dir), d, b, q, yb)) : {B.split(B.right(dir), False{}, B.left(dir), _, dir, at) == B.Go{d, None{}} : B.Pick}
      Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, B.left(dir), d, q)
    case False{} True{}:
      +q = same_turn(B.right(dir), d, e)
      %Equal.sym(Bool, b, False{}, not_yes(b, nb)) : {B.split(B.right(dir), a, B.left(dir), _, dir, at) == B.Go{d, None{}} : B.Pick}
      %Equal.sym(Bool, a, True{}, asked(B.right(dir), d, a, q, ya)) : {B.split(B.right(dir), _, B.left(dir), False{}, dir, at) == B.Go{d, None{}} : B.Pick}
      Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, B.right(dir), d, q)
    case False{} False{}:
      Empty.absurd({B.split(B.right(dir), a, B.left(dir), b, dir, at) == B.Go{d, None{}} : B.Pick}, no_turn(d, e))

def ahead_go(+dir: Game.Rot, +d: Game.Rot, +e: {Some{dir} == Some{d} : Maybe<&2, Game.Rot>}) -> {B.Go{dir, None{}} == B.Go{d, None{}} : B.Pick}:
  Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, dir, d, same_turn(dir, d, e))

def pick_way(kind: B.Valve, set: Maybe<&2, M.Item>, +parts: +List<B.Part>, +near: B.Four, +dir: Game.Rot, +d: Game.Rot, +it: M.Item, +okf: Bool, +oka: Bool, +okb: Bool, +flips: B.Sides,
  +e: {S.way(kind, set, parts, near, dir) == Some{d} : Maybe<&2, Game.Rot>},
  +na: M.Yes(H.imp(S.shut_at(parts, near, B.right(dir)), Bool.not(oka))), +nb: M.Yes(H.imp(S.shut_at(parts, near, B.left(dir)), Bool.not(okb))),
  +yf: M.Yes(H.imp(P.same_rot(dir, d), okf)), +ya: M.Yes(H.imp(P.same_rot(B.right(dir), d), oka)), +yb: M.Yes(H.imp(P.same_rot(B.left(dir), d), okb))) ->
    {B.plan(kind, B.straight(kind, set, it), dir, okf, oka, okb, flips) == B.Go{d, None{}} : B.Pick}:
  match kind set:
    case B.Over{} +i:
      %Equal.sym(Bool, okf, True{}, asked(dir, d, okf, same_turn(dir, d, e), yf)) : {B.plan(B.Over{}, False{}, dir, _, oka, okb, flips) == B.Go{d, None{}} : B.Pick}
      ahead_go(dir, d, e)
    case B.Invert{} None{}:
      %Equal.sym(Bool, okf, True{}, asked(dir, d, okf, same_turn(dir, d, e), yf)) : {B.plan(B.Invert{}, True{}, dir, _, oka, okb, flips) == B.Go{d, None{}} : B.Pick}
      ahead_go(dir, d, e)
    case B.Under{} +i:
      side_under(S.shut_at(parts, near, B.right(dir)), S.shut_at(parts, near, B.left(dir)), dir, d, oka, okb, okf, B.bit(flips, B.back(dir)), e, na, nb, ya, yb)
    case B.Sort{} None{}:
      side_sort(S.shut_at(parts, near, B.right(dir)), S.shut_at(parts, near, B.left(dir)), dir, d, oka, okb, B.bit(flips, dir), e, na, nb, ya, yb)
    case B.Invert{} Some{+i}:
      Empty.absurd({B.plan(B.Invert{}, B.straight(B.Invert{}, Some{i}, it), dir, okf, oka, okb, flips) == B.Go{d, None{}} : B.Pick}, no_turn(d, e))
    case B.Sort{} Some{+i}:
      Empty.absurd({B.plan(B.Sort{}, B.straight(B.Sort{}, Some{i}, it), dir, okf, oka, okb, flips) == B.Go{d, None{}} : B.Pick}, no_turn(d, e))

def Landed(+fuel: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +to: Maybe<&2, Nat>, +p: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +end: Nat, +w: B.Work) -> Data:
  M.Both(M.Yes(B.accepts(fuel, parts, B.cells_of(w), to, p, cell, dir, f, it)),
    M.Yes(lit(parts, last, List.get(&2, B.Part, parts, end), end, B.hand(fuel, parts, t, to, p, cell, dir, f, it, w))))

def ship_out(it: M.Item, w: B.Work, +r: M.Yes(H.raw(it))) -> M.Yes(W.broken(B.ship(it, w))):
  match it w:
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      Q.or_true(lost)
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      Q.or_true(lost)
    case M.Silicon{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      H.no_yes(M.Yes(W.broken(B.ship(M.Silicon{}, B.Work{cells, done, todo, sold, wrong, lost}))), r)

def not_sink(b: Bool, +c: Bool, +n: M.Yes(Bool.not(b)), +h: M.Yes(b || c)) -> M.Yes(c):
  match b:
    case True{}:
      H.no_yes(M.Yes(c), n)
    case False{}:
      h

# The block that keeps the item, seen from outside.
def stop_at(p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work, +pe: Maybe<&2, B.Part>,
  +o: M.Yes(holder(p)), x: M.Both(M.Yes(B.taken(B.take(p, cell, dir, f, it, False{}))), M.Yes(lit(parts, last, pe, end, B.stored(B.take(p, cell, dir, f, it, B.tock_of(t)), B.asleep(cell), Some{end}, w))))) ->
    M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, p, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, p, cell, dir, f, it, w)))):
  match p:
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      x
    case Some{B.Oven{+q0, +q1, +q2, +q3}}:
      x
    case Some{B.Hub{+q0}}:
      x
    case Some{B.Cross{+q0}}:
      x
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      x
    case Some{B.Gate{+q0, +q1, +q2}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, it, w)))), o)
    case Some{B.Lifter{+q0, +q1, +q2}}:
      x
    case Some{B.Stack{+q0, +q1, +q2}}:
      x
    case Some{B.Sink{}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Sink{}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Sink{}}, cell, dir, f, it, w)))), o)
    case Some{B.Fixed{}}:
      x
    case None{}:
      x

def land_keep(+p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +o: M.Yes(holder(p)), +rs: M.Yes(S.rests(p, dir, f)), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, p, end))), +cf: M.Yes(V.fair(ready(parts, last, p, end), f)),
  +fr: M.Yes(free(parts, last, p, end, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), end) == cell : Maybe<&2, B.Cell>}) ->
    M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, p, cell, dir, f, it)), M.Yes(lit(parts, last, p, end, B.hand(1n+n, parts, t, Some{end}, p, cell, dir, f, it, w)))):
  +a = V.placed(V.Somewhere{}, ready(parts, last, p, end), end, w)
  +b = vacant(List.get(&2, B.Cell, B.cells_of(w), end))
  +ab = not_sink(S.is_sink(p), a && b, M.right(Bool.not(is_gate(p)), Bool.not(S.is_sink(p)), o), fr)
  stop_at(p, n, parts, last, t, end, cell, dir, f, it, w, p, o,
    rest_end(parts, last, p, end, cell, dir, f, it, B.tock_of(t), w, o, rs, r, np, cf, ec, M.left(a, b, ab), (%ec : M.Yes(vacant(_))
      M.right(a, b, ab))))

def land_sink(p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work, +pe: Maybe<&2, B.Part>,
  +o: M.Yes(S.is_sink(p)), +r: M.Yes(H.raw(it))) ->
    M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, p, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, p, cell, dir, f, it, w)))):
  match p:
    case Some{B.Sink{}}:
      ({==}, W.or_left(W.broken(B.ship(it, w)), V.placed(V.Somewhere{}, full(parts, pe, end, count(parts, last, pe)), end, B.ship(it, w)), ship_out(it, w, r)))
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Track{q0, q1, q2, q3, q4}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Track{q0, q1, q2, q3, q4}}, cell, dir, f, it, w)))), o)
    case Some{B.Oven{+q0, +q1, +q2, +q3}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Oven{q0, q1, q2, q3}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Oven{q0, q1, q2, q3}}, cell, dir, f, it, w)))), o)
    case Some{B.Hub{+q0}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Hub{q0}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Hub{q0}}, cell, dir, f, it, w)))), o)
    case Some{B.Cross{+q0}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Cross{q0}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Cross{q0}}, cell, dir, f, it, w)))), o)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Span{q0, q1, q2, q3, q4}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Span{q0, q1, q2, q3, q4}}, cell, dir, f, it, w)))), o)
    case Some{B.Gate{+q0, +q1, +q2}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, it, w)))), o)
    case Some{B.Lifter{+q0, +q1, +q2}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Lifter{q0, q1, q2}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Lifter{q0, q1, q2}}, cell, dir, f, it, w)))), o)
    case Some{B.Stack{+q0, +q1, +q2}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Stack{q0, q1, q2}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Stack{q0, q1, q2}}, cell, dir, f, it, w)))), o)
    case Some{B.Fixed{}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Fixed{}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Fixed{}}, cell, dir, f, it, w)))), o)
    case None{}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, None{}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, None{}, cell, dir, f, it, w)))), o)

def land_stop(sink: Bool, +p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +es: {S.is_sink(p) == sink : Bool}, +g: M.Yes(Bool.not(is_gate(p))), +rs: M.Yes(S.rests(p, dir, f)), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, p, end))), +cf: M.Yes(V.fair(ready(parts, last, p, end), f)),
  +fr: M.Yes(free(parts, last, p, end, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), end) == cell : Maybe<&2, B.Cell>}) ->
    M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, p, cell, dir, f, it)), M.Yes(lit(parts, last, p, end, B.hand(1n+n, parts, t, Some{end}, p, cell, dir, f, it, w)))):
  match sink:
    case True{}:
      land_sink(p, n, parts, last, t, end, cell, dir, f, it, w, p, es, r)
    case False{}:
      land_keep(p, n, parts, last, t, end, cell, dir, f, it, w, M.joined(Bool.not(is_gate(p)), Bool.not(S.is_sink(p)), g, (%Equal.sym(Bool, S.is_sink(p), False{}, es) : M.Yes(Bool.not(_))
        {==})), rs, r, np, cf, fr, ec)

def land_there(+k: Nat, +p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +l: M.Yes(Nat.is_eq(k, end) && S.rests(p, dir, f)), +g: M.Yes(Bool.not(is_gate(p))), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, end), end))),
  +cf: M.Yes(V.fair(ready(parts, last, List.get(&2, B.Part, parts, end), end), f)), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, end), end, w)),
  +ep: {List.get(&2, B.Part, parts, k) == p : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), k) == cell : Maybe<&2, B.Cell>}) -> Landed(1n+n, parts, last, t, Some{k}, p, cell, dir, f, it, end, w):
  +q = M.nat_sound(k, end, M.left(Nat.is_eq(k, end), S.rests(p, dir, f), l))
  %q : Landed(1n+n, parts, last, t, Some{k}, p, cell, dir, f, it, _, w)
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, k), p, ep) : M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{k}, p, cell, dir, f, it)), M.Yes(lit(parts, last, _, k, B.hand(1n+n, parts, t, Some{k}, p, cell, dir, f, it, w))))
  +qs = Equal.sym(Nat, k, end, q)
  land_stop(S.is_sink(p), p, n, parts, last, t, k, cell, dir, f, it, w, {==}, g, M.right(Nat.is_eq(k, end), S.rests(p, dir, f), l), r,
    (%ep : M.Yes(V.clear(parts, ready(parts, last, _, k)))
      %qs : M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, _), _)))
      np),
    (%ep : M.Yes(V.fair(ready(parts, last, _, k), f))
      %qs : M.Yes(V.fair(ready(parts, last, List.get(&2, B.Part, parts, _), _), f))
      cf),
    (%ep : M.Yes(free(parts, last, _, k, w))
      %qs : M.Yes(free(parts, last, List.get(&2, B.Part, parts, _), _, w))
      fr), ec)

# What a gate or sorter asks of the block on one of its sides.
def asks(+n: Nat, +parts: +List<B.Part>, +w: B.Work, +near: B.Four, +x: Game.Rot, +g: B.From, +it: M.Item) -> Bool:
  B.accepts(n, parts, B.cells_of(w), B.pick4(near, x), B.part_at(parts, B.pick4(near, x)), B.cell_at(B.cells_of(w), B.pick4(near, x)), x, g, it)

def shut_asks(+n: Nat, +parts: +List<B.Part>, +w: B.Work, +near: B.Four, +x: Game.Rot, +k: Nat, +kind: B.Valve, +f: B.From, +it: M.Item, +h: M.Yes(S.shut_at(parts, near, x))) -> {asks(n, parts, w, near, x, B.onward(Some{k}, kind, f), it) == False{} : Bool}:
  shut_no(B.part_at(parts, B.pick4(near, x)), B.cell_at(B.cells_of(w), B.pick4(near, x)), n, parts, B.cells_of(w), B.pick4(near, x), x, Some{k}, kind, f, it, h)

def shut_imp(b: Bool, +n: Nat, +parts: +List<B.Part>, +w: B.Work, +near: B.Four, +x: Game.Rot, +k: Nat, +kind: B.Valve, +f: B.From, +it: M.Item, +e: {S.shut_at(parts, near, x) == b : Bool}) ->
    M.Yes(H.imp(b, Bool.not(asks(n, parts, w, near, x, B.onward(Some{k}, kind, f), it)))):
  match b:
    case True{}:
      %Equal.sym(Bool, asks(n, parts, w, near, x, B.onward(Some{k}, kind, f), it), False{}, shut_asks(n, parts, w, near, x, k, kind, f, it, e)) : M.Yes(Bool.not(_))
      {==}
    case False{}:
      {==}

def turn_imp(b: Bool, +z: Game.Rot, +d: Game.Rot, +n: Nat, +parts: +List<B.Part>, +w: B.Work, +near: B.Four, +g: B.From, +it: M.Item, +ok: M.Yes(asks(n, parts, w, near, d, g, it)), +e: {P.same_rot(z, d) == b : Bool}) ->
    M.Yes(H.imp(b, asks(n, parts, w, near, z, g, it))):
  match b:
    case True{}:
      %rot_eq(z, d, e) : M.Yes(asks(n, parts, w, near, _, g, it))
      ok
    case False{}:
      {==}

def turned(+n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +k: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +e: Bool, +no: Bool, +we: Bool, +s: Bool,
  +dir: Game.Rot, +d: Game.Rot, +f: B.From, +it: M.Item, +end: Nat, +w: B.Work, +em: {S.way(kind, set, parts, near, dir) == Some{d} : Maybe<&2, Game.Rot>}, +th: M.Yes(Bool.not(B.third_of(f))),
  x: Landed(n, parts, last, t, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), B.cell_at(B.cells_of(w), B.pick4(near, d)), d, B.onward(Some{k}, kind, f), it, end, w)) ->
    Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, no, we, s}}, dir, f, it, end, w):
  (+ok, +li) = x
  +g = B.onward(Some{k}, kind, f)
  +si = {B.Sides{e, no, we, s} : B.Sides}
  +pk = pick_way(kind, set, parts, near, dir, d, it, asks(n, parts, w, near, dir, g, it), asks(n, parts, w, near, B.right(dir), g, it), asks(n, parts, w, near, B.left(dir), g, it), si, em,
    shut_imp(S.shut_at(parts, near, B.right(dir)), n, parts, w, near, B.right(dir), k, kind, f, it, {==}), shut_imp(S.shut_at(parts, near, B.left(dir)), n, parts, w, near, B.left(dir), k, kind, f, it, {==}),
    turn_imp(P.same_rot(dir, d), dir, d, n, parts, w, near, g, it, ok, {==}), turn_imp(P.same_rot(B.right(dir), d), B.right(dir), d, n, parts, w, near, g, it, ok, {==}), turn_imp(P.same_rot(B.left(dir), d), B.left(dir), d, n, parts, w, near, g, it, ok, {==}))
  +pick = B.plan(kind, B.straight(kind, set, it), dir, asks(n, parts, w, near, dir, g, it), asks(n, parts, w, near, B.right(dir), g, it), asks(n, parts, w, near, B.left(dir), g, it), si)
  %Equal.sym(B.Pick, pick, B.Go{d, None{}}, pk) :
    M.Both(M.Yes(Bool.not(B.third_of(f)) && B.going(_)), M.Yes(lit(parts, last, List.get(&2, B.Part, parts, end), end, B.hand(n, parts, t, B.target(near, _), B.part_at(parts, B.target(near, _)),
      B.cell_at(B.cells_of(B.flip(Some{k}, _, si, w)), B.target(near, _)), B.heading(_, dir), g, it, B.flip(Some{k}, _, si, w)))))
  (M.joined(Bool.not(B.third_of(f)), True{}, th, {==}), li)

def land_turn(m: Maybe<&2, Game.Rot>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +k: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +e: Bool, +no: Bool, +we: Bool, +s: Bool,
  +dir: Game.Rot, +f: B.From, +it: M.Item, +end: Nat, +w: B.Work, +em: {S.way(kind, set, parts, near, dir) == m : Maybe<&2, Game.Rot>}, +th: M.Yes(Bool.not(B.third_of(f))),
  +l: M.Yes(S.turns(m, +d => S.lands(n, parts, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), d, B.onward(Some{k}, kind, f), end))),
  go: @+d:Game.Rot -> M.Yes(S.lands(n, parts, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), d, B.onward(Some{k}, kind, f), end)) ->
    Landed(n, parts, last, t, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), B.cell_at(B.cells_of(w), B.pick4(near, d)), d, B.onward(Some{k}, kind, f), it, end, w)) ->
    Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, no, we, s}}, dir, f, it, end, w):
  match m:
    case None{}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, no, we, s}}, dir, f, it, end, w), M.clash(l))
    case Some{+d}:
      +g = B.onward(Some{k}, kind, f)
      turned(n, parts, last, t, k, kind, set, near, e, no, we, s, dir, d, f, it, end, w, em, th, go(d, l))

# A gate's cell is no other kind of cell.
def no_flips(+c: Maybe<&2, B.Cell>, +k: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +parts: +List<B.Part>, +w: B.Work, +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)),
  +ep: {List.get(&2, B.Part, parts, k) == Some{B.Gate{kind, set, near}} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), k) == c : Maybe<&2, B.Cell>}, +no: {V.view(V.Turns{}, c) == False{} : Bool}) -> Empty:
  M.clash((%no : M.Yes(_)
    %ec : M.Yes(V.view(V.Turns{}, _))
    gate_cell(k, kind, set, near, parts, w, ga, ep)))

# Handing over to a trail's next block works.
def land(fuel: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, to: Maybe<&2, Nat>, p: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +end: Nat, +w: B.Work,
  +l: M.Yes(S.lands(fuel, parts, to, p, dir, f, end)), +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +r: M.Yes(H.raw(it)),
  +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, end), end))), +cf: M.Yes(V.fair(ready(parts, last, List.get(&2, B.Part, parts, end), end), f)),
  +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, end), end, w)), +ep: {B.part_at(parts, to) == p : Maybe<&2, B.Part>}, +ec: {B.cell_at(B.cells_of(w), to) == cell : Maybe<&2, B.Cell>}) -> Landed(fuel, parts, last, t, to, p, cell, dir, f, it, end, w):
  match fuel to p cell:
    case 0n +to +p +cell:
      Empty.absurd(Landed(0n, parts, last, t, to, p, cell, dir, f, it, end, w), M.clash(l))
    case 1n++n None{} +p +cell:
      Empty.absurd(Landed(1n+n, parts, last, t, None{}, p, cell, dir, f, it, end, w), M.clash(l))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Flips{+e, +no, +we, +s}}:
      +th = Bool.not(B.third_of(f))
      +tu = S.turns(S.way(kind, set, parts, near, dir), +d => S.lands(n, parts, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), d, B.onward(Some{k}, kind, f), end))
      land_turn(S.way(kind, set, parts, near, dir), n, parts, last, t, k, kind, set, near, e, no, we, s, dir, f, it, end, w, {==}, M.left(th, tu, l), M.right(th, tu, l),
        +d => +h => land(n, parts, last, t, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), B.cell_at(B.cells_of(w), B.pick4(near, d)), d, B.onward(Some{k}, kind, f), it, end, w, h, ga, r, np,
          V.fair_on(kind, Some{k}, parts, f, ready(parts, last, List.get(&2, B.Part, parts, end), end), set, near, Equal.sym(Maybe<&2, B.Part>, B.part_at(parts, Some{k}), Some{B.Gate{kind, set, near}}, ep), np), fr, {==}, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Belt{+z0, +z1, +z2}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Belt{z0, z1, z2}}, dir, f, it, end, w), no_flips(Some{B.Belt{z0, z1, z2}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Smelt{z0, z1, z2, z3, z4}}, dir, f, it, end, w), no_flips(Some{B.Smelt{z0, z1, z2, z3, z4}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, dir, f, it, end, w), no_flips(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, end, w), no_flips(Some{B.Lanes{z0, z1, z2, z3, z4}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, dir, f, it, end, w), no_flips(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Lift{+z0, +z1, +z2}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Lift{z0, z1, z2}}, dir, f, it, end, w), no_flips(Some{B.Lift{z0, z1, z2}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, end, w), no_flips(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Still{}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Still{}}, dir, f, it, end, w), no_flips(Some{B.Still{}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} None{}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, None{}, dir, f, it, end, w), no_flips(None{}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Track{+q0, +q1, +q2, +q3, +q4}} +cell:
      land_there(k, Some{B.Track{q0, q1, q2, q3, q4}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Oven{+q0, +q1, +q2, +q3}} +cell:
      land_there(k, Some{B.Oven{q0, q1, q2, q3}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Hub{+q0}} +cell:
      land_there(k, Some{B.Hub{q0}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Cross{+q0}} +cell:
      land_there(k, Some{B.Cross{q0}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Span{+q0, +q1, +q2, +q3, +q4}} +cell:
      land_there(k, Some{B.Span{q0, q1, q2, q3, q4}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Lifter{+q0, +q1, +q2}} +cell:
      land_there(k, Some{B.Lifter{q0, q1, q2}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Stack{+q0, +q1, +q2}} +cell:
      land_there(k, Some{B.Stack{q0, q1, q2}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Sink{}} +cell:
      land_there(k, Some{B.Sink{}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Fixed{}} +cell:
      land_there(k, Some{B.Fixed{}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} None{} +cell:
      land_there(k, None{}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)

# ---- What the lead does at its own update ----

def less(k: Nat, +parts: +List<B.Part>, +p: Maybe<&2, B.Part>, +i: Nat, +c: B.Cell) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n+n:
      V.eye(full(parts, p, i, n), Some{c})

# It hands its item to block j, or it is one step nearer to that. (In the very first tick, before the power is on, it may also stay as it is.)
def Stepped(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +warm: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{+c, +v}:
      M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v) || (less(k, parts, p, i, c) || (Bool.not(warm) && V.eye(full(parts, p, i, k), Some{c}))))

def Litm(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, r: B.Moved) -> Data:
  match r:
    case B.Moved{+c, +v}:
      M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))

def step_lit(r: B.Moved, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +warm: Bool, h: Litm(parts, last, j, r)) -> Stepped(parts, last, j, p, i, k, warm, r):
  match r:
    case B.Moved{+c, +v}:
      W.or_left(lit(parts, last, List.get(&2, B.Part, parts, j), j, v), less(k, parts, p, i, c) || (Bool.not(warm) && V.eye(full(parts, p, i, k), Some{c})), h)

def step_less(+c: B.Cell, +v: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +warm: Bool, +h: M.Yes(less(k, parts, p, i, c))) -> Stepped(parts, last, j, p, i, k, warm, B.Moved{c, v}):
  +b = {Bool.not(warm) && V.eye(full(parts, p, i, k), Some{c}) : Bool}
  W.or_right(lit(parts, last, List.get(&2, B.Part, parts, j), j, v), less(k, parts, p, i, c) || b, W.or_left(less(k, parts, p, i, c), b, h))

def step_same(+c: B.Cell, +v: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +h: M.Yes(V.eye(full(parts, p, i, k), Some{c}))) -> Stepped(parts, last, j, p, i, k, False{}, B.Moved{c, v}):
  W.or_right(lit(parts, last, List.get(&2, B.Part, parts, j), j, v), less(k, parts, p, i, c) || V.eye(full(parts, p, i, k), Some{c}), W.or_right(less(k, parts, p, i, c), V.eye(full(parts, p, i, k), Some{c}), h))

# What stays true of block j while the lead goes on with its update.
def fault_lit(r: B.Moved, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +y: V.Eye, h: V.Moved_seen(r, V.Fault{}, y, j)) -> Litm(parts, last, j, r):
  match r:
    case B.Moved{+c, +v}:
      W.or_left(W.broken(v), V.placed(V.Somewhere{}, full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j))), j, v), h)

def sits_lit(r: B.Moved, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, h: V.Moved_seen(r, V.Sits{V.Somewhere{}}, full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j))), j)) -> Litm(parts, last, j, r):
  match r:
    case B.Moved{+c, +v}:
      W.or_right(W.broken(v), V.placed(V.Somewhere{}, full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j))), j, v), h)

def bear_clear(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +k: Nat, +np: M.Yes(V.clear(parts, ready(parts, last, p, j)))) -> M.Yes(V.clear(parts, full(parts, p, j, k))):
  +a = Bool.not(V.overflow(List.get(&2, B.Part, parts, skip_part(p, j))))
  M.joined(a, True{}, M.left(a, V.swift(ready(parts, last, p, j)), np), {==})

def lit_move1(+b: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +v: B.Work, +last: S.Pace, +j: Nat, +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))),
  +h: M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))) -> Litm(parts, last, j, B.move1(b, q, parts, t, ln, v)):
  +y = full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)))
  W.or_else(W.broken(v), V.placed(V.Somewhere{}, y, j, v), Litm(parts, last, j, B.move1(b, q, parts, t, ln, v)), h,
    x => fault_lit(B.move1(b, q, parts, t, ln, v), parts, last, j, y, V.move1_seen(b, q, parts, t, ln, v, V.Fault{}, y, j, bear_clear(parts, last, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)), np), x)),
    x => sits_lit(B.move1(b, q, parts, t, ln, v), parts, last, j, V.move1_seen(b, q, parts, t, ln, v, V.Sits{V.Somewhere{}}, y, j, bear_clear(parts, last, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)), np), x)))

def lit_move2(+b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +v: B.Work, +last: S.Pace, +j: Nat,
  +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +h: M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))) -> Litm(parts, last, j, B.move2(b, q, c, r, speed, lim, parts, t, ln, v)):
  +y = full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)))
  W.or_else(W.broken(v), V.placed(V.Somewhere{}, y, j, v), Litm(parts, last, j, B.move2(b, q, c, r, speed, lim, parts, t, ln, v)), h,
    x => fault_lit(B.move2(b, q, c, r, speed, lim, parts, t, ln, v), parts, last, j, y, V.move2_seen(b, q, c, r, speed, lim, parts, t, ln, v, V.Fault{}, y, j, bear_clear(parts, last, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)), np), x)),
    x => sits_lit(B.move2(b, q, c, r, speed, lim, parts, t, ln, v), parts, last, j, V.move2_seen(b, q, c, r, speed, lim, parts, t, ln, v, V.Sits{V.Somewhere{}}, y, j, bear_clear(parts, last, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)), np), x)))

# Handing to the next block of the trail, for whatever coal or sand.
def give_on(+parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +j: Nat, +w: B.Work, +l: M.Yes(S.lands(3n, parts, to, B.part_at(parts, to), dir, f, j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))),
  +cf: M.Yes(V.fair(ready(parts, last, List.get(&2, B.Part, parts, j), j), f)), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Landed(3n, parts, last, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, j, w):
  land(3n, parts, last, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, j, w, l, ga, r, np, cf, fr, {==}, {==})

def Got(got: Maybe<&2, B.Work>, +parts: +List<B.Part>, +last: S.Pace, +j: Nat) -> Data:
  match got:
    case None{}:
      Empty
    case Some{+v}:
      M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))

def sent_got(ok: Bool, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +j: Nat, +w: B.Work, +h: M.Yes(ok),
  +li: M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, w)))) -> Got(B.sent(ok, parts, t, to, dir, f, it, w), parts, last, j):
  match ok:
    case True{}:
      li
    case False{}:
      M.clash(h)

def give_got(+parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +j: Nat, +w: B.Work, x: Landed(3n, parts, last, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, j, w)) ->
    Got(B.give(parts, t, to, dir, f, it, w), parts, last, j):
  (+a, +b) = x
  sent_got(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it), parts, last, t, to, dir, f, it, j, w, a, b)

# ---- A belt that leads ----

def still_soon(k: Nat, +speed: U32, +p: U32) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n+n:
      W.soon(n, speed, p)

# What becomes of the first item.
def Left(got: Maybe<&2, B.Work>, +k: Nat, +speed: U32, +p1: U32, +parts: +List<B.Part>, +last: S.Pace, +j: Nat) -> Data:
  match got:
    case None{}:
      M.Yes(still_soon(k, speed, p1))
    case Some{+v}:
      M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))

def got_left(got: Maybe<&2, B.Work>, +k: Nat, +speed: U32, +p1: U32, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, g: Got(got, parts, last, j)) -> Left(got, k, speed, p1, parts, last, j):
  match got:
    case None{}:
      Empty.absurd(M.Yes(still_soon(k, speed, p1)), g)
    case Some{+v}:
      g

def not_yet(k: Nat, +speed: U32, +p: U32, +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == False{} : Bool}, +h: M.Yes(W.soon(k, speed, p))) -> M.Yes(still_soon(k, speed, M.lead(p, speed, M.one()))):
  match k:
    case 0n:
      %e : M.Yes(_)
      h
    case 1n++n2:
      %e : M.Yes(_ || W.soon(n2, speed, M.lead(p, speed, M.one())))
      h

def belt_left(end: Bool, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +to: Nat, +rot: Game.Rot, +it: M.Item, +j: Nat, +w: B.Work, +k: Nat, +speed: U32, +p: U32,
  +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == end : Bool}, +h: M.Yes(W.soon(k, speed, p)), x: Landed(3n, parts, last, t, Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), rot, B.supply(i), it, j, w)) ->
    Left(B.exits(end, parts, t, B.Lane{i, Some{to}, rot}, it, w), k, speed, M.lead(p, speed, M.one()), parts, last, j):
  match end:
    case True{}:
      got_left(B.give(parts, t, Some{to}, rot, B.supply(i), it, w), k, speed, M.lead(p, speed, M.one()), parts, last, j, give_got(parts, last, t, Some{to}, rot, B.supply(i), it, j, w, x))
    case False{}:
      not_yet(k, speed, p, e, h)

def belt_part(speed: U32, armored: Bool, rot: Game.Rot, to: Nat) -> Maybe<&2, B.Part>:
  Some{B.Track{speed, armored, rot, Some{to}, False{}}}

def less_one(k: Nat, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +a: M.Item, +p: U32, +low: U32, +h: M.Yes(still_soon(k, speed, p))) -> M.Yes(less(k, parts, belt_part(speed, arm, rot, to), i, B.Belt{M.One{a, p}, low, 0n})):
  match k:
    case 0n:
      h
    case 1n++n:
      h

def less_two(k: Nat, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +low: U32, +h: M.Yes(still_soon(k, speed, p))) ->
    M.Yes(less(k, parts, belt_part(speed, arm, rot, to), i, B.Belt{M.Two{a, p, b, q}, low, 0n})):
  match k:
    case 0n:
      h
    case 1n++n:
      h

def less_three(k: Nat, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +low: U32, +h: M.Yes(still_soon(k, speed, p))) ->
    M.Yes(less(k, parts, belt_part(speed, arm, rot, to), i, B.Belt{M.Three{a, p, b, q, c, r}, low, 0n})):
  match k:
    case 0n:
      h
    case 1n++n:
      h

def one_step(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +k: Nat, +warm: Bool, +g: Left(gone, k, speed, p, parts, last, j)) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.one.go(gone, a, p, w)):
  match gone:
    case Some{+v}:
      step_lit(B.Moved{B.Belt{M.Empty{}, M.one(), 0n}, v}, parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, g)
    case None{}:
      step_less(B.Belt{M.One{a, p}, p, 0n}, w, parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, less_one(k, parts, speed, arm, rot, to, i, a, p, p, g))

def two_step(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +k: Nat, +warm: Bool,
  +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +g: Left(gone, k, speed, p, parts, last, j)) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.two.go(gone, a, p, b, q, speed, M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      step_lit(B.move1(b, M.lead(q, speed, M.one()), parts, t, ln, v), parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, lit_move1(b, M.lead(q, speed, M.one()), parts, t, ln, v, last, j, np, g))
    case None{}:
      +q1 = M.follow(q, p, speed, M.one())
      step_less(B.Belt{M.Two{a, p, b, q1}, M.lower(p, q1), 0n}, w, parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, less_two(k, parts, speed, arm, rot, to, i, a, p, b, q1, M.lower(p, q1), g))

def three_step(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +k: Nat, +warm: Bool,
  +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +g: Left(gone, k, speed, p, parts, last, j)) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.three.go(gone, a, p, b, q, c, r, speed, M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      step_lit(B.move2(b, M.lead(q, speed, M.one()), c, r, speed, M.one(), parts, t, ln, v), parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, lit_move2(b, M.lead(q, speed, M.one()), c, r, speed, M.one(), parts, t, ln, v, last, j, np, g))
    case None{}:
      +q1 = M.follow(q, p, speed, M.one())
      +r1 = M.follow(r, q1, speed, M.one())
      step_less(B.Belt{M.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w, parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, less_three(k, parts, speed, arm, rot, to, i, a, p, b, q1, c, r1, M.lower(M.lower(p, q1), r1), g))

def raw_ok(a: M.Item, +h: M.Yes(H.allow(Q.rawk(), a))) -> M.Yes(H.raw(a)):
  match a:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      h

def belt_step(load: M.Load, +low: U32, +nap: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +k: Nat, +warm: Bool,
  +h: M.Yes(V.nears(load, k, speed)), +rw: M.Yes(H.load_ok(Q.rawk(), load)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.roll(load, nap, speed, M.one(), parts, t, B.Lane{i, Some{to}, rot}, w)):
  match load:
    case M.Empty{}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.roll(M.Empty{}, nap, speed, M.one(), parts, t, B.Lane{i, Some{to}, rot}, w)), h)
    case M.One{+a, +p}:
      +p1 = M.lead(p, speed, M.one())
      one_step(B.leave(p1, parts, t, B.Lane{i, Some{to}, rot}, a, w), a, p1, w, parts, last, j, speed, arm, rot, to, i, k, warm,
        belt_left(U32.is_le(M.one(), p1), parts, last, t, i, to, rot, a, j, w, k, speed, p, {==}, h, give_on(parts, last, t, Some{to}, rot, B.supply(i), a, j, w, l, ga, raw_ok(a, rw), np, {==}, fr)))
    case M.Two{+a, +p, +b, +q}:
      +p1 = M.lead(p, speed, M.one())
      two_step(B.leave(p1, parts, t, B.Lane{i, Some{to}, rot}, a, w), a, p1, b, q, t, B.Lane{i, Some{to}, rot}, w, parts, last, j, speed, arm, rot, to, i, k, warm, np,
        belt_left(U32.is_le(M.one(), p1), parts, last, t, i, to, rot, a, j, w, k, speed, p, {==}, h, give_on(parts, last, t, Some{to}, rot, B.supply(i), a, j, w, l, ga, raw_ok(a, M.left(H.allow(Q.rawk(), a), H.allow(Q.rawk(), b), rw)), np, {==}, fr)))
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +p1 = M.lead(p, speed, M.one())
      three_step(B.leave(p1, parts, t, B.Lane{i, Some{to}, rot}, a, w), a, p1, b, q, c, r, t, B.Lane{i, Some{to}, rot}, w, parts, last, j, speed, arm, rot, to, i, k, warm, np,
        belt_left(U32.is_le(M.one(), p1), parts, last, t, i, to, rot, a, j, w, k, speed, p, {==}, h, give_on(parts, last, t, Some{to}, rot, B.supply(i), a, j, w, l, ga, raw_ok(a, M.left(H.allow(Q.rawk(), a), H.allow(Q.rawk(), b) && H.allow(Q.rawk(), c), rw)), np, {==}, fr)))

# ---- The first neighbour gets the item ----

def lead_item(s: Bool) -> M.Item:
  match s:
    case True{}:
      M.Sand{}
    case False{}:
      M.Coal{}

def lead_raw(s: Bool) -> M.Yes(H.raw(lead_item(s))):
  match s:
    case True{}:
      {==}
    case False{}:
      {==}

def first_is(ok: Bool, s: Bool, c: Bool, a: Bool, b: Bool, +z: Bool, +ho: M.Yes(ok), +sc: M.Yes(s || c), +ha: M.Yes(H.imp(s, a)), +hb: M.Yes(s || b)) ->
    {B.first3(ok && (s && a), ok && (c && b), z) == Some{lead_item(s)} : Maybe<&2, M.Item>}:
  match ok s c a b:
    case False{} s c a b:
      H.no_yes({B.first3(False{}, False{}, z) == Some{lead_item(s)} : Maybe<&2, M.Item>}, ho)
    case True{} True{} c True{} b:
      {==}
    case True{} True{} +c False{} +b:
      H.no_yes({B.first3(False{}, c && b, z) == Some{M.Sand{}} : Maybe<&2, M.Item>}, ha)
    case True{} False{} True{} a True{}:
      {==}
    case True{} False{} True{} a False{}:
      H.no_yes({B.first3(False{}, False{}, z) == Some{M.Coal{}} : Maybe<&2, M.Item>}, hb)
    case True{} False{} False{} a b:
      H.no_yes({B.first3(False{}, False{}, z) == Some{M.Coal{}} : Maybe<&2, M.Item>}, sc)

def lets_in(+parts: +List<B.Part>, +w: B.Work, +f: B.From, +to: Nat, +dir: Game.Rot, +it: M.Item) -> Bool:
  B.accepts(3n, parts, B.cells_of(w), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, it)

def sand_in(s: Bool, +parts: +List<B.Part>, +w: B.Work, +f: B.From, +to: Nat, +dir: Game.Rot, +h: M.Yes(lets_in(parts, w, f, to, dir, lead_item(s)))) -> M.Yes(H.imp(s, lets_in(parts, w, f, to, dir, M.Sand{}))):
  match s:
    case True{}:
      h
    case False{}:
      {==}

def coal_in(s: Bool, +parts: +List<B.Part>, +w: B.Work, +f: B.From, +to: Nat, +dir: Game.Rot, +h: M.Yes(lets_in(parts, w, f, to, dir, lead_item(s)))) -> M.Yes(s || lets_in(parts, w, f, to, dir, M.Coal{})):
  match s:
    case True{}:
      {==}
    case False{}:
      h

def scan_first(+to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +parts: +List<B.Part>, +w: B.Work, +f: B.From, +s: Bool, +c: Bool, +z: Bool, +open: B.Sides, +skip: Maybe<&2, Nat>,
  +ho: M.Yes(B.bit(open, dir) && Bool.not(B.skipped(skip, to))), +sc: M.Yes(s || c), +h: M.Yes(lets_in(parts, w, f, to, dir, lead_item(s)))) ->
    {B.scan(B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), f, B.Offer{s, c, z, open, skip}) == Some{B.Found{0n, to, dir, lead_item(s)}} : Maybe<&2, B.Found>}:
  +ok = B.bit(open, dir) && Bool.not(B.skipped(skip, to))
  +m = B.first3(ok && (s && lets_in(parts, w, f, to, dir, M.Sand{})), ok && (c && lets_in(parts, w, f, to, dir, M.Coal{})), ok && (z && lets_in(parts, w, f, to, dir, M.Silicon{})))
  %Equal.sym(Maybe<&2, M.Item>, m, Some{lead_item(s)}, first_is(ok, s, c, lets_in(parts, w, f, to, dir, M.Sand{}), lets_in(parts, w, f, to, dir, M.Coal{}), ok && (z && lets_in(parts, w, f, to, dir, M.Silicon{})), ho, sc,
    sand_in(s, parts, w, f, to, dir, h), coal_in(s, parts, w, f, to, dir, h))) :
    {B.or_early(B.found(_, B.Way{to, dir}, 0n, u => B.seek(more, 1n, 0n, True{}, parts, B.cells_of(w), f, B.Offer{s, c, z, open, skip})), B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), f, B.Offer{s, c, z, open, skip})
      == Some{B.Found{0n, to, dir, lead_item(s)}} : Maybe<&2, B.Found>}
  {==}

# ---- A router that leads ----

def min_eight(age: Nat, +n: {Nat.is_le(8n, Nat.min(8n, 1n+age)) == False{} : Bool}) -> {Nat.min(8n, 1n+age) == 1n+age : Nat}:
  match age:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n+a:
      Empty.absurd({Nat.min(8n, 8n+a) == 8n+a : Nat}, M.clash(Equal.sym(Bool, True{}, False{}, n)))

def younger(age: Nat, +n: {Nat.is_le(8n, 1n+age) == False{} : Bool}, +h: M.Yes(Nat.is_le(7n, age))) -> Empty:
  match age:
    case 0n:
      M.clash(h)
    case 1n:
      M.clash(h)
    case 2n:
      M.clash(h)
    case 3n:
      M.clash(h)
    case 4n:
      M.clash(h)
    case 5n:
      M.clash(h)
    case 6n:
      M.clash(h)
    case 7n+a:
      M.clash(Equal.trans(Bool, False{}, Nat.is_le(8n, 8n+a), True{}, Equal.sym(Bool, Nat.is_le(8n, 8n+a), False{}, n), h))

def hub_part(to: Nat, dir: Game.Rot, more: +List<B.Way>) -> Maybe<&2, B.Part>:
  Some{B.Hub{B.Way{to, dir} <> more}}

def bit_all(d: Game.Rot) -> M.Yes(B.bit(B.all_sides(), d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def not_skipped(gate: Bool, +from: Nat, +to: Nat, +h: M.Yes(Bool.not(gate && Nat.is_eq(from, to)))) -> M.Yes(Bool.not(B.skipped(B.skip_if(gate, from), to))):
  match gate:
    case True{}:
      h
    case False{}:
      {==}

def or_no(b: Bool, +n: {(b || False{}) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case True{}:
      n
    case False{}:
      {==}

def less_hub(k: Nat, slow: Bool, +parts: +List<B.Part>, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +i: Nat, +it: M.Item, +from: Nat, +gate: Bool, +age: Nat, +silicon: Nat,
  +es: {B.slow(List.get(&2, B.Part, parts, to)) == slow : Bool}, +no: {(Nat.is_le(8n, Nat.min(8n, 1n+age)) || Bool.not(slow)) == False{} : Bool}, +h: M.Yes(Nat.is_le(7n, Nat.add(or_seven(slow, k), age))), +g: M.Yes(Bool.not(gate && Nat.is_eq(from, to)))) ->
    M.Yes(less(k, parts, hub_part(to, dir, more), i, B.Held{Some{it}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon})):
  match k slow:
    case +k False{}:
      Empty.absurd(M.Yes(less(k, parts, hub_part(to, dir, more), i, B.Held{Some{it}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon})), M.clash(Equal.trans(Bool, False{}, Nat.is_le(8n, Nat.min(8n, 1n+age)) || True{}, True{}, Equal.sym(Bool, Nat.is_le(8n, Nat.min(8n, 1n+age)) || True{}, False{}, no), Q.or_true(Nat.is_le(8n, Nat.min(8n, 1n+age))))))
    case 0n True{}:
      +n = {or_no(Nat.is_le(8n, Nat.min(8n, 1n+age)), no) : {Nat.is_le(8n, Nat.min(8n, 1n+age)) == False{} : Bool}}
      Empty.absurd(M.Yes(False{}), younger(age, (%min_eight(age, n) : {Nat.is_le(8n, _) == False{} : Bool}
        n), h))
    case 1n++n2 True{}:
      +n = {or_no(Nat.is_le(8n, Nat.min(8n, 1n+age)), no) : {Nat.is_le(8n, Nat.min(8n, 1n+age)) == False{} : Bool}}
      %Equal.sym(Bool, B.slow(List.get(&2, B.Part, parts, to)), True{}, es) : M.Yes(Bool.not(gate && Nat.is_eq(from, to)) && Nat.is_le(7n, Nat.add(or_seven(_, n2), Nat.min(8n, 1n+age))))
      %Equal.sym(Nat, Nat.min(8n, 1n+age), 1n+age, min_eight(age, n)) : M.Yes(Bool.not(gate && Nat.is_eq(from, to)) && Nat.is_le(7n, Nat.add(n2, _)))
      %Equal.sym(Nat, Nat.add(n2, 1n+age), 1n+Nat.add(n2, age), A.add_succ(n2, age)) : M.Yes(Bool.not(gate && Nat.is_eq(from, to)) && Nat.is_le(7n, _))
      M.joined(Bool.not(gate && Nat.is_eq(from, to)), Nat.is_le(7n, 1n+Nat.add(n2, age)), g, h)

def hub_step(go: Bool, +it: M.Item, +from: Nat, +gate: Bool, +age: Nat, +silicon: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +k: Nat, +warm: Bool,
  +e: {(Nat.is_le(8n, Nat.min(8n, 1n+age)) || Bool.not(B.slow(List.get(&2, B.Part, parts, to)))) == go : Bool}, +h: M.Yes(Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age))), +g: M.Yes(Bool.not(gate && Nat.is_eq(from, to))),
  +li: M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), it, w)))) ->
    Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub_send(go, parts, t, i, it, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon, 0n, to, dir, w)):
  match go:
    case True{}:
      step_lit(B.Moved{B.emptied(it, 1n, 0n, 0n, silicon), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), it, w)}, parts, last, j, hub_part(to, dir, more), i, k, warm, li)
    case False{}:
      step_less(B.Held{Some{it}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon}, w, parts, last, j, hub_part(to, dir, more), i, k, warm,
        less_hub(k, B.slow(List.get(&2, B.Part, parts, to)), parts, to, dir, more, i, it, from, gate, age, silicon, {==}, e, h, g))

def hub_lead(s: Bool, +from: Nat, +gate: Bool, +age: Nat, +silicon: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +k: Nat, +warm: Bool,
  +h: M.Yes(Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age))), +g: M.Yes(Bool.not(gate && Nat.is_eq(from, to))),
  x: Landed(3n, parts, last, t, Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(i), lead_item(s), j, w)) ->
    Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(Some{lead_item(s)}, from, gate, age, 0n, 0n, silicon, parts, t, i, B.Way{to, dir} <> more, w)):
  match s:
    case True{}:
      (+a, +b) = x
      +sk = B.skip_if(gate, from)
      %Equal.sym(Maybe<&2, B.Found>, B.scan(B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), B.plain(i), B.Offer{True{}, False{}, False{}, B.all_sides(), sk}), Some{B.Found{0n, to, dir, M.Sand{}}},
        scan_first(to, dir, more, parts, w, B.plain(i), True{}, False{}, False{}, B.all_sides(), sk, M.joined(B.bit(B.all_sides(), dir), Bool.not(B.skipped(sk, to)), bit_all(dir), not_skipped(gate, from, to, g)), {==}, a)) :
        Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub_go(_, parts, t, i, M.Sand{}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon, w))
      hub_step(Nat.is_le(8n, Nat.min(8n, 1n+age)) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), M.Sand{}, from, gate, age, silicon, parts, last, t, i, j, w, to, dir, more, k, warm, {==}, h, g, b)
    case False{}:
      (+a, +b) = x
      +sk = B.skip_if(gate, from)
      %Equal.sym(Maybe<&2, B.Found>, B.scan(B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), B.plain(i), B.Offer{False{}, True{}, False{}, B.all_sides(), sk}), Some{B.Found{0n, to, dir, M.Coal{}}},
        scan_first(to, dir, more, parts, w, B.plain(i), False{}, True{}, False{}, B.all_sides(), sk, M.joined(B.bit(B.all_sides(), dir), Bool.not(B.skipped(sk, to)), bit_all(dir), not_skipped(gate, from, to, g)), {==}, a)) :
        Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub_go(_, parts, t, i, M.Coal{}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon, w))
      hub_step(Nat.is_le(8n, Nat.min(8n, 1n+age)) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), M.Coal{}, from, gate, age, silicon, parts, last, t, i, j, w, to, dir, more, k, warm, {==}, h, g, b)

def hub_all(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, sand: Nat, coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +k: Nat, +warm: Bool,
  +h: M.Yes(V.unturned(from, gate, sand, coal, to) && (V.held_some(held) && Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age)))), +rw: M.Yes(H.held_ok(Q.rawk(), held)),
  +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(held, from, gate, age, sand, coal, silicon, parts, t, i, B.Way{to, dir} <> more, w)):
  match held sand coal:
    case Some{M.Sand{}} 0n 0n:
      +u = Bool.not(gate && Nat.is_eq(from, to))
      +v = Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age))
      hub_lead(True{}, from, gate, age, silicon, parts, last, t, i, j, w, to, dir, more, k, warm, M.right(u, v, h), M.left(u, v, h),
        give_on(parts, last, t, Some{to}, dir, B.plain(i), M.Sand{}, j, w, l, ga, {==}, np, {==}, fr))
    case Some{M.Coal{}} 0n 0n:
      +u = Bool.not(gate && Nat.is_eq(from, to))
      +v = Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age))
      hub_lead(False{}, from, gate, age, silicon, parts, last, t, i, j, w, to, dir, more, k, warm, M.right(u, v, h), M.left(u, v, h),
        give_on(parts, last, t, Some{to}, dir, B.plain(i), M.Coal{}, j, w, l, ga, {==}, np, {==}, fr))
    case Some{M.Silicon{}} 0n 0n:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(Some{M.Silicon{}}, from, gate, age, 0n, 0n, silicon, parts, t, i, B.Way{to, dir} <> more, w)), rw)
    case None{} 0n 0n:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(None{}, from, gate, age, 0n, 0n, silicon, parts, t, i, B.Way{to, dir} <> more, w)), M.right(V.unturned(from, gate, 0n, 0n, to), False{}, h))
    case +held 1n++a +c:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(held, from, gate, age, 1n+a, c, silicon, parts, t, i, B.Way{to, dir} <> more, w)), h)
    case +held 0n 1n++c:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(held, from, gate, age, 0n, 1n+c, silicon, parts, t, i, B.Way{to, dir} <> more, w)), h)

# ---- A phase conveyor that leads ----

def span_part(to: Nat, dir: Game.Rot, open: B.Sides, near: +List<B.Way>) -> Maybe<&2, B.Part>:
  Some{B.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near}}

def Raws(tk: B.Taken) -> Data:
  match tk:
    case B.Taken{None{}, a, b, c, d}:
      Empty
    case B.Taken{Some{+it}, a, b, c, d}:
      M.Yes(H.raw(it))

def take_raw(take: M.Item, sand: Nat, coal: Nat, silicon: Nat, +h: M.Yes(V.loaded(sand, coal)), +z: M.Yes(H.imp(H.some(silicon), False{}))) -> Raws(B.take3(take, sand, coal, silicon)):
  match take sand coal silicon:
    case M.Sand{} 1n+a b 0n:
      {==}
    case M.Sand{} 0n 1n+b 0n:
      {==}
    case M.Coal{} a 1n+b 0n:
      {==}
    case M.Coal{} 1n+a 0n 0n:
      {==}
    case M.Silicon{} 1n+a b 0n:
      {==}
    case M.Silicon{} 0n 1n+b 0n:
      {==}
    case +it 0n 0n 0n:
      H.no_yes(Raws(B.take3(it, 0n, 0n, 0n)), h)
    case +it +a +b 1n++c:
      H.no_yes(Raws(B.take3(it, a, b, 1n+c)), z)

def back_lit(got: Maybe<&2, B.Work>, +it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, g: Got(got, parts, last, j)) ->
    Litm(parts, last, j, B.phase_back(got, it, sand, coal, silicon, take, turn, count, w)):
  match got:
    case None{}:
      Empty.absurd(Litm(parts, last, j, B.phase_back(None{}, it, sand, coal, silicon, take, turn, count, w)), g)
    case Some{+v}:
      g

def sent_lit(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +r: Raws(tk), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.linked(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Litm(parts, last, j, B.phase_sent(tk, count, turn, parts, t, i, to, dir, w)):
  match tk:
    case B.Taken{None{}, +a, +b, +c, +d}:
      Empty.absurd(Litm(parts, last, j, B.phase_sent(B.Taken{None{}, a, b, c, d}, count, turn, parts, t, i, to, dir, w)), r)
    case B.Taken{Some{+it}, +a, +b, +c, +d}:
      back_lit(B.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, a, b, c, d, turn, count, w, parts, last, j,
        give_got(parts, last, t, Some{to}, dir, B.linked(i), it, j, w, give_on(parts, last, t, Some{to}, dir, B.linked(i), it, j, w, l, ga, r, np, {==}, fr)))

def counted(k: Nat, +c: Nat) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n+n:
      Nat.is_le(2n, Nat.add(n, Nat.add(c, 1n)))

# One more visit counted.
def one_on(k: Nat, +c: Nat, +n: {Nat.is_le(2n, c) == False{} : Bool}, +h: M.Yes(Nat.is_le(2n, Nat.add(k, c)))) -> M.Yes(counted(k, c)):
  match k:
    case 0n:
      %n : M.Yes(_)
      h
    case 1n++n2:
      %Equal.sym(Nat, Nat.add(n2, Nat.add(c, 1n)), 1n+Nat.add(n2, c), Equal.trans(Nat, Nat.add(n2, Nat.add(c, 1n)), Nat.add(n2, 1n+c), 1n+Nat.add(n2, c), Equal.cong(Nat, Nat, z => Nat.add(n2, z), Nat.add(c, 1n), 1n+c, A.add_comm(c, 1n)), A.add_succ(n2, c))) : M.Yes(Nat.is_le(2n, _))
      h

def less_span(k: Nat, +parts: +List<B.Part>, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +i: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +c: Nat, +ld: M.Yes(V.loaded(sand, coal)), +h: M.Yes(counted(k, c))) ->
    M.Yes(less(k, parts, span_part(to, dir, open, near), i, B.Stock{sand, coal, silicon, take, 0n, Nil{}, c, True{}})):
  match k:
    case 0n:
      h
    case 1n++n:
      M.joined(V.loaded(sand, coal), Nat.is_le(2n, Nat.add(n, Nat.add(c, 1n))), ld, h)

def one_more(+k: Nat, +c: Nat, had: Bool, +h: M.Yes(Nat.is_le(2n, Nat.add(k, Nat.add(c, M.ones(had)))))) -> M.Yes(Nat.is_le(2n, Nat.add(k, Nat.add(Nat.add(c, 0n), 1n)))):
  match had:
    case True{}:
      %Equal.sym(Nat, Nat.add(c, 0n), c, A.add_zero(c)) : M.Yes(Nat.is_le(2n, Nat.add(k, Nat.add(_, 1n))))
      h
    case False{}:
      %A.add_assoc(k, Nat.add(c, 0n), 1n) : M.Yes(Nat.is_le(2n, _))
      A.le_trans(2n, Nat.add(k, Nat.add(c, 0n)), Nat.add(Nat.add(k, Nat.add(c, 0n)), 1n), h, A.le_add_r(Nat.add(k, Nat.add(c, 0n)), 1n))

# After this visit's count: whether it sends, and if not, how it stands.
def phase_step(now: Bool, warm: Bool, +had: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +k: Nat,
  +e: {Nat.is_le(2n, Nat.add(count, M.ones(warm && had))) == now : Bool}, +ld: M.Yes(V.loaded(sand, coal)), +h: M.Yes(Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had))))), +z: M.Yes(H.imp(H.some(silicon), False{})),
  +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.linked(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, span_part(to, dir, open, near), i, k, warm, B.phase_go(now, Nat.add(count, M.ones(warm && had)), take, sand, coal, silicon, 0n, parts, t, i, to, dir, w)):
  match now warm:
    case True{} +warm:
      +r = B.phase_sent(B.take3(take, sand, coal, silicon), Nat.sub(Nat.add(count, M.ones(warm && had)), 2n), 0n, parts, t, i, to, dir, w)
      step_lit(r, parts, last, j, span_part(to, dir, open, near), i, k, warm, sent_lit(B.take3(take, sand, coal, silicon), Nat.sub(Nat.add(count, M.ones(warm && had)), 2n), 0n, parts, last, t, i, j, w, to, dir, take_raw(take, sand, coal, silicon, ld, z), l, ga, np, fr))
    case False{} True{}:
      +c = Nat.add(count, M.ones(had))
      step_less(B.Stock{sand, coal, silicon, take, 0n, Nil{}, c, True{}}, w, parts, last, j, span_part(to, dir, open, near), i, k, True{}, less_span(k, parts, to, dir, open, near, i, sand, coal, silicon, take, c, ld, one_on(k, c, e, h)))
    case False{} False{}:
      +c = Nat.add(count, 0n)
      step_same(B.Stock{sand, coal, silicon, take, 0n, Nil{}, c, True{}}, w, parts, last, j, span_part(to, dir, open, near), i, k,
        M.joined(V.loaded(sand, coal), Nat.is_le(2n, Nat.add(k, Nat.add(c, 1n))), ld, one_more(k, count, had, h)))

# ---- The end of a bridge or phase conveyor that leads ----

def end_part(phase: Bool, powered: Bool, open: B.Sides, to: Nat, dir: Game.Rot, more: +List<B.Way>) -> Maybe<&2, B.Part>:
  Some{B.Span{phase, powered, None{}, open, B.Way{to, dir} <> more}}

def loaded_has(a: Nat, b: Nat, +h: M.Yes(V.loaded(a, b))) -> M.Yes(B.has(a) || B.has(b)):
  match a b:
    case 1n+a b:
      {==}
    case 0n 1n+b:
      {==}
    case 0n 0n:
      h

def end_step(+phase: Bool, +powered: Bool, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work,
  +to: Nat, +dir: Game.Rot, +open: B.Sides, +more: +List<B.Way>, +k: Nat, +warm: Bool, +ld: M.Yes(V.loaded(sand, coal)), +op: M.Yes(B.bit(open, dir)),
  x: Landed(3n, parts, last, t, Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(i), lead_item(B.has(sand)), j, w)) ->
    Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, warm, B.hand_out(sand, coal, silicon, take, 0n, buffer, count, parts, t, i, open, B.Way{to, dir} <> more, w)):
  (+a, +b) = x
  +s = B.has(sand)
  +o = {B.Offer{s, B.has(coal), B.has(silicon), open, None{}} : B.Offer}
  %Equal.sym(Maybe<&2, B.Found>, B.scan(B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), B.plain(i), o), Some{B.Found{0n, to, dir, lead_item(s)}},
    scan_first(to, dir, more, parts, w, B.plain(i), s, B.has(coal), B.has(silicon), open, None{}, M.joined(B.bit(open, dir), True{}, op, {==}), loaded_has(sand, coal, ld), a)) :
    Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, warm, B.out_go(B.emit(_, parts, t, B.plain(i), w), sand, coal, silicon, take, 0n, buffer, count, w))
  step_lit(B.Moved{B.stock_less(lead_item(s), sand, coal, silicon, take, 1n, buffer, count), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), lead_item(s), w)},
    parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, warm, b)

# ---- Any block that leads ----

def lead_belt(c: B.Cell, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, belt_part(speed, arm, rot, to), i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, B.Track{speed, arm, rot, Some{to}, False{}}, Q.rawm(), c)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), c, parts, t, i, w)):
  match c:
    case B.Belt{+load, +low, +nap}:
      belt_step(load, low, nap, parts, last, t, i, j, w, speed, arm, rot, to, k, B.warm_of(t), M.right(Nat.is_eq(nap, 0n), V.nears(load, k, speed), h), cl, l, ga, np, fr)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w)), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w)), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Flips{z0, z1, z2, z3}, parts, t, i, w)), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Lift{z0, z1, z2}, parts, t, i, w)), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), h)
    case B.Still{}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Still{}, parts, t, i, w)), h)

def lead_hub(c: B.Cell, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, hub_part(to, dir, more), i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, B.Hub{B.Way{to, dir} <> more}, Q.rawm(), c)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), c, parts, t, i, w)):
  match c:
    case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
      hub_all(held, from, gate, age, sand, coal, silicon, parts, last, t, i, j, w, to, dir, more, k, B.warm_of(t), h, cl, l, ga, np, fr)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Belt{z0, z1, z2}, parts, t, i, w)), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w)), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Flips{z0, z1, z2, z3}, parts, t, i, w)), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Lift{z0, z1, z2}, parts, t, i, w)), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), h)
    case B.Still{}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Still{}, parts, t, i, w)), h)

def no_sil(+coal: Nat, +sand: Nat, +silicon: Nat, +h: M.Yes(H.store_ok(Q.rawk(), coal, sand, silicon))) -> M.Yes(H.imp(H.some(silicon), False{})):
  +a = H.imp(H.some(coal), True{})
  +b = H.imp(H.some(sand), True{})
  +c = H.imp(H.some(silicon), False{})
  M.right(b, c, M.right(a, b && c, h))

def lead_span(c: B.Cell, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, span_part(to, dir, open, near), i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, B.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near}, Q.rawm(), c)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.linked(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), c, parts, t, i, w)):
  match c:
    case B.Stock{+sand, +coal, +silicon, +take, 0n, +buffer, +count, +had}:
      +a = V.loaded(sand, coal)
      +b = Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had))))
      phase_step(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && had))), B.warm_of(t), had, count, take, sand, coal, silicon, parts, last, t, i, j, w, to, dir, open, near, k, {==}, M.left(a, b, h), M.right(a, b, h), no_sil(coal, sand, silicon, M.left(H.store_ok(Q.rawk(), coal, sand, silicon), H.queue_ok(Q.rawk(), buffer), cl)), l, ga, np, fr)
    case B.Stock{+sand, +coal, +silicon, +take, 1n++turn, +buffer, +count, +had}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Stock{sand, coal, silicon, take, 1n+turn, buffer, count, had}, parts, t, i, w)), h)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Belt{z0, z1, z2}, parts, t, i, w)), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w)), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Flips{z0, z1, z2, z3}, parts, t, i, w)), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Lift{z0, z1, z2}, parts, t, i, w)), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), h)
    case B.Still{}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Still{}, parts, t, i, w)), h)

def lead_end(c: B.Cell, +phase: Bool, +powered: Bool, +to: Nat, +dir: Game.Rot, +open: B.Sides, +more: +List<B.Way>, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, end_part(phase, powered, open, to, dir, more), i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, B.Span{phase, powered, None{}, open, B.Way{to, dir} <> more}, Q.rawm(), c)), +op: M.Yes(B.bit(open, dir)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), c, parts, t, i, w)):
  match c:
    case B.Stock{+sand, +coal, +silicon, +take, 0n, +buffer, +count, +had}:
      end_step(phase, powered, sand, coal, silicon, take, buffer, count, parts, last, t, i, j, w, to, dir, open, more, k, B.warm_of(t), M.left(V.loaded(sand, coal), Nat.is_le(2n, Nat.add(7n, Nat.add(count, M.ones(had)))), h), op,
        give_on(parts, last, t, Some{to}, dir, B.plain(i), lead_item(B.has(sand)), j, w, l, ga, lead_raw(B.has(sand)), np, {==}, fr))
    case B.Stock{+sand, +coal, +silicon, +take, 1n++turn, +buffer, +count, +had}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Stock{sand, coal, silicon, take, 1n+turn, buffer, count, had}, parts, t, i, w)), h)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Belt{z0, z1, z2}, parts, t, i, w)), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w)), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Flips{z0, z1, z2, z3}, parts, t, i, w)), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Lift{z0, z1, z2}, parts, t, i, w)), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), h)
    case B.Still{}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Still{}, parts, t, i, w)), h)

def lead_step(p: B.Part, +far: Nat, +c: B.Cell, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat, +ro: M.Yes(S.hands(far, parts, Some{p}, i, j)),
  +h: M.Yes(V.eye(full(parts, Some{p}, i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, p, Q.rawm(), c)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, Some{p}, i, k, B.warm_of(t), B.update(Some{p}, c, parts, t, i, w)):
  match p:
    case B.Track{+speed, +arm, +rot, Some{+to}, False{}}:
      lead_belt(c, speed, arm, rot, to, parts, last, t, i, j, w, k, h, cl, M.right(S.quick(S.soonest(far, 0n, speed), speed), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j), ro), ga, np, fr)
    case B.Hub{Con{B.Way{+to, +dir}, +more}}:
      lead_hub(c, to, dir, more, parts, last, t, i, j, w, k, h, cl, M.right(Bool.not(S.is_over(List.get(&2, B.Part, parts, to))), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro), ga, np, fr)
    case B.Span{True{}, True{}, Some{B.Way{+to, +dir}}, +open, +near}:
      lead_span(c, to, dir, open, near, parts, last, t, i, j, w, k, h, cl, ro, ga, np, fr)
    case B.Span{+phase, +powered, None{}, +open, Con{B.Way{+to, +dir}, +more}}:
      lead_end(c, phase, powered, to, dir, open, more, parts, last, t, i, j, w, k, h, cl, M.left(B.bit(open, dir), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro),
        M.right(B.bit(open, dir), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro), ga, np, fr)
    case B.Track{+speed, +arm, +rot, None{}, +al}:
      H.no_yes(Stepped(parts, last, j, Some{B.Track{speed, arm, rot, None{}, al}}, i, k, B.warm_of(t), B.update(Some{B.Track{speed, arm, rot, None{}, al}}, c, parts, t, i, w)), ro)
    case B.Track{+speed, +arm, +rot, Some{+to}, True{}}:
      H.no_yes(Stepped(parts, last, j, Some{B.Track{speed, arm, rot, Some{to}, True{}}}, i, k, B.warm_of(t), B.update(Some{B.Track{speed, arm, rot, Some{to}, True{}}}, c, parts, t, i, w)), ro)
    case B.Hub{Nil{}}:
      H.no_yes(Stepped(parts, last, j, Some{B.Hub{Nil{}}}, i, k, B.warm_of(t), B.update(Some{B.Hub{Nil{}}}, c, parts, t, i, w)), ro)
    case B.Span{True{}, False{}, Some{+way}, +open, +near}:
      H.no_yes(Stepped(parts, last, j, Some{B.Span{True{}, False{}, Some{way}, open, near}}, i, k, B.warm_of(t), B.update(Some{B.Span{True{}, False{}, Some{way}, open, near}}, c, parts, t, i, w)), ro)
    case B.Span{False{}, +powered, Some{+way}, +open, +near}:
      H.no_yes(Stepped(parts, last, j, Some{B.Span{False{}, powered, Some{way}, open, near}}, i, k, B.warm_of(t), B.update(Some{B.Span{False{}, powered, Some{way}, open, near}}, c, parts, t, i, w)), ro)
    case B.Span{+phase, +powered, None{}, +open, Nil{}}:
      H.no_yes(Stepped(parts, last, j, Some{B.Span{phase, powered, None{}, open, Nil{}}}, i, k, B.warm_of(t), B.update(Some{B.Span{phase, powered, None{}, open, Nil{}}}, c, parts, t, i, w)), ro)
    case B.Oven{+q0, +q1, +q2, +q3}:
      H.no_yes(Stepped(parts, last, j, Some{B.Oven{q0, q1, q2, q3}}, i, k, B.warm_of(t), B.update(Some{B.Oven{q0, q1, q2, q3}}, c, parts, t, i, w)), ro)
    case B.Cross{+q0}:
      H.no_yes(Stepped(parts, last, j, Some{B.Cross{q0}}, i, k, B.warm_of(t), B.update(Some{B.Cross{q0}}, c, parts, t, i, w)), ro)
    case B.Gate{+q0, +q1, +q2}:
      H.no_yes(Stepped(parts, last, j, Some{B.Gate{q0, q1, q2}}, i, k, B.warm_of(t), B.update(Some{B.Gate{q0, q1, q2}}, c, parts, t, i, w)), ro)
    case B.Lifter{+q0, +q1, +q2}:
      H.no_yes(Stepped(parts, last, j, Some{B.Lifter{q0, q1, q2}}, i, k, B.warm_of(t), B.update(Some{B.Lifter{q0, q1, q2}}, c, parts, t, i, w)), ro)
    case B.Stack{+q0, +q1, +q2}:
      H.no_yes(Stepped(parts, last, j, Some{B.Stack{q0, q1, q2}}, i, k, B.warm_of(t), B.update(Some{B.Stack{q0, q1, q2}}, c, parts, t, i, w)), ro)
    case B.Sink{}:
      H.no_yes(Stepped(parts, last, j, Some{B.Sink{}}, i, k, B.warm_of(t), B.update(Some{B.Sink{}}, c, parts, t, i, w)), ro)
    case B.Fixed{}:
      H.no_yes(Stepped(parts, last, j, Some{B.Fixed{}}, i, k, B.warm_of(t), B.update(Some{B.Fixed{}}, c, parts, t, i, w)), ro)

# ---- A block of the trail that holds nothing ----

# Its own update changes nothing but its own cell, and it stays ready.
def Idle(r: B.Moved, +w: B.Work, +y: V.Eye) -> Data:
  match r:
    case B.Moved{+c, +v}:
      M.Both(M.Yes(V.eye(y, Some{c})), {v == w : B.Work})

# No linked bridge, whose items take their time.
def plain_part(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Span{False{}, powered, Some{way}, open, near}}:
      False{}
    case o:
      True{}

def none3(ok: Bool, +a: Bool, +b: Bool, +c: Bool) -> {B.first3(ok && (False{} && a), ok && (False{} && b), ok && (False{} && c)) == None{} : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def nothing() -> B.Offer:
  B.Offer{False{}, False{}, False{}, B.all_sides(), None{}}

def none_due(now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides, way: B.Way) -> {B.due(now, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}, way) == None{} : Maybe<&2, M.Item>}:
  match now way:
    case True{} B.Way{+to, +dir}:
      +p = List.get(&2, B.Part, parts, to)
      +c = List.get(&2, B.Cell, cells, to)
      none3(B.bit(open, dir) && True{}, B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Sand{}), B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Coal{}), B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Silicon{}))
    case False{} way:
      {==}

def none_seek(ways: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides) ->
    {B.seek(ways, n, turn, late, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}) == None{} : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
      %Equal.sym(Maybe<&2, M.Item>, B.due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, o, way), None{}, none_due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, open, way)) :
        {B.found(_, way, n, u => B.seek(r, 1n+n, turn, late, parts, cells, f, o)) == None{} : Maybe<&2, B.Found>}
      none_seek(r, 1n+n, turn, late, parts, cells, f, open)

def none_scan(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides) -> {B.scan(ways, turn, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}) == None{} : Maybe<&2, B.Found>}:
  +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways, 0n, turn, True{}, parts, cells, f, o), None{}, none_seek(ways, 0n, turn, True{}, parts, cells, f, open)) : {B.or_early(_, ways, turn, parts, cells, f, o) == None{} : Maybe<&2, B.Found>}
  none_seek(ways, 0n, turn, False{}, parts, cells, f, open)

def idle_phase(now: Bool, take: M.Item, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +h: M.Yes(Nat.is_eq(turn, 0n))) ->
    Idle(B.phase_go(now, count, take, 0n, 0n, 0n, turn, parts, t, i, to, dir, w), w, V.Unused{1n, k, speed, skip}):
  match now take:
    case False{} +take:
      (h, {==})
    case True{} M.Sand{}:
      (h, {==})
    case True{} M.Coal{}:
      (h, {==})
    case True{} M.Silicon{}:
      (h, {==})

def idle_belt(c: B.Cell, +q0: U32, +q1: Bool, +q2: Game.Rot, +q3: Maybe<&2, Nat>, +q4: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{0n, k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, c, parts, t, i, w), w, V.Unused{0n, k, speed, skip}):
  match c:
    case B.Belt{M.Empty{}, +low, +nap}:
      ({==}, {==})
    case B.Belt{M.One{+a, +x}, +low, +nap}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Belt{M.One{a, x}, low, nap}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), va)
    case B.Belt{M.Two{+a, +x, +b, +z}, +low, +nap}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Belt{M.Two{a, x, b, z}, low, nap}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), va)
    case B.Belt{M.Three{+a, +x, +b, +z, +e, +r}, +low, +nap}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Belt{M.Three{a, x, b, z, e, r}, low, nap}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), va)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Lift{z0, z1, z2}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Still{}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Still{}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)

def idle_hub(c: B.Cell, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{2n, k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{B.Hub{near}}, c, parts, t, i, w), w, V.Unused{2n, k, speed, skip}):
  match c:
    case B.Held{None{}, +from, +gate, +age, +sand, +coal, +silicon}:
      (h, {==})
    case B.Held{Some{+x}, +from, +gate, +age, +sand, +coal, +silicon}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Held{Some{x}, from, gate, age, sand, coal, silicon}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), va)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Belt{z0, z1, z2}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Lift{z0, z1, z2}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Still{}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Still{}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)

def idle_span(c: B.Cell, +powered: Bool, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{1n, k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, c, parts, t, i, w), w, V.Unused{1n, k, speed, skip}):
  match c:
    case B.Stock{0n, 0n, 0n, +take, +turn, +buffer, +count, +had}:
      +n = Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))
      idle_phase(Nat.is_le(2n, n), take, n, turn, parts, t, i, to, dir, w, k, speed, skip, h)
    case B.Stock{1n++a, +b, +e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Stock{1n+a, b, e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Stock{0n, 1n++b, +e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Stock{0n, 1n+b, e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Stock{0n, 0n, 1n++e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Stock{0n, 0n, 1n+e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Belt{z0, z1, z2}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Lift{z0, z1, z2}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Still{}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Still{}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)

def idle_end(c: B.Cell, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{1n, k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, c, parts, t, i, w), w, V.Unused{1n, k, speed, skip}):
  match c:
    case B.Stock{0n, 0n, 0n, +take, +turn, +buffer, +count, +had}:
      +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
      %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(w), B.plain(i), o), None{}, none_scan(near, turn, parts, B.cells_of(w), B.plain(i), open)) :
        Idle(B.out_go(B.emit(_, parts, t, B.plain(i), w), 0n, 0n, 0n, take, turn, buffer, count, w), w, V.Unused{1n, k, speed, skip})
      (h, {==})
    case B.Stock{1n++a, +b, +e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Stock{1n+a, b, e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Stock{0n, 1n++b, +e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Stock{0n, 1n+b, e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Stock{0n, 0n, 1n++e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Stock{0n, 0n, 1n+e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Belt{z0, z1, z2}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Lift{z0, z1, z2}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Still{}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Still{}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)

def odd_kind(c: B.Cell, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{3n, k, speed, skip}, Some{c}))) -> Empty:
  match c:
    case B.Belt{+z0, +z1, +z2}:
      M.clash(h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      M.clash(va)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      M.clash(h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      M.clash(va)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      M.clash(h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      M.clash(va)
    case B.Lift{+z0, +z1, +z2}:
      M.clash(va)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      M.clash(va)
    case B.Still{}:
      M.clash(va)

def idle_step(p: B.Part, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +pl: M.Yes(plain_part(Some{p})), +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{kind_part(Some{p}), k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{p}, c, parts, t, i, w), w, V.Unused{kind_part(Some{p}), k, speed, skip}):
  match p:
    case B.Track{+q0, +q1, +q2, +q3, +q4}:
      idle_belt(c, q0, q1, q2, q3, q4, parts, t, i, w, k, speed, skip, va, h)
    case B.Hub{+near}:
      idle_hub(c, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{True{}, +powered, Some{B.Way{+to, +dir}}, +open, +near}:
      idle_span(c, powered, to, dir, open, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{+phase, +powered, None{}, +open, +near}:
      idle_end(c, phase, powered, open, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{False{}, +powered, Some{+way}, +open, +near}:
      H.no_yes(Idle(B.update(Some{B.Span{False{}, powered, Some{way}, open, near}}, c, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), pl)
    case B.Oven{+q0, +q1, +q2, +q3}:
      Empty.absurd(Idle(B.update(Some{B.Oven{q0, q1, q2, q3}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Cross{+q0}:
      Empty.absurd(Idle(B.update(Some{B.Cross{q0}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Gate{+q0, +q1, +q2}:
      Empty.absurd(Idle(B.update(Some{B.Gate{q0, q1, q2}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Lifter{+q0, +q1, +q2}:
      Empty.absurd(Idle(B.update(Some{B.Lifter{q0, q1, q2}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Stack{+q0, +q1, +q2}:
      Empty.absurd(Idle(B.update(Some{B.Stack{q0, q1, q2}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Sink{}:
      Empty.absurd(Idle(B.update(Some{B.Sink{}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Fixed{}:
      Empty.absurd(Idle(B.update(Some{B.Fixed{}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
