import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiCruBelt.bend as Be
import ./MultiDuoFill.bend as Fi
import ./MultiDuoRounds.bend as Fe
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiPairFeed.bend as Fd
import ./MultiPairLoop.bend as Lc
import ./MultiPairOne.bend as D
import ./MultiPairOrder.bend as Or
import ./MultiPairSteps.bend as Sd
import ./MultiPairTurnA.bend as Ta1
import ./MultiPairTurnB.bend as Tb1
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./MultiTick.bend as Tk
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the 6x4 with two multi-presses (MultiPairOne.bend): coal may come,
# each press has its turn, then the belts. Here the state between two ticks and the
# feed. Written by explore/multi/gen_pair_tick.py and fill.py.

# ---- What the numbers must be ----

def Nums(+N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat) -> Data:
  M.Both(T.Le(N, Nat.mul(2n, D)), M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(5n, N), q), M.Both(T.Le(Nat.mul(15n, N), Nat.mul(5n, q)), M.Both(T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(45n, q), 0n)),
    M.Both(T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), M.Both(T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), 0n))), top))))))))


# ---- The state between two ticks ----

# ca, ra of press A, cb, rb of B: its craft ends within 1 + c ticks of work and not in
# the next r of them.
type Id is Data:
  Id{a0: Nat, p0: U32, t0: Nat, a1: Nat, p1: U32, t1: Nat, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat, rest: +List<Nat>, lag: Nat, ca: Nat, ra: Nat, cb: Nat, rb: Nat, level: Nat}

def state_of(u: Id, clock: Nat, warm: Bool) -> G.State:
  match u:
    case Id{a0, p0, t0, a1, p1, t1, O, Q, C, z, rest, lag, ca, ra, cb, rb, level}:
      G.State{D.cells(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, C, z), 0n <> (1n <> rest), [level], clock, warm, False{}}

def lag_of(u: Id) -> Nat:
  match u:
    case Id{a0, p0, t0, a1, p1, t1, O, Q, C, z, rest, lag, ca, ra, cb, rb, level}:
      lag

def left_of(u: Id, +D: Nat) -> Nat:
  match u:
    case Id{a0, p0, t0, a1, p1, t1, O, Q, C, z, rest, lag, ca, ra, cb, rb, level}:
      Nat.add(Nat.mul(1n+ca, D), Nat.mul(1n+cb, D))

def out_of(u: Id) -> Nat:
  match u:
    case Id{a0, p0, t0, a1, p1, t1, O, Q, C, z, rest, lag, ca, ra, cb, rb, level}:
      Nat.add(Lo.held(O), Lo.held(Q))

# The invariant between two ticks. g: what the supply owes.
def Quiet(u: Id, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat) -> Data:
  match u:
    case Id{+a0, +p0, +t0, +a1, +p1, +t1, +O, +Q, +C, +z, +rest, +lag, +ca, +ra, +cb, +rb, +level}:
      M.Both(Be.In_b(C, rs, N, q, 0n, Cr.credit(level, g, q, ew), Nat.add(Nat.mul(1n+ca, D), Nat.mul(1n+cb, D)), lag, Nat.add(a0, a1), 0n), M.Both(M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), M.Both(M.Both(Ou.Out_b(O, ro, ra, 0n), Ou.Out_b(Q, ro, rb, 0n)),
        M.Both(M.Both(M.Both(Ck.Wound(tm, 1n+ca, ra, p0), T.Le(1n+ca, 30n)), M.Both(Ck.Wound(tm, 1n+cb, rb, p1), T.Le(1n+cb, 30n))), M.Both(Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C)), M.Both(T.Le(lag, top), T.Le(Cr.credit(level, g, q, ew), Nat.mul(5n, q))))))))

def plant(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +came: Bool) -> G.Plant:
  G.Plant{D.parts(tm, late, na, nb), [G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.Rate{M.ones(came), 0n}}], nm}

