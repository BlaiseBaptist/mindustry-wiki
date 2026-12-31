import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./BlastChainClock.bend as Ck
import ./BlastChainFeed.bend as Bf
import ./BlastChainLoop.bend as Bp
import ./BlastChainMix.bend as Bm
import ./BlastChainOrder.bend as Co
import ./BlastChainPlant.bend as Pl
import ./BlastChainSteps.bend as Cs
import ./BlastChainStore.bend as Ws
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

# From the state of the 4x3 of BlastChainPlant.bend between two ticks to the state after the
# next one, and what the tick made. Written by explore/blast/chain/gen_whole.py.
#
# Between ticks a maker is behind by all that was asked (Sa) less what its steps (nP, nB) did.
# m0: the blast compound sold so far. g0 to g3: what each inlet owes.

type Id is Data:
  Id{a: Nat, s: Nat, c: Nat, y: Nat, pP: U32, tP: Nat, d: Nat, e: Nat, pB: U32, tB: Nat, S: On.Bt, K: On.Bt, L: On.Bt, D: On.Bt, O: On.Bt, x0: Nat, x1: Nat, x2: Nat, x3: Nat, order: +List<Nat>, rP: Nat, rB: Nat, nP: Nat, nB: Nat, kP: Nat, kB: Nat, g: Nat, l0: Nat, l1: Nat, l2: Nat, l3: Nat}

def state_of(w: Id, clock: Nat, warm: Bool) -> G.State:
  match w:
    case Id{a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, order, rP, rB, nP, nB, kP, kB, g, l0, l1, l2, l3}:
      G.State{Pl.cells(Pl.Mp{a, s, c, y, pP, tP}, Pl.Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3), order, [l0, l1, l2, l3], clock, warm, False{}}

def Quiet(+tm: M.Timing, +rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qh: Nat, +qk: Nat, +CC: Nat, +topP: Nat, +topB: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +Sa: Nat, +m0: Nat, +clock: Nat, +a: Nat, +s: Nat, +c: Nat, +y: Nat, +pP: U32, +tP: Nat, +d: Nat, +e: Nat, +pB: U32, +tB: Nat, +S: On.Bt, +K: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +order: +List<Nat>, +rP: Nat, +rB: Nat, +nP: Nat, +nB: Nat, +kP: Nat, +kB: Nat, +g: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat) -> Data:
  M.Both(Co.Ord(60n, Nil{}, order, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O))), M.Both(Lo.In_b(K, rsK, N, qk, 0n, Cr.credit(l0, g0, qk, ew0), Nat.mul(rP, J), Nat.sub(Sa, Nat.mul(nP, J)), c, 0n), M.Both(Lo.In_b(L, rsK, N, qh, CC, Cr.credit(l1, g1, qh, ew1), Nat.mul(rP, J), Nat.sub(Sa, Nat.mul(nP, J)), a, 0n), M.Both(Lo.In_b(S, rsS, N, qh, CC, Cr.credit(l2, g2, qh, ew2), Nat.mul(rP, J), Nat.sub(Sa, Nat.mul(nP, J)), s, 0n), M.Both(Lo.In_b(D, rsK, N, qk, 0n, Cr.credit(l3, g3, qk, ew3), Nat.mul(rB, J), Nat.sub(Sa, Nat.mul(nB, J)), d, 0n), M.Both(Ck.Ghost(tm, nP, kP, pP, rP), M.Both(Ck.Ghost(tm, nB, kB, pB, rB), M.Both(T.Le(Nat.sub(Sa, Nat.mul(nP, J)), topP), M.Both(T.Le(Nat.sub(Sa, Nat.mul(nB, J)), topB), M.Both(T.Le(kB, Nat.add(m0, Lo.held(O))), M.Both(Ws.Cnt(kP, kB, y, e), M.Both(Ws.Pot(y, e, rB, 1n, g), M.Both(Lo.Out(O, rsO, rB, 0n, 0n), M.Both(T.Le(g, Ws.dial(clock)), M.Both(T.Le(Cr.credit(l0, g0, qk, ew0), Nat.mul(5n, qk)), M.Both(T.Le(Cr.credit(l1, g1, qh, ew1), Nat.mul(5n, qh)), M.Both(T.Le(Cr.credit(l2, g2, qh, ew2), Nat.mul(5n, qh)), T.Le(Cr.credit(l3, g3, qk, ew3), Nat.mul(5n, qk)))))))))))))))))))

