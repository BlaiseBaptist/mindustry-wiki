import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastBalance.bend as Bl
import ./PlastCash.bend as Ca
import ./PlastClock.bend as C
import ./PlastHeld.bend as H
import ./PlastOne.bend as P
import ./PlastPair.bend as Q
import ./PlastRow.bend as R
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./Timing.bend as T
import ./PlastDuo.bend as W
import ./PlastSeat.bend as V

# The feed of PlastPair, before the turns of a tick: as many titanium as wait and have room.
# Written by explore/plast/proof/pre.py from pour.src.

# ---- One titanium onto the belt ----

def put(c: Bool, +w: G.Work) -> Maybe<&2, G.Work>:
  match c:
    case True{}:
      Some{w}
    case False{}:
      None{}

def feed_r1(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +x: U32, +low5: U32, +n5: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low5) == c : Bool}) -> {G.give(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R1{x}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == put(Q.lets_in(P.R1{x}, c), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(P.R1{x}, 0), R.low_of(P.R1{x}, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(P.R1{x}, n5), 60n), 5n, todo), 0n, False{}, False{}}) : Maybe<&2, G.Work>}:
  match c:
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, R.load_of(0n, P.R1{x}), 0n, 0, low5)), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R1{x}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, R.load_of(0n, P.R1{x}), 0n, 0, low5)), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R1{x}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(P.R1{x}, 0), R.low_of(P.R1{x}, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(P.R1{x}, n5), 60n), 5n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, R.load_of(0n, P.R1{x}), 0n, 0, low5), Nat.is_eq(R.nap_of(P.R1{x}, n5), 60n), Some{5n}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R1{x}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})} == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(P.R1{x}, 0), R.low_of(P.R1{x}, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(P.R1{x}, n5), 60n), 5n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
      {==}

def feed_r2(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +x: U32, +y: U32, +low5: U32, +n5: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low5) == c : Bool}) -> {G.give(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R2{x, y}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == put(Q.lets_in(P.R2{x, y}, c), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(P.R2{x, y}, 0), R.low_of(P.R2{x, y}, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(P.R2{x, y}, n5), 60n), 5n, todo), 0n, False{}, False{}}) : Maybe<&2, G.Work>}:
  match c:
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, R.load_of(0n, P.R2{x, y}), 0n, 0, low5)), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R2{x, y}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, R.load_of(0n, P.R2{x, y}), 0n, 0, low5)), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R2{x, y}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(P.R2{x, y}, 0), R.low_of(P.R2{x, y}, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(P.R2{x, y}, n5), 60n), 5n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, R.load_of(0n, P.R2{x, y}), 0n, 0, low5), Nat.is_eq(R.nap_of(P.R2{x, y}, n5), 60n), Some{5n}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R2{x, y}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})} == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(P.R2{x, y}, 0), R.low_of(P.R2{x, y}, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(P.R2{x, y}, n5), 60n), 5n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
      {==}

def feed_r3(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +x: U32, +y: U32, +z: U32, +low5: U32, +n5: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low5) == c : Bool}) -> {G.give(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R3{x, y, z}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == put(Q.lets_in(P.R3{x, y, z}, c), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(P.R3{x, y, z}, 0), R.low_of(P.R3{x, y, z}, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(P.R3{x, y, z}, n5), 60n), 5n, todo), 0n, False{}, False{}}) : Maybe<&2, G.Work>}:
  match c:
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, R.load_of(0n, P.R3{x, y, z}), 0n, 0, low5)), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R3{x, y, z}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, R.load_of(0n, P.R3{x, y, z}), 0n, 0, low5)), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R3{x, y, z}, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
      {==}

