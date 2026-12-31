import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraPair.bend as Pa
import ./PyraSteps.bend as Se
import ./Timing.bend as T
import ./PyraIn.bend as In
import ./PyraLoop.bend as Lo
import ./PyraOrder.bend as Or
import ./PyraPairExit.bend as Ex
import ./PyraPairOrder.bend as Od
import ./PyraPairSteps.bend as St
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./PyraFeed.bend as Fe
import ./PyraFill.bend as Fi
import ./PyraPairInv.bend as Iv
import ./PyraPairLoop.bend as Pl
import ./PyraPairTick.bend as Tk
import ./PyraTick.bend as Tkk
import ./PyraCredit.bend as Cr
import ./PyraWhole.bend as Wh
import ./AnySupply.bend as S

# From the state of the 4x3 with two mixers between two ticks to the state after the
# next one, and what the tick made.
# Written by explore/pyratite/gen_pairwhole.py and fill.py.

# ---- The mixers offer from their stores in every fifth tick ----

# How many ticks after the tick at this clock such a tick comes (0: it was one).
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

# One tick on.
def e_on(e: Nat) -> Nat:
  match e:
    case 0n:
      4n
    case 1n+j:
      j

def m_on(m: Nat, e: Nat) -> Nat:
  match e:
    case 0n:
      A.pred(m)
    case 1n+j:
      m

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