def Quiet_id(+tm: M.Timing, +rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qh: Nat, +qk: Nat, +CC: Nat, +topP: Nat, +topB: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +Sa: Nat, +m0: Nat, +clock: Nat, w: Id) -> Data:
  match w:
    case Id{+a, +s, +c, +y, +pP, +tP, +d, +e, +pB, +tB, +S, +K, +L, +D, +O, +x0, +x1, +x2, +x3, +order, +rP, +rB, +nP, +nB, +kP, +kB, +g, +l0, +l1, +l2, +l3}:
      Quiet(tm, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, ew0, ew1, ew2, ew3, g0, g1, g2, g3, Sa, m0, clock, a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, order, rP, rB, nP, nB, kP, kB, g, l0, l1, l2, l3)

def nP_of(w: Id) -> Nat:
  match w:
    case Id{a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, order, rP, rB, nP, nB, kP, kB, g, l0, l1, l2, l3}:
      nP

def nB_of(w: Id) -> Nat:
  match w:
    case Id{a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, order, rP, rB, nP, nB, kP, kB, g, l0, l1, l2, l3}:
      nB

def pP_of(w: Id) -> U32:
  match w:
    case Id{a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, order, rP, rB, nP, nB, kP, kB, g, l0, l1, l2, l3}:
      pP

def pB_of(w: Id) -> U32:
  match w:
    case Id{a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, order, rP, rB, nP, nB, kP, kB, g, l0, l1, l2, l3}:
      pB

# ---- The order through the feeds ----