def feeds(r: P.Ride, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +low5: U32, +n5: Nat, +todo: +List<Nat>) -> {G.give(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}) == put(Q.lets_in(r, U32.is_le(M.gap(), low5)), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(r, 0), R.low_of(r, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), 0n, False{}, False{}}) : Maybe<&2, G.Work>}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      feed_r1(U32.is_le(M.gap(), low5), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, x, low5, n5, todo, {==})
    case P.R2{+x, +y}:
      feed_r2(U32.is_le(M.gap(), low5), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, x, y, low5, n5, todo, {==})
    case P.R3{+x, +y, +z}:
      feed_r3(U32.is_le(M.gap(), low5), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, x, y, z, low5, n5, todo, {==})

def len_is(r: P.Ride, +c: Bool, +in: {Q.lets_in(r, c) == True{} : Bool}) -> {P.len(R.more(r, 0)) == 1n+P.len(r) : Nat}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      Empty.absurd({3n == 4n : Nat}, A.false_true(in))

# ---- The sums over a feed ----

# Before the first one got onto the belt, and after it.
def Phase(some: Bool, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +lv: Nat, +n: Nat, +y: Nat, +i2: Nat) -> Data:
  match some:
    case False{}:
      M.Both(M.Both({Nat.add(M.ones(yes), l) == lv : Nat}, {i2 == i : Nat}), M.Both(Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, 0n, 0n), T.Le(y, Nat.add(7n, i))))
    case True{}:
      M.Both(Bl.Bal(k, h, lv, a0, a1, la, lb, n, Nat.add(d, x), i2, 1n, 1n), T.Le(y, Nat.add(8n, i2)))

# Nothing got on, and that not for want of room: then nothing waits.
def Tried(some: Bool, i2: Nat, +lv: Nat) -> Data:
  match some i2:
    case True{} i2:
      Unit
    case False{} 0n:
      {lv == 0n : Nat}
    case False{} 1n+q:
      Unit

def tried_none(some: Bool, i2: Nat) -> Tried(some, i2, 0n):
  match some i2:
    case True{} i2:
      Unit{}
    case False{} 0n:
      {==}
    case False{} 1n+q:
      Unit{}

def most_least(b: Bool, +x: Nat, +y: Nat, +w: Nat, +hx: T.Le(x, w), +hy: T.Le(y, w)) -> T.Le(R.most(b, x, y), w):
  match b:
    case True{}:
      hy
    case False{}:
      hx

def due_first(+y: Nat, +i: Nat, +h: T.Le(y, Nat.add(7n, i))) -> T.Le(W.new_due(5n, 13n, y), Nat.add(8n, Nat.add(5n, i))):
  most_least(Nat.is_le(Nat.add(y, 5n), 13n), Nat.add(y, 5n), 13n, Nat.add(8n, Nat.add(5n, i)), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.Plus{T.K{8n}, T.Plus{T.K{5n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.V{1n}}}], [y, i], (h, Unit{}), {==}), T.lin(T.Claim{T.K{13n}, T.Plus{T.K{8n}, T.Plus{T.K{5n}, T.V{0n}}}}, [], [i], Unit{}, {==}))

def due_more(+y: Nat, +i: Nat, +h: T.Le(y, Nat.add(8n, i))) -> T.Le(W.new_due(5n, 13n, y), Nat.add(8n, Nat.add(5n, i))):
  most_least(Nat.is_le(Nat.add(y, 5n), 13n), Nat.add(y, 5n), 13n, Nat.add(8n, Nat.add(5n, i)), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.Plus{T.K{8n}, T.Plus{T.K{5n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.V{1n}}}], [y, i], (h, Unit{}), {==}), T.lin(T.Claim{T.K{13n}, T.Plus{T.K{8n}, T.Plus{T.K{5n}, T.V{0n}}}}, [], [i], Unit{}, {==}))

