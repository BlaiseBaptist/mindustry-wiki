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
import ./SurgeTick.bend as Tk
import ./Timing.bend as T

# From the state of the 5x3 between two ticks to the state after the next one, and
# what the tick made.
# Written by explore/surge/gen/gen_tick.py and fill.py.

type Id is Data:
  Id{a1: Nat, a2: Nat, a3: Nat, a4: Nat, p: U32, tn: Nat, B1: On.Bt, B2: On.Bt, B3: On.Bt, B4: On.Bt, O: On.Bt, x1: Nat, x2: Nat, x3: Nat, x4: Nat, order: +List<Nat>, r: Nat, lag: Nat, lagS: Nat, l1: Nat, l2: Nat, l3: Nat, l4: Nat}

def state_of(w: Id, +clock: Nat, +warm: Bool) -> G.State:
  match w:
    case Id{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, order, r, lag, lagS, l1, l2, l3, l4}:
      G.State{On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), order, [l1, l2, l3, l4], clock, warm, False{}}

# What holds between two ticks. g1 to g4: what each inlet is owed in parts, ew: a part's worth.
def Quiet(+tm: M.Timing, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +order: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +l4: Nat) -> Data:
  M.Both(Or.Ord(48n, Nil{}, order, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O))), M.Both(Iv.In_b(B1, rs, N, q1, Cr.credit(l1, g1, q1, ew1), Nat.mul(r, D), lag, a1, 0n), M.Both(Iv.In_b(B2, rs, N, q2, Cr.credit(l2, g2, q2, ew2), Nat.mul(r, D), lag, a2, 0n), M.Both(Iv.In_b(B3, rs, N, q3, Cr.credit(l3, g3, q3, ew3), Nat.mul(r, D), lag, a3, 0n), M.Both(Iv.In_b(B4, rs, N, q4, Cr.credit(l4, g4, q4, ew4), Nat.mul(r, D), lag, a4, 0n), M.Both(Be.Left(tm, r, p), M.Both(Iv.Out(O, rsO, r, 0n, 0n), M.Both(T.Le(lag, top), M.Both(Iv.Sell(tm, lagS, r, D, lag, Iv.held(O), V), M.Both(T.Le(Cr.credit(l1, g1, q1, ew1), Nat.mul(5n, q1)), M.Both(T.Le(Cr.credit(l2, g2, q2, ew2), Nat.mul(5n, q2)), M.Both(T.Le(Cr.credit(l3, g3, q3, ew3), Nat.mul(5n, q3)), T.Le(Cr.credit(l4, g4, q4, ew4), Nat.mul(5n, q4))))))))))))))

def Quiet_id(+tm: M.Timing, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, w: Id) -> Data:
  match w:
    case Id{+a1, +a2, +a3, +a4, +p, +tn, +B1, +B2, +B3, +B4, +O, +x1, +x2, +x3, +x4, +order, +r, +lag, +lagS, +l1, +l2, +l3, +l4}:
      Quiet(tm, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, order, r, lag, lagS, l1, l2, l3, l4)

def lag_of(w: Id) -> Nat:
  match w:
    case Id{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, order, r, lag, lagS, l1, l2, l3, l4}:
      lag

def lagS_of(w: Id) -> Nat:
  match w:
    case Id{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, order, r, lag, lagS, l1, l2, l3, l4}:
      lagS

def craft_of(w: Id) -> U32:
  match w:
    case Id{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, order, r, lag, lagS, l1, l2, l3, l4}:
      p

def level(w: Id, i: Nat) -> Nat:
  match w:
    case Id{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, order, r, lag, lagS, l1, l2, l3, l4}:
      S.nth_nat([l1, l2, l3, l4], i)

def owes(+l: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat) -> Nat:
  Cr.owes(Nat.is_le(5n, l), gn, gp, came, g)

# ---- The order through the feeds ----

def ord_fed_1(f: Fe.Fr, +todo: +List<Nat>, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, w: Tk.Woke(f, n), h: Or.Ord(48n, Nil{}, todo, 1n, Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)))) ->
    Or.Ord(48n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 1n, todo), 1n, Oc.awake(Iv.nap(Fe.belt_of(f))), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(Fe.belt_of(f))), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(Fe.belt_of(f), B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Or.Ord(48n, Nil{}, M.wake(Fe.woke(k, n), 1n, todo), 1n, _, Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), _, Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(On.Bt{b2, low2, n2}, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)))
      Tk.ord_woke_1(Fe.woke(k, n), todo, 1n, Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(On.Bt{b2, low2, n2}, B2, B3, B4, O, x1, x2, x3, x4), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, T.Plus{T.V{10n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{10n}}], [M.ones(Fe.woke(k, n)), Oc.slept(n2), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(x2), Oc.slept(x3), Oc.slept(x4), Oc.slept(n)], (w2, Unit{}), {==}), Iv.slept_most(Nat.is_eq(Iv.nap(O), 60n)))

