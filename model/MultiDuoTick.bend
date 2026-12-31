import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruOne.bend as Cu
import ./MultiCruTick.bend as Ct
import ./MultiCruTurn.bend as Tn
import ./MultiDuoClock.bend as Dk
import ./MultiDuoFeed.bend as Fd
import ./MultiDuoFill.bend as Fi
import ./MultiDuoLoop.bend as Lc
import ./MultiDuoOne.bend as D
import ./MultiDuoOrder.bend as Or
import ./MultiDuoRounds.bend as Fe
import ./MultiDuoSteps.bend as Sc
import ./MultiDuoStockA.bend as St
import ./MultiDuoTurnA.bend as Ta1
import ./MultiDuoTurnB.bend as Tb1
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiQuickUp.bend as Qu
import ./MultiTick.bend as Tk
import ./PressClock.bend as Ck
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the 6x4 with two crucibles (MultiDuoOne.bend): sand, coal and pyratite
# may come, each crucible has its turn, then the belts. Here the state between two ticks
# and the feeds. Written by explore/multi/gen_duo_tick.py and fill.py.

def Hop(+j: Nat, +f: Nat) -> Data:
  Sigma<&2, &2, Nat, i => M.Both(T.Le(A.pred(St.due(j, f)), St.due(i, Ct.e_on(f))), T.Le(1n+St.due(i, Ct.e_on(f)), St.due(j, f)))>

# One tick on, a way out is open one visit sooner.
def hop(j: Nat, f: Nat, +h1: T.Le(1n, St.due(j, f))) -> Hop(j, f):
  match j f:
    case 0n 0n:
      Empty.absurd(Hop(0n, 0n), M.clash(h1))
    case 1n++i 0n:
      +x = {Nat.mul(i, 5n) : Nat}
      (i, (T.lin(T.Claim{T.Plus{T.K{4n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{0n}, T.K{4n}}}, [], [Nat.mul(i, 5n)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{4n}}}, T.Plus{T.K{5n}, T.Plus{T.V{0n}, T.K{0n}}}}, [], [Nat.mul(i, 5n)], Unit{}, {==})))
    case +j 1n++e:
      +x = {Nat.mul(j, 5n) : Nat}
      +a = {A.add_succ(x, e) : {Nat.add(x, 1n+e) == 1n+Nat.add(x, e) : Nat}}
      (j, ((%Equal.sym(Nat, Nat.add(x, 1n+e), 1n+Nat.add(x, e), a) : T.Le(A.pred(_), Nat.add(x, e)); A.le_refl(Nat.add(x, e))), (%Equal.sym(Nat, Nat.add(x, 1n+e), 1n+Nat.add(x, e), a) : T.Le(1n+Nat.add(x, e), _); A.le_refl(1n+Nat.add(x, e)))))

# ---- What the numbers must be ----

def Per(+N: Nat, +D: Nat, +q: Nat, +Cq: Nat, +top: Nat, +m: Nat, +few: Nat) -> Data:
  M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(5n, N), q), M.Both(T.Le(Nat.mul(15n, N), Nat.mul(5n, q)), M.Both(T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(65n, q), Cq)), M.Both(T.Le(Nat.mul(m, q), Nat.mul(90n, D)), T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(180n, D), Cq))), top))))))

def All(+N: Nat, +D: Nat, +V: Nat) -> Data:
  M.Both(T.Le(N, Nat.mul(2n, D)), T.Le(Nat.mul(90n, D), Nat.mul(8n, V)))


# ---- The state between two ticks ----

# ga, ja, ra of crucible A, gb, jb, rb of B: its craft ends within 1 + g ticks of work and
# not in the next r of them; its way out is open for sure in 5 j + f ticks.
type Id is Data:
  Id{s0: Nat, c0: Nat, k0: Nat, y0: Nat, p0: U32, t0: Nat, s1: Nat, c1: Nat, k1: Nat, y1: Nat, p1: U32, t1: Nat, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, z0: Nat, z1: Nat, z3: Nat, rest: +List<Nat>, lag: Nat, ga: Nat, ja: Nat, ra: Nat, gb: Nat, jb: Nat, rb: Nat, l0: Nat, l1: Nat, l2: Nat}

