import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./SurgeFeed.bend as Fe
import ./SurgeOne.bend as On
import ./SurgePair.bend as Pa
import ./SurgePairFeed.bend as Pf
import ./SurgePairOrder.bend as Od
import ./SurgeSoft.bend as Sf
import ./Timing.bend as T

# A tick of the 6x4 with two smelters begins: each feed as a whole, and the order after it.
# Written by explore/surge/gen/gen_pairfeed.py and fill.py.

def feeds(+c0: Bool, +c1: Bool, +c2: Bool, +c3: Bool) -> +List<G.Feed>:
  [G.Feed{Some{8n}, Game.North{}, 12n, 0n, R.Rate{M.ones(c0), 0n}}, G.Feed{Some{9n}, Game.South{}, 13n, 1n, R.Rate{M.ones(c1), 0n}}, G.Feed{Some{7n}, Game.West{}, 14n, 2n, R.Rate{M.ones(c2), 0n}}, G.Feed{Some{10n}, Game.North{}, 15n, 3n, R.Rate{M.ones(c3), 0n}}]

def Filled_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{8n}, Game.North{}, 12n, 0n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{b, low, n}, L, I, S, O, x, y, z, j, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, Fe.belt_of(r), L, I, S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 8n, todo), 0n)} : G.Fill}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, e: Pf.End_8(6n, tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, L, I, S, O, x, y, z, j, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, step, w)) -> Filled_8(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, L, I, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{8n}, Game.North{}, 12n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{b, low, n}, L, I, S, O, x, y, z, j, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, Fe.belt_of(r), L, I, S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 8n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, Fe.belt_of(r), L, I, S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 8n, todo), 0n)} : G.Fill}; {==}), h))

def filled_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_8(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, L, I, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w):
  capped_8(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, L, I, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w, Pf.rounds_8.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, L, I, S, O, x, y, z, j, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, step, sf, w, k, {==}, {==}))

def Filled_9(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{9n}, Game.South{}, 13n, 1n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, On.Bt{b, low, n}, I, S, O, x, y, z, j, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, Fe.belt_of(r), I, S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 9n, todo), 0n)} : G.Fill}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_9(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, e: Pf.End_9(6n, tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, I, S, O, x, y, z, j, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, step, w)) -> Filled_9(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, I, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{9n}, Game.South{}, 13n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, On.Bt{b, low, n}, I, S, O, x, y, z, j, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, Fe.belt_of(r), I, S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 9n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, Fe.belt_of(r), I, S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 9n, todo), 0n)} : G.Fill}; {==}), h))

def filled_9(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_9(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, I, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w):
  capped_9(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, I, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w, Pf.rounds_9.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, I, S, O, x, y, z, j, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, step, sf, w, k, {==}, {==}))

def Filled_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{7n}, Game.West{}, 14n, 2n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, On.Bt{b, low, n}, S, O, x, y, z, j, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, Fe.belt_of(r), S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)} : G.Fill}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, e: Pf.End_7(6n, tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, S, O, x, y, z, j, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, step, w)) -> Filled_7(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.West{}, 14n, 1n, 2n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, On.Bt{b, low, n}, S, O, x, y, z, j, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, Fe.belt_of(r), S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, Fe.belt_of(r), S, O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), 0n)} : G.Fill}; {==}), h))

def filled_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_7(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w):
  capped_7(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, S, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w, Pf.rounds_7.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, S, O, x, y, z, j, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, step, sf, w, k, {==}, {==}))

def Filled_10(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{10n}, Game.North{}, 15n, 3n, R.Rate{M.ones(came), 0n}}, Pa.parts(tm, late, ca, cb), t, level, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, On.Bt{b, low, n}, O, x, y, z, j, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, Fe.belt_of(r), O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 10n, todo), 0n)} : G.Fill}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_10(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, e: Pf.End_10(6n, tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, O, x, y, z, j, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, step, w)) -> Filled_10(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Pa.parts(tm, late, ca, cb), t, Some{10n}, Game.North{}, 15n, 1n, 3n, G.Fill{Nat.add(M.ones(came), level), 0n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, On.Bt{b, low, n}, O, x, y, z, j, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, Fe.belt_of(r), O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 10n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, Fe.belt_of(r), O, x, y, z, j, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 10n, todo), 0n)} : G.Fill}; {==}), h))

def filled_10(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_10(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w):
  capped_10(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, O, x, y, z, j, todo, b, low, n, level, came, rs, step, w, Pf.rounds_10.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, O, x, y, z, j, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, step, sf, w, k, {==}, {==}))

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 17n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 68n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.K{68n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{17n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{17n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), o, s], (h, (h, (go, Unit{}))), {==})