def ord_fed_2(f: Fe.Fr, +todo: +List<Nat>, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, w: Tk.Woke(f, n), h: Or.Ord(48n, Nil{}, todo, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)))) ->
    Or.Ord(48n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 2n, todo), 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(Fe.belt_of(f))), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(Fe.belt_of(f))), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, Fe.belt_of(f), B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Or.Ord(48n, Nil{}, M.wake(Fe.woke(k, n), 2n, todo), 1n, Oc.awake(Iv.nap(B1)), _, Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), _, Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, On.Bt{b2, low2, n2}, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)))
      Tk.ord_woke_2(Fe.woke(k, n), todo, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, On.Bt{b2, low2, n2}, B3, B4, O, x1, x2, x3, x4), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{10n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{10n}}], [M.ones(Fe.woke(k, n)), Oc.slept(Iv.nap(B1)), Oc.slept(n2), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(x2), Oc.slept(x3), Oc.slept(x4), Oc.slept(n)], (w2, Unit{}), {==}), Iv.slept_most(Nat.is_eq(Iv.nap(O), 60n)))

def ord_fed_3(f: Fe.Fr, +todo: +List<Nat>, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, w: Tk.Woke(f, n), h: Or.Ord(48n, Nil{}, todo, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)))) ->
    Or.Ord(48n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 3n, todo), 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(Fe.belt_of(f))), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(Fe.belt_of(f))), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, Fe.belt_of(f), B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Or.Ord(48n, Nil{}, M.wake(Fe.woke(k, n), 3n, todo), 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), _, Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), _, Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, On.Bt{b2, low2, n2}, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)))
      Tk.ord_woke_3(Fe.woke(k, n), todo, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, On.Bt{b2, low2, n2}, B4, O, x1, x2, x3, x4), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{10n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{10n}}], [M.ones(Fe.woke(k, n)), Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(n2), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(x2), Oc.slept(x3), Oc.slept(x4), Oc.slept(n)], (w2, Unit{}), {==}), Iv.slept_most(Nat.is_eq(Iv.nap(O), 60n)))

def ord_fed_4(f: Fe.Fr, +todo: +List<Nat>, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, w: Tk.Woke(f, n), h: Or.Ord(48n, Nil{}, todo, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)))) ->
    Or.Ord(48n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 4n, todo), 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(Fe.belt_of(f))), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(Fe.belt_of(f))), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, Fe.belt_of(f), O, x1, x2, x3, x4), Oc.slept(Iv.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Or.Ord(48n, Nil{}, M.wake(Fe.woke(k, n), 4n, todo), 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), _, Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), _, Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, On.Bt{b2, low2, n2}, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)))
      Tk.ord_woke_4(Fe.woke(k, n), todo, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(On.Bt{b, low, n})), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, On.Bt{b2, low2, n2}, O, x1, x2, x3, x4), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{10n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{10n}}], [M.ones(Fe.woke(k, n)), Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(n2), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(x2), Oc.slept(x3), Oc.slept(x4), Oc.slept(n)], (w2, Unit{}), {==}), Iv.slept_most(Nat.is_eq(Iv.nap(O), 60n)))

# ---- Into the update loop ----

def out_up(O: On.Bt, +rs: +List<Ta.Page>, +r: Nat, o: Iv.Out(O, rs, r, 0n, 0n)) -> Iv.Out(O, rs, r, 1n, Oc.awake(Iv.nap(O))):
  match O:
    case On.Bt{Li.P0{}, low, n}:
      o
    case On.Bt{Li.P1{h0}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Oc.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))
    case On.Bt{Li.P2{h0, h1}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Oc.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))
    case On.Bt{Li.P3{h0, h1, h2}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Oc.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))

def sell_up.at(+rD: Nat, +nV: Nat, +lagS: Nat, +D: Nat, +lag: Nat, +N: Nat, +h: T.Le(Nat.add(lagS, rD), Nat.add(lag, Nat.add(nV, Nat.mul(74n, D))))) -> T.Le(Nat.add(Nat.add(lagS, N), rD), Nat.add(Nat.add(lag, N), Nat.add(nV, Nat.mul(74n, D)))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{4n}, T.Times{74n, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{74n, T.V{5n}}}}}], [lagS, N, rD, lag, nV, D], (h, Unit{}), {==})