def ord_fed_6(f: Fe.Fr, +todo: +List<Nat>, +S: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +b: Li.Pos, +low: U32, +n: Nat, w: Tk.Woke(f, n), h: Co.Ord(60n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, On.Bt{b, low, n}, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)))) ->
    Co.Ord(60n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 6n, todo), 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, Fe.belt_of(f), L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Co.Ord(60n, Nil{}, M.wake(Fe.woke(k, n), 6n, todo), 1n, 1n, Or.awake(Lo.nap(S)), _, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), _, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, On.Bt{b2, low2, n2}, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)))
      Bf.ord_woke_6(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, On.Bt{b, low, n}, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)), Bp.naps(S, On.Bt{b2, low2, n2}, L, D, O, x0, x1, x2, x3), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{10n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{10n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(S)), Or.slept(n2), Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(x2), Or.slept(x3), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_7(f: Fe.Fr, +todo: +List<Nat>, +S: On.Bt, +K: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +b: Li.Pos, +low: U32, +n: Nat, w: Tk.Woke(f, n), h: Co.Ord(60n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, On.Bt{b, low, n}, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)))) ->
    Co.Ord(60n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 7n, todo), 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, Fe.belt_of(f), D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Co.Ord(60n, Nil{}, M.wake(Fe.woke(k, n), 7n, todo), 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), _, Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), _, Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, On.Bt{b2, low2, n2}, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)))
      Bf.ord_woke_7(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, On.Bt{b, low, n}, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)), Bp.naps(S, K, On.Bt{b2, low2, n2}, D, O, x0, x1, x2, x3), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{10n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{10n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(K)), Or.slept(n2), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(x2), Or.slept(x3), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_3(f: Fe.Fr, +todo: +List<Nat>, +K: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +b: Li.Pos, +low: U32, +n: Nat, w: Tk.Woke(f, n), h: Co.Ord(60n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b, low, n}, K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)))) ->
    Co.Ord(60n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 3n, todo), 1n, 1n, Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(Fe.belt_of(f), K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Co.Ord(60n, Nil{}, M.wake(Fe.woke(k, n), 3n, todo), 1n, 1n, _, Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), _, Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b2, low2, n2}, K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)))
      Bf.ord_woke_3(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b, low, n}, K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)), Bp.naps(On.Bt{b2, low2, n2}, K, L, D, O, x0, x1, x2, x3), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, T.Plus{T.V{10n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{10n}}], [M.ones(Fe.woke(k, n)), Or.slept(n2), Or.slept(Lo.nap(K)), Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(x2), Or.slept(x3), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_8(f: Fe.Fr, +todo: +List<Nat>, +S: On.Bt, +K: On.Bt, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +b: Li.Pos, +low: U32, +n: Nat, w: Tk.Woke(f, n), h: Co.Ord(60n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Bp.naps(S, K, L, On.Bt{b, low, n}, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)))) ->
    Co.Ord(60n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 8n, todo), 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Bp.naps(S, K, L, Fe.belt_of(f), O, x0, x1, x2, x3), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Co.Ord(60n, Nil{}, M.wake(Fe.woke(k, n), 8n, todo), 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(O)), Bp.naps(S, K, L, On.Bt{b2, low2, n2}, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)))
      Bf.ord_woke_8(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Bp.naps(S, K, L, On.Bt{b, low, n}, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)), Bp.naps(S, K, L, On.Bt{b2, low2, n2}, O, x0, x1, x2, x3), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{10n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{10n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(K)), Or.slept(Lo.nap(L)), Or.slept(n2), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(x2), Or.slept(x3), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

# ---- Into the update loop ----

def dial_start(f: Bool, +most: Nat, +g: Nat, h: T.Le(g, most)) -> Ws.Dial(f, 1n, most, g):
  match f:
    case True{}:
      h
    case False{}:
      h

def begun(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +warm: Bool, +rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qh: Nat, +qk: Nat, +CC: Nat, +topP: Nat, +topB: Nat, +Sa: Nat, +m0: Nat, +ES: Nat, +EK: Nat, +EL: Nat, +ED: Nat, +a: Nat, +s: Nat, +c: Nat, +y: Nat, +pP: U32, +tP: Nat, +d: Nat, +e: Nat, +pB: U32, +tB: Nat, +S: On.Bt, +K: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +todo: +List<Nat>, +rP: Nat, +rB: Nat, +nP: Nat, +nB: Nat, +kP: Nat, +kB: Nat, +g: Nat, h: Co.Ord(60n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O))), iK: Lo.In_b(K, rsK, N, qk, 0n, EK, Nat.mul(rP, J), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N), c, Or.awake(Lo.nap(K))), iL: Lo.In_b(L, rsK, N, qh, CC, EL, Nat.mul(rP, J), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N), a, Or.awake(Lo.nap(L))), iS: Lo.In_b(S, rsS, N, qh, CC, ES, Nat.mul(rP, J), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N), s, Or.awake(Lo.nap(S))), iD: Lo.In_b(D, rsK, N, qk, 0n, ED, Nat.mul(rB, J), Nat.add(Nat.sub(Sa, Nat.mul(nB, J)), N), d, Or.awake(Lo.nap(D))),
  hgP: Ck.Ghost(tm, nP, kP, pP, rP), hgB: Ck.Ghost(tm, nB, kB, pB, rB), +tP1: T.Le(Nat.sub(Sa, Nat.mul(nP, J)), topP), +tB1: T.Le(Nat.sub(Sa, Nat.mul(nB, J)), topB), hcP: Lo.Cold(Lo.power(late, B.tick_of(B.later(clock), warm)), Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), topP), hcB: Lo.Cold(Lo.power(late, B.tick_of(B.later(clock), warm)), Nat.sub(Nat.add(Sa, N), Nat.mul(nB, J)), topB),
  hc: T.Le(kB, Nat.add(m0, Lo.held(O))), hk: Ws.Cnt(kP, kB, y, e), hp: Ws.Pot(y, e, rB, 1n, g), ho: Lo.Out(O, rsO, rB, 0n, 0n), hd: T.Le(g, Ws.dial(clock))) -> Bp.Inv_st(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, ES, EK, EL, ED, Nat.add(Sa, N), m0, nP, nB, Ws.dial(clock), pP, pB, 60n, Bp.St{a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, Nil{}, todo, 0n, rP, rB, nP, nB, kP, kB, Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), Nat.sub(Nat.add(Sa, N), Nat.mul(nB, J)), g, 0n, 0n, 1n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O))}):
  +uP = {Ws.behind_tick(Sa, J, nP, N, Nat.sub(Sa, Nat.mul(nP, J)), {==}) : T.Le(Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N))}
  +uB = {Ws.behind_tick(Sa, J, nB, N, Nat.sub(Sa, Nat.mul(nB, J)), {==}) : T.Le(Nat.sub(Nat.add(Sa, N), Nat.mul(nB, J)), Nat.add(Nat.sub(Sa, Nat.mul(nB, J)), N))}
  ((h, (Ws.in_less(S, rsS, N, qh, CC, ES, Nat.mul(rP, J), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N), Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), s, Or.awake(Lo.nap(S)), iS, uP), (Ws.in_less(K, rsK, N, qk, 0n, EK, Nat.mul(rP, J), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N), Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), c, Or.awake(Lo.nap(K)), iK, uP), (Ws.in_less(L, rsK, N, qh, CC, EL, Nat.mul(rP, J), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N), Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), a, Or.awake(Lo.nap(L)), iL, uP), (Ws.in_less(D, rsK, N, qk, 0n, ED, Nat.mul(rB, J), Nat.add(Nat.sub(Sa, Nat.mul(nB, J)), N), Nat.sub(Nat.add(Sa, N), Nat.mul(nB, J)), d, Or.awake(Lo.nap(D)), iD, uB), (hgP, (hgB, ({==}, ({==}, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), topP, N, Nat.sub(Sa, Nat.mul(nP, J))], (uP, (tP1, Unit{})), {==}), (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.sub(Nat.add(Sa, N), Nat.mul(nB, J)), topB, N, Nat.sub(Sa, Nat.mul(nB, J))], (uB, (tB1, Unit{})), {==}), (hcP, (hcB, (hc, (hk, (hp, (Pw.out_up(O, rsO, rB, ho), ({==}, ({==}, (({==}, {==}), ({==}, {==}))))))))))))))))))))), dial_start(B.fire_of(B.tick_of(B.later(clock), warm)), Ws.dial(clock), g, hd))

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wP, wB: 1 when
# that mixer worked. g0 to g3: what each inlet owes then.
def Next(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qh: Nat, +qk: Nat, +CC: Nat, +topP: Nat, +topB: Nat, +Sa: Nat, +m0: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +n0P: Nat, +n0B: Nat, +p0P: U32, +p0B: U32, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wP => Sigma<&2, &2, Nat, wB => M.Both({e == G.After{state_of(w, B.later(clock), True{}), sold} : G.After}, M.Both(Quiet_id(tm, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, ew0, ew1, ew2, ew3, g0, g1, g2, g3, Nat.add(Sa, N), Nat.add(m0, sold), B.later(clock), w), M.Both({nP_of(w) == Nat.add(wP, n0P) : Nat}, M.Both({nB_of(w) == Nat.add(wB, n0B) : Nat}, M.Both(Lo.Did(0n, wP, pP_of(w), p0P, tm), Lo.Did(0n, wB, pB_of(w), p0B, tm))))))>>>>

def Turned(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat, +v3: Nat, +v6: Nat, +v7: Nat, +v8: Nat, +v9: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Co.Ord(60n, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n, v3, v6, v7, v8, v9, v3, v6, v7, v8, v9, s, o), M.Both({u0 == 0n : Nat}, M.Both({u1 == 0n : Nat}, M.Both({u3 == 0n : Nat}, M.Both({u6 == 0n : Nat}, M.Both({u7 == 0n : Nat}, M.Both({u8 == 0n : Nat}, {u9 == 0n : Nat})))))))

def ord_turned.at(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat, +v3: Nat, +v6: Nat, +v7: Nat, +v8: Nat, +v9: Nat, +s: Nat, +o: Nat, t0: M.Both(Or.Seat(Tu.Of{0n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {u0 == 0n : Nat}), t1: M.Both(Or.Seat(Tu.Of{1n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {u1 == 0n : Nat}), t2: M.Both(Or.Seat(Tu.Of{3n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v3, v3), {u3 == 0n : Nat}), t3: M.Both(Or.Seat(Tu.Of{6n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v6, v6), {u6 == 0n : Nat}), t4: M.Both(Or.Seat(Tu.Of{7n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v7, v7), {u7 == 0n : Nat}), t5: M.Both(Or.Seat(Tu.Of{8n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v8, v8), {u8 == 0n : Nat}), t6: M.Both(Or.Seat(Tu.Of{9n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v9, v9), {u9 == 0n : Nat}), t7: M.Both(Or.Seat(Tu.Past{15n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, 0n), {0n == 0n : Nat}), rf: M.Both(Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 11n), Or.Fuel(List.reverse.go(&2, Nat, done, Nil{}), o, 60n))) -> Turned(done, u0, u1, u3, u6, u7, u8, u9, v3, v6, v7, v8, v9, s, o):
  (a0, b0) = t0
  (a1, b1) = t1
  (a2, b2) = t2
  (a3, b3) = t3
  (a4, b4) = t4
  (a5, b5) = t5
  (a6, b6) = t6
  (a7, b7) = t7
  ((a0, (a1, (a2, (a3, (a4, (a5, (a6, (a7, rf)))))))), (b0, (b1, (b2, (b3, (b4, (b5, b6)))))))

def ord_turned(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat, +v3: Nat, +v6: Nat, +v7: Nat, +v8: Nat, +v9: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, Nil{}, u0, u1, u3, u6, u7, u8, u9, v3, v6, v7, v8, v9, s, o), +go: T.Le(o, 1n)) -> Turned(done, u0, u1, u3, u6, u7, u8, u9, v3, v6, v7, v8, v9, s, o):
  (h0, x_0) = h
  (h1, x_1) = x_0
  (h2, x_2) = x_1
  (h3, x_3) = x_2
  (h4, x_4) = x_3
  (h5, x_5) = x_4
  (h6, x_6) = x_5
  (h7, x_7) = x_6
  (+hr, hf) = x_7
  +room = {(%Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), Tu.Each{}), Nat.add(Tu.tally(done, Tu.Each{}), 0n), Tu.tally_turn(done, Nil{}, Tu.Each{})) : T.Le(Nat.add(_, s), 11n); T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{11n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{11n}}], [Tu.tally(done, Tu.Each{}), s], (hr, Unit{}), {==})) : Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 11n)}
  ord_turned.at(done, u0, u1, u3, u6, u7, u8, u9, v3, v6, v7, v8, v9, s, o, Pw.turned(Tu.Of{0n}, done, 1n, u0, h0), Pw.turned(Tu.Of{1n}, done, 1n, u1, h1), Pw.turned(Tu.Of{3n}, done, v3, u3, h2), Pw.turned(Tu.Of{6n}, done, v6, u6, h3), Pw.turned(Tu.Of{7n}, done, v7, u7, h4), Pw.turned(Tu.Of{8n}, done, v8, u8, h5), Pw.turned(Tu.Of{9n}, done, v9, u9, h6), Pw.turned(Tu.Past{15n}, done, 0n, 0n, h7), (room, Bf.fuel_room(List.reverse.go(&2, Nat, done, Nil{}), s, o, room, go)))

def order_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qh: Nat, +qk: Nat, +CC: Nat, +topP: Nat, +topB: Nat, +ES: Nat, +EK: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +n0B: Nat, +gd: Nat, +p0P: U32, +p0B: U32, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +y: Nat, +pP: U32, +tP: Nat, +d: Nat, +e: Nat, +pB: U32, +tB: Nat, +S: On.Bt, +K: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +rP: Nat, +rB: Nat, +nP: Nat, +nB: Nat, +kP: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +wB: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, ES, EK, EL, ED, Sa, m0, n0P, n0B, gd, p0P, p0B, f, a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold, rP, rB, nP, nB, kP, kB, lagP, lagB, g, wP, wB, u0, u1, u3, u6, u7, u8, u9)) -> Co.Ord(f, done, todo, u0, u1, u3, u6, u7, u8, u9, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O))):
  (cor, vg) = inv
  (vo, z0) = cor
  (vS, z1) = z0
  (vK, z2) = z1
  (vL, z3) = z2
  (vD, z4) = z3
  (vgP, z5) = z4
  (vgB, z6) = z5
  (veP, z7) = z6
  (veB, z8) = z7
  (vtP, z9) = z8
  (vtB, z10) = z9
  (vhP, z11) = z10
  (vhB, z12) = z11
  (vc, z13) = z12
  (vk, z14) = z13
  (vp, z15) = z14
  (vu, z16) = z15
  (vnP, z17) = z16
  (vnB, z18) = z17
  (vdP, vdB) = z18
  vo

