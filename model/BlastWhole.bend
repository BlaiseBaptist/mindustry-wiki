import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./BlastFeed.bend as Bf
import ./BlastLoop.bend as Bp
import ./BlastOne.bend as Bl
import ./BlastOrder.bend as Bo
import ./BlastSteps.bend as Se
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
import ./PyraNext.bend as Pn
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTick.bend as Tk
import ./PyraTurns.bend as Tu
import ./PyraWhole.bend as Pw
import ./Rate.bend as R
import ./Timing.bend as T

# From the state of the 4x2 of BlastOne.bend between two ticks to the state after the
# next one, and what the tick made. Written by explore/blast/gen_whole.py and fill.py.

type Id is Data:
  Id{s: Nat, c: Nat, p: U32, tn: Nat, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, order: +List<Nat>, r: Nat, lag: Nat, lagS: Nat, l0: Nat, l1: Nat}

def state_of(w: Id, clock: Nat, warm: Bool) -> G.State:
  match w:
    case Id{s, c, p, tn, S, C, O, x, y, order, r, lag, lagS, l0, l1}:
      G.State{Bl.cells(Bl.Mx{s, c, p, tn}, S, C, O, x, y), order, [l0, l1], clock, warm, False{}}

def Quiet(+tm: M.Timing, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +order: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat) -> Data:
  M.Both(Bo.Ord(32n, Nil{}, order, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Bp.naps(S, C, O, x, y), Or.slept(Lo.nap(O))), M.Both(Lo.In_b(S, rsS, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(r, D), lag, s, 0n), M.Both(Lo.In_b(C, rsS, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(r, D), lag, c, 0n), M.Both(Be.Left(tm, r, p), M.Both(Lo.Out(O, rsO, r, 0n, 0n), M.Both(T.Le(lag, top), M.Both(Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V), M.Both(T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q))))))))))

def Quiet_id(+tm: M.Timing, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, w: Id) -> Data:
  match w:
    case Id{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +order, +r, +lag, +lagS, +l0, +l1}:
      Quiet(tm, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, s, c, p, tn, S, C, O, x, y, order, r, lag, lagS, l0, l1)

def lag_of(w: Id) -> Nat:
  match w:
    case Id{s, c, p, tn, S, C, O, x, y, order, r, lag, lagS, l0, l1}:
      lag

def lagS_of(w: Id) -> Nat:
  match w:
    case Id{s, c, p, tn, S, C, O, x, y, order, r, lag, lagS, l0, l1}:
      lagS

def craft_of(w: Id) -> U32:
  match w:
    case Id{s, c, p, tn, S, C, O, x, y, order, r, lag, lagS, l0, l1}:
      p