# The books of a tick.
def Books(+u: Id, +u2: Id, +sold: Nat, +N: Nat, +D: Nat, +V: Nat) -> Data:
  T.Le(Nat.add(Nat.add(lag_of(u), N), Nat.add(Nat.mul(out_of(u), V), left_of(u2, D))), Nat.add(lag_of(u2), Nat.add(left_of(u, D), Nat.mul(Nat.add(sold, out_of(u2)), V))))

def Next(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +came: Bool, +u: Id, +clock: Nat, +warm: Bool, +g: Nat) -> Data:
  Sigma<&2, &2, Id, u2 => Sigma<&2, &2, Nat, sold => M.Both({G.tick(plant(tm, late, na, nb, nm, came), state_of(u, clock, warm)) == G.After{state_of(u2, B.later(clock), True{}), sold} : G.After},
    M.Both(Quiet(u2, tm, late, na, nb, nm, rs, ro, N, D, q, V, top, ew, gn, gp, Tk.owes(Tk.lev(G.tick(plant(tm, late, na, nb, nm, came), state_of(u, clock, warm))), gn, gp, came, g)), Books(u, u2, sold, N, D, V)))>>

# ---- The order ----

def wake_past(w: Bool, +i: Nat, +rest: +List<Nat>) -> {M.wake(w, i, 0n <> (1n <> rest)) == 0n <> (1n <> M.wake(w, i, rest)) : +List<Nat>}:
  match w:
    case True{}:
      {==}
    case False{}:
      {==}

def ord_fed(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n4: Nat, +n5: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{}, rest, n4, n5, n)) -> Or.Ord(Nil{}, M.wake(Fe.woke(Fe.went(x), n), 6n, rest), n4, n5, Lo.nap(Fe.belt_of(x))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{}, rest, n4, n5, _)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 6n, rest), n4, n5, _)
      Or.ord_wake_6(Nil{}, rest, n4, n5, n, or)

def room_back(+ds: +List<Nat>, +s: Nat, +h: Po.Room(ds, Nil{}, s, 6n)) -> Po.Room(Nil{}, List.reverse.go(&2, Nat, ds, Nil{}), s, 6n):
  %Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Each{}), Nat.add(Tu.tally(ds, Tu.Each{}), 0n), Tk.tally_back(ds, Tu.Each{})) : T.Le(Nat.add(0n, Nat.add(_, s)), 6n)
  +l = {Tu.tally(ds, Tu.Each{}) : Nat}
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, T.K{6n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{6n}}], [Tu.tally(ds, Tu.Each{}), s], (h, Unit{}), {==})

def ord_back(+ds: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, or: Or.Ord(ds, Nil{}, n4, n5, n6)) -> Or.Ord(Nil{}, List.reverse.go(&2, Nat, ds, Nil{}), n4, n5, n6):
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  (c4, r4) = r3
  (c5, r5) = r4
  (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{4n}), Nat.add(Tu.tally(ds, Tu.Of{4n}), 0n), Po.awake(n4), Tk.tally_back(ds, Tu.Of{4n}), c0), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{5n}), Nat.add(Tu.tally(ds, Tu.Of{5n}), 0n), Po.awake(n5), Tk.tally_back(ds, Tu.Of{5n}), c1), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{6n}), Nat.add(Tu.tally(ds, Tu.Of{6n}), 0n), Po.awake(n6), Tk.tally_back(ds, Tu.Of{6n}), c2), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{0n}), Nat.add(Tu.tally(ds, Tu.Of{0n}), 0n), 0n, Tk.tally_back(ds, Tu.Of{0n}), c3), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{1n}), Nat.add(Tu.tally(ds, Tu.Of{1n}), 0n), 0n, Tk.tally_back(ds, Tu.Of{1n}), c4), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Past{10n}), Nat.add(Tu.tally(ds, Tu.Past{10n}), 0n), 0n, Tk.tally_back(ds, Tu.Past{10n}), c5), room_back(ds, Nat.add(Po.slept(n4), Nat.add(Po.slept(n5), Po.slept(n6))), r5)))))))

def few_room(+l: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.add(l, s)), 6n)) -> T.Le(l, 38n):
  T.lin(T.Claim{T.V{0n}, T.K{38n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}, T.K{6n}}], [l, s], (h, Unit{}), {==})

