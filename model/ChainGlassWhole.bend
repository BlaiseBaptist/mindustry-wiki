import Base
import ./Blocks.bend as B
import ./ChainBeat.bend as Be
import ./ChainBits.bend as Lo
import ./ChainGlassFeed.bend as Bf
import ./ChainGlassLoop.bend as Bp
import ./ChainGlassMix.bend as Bm
import ./ChainGlassOrder.bend as Co
import ./ChainGlassPlant.bend as Pl
import ./ChainGlassPot.bend as Wp
import ./ChainOut.bend as Ot
import ./ChainStore.bend as Ws
import ./ChainTime.bend as Ti
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraCredit.bend as Cr
import ./PyraFeed.bend as Fe
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./PyraTick.bend as Tk
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# From the state of the 4x2 of ChainGlassPlant.bend between two ticks to the state after the next one, and
# what the tick made. Written by explore/chains2/gen/gen_whole.py.

# Between ticks a maker is behind by all that was asked (Sa) less what its steps did: P's nP, and for B the steps
# of P that its items took, vB.
# m0: the metaglass sold so far. g0, g1: what each inlet owes.

type Id is Data:
  Id{q: Nat, y: Nat, pP: U32, tP: Nat, a: Nat, e: Nat, pB: U32, tB: Nat, L: On.Bt, D: On.Bt, O: On.Bt, x0: Nat, x1: Nat, order: +List<Nat>, sP: Nat, rP: Nat, sB: Nat, rB: Nat, cB: Nat, vB: Nat, kB: Nat, g: Nat, nP: Nat, vP: Nat, l0: Nat, l1: Nat}

def state_of(w: Id, clock: Nat, warm: Bool) -> G.State:
  match w:
    case Id{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, order, sP, rP, sB, rB, cB, vB, kB, g, nP, vP, l0, l1}:
      G.State{Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), order, [l0, l1], clock, warm, False{}}

def Quiet(+tm: M.Timing, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +Sa: Nat, +m0: Nat, +clock: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +order: +List<Nat>, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +g: Nat, +nP: Nat, +vP: Nat, +l0: Nat, +l1: Nat) -> Data:
  M.Both(Co.Ord(44n, Nil{}, order, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O))), M.Both(Lo.In_b(L, rsK, N, qk, 0n, Cr.credit(l0, g0, qk, ew0), Nat.mul(rP, J), Nat.sub(Sa, Nat.mul(nP, J)), q, 0n), M.Both(Lo.In_b(D, rsK, N, qk, 0n, Cr.credit(l1, g1, qk, ew1), 0n, Nat.sub(Sa, Nat.mul(vB, J)), a, 0n), M.Both(Be.Timed(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, sP, pP), M.Both({rP == Nat.sub(39n, sP) : Nat}, M.Both(Be.Timed(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, sB, pB), M.Both({rB == Nat.sub(28n, sB) : Nat}, M.Both({cB == Nat.sub(30n, sB) : Nat}, M.Both({nP == Nat.add(sP, vP) : Nat}, M.Both(T.Le(Nat.sub(Sa, Nat.mul(nP, J)), topP), M.Both(T.Le(Nat.add(Nat.sub(Sa, Nat.mul(vB, J)), Nat.mul(cB, J)), topB), M.Both(T.Le(kB, Nat.add(m0, Lo.held(O))), M.Both(Ti.Row(tm, vB, vP, Nat.add(y, e)), M.Both(T.Le(vB, Nat.mul(kB, Ti.most(tm))), M.Both(Wp.Pot(y, e, rB, 1n, g), M.Both(Ot.Out(O, rsO, rB, 0n, 0n), M.Both(T.Le(g, Ws.dial(clock)), M.Both(T.Le(Cr.credit(l0, g0, qk, ew0), Nat.mul(5n, qk)), T.Le(Cr.credit(l1, g1, qk, ew1), Nat.mul(5n, qk))))))))))))))))))))

