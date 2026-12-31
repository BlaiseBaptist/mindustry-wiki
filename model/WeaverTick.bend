import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraCredit.bend as Cr
import ./WeaverFeed.bend as Fe
import ./WeaverFill.bend as Fi
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./WeaverLoop.bend as Lo
import ./WeaverOne.bend as On
import ./WeaverOrder.bend as Or
import ./WeaverSteps.bend as Se
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./WeaverStep.bend as St
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# One whole tick of the 4x2 of WeaverOne.bend keeps the invariant: the supply, the
# update loop, and the order for the next tick.
# Written by explore/phase/gen_tick.py and fill.py.

def feeds(+c0: Bool, +c1: Bool) -> +List<G.Feed>:
  [G.Feed{Some{2n}, Game.East{}, 5n, 0n, R.Rate{M.ones(c0), 0n}}, G.Feed{Some{1n}, Game.East{}, 6n, 1n, R.Rate{M.ones(c1), 0n}}]

def Filled_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{2n}, Game.East{}, 5n, 0n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{b, low, n}, x, y, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, p, tn}, S, O, Fe.belt_of(r), x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, g, wt, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, e: Fe.End_2(6n, tm, late, codes, t, a, s, p, tn, S, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most, g, wt)) -> Filled_2(tm, late, codes, t, a, s, p, tn, S, O, x, y, todo, b, low, n, level, came, rs, most, g, wt):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 5n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{b, low, n}, x, y, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a, s, p, tn}, S, O, Fe.belt_of(r), x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, p, tn}, S, O, Fe.belt_of(r), x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)} : G.Fill}; {==}), w))

def filled_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +g: Nat, +sk: M.Yes(St.pages_step(rs, rs, g)), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_2(tm, late, codes, t, a, s, p, tn, S, O, x, y, todo, b, low, n, level, came, rs, most, g, wt):
  capped_2(tm, late, codes, t, a, s, p, tn, S, O, x, y, todo, b, low, n, level, came, rs, most, g, wt, Fe.rounds_2.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a, s, p, tn, S, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, g, sk, wt, k, {==}, {==}))

def Filled_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{1n}, Game.East{}, 6n, 1n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a, s, p, tn}, On.Bt{b, low, n}, O, L, x, y, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, p, tn}, Fe.belt_of(r), O, L, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, g, wt, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, e: Fe.End_1(6n, tm, late, codes, t, a, s, p, tn, O, L, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most, g, wt)) -> Filled_1(tm, late, codes, t, a, s, p, tn, O, L, x, y, todo, b, low, n, level, came, rs, most, g, wt):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 6n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a, s, p, tn}, On.Bt{b, low, n}, O, L, x, y, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a, s, p, tn}, Fe.belt_of(r), O, L, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, p, tn}, Fe.belt_of(r), O, L, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)} : G.Fill}; {==}), w))

def filled_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +g: Nat, +sk: M.Yes(St.pages_step(rs, rs, g)), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_1(tm, late, codes, t, a, s, p, tn, O, L, x, y, todo, b, low, n, level, came, rs, most, g, wt):
  capped_1(tm, late, codes, t, a, s, p, tn, O, L, x, y, todo, b, low, n, level, came, rs, most, g, wt, Fe.rounds_1.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a, s, p, tn, O, L, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, g, sk, wt, k, {==}, {==}))

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 7n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 32n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.K{32n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{7n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{7n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), o, s], (h, (h, (go, Unit{}))), {==})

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
      M.Both({Nat.add(Or.awake(n), M.ones(Fe.woke(k, n))) == Or.awake(n2) : Nat}, T.Le(Nat.add(M.ones(Fe.woke(k, n)), Or.slept(n2)), Or.slept(n)))

def woke_counts(x: Fe.Fr, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, went: Fe.Went(rs, most, g, wt, level, b, low, n, x)) -> Woke(x, n):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, op) = went
      (e1, r1) = e
      (e2, r2) = r1
      (e3, f4) = r2
      +e4 = {f4 : {n2 == n : Nat}}
      ((%Equal.sym(Nat, n2, n, e4) : {Nat.add(Or.awake(n), 0n) == Or.awake(_) : Nat}; A.add_zero(Or.awake(n))),
        (%Equal.sym(Nat, n2, n, e4) : T.Le(Or.slept(_), Or.slept(n)); A.le_refl(Or.slept(n))))
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, op) = went
      (e1, r1) = e
      (cs, r2) = r1
      (kk, f4) = r2
      +e4 = {f4 : {n2 == 0n : Nat}}
      ((%Equal.sym(Nat, n2, 0n, e4) : {Nat.add(Or.awake(n), Or.slept(n)) == Or.awake(_) : Nat}; not_plus(Nat.is_eq(n, 60n))),
        (%Equal.sym(Nat, n2, 0n, e4) : T.Le(Nat.add(Or.slept(n), Or.slept(_)), Or.slept(n)); A.le_of_eq(Nat.add(Or.slept(n), 0n), Or.slept(n), A.add_zero(Or.slept(n)))))

def ord_woke_2(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(32n, Nil{}, todo, u0, u1, u2, u3, v1, v2, v3, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(32n, Nil{}, M.wake(woke, 2n, todo), u0, u1, Nat.add(u2, M.ones(woke)), u3, v1, Nat.add(v2, M.ones(woke)), v3, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  +room = {Or.room_wake(woke, 2n, Nil{}, todo, s, s2, 7n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 2n, todo), s2, 7n)}
  (Or.none_more(Tu.Of{0n}, woke, 2n, Nil{}, todo, 1n, u0, {==}, h0), (Or.none_more(Tu.Of{1n}, woke, 2n, Nil{}, todo, v1, u1, {==}, h1), (Or.one_more(woke, 2n, Nil{}, todo, v2, u2, {==}, h2), (Or.none_more(Tu.Of{3n}, woke, 2n, Nil{}, todo, v3, u3, {==}, h3), (Or.none_more(Tu.Past{8n}, woke, 2n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 2n, todo), s2, o, room, go)))))))

def ord_woke_1(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(32n, Nil{}, todo, u0, u1, u2, u3, v1, v2, v3, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(32n, Nil{}, M.wake(woke, 1n, todo), u0, Nat.add(u1, M.ones(woke)), u2, u3, Nat.add(v1, M.ones(woke)), v2, v3, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  +room = {Or.room_wake(woke, 1n, Nil{}, todo, s, s2, 7n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 1n, todo), s2, 7n)}
  (Or.none_more(Tu.Of{0n}, woke, 1n, Nil{}, todo, 1n, u0, {==}, h0), (Or.one_more(woke, 1n, Nil{}, todo, v1, u1, {==}, h1), (Or.none_more(Tu.Of{2n}, woke, 1n, Nil{}, todo, v2, u2, {==}, h2), (Or.none_more(Tu.Of{3n}, woke, 1n, Nil{}, todo, v3, u3, {==}, h3), (Or.none_more(Tu.Past{8n}, woke, 1n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 1n, todo), s2, o, room, go)))))))