def sell_up(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +N: Nat, h: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, Nat.add(lagS, N), r, D, Nat.add(lag, N), n, V):
  match tm:
    case M.Nominal{}:
      sell_up.at(Nat.mul(r, D), Nat.mul(n, V), lagS, D, lag, N, h)
    case M.Float{}:
      Unit{}

def in_belt(f: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +R: Nat, +lag: Nat, +a: Nat, h: Fi.In_of(f, rs, N, q, 0n, ew, gn, gp, g, came, R, lag, a)) ->
    M.Both(Iv.In_b(Fe.belt_of(f), rs, N, q, Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), R, lag, a, Oc.awake(Iv.nap(Fe.belt_of(f)))), T.Le(Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), Nat.mul(5n, q))):
  match f:
    case Fe.Fr{lv, count, b, low, n, k}:
      h

def begun(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +todo: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat,
  h: Or.Ord(48n, Nil{}, todo, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O))), i1: Iv.In_b(B1, rs, N, q1, E1, Nat.mul(r, D), Nat.add(lag, N), a1, Oc.awake(Iv.nap(B1))), i2: Iv.In_b(B2, rs, N, q2, E2, Nat.mul(r, D), Nat.add(lag, N), a2, Oc.awake(Iv.nap(B2))), i3: Iv.In_b(B3, rs, N, q3, E3, Nat.mul(r, D), Nat.add(lag, N), a3, Oc.awake(Iv.nap(B3))), i4: Iv.In_b(B4, rs, N, q4, E4, Nat.mul(r, D), Nat.add(lag, N), a4, Oc.awake(Iv.nap(B4))),
  lf: Be.Left(tm, r, p), o: Iv.Out(O, rsO, r, 0n, 0n), +m: T.Le(lag, top), cold: Iv.Cold(Iv.power(late, t), Nat.add(lag, N), top), se: Iv.Sell(tm, lagS, r, D, lag, Iv.held(O), V)) -> Iv.Inv_st(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p, Nat.add(lagS, N), Nat.add(lag, N), 48n, Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, Nil{}, todo, 0n, r, Nat.add(lag, N), Nat.add(lagS, N), 0n, 1n, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O))}):
  (h, (i1, (i2, (i3, (i4, (lf, (out_up(O, rsO, r, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.V{2n}}], [lag, N, top], (m, Unit{}), {==}), (cold, (sell_up(tm, lagS, r, D, lag, Iv.held(O), V, N, se), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [lagS, N], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [lag, N], Unit{}, {==}), ({==}, {==})))))))))))))

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wk = 1 when the
# smelter worked. g1 to g4: what each inlet is owed then.
def Next(tm: M.Timing, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wk => M.Both({e == G.After{state_of(w, clock, True{}), sold} : G.After}, M.Both(Quiet_id(tm, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, w),
    M.Both(T.Le(sum0, Nat.add(lagS_of(w), Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag_of(w), Nat.mul(wk, D))), Iv.Did(0n, wk, craft_of(w), p0, tm)))))>>>

# A list with nothing left to visit: the visited blocks are the next tick's order.
def turned(+k: Tu.Meter, +done: +List<Nat>, +v: Nat, +u: Nat, h: Oc.Seat(k, done, Nil{}, v, u)) -> M.Both(Oc.Seat(k, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v, v), {u == 0n : Nat}):
  (+h1, +h2) = h
  +e = {Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k), Nat.add(Tu.tally(done, k), 0n), v, Tu.tally_turn(done, Nil{}, k), h1) : {Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k) == v : Nat}}
  ((e, e), Equal.sym(Nat, 0n, u, h2))

def Turned(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Or.Ord(48n, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, v1, v2, v3, v4, v5, v1, v2, v3, v4, v5, s, o), M.Both({u0 == 0n : Nat}, M.Both({u1 == 0n : Nat}, M.Both({u2 == 0n : Nat}, M.Both({u3 == 0n : Nat}, M.Both({u4 == 0n : Nat}, {u5 == 0n : Nat}))))))