def Quiet_id(+tm: M.Timing, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +Sa: Nat, +m0: Nat, +clock: Nat, w: Id) -> Data:
  match w:
    case Id{+q, +y, +pP, +tP, +a, +e, +pB, +tB, +L, +D, +O, +x0, +x1, +order, +sP, +rP, +sB, +rB, +cB, +vB, +kB, +g, +nP, +vP, +l0, +l1}:
      Quiet(tm, rsK, rsO, N, J, qk, topP, topB, idB, ew0, ew1, g0, g1, Sa, m0, clock, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, order, sP, rP, sB, rB, cB, vB, kB, g, nP, vP, l0, l1)

def nP_of(w: Id) -> Nat:
  match w:
    case Id{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, order, sP, rP, sB, rB, cB, vB, kB, g, nP, vP, l0, l1}:
      nP

def vB_of(w: Id) -> Nat:
  match w:
    case Id{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, order, sP, rP, sB, rB, cB, vB, kB, g, nP, vP, l0, l1}:
      vB

def pP_of(w: Id) -> U32:
  match w:
    case Id{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, order, sP, rP, sB, rB, cB, vB, kB, g, nP, vP, l0, l1}:
      pP

# ---- The order through the feeds ----

def ord_fed_5(f: Fe.Fr, +todo: +List<Nat>, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +b: Li.Pos, +low: U32, +n: Nat, w: Tk.Woke(f, n), h: Co.Ord(44n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b, low, n}, D, O, x0, x1), Or.slept(Lo.nap(O)))) ->
    Co.Ord(44n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 5n, todo), 1n, 1n, Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(Fe.belt_of(f), D, O, x0, x1), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Co.Ord(44n, Nil{}, M.wake(Fe.woke(k, n), 5n, todo), 1n, 1n, _, Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), _, Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b2, low2, n2}, D, O, x0, x1), Or.slept(Lo.nap(O)))
      Bf.ord_woke_5(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(On.Bt{b, low, n}, D, O, x0, x1), Or.slept(Lo.nap(O)), Bp.naps(On.Bt{b2, low2, n2}, D, O, x0, x1), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{6n}}], [M.ones(Fe.woke(k, n)), Or.slept(n2), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

def ord_fed_6(f: Fe.Fr, +todo: +List<Nat>, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +b: Li.Pos, +low: U32, +n: Nat, w: Tk.Woke(f, n), h: Co.Ord(44n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Bp.naps(L, On.Bt{b, low, n}, O, x0, x1), Or.slept(Lo.nap(O)))) ->
    Co.Ord(44n, Nil{}, M.wake(Fe.woke(Fe.went(f), n), 6n, todo), 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(Fe.belt_of(f))), Or.awake(Lo.nap(O)), Bp.naps(L, Fe.belt_of(f), O, x0, x1), Or.slept(Lo.nap(O))):
  match f:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (+w1, +w2) = w
      %w1 : Co.Ord(44n, Nil{}, M.wake(Fe.woke(k, n), 6n, todo), 1n, 1n, Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(O)), Bp.naps(L, On.Bt{b2, low2, n2}, O, x0, x1), Or.slept(Lo.nap(O)))
      Bf.ord_woke_6(Fe.woke(k, n), todo, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), Bp.naps(L, On.Bt{b, low, n}, O, x0, x1), Or.slept(Lo.nap(O)), Bp.naps(L, On.Bt{b2, low2, n2}, O, x0, x1), h,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{6n}}], [M.ones(Fe.woke(k, n)), Or.slept(Lo.nap(L)), Or.slept(n2), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(n)], (w2, Unit{}), {==}), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

# ---- Into the update loop ----

def dial_start(f: Bool, +most: Nat, +g: Nat, h: T.Le(g, most)) -> Ws.Dial(f, 1n, most, g):
  match f:
    case True{}:
      h
    case False{}:
      h

