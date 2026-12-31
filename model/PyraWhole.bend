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
import ./PyraTick.bend as Tk
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# From the state of the 4x2 between two ticks to the state after the next one, and
# what the tick made. Written by explore/pyratite/gen_whole.py and fill.py.

type Id is Data:
  Id{a: Nat, s: Nat, c: Nat, p: U32, tn: Nat, S: On.Bt, O: On.Bt, L: On.Bt, C: On.Bt, x: Nat, y: Nat, z: Nat, order: +List<Nat>, r: Nat, lag: Nat, lagS: Nat, l0: Nat, l1: Nat, l2: Nat}

def state_of(q: Id, clock: Nat, warm: Bool) -> G.State:
  match q:
    case Id{a, s, c, p, tn, S, O, L, C, x, y, z, order, r, lag, lagS, l0, l1, l2}:
      G.State{On.cells(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z), order, [l0, l1, l2], clock, warm, False{}}

def Quiet(+tm: M.Timing, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +order: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat, +l2: Nat) -> Data:
  M.Both(Or.Ord(44n, Nil{}, order, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Lo.naps(S, O, L, C, x, y, z), Or.slept(Lo.nap(O))),
    M.Both(Lo.In_b(L, rsI, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(r, D), lag, a, 0n),
      M.Both(Lo.In_b(S, rsS, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(r, D), lag, s, 0n),
        M.Both(Lo.In_b(C, rsI, N, qc, C2, Cr.credit(l2, g2, qc, ew2), Nat.mul(r, D), lag, c, 0n),
          M.Both(Be.Left(tm, r, p),
            M.Both(Lo.Out(O, rsO, r, 0n, 0n),
              M.Both(T.Le(lag, top),
                M.Both(Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V),
                  M.Both(T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), M.Both(T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc))))))))))))

def Quiet_id(+tm: M.Timing, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, w: Id) -> Data:
  match w:
    case Id{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +order, +r, +lag, +lagS, +l0, +l1, +l2}:
      Quiet(tm, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, a, s, c, p, tn, S, O, L, C, x, y, z, order, r, lag, lagS, l0, l1, l2)

def lag_of(w: Id) -> Nat:
  match w:
    case Id{a, s, c, p, tn, S, O, L, C, x, y, z, order, r, lag, lagS, l0, l1, l2}:
      lag

def lagS_of(w: Id) -> Nat:
  match w:
    case Id{a, s, c, p, tn, S, O, L, C, x, y, z, order, r, lag, lagS, l0, l1, l2}:
      lagS

def craft_of(w: Id) -> U32:
  match w:
    case Id{a, s, c, p, tn, S, O, L, C, x, y, z, order, r, lag, lagS, l0, l1, l2}:
      p

def level(w: Id, i: Nat) -> Nat:
  match w:
    case Id{a, s, c, p, tn, S, O, L, C, x, y, z, order, r, lag, lagS, l0, l1, l2}:
      S.nth_nat([l0, l1, l2], i)

def owes(+l: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat) -> Nat:
  Cr.owes(Nat.is_le(5n, l), gn, gp, came, g)