def few_left(+rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, or: Or.Ord(Nil{}, rest, n4, n5, n6)) -> T.Le(Tu.tally(rest, Tu.Each{}), 38n):
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  (c4, r4) = r3
  (c5, r5) = r4
  few_room(Tu.tally(rest, Tu.Each{}), Nat.add(Po.slept(n4), Nat.add(Po.slept(n5), Po.slept(n6))), r5)

# ---- The feed ----

# The whole tick is the feed, the turns and the loop.
def tick_is(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +clock: Nat, +warm: Bool, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +O: On.Bt, +Q: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +z: Nat, +rest: +List<Nat>, +lag: Nat, +ca: Nat, +ra: Nat, +cb: Nat, +rb: Nat, +level: Nat, +x: Fe.Fr, +h: {G.fill.go(6n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), Some{6n}, Game.South{}, 7n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z, Nil{}, 0n <> (1n <> rest), 0n)}) == G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> (1n <> rest)), 0n)} : G.Fill}) -> {G.tick(plant(tm, late, na, nb, nm, came), G.State{D.cells(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z), 0n <> (1n <> rest), [level], clock, warm, False{}}) == G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], G.run(40n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest)), 0n))}, B.later(clock), False{}) : G.After}:
  %Equal.sym(G.Fill, G.fill.go(6n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), Some{6n}, Game.South{}, 7n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z, Nil{}, 0n <> (1n <> rest), 0n)}), G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> (1n <> rest)), 0n)}, h) :
    {G.close(G.ran(D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), G.absorb(G.capped(1n, _), G.Pour{Nil{}, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z, Nil{}, 0n <> (1n <> rest), 0n)})), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], G.run(40n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest)), 0n))}, B.later(clock), False{}) : G.After}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> (1n <> rest)), 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest)), wake_past(Fe.woke(Fe.went(x), n), 6n, rest)) :
    {G.close(G.ran(D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), G.absorb(G.capped(1n, G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, _, 0n)}), G.Pour{Nil{}, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z, Nil{}, 0n <> (1n <> rest), 0n)})), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], G.run(40n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest)), 0n))}, B.later(clock), False{}) : G.After}
  {==}

def lev_is(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +clock: Nat, +warm: Bool, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +O: On.Bt, +Q: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +z: Nat, +rest: +List<Nat>, +lag: Nat, +ca: Nat, +ra: Nat, +cb: Nat, +rb: Nat, +level: Nat, +x: Fe.Fr, +h: {G.tick(plant(tm, late, na, nb, nm, came), G.State{D.cells(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z), 0n <> (1n <> rest), [level], clock, warm, False{}}) == G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], G.run(40n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest)), 0n))}, B.later(clock), False{}) : G.After}) -> {Tk.lev(G.tick(plant(tm, late, na, nb, nm, came), G.State{D.cells(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z), 0n <> (1n <> rest), [level], clock, warm, False{}})) == Nat.min(Fe.level_of(x), 5n) : Nat}:
  %Equal.sym(G.After, G.tick(plant(tm, late, na, nb, nm, came), G.State{D.cells(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z), 0n <> (1n <> rest), [level], clock, warm, False{}}), G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], G.run(40n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest)), 0n))}, B.later(clock), False{}), h) : {Tk.lev(_) == Nat.min(Fe.level_of(x), 5n) : Nat}
  Tk.lev_eq(G.run(40n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, Fe.belt_of(x), z, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest)), 0n)), Nat.min(Fe.level_of(x), 5n), B.later(clock))

# What the feed leaves for the belt: PyraIn.In again, with the new debt.
def owed(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, 0n, ew, gn, gp, g, came, W, lag, a), +e: {Tu.tally(rest2, Tu.Of{6n}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, 0n, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{6n})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (i1, i2) = i
      (Be.in_as(On.Bt{b2, low2, n2}, rs, N, q, 0n, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{6n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{6n}), Po.awake(n2), e), i1), i2)