def enters(some: Bool, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +lv: Nat, +n: Nat, +y: Nat, +i2: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), ph: Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, 1n+lv, n, y, i2)) -> Phase(True{}, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, 1n+n, W.new_due(5n, 13n, y), Nat.add(5n, i2)):
  match some:
    case False{}:
      ((its, same), (old, near_)) = ph
      +near = {near_ : T.Le(y, Nat.add(7n, i))}
      %Equal.sym(Nat, i2, i, same) : Phase(True{}, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, 1n+n, W.new_due(5n, 13n, y), Nat.add(5n, _))
      (Bl.day_in(yes, l, lv, k, g, h, x, a0, a1, la, lb, n, d, i, hx, its, owe, old), due_first(y, i, near))
    case True{}:
      (old, near) = ph
      (Bl.day_too(lv, k, h, 1n+lv, a0, a1, la, lb, n, Nat.add(d, x), i2, 1n, 1n, old), due_more(y, i2, near))

def fast_same(+s5: U32, +o1: U32, +gp: U32, +v5: Nat, h: W.Fast(s5, o1, gp, v5)) -> {M.gap() == gp : U32}:
  (a, b) = h
  D.speed_apart(o1, gp, s5, v5, 5n, a)

def fast_near(+s5: U32, +o1: U32, +gp: U32, +v5: Nat, h: W.Fast(s5, o1, gp, v5)) -> T.Le(Nat.add(T.val(gp), Nat.mul(7n, v5)), T.val(o1)):
  (a, (b, c)) = h
  c

def fast_far(+s5: U32, +o1: U32, +gp: U32, +v5: Nat, h: W.Fast(s5, o1, gp, v5)) -> T.Le(T.val(o1), Nat.mul(13n, v5)):
  (a, (b, c)) = h
  b

def refused(some: Bool, i2: Nat, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +lv: Nat, +r: P.Ride, +low5: U32, +e5: D.Due, +s5: U32, +o1: U32, +gp: U32, +v5: Nat, +fast: W.Fast(s5, o1, gp, v5), +none: {Q.lets_in(r, U32.is_le(M.gap(), low5)) == False{} : Bool}, +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)),
  ph: Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2)) -> Tried(some, i2, lv):
  match some i2:
    case True{} i2:
      Unit{}
    case False{} 1n+q:
      Unit{}
    case False{} 0n:
      ((its, same), (old, near)) = ph
      Empty.absurd({lv == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, Q.lets_in(r, U32.is_le(M.gap(), low5)), False{}, Equal.sym(Bool, Q.lets_in(r, U32.is_le(M.gap(), low5)), True{},
        W.room_in(r, e5, o1, gp, v5, 5n, 7n, low5, fast_same(s5, o1, gp, v5, fast), fast_near(s5, o1, gp, v5, fast), {==}, row, flat, (%Equal.sym(Nat, 0n, i, same) : T.Le(D.rear(e5), Nat.add(7n, _)); near))), none)))

# ---- As often as it goes ----

def Poured(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +o1: U32, +v5: Nat, +f: G.Fill) -> Type:
  &some:Bool -> &lv:Nat -> &ct:Nat -> &r:P.Ride -> &low5:U32 -> &n5:Nat -> &todo:+List<Nat> -> &f5:Nat -> &e5:D.Due -> &i2:Nat -> {f == G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}} : G.Fill} & M.Both(M.Both(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), M.Both(R.Row(o1, v5, 5n, r, e5), W.Flat(o1, v5, r, low5, D.rear(e5)))), M.Both(Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2), Tried(some, i2, lv)))


