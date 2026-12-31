import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./WeaverFeed.bend as Fe
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverPair.bend as Pa
import ./WeaverSteps.bend as Se
import ./Timing.bend as T
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./WeaverPace.bend as Pc
import ./WeaverStep.bend as St
import ./WeaverOrder.bend as Or
import ./WeaverPairFeed.bend as Pf
import ./WeaverPairOrder.bend as Od
import ./PyraTurns.bend as Tu

# A tick of the 4x3 with two weavers begins: each feed as a whole, and the order after it.
# Written by explore/phase/gen_pairfeed.py and fill.py.

def feeds(+c0: Bool, +c1: Bool) -> +List<G.Feed>:
  [G.Feed{Some{6n}, Game.South{}, 9n, 0n, R.Rate{M.ones(c0), 0n}}, G.Feed{Some{7n}, Game.South{}, 10n, 1n, R.Rate{M.ones(c1), 0n}}]

def Filled_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{6n}, Game.South{}, 9n, 0n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(r), S, O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)} : G.Fill}, M.Both(Fe.Went(rs, most, g, wt, Nat.add(M.ones(came), level), b, low, n, r), T.Le(Pc.lead_of(Fe.belt_of(r)), Pc.lead(b))))>

def capped_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, e: Pf.End_6(6n, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most, g, wt)) -> Filled_6(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, todo, b, low, n, level, came, rs, most, g, wt):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, 9n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(r), S, O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(r), S, O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)} : G.Fill}; {==}), w))

def filled_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okP: M.Yes(Pc.pages_pace(rs, speed)), +g: Nat, +sk: M.Yes(St.pages_step(rs, rs, g)), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_6(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, todo, b, low, n, level, came, rs, most, g, wt):
  capped_6(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, todo, b, low, n, level, came, rs, most, g, wt, Pf.rounds_6.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, okP, g, sk, wt, k, {==}, {==}))

def Filled_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{7n}, Game.South{}, 10n, 1n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(r), O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)} : G.Fill}, M.Both(Fe.Went(rs, most, g, wt, Nat.add(M.ones(came), level), b, low, n, r), T.Le(Pc.lead_of(Fe.belt_of(r)), Pc.lead(b))))>

def capped_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, e: Pf.End_7(6n, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most, g, wt)) -> Filled_7(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, todo, b, low, n, level, came, rs, most, g, wt):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, 10n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(r), O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(r), O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)} : G.Fill}; {==}), w))

def filled_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okP: M.Yes(Pc.pages_pace(rs, speed)), +g: Nat, +sk: M.Yes(St.pages_step(rs, rs, g)), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_7(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, todo, b, low, n, level, came, rs, most, g, wt):
  capped_7(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, todo, b, low, n, level, came, rs, most, g, wt, Pf.rounds_7.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, okP, g, sk, wt, k, {==}, {==}))

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 12n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 48n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.K{48n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{12n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{12n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), o, s], (h, (h, (go, Unit{}))), {==})

def ord_woke_6(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(48n, Nil{}, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(48n, Nil{}, M.wake(woke, 6n, todo), ua, ub, Nat.add(ul, M.ones(woke)), us, uo, Nat.add(vl, M.ones(woke)), vs, vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r5) = r3
  (hp, r6) = r5
  (hr, hf) = r6
  +room = {Or.room_wake(woke, 6n, Nil{}, todo, s, s2, 12n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 6n, todo), s2, 12n)}
  (Or.none_more(Tu.Of{0n}, woke, 6n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 6n, Nil{}, todo, 1n, ub, {==}, hb), (Or.one_more(woke, 6n, Nil{}, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 6n, Nil{}, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 6n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{12n}, woke, 6n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 6n, todo), s2, o, room, go))))))))

def ord_woke_7(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(48n, Nil{}, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(48n, Nil{}, M.wake(woke, 7n, todo), ua, ub, ul, Nat.add(us, M.ones(woke)), uo, vl, Nat.add(vs, M.ones(woke)), vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r5) = r3
  (hp, r6) = r5
  (hr, hf) = r6
  +room = {Or.room_wake(woke, 7n, Nil{}, todo, s, s2, 12n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 7n, todo), s2, 12n)}
  (Or.none_more(Tu.Of{0n}, woke, 7n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 7n, Nil{}, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{6n}, woke, 7n, Nil{}, todo, vl, ul, {==}, hl), (Or.one_more(woke, 7n, Nil{}, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 7n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{12n}, woke, 7n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 7n, todo), s2, o, room, go))))))))