def begun(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +warm: Bool, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +Sa: Nat, +m0: Nat, +EL: Nat, +ED: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +todo: +List<Nat>, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +g: Nat, +nP: Nat, +vP: Nat, h: Co.Ord(44n, Nil{}, todo, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O))), iL: Lo.In_b(L, rsK, N, qk, 0n, EL, Nat.mul(rP, J), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N), q, Or.awake(Lo.nap(L))), iD: Lo.In_b(D, rsK, N, qk, 0n, ED, 0n, Nat.add(Nat.sub(Sa, Nat.mul(vB, J)), N), a, Or.awake(Lo.nap(D))),
  +gtP: Be.Timed(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, sP, pP), +grP: {rP == Nat.sub(39n, sP) : Nat}, +gtB: Be.Timed(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, sB, pB), +grB: {rB == Nat.sub(28n, sB) : Nat}, +gmB: {cB == Nat.sub(30n, sB) : Nat}, +gss: {nP == Nat.add(sP, vP) : Nat}, +tP1: T.Le(Nat.sub(Sa, Nat.mul(nP, J)), topP), +tB1: T.Le(Nat.add(Nat.sub(Sa, Nat.mul(vB, J)), Nat.mul(cB, J)), topB), +hc: T.Le(kB, Nat.add(m0, Lo.held(O))), +hk: Ti.Row(tm, vB, vP, Nat.add(y, e)), +hv: T.Le(vB, Nat.mul(kB, Ti.most(tm))), +hp: Wp.Pot(y, e, rB, 1n, g), ho: Ot.Out(O, rsO, rB, 0n, 0n), +hd: T.Le(g, Ws.dial(clock)), hcP: Lo.Cold(Lo.power(late, B.tick_of(B.later(clock), warm)), Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), topP), hcB: Lo.Cold(Lo.power(late, B.tick_of(B.later(clock), warm)), Nat.sub(Nat.add(Sa, N), Nat.mul(vB, J)), idB)) -> Bp.Inv_st(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Nat.add(Sa, N), m0, nP, Ws.dial(clock), pP, 44n, Bp.St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, Nil{}, todo, 0n, sP, rP, sB, rB, cB, vB, kB, Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), Nat.sub(Nat.add(Sa, N), Nat.mul(vB, J)), g, 0n, nP, vP, 1n, 1n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O))}):
  +uP = {Ws.behind_tick(Sa, J, nP, N, Nat.sub(Sa, Nat.mul(nP, J)), {==}) : T.Le(Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N))}
  +uB = {Ws.behind_tick(Sa, J, vB, N, Nat.sub(Sa, Nat.mul(vB, J)), {==}) : T.Le(Nat.sub(Nat.add(Sa, N), Nat.mul(vB, J)), Nat.add(Nat.sub(Sa, Nat.mul(vB, J)), N))}
  ((h, (Ws.in_less(L, rsK, N, qk, 0n, EL, Nat.mul(rP, J), Nat.add(Nat.sub(Sa, Nat.mul(nP, J)), N), Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), q, Or.awake(Lo.nap(L)), iL, uP), (Ws.in_less(D, rsK, N, qk, 0n, ED, 0n, Nat.add(Nat.sub(Sa, Nat.mul(vB, J)), N), Nat.sub(Nat.add(Sa, N), Nat.mul(vB, J)), a, Or.awake(Lo.nap(D)), iD, uB), (gtP, (grP, (gtB, (grB, (gmB, ({==}, ({==}, (gss, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.sub(Nat.add(Sa, N), Nat.mul(nP, J)), topP, N, Nat.sub(Sa, Nat.mul(nP, J))], (uP, (tP1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}], [Nat.sub(Nat.add(Sa, N), Nat.mul(vB, J)), Nat.mul(cB, J), topB, N, Nat.sub(Sa, Nat.mul(vB, J))], (uB, (tB1, Unit{})), {==}), (hcP, (hcB, (hc, (hk, (hv, (hp, (Ot.out_up(O, rsO, rB, ho), ({==}, ({==}, {==})))))))))))))))))))))), dial_start(B.fire_of(B.tick_of(B.later(clock), warm)), Ws.dial(clock), g, hd))

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wP: 1 when P
# worked. g0, g1: what each inlet owes then.
def Next(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +Sa: Nat, +m0: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +n0P: Nat, +p0P: U32, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wP => M.Both({e == G.After{state_of(w, B.later(clock), True{}), sold} : G.After}, M.Both(Quiet_id(tm, rsK, rsO, N, J, qk, topP, topB, idB, ew0, ew1, g0, g1, Nat.add(Sa, N), Nat.add(m0, sold), B.later(clock), w), M.Both({nP_of(w) == Nat.add(wP, n0P) : Nat}, Ti.Did(0n, wP, pP_of(w), p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()))))>>>

def Turned(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Co.Ord(44n, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n, v5, v6, v7, v5, v6, v7, s, o), M.Both({u0 == 0n : Nat}, M.Both({u1 == 0n : Nat}, M.Both({u5 == 0n : Nat}, M.Both({u6 == 0n : Nat}, {u7 == 0n : Nat})))))

def ord_turned.at(+done: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, t0: M.Both(Or.Seat(Tu.Of{0n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {u0 == 0n : Nat}), t1: M.Both(Or.Seat(Tu.Of{1n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n), {u1 == 0n : Nat}), t2: M.Both(Or.Seat(Tu.Of{5n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v5, v5), {u5 == 0n : Nat}), t3: M.Both(Or.Seat(Tu.Of{6n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v6, v6), {u6 == 0n : Nat}), t4: M.Both(Or.Seat(Tu.Of{7n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v7, v7), {u7 == 0n : Nat}), t5: M.Both(Or.Seat(Tu.Past{11n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, 0n), {0n == 0n : Nat}), rf: M.Both(Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 7n), Or.Fuel(List.reverse.go(&2, Nat, done, Nil{}), o, 44n))) -> Turned(done, u0, u1, u5, u6, u7, v5, v6, v7, s, o):
  (a0, b0) = t0
  (a1, b1) = t1
  (a2, b2) = t2
  (a3, b3) = t3
  (a4, b4) = t4
  (a5, b5) = t5
  ((a0, (a1, (a2, (a3, (a4, (a5, rf)))))), (b0, (b1, (b2, (b3, b4)))))

def ord_turned(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, Nil{}, u0, u1, u5, u6, u7, v5, v6, v7, s, o), +go: T.Le(o, 1n)) -> Turned(done, u0, u1, u5, u6, u7, v5, v6, v7, s, o):
  (h0, x_0) = h
  (h1, x_1) = x_0
  (h2, x_2) = x_1
  (h3, x_3) = x_2
  (h4, x_4) = x_3
  (h5, x_5) = x_4
  (+hr, hf) = x_5
  +room = {(%Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), Tu.Each{}), Nat.add(Tu.tally(done, Tu.Each{}), 0n), Tu.tally_turn(done, Nil{}, Tu.Each{})) : T.Le(Nat.add(_, s), 7n); T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{7n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{7n}}], [Tu.tally(done, Tu.Each{}), s], (hr, Unit{}), {==})) : Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 7n)}
  ord_turned.at(done, u0, u1, u5, u6, u7, v5, v6, v7, s, o, Lo.turned(Tu.Of{0n}, done, 1n, u0, h0), Lo.turned(Tu.Of{1n}, done, 1n, u1, h1), Lo.turned(Tu.Of{5n}, done, v5, u5, h2), Lo.turned(Tu.Of{6n}, done, v6, u6, h3), Lo.turned(Tu.Of{7n}, done, v7, u7, h4), Lo.turned(Tu.Past{11n}, done, 0n, 0n, h5), (room, Bf.fuel_room(List.reverse.go(&2, Nat, done, Nil{}), s, o, room, go)))

