import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraCredit.bend as Cr
import ./PyraFeed.bend as Fe
import ./PyraFill.bend as Fi
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSteps.bend as Se
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# One whole tick of the 4x2 of PyraOne.bend keeps the invariant: the supply, the
# update loop, and the order for the next tick.
# Written by explore/pyratite/gen_tick.py and fill.py.

def feeds(+c0: Bool, +c1: Bool, +c2: Bool) -> +List<G.Feed>:
  [G.Feed{Some{5n}, Game.East{}, 7n, 0n, R.Rate{M.ones(c0), 0n}}, G.Feed{Some{1n}, Game.East{}, 8n, 1n, R.Rate{M.ones(c1), 0n}}, G.Feed{Some{6n}, Game.South{}, 9n, 2n, R.Rate{M.ones(c2), 0n}}]

def Filled_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{5n}, Game.East{}, 7n, 0n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, S, O, Fe.belt_of(r), C, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 5n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, e: Fe.End_5(6n, tm, late, codes, t, a, s, c, p, tn, S, O, C, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_5(tm, late, codes, t, a, s, c, p, tn, S, O, C, x, y, z, todo, b, low, n, level, came, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{5n}, Game.East{}, 7n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, S, O, Fe.belt_of(r), C, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 5n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, S, O, Fe.belt_of(r), C, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 5n, todo), 0n)} : G.Fill}; {==}), w))

def filled_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_5(tm, late, codes, t, a, s, c, p, tn, S, O, C, x, y, z, todo, b, low, n, level, came, rs, most):
  capped_5(tm, late, codes, t, a, s, c, p, tn, S, O, C, x, y, z, todo, b, low, n, level, came, rs, most, Fe.rounds_5.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a, s, c, p, tn, S, O, C, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

def Filled_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{1n}, Game.East{}, 8n, 1n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, Fe.belt_of(r), O, L, C, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, e: Fe.End_1(6n, tm, late, codes, t, a, s, c, p, tn, O, L, C, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_1(tm, late, codes, t, a, s, c, p, tn, O, L, C, x, y, z, todo, b, low, n, level, came, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 8n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, Fe.belt_of(r), O, L, C, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, Fe.belt_of(r), O, L, C, x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)} : G.Fill}; {==}), w))

def filled_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_1(tm, late, codes, t, a, s, c, p, tn, O, L, C, x, y, z, todo, b, low, n, level, came, rs, most):
  capped_1(tm, late, codes, t, a, s, c, p, tn, O, L, C, x, y, z, todo, b, low, n, level, came, rs, most, Fe.rounds_1.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a, s, c, p, tn, O, L, C, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

def Filled_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{6n}, Game.South{}, 9n, 2n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, S, O, L, Fe.belt_of(r), x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, e: Fe.End_6(6n, tm, late, codes, t, a, s, c, p, tn, S, O, L, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_6(tm, late, codes, t, a, s, c, p, tn, S, O, L, x, y, z, todo, b, low, n, level, came, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{6n}, Game.South{}, 9n, 1n, 2n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, S, O, L, Fe.belt_of(r), x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), On.work(On.Mx{a, s, c, p, tn}, S, O, L, Fe.belt_of(r), x, y, z, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)} : G.Fill}; {==}), w))

def filled_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_6(tm, late, codes, t, a, s, c, p, tn, S, O, L, x, y, z, todo, b, low, n, level, came, rs, most):
  capped_6(tm, late, codes, t, a, s, c, p, tn, S, O, L, x, y, z, todo, b, low, n, level, came, rs, most, Fe.rounds_6.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, a, s, c, p, tn, S, O, L, x, y, z, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 9n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 44n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.K{44n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{9n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{9n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), o, s], (h, (h, (go, Unit{}))), {==})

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

def woke_counts(x: Fe.Fr, +rs: +List<Ta.Page>, +most: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, went: Fe.Went(rs, most, level, b, low, n, x)) -> Woke(x, n):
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

def ord_woke_5(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(44n, Nil{}, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(44n, Nil{}, M.wake(woke, 5n, todo), u0, u1, u3, Nat.add(u5, M.ones(woke)), u6, v1, v3, Nat.add(v5, M.ones(woke)), v6, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  +room = {Or.room_wake(woke, 5n, Nil{}, todo, s, s2, 9n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 5n, todo), s2, 9n)}
  (Or.none_more(Tu.Of{0n}, woke, 5n, Nil{}, todo, 1n, u0, {==}, h0), (Or.none_more(Tu.Of{1n}, woke, 5n, Nil{}, todo, v1, u1, {==}, h1), (Or.none_more(Tu.Of{3n}, woke, 5n, Nil{}, todo, v3, u3, {==}, h3), (Or.one_more(woke, 5n, Nil{}, todo, v5, u5, {==}, h5), (Or.none_more(Tu.Of{6n}, woke, 5n, Nil{}, todo, v6, u6, {==}, h6), (Or.none_more(Tu.Past{11n}, woke, 5n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 5n, todo), s2, o, room, go))))))))

def ord_woke_1(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(44n, Nil{}, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(44n, Nil{}, M.wake(woke, 1n, todo), u0, Nat.add(u1, M.ones(woke)), u3, u5, u6, Nat.add(v1, M.ones(woke)), v3, v5, v6, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  +room = {Or.room_wake(woke, 1n, Nil{}, todo, s, s2, 9n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 1n, todo), s2, 9n)}
  (Or.none_more(Tu.Of{0n}, woke, 1n, Nil{}, todo, 1n, u0, {==}, h0), (Or.one_more(woke, 1n, Nil{}, todo, v1, u1, {==}, h1), (Or.none_more(Tu.Of{3n}, woke, 1n, Nil{}, todo, v3, u3, {==}, h3), (Or.none_more(Tu.Of{5n}, woke, 1n, Nil{}, todo, v5, u5, {==}, h5), (Or.none_more(Tu.Of{6n}, woke, 1n, Nil{}, todo, v6, u6, {==}, h6), (Or.none_more(Tu.Past{11n}, woke, 1n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 1n, todo), s2, o, room, go))))))))

def ord_woke_6(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(44n, Nil{}, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(44n, Nil{}, M.wake(woke, 6n, todo), u0, u1, u3, u5, Nat.add(u6, M.ones(woke)), v1, v3, v5, Nat.add(v6, M.ones(woke)), s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  +room = {Or.room_wake(woke, 6n, Nil{}, todo, s, s2, 9n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 6n, todo), s2, 9n)}
  (Or.none_more(Tu.Of{0n}, woke, 6n, Nil{}, todo, 1n, u0, {==}, h0), (Or.none_more(Tu.Of{1n}, woke, 6n, Nil{}, todo, v1, u1, {==}, h1), (Or.none_more(Tu.Of{3n}, woke, 6n, Nil{}, todo, v3, u3, {==}, h3), (Or.none_more(Tu.Of{5n}, woke, 6n, Nil{}, todo, v5, u5, {==}, h5), (Or.one_more(woke, 6n, Nil{}, todo, v6, u6, {==}, h6), (Or.none_more(Tu.Past{11n}, woke, 6n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 6n, todo), s2, o, room, go))))))))

