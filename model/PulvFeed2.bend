import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PulvClock.bend as C
import ./PulvExit.bend as E
import ./PulvLane.bend as La
import ./PulvOne.bend as P
import ./PulvSplit.bend as X
import ./PulvSums.bend as S
import ./Timing.bend as T
import ./PulvPair.bend as Q
import ./PulvTwin.bend as W
import ./PulvBring.bend as Bi
import ./PulvFeed.bend as Fd

# The feed of the print of PulvPair, before the turns of a tick.
# Written by explore/pulver/proof/feed2.py and pre.py.


# What the feed gets done: a scrap more on the belt, or nothing, and then the belt isn't empty.
def Fed(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>) -> Type:
  ({G.give(Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, La.more(r), Q.low_of(r, low4), 0n, u, low5, n5, n6), Nil{}, M.wake(Nat.is_eq(Q.nap_of(r, n4), 60n), 4n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>} & ({P.len(La.more(r)) == 1n+P.len(r) : Nat} & (@+x:Nat -> Fd.Wet(La.more(r), x)))) | ({G.give(Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>} & (@+x:Nat -> Fd.Wet(r, x)))

def feed_r1(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +x: U32, +low4: U32, +n4: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low4) == c : Bool}) -> Fed(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, P.R1{x}, low4, n4, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low4), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Q.load_of(1n, P.R1{x}), 1n, 0, low4)), Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x}, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low4), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Q.load_of(1n, P.R1{x}), 1n, 0, low4)), Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x}, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, La.more(P.R1{x}), Q.low_of(P.R1{x}, low4), 0n, u, low5, n5, n6), Nil{}, M.wake(Nat.is_eq(Q.nap_of(P.R1{x}, n4), 60n), 4n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low4), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, Q.load_of(1n, P.R1{x}), 1n, 0, low4), Nat.is_eq(Q.nap_of(P.R1{x}, n4), 60n), Some{4n}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x}, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})} == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, La.more(P.R1{x}), Q.low_of(P.R1{x}, low4), 0n, u, low5, n5, n6), Nil{}, M.wake(Nat.is_eq(Q.nap_of(P.R1{x}, n4), 60n), 4n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        {==})), ({==}, w => Unit{}))}

def feed_r2(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +x: U32, +y: U32, +low4: U32, +n4: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low4) == c : Bool}) -> Fed(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, P.R2{x, y}, low4, n4, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low4), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Q.load_of(1n, P.R2{x, y}), 1n, 0, low4)), Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x, y}, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low4), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Q.load_of(1n, P.R2{x, y}), 1n, 0, low4)), Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x, y}, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, La.more(P.R2{x, y}), Q.low_of(P.R2{x, y}, low4), 0n, u, low5, n5, n6), Nil{}, M.wake(Nat.is_eq(Q.nap_of(P.R2{x, y}, n4), 60n), 4n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low4), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, Q.load_of(1n, P.R2{x, y}), 1n, 0, low4), Nat.is_eq(Q.nap_of(P.R2{x, y}, n4), 60n), Some{4n}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x, y}, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})} == Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, La.more(P.R2{x, y}), Q.low_of(P.R2{x, y}, low4), 0n, u, low5, n5, n6), Nil{}, M.wake(Nat.is_eq(Q.nap_of(P.R2{x, y}, n4), 60n), 4n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        {==})), ({==}, w => Unit{}))}

def feed_r3(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +x: U32, +y: U32, +z: U32, +low4: U32, +n4: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low4) == c : Bool}) -> Fed(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, P.R3{x, y, z}, low4, n4, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low4), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Q.load_of(1n, P.R3{x, y, z}), 1n, 0, low4)), Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x, y, z}, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low4), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, Q.load_of(1n, P.R3{x, y, z}), 1n, 0, low4)), Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x, y, z}, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}

def feeds(r: P.Ride, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +low4: U32, +n4: Nat, +todo: +List<Nat>) -> Fed(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, r, low4, n4, todo):
  match r:
    case P.R0{}:
      Inl{({==}, ({==}, w => Unit{}))}
    case P.R1{+x}:
      feed_r1(U32.is_le(M.gap(), low4), t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, x, low4, n4, todo, {==})
    case P.R2{+x, +y}:
      feed_r2(U32.is_le(M.gap(), low4), t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, x, y, low4, n4, todo, {==})
    case P.R3{+x, +y, +z}:
      feed_r3(U32.is_le(M.gap(), low4), t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, x, y, z, low4, n4, todo, {==})

# ---- As often as it goes ----

def Poured(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +vf: Nat, +k: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +e: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +g: Nat, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &r:P.Ride -> &low4:U32 -> &n4:Nat -> &todo:+List<Nat> -> &f4:Nat -> {f == G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}} : G.Fill} & M.Both(U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}), M.Both(Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv), b, a0, a1, e, 1n), M.Both(W.Inward(o1, vf, r, e), Fd.Wet(r, lv))))


def inward_more(r: P.Ride, +sf: U32, +o1: U32, +gp: U32, +vf: Nat, +e: Nat, +gear: W.Fast(sf, o1, gp, vf), rid: W.Inward(o1, vf, r, e)) -> W.Inward(o1, vf, La.more(r), e):
  match r:
    case P.R0{}:
      (D.k10(), (%Equal.sym(Nat, e, 13n, rid) : D.Near(o1, 0, Nat.mul(_, vf))
        W.anywhere(sf, o1, gp, vf, 0, gear)))
    case P.R1{+p}:
      (rid, D.k10())
    case P.R2{+p, +q}:
      (x, y2) = rid
      (x, (y2, D.k10()))
    case P.R3{+p, +q, +z}:
      rid

