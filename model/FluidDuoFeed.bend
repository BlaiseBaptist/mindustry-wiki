import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidFeed.bend as Fd
import ./FluidSums.bend as F
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# The feed of FluidDuo: what waits rides onto the titanium belt while there is room.
# Written by explore/fluids/proof/pre.py from duofeed.src, which duofeed.py writes.


# What the feed gets done: an item more on the belt, or nothing.
def Fed(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +r: P.Ride, +low: U32, +n4: Nat, +todo: +List<Nat>) -> Type:
  ({G.give(Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)) == Some{Du.work(z, a, b, p, q, P.belt1(Fd.more(r), Fd.low_at(r, low), 0n), n5, [], M.wake(Nat.is_eq(P.nap1(r, n4), 60n), 4n, todo))} : Maybe<&2, G.Work>} & Fd.Free(r)) | ({G.give(Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)) == None{} : Maybe<&2, G.Work>} & Fd.Shut(r, low))

def feed1(c: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +x: U32, +low: U32, +n4: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low) == c : Bool}) -> Fed(z, ws, vs, t, a, b, p, q, n5, P.R1{x}, low, n4, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Fd.load_of(P.R1{x}), 0n, 0, low)), Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(P.R1{x}, low, n4), n5, [], todo)) == None{} : Maybe<&2, G.Work>}
        {==}), ec)}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Fd.load_of(P.R1{x}), 0n, 0, low)), Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(P.R1{x}, low, n4), n5, [], todo)) == Some{Du.work(z, a, b, p, q, P.belt1(Fd.more(P.R1{x}), Fd.low_at(P.R1{x}, low), 0n), n5, [], M.wake(Nat.is_eq(P.nap1(P.R1{x}, n4), 60n), 4n, todo))} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, Fd.load_of(P.R1{x}), 0n, 0, low), Nat.is_eq(P.nap1(P.R1{x}, n4), 60n), Some{4n}, Du.work(z, a, b, p, q, P.belt1(P.R1{x}, low, n4), n5, [], todo))} == Some{Du.work(z, a, b, p, q, P.belt1(Fd.more(P.R1{x}), Fd.low_at(P.R1{x}, low), 0n), n5, [], M.wake(Nat.is_eq(P.nap1(P.R1{x}, n4), 60n), 4n, todo))} : Maybe<&2, G.Work>}
        {==})), Unit{})}

def feed2(c: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +x: U32, +y: U32, +low: U32, +n4: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low) == c : Bool}) -> Fed(z, ws, vs, t, a, b, p, q, n5, P.R2{x, y}, low, n4, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Fd.load_of(P.R2{x, y}), 0n, 0, low)), Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(P.R2{x, y}, low, n4), n5, [], todo)) == None{} : Maybe<&2, G.Work>}
        {==}), ec)}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Fd.load_of(P.R2{x, y}), 0n, 0, low)), Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(P.R2{x, y}, low, n4), n5, [], todo)) == Some{Du.work(z, a, b, p, q, P.belt1(Fd.more(P.R2{x, y}), Fd.low_at(P.R2{x, y}, low), 0n), n5, [], M.wake(Nat.is_eq(P.nap1(P.R2{x, y}, n4), 60n), 4n, todo))} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, Fd.load_of(P.R2{x, y}), 0n, 0, low), Nat.is_eq(P.nap1(P.R2{x, y}, n4), 60n), Some{4n}, Du.work(z, a, b, p, q, P.belt1(P.R2{x, y}, low, n4), n5, [], todo))} == Some{Du.work(z, a, b, p, q, P.belt1(Fd.more(P.R2{x, y}), Fd.low_at(P.R2{x, y}, low), 0n), n5, [], M.wake(Nat.is_eq(P.nap1(P.R2{x, y}, n4), 60n), 4n, todo))} : Maybe<&2, G.Work>}
        {==})), Unit{})}

def feed3(c: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +x: U32, +y: U32, +m: U32, +low: U32, +n4: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low) == c : Bool}) -> Fed(z, ws, vs, t, a, b, p, q, n5, P.R3{x, y, m}, low, n4, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Fd.load_of(P.R3{x, y, m}), 0n, 0, low)), Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(P.R3{x, y, m}, low, n4), n5, [], todo)) == None{} : Maybe<&2, G.Work>}
        {==}), Unit{})}
    case True{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Fd.load_of(P.R3{x, y, m}), 0n, 0, low)), Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(P.R3{x, y, m}, low, n4), n5, [], todo)) == None{} : Maybe<&2, G.Work>}
        {==}), Unit{})}