def got_on(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +o1: U32, +v5: Nat, +some: Bool, +lv: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +i2: Nat, +n: Nat, +ct: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), +gp: U32, +fast: W.Fast(s5, o1, gp, v5), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)), +ph: Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, 1n+lv, P.len(r), D.rear(e5), i2), +in: {Q.lets_in(r, U32.is_le(M.gap(), low5)) == True{} : Bool}, landed: W.Landed(r, e5, o1, v5, 5n, 13n, low5), then: @+some:Bool -> @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+low5:U32 -> @+n5:Nat -> @+todo:+List<Nat> -> @+f5:Nat -> @+e5:D.Due -> @+i2:Nat -> @+all:U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}) -> @+row:R.Row(o1, v5, 5n, r, e5) -> @+flat:W.Flat(o1, v5, r, low5, D.rear(e5)) -> @+ph:Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2) -> @+tried:Tried(some, i2, lv) -> Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(r, 0), R.low_of(r, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), 0n, False{}, False{}}})):
  (row2, (flat2, same_)) = landed
  +same = {same_ : {D.rear(W.add_due(e5, W.new_due(5n, 13n, D.rear(e5)))) == W.new_due(5n, 13n, D.rear(e5)) : Nat}}
  then(True{}, lv, ct, R.more(r, 0), R.low_of(r, low5), 0n, M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), L.count(M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), 5n), W.add_due(e5, W.new_due(5n, 13n, D.rear(e5))), Nat.add(5n, i2),
    (%Equal.sym(Nat, R.nap_of(R.more(r, 0), 0n), 0n, V.nap_more(r)) : U.All([0n, 0n, 60n, 60n, 60n, _, R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, L.count(M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), 5n), f6, h7, f8], M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), Nil{})
      U.woke(5n, Nat.is_eq(R.nap_of(r, n5), 60n), [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}, {==}, {==}, all)),
    row2, (%Equal.sym(Nat, D.rear(W.add_due(e5, W.new_due(5n, 13n, D.rear(e5)))), W.new_due(5n, 13n, D.rear(e5)), same) : W.Flat(o1, v5, R.more(r, 0), R.low_of(r, low5), _); flat2),
    (%Equal.sym(Nat, D.rear(W.add_due(e5, W.new_due(5n, 13n, D.rear(e5)))), W.new_due(5n, 13n, D.rear(e5)), same) : Phase(True{}, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(R.more(r, 0)), _, Nat.add(5n, i2))
      (%Equal.sym(Nat, P.len(R.more(r, 0)), 1n+P.len(r), len_is(r, U32.is_le(M.gap(), low5), in)) : Phase(True{}, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, _, W.new_due(5n, 13n, D.rear(e5)), Nat.add(5n, i2))
        enters(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2, hx, owe, ph))), Unit{})

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def round_got(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +o1: U32, +v5: Nat, +some: Bool, +lv: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +i2: Nat, +n: Nat, +ct: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), +gp: U32, +fast: W.Fast(s5, o1, gp, v5), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)), +ph: Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, 1n+lv, P.len(r), D.rear(e5), i2), +ec: {Q.lets_in(r, U32.is_le(M.gap(), low5)) == c : Bool}, then: @+some:Bool -> @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+low5:U32 -> @+n5:Nat -> @+todo:+List<Nat> -> @+f5:Nat -> @+e5:D.Due -> @+i2:Nat -> @+all:U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}) -> @+row:R.Row(o1, v5, 5n, r, e5) -> @+flat:W.Flat(o1, v5, r, low5, D.rear(e5)) -> @+ph:Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2) -> @+tried:Tried(some, i2, lv) -> Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.fed(put(c, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(r, 0), R.low_of(r, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), 0n, False{}, False{}}), 1n+lv, 1n, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}))):
  match c:
    case True{}:
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, sub_zero(lv)) : Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{_, 1n+ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(r, 0), R.low_of(r, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), 0n, False{}, False{}}}))
      got_on(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, some, lv, r, low5, n5, todo, f5, e5, i2, n, 1n+ct, hx, owe, gp, fast, all, row, flat, ph, ec, W.lands(r, e5, o1, v5, 5n, 13n, low5, fast_far(s5, o1, gp, v5, fast), {==}, ec, row, flat), then)
    case False{}:
      then(some, 1n+lv, ct, r, low5, n5, todo, f5, e5, i2, all, row, flat, ph, refused(some, i2, yes, k, g, h, x, l, a0, a1, la, lb, d, i, 1n+lv, r, low5, e5, s5, o1, gp, v5, fast, ec, row, flat, ph))

