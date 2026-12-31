import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruFeed.bend as Fd
import ./MultiCruLoop.bend as Lc
import ./MultiCruOne.bend as Cu
import ./MultiCruOrder.bend as Or
import ./MultiCruSteps.bend as Sc
import ./MultiCruStock.bend as St
import ./MultiCruTurn.bend as Tn
import ./MultiFeed.bend as Fe
import ./MultiFill.bend as Fi
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiRows.bend as Ro
import ./MultiTick.bend as Tk
import ./PressClock.bend as Ck
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraPairExit.bend as Ex
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the 3x4 with one crucible: sand, coal and pyratite may come, the
# crucible has its turn, then the belts. Whatever arrives, the state is one of the
# invariant again. Written by explore/multi/gen_cru_tick.py.

# ---- Every fifth tick ----

# Ticks to the next one with offers from the store.
def till(clock: Nat) -> Nat:
  match clock:
    case 0n:
      0n
    case 1n:
      4n
    case 2n:
      3n
    case 3n:
      2n
    case 4n:
      1n
    case 5n:
      0n
    case 6n:
      4n
    case 7n:
      3n
    case 8n:
      2n
    case 9n:
      1n
    case 10n:
      0n
    case 11n:
      4n
    case 12n:
      3n
    case 13n:
      2n
    case 14n:
      1n
    case 15n:
      0n
    case 16n:
      4n
    case 17n:
      3n
    case 18n:
      2n
    case 19n+k:
      1n

def e_on(f: Nat) -> Nat:
  match f:
    case 0n:
      4n
    case 1n+e:
      e

def till_on(clock: Nat) -> {till(B.later(clock)) == e_on(till(clock)) : Nat}:
  match clock:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n+k:
      {==}

def till_fire(clock: Nat, +warm: Bool) -> {B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(till(B.later(clock)), 0n) : Bool}:
  match clock:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n+k:
      {==}

def till_four(clock: Nat) -> T.Le(till(clock), 4n):
  match clock:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n+k:
      {==}

def Hop(+j: Nat, +f: Nat) -> Data:
  Sigma<&2, &2, Nat, i => M.Both(T.Le(i, 7n), M.Both(T.Le(A.pred(St.due(j, f)), St.due(i, e_on(f))), T.Le(1n+St.due(i, e_on(f)), St.due(j, f))))>

# One tick on, the belt outside is open one visit sooner.
def hop(j: Nat, f: Nat, +h1: T.Le(1n, St.due(j, f)), +j7: T.Le(j, 7n)) -> Hop(j, f):
  match j f:
    case 0n 0n:
      Empty.absurd(Hop(0n, 0n), M.clash(h1))
    case 1n++i 0n:
      +x = {Nat.mul(i, 5n) : Nat}
      (i, (A.le_trans(i, 1n+i, 7n, A.le_succ(i), j7), (T.lin(T.Claim{T.Plus{T.K{4n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{0n}, T.K{4n}}}, [], [Nat.mul(i, 5n)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{4n}}}, T.Plus{T.K{5n}, T.Plus{T.V{0n}, T.K{0n}}}}, [], [Nat.mul(i, 5n)], Unit{}, {==}))))
    case +j 1n++e:
      +x = {Nat.mul(j, 5n) : Nat}
      +a = {A.add_succ(x, e) : {Nat.add(x, 1n+e) == 1n+Nat.add(x, e) : Nat}}
      (j, (j7, ((%Equal.sym(Nat, Nat.add(x, 1n+e), 1n+Nat.add(x, e), a) : T.Le(A.pred(_), Nat.add(x, e)); A.le_refl(Nat.add(x, e))), (%Equal.sym(Nat, Nat.add(x, 1n+e), 1n+Nat.add(x, e), a) : T.Le(1n+Nat.add(x, e), _); A.le_refl(1n+Nat.add(x, e))))))

# ---- What the numbers must be ----

def Per(+N: Nat, +D: Nat, +q: Nat, +Cq: Nat, +top: Nat, +m: Nat, +few: Nat) -> Data:
  M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(10n, N), q), M.Both(T.Le(Nat.mul(15n, N), Nat.mul(5n, q)), M.Both(T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(35n, q), Cq)), M.Both(T.Le(Nat.mul(m, q), Nat.mul(90n, D)), T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(90n, D), Cq))), top))))))