def feeds(r: P.Ride, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +low: U32, +n4: Nat, +todo: +List<Nat>) -> Fed(z, ws, vs, t, a, b, p, q, n5, r, low, n4, todo):
  match r:
    case P.R0{}:
      Inl{({==}, Unit{})}
    case P.R1{+x}:
      feed1(U32.is_le(M.gap(), low), z, ws, vs, t, a, b, p, q, n5, x, low, n4, todo, {==})
    case P.R2{+x, +y}:
      feed2(U32.is_le(M.gap(), low), z, ws, vs, t, a, b, p, q, n5, x, y, low, n4, todo, {==})
    case P.R3{+x, +y, +m}:
      feed3(U32.is_le(M.gap(), low), z, ws, vs, t, a, b, p, q, n5, x, y, m, low, n4, todo, {==})

# An item that has to wait: the last on the belt is close to its start.
def waits(r: P.Ride, row: F.Row, +l: Nat, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +low: U32, +gear: P.Gear(s, o1, gp, v, E, h), shut: Fd.Shut(r, low), sp: S.Spaced(row, h), rid: P.Rides(o1, v, r, row, low)) -> F.Waits(l, E, h, row):
  match r row:
    case P.R1{+p} F.W1{+e}:
      (x, b) = rid
      Fd.waits_if(l, E, h, F.W1{e}, Unit{}, Fd.near_in(s, o1, gp, v, E, h, low, e, gear, shut, b))
    case P.R2{+p, +q} F.W2{+e, +f}:
      (x, (y, b)) = rid
      Fd.waits_if(l, E, h, F.W2{e, f}, Unit{}, Fd.near_in(s, o1, gp, v, E, h, low, f, gear, shut, b))
    case P.R3{+p, +q, +y} F.W3{+e, +f, +i}:
      (some, (ap1, ap2)) = sp
      Fd.waits_if(l, E, h, F.W3{e, f, i}, Unit{}, Fd.three_sum(E, h, e, f, i, some, ap1, ap2, Fd.gear_three(s, o1, gp, v, E, h, gear)))
    case P.R0{} row2:
      Empty.absurd(F.Waits(l, E, h, row2), shut)
    case P.R1{x} F.W0{}:
      Empty.absurd(F.Waits(l, E, h, F.W0{}), rid)
    case P.R1{x} F.W2{e, i}:
      Empty.absurd(F.Waits(l, E, h, F.W2{e, i}), rid)
    case P.R1{x} F.W3{e, i, j}:
      Empty.absurd(F.Waits(l, E, h, F.W3{e, i, j}), rid)
    case P.R2{x, y} F.W0{}:
      Empty.absurd(F.Waits(l, E, h, F.W0{}), rid)
    case P.R2{x, y} F.W1{e}:
      Empty.absurd(F.Waits(l, E, h, F.W1{e}), rid)
    case P.R2{x, y} F.W3{e, i, j}:
      Empty.absurd(F.Waits(l, E, h, F.W3{e, i, j}), rid)
    case P.R3{x, y, m} F.W0{}:
      Empty.absurd(F.Waits(l, E, h, F.W0{}), rid)
    case P.R3{x, y, m} F.W1{e}:
      Empty.absurd(F.Waits(l, E, h, F.W1{e}), rid)
    case P.R3{x, y, m} F.W2{e, i}:
      Empty.absurd(F.Waits(l, E, h, F.W2{e, i}), rid)

# ---- As often as it goes ----

# all: what is on the belt or waits; six at most wait.
def Poured(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +tot: Nat, +all: Nat, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &r:P.Ride -> &row:F.Row -> &low:U32 -> &n4:Nat -> &todo:+List<Nat> -> {f == G.Fill{lv, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)} : G.Fill} & (Du.Ord(todo, P.nap1(r, n4)) & M.Both(M.Both(M.Both(S.Dues(row, k, qq, base, tot), S.Spaced(row, h)), M.Both(S.Due(k, qq, base, S.on(row, tot), E), P.Rides(o1, v, r, row, low))), M.Both(M.Both({Nat.add(lv, S.on(row, tot)) == all : Nat}, T.Le(lv, 6n)), F.Waits(lv, E, h, row))))


def less_waits(+lv: Nat, +o: T.Le(1n+lv, 6n)) -> T.Le(lv, 6n):
  A.le_trans(lv, 1n+lv, 6n, A.le_succ(lv), o)