def ord_fed_5(f: Fe.Fr, +todo: +List<Nat>, +S: On.Bt, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, +z: Nat, w: Tk.Woke(f, n), h: Or.Ord(44n, Nil{}, todo, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Lo.naps(S, O, On.Bt{b, low, n}, C, x, y, z), Or.slept(Lo.nap(O)))) ->
    Or.Ord(44n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 5n, todo), 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(C)), Lo.naps(S, O, Fe.belt_of(f), C, x, y, z), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Or.Ord(44n, Nil{}, M.wake(Fe.woke(k, n), 5n, todo), 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), _, Or.awake(Lo.nap(C)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), _, Or.awake(Lo.nap(C)), Lo.naps(S, O, On.Bt{b2, low2, n2}, C, x, y, z), Or.slept(Lo.nap(O)))
      Tk.ord_woke_5(Fe.woke(k, n), todo, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Lo.naps(S, O, On.Bt{b, low, n}, C, x, y, z), Or.slept(Lo.nap(O)), Lo.naps(S, O, On.Bt{b2, low2, n2}, C, x, y, z), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{8n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(O)), Or.slept(n2), Or.slept(Lo.nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_1(f: Fe.Fr, +todo: +List<Nat>, +L: On.Bt, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, +z: Nat, w: Tk.Woke(f, n), h: Or.Ord(44n, Nil{}, todo, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Lo.naps(On.Bt{b, low, n}, O, L, C, x, y, z), Or.slept(Lo.nap(O)))) ->
    Or.Ord(44n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 1n, todo), 1n, Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Lo.naps(Fe.belt_of(f), O, L, C, x, y, z), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Or.Ord(44n, Nil{}, M.wake(Fe.woke(k, n), 1n, todo), 1n, _, Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), _, Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Lo.naps(On.Bt{b2, low2, n2}, O, L, C, x, y, z), Or.slept(Lo.nap(O)))
      Tk.ord_woke_1(Fe.woke(k, n), todo, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Lo.naps(On.Bt{b, low, n}, O, L, C, x, y, z), Or.slept(Lo.nap(O)), Lo.naps(On.Bt{b2, low2, n2}, O, L, C, x, y, z), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.Plus{T.V{8n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{8n}}], [M.ones(Fe.woke(k, n)), Or.slept(n2), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(L)), Or.slept(Lo.nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_6(f: Fe.Fr, +todo: +List<Nat>, +S: On.Bt, +L: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, +z: Nat, w: Tk.Woke(f, n), h: Or.Ord(44n, Nil{}, todo, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Lo.naps(S, O, L, On.Bt{b, low, n}, x, y, z), Or.slept(Lo.nap(O)))) ->
    Or.Ord(44n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 6n, todo), 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(Fe.belt_of(f))), Lo.naps(S, O, L, Fe.belt_of(f), x, y, z), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Or.Ord(44n, Nil{}, M.wake(Fe.woke(k, n), 6n, todo), 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), _, Lo.naps(S, O, L, On.Bt{b2, low2, n2}, x, y, z), Or.slept(Lo.nap(O)))
      Tk.ord_woke_6(Fe.woke(k, n), todo, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Lo.naps(S, O, L, On.Bt{b, low, n}, x, y, z), Or.slept(Lo.nap(O)), Lo.naps(S, O, L, On.Bt{b2, low2, n2}, x, y, z), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{8n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(L)), Or.slept(n2), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

# ---- Into the update loop ----

def out_up(O: On.Bt, +rs: +List<Ta.Page>, +r: Nat, o: Lo.Out(O, rs, r, 0n, 0n)) -> Lo.Out(O, rs, r, 1n, Or.awake(Lo.nap(O))):
  match O:
    case On.Bt{Li.P0{}, low, n}:
      o
    case On.Bt{Li.P1{h0}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Or.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))
    case On.Bt{Li.P2{h0, h1}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Or.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))
    case On.Bt{Li.P3{h0, h1, h2}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Or.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))

def sell_up.at(+rD: Nat, +nV: Nat, +lagS: Nat, +D: Nat, +lag: Nat, +N: Nat, +h: T.Le(Nat.add(lagS, rD), Nat.add(lag, Nat.add(nV, Nat.mul(79n, D))))) -> T.Le(Nat.add(Nat.add(lagS, N), rD), Nat.add(Nat.add(lag, N), Nat.add(nV, Nat.mul(79n, D)))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{4n}, T.Times{79n, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{79n, T.V{5n}}}}}], [lagS, N, rD, lag, nV, D], (h, Unit{}), {==})

def sell_up(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +N: Nat, h: Lo.Sell(tm, lagS, r, D, lag, n, V)) -> Lo.Sell(tm, Nat.add(lagS, N), r, D, Nat.add(lag, N), n, V):
  match tm:
    case M.Nominal{}:
      sell_up.at(Nat.mul(r, D), Nat.mul(n, V), lagS, D, lag, N, h)
    case M.Float{}:
      Unit{}

def in_belt(f: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +R: Nat, +lag: Nat, +a: Nat, h: Fi.In_of(f, rs, N, q, C, ew, gn, gp, g, came, R, lag, a)) ->
    M.Both(Lo.In_b(Fe.belt_of(f), rs, N, q, C, Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), R, lag, a, Or.awake(Lo.nap(Fe.belt_of(f)))), T.Le(Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), Nat.mul(5n, q))):
  match f:
    case Fe.Fr{lv, count, b, low, n, k}:
      h