def ord_turned.at(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, t0: M.Both(Oc.Seat(Tu.Of{0n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {u0 == 0n : Nat}), t1: M.Both(Oc.Seat(Tu.Of{1n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v1, v1), {u1 == 0n : Nat}), t2: M.Both(Oc.Seat(Tu.Of{2n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v2, v2), {u2 == 0n : Nat}), t3: M.Both(Oc.Seat(Tu.Of{3n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v3, v3), {u3 == 0n : Nat}), t4: M.Both(Oc.Seat(Tu.Of{4n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v4, v4), {u4 == 0n : Nat}), t5: M.Both(Oc.Seat(Tu.Of{5n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v5, v5), {u5 == 0n : Nat}), t6: M.Both(Oc.Seat(Tu.Past{12n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, 0n), {0n == 0n : Nat}), rf: M.Both(Oc.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 11n), Oc.Fuel(List.reverse.go(&2, Nat, done, Nil{}), o, 48n))) -> Turned(done, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o):
  (y0, z0) = t0
  (y1, z1) = t1
  (y2, z2) = t2
  (y3, z3) = t3
  (y4, z4) = t4
  (y5, z5) = t5
  (y6, z6) = t6
  ((y0, (y1, (y2, (y3, (y4, (y5, (y6, rf))))))), (z0, (z1, (z2, (z3, (z4, z5))))))

def ord_turned(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, Nil{}, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o), +go: T.Le(o, 1n)) -> Turned(done, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (+hr, hf) = r6
  +w = {List.reverse.go(&2, Nat, done, Nil{}) : +List<Nat>}
  +room = {(%Equal.sym(Nat, Tu.tally(w, Tu.Each{}), Nat.add(Tu.tally(done, Tu.Each{}), 0n), Tu.tally_turn(done, Nil{}, Tu.Each{})) : T.Le(Nat.add(_, s), 11n); T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{11n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{11n}}], [Tu.tally(done, Tu.Each{}), s], (hr, Unit{}), {==})) : Oc.Room(Nil{}, w, s, 11n)}
  ord_turned.at(done, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o, turned(Tu.Of{0n}, done, 1n, u0, h0), turned(Tu.Of{1n}, done, v1, u1, h1), turned(Tu.Of{2n}, done, v2, u2, h2), turned(Tu.Of{3n}, done, v3, u3, h3), turned(Tu.Of{4n}, done, v4, u4, h4), turned(Tu.Of{5n}, done, v5, u5, h5), turned(Tu.Past{12n}, done, 0n, 0n, hp), (room, Tk.fuel_room(w, s, o, room, go)))

# ---- One tick ----

def no_more(+lag: Nat, +top: Nat, +N: Nat, +h: T.Le(lag, Nat.add(top, 0n))) -> T.Le(lag, top):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [lag, top], (h, Unit{}), {==})

def quiet_after(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +l4: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +ee1: T.Le(Cr.credit(l1, g1, q1, ew1), Nat.mul(5n, q1)), +ee2: T.Le(Cr.credit(l2, g2, q2, ew2), Nat.mul(5n, q2)), +ee3: T.Le(Cr.credit(l3, g3, q3, ew3), Nat.mul(5n, q3)), +ee4: T.Le(Cr.credit(l4, g4, q4, ew4), Nat.mul(5n, q4)),
  tu: Turned(done, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O))), i1: Iv.In_b(B1, rs, N, q1, Cr.credit(l1, g1, q1, ew1), Nat.mul(r, D), lag, a1, u1), i2: Iv.In_b(B2, rs, N, q2, Cr.credit(l2, g2, q2, ew2), Nat.mul(r, D), lag, a2, u2), i3: Iv.In_b(B3, rs, N, q3, Cr.credit(l3, g3, q3, ew3), Nat.mul(r, D), lag, a3, u3), i4: Iv.In_b(B4, rs, N, q4, Cr.credit(l4, g4, q4, ew4), Nat.mul(r, D), lag, a4, u4),
  lf: Be.Left(tm, r, p), o: Iv.Out(O, rsO, r, u0, u5), m: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), se: Iv.Sell(tm, lagS, r, D, lag, Iv.held(O), V), hs: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), hl: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), di: Iv.Did(u0, wk, p, p0, tm)) ->
    Next(tm, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, clock, p0, sum0, lag0, G.close(G.Pour{[l1, l2, l3, l4], On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, Nil{}, sold)}, clock, False{})):
  (od, z0) = tu
  (y0, z1) = z0
  (e1, z2) = z1
  (e2, z3) = z2
  (e3, z4) = z3
  (e4, e5) = z4
  +e0 = {y0 : {u0 == 0n : Nat}}
  (Id{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, List.reverse.go(&2, Nat, done, Nil{}), r, lag, lagS, l1, l2, l3, l4}, (sold, (wk, ({==}, (
    (od, ((%e1 : Iv.In_b(B1, rs, N, q1, Cr.credit(l1, g1, q1, ew1), Nat.mul(r, D), lag, a1, _); i1), ((%e2 : Iv.In_b(B2, rs, N, q2, Cr.credit(l2, g2, q2, ew2), Nat.mul(r, D), lag, a2, _); i2), ((%e3 : Iv.In_b(B3, rs, N, q3, Cr.credit(l3, g3, q3, ew3), Nat.mul(r, D), lag, a3, _); i3), ((%e4 : Iv.In_b(B4, rs, N, q4, Cr.credit(l4, g4, q4, ew4), Nat.mul(r, D), lag, a4, _); i4), (lf, ((%e5 : Iv.Out(O, rsO, r, 0n, _); %e0 : Iv.Out(O, rsO, r, _, u5); o), (no_more(lag, top, N, (%e0 : T.Le(lag, Nat.add(top, Nat.mul(_, N))); m)), (se, (ee1, (ee2, (ee3, ee4)))))))))))),
    (hs, (hl, (%e0 : Iv.Did(_, wk, p, p0, tm); di))))))))