def state_of(u: Id, clock: Nat, warm: Bool) -> G.State:
  match u:
    case Id{s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, O, Q, S, C, Y, z0, z1, z3, rest, lag, ga, ja, ra, gb, jb, rb, l0, l1, l2}:
      G.State{D.cells(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, C, Y, z0, z1, z3), 0n <> (1n <> rest), [l0, l1, l2], clock, warm, False{}}

def lag_of(u: Id) -> Nat:
  match u:
    case Id{s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, O, Q, S, C, Y, z0, z1, z3, rest, lag, ga, ja, ra, gb, jb, rb, l0, l1, l2}:
      lag

def left_of(u: Id, +D: Nat) -> Nat:
  match u:
    case Id{s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, O, Q, S, C, Y, z0, z1, z3, rest, lag, ga, ja, ra, gb, jb, rb, l0, l1, l2}:
      Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D))

def out_of(u: Id) -> Nat:
  match u:
    case Id{s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, O, Q, S, C, Y, z0, z1, z3, rest, lag, ga, ja, ra, gb, jb, rb, l0, l1, l2}:
      Nat.add(Nat.add(k0, Lo.held(O)), Nat.add(k1, Lo.held(Q)))

def Free(x: On.Bt, +ro: +List<Ta.Page>, +d: Nat) -> Data:
  match x:
    case On.Bt{+b, +low, +n}:
      M.Both(Ta.K(ro, b, low, d), In.Dry(b, low, n))

# The invariant between two ticks. f: ticks from the next one to one with offers from
# the stores. g0, g1, g2: what the supplies of sand, coal and pyratite owe.
def Quiet(u: Id, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +f: Nat, +g0: Nat, +g1: Nat, +g2: Nat) -> Data:
  match u:
    case Id{+s0, +c0, +k0, +y0, +p0, +t0, +s1, +c1, +k1, +y1, +p1, +t1, +O, +Q, +S, +C, +Y, +z0, +z1, +z3, +rest, +lag, +ga, +ja, +ra, +gb, +jb, +rb, +l0, +l1, +l2}:
      M.Both(Be.In_b(S, rs, N, qs, Cs, Cr.credit(l0, g0, qs, ew0), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), lag, Nat.add(s0, s1), 0n), M.Both(Be.In_b(C, rs, N, qc, Cc, Cr.credit(l1, g1, qc, ew1), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), lag, Nat.add(c0, c1), 0n), M.Both(Be.In_b(Y, rs, N, qy, Cy, Cr.credit(l2, g2, qy, ew2), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), lag, Nat.add(y0, y1), 0n),
        M.Both(M.Both(Lc.Three(s0, c0, y0), Lc.Three(s1, c1, y1)), M.Both(M.Both(Free(O, ro, St.due(ja, f)), Free(Q, ro, St.due(jb, f))), M.Both(M.Both(M.Both(M.Both(Ck.Wound(tm, 1n+ga, 0n, p0), Dk.Rest(tm, ra, p0)), T.Le(1n+ga, 90n)), M.Both(M.Both(Ck.Wound(tm, 1n+gb, 0n, p1), Dk.Rest(tm, rb, p1)), T.Le(1n+gb, 90n))), M.Both(Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y)), M.Both(T.Le(lag, top),
          M.Both(M.Both(T.Le(Nat.add(Nat.mul(k0, 10n), St.due(ja, f)), 4n+ra), T.Le(Nat.add(Nat.mul(k1, 10n), St.due(jb, f)), 4n+rb)),
            M.Both(T.Le(Cr.credit(l0, g0, qs, ew0), Nat.mul(5n, qs)), M.Both(T.Le(Cr.credit(l1, g1, qc, ew1), Nat.mul(5n, qc)), T.Le(Cr.credit(l2, g2, qy, ew2), Nat.mul(5n, qy)))))))))))))