def begun(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat,
  h: Or.Ord(44n, Nil{}, todo, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Lo.naps(S, O, L, C, x, y, z), Or.slept(Lo.nap(O))), iL: Lo.In_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), Nat.add(lag, N), a, Or.awake(Lo.nap(L))), iS: Lo.In_b(S, rsS, N, q, C1, E1, Nat.mul(r, D), Nat.add(lag, N), s, Or.awake(Lo.nap(S))), iC: Lo.In_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), Nat.add(lag, N), c, Or.awake(Lo.nap(C))),
  lf: Be.Left(tm, r, p), o: Lo.Out(O, rsO, r, 0n, 0n), +m: T.Le(lag, top), cold: Lo.Cold(Lo.power(late, t), Nat.add(lag, N), top), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)) -> Lo.Inv_st(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p, Nat.add(lagS, N), Nat.add(lag, N), 44n, Lo.St{a, s, c, p, tn, S, O, L, C, x, y, z, Nil{}, todo, 0n, r, Nat.add(lag, N), Nat.add(lagS, N), 0n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C))}):
  (h, (iL, (iS, (iC, (lf, (out_up(O, rsO, r, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.V{2n}}], [lag, N, top], (m, Unit{}), {==}), (cold, (sell_up(tm, lagS, r, D, lag, Lo.held(O), V, N, se),
    (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [lagS, N], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [lag, N], Unit{}, {==}), ({==}, {==}))))))))))))

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wk = 1 when the
# mixer worked. h0, h1, h2: what each inlet owed; the guarantee keeps the new ones at most gp.
def Next(tm: M.Timing, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wk => M.Both({e == G.After{state_of(w, clock, True{}), sold} : G.After}, M.Both(Quiet_id(tm, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, w),
    M.Both(T.Le(sum0, Nat.add(lagS_of(w), Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag_of(w), Nat.mul(wk, D))), Lo.Did(0n, wk, craft_of(w), p0, tm)))))>>>

# A list with nothing left to visit: the visited blocks are the next tick's order.
def turned(+k: Tu.Meter, +done: +List<Nat>, +v: Nat, +u: Nat, h: Or.Seat(k, done, Nil{}, v, u)) -> M.Both(Or.Seat(k, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v, v), {u == 0n : Nat}):
  (+h1, +h2) = h
  +e = {Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k), Nat.add(Tu.tally(done, k), 0n), v, Tu.tally_turn(done, Nil{}, k), h1) : {Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k) == v : Nat}}
  ((e, e), Equal.sym(Nat, 0n, u, h2))

def Turned(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Or.Ord(44n, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, v1, v3, v5, v6, v1, v3, v5, v6, s, o), M.Both({u0 == 0n : Nat}, M.Both({u1 == 0n : Nat}, M.Both({u3 == 0n : Nat}, M.Both({u5 == 0n : Nat}, {u6 == 0n : Nat})))))

def ord_turned.at(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, t0: M.Both(Or.Seat(Tu.Of{0n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {u0 == 0n : Nat}), t1: M.Both(Or.Seat(Tu.Of{1n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v1, v1), {u1 == 0n : Nat}), t2: M.Both(Or.Seat(Tu.Of{3n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v3, v3), {u3 == 0n : Nat}), t3: M.Both(Or.Seat(Tu.Of{5n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v5, v5), {u5 == 0n : Nat}), t4: M.Both(Or.Seat(Tu.Of{6n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v6, v6), {u6 == 0n : Nat}), t5: M.Both(Or.Seat(Tu.Past{11n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, 0n), {0n == 0n : Nat}), rf: M.Both(Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 9n), Or.Fuel(List.reverse.go(&2, Nat, done, Nil{}), o, 44n))) -> Turned(done, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o):
  (a0, b0) = t0
  (a1, b1) = t1
  (a2, b2) = t2
  (a3, b3) = t3
  (a4, b4) = t4
  (a5, b5) = t5
  ((a0, (a1, (a2, (a3, (a4, (a5, rf)))))), (b0, (b1, (b2, (b3, b4)))))

def ord_turned(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, Nil{}, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o), +go: T.Le(o, 1n)) -> Turned(done, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (+hr, hf) = r7
  +w = {List.reverse.go(&2, Nat, done, Nil{}) : +List<Nat>}
  +room = {(%Equal.sym(Nat, Tu.tally(w, Tu.Each{}), Nat.add(Tu.tally(done, Tu.Each{}), 0n), Tu.tally_turn(done, Nil{}, Tu.Each{})) : T.Le(Nat.add(_, s), 9n); T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{9n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{9n}}], [Tu.tally(done, Tu.Each{}), s], (hr, Unit{}), {==})) : Or.Room(Nil{}, w, s, 9n)}
  ord_turned.at(done, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o, turned(Tu.Of{0n}, done, 1n, u0, h0), turned(Tu.Of{1n}, done, v1, u1, h1), turned(Tu.Of{3n}, done, v3, u3, h3), turned(Tu.Of{5n}, done, v5, u5, h5), turned(Tu.Of{6n}, done, v6, u6, h6), turned(Tu.Past{11n}, done, 0n, 0n, hp), (room, Tk.fuel_room(w, s, o, room, go)))

# ---- One tick ----

def no_more(+lag: Nat, +top: Nat, +N: Nat, +h: T.Le(lag, Nat.add(top, 0n))) -> T.Le(lag, top):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [lag, top], (h, Unit{}), {==})

def quiet_after(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat,
  +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), +ee2: T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc)),
  tu: Turned(done, u0, u1, u3, u5, u6, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Lo.naps(S, O, L, C, x, y, z), Or.slept(Lo.nap(O))),
  iL: Lo.In_b(L, rsI, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(r, D), lag, a, u5), iS: Lo.In_b(S, rsS, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(r, D), lag, s, u1), iC: Lo.In_b(C, rsI, N, qc, C2, Cr.credit(l2, g2, qc, ew2), Nat.mul(r, D), lag, c, u6),
  lf: Be.Left(tm, r, p), o: Lo.Out(O, rsO, r, u0, u3), m: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V), hs: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), hl: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), di: Lo.Did(u0, wk, p, p0, tm)) ->
    Next(tm, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1, l2], On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, Nil{}, sold)}, clock, False{})):
  (od, z0) = tu
  (z00, z1) = z0
  (e1, z3) = z1
  (e3, z5) = z3
  (e5, e6) = z5
  +e0 = {z00 : {u0 == 0n : Nat}}
  (Id{a, s, c, p, tn, S, O, L, C, x, y, z, List.reverse.go(&2, Nat, done, Nil{}), r, lag, lagS, l0, l1, l2}, (sold, (wk, ({==}, ((od,
    ((%e5 : Lo.In_b(L, rsI, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(r, D), lag, a, _); iL), ((%e1 : Lo.In_b(S, rsS, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(r, D), lag, s, _); iS), ((%e6 : Lo.In_b(C, rsI, N, qc, C2, Cr.credit(l2, g2, qc, ew2), Nat.mul(r, D), lag, c, _); iC),
      (lf, ((%e3 : Lo.Out(O, rsO, r, 0n, _); %e0 : Lo.Out(O, rsO, r, _, u3); o), (no_more(lag, top, N, (%e0 : T.Le(lag, Nat.add(top, Nat.mul(_, N))); m)), (se, (ee0, (ee1, ee2)))))))))),
    (hs, (hl, (%e0 : Lo.Did(_, wk, p, p0, tm); di))))))))