def ord_fed_1(f: Fe.Fr, +todo: +List<Nat>, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, w: Tk.Woke(f, n), h: Bo.Ord(32n, Nil{}, todo, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b, low, n}, C, O, x, y), Or.slept(Lo.nap(O)))) ->
    Bo.Ord(32n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 1n, todo), 1n, Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Bp.naps(Fe.belt_of(f), C, O, x, y), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Bo.Ord(32n, Nil{}, M.wake(Fe.woke(k, n), 1n, todo), 1n, _, Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), _, Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b2, low2, n2}, C, O, x, y), Or.slept(Lo.nap(O)))
      Bf.ord_woke_1(Fe.woke(k, n), todo, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b, low, n}, C, O, x, y), Or.slept(Lo.nap(O)), Bp.naps(On.Bt{b2, low2, n2}, C, O, x, y), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{6n}}], [M.ones(Fe.woke(k, n)), Or.slept(n2), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_2(f: Fe.Fr, +todo: +List<Nat>, +S: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, w: Tk.Woke(f, n), h: Bo.Ord(32n, Nil{}, todo, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Bp.naps(S, On.Bt{b, low, n}, O, x, y), Or.slept(Lo.nap(O)))) ->
    Bo.Ord(32n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 2n, todo), 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Bp.naps(S, Fe.belt_of(f), O, x, y), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Bo.Ord(32n, Nil{}, M.wake(Fe.woke(k, n), 2n, todo), 1n, Or.awake(Lo.nap(S)), _, Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), _, Or.awake(Lo.nap(O)), Bp.naps(S, On.Bt{b2, low2, n2}, O, x, y), Or.slept(Lo.nap(O)))
      Bf.ord_woke_2(Fe.woke(k, n), todo, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Bp.naps(S, On.Bt{b, low, n}, O, x, y), Or.slept(Lo.nap(O)), Bp.naps(S, On.Bt{b2, low2, n2}, O, x, y), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{6n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(S)), Or.slept(n2), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

# ---- Into the update loop ----

def begun(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat,
  h: Bo.Ord(32n, Nil{}, todo, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Bp.naps(S, C, O, x, y), Or.slept(Lo.nap(O))), iS: Lo.In_b(S, rsS, N, q, C1, E0, Nat.mul(r, D), Nat.add(lag, N), s, Or.awake(Lo.nap(S))), iC: Lo.In_b(C, rsS, N, q, C1, E1, Nat.mul(r, D), Nat.add(lag, N), c, Or.awake(Lo.nap(C))),
  lf: Be.Left(tm, r, p), o: Lo.Out(O, rsO, r, 0n, 0n), +m: T.Le(lag, top), cold: Lo.Cold(Lo.power(late, t), Nat.add(lag, N), top), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)) -> Bp.Inv_st(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p, Nat.add(lagS, N), Nat.add(lag, N), 32n, Bp.St{s, c, p, tn, S, C, O, x, y, Nil{}, todo, 0n, r, Nat.add(lag, N), Nat.add(lagS, N), 0n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O))}):
  (h, (iS, (iC, (lf, (Pw.out_up(O, rsO, r, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.V{2n}}], [lag, N, top], (m, Unit{}), {==}), (cold, (Pw.sell_up(tm, lagS, r, D, lag, Lo.held(O), V, N, se), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [lagS, N], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [lag, N], Unit{}, {==}), ({==}, {==})))))))))))

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wk = 1 when the
# mixer worked. g0, g1: what each inlet owes then.
def Next(tm: M.Timing, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wk => M.Both({e == G.After{state_of(w, clock, True{}), sold} : G.After}, M.Both(Quiet_id(tm, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, w), M.Both(T.Le(sum0, Nat.add(lagS_of(w), Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag_of(w), Nat.mul(wk, D))), Lo.Did(0n, wk, craft_of(w), p0, tm)))))>>>

def Turned(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Bo.Ord(32n, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, v1, v2, v3, v1, v2, v3, s, o), M.Both({u0 == 0n : Nat}, M.Both({u1 == 0n : Nat}, M.Both({u2 == 0n : Nat}, {u3 == 0n : Nat}))))

def ord_turned.at(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, t0: M.Both(Or.Seat(Tu.Of{0n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {u0 == 0n : Nat}), t1: M.Both(Or.Seat(Tu.Of{1n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v1, v1), {u1 == 0n : Nat}), t2: M.Both(Or.Seat(Tu.Of{2n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v2, v2), {u2 == 0n : Nat}), t3: M.Both(Or.Seat(Tu.Of{3n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v3, v3), {u3 == 0n : Nat}), t4: M.Both(Or.Seat(Tu.Past{8n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, 0n), {0n == 0n : Nat}), rf: M.Both(Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 6n), Or.Fuel(List.reverse.go(&2, Nat, done, Nil{}), o, 32n))) -> Turned(done, u0, u1, u2, u3, v1, v2, v3, s, o):
  (a0, b0) = t0
  (a1, b1) = t1
  (a2, b2) = t2
  (a3, b3) = t3
  (a4, b4) = t4
  ((a0, (a1, (a2, (a3, (a4, rf))))), (b0, (b1, (b2, b3))))

def ord_turned(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: Bo.Ord(f, done, Nil{}, u0, u1, u2, u3, v1, v2, v3, s, o), +go: T.Le(o, 1n)) -> Turned(done, u0, u1, u2, u3, v1, v2, v3, s, o):
  (h0, x0) = h
  (h1, x1) = x0
  (h2, x2) = x1
  (h3, x3) = x2
  (hp, x4) = x3
  (+hr, hf) = x4
  +room = {(%Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), Tu.Each{}), Nat.add(Tu.tally(done, Tu.Each{}), 0n), Tu.tally_turn(done, Nil{}, Tu.Each{})) : T.Le(Nat.add(_, s), 6n); T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{6n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{6n}}], [Tu.tally(done, Tu.Each{}), s], (hr, Unit{}), {==})) : Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 6n)}
  ord_turned.at(done, u0, u1, u2, u3, v1, v2, v3, s, o, Pw.turned(Tu.Of{0n}, done, 1n, u0, h0), Pw.turned(Tu.Of{1n}, done, v1, u1, h1), Pw.turned(Tu.Of{2n}, done, v2, u2, h2), Pw.turned(Tu.Of{3n}, done, v3, u3, h3), Pw.turned(Tu.Past{8n}, done, 0n, 0n, hp), (room, Bf.fuel_room(List.reverse.go(&2, Nat, done, Nil{}), s, o, room, go)))