def due_on(m: Nat, e: Nat) -> T.Le(Ex.due(m, e, 0n), Ex.due(m_on(m, e), e_on(e), 1n)):
  match m e:
    case 0n 0n:
      {==}
    case 0n 1n++j:
      Ta.pred_le(1n+Nat.add(j, 0n), Nat.add(j, 1n), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [j], Unit{}, {==}))
    case 1n++i 0n:
      Ta.pred_le(Nat.add(5n+Nat.mul(i, 5n), 0n), Nat.add(Nat.mul(i, 5n), 5n), T.lin(T.Claim{T.Plus{T.Plus{T.K{5n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{0n}, T.K{5n}}}, [], [Nat.mul(i, 5n)], Unit{}, {==}))
    case 1n++i 1n++j:
      Ta.pred_le(Nat.add(5n+Nat.mul(i, 5n), 1n+Nat.add(j, 0n)), Nat.add(5n+Nat.mul(i, 5n), Nat.add(j, 1n)), T.lin(T.Claim{T.Plus{T.Plus{T.K{5n}, T.V{0n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Plus{T.Plus{T.K{5n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{1n}}}}, [], [Nat.mul(i, 5n), j], Unit{}, {==}))

def way_on(+b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, w: Ex.Way(b, low, rs, m, e, 0n)) -> Ex.Way(b, low, rs, m_on(m, e), e_on(e), 1n):
  (+v, kg) = w
  (k, +g) = kg
  (v, (k, A.le_trans(v, Ex.due(m, e, 0n), Ex.due(m_on(m, e), e_on(e), 1n), g, due_on(m, e))))

def awake_way(+b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +n: Nat, +z: {n == 0n : Nat}, w: Ex.Way(b, low, rs, m, e, 1n)) -> Ex.Way(b, low, rs, m, e, Or.awake(n)):
  %Equal.sym(Nat, n, 0n, z) : Ex.Way(b, low, rs, m, e, Or.awake(_))
  w

def out_dry(+low: U32, +n: Nat, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, d: In.Dry(Li.P0{}, low, n)) -> Ex.Out(On.Bt{Li.P0{}, low, n}, rs, m, e, Or.awake(n)):
  (+lo, le) = d
  ((lo, le), (%Equal.sym(U32, low, M.one(), lo) : Ex.Way(Li.P0{}, _, rs, m, e, Or.awake(n)); Ex.way_empty(rs, m, e, Or.awake(n), i, j)))

def out_on(O: On.Bt, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, o: Ex.Out(O, rs, m, e, 0n)) -> Ex.Out(O, rs, m_on(m, e), e_on(e), Or.awake(Lo.nap(O))):
  match O:
    case On.Bt{Li.P0{}, +low, +n}:
      (d, w) = o
      out_dry(low, n, rs, m_on(m, e), e_on(e), i, j, d)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      (+d, w) = o
      (d, awake_way(Li.P1{h0}, low, rs, m_on(m, e), e_on(e), n, d, way_on(Li.P1{h0}, low, rs, m, e, w)))
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      (+d, w) = o
      (d, awake_way(Li.P2{h0, h1}, low, rs, m_on(m, e), e_on(e), n, d, way_on(Li.P2{h0, h1}, low, rs, m, e, w)))
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      (+d, w) = o
      (d, awake_way(Li.P3{h0, h1, h2}, low, rs, m_on(m, e), e_on(e), n, d, way_on(Li.P3{h0, h1, h2}, low, rs, m, e, w)))

def none_held(k: Nat, +h: Ex.Calm(0n, 0n, 0n, k)) -> {k == 0n : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      Empty.absurd({1n+j == 0n : Nat}, h)

def pend_on(m: Nat, e: Nat, +k0: Nat, +k1: Nat, +r0: Nat, +r1: Nat, +h: Ex.Pend(m, e, k0, k1, r0, r1, 0n, 0n), +ca: Ex.Calm(m, e, 0n, k0), +cb: Ex.Calm(m, e, 0n, k1)) -> Ex.Pend(m_on(m, e), e_on(e), k0, k1, r0, r1, 1n, 1n):
  match m e:
    case 0n 0n:
      %Equal.sym(Nat, k0, 0n, none_held(k0, ca)) : Ex.Pend(0n, 4n, _, k1, r0, r1, 1n, 1n)
      %Equal.sym(Nat, k1, 0n, none_held(k1, cb)) : Ex.Pend(0n, 4n, 0n, _, r0, r1, 1n, 1n)
      T.lin(T.Claim{T.K{70n}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{0n}, T.V{1n}}}}}, [], [r0, r1], Unit{}, {==})
    case +m 1n++j:
      T.lin(T.Claim{T.Plus{T.Times{240n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.Times{16n, T.V{3n}}, T.Times{3n, T.Plus{T.K{1n}, T.K{1n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Times{240n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.Times{16n, T.Plus{T.K{1n}, T.V{3n}}}, T.Times{3n, T.Plus{T.K{0n}, T.K{0n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{4n}, T.V{5n}}}}}], [k0, k1, m, j, r0, r1], (h, Unit{}), {==})
    case 1n++i 0n:
      T.lin(T.Claim{T.Plus{T.Times{240n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.Times{16n, T.K{4n}}, T.Times{3n, T.Plus{T.K{1n}, T.K{1n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.Plus{T.Times{240n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.K{1n}, T.V{2n}}}, T.Plus{T.Times{16n, T.K{0n}}, T.Times{3n, T.Plus{T.K{0n}, T.K{0n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{3n}, T.V{4n}}}}}], [k0, k1, i, r0, r1], (h, Unit{}), {==})

def calm_new(m: Nat, e: Nat, +k: Nat) -> Ex.Calm(m, e, 1n, k):
  match m e:
    case 0n 0n:
      Unit{}
    case 0n 1n+j:
      Unit{}
    case 1n+i e:
      Unit{}

# ---- The state between two ticks ----

type Id is Data:
  Id{a0: Nat, s0: Nat, c0: Nat, k0: Nat, p0: U32, tn0: Nat, a1: Nat, s1: Nat, c1: Nat, k1: Nat, p1: U32, tn1: Nat, L: On.Bt, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat, order: +List<Nat>, r0: Nat, r1: Nat, m: Nat, lag: Nat, lagS: Nat, l0: Nat, l1: Nat, l2: Nat}

def state_of(w: Id, clock: Nat, warm: Bool) -> G.State:
  match w:
    case Id{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, order, r0, r1, m, lag, lagS, l0, l1, l2}:
      G.State{Pa.cells(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z), order, [l0, l1, l2], clock, warm, False{}}

def Quiet(+tm: M.Timing, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +clock: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +order: +List<Nat>, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat, +l2: Nat) -> Data:
  M.Both(Od.Ord(56n, Nil{}, order, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O))),
    M.Both(M.Both(Iv.Cap(a0, s0, c0), Iv.Cap(a1, s1, c1)),
    M.Both(Lo.In_b(L, rsI, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), 0n),
    M.Both(Lo.In_b(S, rsI, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), 0n),
    M.Both(Lo.In_b(C, rsI, N, qc, C2, Cr.credit(l2, g2, qc, ew2), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(c0, c1), 0n),
    M.Both(M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)),
    M.Both(Ex.Out(O, rsO, m, till(clock), 0n),
    M.Both(Ex.Pend(m, till(clock), k0, k1, r0, r1, 0n, 0n),
    M.Both(M.Both(Ex.Calm(m, till(clock), 0n, k0), Ex.Calm(m, till(clock), 0n, k1)),
    M.Both(T.Le(lag, top),
    M.Both(Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V),
    M.Both(T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)),
    M.Both(T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)),
    T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc)))))))))))))))

def Quiet_id(+tm: M.Timing, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +clock: Nat, w: Id) -> Data:
  match w:
    case Id{+a0, +s0, +c0, +k0, +p0, +tn0, +a1, +s1, +c1, +k1, +p1, +tn1, +L, +S, +C, +O, +x, +y, +z, +order, +r0, +r1, +m, +lag, +lagS, +l0, +l1, +l2}:
      Quiet(tm, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, order, r0, r1, m, lag, lagS, l0, l1, l2)

def lag_of(w: Id) -> Nat:
  match w:
    case Id{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, order, r0, r1, m, lag, lagS, l0, l1, l2}:
      lag

def lagS_of(w: Id) -> Nat:
  match w:
    case Id{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, order, r0, r1, m, lag, lagS, l0, l1, l2}:
      lagS

def craft_0_of(w: Id) -> U32:
  match w:
    case Id{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, order, r0, r1, m, lag, lagS, l0, l1, l2}:
      p0

def craft_1_of(w: Id) -> U32:
  match w:
    case Id{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, order, r0, r1, m, lag, lagS, l0, l1, l2}:
      p1

def ord_fed_6(f: Fe.Fr, +todo: +List<Nat>, +S: On.Bt, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, +z: Nat, w: Tkk.Woke(f, n), h: Od.Ord(56n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(On.Bt{b, low, n}, S, C, O, x, y, z), Or.slept(Lo.nap(O)))) ->
    Od.Ord(56n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 6n, todo), 1n, 1n, Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(Fe.belt_of(f), S, C, O, x, y, z), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Od.Ord(56n, Nil{}, M.wake(Fe.woke(k, n), 6n, todo), 1n, 1n, _, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), _, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(On.Bt{b2, low2, n2}, S, C, O, x, y, z), Or.slept(Lo.nap(O)))
      Tk.ord_woke_6(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(On.Bt{b, low, n}, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(On.Bt{b2, low2, n2}, S, C, O, x, y, z), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.Plus{T.V{8n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{8n}}], [M.ones(Fe.woke(k, n)), Or.slept(n2), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_7(f: Fe.Fr, +todo: +List<Nat>, +L: On.Bt, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, +z: Nat, w: Tkk.Woke(f, n), h: Od.Ord(56n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, On.Bt{b, low, n}, C, O, x, y, z), Or.slept(Lo.nap(O)))) ->
    Od.Ord(56n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 7n, todo), 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, Fe.belt_of(f), C, O, x, y, z), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Od.Ord(56n, Nil{}, M.wake(Fe.woke(k, n), 7n, todo), 1n, 1n, Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, On.Bt{b2, low2, n2}, C, O, x, y, z), Or.slept(Lo.nap(O)))
      Tk.ord_woke_7(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, On.Bt{b, low, n}, C, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(L, On.Bt{b2, low2, n2}, C, O, x, y, z), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{8n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(L)), Or.slept(n2), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_8(f: Fe.Fr, +todo: +List<Nat>, +L: On.Bt, +S: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, +z: Nat, w: Tkk.Woke(f, n), h: Od.Ord(56n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Iv.naps(L, S, On.Bt{b, low, n}, O, x, y, z), Or.slept(Lo.nap(O)))) ->
    Od.Ord(56n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 8n, todo), 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Iv.naps(L, S, Fe.belt_of(f), O, x, y, z), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Od.Ord(56n, Nil{}, M.wake(Fe.woke(k, n), 8n, todo), 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), _, Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), _, Or.awake(Lo.nap(O)), Iv.naps(L, S, On.Bt{b2, low2, n2}, O, x, y, z), Or.slept(Lo.nap(O)))
      Tk.ord_woke_8(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Iv.naps(L, S, On.Bt{b, low, n}, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(L, S, On.Bt{b2, low2, n2}, O, x, y, z), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{8n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(n2), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

# ---- Into the update loop ----

def sell_up.at(+rD: Nat, +nV: Nat, +lagS: Nat, +D: Nat, +lag: Nat, +N: Nat, +h: T.Le(Nat.add(lagS, rD), Nat.add(lag, Nat.add(nV, Nat.mul(158n, D))))) -> T.Le(Nat.add(Nat.add(lagS, N), rD), Nat.add(Nat.add(lag, N), Nat.add(nV, Nat.mul(158n, D)))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{4n}, T.Times{158n, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{158n, T.V{5n}}}}}], [lagS, N, rD, lag, nV, D], (h, Unit{}), {==})