# The loop has ended: x is its last state.
def looped(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +f: Nat, +l0: Nat, +l1: Nat, +l2: Nat,
  +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), +ee2: T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc)),
  st: Lo.St, em: M.Yes(Lo.empty(Lo.todo_of(st))), inv: Lo.Inv_st(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, Cr.credit(l0, g0, q, ew0), Cr.credit(l1, g1, q, ew1), Cr.credit(l2, g2, qc, ew2), p0, sum0, lag0, f, st)) ->
    Next(tm, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1, l2], Lo.work_st(st)}, clock, False{})):
  match st:
    case Lo.St{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, Nil{}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u3, +u5, +u6}:
      (od, i1) = inv
      (iL, i2) = i1
      (iS, i3) = i2
      (iC, i4) = i3
      (lf, i5) = i4
      (o, i6) = i5
      (m, i7) = i6
      (cold, i8) = i7
      (se, i9) = i8
      (hs, i10) = i9
      (hl, di) = i10
      quiet_after(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, p0, sum0, lag0, clock, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, sold, r, lag, lagS, l0, l1, l2, wk, u0, u1, u3, u5, u6, ee0, ee1, ee2,
        ord_turned(f, done, u0, u1, u3, u5, u6, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C)), Lo.naps(S, O, L, C, x, y, z), Or.slept(Lo.nap(O)), od, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), iL, iS, iC, lf, o, m, se, hs, hl, di)
    case Lo.St{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, Con{i, rest}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u3, +u5, +u6}:
      Empty.absurd(Next(tm, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1, l2], On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, i <> rest, sold)}, clock, False{})), M.clash(em))

def ended(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +l0: Nat, +l1: Nat, +l2: Nat,
  +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), +ee2: T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc)), +w: G.Work, en: Lo.End(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, Cr.credit(l0, g0, q, ew0), Cr.credit(l1, g1, q, ew1), Cr.credit(l2, g2, qc, ew2), p0, sum0, lag0, w)) ->
    Next(tm, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1, l2], w}, clock, False{})):
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Lo.work_st(st), e) : Next(tm, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, p0, sum0, lag0, G.close(G.Pour{[l0, l1, l2], _}, clock, False{}))
  looped(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, p0, sum0, lag0, clock, f, l0, l1, l2, ee0, ee1, ee2, st, em, inv)