def order_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Co.Ord(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O))):
  (cor, vg) = inv
  (vo, z0) = cor
  (vL, z1) = z0
  (vD, z2) = z1
  (vcP, z3) = z2
  (vrP, z4) = z3
  (vcB, z5) = z4
  (vrB, z6) = z5
  (vmB, z7) = z6
  (veP, z8) = z7
  (veB, z9) = z8
  (vss, z10) = z9
  (vtP, z11) = z10
  (vtB, z12) = z11
  (vhP, z13) = z12
  (vhB, z14) = z13
  (vc, z15) = z14
  (vk, z16) = z15
  (vq, z17) = z16
  (vp, z18) = z17
  (vu, z19) = z18
  (vnP, vdP) = z19
  vo

def quiet_after(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +warm: Bool, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +Sa: Nat, +m0: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +n0P: Nat, +p0P: U32, +l0: Nat, +l1: Nat, +ee0: T.Le(Cr.credit(l0, g0, qk, ew0), Nat.mul(5n, qk)), +ee1: T.Le(Cr.credit(l1, g1, qk, ew1), Nat.mul(5n, qk)), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat,
  tu: Turned(done, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O))), inv: Bp.Inv(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsK, rsO, N, J, qk, topP, topB, idB, Cr.credit(l0, g0, qk, ew0), Cr.credit(l1, g1, qk, ew1), Nat.add(Sa, N), m0, n0P, Ws.dial(clock), p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, Nil{}, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Next(tm, late, np, nb, clock, rsK, rsO, N, J, qk, topP, topB, idB, Sa, m0, ew0, ew1, g0, g1, n0P, p0P, G.close(G.Pour{[l0, l1], Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, Nil{}, sold)}, B.later(clock), False{})):
  (od, x_0) = tu
  (+e0, x_1) = x_0
  (+e1, x_2) = x_1
  (+e5, x_3) = x_2
  (+e6, e7) = x_3
  (cor, vg) = inv
  (vo, z0) = cor
  (vL, z1) = z0
  (vD, z2) = z1
  (vcP, z3) = z2
  (vrP, z4) = z3
  (vcB, z5) = z4
  (vrB, z6) = z5
  (vmB, z7) = z6
  (+veP, z8) = z7
  (+veB, z9) = z8
  (vss, z10) = z9
  (+vtP, z11) = z10
  (+vtB, z12) = z11
  (vhP, z13) = z12
  (vhB, z14) = z13
  (+vc, z15) = z14
  (vk, z16) = z15
  (vq, z17) = z16
  (vp, z18) = z17
  (vu, z19) = z18
  (vnP, vdP) = z19
  (Id{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, List.reverse.go(&2, Nat, done, Nil{}), sP, rP, sB, rB, cB, vB, kB, 1n+g, nP, vP, l0, l1}, (sold, (wP, ({==}, ((od, ((%veP : Lo.In_b(L, rsK, N, qk, 0n, Cr.credit(l0, g0, qk, ew0), Nat.mul(rP, J), _, q, 0n); (%e5 : Lo.In_b(L, rsK, N, qk, 0n, Cr.credit(l0, g0, qk, ew0), Nat.mul(rP, J), lagP, q, _); vL)), ((%veB : Lo.In_b(D, rsK, N, qk, 0n, Cr.credit(l1, g1, qk, ew1), 0n, _, a, 0n); (%e6 : Lo.In_b(D, rsK, N, qk, 0n, Cr.credit(l1, g1, qk, ew1), 0n, lagB, a, _); vD)), (vcP, (vrP, (vcB, (vrB, (vmB, (vss, ((%veP : T.Le(_, topP); T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [lagP, topP], ((%e0 : T.Le(lagP, Nat.add(topP, Nat.mul(_, N))); vtP), Unit{}), {==})), ((%veB : T.Le(Nat.add(_, Nat.mul(cB, J)), topB); T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}], [lagB, Nat.mul(cB, J), topB], ((%e1 : T.Le(Nat.add(lagB, Nat.mul(cB, J)), Nat.add(topB, Nat.mul(_, N))); vtB), Unit{}), {==})), (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}], [kB, m0, sold, Lo.held(O)], (vc, Unit{}), {==}), (vk, (vq, (Wp.pot_tick(y, e, rB, g, (%e1 : Wp.Pot(y, e, rB, _, g); vp)), ((%e7 : Ot.Out(O, rsO, rB, 0n, _); (%e1 : Ot.Out(O, rsO, rB, _, u7); vu)), (Ws.dial_next(clock, g, (%e0 : Ws.Dial(B.fire_of(B.tick_of(B.later(clock), warm)), _, Ws.dial(clock), g); vg)), (ee0, ee1)))))))))))))))))),
    (vnP, (%e0 : Ti.Did(_, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()); vdP)))))))