def All(+N: Nat, +D: Nat, +V: Nat, +top: Nat, +Kp: Nat) -> Data:
  M.Both(T.Le(N, D), M.Both(T.Le(Nat.mul(15n, N), V), M.Both(T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), M.Both(T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), M.Both(T.Le(Kp, Nat.add(Nat.mul(23n, V), top)),
    M.Both(T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D))))))))

# What a feed's rate is worth: q an item, N a tick.
def Fits(+N: Nat, +q: Nat, +ew: Nat, +gn: Nat, +gp: Nat) -> Data:
  M.Both(T.Le(q, Nat.mul(1n+gp, ew)), M.Both(T.Le(Nat.mul(1n+gp, ew), q), T.Le(N, Nat.mul(gn, ew))))


# ---- The state between two ticks ----

type Id is Data:
  Id{s: Nat, c: Nat, k: Nat, y: Nat, p: U32, tn: Nat, S: On.Bt, C: On.Bt, Y: On.Bt, O: On.Bt, z0: Nat, z1: Nat, z3: Nat, rest: +List<Nat>, lag: Nat, g: Nat, j: Nat, l0: Nat, l1: Nat, l2: Nat}

def state_of(u: Id, clock: Nat, warm: Bool) -> G.State:
  match u:
    case Id{s, c, k, y, p, tn, S, C, Y, O, z0, z1, z3, rest, lag, g, j, l0, l1, l2}:
      G.State{Cu.cells(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, O, z0, z1, z3), 0n <> rest, [l0, l1, l2], clock, warm, False{}}

def lag_of(u: Id) -> Nat:
  match u:
    case Id{s, c, k, y, p, tn, S, C, Y, O, z0, z1, z3, rest, lag, g, j, l0, l1, l2}:
      lag

def left_of(u: Id) -> Nat:
  match u:
    case Id{s, c, k, y, p, tn, S, C, Y, O, z0, z1, z3, rest, lag, g, j, l0, l1, l2}:
      1n+g

def out_of(u: Id) -> Nat:
  match u:
    case Id{s, c, k, y, p, tn, S, C, Y, O, z0, z1, z3, rest, lag, g, j, l0, l1, l2}:
      Nat.add(k, Lo.held(O))

def Free(x: On.Bt, +ro: +List<Ta.Page>, +d: Nat) -> Data:
  match x:
    case On.Bt{+b, +low, +n}:
      M.Both(Ta.K(ro, b, low, d), In.Dry(b, low, n))

# The invariant between two ticks. f: ticks from the next one to one with offers from
# the store. g0, g1, g2: what the supplies of sand, coal and pyratite owe.
def Quiet(u: Id, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +f: Nat, +g0: Nat, +g1: Nat, +g2: Nat) -> Data:
  match u:
    case Id{+s, +c, +k, +y, +p, +tn, +S, +C, +Y, +O, +z0, +z1, +z3, +rest, +lag, +g, +j, +l0, +l1, +l2}:
      M.Both(Be.In_b(S, rs, N, qs, Cs, Cr.credit(l0, g0, qs, ew0), Nat.mul(1n+g, D), lag, s, 0n), M.Both(Be.In_b(C, rs, N, qc, Cc, Cr.credit(l1, g1, qc, ew1), Nat.mul(1n+g, D), lag, c, 0n), M.Both(Be.In_b(Y, rs, N, qy, Cy, Cr.credit(l2, g2, qy, ew2), Nat.mul(1n+g, D), lag, y, 0n),
        M.Both(Free(O, ro, St.due(j, f)), M.Both(T.Le(j, 7n), M.Both(M.Both(Ck.Wound(tm, 1n+g, 0n, p), T.Le(1n+g, 90n)), M.Both(Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O)), M.Both(T.Le(lag, top),
          M.Both(T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D))),
            M.Both(T.Le(Cr.credit(l0, g0, qs, ew0), Nat.mul(5n, qs)), M.Both(T.Le(Cr.credit(l1, g1, qc, ew1), Nat.mul(5n, qc)), T.Le(Cr.credit(l2, g2, qy, ew2), Nat.mul(5n, qy)))))))))))))