def sell_up(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +N: Nat, h: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, Nat.add(lagS, N), r, D, Nat.add(lag, N), n, V):
  match tm:
    case M.Nominal{}:
      sell_up.at(Nat.mul(r, D), Nat.mul(n, V), lagS, D, lag, N, h)
    case M.Float{}:
      Unit{}

def begun(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +clock: Nat, +warm: Bool, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +order: +List<Nat>, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fN: T.Le(N, Nat.mul(2n, D)),
  h: Od.Ord(56n, Nil{}, order, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O))), cq: M.Both(Iv.Cap(a0, s0, c0), Iv.Cap(a1, s1, c1)), iL: Lo.In_b(L, rsI, N, q, C1, E0, Nat.mul(Nat.add(r0, r1), D), Nat.add(lag, N), Nat.add(a0, a1), Or.awake(Lo.nap(L))), iS: Lo.In_b(S, rsI, N, q, C1, E1, Nat.mul(Nat.add(r0, r1), D), Nat.add(lag, N), Nat.add(s0, s1), Or.awake(Lo.nap(S))), iC: Lo.In_b(C, rsI, N, qc, C2, E2, Nat.mul(Nat.add(r0, r1), D), Nat.add(lag, N), Nat.add(c0, c1), Or.awake(Lo.nap(C))),
  lf: M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)), o: Ex.Out(O, rsO, m, till(clock), 0n), +pe: Ex.Pend(m, till(clock), k0, k1, r0, r1, 0n, 0n), +ka: Ex.Calm(m, till(clock), 0n, k0), +kb: Ex.Calm(m, till(clock), 0n, k1), +lt: T.Le(lag, top), cold: Lo.Cold(Lo.power(late, B.tick_of(B.later(clock), warm)), Nat.add(lag, N), top), se: Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V)) ->
    Iv.Inv_st(tm, late, ca, cb, B.tick_of(B.later(clock), warm), rsI, rsO, till(B.later(clock)), N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, p1, Nat.add(lagS, N), Nat.add(lag, N), 56n, Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, Nil{}, order, 0n, r0, r1, m_on(m, till(clock)), Nat.add(lag, N), Nat.add(lagS, N), 0n, 0n, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O))}):
  (h, (cq, (iL, (iS, (iC, (lf, ((%Equal.sym(Nat, till(B.later(clock)), e_on(till(clock)), till_on(clock)) : Ex.Out(O, rsO, m_on(m, till(clock)), _, Or.awake(Lo.nap(O))); out_on(O, rsO, m, till(clock), iO, jO, o)), ((%Equal.sym(Nat, till(B.later(clock)), e_on(till(clock)), till_on(clock)) : Ex.Pend(m_on(m, till(clock)), _, k0, k1, r0, r1, 1n, 1n); pend_on(m, till(clock), k0, k1, r0, r1, pe, ka, kb)), ((calm_new(m_on(m, till(clock)), till(B.later(clock)), k0), calm_new(m_on(m, till(clock)), till(B.later(clock)), k1)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.Times{2n, T.V{3n}}}], [lag, N, top, D], (lt, (fN, Unit{})), {==}), (cold, (sell_up(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V, N, se), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [lagS, N], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [lag, N], Unit{}, {==}), (({==}, {==}), ({==}, {==}))))))))))))))))

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and w0, w1 = 1
# where a mixer worked. h0, h1, h2: what each inlet owed.
def Next(+tm: M.Timing, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +clock: Nat, +g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, w0 => Sigma<&2, &2, Nat, w1 => M.Both({e == G.After{state_of(w, clock, True{}), sold} : G.After}, M.Both(Quiet_id(tm, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, w),
    M.Both(T.Le(sum0, Nat.add(lagS_of(w), Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag_of(w), Nat.mul(Nat.add(w0, w1), D))), M.Both(Lo.Did(0n, w0, craft_0_of(w), g0_, tm), Lo.Did(0n, w1, craft_1_of(w), g1_, tm))))))>>>>

