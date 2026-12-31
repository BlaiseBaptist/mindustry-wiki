import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraFeed.bend as Fe
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraPair.bend as Pa
import ./PyraSteps.bend as Se
import ./Timing.bend as T
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./PyraOrder.bend as Or
import ./PyraPairFeed.bend as Pf
import ./PyraPairOrder.bend as Od
import ./PyraTurns.bend as Tu

# A tick of the 4x3 with two mixers begins: each feed as a whole, and the order after it.
# Written by explore/pyratite/gen_pairfeed.py and fill.py.

def feeds(+c0: Bool, +c1: Bool, +c2: Bool) -> +List<G.Feed>:
  [G.Feed{Some{6n}, Game.South{}, 10n, 0n, R.Rate{M.ones(c0), 0n}}, G.Feed{Some{7n}, Game.South{}, 11n, 1n, R.Rate{M.ones(c1), 0n}}, G.Feed{Some{8n}, Game.East{}, 12n, 2n, R.Rate{M.ones(c2), 0n}}]

def Filled_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{6n}, Game.South{}, 10n, 0n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, On.Bt{b, low, n}, S, C, O, x, y, z, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, Fe.belt_of(r), S, C, O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, e: Pf.End_6(6n, tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, S, C, O, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_6(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, S, C, O, x, y, z, todo, b, low, n, level, came, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, 10n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, On.Bt{b, low, n}, S, C, O, x, y, z, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, Fe.belt_of(r), S, C, O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, Fe.belt_of(r), S, C, O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)} : G.Fill}; {==}), w))

def filled_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_6(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, S, C, O, x, y, z, todo, b, low, n, level, came, rs, most):
  capped_6(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, S, C, O, x, y, z, todo, b, low, n, level, came, rs, most, Pf.rounds_6.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, S, C, O, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

def Filled_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{7n}, Game.South{}, 11n, 1n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, On.Bt{b, low, n}, C, O, x, y, z, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, Fe.belt_of(r), C, O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, e: Pf.End_7(6n, tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, C, O, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_7(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, C, O, x, y, z, todo, b, low, n, level, came, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, 11n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, On.Bt{b, low, n}, C, O, x, y, z, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, Fe.belt_of(r), C, O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, Fe.belt_of(r), C, O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)} : G.Fill}; {==}), w))

def filled_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_7(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, C, O, x, y, z, todo, b, low, n, level, came, rs, most):
  capped_7(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, C, O, x, y, z, todo, b, low, n, level, came, rs, most, Pf.rounds_7.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, C, O, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

def Filled_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{8n}, Game.East{}, 12n, 2n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, On.Bt{b, low, n}, O, x, y, z, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, Fe.belt_of(r), O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 8n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, e: Pf.End_8(6n, tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, O, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_8(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, O, x, y, z, todo, b, low, n, level, came, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{8n}, Game.East{}, 12n, 1n, 2n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, On.Bt{b, low, n}, O, x, y, z, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, Fe.belt_of(r), O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 8n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, Fe.belt_of(r), O, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 8n, todo), 0n)} : G.Fill}; {==}), w))

def filled_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_8(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, O, x, y, z, todo, b, low, n, level, came, rs, most):
  capped_8(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, O, x, y, z, todo, b, low, n, level, came, rs, most, Pf.rounds_8.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, O, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 14n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 56n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.K{56n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{14n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{14n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), o, s], (h, (h, (go, Unit{}))), {==})

def ord_woke_6(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(56n, Nil{}, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(56n, Nil{}, M.wake(woke, 6n, todo), ua, ub, Nat.add(ul, M.ones(woke)), us, uc, uo, Nat.add(vl, M.ones(woke)), vs, vc, vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  +room = {Or.room_wake(woke, 6n, Nil{}, todo, s, s2, 14n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 6n, todo), s2, 14n)}
  (Or.none_more(Tu.Of{0n}, woke, 6n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 6n, Nil{}, todo, 1n, ub, {==}, hb), (Or.one_more(woke, 6n, Nil{}, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 6n, Nil{}, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 6n, Nil{}, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 6n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{14n}, woke, 6n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 6n, todo), s2, o, room, go)))))))))

def ord_woke_7(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(56n, Nil{}, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(56n, Nil{}, M.wake(woke, 7n, todo), ua, ub, ul, Nat.add(us, M.ones(woke)), uc, uo, vl, Nat.add(vs, M.ones(woke)), vc, vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  +room = {Or.room_wake(woke, 7n, Nil{}, todo, s, s2, 14n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 7n, todo), s2, 14n)}
  (Or.none_more(Tu.Of{0n}, woke, 7n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 7n, Nil{}, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{6n}, woke, 7n, Nil{}, todo, vl, ul, {==}, hl), (Or.one_more(woke, 7n, Nil{}, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 7n, Nil{}, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 7n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{14n}, woke, 7n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 7n, todo), s2, o, room, go)))))))))

def ord_woke_8(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(56n, Nil{}, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(56n, Nil{}, M.wake(woke, 8n, todo), ua, ub, ul, us, Nat.add(uc, M.ones(woke)), uo, vl, vs, Nat.add(vc, M.ones(woke)), vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  +room = {Or.room_wake(woke, 8n, Nil{}, todo, s, s2, 14n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 8n, todo), s2, 14n)}
  (Or.none_more(Tu.Of{0n}, woke, 8n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 8n, Nil{}, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{6n}, woke, 8n, Nil{}, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 8n, Nil{}, todo, vs, us, {==}, hs), (Or.one_more(woke, 8n, Nil{}, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 8n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{14n}, woke, 8n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 8n, todo), s2, o, room, go)))))))))