def one_in(lv: Nat) -> {Nat.is_le(1n, 1n+lv) == True{} : Bool}:
  match lv:
    case 0n:
      {==}
    case 1n+x:
      {==}

def round(lv: Nat, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +o1: U32, +v5: Nat, +some: Bool, +r: P.Ride, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +i2: Nat, +n: Nat, +ct: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), +gp: U32, +fast: W.Fast(s5, o1, gp, v5), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)), +ph: Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2), then: @+some:Bool -> @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+low5:U32 -> @+n5:Nat -> @+todo:+List<Nat> -> @+f5:Nat -> @+e5:D.Due -> @+i2:Nat -> @+all:U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}) -> @+row:R.Row(o1, v5, 5n, r, e5) -> @+flat:W.Flat(o1, v5, r, low5, D.rear(e5)) -> @+ph:Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2) -> @+tried:Tried(some, i2, lv) -> Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(1n+n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}})):
  match lv:
    case 0n:
      then(some, 0n, ct, r, low5, n5, todo, f5, e5, i2, all, row, flat, ph, tried_none(some, i2))
    case 1n++lv:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+lv), True{}, one_in(lv)) : Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.fed(G.ripe_give(_, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}), 1n+lv, 1n, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})))
      %Equal.sym(Maybe<&2, G.Work>, G.give(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, B.supply(7n), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}), put(Q.lets_in(r, U32.is_le(M.gap(), low5)), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, R.more(r, 0), R.low_of(r, low5), 0n, u, low6, n6, n7), Nil{}, M.wake(Nat.is_eq(R.nap_of(r, n5), 60n), 5n, todo), 0n, False{}, False{}}), feeds(r, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, low5, n5, todo)) : Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.fed(_, 1n+lv, 1n, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})))
      round_got(Q.lets_in(r, U32.is_le(M.gap(), low5)), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, some, lv, r, low5, n5, todo, f5, e5, i2, n, ct, hx, owe, gp, fast, all, row, flat, ph, {==}, then)

def rounds(n: Nat, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +o1: U32, +v5: Nat, +some: Bool, +lv: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +i2: Nat, +ct: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), +gp: U32, +fast: W.Fast(s5, o1, gp, v5), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)), +ph: Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2), +tried: Tried(some, i2, lv)) -> Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}})):
  match n:
    case 0n:
      (some, (lv, (ct, (r, (low5, (n5, (todo, (f5, (e5, (i2, ({==}, ((all, (row, flat)), (ph, tried)))))))))))))
    case 1n++n2:
      round(lv, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, some, r, low5, n5, todo, f5, e5, i2, n2, ct, hx, owe, gp, fast, all, row, flat, ph,
        +s_ => +l_ => +c_ => +r_ => +w_ => +n_ => +t_ => +f_ => +e_ => +i_ => +h1 => +h2 => +h3 => +h4 => +h5 => rounds(n2, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, s_, l_, r_, w_, n_, t_, f_, e_, i_, c_, hx, owe, gp, fast, h1, h2, h3, h4, h5))

# All six rounds.
def fills(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +o1: U32, +v5: Nat, +some: Bool, +lv: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +i2: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), +gp: U32, +fast: W.Fast(s5, o1, gp, v5), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)), +ph: Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2)) -> Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(6n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{lv, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}})):
  round(lv, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, some, r, low5, n5, todo, f5, e5, i2, 5n, 0n, hx, owe, gp, fast, all, row, flat, ph,
    +s_ => +l_ => +c_ => +r_ => +w_ => +n_ => +t_ => +f_ => +e_ => +i_ => +h1 => +h2 => +h3 => +h4 => +h5 => rounds(5n, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, s_, l_, r_, w_, n_, t_, f_, e_, i_, c_, hx, owe, gp, fast, h1, h2, h3, h4, h5))