def quiet_after(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +warm: Bool, +rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qh: Nat, +qk: Nat, +CC: Nat, +topP: Nat, +topB: Nat, +Sa: Nat, +m0: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +n0P: Nat, +n0B: Nat, +p0P: U32, +p0B: U32, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +ee0: T.Le(Cr.credit(l0, g0, qk, ew0), Nat.mul(5n, qk)), +ee1: T.Le(Cr.credit(l1, g1, qh, ew1), Nat.mul(5n, qh)), +ee2: T.Le(Cr.credit(l2, g2, qh, ew2), Nat.mul(5n, qh)), +ee3: T.Le(Cr.credit(l3, g3, qk, ew3), Nat.mul(5n, qk)), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +y: Nat, +pP: U32, +tP: Nat, +d: Nat, +e: Nat, +pB: U32, +tB: Nat, +S: On.Bt, +K: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +done: +List<Nat>, +sold: Nat, +rP: Nat, +rB: Nat, +nP: Nat, +nB: Nat, +kP: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +wB: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat,
  tu: Turned(done, u0, u1, u3, u6, u7, u8, u9, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O))), inv: Bp.Inv(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Cr.credit(l2, g2, qh, ew2), Cr.credit(l0, g0, qk, ew0), Cr.credit(l1, g1, qh, ew1), Cr.credit(l3, g3, qk, ew3), Nat.add(Sa, N), m0, n0P, n0B, Ws.dial(clock), p0P, p0B, f, a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, done, Nil{}, sold, rP, rB, nP, nB, kP, kB, lagP, lagB, g, wP, wB, u0, u1, u3, u6, u7, u8, u9)) -> Next(tm, late, np, nb, clock, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Sa, m0, ew0, ew1, ew2, ew3, g0, g1, g2, g3, n0P, n0B, p0P, p0B, G.close(G.Pour{[l0, l1, l2, l3], Pl.work(Pl.Mp{a, s, c, y, pP, tP}, Pl.Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, Nil{}, sold)}, B.later(clock), False{})):
  (od, x_0) = tu
  (+e0, x_1) = x_0
  (+e1, x_2) = x_1
  (+e3, x_3) = x_2
  (+e6, x_4) = x_3
  (+e7, x_5) = x_4
  (+e8, e9) = x_5
  (cor, vg) = inv
  (vo, z0) = cor
  (vS, z1) = z0
  (vK, z2) = z1
  (vL, z3) = z2
  (vD, z4) = z3
  (vgP, z5) = z4
  (vgB, z6) = z5
  (+veP, z7) = z6
  (+veB, z8) = z7
  (+vtP, z9) = z8
  (+vtB, z10) = z9
  (vhP, z11) = z10
  (vhB, z12) = z11
  (+vc, z13) = z12
  (vk, z14) = z13
  (vp, z15) = z14
  (vu, z16) = z15
  (vnP, z17) = z16
  (vnB, z18) = z17
  (vdP, vdB) = z18
  (Id{a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, List.reverse.go(&2, Nat, done, Nil{}), rP, rB, nP, nB, kP, kB, 1n+g, l0, l1, l2, l3}, (sold, (wP, (wB, ({==}, ((od, ((%veP : Lo.In_b(K, rsK, N, qk, 0n, Cr.credit(l0, g0, qk, ew0), Nat.mul(rP, J), _, c, 0n); (%e6 : Lo.In_b(K, rsK, N, qk, 0n, Cr.credit(l0, g0, qk, ew0), Nat.mul(rP, J), lagP, c, _); vK)), ((%veP : Lo.In_b(L, rsK, N, qh, CC, Cr.credit(l1, g1, qh, ew1), Nat.mul(rP, J), _, a, 0n); (%e7 : Lo.In_b(L, rsK, N, qh, CC, Cr.credit(l1, g1, qh, ew1), Nat.mul(rP, J), lagP, a, _); vL)), ((%veP : Lo.In_b(S, rsS, N, qh, CC, Cr.credit(l2, g2, qh, ew2), Nat.mul(rP, J), _, s, 0n); (%e3 : Lo.In_b(S, rsS, N, qh, CC, Cr.credit(l2, g2, qh, ew2), Nat.mul(rP, J), lagP, s, _); vS)), ((%veB : Lo.In_b(D, rsK, N, qk, 0n, Cr.credit(l3, g3, qk, ew3), Nat.mul(rB, J), _, d, 0n); (%e8 : Lo.In_b(D, rsK, N, qk, 0n, Cr.credit(l3, g3, qk, ew3), Nat.mul(rB, J), lagB, d, _); vD)), (vgP, (vgB, ((%veP : T.Le(_, topP); T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [lagP, topP], ((%e0 : T.Le(lagP, Nat.add(topP, Nat.mul(_, N))); vtP), Unit{}), {==})), ((%veB : T.Le(_, topB); T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [lagB, topB], ((%e1 : T.Le(lagB, Nat.add(topB, Nat.mul(_, N))); vtB), Unit{}), {==})), (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}], [kB, m0, sold, Lo.held(O)], (vc, Unit{}), {==}), (vk, (Ws.pot_tick(y, e, rB, g, (%e1 : Ws.Pot(y, e, rB, _, g); vp)), ((%e9 : Lo.Out(O, rsO, rB, 0n, _); (%e1 : Lo.Out(O, rsO, rB, _, u9); vu)), (Ws.dial_next(clock, g, (%e0 : Ws.Dial(B.fire_of(B.tick_of(B.later(clock), warm)), _, Ws.dial(clock), g); vg)), (ee0, (ee1, (ee2, ee3))))))))))))))))),
    (vnP, (vnB, ((%e0 : Lo.Did(_, wP, pP, p0P, tm); vdP), (%e1 : Lo.Did(_, wB, pB, p0B, tm); vdB))))))))))