def ord_woke_8(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, +vc: Nat, +vl: Nat, +vi: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(68n, Nil{}, todo, ua, ub, uc, ul, ui, us, uo, vc, vl, vi, vs, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(68n, Nil{}, M.wake(woke, 8n, todo), ua, ub, Nat.add(uc, M.ones(woke)), ul, ui, us, uo, Nat.add(vc, M.ones(woke)), vl, vi, vs, vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hc, r2) = r1
  (hl, r3) = r2
  (hi, r4) = r3
  (hs, r5) = r4
  (ho, r6) = r5
  (hp, rz) = r6
  (hr, hf) = rz
  +room = {Or.room_wake(woke, 8n, Nil{}, todo, s, s2, 17n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 8n, todo), s2, 17n)}
  (Or.none_more(Tu.Of{0n}, woke, 8n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 8n, Nil{}, todo, 1n, ub, {==}, hb), (Or.one_more(woke, 8n, Nil{}, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 8n, Nil{}, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 8n, Nil{}, todo, vi, ui, {==}, hi), (Or.none_more(Tu.Of{10n}, woke, 8n, Nil{}, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{11n}, woke, 8n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{17n}, woke, 8n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 8n, todo), s2, o, room, go))))))))))

def ord_woke_9(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, +vc: Nat, +vl: Nat, +vi: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(68n, Nil{}, todo, ua, ub, uc, ul, ui, us, uo, vc, vl, vi, vs, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(68n, Nil{}, M.wake(woke, 9n, todo), ua, ub, uc, Nat.add(ul, M.ones(woke)), ui, us, uo, vc, Nat.add(vl, M.ones(woke)), vi, vs, vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hc, r2) = r1
  (hl, r3) = r2
  (hi, r4) = r3
  (hs, r5) = r4
  (ho, r6) = r5
  (hp, rz) = r6
  (hr, hf) = rz
  +room = {Or.room_wake(woke, 9n, Nil{}, todo, s, s2, 17n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 9n, todo), s2, 17n)}
  (Or.none_more(Tu.Of{0n}, woke, 9n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 9n, Nil{}, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{8n}, woke, 9n, Nil{}, todo, vc, uc, {==}, hc), (Or.one_more(woke, 9n, Nil{}, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 9n, Nil{}, todo, vi, ui, {==}, hi), (Or.none_more(Tu.Of{10n}, woke, 9n, Nil{}, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{11n}, woke, 9n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{17n}, woke, 9n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 9n, todo), s2, o, room, go))))))))))

def ord_woke_7(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, +vc: Nat, +vl: Nat, +vi: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(68n, Nil{}, todo, ua, ub, uc, ul, ui, us, uo, vc, vl, vi, vs, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(68n, Nil{}, M.wake(woke, 7n, todo), ua, ub, uc, ul, Nat.add(ui, M.ones(woke)), us, uo, vc, vl, Nat.add(vi, M.ones(woke)), vs, vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hc, r2) = r1
  (hl, r3) = r2
  (hi, r4) = r3
  (hs, r5) = r4
  (ho, r6) = r5
  (hp, rz) = r6
  (hr, hf) = rz
  +room = {Or.room_wake(woke, 7n, Nil{}, todo, s, s2, 17n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 7n, todo), s2, 17n)}
  (Or.none_more(Tu.Of{0n}, woke, 7n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 7n, Nil{}, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{8n}, woke, 7n, Nil{}, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 7n, Nil{}, todo, vl, ul, {==}, hl), (Or.one_more(woke, 7n, Nil{}, todo, vi, ui, {==}, hi), (Or.none_more(Tu.Of{10n}, woke, 7n, Nil{}, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{11n}, woke, 7n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{17n}, woke, 7n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 7n, todo), s2, o, room, go))))))))))

def ord_woke_10(+woke: Bool, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, +vc: Nat, +vl: Nat, +vi: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(68n, Nil{}, todo, ua, ub, uc, ul, ui, us, uo, vc, vl, vi, vs, vo, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(68n, Nil{}, M.wake(woke, 10n, todo), ua, ub, uc, ul, ui, Nat.add(us, M.ones(woke)), uo, vc, vl, vi, Nat.add(vs, M.ones(woke)), vo, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hc, r2) = r1
  (hl, r3) = r2
  (hi, r4) = r3
  (hs, r5) = r4
  (ho, r6) = r5
  (hp, rz) = r6
  (hr, hf) = rz
  +room = {Or.room_wake(woke, 10n, Nil{}, todo, s, s2, 17n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 10n, todo), s2, 17n)}
  (Or.none_more(Tu.Of{0n}, woke, 10n, Nil{}, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 10n, Nil{}, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{8n}, woke, 10n, Nil{}, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 10n, Nil{}, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 10n, Nil{}, todo, vi, ui, {==}, hi), (Or.one_more(woke, 10n, Nil{}, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{11n}, woke, 10n, Nil{}, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{17n}, woke, 10n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 10n, todo), s2, o, room, go))))))))))
