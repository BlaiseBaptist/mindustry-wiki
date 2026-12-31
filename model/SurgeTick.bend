import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Oc
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./SurgeBeat.bend as Be
import ./SurgeFeed.bend as Fe
import ./SurgeFill.bend as Fi
import ./SurgeInv.bend as Iv
import ./SurgeLoop.bend as Lo
import ./SurgeOne.bend as On
import ./SurgeOrder.bend as Or
import ./SurgeSoft.bend as Sf
import ./SurgeSteps.bend as Se
import ./Timing.bend as T

# The start of a tick of the 5x3 of SurgeOne.bend: each feed's rounds, and the
# update order after a feed woke its belt.
# Written by explore/surge/gen/gen_tick.py and fill.py.

def feeds(+c1: Bool, +c2: Bool, +c3: Bool, +c4: Bool) -> +List<G.Feed>:
  [G.Feed{Some{1n}, Game.East{}, 7n, 0n, R.Rate{M.ones(c1), 0n}}, G.Feed{Some{2n}, Game.East{}, 8n, 1n, R.Rate{M.ones(c2), 0n}}, G.Feed{Some{3n}, Game.West{}, 9n, 2n, R.Rate{M.ones(c3), 0n}}, G.Feed{Some{4n}, Game.West{}, 10n, 3n, R.Rate{M.ones(c4), 0n}}]

def Filled_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{1n}, Game.East{}, 7n, 0n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, Fe.belt_of(r), B2, B3, B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)} : G.Fill}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, e: Fe.End_1(6n, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, step, w)) -> Filled_1(tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 7n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, Fe.belt_of(r), B2, B3, B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, Fe.belt_of(r), B2, B3, B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)} : G.Fill}; {==}), h))

def filled_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_1(tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w):
  capped_1(tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w, Fe.rounds_1.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, step, sf, w, k, {==}, {==}))

def Filled_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{2n}, Game.East{}, 8n, 1n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, Fe.belt_of(r), B3, B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)} : G.Fill}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, e: Fe.End_2(6n, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, step, w)) -> Filled_2(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 8n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, Fe.belt_of(r), B3, B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, Fe.belt_of(r), B3, B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)} : G.Fill}; {==}), h))

def filled_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_2(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w):
  capped_2(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w, Fe.rounds_2.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, step, sf, w, k, {==}, {==}))

def Filled_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{3n}, Game.West{}, 9n, 2n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, Fe.belt_of(r), B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 3n, todo), 0n)} : G.Fill}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, e: Fe.End_3(6n, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, step, w)) -> Filled_3(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, 9n, 1n, 2n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, Fe.belt_of(r), B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 3n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, Fe.belt_of(r), B4, O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 3n, todo), 0n)} : G.Fill}; {==}), h))

def filled_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_3(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w):
  capped_3(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w, Fe.rounds_3.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, step, sf, w, k, {==}, {==}))

def Filled_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{4n}, Game.West{}, 10n, 3n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, Fe.belt_of(r), O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 4n, todo), 0n)} : G.Fill}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, e: Fe.End_4(6n, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, step, w)) -> Filled_4(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, 10n, 1n, 3n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, Fe.belt_of(r), O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 4n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, Fe.belt_of(r), O, x1, x2, x3, x4, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 4n, todo), 0n)} : G.Fill}; {==}), h))

def filled_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_4(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w):
  capped_4(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, todo, b, low, n, level, came, rs, step, w, Fe.rounds_4.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, step, sf, w, k, {==}, {==}))

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Oc.Room(Nil{}, todo, s, 11n), +go: T.Le(o, 1n)) -> Oc.Fuel(todo, o, 48n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.K{48n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{11n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{11n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), o, s], (h, (h, (go, Unit{}))), {==})

def not_plus(c: Bool) -> {Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

# The belt is awake or asleep, before and after its feed.
def Woke(x: Fe.Fr, +n: Nat) -> Data:
  match x:
    case Fe.Fr{lv, count, b2, low2, +n2, +k}:
      M.Both({Nat.add(Oc.awake(n), M.ones(Fe.woke(k, n))) == Oc.awake(n2) : Nat}, T.Le(Nat.add(M.ones(Fe.woke(k, n)), Oc.slept(n2)), Oc.slept(n)))

def woke_counts(x: Fe.Fr, +rs: +List<Ta.Page>, +step: Nat, +w: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, went: Fe.Went(rs, step, w, level, b, low, n, x)) -> Woke(x, n):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, op) = went
      (e1, r1) = e
      (e2, r2) = r1
      (e3, f4) = r2
      +e4 = {f4 : {n2 == n : Nat}}
      ((%Equal.sym(Nat, n2, n, e4) : {Nat.add(Oc.awake(n), 0n) == Oc.awake(_) : Nat}; A.add_zero(Oc.awake(n))),
        (%Equal.sym(Nat, n2, n, e4) : T.Le(Oc.slept(_), Oc.slept(n)); A.le_refl(Oc.slept(n))))
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, op) = went
      (e1, r1) = e
      (cs, r2) = r1
      (kk, f4) = r2
      +e4 = {f4 : {n2 == 0n : Nat}}
      ((%Equal.sym(Nat, n2, 0n, e4) : {Nat.add(Oc.awake(n), Oc.slept(n)) == Oc.awake(_) : Nat}; not_plus(Nat.is_eq(n, 60n))),
        (%Equal.sym(Nat, n2, 0n, e4) : T.Le(Nat.add(Oc.slept(n), Oc.slept(_)), Oc.slept(n)); A.le_of_eq(Nat.add(Oc.slept(n), 0n), Oc.slept(n), A.add_zero(Oc.slept(n)))))