# The loop has ended: st is its last state.
def looped(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +warm: Bool, +rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qh: Nat, +qk: Nat, +CC: Nat, +topP: Nat, +topB: Nat, +Sa: Nat, +m0: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +n0P: Nat, +n0B: Nat, +p0P: U32, +p0B: U32, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +ee0: T.Le(Cr.credit(l0, g0, qk, ew0), Nat.mul(5n, qk)), +ee1: T.Le(Cr.credit(l1, g1, qh, ew1), Nat.mul(5n, qh)), +ee2: T.Le(Cr.credit(l2, g2, qh, ew2), Nat.mul(5n, qh)), +ee3: T.Le(Cr.credit(l3, g3, qk, ew3), Nat.mul(5n, qk)), +f: Nat, st: Bp.St, em: M.Yes(Lo.empty(Bm.todo_of(st))), +inv: Bp.Inv_st(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Cr.credit(l2, g2, qh, ew2), Cr.credit(l0, g0, qk, ew0), Cr.credit(l1, g1, qh, ew1), Cr.credit(l3, g3, qk, ew3), Nat.add(Sa, N), m0, n0P, n0B, Ws.dial(clock), p0P, p0B, f, st)) -> Next(tm, late, np, nb, clock, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Sa, m0, ew0, ew1, ew2, ew3, g0, g1, g2, g3, n0P, n0B, p0P, p0B, G.close(G.Pour{[l0, l1, l2, l3], Bp.work_st(st)}, B.later(clock), False{})):
  match st:
    case Bp.St{+a, +s, +c, +y, +pP, +tP, +d, +e, +pB, +tB, +S, +K, +L, +D, +O, +x0, +x1, +x2, +x3, +done, Nil{}, +sold, +rP, +rB, +nP, +nB, +kP, +kB, +lagP, +lagB, +g, +wP, +wB, +u0, +u1, +u3, +u6, +u7, +u8, +u9}:
      quiet_after(tm, late, np, nb, clock, warm, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Sa, m0, ew0, ew1, ew2, ew3, g0, g1, g2, g3, n0P, n0B, p0P, p0B, l0, l1, l2, l3, ee0, ee1, ee2, ee3, f, a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, done, sold, rP, rB, nP, nB, kP, kB, lagP, lagB, g, wP, wB, u0, u1, u3, u6, u7, u8, u9, ord_turned(f, done, u0, u1, u3, u6, u7, u8, u9, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(K)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(S, K, L, D, O, x0, x1, x2, x3), Or.slept(Lo.nap(O)), order_of(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Cr.credit(l2, g2, qh, ew2), Cr.credit(l0, g0, qk, ew0), Cr.credit(l1, g1, qh, ew1), Cr.credit(l3, g3, qk, ew3), Nat.add(Sa, N), m0, n0P, n0B, Ws.dial(clock), p0P, p0B, f, a, s, c, y, pP, tP, d, e, pB, tB, S, K, L, D, O, x0, x1, x2, x3, done, Nil{}, sold, rP, rB, nP, nB, kP, kB, lagP, lagB, g, wP, wB, u0, u1, u3, u6, u7, u8, u9, inv), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), inv)
    case Bp.St{+a, +s, +c, +y, +pP, +tP, +d, +e, +pB, +tB, +S, +K, +L, +D, +O, +x0, +x1, +x2, +x3, +done, Con{i, rest}, +sold, +rP, +rB, +nP, +nB, +kP, +kB, +lagP, +lagB, +g, +wP, +wB, +u0, +u1, +u3, +u6, +u7, +u8, +u9}:
      Empty.absurd(Next(tm, late, np, nb, clock, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Sa, m0, ew0, ew1, ew2, ew3, g0, g1, g2, g3, n0P, n0B, p0P, p0B, G.close(G.Pour{[l0, l1, l2, l3], Pl.work(Pl.Mp{a, s, c, y, pP, tP}, Pl.Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, i <> rest, sold)}, B.later(clock), False{})), M.clash(em))