def pushed(+row: F.Row, +tot: Nat, +E: Nat, +h: Nat, +lv: Nat, +all: Nat, room: F.Room(row), +o: {Nat.add(1n+lv, S.on(row, tot)) == all : Nat}) -> {Nat.add(lv, S.on(F.push(row, E, h), tot)) == all : Nat}:
  %Equal.sym(Nat, S.on(F.push(row, E, h), tot), 1n+S.on(row, tot), S.on_push(row, tot, E, h, room)) : {Nat.add(lv, _) == all : Nat}
  Equal.trans(Nat, Nat.add(lv, 1n+S.on(row, tot)), 1n+Nat.add(lv, S.on(row, tot)), all, A.add_succ(lv, S.on(row, tot)), o)

def due_push(+row: F.Row, +tot: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, room: F.Room(row), +o: S.Due(k, qq, base, S.on(row, tot), E)) -> S.Due(k, qq, base, S.on(F.push(row, E, h), tot), E):
  %Equal.sym(Nat, S.on(F.push(row, E, h), tot), 1n+S.on(row, tot), S.on_push(row, tot, E, h, room)) : S.Due(k, qq, base, _, E)
  S.due_more(k, qq, base, S.on(row, tot), E, o)

def round_got(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +tot: Nat, +all: Nat, +r: P.Ride, +low: U32, +n4: Nat, +todo: +List<Nat>, +n: Nat, +lv: Nat, +ct: Nat, +row: F.Row, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), ord: Du.Ord(todo, P.nap1(r, n4)), +dues: S.Dues(row, k, qq, base, tot), +spaced: S.Spaced(row, h), +due: S.Due(k, qq, base, S.on(row, tot), E), +rid: P.Rides(o1, v, r, row, low), +sum: {Nat.add(1n+lv, S.on(row, tot)) == all : Nat}, +six: T.Le(1n+lv, 6n), got: Fed(z, ws, vs, t, a, b, p, q, n5, r, low, n4, todo), then: @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+row:F.Row -> @+low:U32 -> @+n4:Nat -> @+todo:+List<Nat> -> @ord:Du.Ord(todo, P.nap1(r, n4)) -> @+three:M.Both(M.Both(S.Dues(row, k, qq, base, tot), S.Spaced(row, h)), M.Both(S.Due(k, qq, base, S.on(row, tot), E), P.Rides(o1, v, r, row, low))) -> @+two:M.Both({Nat.add(lv, S.on(row, tot)) == all : Nat}, T.Le(lv, 6n)) -> @+wt:F.Waits(lv, E, h, row) -> Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{lv, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)}))) -> Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.fed(G.give(Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)), 1n+lv, 1n, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)))):
  match got:
    case Inl{g0}:
      (its, free_) = g0
      +free = {free_ : Fd.Free(r)}
      +rm = {Fd.room(r, row, o1, v, low, free, rid) : F.Room(row)}
      %Equal.sym(Maybe<&2, G.Work>, G.give(Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)), Some{Du.work(z, a, b, p, q, P.belt1(Fd.more(r), Fd.low_at(r, low), 0n), n5, [], M.wake(Nat.is_eq(P.nap1(r, n4), 60n), 4n, todo))}, its) : Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.fed(_, 1n+lv, 1n, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo))))
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, Fd.sub_zero(lv)) : Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{_, 1n+ct, Du.work(z, a, b, p, q, P.belt1(Fd.more(r), Fd.low_at(r, low), 0n), n5, [], M.wake(Nat.is_eq(P.nap1(r, n4), 60n), 4n, todo))}))
      then(lv, 1n+ct, Fd.more(r), F.push(row, E, h), Fd.low_at(r, low), 0n, M.wake(Nat.is_eq(P.nap1(r, n4), 60n), 4n, todo),
        (%Equal.sym(Nat, P.nap1(Fd.more(r), 0n), 0n, Fd.awake_more(r)) : Du.Ord(M.wake(Nat.is_eq(P.nap1(r, n4), 60n), 4n, todo), _); Du.ord_woke(P.nap1(r, n4), todo, ord)),
        ((S.dues_push(row, k, qq, base, tot, E, h, sz, rm, due, dues), S.spaced_push(row, E, h, rm, some, spaced)),
          (due_push(row, tot, E, h, k, qq, base, rm, due), Fd.rides_more(r, row, s, gp, o1, v, E, h, low, Fd.low_at(r, low), {==}, gear, free, rid))),
        (pushed(row, tot, E, h, lv, all, rm, sum), less_waits(lv, six)), Fd.waits_push(row, lv, E, h, S.some_h(k, qq, E, h, sz), rm))
    case Inr{g1}:
      (its, shut) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.give(Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)), None{}, its) : Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.fed(_, 1n+lv, 1n, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo))))
      then(1n+lv, ct, r, row, low, n4, todo, ord, ((dues, spaced), (due, rid)), (sum, six), waits(r, row, 1n+lv, s, o1, gp, v, E, h, low, gear, shut, spaced, rid))