# The loop has ended: st is its last state.
def looped(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +warm: Bool, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +Sa: Nat, +m0: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +n0P: Nat, +p0P: U32, +l0: Nat, +l1: Nat, +ee0: T.Le(Cr.credit(l0, g0, qk, ew0), Nat.mul(5n, qk)), +ee1: T.Le(Cr.credit(l1, g1, qk, ew1), Nat.mul(5n, qk)), +f: Nat, st: Bp.St, em: M.Yes(Lo.empty(Bm.todo_of(st))), +inv: Bp.Inv_st(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsK, rsO, N, J, qk, topP, topB, idB, Cr.credit(l0, g0, qk, ew0), Cr.credit(l1, g1, qk, ew1), Nat.add(Sa, N), m0, n0P, Ws.dial(clock), p0P, f, st)) -> Next(tm, late, np, nb, clock, rsK, rsO, N, J, qk, topP, topB, idB, Sa, m0, ew0, ew1, g0, g1, n0P, p0P, G.close(G.Pour{[l0, l1], Bp.work_st(st)}, B.later(clock), False{})):
  match st:
    case Bp.St{+q, +y, +pP, +tP, +a, +e, +pB, +tB, +L, +D, +O, +x0, +x1, +done, Nil{}, +sold, +sP, +rP, +sB, +rB, +cB, +vB, +kB, +lagP, +lagB, +g, +wP, +nP, +vP, +u0, +u1, +u5, +u6, +u7}:
      quiet_after(tm, late, np, nb, clock, warm, rsK, rsO, N, J, qk, topP, topB, idB, Sa, m0, ew0, ew1, g0, g1, n0P, p0P, l0, l1, ee0, ee1, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, ord_turned(f, done, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), order_of(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsK, rsO, N, J, qk, topP, topB, idB, Cr.credit(l0, g0, qk, ew0), Cr.credit(l1, g1, qk, ew1), Nat.add(Sa, N), m0, n0P, Ws.dial(clock), p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, Nil{}, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), inv)
    case Bp.St{+q, +y, +pP, +tP, +a, +e, +pB, +tB, +L, +D, +O, +x0, +x1, +done, Con{i, rest}, +sold, +sP, +rP, +sB, +rB, +cB, +vB, +kB, +lagP, +lagB, +g, +wP, +nP, +vP, +u0, +u1, +u5, +u6, +u7}:
      Empty.absurd(Next(tm, late, np, nb, clock, rsK, rsO, N, J, qk, topP, topB, idB, Sa, m0, ew0, ew1, g0, g1, n0P, p0P, G.close(G.Pour{[l0, l1], Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, i <> rest, sold)}, B.later(clock), False{})), M.clash(em))

