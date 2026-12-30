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
OTHERS