def plant(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +a0: Bool, +a1: Bool, +a2: Bool) -> G.Plant:
  G.Plant{Sc.parts(tm, late, codes), [G.Feed{Some{4n}, Game.South{}, 8n, 0n, R.Rate{M.ones(a0), 0n}}, G.Feed{Some{5n}, Game.South{}, 9n, 1n, R.Rate{M.ones(a1), 0n}}, G.Feed{Some{6n}, Game.West{}, 10n, 3n, R.Rate{M.ones(a2), 0n}}], nm}

def lev(e: G.After, +i: Nat) -> Nat:
  match e:
    case G.After{G.State{cells, order, levels, clock, warm, fault}, sold}:
      S.nth_nat(levels, i)

# The books of a tick.
def Books(+u: Id, +u2: Id, +sold: Nat, +N: Nat, +D: Nat, +V: Nat) -> Data:
  T.Le(Nat.add(Nat.add(lag_of(u), N), Nat.add(Nat.mul(out_of(u), V), Nat.mul(left_of(u2), D))), Nat.add(lag_of(u2), Nat.add(Nat.mul(left_of(u), D), Nat.mul(Nat.add(sold, out_of(u2)), V))))

def Next(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +a0: Bool, +a1: Bool, +a2: Bool, +u: Id, +clock: Nat, +warm: Bool, +g0: Nat, +g1: Nat, +g2: Nat) -> Data:
  Sigma<&2, &2, Id, u2 => Sigma<&2, &2, Nat, sold => M.Both({G.tick(plant(tm, late, codes, nm, a0, a1, a2), state_of(u, clock, warm)) == G.After{state_of(u2, B.later(clock), True{}), sold} : G.After},
    M.Both(Quiet(u2, tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, till(B.later(B.later(clock))), Tk.owes(lev(G.tick(plant(tm, late, codes, nm, a0, a1, a2), state_of(u, clock, warm)), 0n), gn0, gp0, a0, g0), Tk.owes(lev(G.tick(plant(tm, late, codes, nm, a0, a1, a2), state_of(u, clock, warm)), 1n), gn1, gp1, a1, g1), Tk.owes(lev(G.tick(plant(tm, late, codes, nm, a0, a1, a2), state_of(u, clock, warm)), 2n), gn2, gp2, a2, g2)), Books(u, u2, sold, N, D, V)))>>

# ---- The order ----

def wake_past(w: Bool, +i: Nat, +rest: +List<Nat>) -> {M.wake(w, i, 0n <> rest) == 0n <> M.wake(w, i, rest) : +List<Nat>}:
  match w:
    case True{}:
      {==}
    case False{}:
      {==}

def ord_fed_4(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n5: Nat, +n6: Nat, +n7: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{}, rest, n, n5, n6, n7)) -> Or.Ord(Nil{}, M.wake(Fe.woke(Fe.went(x), n), 4n, rest), Lo.nap(Fe.belt_of(x)), n5, n6, n7):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{}, rest, _, n5, n6, n7)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 4n, rest), _, n5, n6, n7)
      Or.ord_wake_4(Nil{}, rest, n, n5, n6, n7, or)

def ord_fed_5(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n4: Nat, +n6: Nat, +n7: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{}, rest, n4, n, n6, n7)) -> Or.Ord(Nil{}, M.wake(Fe.woke(Fe.went(x), n), 5n, rest), n4, Lo.nap(Fe.belt_of(x)), n6, n7):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{}, rest, n4, _, n6, n7)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 5n, rest), n4, _, n6, n7)
      Or.ord_wake_5(Nil{}, rest, n4, n, n6, n7, or)

def ord_fed_6(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n7: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{}, rest, n4, n5, n, n7)) -> Or.Ord(Nil{}, M.wake(Fe.woke(Fe.went(x), n), 6n, rest), n4, n5, Lo.nap(Fe.belt_of(x)), n7):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{}, rest, n4, n5, _, n7)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 6n, rest), n4, n5, _, n7)
      Or.ord_wake_6(Nil{}, rest, n4, n5, n, n7, or)