def quiet_after(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)),
  tu: Turned(done, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Bp.naps(S, C, O, x, y), Or.slept(Lo.nap(O))), iS: Lo.In_b(S, rsS, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(r, D), lag, s, u1), iC: Lo.In_b(C, rsS, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(r, D), lag, c, u2),
  lf: Be.Left(tm, r, p), o: Lo.Out(O, rsO, r, u0, u3), m: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V), hs: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), hl: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), di: Lo.Did(u0, wk, p, p0, tm)) ->
    Next(tm, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1], Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, Nil{}, sold)}, clock, False{})):
  (od, x0) = tu
  (z00, x1) = x0
  (e1, x2) = x1
  (e2, e3) = x2
  +e0 = {z00 : {u0 == 0n : Nat}}
  (Id{s, c, p, tn, S, C, O, x, y, List.reverse.go(&2, Nat, done, Nil{}), r, lag, lagS, l0, l1}, (sold, (wk, ({==}, ((od, ((%e1 : Lo.In_b(S, rsS, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(r, D), lag, s, _); iS), ((%e2 : Lo.In_b(C, rsS, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(r, D), lag, c, _); iC), (lf, ((%e3 : Lo.Out(O, rsO, r, 0n, _); %e0 : Lo.Out(O, rsO, r, _, u3); o), (Pw.no_more(lag, top, N, (%e0 : T.Le(lag, Nat.add(top, Nat.mul(_, N))); m)), (se, (ee0, ee1)))))))),
    (hs, (hl, (%e0 : Lo.Did(_, wk, p, p0, tm); di))))))))

# The loop has ended: x is its last state.
def looped(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +f: Nat, +l0: Nat, +l1: Nat, +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)),
  st: Bp.St, em: M.Yes(Lo.empty(Bp.todo_of(st))), inv: Bp.Inv_st(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, Cr.credit(l0, g0, q, ew0), Cr.credit(l1, g1, q, ew1), p0, sum0, lag0, f, st)) -> Next(tm, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1], Bp.work_st(st)}, clock, False{})):
  match st:
    case Bp.St{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, Nil{}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3}:
      (od, x0) = inv
      (iS, x1) = x0
      (iC, x2) = x1
      (lf, x3) = x2
      (o, x4) = x3
      (m, x5) = x4
      (cold, x6) = x5
      (se, x7) = x6
      (hs, x8) = x7
      (hl, di) = x8
      quiet_after(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, p0, sum0, lag0, clock, s, c, p, tn, S, C, O, x, y, done, sold, r, lag, lagS, l0, l1, wk, u0, u1, u2, u3, ee0, ee1,
        ord_turned(f, done, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Bp.naps(S, C, O, x, y), Or.slept(Lo.nap(O)), od, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), iS, iC, lf, o, m, se, hs, hl, di)
    case Bp.St{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, Con{i, rest}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3}:
      Empty.absurd(Next(tm, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1], Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, i <> rest, sold)}, clock, False{})), M.clash(em))

def ended(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +l0: Nat, +l1: Nat, +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), +w: G.Work, en: Bp.End(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, Cr.credit(l0, g0, q, ew0), Cr.credit(l1, g1, q, ew1), p0, sum0, lag0, w)) -> Next(tm, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1], w}, clock, False{})):
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Bp.work_st(st), e) : Next(tm, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1], _}, clock, False{}))
  looped(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, ew0, ew1, g0, g1, p0, sum0, lag0, clock, f, l0, l1, ee0, ee1, st, em, inv)