# The loop has ended: x is its last state.
def looped(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +f: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +l4: Nat, +ee1: T.Le(Cr.credit(l1, g1, q1, ew1), Nat.mul(5n, q1)), +ee2: T.Le(Cr.credit(l2, g2, q2, ew2), Nat.mul(5n, q2)), +ee3: T.Le(Cr.credit(l3, g3, q3, ew3), Nat.mul(5n, q3)), +ee4: T.Le(Cr.credit(l4, g4, q4, ew4), Nat.mul(5n, q4)), st: Iv.St, em: M.Yes(Lo.empty(Lo.todo_of(st))), inv: Iv.Inv_st(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, Cr.credit(l1, g1, q1, ew1), Cr.credit(l2, g2, q2, ew2), Cr.credit(l3, g3, q3, ew3), Cr.credit(l4, g4, q4, ew4), p0, sum0, lag0, f, st)) ->
    Next(tm, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, clock, p0, sum0, lag0, G.close(G.Pour{[l1, l2, l3, l4], Iv.work_st(st)}, clock, False{})):
  match st:
    case Iv.St{+a1, +a2, +a3, +a4, +p, +tn, +B1, +B2, +B3, +B4, +O, +x1, +x2, +x3, +x4, +done, Nil{}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3, +u4, +u5}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      quiet_after(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, p0, sum0, lag0, clock, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, sold, r, lag, lagS, l1, l2, l3, l4, wk, u0, u1, u2, u3, u4, u5, ee1, ee2, ee3, ee4,
        ord_turned(f, done, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, Iv.slept_most(Nat.is_eq(Iv.nap(O), 60n))), i1, i2, i3, i4, vk, vu, vw, ve, vm, vn, vd)
    case Iv.St{+a1, +a2, +a3, +a4, +p, +tn, +B1, +B2, +B3, +B4, +O, +x1, +x2, +x3, +x4, +done, Con{i, rest}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3, +u4, +u5}:
      Empty.absurd(Next(tm, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, clock, p0, sum0, lag0, G.close(G.Pour{[l1, l2, l3, l4], On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, i <> rest, sold)}, clock, False{})), M.clash(em))

def ended(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +clock: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +l4: Nat, +ee1: T.Le(Cr.credit(l1, g1, q1, ew1), Nat.mul(5n, q1)), +ee2: T.Le(Cr.credit(l2, g2, q2, ew2), Nat.mul(5n, q2)), +ee3: T.Le(Cr.credit(l3, g3, q3, ew3), Nat.mul(5n, q3)), +ee4: T.Le(Cr.credit(l4, g4, q4, ew4), Nat.mul(5n, q4)), +w: G.Work, en: Lo.End(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, Cr.credit(l1, g1, q1, ew1), Cr.credit(l2, g2, q2, ew2), Cr.credit(l3, g3, q3, ew3), Cr.credit(l4, g4, q4, ew4), p0, sum0, lag0, w)) -> Next(tm, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, clock, p0, sum0, lag0, G.close(G.Pour{[l1, l2, l3, l4], w}, clock, False{})):
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Iv.work_st(st), e) : Next(tm, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, clock, p0, sum0, lag0, G.close(G.Pour{[l1, l2, l3, l4], _}, clock, False{}))
  looped(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, ew1, ew2, ew3, ew4, g1, g2, g3, g4, p0, sum0, lag0, clock, f, l1, l2, l3, l4, ee1, ee2, ee3, ee4, st, em, inv)