def room_back(+ds: +List<Nat>, +s: Nat, +h: Po.Room(ds, Nil{}, s, 8n)) -> Po.Room(Nil{}, List.reverse.go(&2, Nat, ds, Nil{}), s, 8n):
  %Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Each{}), Nat.add(Tu.tally(ds, Tu.Each{}), 0n), Tk.tally_back(ds, Tu.Each{})) : T.Le(Nat.add(0n, Nat.add(_, s)), 8n)
  +l = {Tu.tally(ds, Tu.Each{}) : Nat}
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, T.K{8n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{8n}}], [Tu.tally(ds, Tu.Each{}), s], (h, Unit{}), {==})

def ord_back(+ds: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, or: Or.Ord(ds, Nil{}, n4, n5, n6, n7)) -> Or.Ord(Nil{}, List.reverse.go(&2, Nat, ds, Nil{}), n4, n5, n6, n7):
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  (c4, r4) = r3
  (c5, r5) = r4
  (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{4n}), Nat.add(Tu.tally(ds, Tu.Of{4n}), 0n), Po.awake(n4), Tk.tally_back(ds, Tu.Of{4n}), c0), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{5n}), Nat.add(Tu.tally(ds, Tu.Of{5n}), 0n), Po.awake(n5), Tk.tally_back(ds, Tu.Of{5n}), c1), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{6n}), Nat.add(Tu.tally(ds, Tu.Of{6n}), 0n), Po.awake(n6), Tk.tally_back(ds, Tu.Of{6n}), c2), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{7n}), Nat.add(Tu.tally(ds, Tu.Of{7n}), 0n), Po.awake(n7), Tk.tally_back(ds, Tu.Of{7n}), c3), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{0n}), Nat.add(Tu.tally(ds, Tu.Of{0n}), 0n), 0n, Tk.tally_back(ds, Tu.Of{0n}), c4), (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Past{12n}), Nat.add(Tu.tally(ds, Tu.Past{12n}), 0n), 0n, Tk.tally_back(ds, Tu.Past{12n}), c5), room_back(ds, Nat.add(Po.slept(n4), Nat.add(Po.slept(n5), Nat.add(Po.slept(n6), Po.slept(n7)))), r5)))))))

def few_room(+l: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.add(l, s)), 8n)) -> T.Le(l, 47n):
  T.lin(T.Claim{T.V{0n}, T.K{47n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}, T.K{8n}}], [l, s], (h, Unit{}), {==})

def few_left(+rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, or: Or.Ord(Nil{}, rest, n4, n5, n6, n7)) -> T.Le(Tu.tally(rest, Tu.Each{}), 47n):
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  (c4, r4) = r3
  (c5, r5) = r4
  few_room(Tu.tally(rest, Tu.Each{}), Nat.add(Po.slept(n4), Nat.add(Po.slept(n5), Nat.add(Po.slept(n6), Po.slept(n7)))), r5)

# ---- The feeds ----

def Got_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, x => M.Both({G.fill(G.Feed{Some{4n}, Game.South{}, 8n, 0n, R.Rate{M.ones(came), 0n}}, Sc.parts(tm, late, codes), t, level, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, Fe.belt_of(x), C, Y, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 4n, rest), 0n)} : G.Fill}, Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x))>

def filled_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr, +h: {G.fill.go(6n, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, 8n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)}) == G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, Fe.belt_of(x), C, Y, O, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 4n, 0n <> rest), 0n)} : G.Fill}) -> {G.fill(G.Feed{Some{4n}, Game.South{}, 8n, 0n, R.Rate{M.ones(came), 0n}}, Sc.parts(tm, late, codes), t, level, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, Fe.belt_of(x), C, Y, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 4n, rest), 0n)} : G.Fill}:
  %Equal.sym(G.Fill, G.fill.go(6n, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, 8n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)}), G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, Fe.belt_of(x), C, Y, O, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 4n, 0n <> rest), 0n)}, h) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, Fe.belt_of(x), C, Y, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 4n, rest), 0n)} : G.Fill}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 4n, 0n <> rest), 0n <> M.wake(Fe.woke(Fe.went(x), n), 4n, rest), wake_past(Fe.woke(Fe.went(x), n), 4n, rest)) : {G.capped(1n, G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, Fe.belt_of(x), C, Y, O, z0, z1, z3, Nil{}, _, 0n)}) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, Fe.belt_of(x), C, Y, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 4n, rest), 0n)} : G.Fill}
  {==}