def Turned(+done: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Od.Ord(56n, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n, vl, vs, vc, vo, vl, vs, vc, vo, s, o), M.Both({ua == 0n : Nat}, M.Both({ub == 0n : Nat}, M.Both({ul == 0n : Nat}, M.Both({us == 0n : Nat}, M.Both({uc == 0n : Nat}, {uo == 0n : Nat}))))))

def ord_turned.at(+done: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, t0: M.Both(Or.Seat(Tu.Of{0n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {ua == 0n : Nat}), t1: M.Both(Or.Seat(Tu.Of{1n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {ub == 0n : Nat}), t2: M.Both(Or.Seat(Tu.Of{6n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), vl, vl), {ul == 0n : Nat}), t3: M.Both(Or.Seat(Tu.Of{7n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), vs, vs), {us == 0n : Nat}), t4: M.Both(Or.Seat(Tu.Of{8n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), vc, vc), {uc == 0n : Nat}), t5: M.Both(Or.Seat(Tu.Of{9n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), vo, vo), {uo == 0n : Nat}), t6: M.Both(Or.Seat(Tu.Past{14n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, 0n), {0n == 0n : Nat}), rf: M.Both(Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 14n), Or.Fuel(List.reverse.go(&2, Nat, done, Nil{}), o, 56n))) -> Turned(done, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o):
  (a0, b0) = t0
  (a1, b1) = t1
  (a2, b2) = t2
  (a3, b3) = t3
  (a4, b4) = t4
  (a5, b5) = t5
  (a6, b6) = t6
  ((a0, (a1, (a2, (a3, (a4, (a5, (a6, rf))))))), (b0, (b1, (b2, (b3, (b4, b5))))))

# A list with nothing left to visit: the visited blocks are the next tick's order.
def ord_turned(+f: Nat, +done: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Od.Ord(f, done, Nil{}, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +go: T.Le(o, 1n)) -> Turned(done, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (+hr, hf) = r6
  +w = {List.reverse.go(&2, Nat, done, Nil{}) : +List<Nat>}
  +room = {(%Equal.sym(Nat, Tu.tally(w, Tu.Each{}), Nat.add(Tu.tally(done, Tu.Each{}), 0n), Tu.tally_turn(done, Nil{}, Tu.Each{})) : T.Le(Nat.add(_, s), 14n); T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{14n}}], [Tu.tally(done, Tu.Each{}), s], (hr, Unit{}), {==})) : Or.Room(Nil{}, w, s, 14n)}
  ord_turned.at(done, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o, Wh.turned(Tu.Of{0n}, done, 1n, ua, ha), Wh.turned(Tu.Of{1n}, done, 1n, ub, hb), Wh.turned(Tu.Of{6n}, done, vl, ul, hl), Wh.turned(Tu.Of{7n}, done, vs, us, hs), Wh.turned(Tu.Of{8n}, done, vc, uc, hc), Wh.turned(Tu.Of{9n}, done, vo, uo, ho), Wh.turned(Tu.Past{14n}, done, 0n, 0n, hp), (room, Tk.fuel_room(w, s, o, room, go)))

# ---- One tick ----

def no_more(+lag: Nat, +top: Nat, +D: Nat, +h: T.Le(lag, Nat.add(top, Nat.mul(Nat.add(0n, 0n), D)))) -> T.Le(lag, top):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [lag, top], (h, Unit{}), {==})

def quiet_after(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), +ee2: T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc)), tu: Turned(done, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O))), cq: M.Both(Iv.Cap(a0, s0, c0), Iv.Cap(a1, s1, c1)), iL: Lo.In_b(L, rsI, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), ul), iS: Lo.In_b(S, rsI, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), us), iC: Lo.In_b(C, rsI, N, qc, C2, Cr.credit(l2, g2, qc, ew2), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(c0, c1), uc), lf: M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)), o: Ex.Out(O, rsO, m, till(clock), uo), pe: Ex.Pend(m, till(clock), k0, k1, r0, r1, ua, ub), kz: M.Both(Ex.Calm(m, till(clock), ua, k0), Ex.Calm(m, till(clock), ub, k1)), lt: T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))), se: Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V), hs: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), hl: T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D))), di: M.Both(Lo.Did(ua, w0, p0, g0_, tm), Lo.Did(ub, w1, p1, g1_, tm))) -> Next(tm, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, g0_, g1_, sum0, lag0, G.close(G.Pour{[l0, l1, l2], Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, Nil{}, sold)}, clock, False{})):
  (od, z0) = tu
  (+ea, z1) = z0
  (+eb, z2) = z1
  (el, z3) = z2
  (es, z4) = z3
  (ec, eo) = z4
  (Id{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, List.reverse.go(&2, Nat, done, Nil{}), r0, r1, m, lag, lagS, l0, l1, l2}, (sold, (w0, (w1, ({==}, ((od, (cq, ((%el : Lo.In_b(L, rsI, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), _); iL), ((%es : Lo.In_b(S, rsI, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), _); iS), ((%ec : Lo.In_b(C, rsI, N, qc, C2, Cr.credit(l2, g2, qc, ew2), Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(c0, c1), _); iC), (lf, ((%eo : Ex.Out(O, rsO, m, till(clock), _); o), ((%ea : Ex.Pend(m, till(clock), k0, k1, r0, r1, _, 0n); %eb : Ex.Pend(m, till(clock), k0, k1, r0, r1, ua, _); pe), ((%ea : M.Both(Ex.Calm(m, till(clock), _, k0), Ex.Calm(m, till(clock), 0n, k1)); %eb : M.Both(Ex.Calm(m, till(clock), ua, k0), Ex.Calm(m, till(clock), _, k1)); kz), ((no_more(lag, top, D, (%ea : T.Le(lag, Nat.add(top, Nat.mul(Nat.add(_, 0n), D))); %eb : T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, _), D))); lt))), (se, (ee0, (ee1, ee2))))))))))))),
    (hs, (hl, (%ea : M.Both(Lo.Did(_, w0, p0, g0_, tm), Lo.Did(0n, w1, p1, g1_, tm)); %eb : M.Both(Lo.Did(ua, w0, p0, g0_, tm), Lo.Did(_, w1, p1, g1_, tm)); di)))))))))