def ended(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +clock: Nat, +warm: Bool, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +Sa: Nat, +m0: Nat, +ew0: Nat, +ew1: Nat, +g0: Nat, +g1: Nat, +n0P: Nat, +p0P: U32, +l0: Nat, +l1: Nat, +ee0: T.Le(Cr.credit(l0, g0, qk, ew0), Nat.mul(5n, qk)), +ee1: T.Le(Cr.credit(l1, g1, qk, ew1), Nat.mul(5n, qk)), +w: G.Work, en: Bm.End(tm, late, np, nb, B.tick_of(B.later(clock), warm), rsK, rsO, N, J, qk, topP, topB, idB, Cr.credit(l0, g0, qk, ew0), Cr.credit(l1, g1, qk, ew1), Nat.add(Sa, N), m0, n0P, Ws.dial(clock), p0P, w)) -> Next(tm, late, np, nb, clock, rsK, rsO, N, J, qk, topP, topB, idB, Sa, m0, ew0, ew1, g0, g1, n0P, p0P, G.close(G.Pour{[l0, l1], w}, B.later(clock), False{})):
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Bp.work_st(st), e) : Next(tm, late, np, nb, clock, rsK, rsO, N, J, qk, topP, topB, idB, Sa, m0, ew0, ew1, g0, g1, n0P, p0P, G.close(G.Pour{[l0, l1], _}, B.later(clock), False{}))
  looped(tm, late, np, nb, clock, warm, rsK, rsO, N, J, qk, topP, topB, idB, Sa, m0, ew0, ew1, g0, g1, n0P, p0P, l0, l1, ee0, ee1, f, st, em, inv)