def plant(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +a0: Bool, +a1: Bool, +a2: Bool) -> G.Plant:
  G.Plant{D.parts(tm, late, na, nb), [G.Feed{Some{8n}, Game.South{}, 11n, 0n, R.Rate{M.ones(a0), 0n}}, G.Feed{Some{9n}, Game.North{}, 12n, 1n, R.Rate{M.ones(a1), 0n}}, G.Feed{Some{10n}, Game.North{}, 13n, 3n, R.Rate{M.ones(a2), 0n}}], nm}

# The books of a tick.
def Books(+u: Id, +u2: Id, +sold: Nat, +N: Nat, +D: Nat, +V: Nat) -> Data:
  T.Le(Nat.add(Nat.add(lag_of(u), N), Nat.add(Nat.mul(out_of(u), V), left_of(u2, D))), Nat.add(lag_of(u2), Nat.add(left_of(u, D), Nat.mul(Nat.add(sold, out_of(u2)), V))))

def Next(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +a0: Bool, +a1: Bool, +a2: Bool, +u: Id, +clock: Nat, +warm: Bool, +g0: Nat, +g1: Nat, +g2: Nat) -> Data:
  Sigma<&2, &2, Id, u2 => Sigma<&2, &2, Nat, sold => M.Both({G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), state_of(u, clock, warm)) == G.After{state_of(u2, B.later(clock), True{}), sold} : G.After},
    M.Both(Quiet(u2, tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, Ct.till(B.later(B.later(clock))), Tk.owes(Ct.lev(G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), state_of(u, clock, warm)), 0n), gn0, gp0, a0, g0), Tk.owes(Ct.lev(G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), state_of(u, clock, warm)), 1n), gn1, gp1, a1, g1), Tk.owes(Ct.lev(G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), state_of(u, clock, warm)), 2n), gn2, gp2, a2, g2)), Books(u, u2, sold, N, D, V)))>>

# ---- The order ----

def wake_past(w: Bool, +i: Nat, +rest: +List<Nat>) -> {M.wake(w, i, 0n <> (1n <> rest)) == 0n <> (1n <> M.wake(w, i, rest)) : +List<Nat>}:
  match w:
    case True{}:
      {==}
    case False{}:
      {==}

def ord_fed_8(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n9: Nat, +n10: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{}, rest, n6, n7, n, n9, n10)) -> Or.Ord(Nil{}, M.wake(Fe.woke(Fe.went(x), n), 8n, rest), n6, n7, Lo.nap(Fe.belt_of(x)), n9, n10):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{}, rest, n6, n7, _, n9, n10)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 8n, rest), n6, n7, _, n9, n10)
      Or.ord_wake_8(Nil{}, rest, n6, n7, n, n9, n10, or)

def ord_fed_9(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n10: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{}, rest, n6, n7, n8, n, n10)) -> Or.Ord(Nil{}, M.wake(Fe.woke(Fe.went(x), n), 9n, rest), n6, n7, n8, Lo.nap(Fe.belt_of(x)), n10):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{}, rest, n6, n7, n8, _, n10)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 9n, rest), n6, n7, n8, _, n10)
      Or.ord_wake_9(Nil{}, rest, n6, n7, n8, n, n10, or)

def ord_fed_10(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{}, rest, n6, n7, n8, n9, n)) -> Or.Ord(Nil{}, M.wake(Fe.woke(Fe.went(x), n), 10n, rest), n6, n7, n8, n9, Lo.nap(Fe.belt_of(x))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{}, rest, n6, n7, n8, n9, _)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 10n, rest), n6, n7, n8, n9, _)
      Or.ord_wake_10(Nil{}, rest, n6, n7, n8, n9, n, or)

def room_back(+ds: +List<Nat>, +s: Nat, +h: Po.Room(ds, Nil{}, s, 10n)) -> Po.Room(Nil{}, List.reverse.go(&2, Nat, ds, Nil{}), s, 10n):
  %Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Each{}), Nat.add(Tu.tally(ds, Tu.Each{}), 0n), Tk.tally_back(ds, Tu.Each{})) : T.Le(Nat.add(0n, Nat.add(_, s)), 10n)
  +l = {Tu.tally(ds, Tu.Each{}) : Nat}
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{10n}}], [Tu.tally(ds, Tu.Each{}), s], (h, Unit{}), {==})