# The loop has ended: xx is its last state.
def looped(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +f: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), +ee2: T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc)), xx: Iv.St, em: M.Yes(Pl.empty(Pl.todo_of(xx))), inv: Iv.Inv_st(tm, late, ca, cb, t, rsI, rsO, till(clock), N, D, q, qc, C1, C2, V, top, Cr.credit(l0, g0, q, ew0), Cr.credit(l1, g1, q, ew1), Cr.credit(l2, g2, qc, ew2), g0_, g1_, sum0, lag0, f, xx)) -> Next(tm, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, g0_, g1_, sum0, lag0, G.close(G.Pour{[l0, l1, l2], Iv.work_st(xx)}, clock, False{})):
  match xx:
    case Iv.St{+a0, +s0, +c0, +k0, +p0, +tn0, +a1, +s1, +c1, +k1, +p1, +tn1, +L, +S, +C, +O, +x, +y, +z, +done, Nil{}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uc, +uo}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vc, r_4) = r_3
      (vk, r_5) = r_4
      (vu, r_6) = r_5
      (vp, r_7) = r_6
      (vz, r_8) = r_7
      (vw, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      quiet_after(tm, late, ca, cb, t, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, g0_, g1_, sum0, lag0, clock, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, l0, l1, l2, ee0, ee1, ee2,
        ord_turned(f, done, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), vo, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), vq, vl, vs, vc, vk, vu, vp, vz, vw, ve, vm, vn, vd)
    case Iv.St{+a0, +s0, +c0, +k0, +p0, +tn0, +a1, +s1, +c1, +k1, +p1, +tn1, +L, +S, +C, +O, +x, +y, +z, +done, Con{i, rest}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uc, +uo}:
      Empty.absurd(Next(tm, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, g0_, g1_, sum0, lag0, G.close(G.Pour{[l0, l1, l2], Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, i <> rest, sold)}, clock, False{})), M.clash(em))

def ended(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +ee0: T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), +ee1: T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), +ee2: T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc)), +w: G.Work, en: Pl.End(tm, late, ca, cb, t, rsI, rsO, till(clock), N, D, q, qc, C1, C2, V, top, Cr.credit(l0, g0, q, ew0), Cr.credit(l1, g1, q, ew1), Cr.credit(l2, g2, qc, ew2), g0_, g1_, sum0, lag0, w)) -> Next(tm, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, g0_, g1_, sum0, lag0, G.close(G.Pour{[l0, l1, l2], w}, clock, False{})):
  (+f, r1) = en
  (+xx, r2) = r1
  (+e_, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Iv.work_st(xx), e_) : Next(tm, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, clock, g0_, g1_, sum0, lag0, G.close(G.Pour{[l0, l1, l2], _}, clock, False{}))
  looped(tm, late, ca, cb, t, rsI, rsO, N, D, q, qc, C1, C2, V, top, ew0, ew1, ew2, g0, g1, g2, g0_, g1_, sum0, lag0, clock, f, l0, l1, l2, ee0, ee1, ee2, xx, em, inv)