def ended(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +warm: Bool, +rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qh: Nat, +qk: Nat, +CC: Nat, +topP: Nat, +topB: Nat, +Sa: Nat, +m0: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +n0P: Nat, +n0B: Nat, +p0P: U32, +p0B: U32, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +ee0: T.Le(Cr.credit(l0, g0, qk, ew0), Nat.mul(5n, qk)), +ee1: T.Le(Cr.credit(l1, g1, qh, ew1), Nat.mul(5n, qh)), +ee2: T.Le(Cr.credit(l2, g2, qh, ew2), Nat.mul(5n, qh)), +ee3: T.Le(Cr.credit(l3, g3, qk, ew3), Nat.mul(5n, qk)), +w: G.Work, en: Bm.End(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Cr.credit(l2, g2, qh, ew2), Cr.credit(l0, g0, qk, ew0), Cr.credit(l1, g1, qh, ew1), Cr.credit(l3, g3, qk, ew3), Nat.add(Sa, N), m0, n0P, n0B, Ws.dial(clock), p0P, p0B, w)) -> Next(tm, late, np, nb, clock, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Sa, m0, ew0, ew1, ew2, ew3, g0, g1, g2, g3, n0P, n0B, p0P, p0B, G.close(G.Pour{[l0, l1, l2, l3], w}, B.later(clock), False{})):
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Bp.work_st(st), e) : Next(tm, late, np, nb, clock, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Sa, m0, ew0, ew1, ew2, ew3, g0, g1, g2, g3, n0P, n0B, p0P, p0B, G.close(G.Pour{[l0, l1, l2, l3], _}, B.later(clock), False{}))
  looped(tm, late, np, nb, clock, warm, rsS, rsK, rsO, N, J, qh, qk, CC, topP, topB, Sa, m0, ew0, ew1, ew2, ew3, g0, g1, g2, g3, n0P, n0B, p0P, p0B, l0, l1, l2, l3, ee0, ee1, ee2, ee3, f, st, em, inv)