def ord_back(+ds: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, or: Or.Ord(ds, Nil{}, n6, n7, n8, n9, n10)) -> Or.Ord(Nil{}, List.reverse.go(&2, Nat, ds, Nil{}), n6, n7, n8, n9, n10):
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  (c4, r4) = r3
  (c5, r5) = r4
  (c6, r6) = r5
  (c7, r7) = r6
  (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{6n}), Nat.add(Tu.tally(ds, Tu.Of{6n}), 0n), Po.awake(n6), Tk.tally_back(ds, Tu.Of{6n}), c0), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{7n}), Nat.add(Tu.tally(ds, Tu.Of{7n}), 0n), Po.awake(n7), Tk.tally_back(ds, Tu.Of{7n}), c1), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{8n}), Nat.add(Tu.tally(ds, Tu.Of{8n}), 0n), Po.awake(n8), Tk.tally_back(ds, Tu.Of{8n}), c2), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{9n}), Nat.add(Tu.tally(ds, Tu.Of{9n}), 0n), Po.awake(n9), Tk.tally_back(ds, Tu.Of{9n}), c3), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{10n}), Nat.add(Tu.tally(ds, Tu.Of{10n}), 0n), Po.awake(n10), Tk.tally_back(ds, Tu.Of{10n}), c4), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{0n}), Nat.add(Tu.tally(ds, Tu.Of{0n}), 0n), 0n, Tk.tally_back(ds, Tu.Of{0n}), c5), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{1n}), Nat.add(Tu.tally(ds, Tu.Of{1n}), 0n), 0n, Tk.tally_back(ds, Tu.Of{1n}), c6), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Past{16n}), Nat.add(Tu.tally(ds, Tu.Past{16n}), 0n), 0n, Tk.tally_back(ds, Tu.Past{16n}), c7), room_back(ds, Nat.add(Po.slept(n6), Nat.add(Po.slept(n7), Nat.add(Po.slept(n8), Nat.add(Po.slept(n9), Po.slept(n10))))), r7)))))))))

def few_room(+l: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.add(l, s)), 10n)) -> T.Le(l, 62n):
  T.lin(T.Claim{T.V{0n}, T.K{62n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}, T.K{10n}}], [l, s], (h, Unit{}), {==})

def few_left(+rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, or: Or.Ord(Nil{}, rest, n6, n7, n8, n9, n10)) -> T.Le(Tu.tally(rest, Tu.Each{}), 62n):
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  (c4, r4) = r3
  (c5, r5) = r4
  (c6, r6) = r5
  (c7, r7) = r6
  few_room(Tu.tally(rest, Tu.Each{}), Nat.add(Po.slept(n6), Nat.add(Po.slept(n7), Nat.add(Po.slept(n8), Nat.add(Po.slept(n9), Po.slept(n10))))), r7)

# ---- The feeds ----

def Got_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, x => M.Both({G.fill(G.Feed{Some{8n}, Game.South{}, 11n, 0n, R.Rate{M.ones(came), 0n}}, D.parts(tm, late, na, nb), t, level, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, Fe.belt_of(x), C, Y, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 8n, rest)), 0n)} : G.Fill}, Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x))>

def filled_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr, +h: {G.fill.go(6n, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, 11n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)}) == G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, Fe.belt_of(x), C, Y, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 8n, 0n <> (1n <> rest)), 0n)} : G.Fill}) -> {G.fill(G.Feed{Some{8n}, Game.South{}, 11n, 0n, R.Rate{M.ones(came), 0n}}, D.parts(tm, late, na, nb), t, level, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, Fe.belt_of(x), C, Y, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 8n, rest)), 0n)} : G.Fill}:
  %Equal.sym(G.Fill, G.fill.go(6n, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, 11n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)}), G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, Fe.belt_of(x), C, Y, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 8n, 0n <> (1n <> rest)), 0n)}, h) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, Fe.belt_of(x), C, Y, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 8n, rest)), 0n)} : G.Fill}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 8n, 0n <> (1n <> rest)), 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 8n, rest)), wake_past(Fe.woke(Fe.went(x), n), 8n, rest)) : {G.capped(1n, G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, Fe.belt_of(x), C, Y, z0, z1, z3, Nil{}, _, 0n)}) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, Fe.belt_of(x), C, Y, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 8n, rest)), 0n)} : G.Fill}
  {==}