def round_got(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +vf: Nat, +k: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +e: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +g: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +n: Nat, +lv: Nat, +ct: Nat, +f4: Nat, +gear: W.Fast(sf, o1, gp, vf), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}), +st: Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), 1n+lv), b, a0, a1, e, 1n),
  +rid: W.Inward(o1, vf, r, e), got: Fed(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, r, low4, n4, todo), then: @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+low4:U32 -> @+n4:Nat -> @+todo:+List<Nat> -> @+f4:Nat -> @+all:U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}) -> @+st:Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv), b, a0, a1, e, 1n) -> @+rid:W.Inward(o1, vf, r, e) -> @+wet:Fd.Wet(r, lv) -> Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.fed(G.give(Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}), 1n+lv, 1n, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, both) = g0
      (longer, wet) = both
      %Equal.sym(Maybe<&2, G.Work>, G.give(Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}), Some{G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, La.more(r), Q.low_of(r, low4), 0n, u, low5, n5, n6), Nil{}, M.wake(Nat.is_eq(Q.nap_of(r, n4), 60n), 4n, todo), 0n, False{}, False{}}}, its) : Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.fed(_, 1n+lv, 1n, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})))
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, Fd.sub_zero(lv)) : Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.Fill{_, 1n+ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, La.more(r), Q.low_of(r, low4), 0n, u, low5, n5, n6), Nil{}, M.wake(Nat.is_eq(Q.nap_of(r, n4), 60n), 4n, todo), 0n, False{}, False{}}}))
      then(lv, 1n+ct, La.more(r), Q.low_of(r, low4), 0n, M.wake(Nat.is_eq(Q.nap_of(r, n4), 60n), 4n, todo), L.count(M.wake(Nat.is_eq(Q.nap_of(r, n4), 60n), 4n, todo), 4n),
        (%Equal.sym(Nat, Q.nap_of(La.more(r), 0n), 0n, W.nap_more(r)) : U.All([0n, 0n, 60n, 60n, _, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, L.count(M.wake(Nat.is_eq(Q.nap_of(r, n4), 60n), 4n, todo), 4n), f5, h6, f7], M.wake(Nat.is_eq(Q.nap_of(r, n4), 60n), 4n, todo), Nil{})
          U.woke(4n, Nat.is_eq(Q.nap_of(r, n4), 60n), [0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}, {==}, {==}, all)),
        (%Equal.sym(Nat, P.len(La.more(r)), 1n+P.len(r), longer) : Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(_, lv), b, a0, a1, e, 1n)
          (%A.add_succ(P.len(r), lv) : Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, _, b, a0, a1, e, 1n)
            st)),
        inward_more(r, sf, o1, gp, vf, e, gear, rid), wet(lv))
    case Inr{g1}:
      (its, wet) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.give(Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}), None{}, its) : Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.fed(_, 1n+lv, 1n, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})))
      then(1n+lv, ct, r, low4, n4, todo, f4, all, st, rid, wet(1n+lv))

def round(lv: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +vf: Nat, +k: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +e: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +g: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +n: Nat, +ct: Nat, +f4: Nat, +gear: W.Fast(sf, o1, gp, vf), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}), +st: Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv), b, a0, a1, e, 1n),
  +rid: W.Inward(o1, vf, r, e), then: @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+low4:U32 -> @+n4:Nat -> @+todo:+List<Nat> -> @+f4:Nat -> @+all:U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}) -> @+st:Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv), b, a0, a1, e, 1n) -> @+rid:W.Inward(o1, vf, r, e) -> @+wet:Fd.Wet(r, lv) -> Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(1n+n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}})):
  match lv:
    case 0n:
      then(0n, ct, r, low4, n4, todo, f4, all, st, rid, Fd.wet_none(r))
    case 1n++x:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+x), True{}, Fd.one_in(x)) : Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.fed(G.ripe_give(_, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, B.supply(6n), 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}), 1n+x, 1n, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})))
      round_got(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, r, low4, n4, todo, n, x, ct, f4, gear, all, st, rid, feeds(r, t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, low4, n4, todo), then)

def rounds(n: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +vf: Nat, +k: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +e: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +g: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +lv: Nat, +ct: Nat, +f4: Nat, +gear: W.Fast(sf, o1, gp, vf), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}), +st: Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv), b, a0, a1, e, 1n),
  +rid: W.Inward(o1, vf, r, e), +wet: Fd.Wet(r, lv)) -> Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}})):
  match n:
    case 0n:
      (lv, (ct, (r, (low4, (n4, (todo, (f4, ({==}, (all, (st, (rid, wet)))))))))))
    case 1n++m:
      round(lv, t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, r, low4, n4, todo, m, ct, f4, gear, all, st, rid,
        +l2 => +c2 => +r2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(m, t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, r2, w2, m2, t2, l2, c2, k2, gear, h1, h2, h3, h4))

# All six rounds.
def fills(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +vf: Nat, +k: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +e: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +g: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +lv: Nat, +f4: Nat, +gear: W.Fast(sf, o1, gp, vf), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}), +st: Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv), b, a0, a1, e, 1n),
  +rid: W.Inward(o1, vf, r, e)) -> Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, G.fill.go(6n, Q.parts(t, ob, s, sf), tk, Some{4n}, Game.South{}, 6n, 1n, 1n, G.Fill{lv, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}})):
  round(lv, t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, r, low4, n4, todo, 5n, 0n, f4, gear, all, st, rid,
    +l2 => +c2 => +r2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(5n, t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, g, r2, w2, m2, t2, l2, c2, k2, gear, h1, h2, h3, h4))