def ord_woke_1(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(48n, Nil{}, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(48n, Nil{}, M.wake(woke, 1n, todo), u0, Nat.add(u1, M.ones(woke)), u2, u3, u4, u5, Nat.add(v1, M.ones(woke)), v2, v3, v4, v5, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (+hr, hf) = r6
  +room = {Oc.room_wake(woke, 1n, Nil{}, todo, s, s2, 11n, hr, gs) : Oc.Room(Nil{}, M.wake(woke, 1n, todo), s2, 11n)}
  (Oc.none_more(Tu.Of{0n}, woke, 1n, Nil{}, todo, 1n, u0, {==}, h0), (Oc.one_more(woke, 1n, Nil{}, todo, v1, u1, {==}, h1), (Oc.none_more(Tu.Of{2n}, woke, 1n, Nil{}, todo, v2, u2, {==}, h2), (Oc.none_more(Tu.Of{3n}, woke, 1n, Nil{}, todo, v3, u3, {==}, h3), (Oc.none_more(Tu.Of{4n}, woke, 1n, Nil{}, todo, v4, u4, {==}, h4), (Oc.none_more(Tu.Of{5n}, woke, 1n, Nil{}, todo, v5, u5, {==}, h5), (Oc.none_more(Tu.Past{12n}, woke, 1n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 1n, todo), s2, o, room, go)))))))))

def ord_woke_2(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(48n, Nil{}, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(48n, Nil{}, M.wake(woke, 2n, todo), u0, u1, Nat.add(u2, M.ones(woke)), u3, u4, u5, v1, Nat.add(v2, M.ones(woke)), v3, v4, v5, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (+hr, hf) = r6
  +room = {Oc.room_wake(woke, 2n, Nil{}, todo, s, s2, 11n, hr, gs) : Oc.Room(Nil{}, M.wake(woke, 2n, todo), s2, 11n)}
  (Oc.none_more(Tu.Of{0n}, woke, 2n, Nil{}, todo, 1n, u0, {==}, h0), (Oc.none_more(Tu.Of{1n}, woke, 2n, Nil{}, todo, v1, u1, {==}, h1), (Oc.one_more(woke, 2n, Nil{}, todo, v2, u2, {==}, h2), (Oc.none_more(Tu.Of{3n}, woke, 2n, Nil{}, todo, v3, u3, {==}, h3), (Oc.none_more(Tu.Of{4n}, woke, 2n, Nil{}, todo, v4, u4, {==}, h4), (Oc.none_more(Tu.Of{5n}, woke, 2n, Nil{}, todo, v5, u5, {==}, h5), (Oc.none_more(Tu.Past{12n}, woke, 2n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 2n, todo), s2, o, room, go)))))))))

def ord_woke_3(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(48n, Nil{}, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(48n, Nil{}, M.wake(woke, 3n, todo), u0, u1, u2, Nat.add(u3, M.ones(woke)), u4, u5, v1, v2, Nat.add(v3, M.ones(woke)), v4, v5, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (+hr, hf) = r6
  +room = {Oc.room_wake(woke, 3n, Nil{}, todo, s, s2, 11n, hr, gs) : Oc.Room(Nil{}, M.wake(woke, 3n, todo), s2, 11n)}
  (Oc.none_more(Tu.Of{0n}, woke, 3n, Nil{}, todo, 1n, u0, {==}, h0), (Oc.none_more(Tu.Of{1n}, woke, 3n, Nil{}, todo, v1, u1, {==}, h1), (Oc.none_more(Tu.Of{2n}, woke, 3n, Nil{}, todo, v2, u2, {==}, h2), (Oc.one_more(woke, 3n, Nil{}, todo, v3, u3, {==}, h3), (Oc.none_more(Tu.Of{4n}, woke, 3n, Nil{}, todo, v4, u4, {==}, h4), (Oc.none_more(Tu.Of{5n}, woke, 3n, Nil{}, todo, v5, u5, {==}, h5), (Oc.none_more(Tu.Past{12n}, woke, 3n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 3n, todo), s2, o, room, go)))))))))

def ord_woke_4(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(48n, Nil{}, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(48n, Nil{}, M.wake(woke, 4n, todo), u0, u1, u2, u3, Nat.add(u4, M.ones(woke)), u5, v1, v2, v3, Nat.add(v4, M.ones(woke)), v5, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (+hr, hf) = r6
  +room = {Oc.room_wake(woke, 4n, Nil{}, todo, s, s2, 11n, hr, gs) : Oc.Room(Nil{}, M.wake(woke, 4n, todo), s2, 11n)}
  (Oc.none_more(Tu.Of{0n}, woke, 4n, Nil{}, todo, 1n, u0, {==}, h0), (Oc.none_more(Tu.Of{1n}, woke, 4n, Nil{}, todo, v1, u1, {==}, h1), (Oc.none_more(Tu.Of{2n}, woke, 4n, Nil{}, todo, v2, u2, {==}, h2), (Oc.none_more(Tu.Of{3n}, woke, 4n, Nil{}, todo, v3, u3, {==}, h3), (Oc.one_more(woke, 4n, Nil{}, todo, v4, u4, {==}, h4), (Oc.none_more(Tu.Of{5n}, woke, 4n, Nil{}, todo, v5, u5, {==}, h5), (Oc.none_more(Tu.Past{12n}, woke, 4n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 4n, todo), s2, o, room, go)))))))))