def got_8.of(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, e: Fd.End_8(6n, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)) -> Got_8(tm, late, na, nb, t, came, m, mb, C, Y, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt):
  (+x, r) = e
  (+h, wn) = r
  (x, (filled_8(tm, late, na, nb, t, came, m, mb, C, Y, O, Q, z0, z1, z3, rest, b, low, n, level, x, h), wn))

def got_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +kw: Ta.K(rs, b, low, wt)) -> Got_8(tm, late, na, nb, t, came, m, mb, C, Y, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt):
  got_8.of(tm, late, na, nb, t, came, m, mb, C, Y, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt, Fd.rounds_8.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {==}))

# What a feed leaves for the belt: PyraIn.In again, with the new debt.
def owed_8(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, Cq, ew, gn, gp, g, came, W, lag, a), +e: {Tu.tally(rest2, Tu.Of{8n}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, Cq, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{8n})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (i1, i2) = i
      (Be.in_as(On.Bt{b2, low2, n2}, rs, N, q, Cq, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{8n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{8n}), Po.awake(n2), e), i1), i2)

def Got_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, x => M.Both({G.fill(G.Feed{Some{9n}, Game.North{}, 12n, 1n, R.Rate{M.ones(came), 0n}}, D.parts(tm, late, na, nb), t, level, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, S, Fe.belt_of(x), Y, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 9n, rest)), 0n)} : G.Fill}, Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x))>

def filled_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr, +h: {G.fill.go(6n, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, 12n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)}) == G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, S, Fe.belt_of(x), Y, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 9n, 0n <> (1n <> rest)), 0n)} : G.Fill}) -> {G.fill(G.Feed{Some{9n}, Game.North{}, 12n, 1n, R.Rate{M.ones(came), 0n}}, D.parts(tm, late, na, nb), t, level, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, S, Fe.belt_of(x), Y, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 9n, rest)), 0n)} : G.Fill}:
  %Equal.sym(G.Fill, G.fill.go(6n, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, 12n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)}), G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, S, Fe.belt_of(x), Y, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 9n, 0n <> (1n <> rest)), 0n)}, h) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, S, Fe.belt_of(x), Y, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 9n, rest)), 0n)} : G.Fill}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 9n, 0n <> (1n <> rest)), 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 9n, rest)), wake_past(Fe.woke(Fe.went(x), n), 9n, rest)) : {G.capped(1n, G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, S, Fe.belt_of(x), Y, z0, z1, z3, Nil{}, _, 0n)}) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, S, Fe.belt_of(x), Y, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 9n, rest)), 0n)} : G.Fill}
  {==}

def got_9.of(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, e: Fd.End_9(6n, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)) -> Got_9(tm, late, na, nb, t, came, m, mb, S, Y, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt):
  (+x, r) = e
  (+h, wn) = r
  (x, (filled_9(tm, late, na, nb, t, came, m, mb, S, Y, O, Q, z0, z1, z3, rest, b, low, n, level, x, h), wn))

def got_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +kw: Ta.K(rs, b, low, wt)) -> Got_9(tm, late, na, nb, t, came, m, mb, S, Y, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt):
  got_9.of(tm, late, na, nb, t, came, m, mb, S, Y, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt, Fd.rounds_9.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {==}))

# What a feed leaves for the belt: PyraIn.In again, with the new debt.
def owed_9(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, Cq, ew, gn, gp, g, came, W, lag, a), +e: {Tu.tally(rest2, Tu.Of{9n}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, Cq, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{9n})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (i1, i2) = i
      (Be.in_as(On.Bt{b2, low2, n2}, rs, N, q, Cq, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{9n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{9n}), Po.awake(n2), e), i1), i2)