def got_4.of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, e: Fd.End_4(6n, tm, late, codes, t, m, C, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)) -> Got_4(tm, late, codes, t, came, m, C, Y, O, z0, z1, z3, rest, b, low, n, level, rs, wt):
  (+x, r) = e
  (+h, wn) = r
  (x, (filled_4(tm, late, codes, t, came, m, C, Y, O, z0, z1, z3, rest, b, low, n, level, x, h), wn))

def got_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +kw: Ta.K(rs, b, low, wt)) -> Got_4(tm, late, codes, t, came, m, C, Y, O, z0, z1, z3, rest, b, low, n, level, rs, wt):
  got_4.of(tm, late, codes, t, came, m, C, Y, O, z0, z1, z3, rest, b, low, n, level, rs, wt, Fd.rounds_4.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, m, C, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {==}))

# What a feed leaves for the belt: PyraIn.In again, with the new debt.
def owed_4(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, Cq, ew, gn, gp, g, came, W, lag, a), +e: {Tu.tally(rest2, Tu.Of{4n}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, Cq, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{4n})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (i1, i2) = i
      (Be.in_as(On.Bt{b2, low2, n2}, rs, N, q, Cq, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{4n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{4n}), Po.awake(n2), e), i1), i2)

def Got_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, x => M.Both({G.fill(G.Feed{Some{5n}, Game.South{}, 9n, 1n, R.Rate{M.ones(came), 0n}}, Sc.parts(tm, late, codes), t, level, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, S, Fe.belt_of(x), Y, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 5n, rest), 0n)} : G.Fill}, Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x))>

def filled_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr, +h: {G.fill.go(6n, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, 9n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)}) == G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, S, Fe.belt_of(x), Y, O, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 5n, 0n <> rest), 0n)} : G.Fill}) -> {G.fill(G.Feed{Some{5n}, Game.South{}, 9n, 1n, R.Rate{M.ones(came), 0n}}, Sc.parts(tm, late, codes), t, level, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, S, Fe.belt_of(x), Y, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 5n, rest), 0n)} : G.Fill}:
  %Equal.sym(G.Fill, G.fill.go(6n, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, 9n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)}), G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, S, Fe.belt_of(x), Y, O, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 5n, 0n <> rest), 0n)}, h) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, S, Fe.belt_of(x), Y, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 5n, rest), 0n)} : G.Fill}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 5n, 0n <> rest), 0n <> M.wake(Fe.woke(Fe.went(x), n), 5n, rest), wake_past(Fe.woke(Fe.went(x), n), 5n, rest)) : {G.capped(1n, G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, S, Fe.belt_of(x), Y, O, z0, z1, z3, Nil{}, _, 0n)}) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, S, Fe.belt_of(x), Y, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 5n, rest), 0n)} : G.Fill}
  {==}

def got_5.of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, e: Fd.End_5(6n, tm, late, codes, t, m, S, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)) -> Got_5(tm, late, codes, t, came, m, S, Y, O, z0, z1, z3, rest, b, low, n, level, rs, wt):
  (+x, r) = e
  (+h, wn) = r
  (x, (filled_5(tm, late, codes, t, came, m, S, Y, O, z0, z1, z3, rest, b, low, n, level, x, h), wn))

def got_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +kw: Ta.K(rs, b, low, wt)) -> Got_5(tm, late, codes, t, came, m, S, Y, O, z0, z1, z3, rest, b, low, n, level, rs, wt):
  got_5.of(tm, late, codes, t, came, m, S, Y, O, z0, z1, z3, rest, b, low, n, level, rs, wt, Fd.rounds_5.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, m, S, Y, O, z0, z1, z3, Nil{}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {==}))

# What a feed leaves for the belt: PyraIn.In again, with the new debt.
def owed_5(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, Cq, ew, gn, gp, g, came, W, lag, a), +e: {Tu.tally(rest2, Tu.Of{5n}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, Cq, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{5n})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (i1, i2) = i
      (Be.in_as(On.Bt{b2, low2, n2}, rs, N, q, Cq, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{5n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{5n}), Po.awake(n2), e), i1), i2)