def round(lv: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +tot: Nat, +all: Nat, +r: P.Ride, +low: U32, +n4: Nat, +todo: +List<Nat>, +n: Nat, +ct: Nat, +row: F.Row, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), ord: Du.Ord(todo, P.nap1(r, n4)), +three: M.Both(M.Both(S.Dues(row, k, qq, base, tot), S.Spaced(row, h)), M.Both(S.Due(k, qq, base, S.on(row, tot), E), P.Rides(o1, v, r, row, low))), +two: M.Both({Nat.add(lv, S.on(row, tot)) == all : Nat}, T.Le(lv, 6n)), then: @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+row:F.Row -> @+low:U32 -> @+n4:Nat -> @+todo:+List<Nat> -> @ord:Du.Ord(todo, P.nap1(r, n4)) -> @+three:M.Both(M.Both(S.Dues(row, k, qq, base, tot), S.Spaced(row, h)), M.Both(S.Due(k, qq, base, S.on(row, tot), E), P.Rides(o1, v, r, row, low))) -> @+two:M.Both({Nat.add(lv, S.on(row, tot)) == all : Nat}, T.Le(lv, 6n)) -> @+wt:F.Waits(lv, E, h, row) -> Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{lv, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)}))) ->
    Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(1n+n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{lv, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)})):
  match lv:
    case 0n:
      then(0n, ct, r, row, low, n4, todo, ord, three, two, Unit{})
    case 1n++x:
      ((dues, spaced), (due, rid)) = three
      (sum, six) = two
      %Equal.sym(Bool, Nat.is_le(1n, 1n+x), True{}, Fd.one_in(x)) : Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.fed(G.ripe_give(_, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, B.supply(5n), 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)), 1n+x, 1n, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo))))
      round_got(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, r, low, n4, todo, n, x, ct, row, gear, sz, some, ord, dues, spaced, due, rid, sum, six, feeds(r, z, ws, vs, t, a, b, p, q, n5, low, n4, todo), then)

def rounds(n: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +tot: Nat, +all: Nat, +r: P.Ride, +low: U32, +n4: Nat, +todo: +List<Nat>, +lv: Nat, +ct: Nat, +row: F.Row, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), ord: Du.Ord(todo, P.nap1(r, n4)), +three: M.Both(M.Both(S.Dues(row, k, qq, base, tot), S.Spaced(row, h)), M.Both(S.Due(k, qq, base, S.on(row, tot), E), P.Rides(o1, v, r, row, low))), +two: M.Both({Nat.add(lv, S.on(row, tot)) == all : Nat}, T.Le(lv, 6n)), +wt: F.Waits(lv, E, h, row)) -> Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{lv, ct, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)})):
  match n:
    case 0n:
      (lv, (ct, (r, (row, (low, (n4, (todo, ({==}, (ord, (three, (two, wt)))))))))))
    case 1n++m:
      round(lv, z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, r, low, n4, todo, m, ct, row, gear, sz, some, ord, three, two,
        +l2 => +c2 => +r2 => +row2 => +w2 => +m2 => +t2 => h1 => +h2 => +h3 => +h4 => rounds(m, z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, r2, w2, m2, t2, l2, c2, row2, gear, sz, some, h1, h2, h3, h4))

# All six rounds.
def fills(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +tot: Nat, +all: Nat, +r: P.Ride, +low: U32, +n4: Nat, +todo: +List<Nat>, +lv: Nat, +row: F.Row, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), ord: Du.Ord(todo, P.nap1(r, n4)), +three: M.Both(M.Both(S.Dues(row, k, qq, base, tot), S.Spaced(row, h)), M.Both(S.Due(k, qq, base, S.on(row, tot), E), P.Rides(o1, v, r, row, low))), +two: M.Both({Nat.add(lv, S.on(row, tot)) == all : Nat}, T.Le(lv, 6n))) -> Poured(z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, G.fill.go(6n, Du.parts(z, ws, vs), t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{lv, 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)})):
  round(lv, z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, r, low, n4, todo, 5n, 0n, row, gear, sz, some, ord, three, two,
    +l2 => +c2 => +r2 => +row2 => +w2 => +m2 => +t2 => h1 => +h2 => +h3 => +h4 => rounds(5n, z, ws, vs, t, a, b, p, q, n5, s, o1, gp, v, E, h, k, qq, base, tot, all, r2, w2, m2, t2, l2, c2, row2, gear, sz, some, h1, h2, h3, h4))