def Got_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, x => M.Both({G.fill(G.Feed{Some{10n}, Game.North{}, 13n, 3n, R.Rate{M.ones(came), 0n}}, D.parts(tm, late, na, nb), t, level, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, S, C, Fe.belt_of(x), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 10n, rest)), 0n)} : G.Fill}, Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x))>

def filled_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr, +h: {G.fill.go(6n, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, 13n, 1n, 3n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)}) == G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, S, C, Fe.belt_of(x), z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 10n, 0n <> (1n <> rest)), 0n)} : G.Fill}) -> {G.fill(G.Feed{Some{10n}, Game.North{}, 13n, 3n, R.Rate{M.ones(came), 0n}}, D.parts(tm, late, na, nb), t, level, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, S, C, Fe.belt_of(x), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 10n, rest)), 0n)} : G.Fill}:
  %Equal.sym(G.Fill, G.fill.go(6n, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, 13n, 1n, 3n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)}), G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, S, C, Fe.belt_of(x), z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 10n, 0n <> (1n <> rest)), 0n)}, h) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, S, C, Fe.belt_of(x), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 10n, rest)), 0n)} : G.Fill}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 10n, 0n <> (1n <> rest)), 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 10n, rest)), wake_past(Fe.woke(Fe.went(x), n), 10n, rest)) : {G.capped(1n, G.Fill{Fe.level_of(x), Fe.count_of(x), D.work(m, mb, O, Q, S, C, Fe.belt_of(x), z0, z1, z3, Nil{}, _, 0n)}) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), D.work(m, mb, O, Q, S, C, Fe.belt_of(x), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x), n), 10n, rest)), 0n)} : G.Fill}
  {==}

def got_10.of(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, e: Fd.End_10(6n, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)) -> Got_10(tm, late, na, nb, t, came, m, mb, S, C, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt):
  (+x, r) = e
  (+h, wn) = r
  (x, (filled_10(tm, late, na, nb, t, came, m, mb, S, C, O, Q, z0, z1, z3, rest, b, low, n, level, x, h), wn))

def got_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +kw: Ta.K(rs, b, low, wt)) -> Got_10(tm, late, na, nb, t, came, m, mb, S, C, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt):
  got_10.of(tm, late, na, nb, t, came, m, mb, S, C, O, Q, z0, z1, z3, rest, b, low, n, level, rs, wt, Fd.rounds_10.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {==}))

# What a feed leaves for the belt: PyraIn.In again, with the new debt.
def owed_10(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, Cq, ew, gn, gp, g, came, W, lag, a), +e: {Tu.tally(rest2, Tu.Of{10n}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, Cq, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{10n})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (i1, i2) = i
      (Be.in_as(On.Bt{b2, low2, n2}, rs, N, q, Cq, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{10n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{10n}), Po.awake(n2), e), i1), i2)

# ---- All three feeds ----