def Got_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, x => M.Both({G.fill(G.Feed{Some{6n}, Game.West{}, 10n, 3n, R.Rate{M.ones(came), 0n}}, Sc.parts(tm, late, codes), t, level, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, S, C, Fe.belt_of(x), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest), 0n)} : G.Fill}, Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x))>

def filled_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr, +h: {G.fill.go(6n, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, 10n, 1n, 3n, G.Fill{Nat.add(M.ones(came), level), 0n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)}) == G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, S, C, Fe.belt_of(x), O, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> rest), 0n)} : G.Fill}) -> {G.fill(G.Feed{Some{6n}, Game.West{}, 10n, 3n, R.Rate{M.ones(came), 0n}}, Sc.parts(tm, late, codes), t, level, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, S, C, Fe.belt_of(x), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest), 0n)} : G.Fill}:
  %Equal.sym(G.Fill, G.fill.go(6n, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, 10n, 1n, 3n, G.Fill{Nat.add(M.ones(came), level), 0n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)}), G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, S, C, Fe.belt_of(x), O, z0, z1, z3, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> rest), 0n)}, h) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, S, C, Fe.belt_of(x), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest), 0n)} : G.Fill}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> rest), 0n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest), wake_past(Fe.woke(Fe.went(x), n), 6n, rest)) : {G.capped(1n, G.Fill{Fe.level_of(x), Fe.count_of(x), Cu.work(m, S, C, Fe.belt_of(x), O, z0, z1, z3, Nil{}, _, 0n)}) == G.Fill{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), Cu.work(m, S, C, Fe.belt_of(x), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 6n, rest), 0n)} : G.Fill}
  {==}

def got_6.of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, e: Fd.End_6(6n, tm, late, codes, t, m, S, C, O, z0, z1, z3, Nil{}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)) -> Got_6(tm, late, codes, t, came, m, S, C, O, z0, z1, z3, rest, b, low, n, level, rs, wt):
  (+x, r) = e
  (+h, wn) = r
  (x, (filled_6(tm, late, codes, t, came, m, S, C, O, z0, z1, z3, rest, b, low, n, level, x, h), wn))

def got_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +rs: +List<Ta.Page>, +wt: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +kw: Ta.K(rs, b, low, wt)) -> Got_6(tm, late, codes, t, came, m, S, C, O, z0, z1, z3, rest, b, low, n, level, rs, wt):
  got_6.of(tm, late, codes, t, came, m, S, C, O, z0, z1, z3, rest, b, low, n, level, rs, wt, Fd.rounds_6.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, m, S, C, O, z0, z1, z3, Nil{}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {==}))

# What a feed leaves for the belt: PyraIn.In again, with the new debt.
def owed_6(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, Cq, ew, gn, gp, g, came, W, lag, a), +e: {Tu.tally(rest2, Tu.Of{6n}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, Cq, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{6n})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (i1, i2) = i
      (Be.in_as(On.Bt{b2, low2, n2}, rs, N, q, Cq, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{6n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{6n}), Po.awake(n2), e), i1), i2)

# ---- All three feeds ----