def tick_is(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +a0: Bool, +a1: Bool, +a2: Bool, +g0: Nat, +g1: Nat, +g2: Nat, +clock: Nat, +warm: Bool, +s0: Nat, +c0: Nat, +k0: Nat, +y0: Nat, +p0: U32, +t0: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +y1: Nat, +p1: U32, +t1: Nat, +O: On.Bt, +Q: On.Bt, +b0: Li.Pos, +low0: U32, +n0: Nat, +b1: Li.Pos, +low1: U32, +n1: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +ga: Nat, +ja: Nat, +ra: Nat, +gb: Nat, +jb: Nat, +rb: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr, +h0: {G.fill(G.Feed{Some{8n}, Game.South{}, 11n, 0n, R.Rate{M.ones(a0), 0n}}, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), l0, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x0), 5n), Fe.count_of(x0), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)), 0n)} : G.Fill}, +h1: {G.fill(G.Feed{Some{9n}, Game.North{}, 12n, 1n, R.Rate{M.ones(a1), 0n}}, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), l1, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)), 0n)) == G.Fill{Nat.min(Fe.level_of(x1), 5n), Fe.count_of(x1), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest))), 0n)} : G.Fill}, +h2: {G.fill(G.Feed{Some{10n}, Game.North{}, 13n, 3n, R.Rate{M.ones(a2), 0n}}, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), l2, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest))), 0n)) == G.Fill{Nat.min(Fe.level_of(x2), 5n), Fe.count_of(x2), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n)} : G.Fill}) -> {G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), G.State{D.cells(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3), 0n <> (1n <> rest), [l0, l1, l2], clock, warm, False{}}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(64n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n))}, B.later(clock), False{}) : G.After}:
  %Equal.sym(G.Fill, G.fill(G.Feed{Some{8n}, Game.South{}, 11n, 0n, R.Rate{M.ones(a0), 0n}}, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), l0, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)), G.Fill{Nat.min(Fe.level_of(x0), 5n), Fe.count_of(x0), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)), 0n)}, h0) : {G.close(G.ran(D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), G.pour([G.Feed{Some{9n}, Game.North{}, 12n, 1n, R.Rate{M.ones(a1), 0n}}, G.Feed{Some{10n}, Game.North{}, 13n, 3n, R.Rate{M.ones(a2), 0n}}], D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), [l1, l2], G.absorb(_, G.Pour{Nil{}, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)}))), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(64n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n))}, B.later(clock), False{}) : G.After}
  %Equal.sym(G.Fill, G.fill(G.Feed{Some{9n}, Game.North{}, 12n, 1n, R.Rate{M.ones(a1), 0n}}, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), l1, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)), 0n)), G.Fill{Nat.min(Fe.level_of(x1), 5n), Fe.count_of(x1), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest))), 0n)}, h1) : {G.close(G.ran(D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), G.pour([G.Feed{Some{10n}, Game.North{}, 13n, 3n, R.Rate{M.ones(a2), 0n}}], D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), [l2], G.absorb(_, G.Pour{[Nat.min(Fe.level_of(x0), 5n)], D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)), 0n)}))), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(64n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n))}, B.later(clock), False{}) : G.After}
  %Equal.sym(G.Fill, G.fill(G.Feed{Some{10n}, Game.North{}, 13n, 3n, R.Rate{M.ones(a2), 0n}}, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), l2, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest))), 0n)), G.Fill{Nat.min(Fe.level_of(x2), 5n), Fe.count_of(x2), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n)}, h2) : {G.close(G.ran(D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), G.absorb(_, G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n)], D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest))), 0n)})), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(64n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n))}, B.later(clock), False{}) : G.After}
  {==}

def lev_is(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +a0: Bool, +a1: Bool, +a2: Bool, +g0: Nat, +g1: Nat, +g2: Nat, +clock: Nat, +warm: Bool, +s0: Nat, +c0: Nat, +k0: Nat, +y0: Nat, +p0: U32, +t0: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +y1: Nat, +p1: U32, +t1: Nat, +O: On.Bt, +Q: On.Bt, +b0: Li.Pos, +low0: U32, +n0: Nat, +b1: Li.Pos, +low1: U32, +n1: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +ga: Nat, +ja: Nat, +ra: Nat, +gb: Nat, +jb: Nat, +rb: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr, +i: Nat, +h: {G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), G.State{D.cells(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3), 0n <> (1n <> rest), [l0, l1, l2], clock, warm, False{}}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(64n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n))}, B.later(clock), False{}) : G.After}) -> {Ct.lev(G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), G.State{D.cells(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3), 0n <> (1n <> rest), [l0, l1, l2], clock, warm, False{}}), i) == S.nth_nat([Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], i) : Nat}:
  %Equal.sym(G.After, G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), G.State{D.cells(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3), 0n <> (1n <> rest), [l0, l1, l2], clock, warm, False{}}), G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(64n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n))}, B.later(clock), False{}), h) : {Ct.lev(_, i) == S.nth_nat([Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], i) : Nat}
  Ct.lev_eq(G.run(64n, D.parts(tm, late, na, nb), B.tick_of(B.later(clock), warm), D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))), 0n)), i, Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n), B.later(clock))