def tick_is(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +a0: Bool, +a1: Bool, +a2: Bool, +g0: Nat, +g1: Nat, +g2: Nat, +clock: Nat, +warm: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +b0: Li.Pos, +low0: U32, +n0: Nat, +b1: Li.Pos, +low1: U32, +n1: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr, +h0: {G.fill(G.Feed{Some{4n}, Game.South{}, 8n, 0n, R.Rate{M.ones(a0), 0n}}, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), l0, Cu.work(Cu.Kt{s, c, k, y, p, tn}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)) == G.Fill{Nat.min(Fe.level_of(x0), 5n), Fe.count_of(x0), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest), 0n)} : G.Fill}, +h1: {G.fill(G.Feed{Some{5n}, Game.South{}, 9n, 1n, R.Rate{M.ones(a1), 0n}}, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), l1, Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x1), 5n), Fe.count_of(x1), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest)), 0n)} : G.Fill}, +h2: {G.fill(G.Feed{Some{6n}, Game.West{}, 10n, 3n, R.Rate{M.ones(a2), 0n}}, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), l2, Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest)), 0n)) == G.Fill{Nat.min(Fe.level_of(x2), 5n), Fe.count_of(x2), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n)} : G.Fill}) -> {G.tick(plant(tm, late, codes, nm, a0, a1, a2), G.State{Cu.cells(Cu.Kt{s, c, k, y, p, tn}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3), 0n <> rest, [l0, l1, l2], clock, warm, False{}}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(48n, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n))}, B.later(clock), False{}) : G.After}:
  %Equal.sym(G.Fill, G.fill(G.Feed{Some{4n}, Game.South{}, 8n, 0n, R.Rate{M.ones(a0), 0n}}, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), l0, Cu.work(Cu.Kt{s, c, k, y, p, tn}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)), G.Fill{Nat.min(Fe.level_of(x0), 5n), Fe.count_of(x0), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest), 0n)}, h0) : {G.close(G.ran(Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), G.pour([G.Feed{Some{5n}, Game.South{}, 9n, 1n, R.Rate{M.ones(a1), 0n}}, G.Feed{Some{6n}, Game.West{}, 10n, 3n, R.Rate{M.ones(a2), 0n}}], Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), [l1, l2], G.absorb(_, G.Pour{Nil{}, Cu.work(Cu.Kt{s, c, k, y, p, tn}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)}))), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(48n, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n))}, B.later(clock), False{}) : G.After}
  %Equal.sym(G.Fill, G.fill(G.Feed{Some{5n}, Game.South{}, 9n, 1n, R.Rate{M.ones(a1), 0n}}, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), l1, Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest), 0n)), G.Fill{Nat.min(Fe.level_of(x1), 5n), Fe.count_of(x1), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest)), 0n)}, h1) : {G.close(G.ran(Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), G.pour([G.Feed{Some{6n}, Game.West{}, 10n, 3n, R.Rate{M.ones(a2), 0n}}], Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), [l2], G.absorb(_, G.Pour{[Nat.min(Fe.level_of(x0), 5n)], Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest), 0n)}))), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(48n, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n))}, B.later(clock), False{}) : G.After}
  %Equal.sym(G.Fill, G.fill(G.Feed{Some{6n}, Game.West{}, 10n, 3n, R.Rate{M.ones(a2), 0n}}, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), l2, Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest)), 0n)), G.Fill{Nat.min(Fe.level_of(x2), 5n), Fe.count_of(x2), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n)}, h2) : {G.close(G.ran(Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), G.absorb(_, G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n)], Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest)), 0n)})), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(48n, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n))}, B.later(clock), False{}) : G.After}
  {==}

def lev_eq(w: G.Work, +i: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +clock: Nat) -> {lev(G.close(G.Pour{[l0, l1, l2], w}, clock, False{}), i) == S.nth_nat([l0, l1, l2], i) : Nat}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def lev_is(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +a0: Bool, +a1: Bool, +a2: Bool, +g0: Nat, +g1: Nat, +g2: Nat, +clock: Nat, +warm: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +b0: Li.Pos, +low0: U32, +n0: Nat, +b1: Li.Pos, +low1: U32, +n1: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr, +i: Nat, +h: {G.tick(plant(tm, late, codes, nm, a0, a1, a2), G.State{Cu.cells(Cu.Kt{s, c, k, y, p, tn}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3), 0n <> rest, [l0, l1, l2], clock, warm, False{}}) == G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(48n, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n))}, B.later(clock), False{}) : G.After}) -> {lev(G.tick(plant(tm, late, codes, nm, a0, a1, a2), G.State{Cu.cells(Cu.Kt{s, c, k, y, p, tn}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3), 0n <> rest, [l0, l1, l2], clock, warm, False{}}), i) == S.nth_nat([Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], i) : Nat}:
  %Equal.sym(G.After, G.tick(plant(tm, late, codes, nm, a0, a1, a2), G.State{Cu.cells(Cu.Kt{s, c, k, y, p, tn}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3), 0n <> rest, [l0, l1, l2], clock, warm, False{}}), G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], G.run(48n, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n))}, B.later(clock), False{}), h) : {lev(_, i) == S.nth_nat([Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], i) : Nat}
  lev_eq(G.run(48n, Sc.parts(tm, late, codes), B.tick_of(B.later(clock), warm), Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))), 0n)), i, Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n), B.later(clock))
