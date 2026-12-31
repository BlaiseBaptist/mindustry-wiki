import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainBeat.bend as Be
import ./ChainBits.bend as Lo
import ./ChainGlassOrder.bend as Co
import ./ChainGlassPlant.bend as Pl
import ./ChainGlassPot.bend as Wp
import ./ChainGlassSteps.bend as Cs
import ./ChainOut.bend as Ot
import ./ChainStore.bend as Ws
import ./ChainTime.bend as Ti
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The invariant of the update loop of the 4x2 of ChainGlassPlant.bend, and that every visit keeps it, whatever the
# neighbour orders (np, nb) and the timing (tm). Written by explore/chains2/gen/gen_loop.py.
#
# N: the work asked in a tick. J: the work of a step of P, qk: of an item. Sa: all the work asked so far.
# sP, sB: the steps of the craft that P and B are at, rP, rB: at least so many are left, cB: at most so many.
# nP: the steps that P has made, vP: those up to its last item, vB: those up to the item of B's last craft.
# kB: B's crafts. lagP, lagB: how far P is behind with its steps, and B with P's steps for the items that it used.
# g: see ChainGlassPot.bend. wP: P's steps in this tick. m0: metaglass sold before it. u0 to u7: visits to come.

def naps(L: On.Bt, D: On.Bt, O: On.Bt, x0: Nat, x1: Nat) -> Nat:
  Nat.add(Or.slept(Lo.nap(L)), Nat.add(Or.slept(Lo.nap(D)), Nat.add(Or.slept(Lo.nap(O)), Nat.add(Or.slept(x0), Or.slept(x1)))))

def Core(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat) -> Data:
  M.Both(Co.Ord(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O))), M.Both(Lo.In_b(L, rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, u5), M.Both(Lo.In_b(D, rsK, N, qk, 0n, ED, 0n, lagB, a, u6), M.Both(Be.Timed(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, sP, pP), M.Both({rP == Nat.sub(39n, sP) : Nat}, M.Both(Be.Timed(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, sB, pB), M.Both({rB == Nat.sub(28n, sB) : Nat}, M.Both({cB == Nat.sub(30n, sB) : Nat}, M.Both(Ws.Behind(Sa, J, nP, lagP), M.Both(Ws.Behind(Sa, J, vB, lagB), M.Both({nP == Nat.add(sP, vP) : Nat}, M.Both(T.Le(lagP, Nat.add(topP, Nat.mul(u0, N))), M.Both(T.Le(Nat.add(lagB, Nat.mul(cB, J)), Nat.add(topB, Nat.mul(u1, N))), M.Both(Lo.Cold(Lo.power(late, t), lagP, topP), M.Both(Lo.Cold(Lo.power(late, t), lagB, idB), M.Both(T.Le(kB, Nat.add(m0, Nat.add(sold, Lo.held(O)))), M.Both(Ti.Row(tm, vB, vP, Nat.add(y, e)), M.Both(T.Le(vB, Nat.mul(kB, Ti.most(tm))), M.Both(Wp.Pot(y, e, rB, u1, g), M.Both(Ot.Out(O, rsO, rB, u1, u7), M.Both({nP == Nat.add(wP, n0P) : Nat}, Ti.Did(u0, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()))))))))))))))))))))))

def Inv(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat) -> Data:
  M.Both(Core(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), Ws.Dial(B.fire_of(t), u0, gd, g))

type St is Data:
  St{q: Nat, y: Nat, pP: U32, tP: Nat, a: Nat, e: Nat, pB: U32, tB: Nat, L: On.Bt, D: On.Bt, O: On.Bt, x0: Nat, x1: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, sP: Nat, rP: Nat, sB: Nat, rB: Nat, cB: Nat, vB: Nat, kB: Nat, lagP: Nat, lagB: Nat, g: Nat, wP: Nat, nP: Nat, vP: Nat, u0: Nat, u1: Nat, u5: Nat, u6: Nat, u7: Nat}

def work_st(x: St) -> G.Work:
  match x:
    case St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}:
      Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)

def Inv_st(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, x: St) -> Data:
  match x:
    case St{+q, +y, +pP, +tP, +a, +e, +pB, +tB, +L, +D, +O, +x0, +x1, +done, +todo, +sold, +sP, +rP, +sB, +rB, +cB, +vB, +kB, +lagP, +lagB, +g, +wP, +nP, +vP, +u0, +u1, +u5, +u6, +u7}:
      Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)

# After a visit there is a state in short form again.
def Res(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({w == work_st(x) : G.Work}, Inv_st(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, x))>

def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o), +g1: T.Le(s2, s), +g2: T.Le(o2, o)) ->
    Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s2, o2):
  (h0, z0) = h
  (h1, z1) = z0
  (h5, z2) = z1
  (h6, z3) = z2
  (h7, z4) = z3
  (hp, z5) = z4
  (hr, hf) = z5
  (h0, (h1, (h5, (h6, (h7, (hp, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{8n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{8n}}, T.Claim{T.V{2n}, T.V{3n}}], [Tu.tally(done, Tu.Each{}), Tu.tally(todo, Tu.Each{}), s2, s], (hr, (g1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [Tu.tally(todo, Tu.Each{}), o2, f, o], (hf, (g2, Unit{})), {==}))))))))

def vis_2(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 2n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 2n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  (St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, 2n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, (Cs.still_2(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold),
    ((Co.ord_go(2n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def vis_3(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 3n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  (St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, 3n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, (Cs.still_3(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold),
    ((Co.ord_go(3n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def vis_4(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 4n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 4n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  (St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, 4n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, (Cs.still_4(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold),
    ((Co.ord_go(4n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def vis_10(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 10n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 10n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  (St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, 10n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, (Cs.still_10(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold),
    ((Co.ord_go(10n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def vis_8.at(cc: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 8n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +hg: {Nat.is_eq(Lo.tire(x0), 60n) == cc : Bool}) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 8n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match cc:
    case True{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, L, D, O, Lo.tire(x0), x1, done, M.swap(todo), sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, (Cs.sleep_x0(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, hg),
        ((Co.ord_nap(8n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), naps(L, D, O, Lo.tire(x0), x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{4n}}}}}}}, [T.Claim{T.V{3n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(Lo.tire(x0)), Or.slept(x1), Or.slept(x0)], (Lo.slept_most(Nat.is_eq(Lo.tire(x0), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))
    case False{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, L, D, O, Lo.tire(x0), x1, 8n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, (Cs.idle_x0(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, hg),
        ((ord_less(f, 8n <> done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), naps(L, D, O, Lo.tire(x0), x1), Or.slept(Lo.nap(O)), Co.ord_go(8n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{4n}}}}}}, [T.Claim{T.V{3n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(Lo.tire(x0)), Or.slept(x1), Or.slept(x0)], (Lo.ones_of(Nat.is_eq(Lo.tire(x0), 60n), False{}, hg, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def vis_8(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 8n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 8n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  vis_8.at(Nat.is_eq(Lo.tire(x0), 60n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, {==})

def vis_9.at(cc: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 9n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +hg: {Nat.is_eq(Lo.tire(x1), 60n) == cc : Bool}) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 9n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match cc:
    case True{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, Lo.tire(x1), done, M.swap(todo), sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, (Cs.sleep_x1(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, hg),
        ((Co.ord_nap(9n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), naps(L, D, O, x0, Lo.tire(x1)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}}, [T.Claim{T.V{4n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(Lo.tire(x1)), Or.slept(x1)], (Lo.slept_most(Nat.is_eq(Lo.tire(x1), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))
    case False{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, Lo.tire(x1), 9n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, (Cs.idle_x1(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, hg),
        ((ord_less(f, 9n <> done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), naps(L, D, O, x0, Lo.tire(x1)), Or.slept(Lo.nap(O)), Co.ord_go(9n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}, [T.Claim{T.V{4n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(Lo.tire(x1)), Or.slept(x1)], (Lo.ones_of(Nat.is_eq(Lo.tire(x1), 60n), False{}, hg, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def vis_9(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 9n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 9n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  vis_9.at(Nat.is_eq(Lo.tire(x1), 60n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, {==})

# ---- What the order says ----

def seat_0(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o)) -> Or.Seat(Tu.Of{0n}, done, todo, 1n, u0):
  (h0, z0) = h
  (h1, z1) = z0
  (h5, z2) = z1
  (h6, z3) = z2
  (h7, z4) = z3
  (hp, z5) = z4
  (hr, hf) = z5
  h0

def seat_1(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o)) -> Or.Seat(Tu.Of{1n}, done, todo, 1n, u1):
  (h0, z0) = h
  (h1, z1) = z0
  (h5, z2) = z1
  (h6, z3) = z2
  (h7, z4) = z3
  (hp, z5) = z4
  (hr, hf) = z5
  h1

def seat_5(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o)) -> Or.Seat(Tu.Of{5n}, done, todo, v5, u5):
  (h0, z0) = h
  (h1, z1) = z0
  (h5, z2) = z1
  (h6, z3) = z2
  (h7, z4) = z3
  (hp, z5) = z4
  (hr, hf) = z5
  h5

def seat_6(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o)) -> Or.Seat(Tu.Of{6n}, done, todo, v6, u6):
  (h0, z0) = h
  (h1, z1) = z0
  (h5, z2) = z1
  (h6, z3) = z2
  (h7, z4) = z3
  (hp, z5) = z4
  (hr, hf) = z5
  h6

def seat_7(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o)) -> Or.Seat(Tu.Of{7n}, done, todo, v7, u7):
  (h0, z0) = h
  (h1, z1) = z0
  (h5, z2) = z1
  (h6, z3) = z2
  (h7, z4) = z3
  (hp, z5) = z4
  (hr, hf) = z5
  h7

def ord_past(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o)) -> Or.Cnt(Tu.Past{11n}, done, todo, 0n):
  (h0, z0) = h
  (h1, z1) = z0
  (h5, z2) = z1
  (h6, z3) = z2
  (h7, z4) = z3
  (hp, rest) = z4
  (g1, g2) = hp
  g1

def ord_fuel(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o)) -> Or.Fuel(todo, o, f):
  (h0, z0) = h
  (h1, z1) = z0
  (h5, z2) = z1
  (h6, z3) = z2
  (h7, z4) = z3
  (hp, z5) = z4
  (hr, hf) = z5
  hf

def seat_of_0(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Or.Seat(Tu.Of{0n}, done, todo, Or.awake(0n), u0):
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
  seat_0(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo)

def seat_of_1(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Or.Seat(Tu.Of{1n}, done, todo, Or.awake(0n), u1):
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
  seat_1(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo)

def one_1(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> T.Le(u1, 1n):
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
  Lo.seat_most(Tu.Of{1n}, done, todo, 1n, u1, 1n, seat_1(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo), {==})

def behind_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> T.Le(lagP, Nat.add(topP, N)):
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
  Lo.late_most(u0, N, lagP, topP, vtP, Lo.seat_most(Tu.Of{0n}, done, todo, 1n, u0, 1n, seat_0(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo), {==}))

def less_far(+l: Nat, +x: Nat, +top: Nat, +u: Nat, +N: Nat, +h: T.Le(Nat.add(l, x), Nat.add(top, Nat.mul(u, N))), +u1: T.Le(u, 1n)) -> T.Le(l, Nat.add(top, N)):
  +m = {A.mul_le_mul_r(u, 1n, N, u1) : T.Le(Nat.mul(u, N), Nat.mul(1n, N))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.K{0n}}}], [l, top, N, x, Nat.mul(u, N)], (h, (m, Unit{})), {==})

def behind_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> T.Le(lagB, Nat.add(topB, N)):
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
  less_far(lagB, Nat.mul(cB, J), topB, u1, N, vtB, Lo.seat_most(Tu.Of{1n}, done, todo, 1n, u1, 1n, seat_1(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo), {==}))

# ---- The supply's belts ----

# ---- Block 5 ----

def dry_5.at(cc: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{Li.P0{}, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +hg: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u5 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, n}, D, O, x0, x1, done, todo, sold))):
  match cc:
    case True{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, On.Bt{Li.P0{}, M.one(), 1n+n}, D, O, x0, x1, done, M.swap(todo), sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, 0n, u6, u7}, (Cs.sleep_L(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), hg),
        ((Co.ord_nap(5n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, 0n, u6, u7, Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(On.Bt{Li.P0{}, low, n}, D, O, x0, x1), Or.slept(Lo.nap(O)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, o2, {==}, {==}, {==}, {==}, {==}, Lo.awake_off(n, 1n+n, o1, hg), {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{0n}, T.K{1n}}], [Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (In.in_nap(rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, 0n, low, n, 1n+n, fEL, (%o2 : In.In(rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, _, Li.P0{}, low, n); vL), iK, jK, le), (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))
    case False{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, On.Bt{Li.P0{}, M.one(), 1n+n}, D, O, x0, x1, 5n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, 0n, u6, u7}, (Cs.idle_L(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), hg),
        (((%Lo.awake_as(n, Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), False{}, o1, hg) : Co.Ord(f, 5n <> done, todo, u0, u1, 0n, u6, u7, _, Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, D, O, x0, x1), Or.slept(Lo.nap(O))); ord_less(f, 5n <> done, todo, u0, u1, 0n, u6, u7, Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(On.Bt{Li.P0{}, low, n}, D, O, x0, x1), Or.slept(Lo.nap(O)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, D, O, x0, x1), Or.slept(Lo.nap(O)), Co.ord_go(5n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, 0n, u6, u7, Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(On.Bt{Li.P0{}, low, n}, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, o2, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, hg, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O))))), (In.in_nap(rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, 0n, low, n, 1n+n, fEL, (%o2 : In.In(rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, _, Li.P0{}, low, n); vL), iK, jK, le), (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def dry_5.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{Li.P0{}, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u5 == 1n : Nat}), +l2: T.Le(n, 60n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, n}, D, O, x0, x1, done, todo, sold))):
  (+o1, +o2) = own
  dry_5.at(Nat.is_eq(1n+n, 60n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv, {==}, o1, o2, Lo.below(n, 60n, l2, o1))

def seat_of_5(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Or.Seat(Tu.Of{5n}, done, todo, Or.awake(Lo.nap(L)), u5):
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
  seat_5(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo)

def in_of_5(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Lo.In_b(L, rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, u5):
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
  vL

def dry_5(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{Li.P0{}, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, n}, D, O, x0, x1, done, todo, sold))):
  dry_5.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv,
    Or.seat_own(5n, done, todo, n, u5, seat_of_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{Li.P0{}, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), {==}),
    Lo.dry_le(rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, u5, low, n, in_of_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{Li.P0{}, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)))

def wet_5.end(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u5 == 1n : Nat}, +v: Li.Slid, +st2: Nat, +h: {G.roll(Li.load(3n, b), n, On.quick(), M.one(), Cs.parts(tm, late, np, nb), t, On.lane(5n, 2n, Game.North{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == G.Moved{Li.cell_of(3n, v), Pl.work(Pl.Mp{st2, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)} : G.Moved},
  +i2: In.In_s(v, rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, st2, 0n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold))):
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
  (St{st2, y, pP, tP, a, e, pB, tB, Lo.bt(v), D, O, x0, x1, 5n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, 0n, u6, u7}, (Cs.rolls_L(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, v, st2, a, sold, h),
    (((%Lo.awake_as(n, Lo.nap(Lo.bt(v)), False{}, o1, Lo.slid_nap(v)) : Co.Ord(f, 5n <> done, todo, u0, u1, 0n, u6, u7, _, Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(Lo.bt(v), D, O, x0, x1), Or.slept(Lo.nap(O))); ord_less(f, 5n <> done, todo, u0, u1, 0n, u6, u7, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(On.Bt{b, low, n}, D, O, x0, x1), Or.slept(Lo.nap(O)), naps(Lo.bt(v), D, O, x0, x1), Or.slept(Lo.nap(O)), Co.ord_go(5n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, 0n, u6, u7, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(On.Bt{b, low, n}, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, o2, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [Or.slept(Lo.nap(Lo.bt(v))), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{b, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(Lo.bt(v)), 60n), False{}, Lo.slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O))))), (Lo.slid_b(v, rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, st2, 0n, i2), (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def wet_5.at(c1: Bool, c2: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u5 == 1n : Nat}, +so: M.Yes(Li.some(b)), +ii: In.In(rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, 1n, b, low, n), +e1: {Li.at_end(b, On.quick()) == c1 : Bool}, +e2: {Nat.is_lt(q, 10n) == c2 : Bool}, +tt: T.Le(lagP, Nat.add(topP, N))) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold))):
  match c1 c2:
    case False{} c2:
      wet_5.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv, o1, o2, Li.stay(b, On.quick()), q, Li.roll_stay(b, 3n, n, On.quick(), Cs.parts(tm, late, np, nb), t, On.lane(5n, 2n, Game.North{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.quick()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(3n, Cs.parts(tm, late, np, nb), t, On.lane(5n, 2n, Game.North{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold))))); {==})),
        In.in_on(rsK, On.quick(), mK, okK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, 0n, b, low, n, fEL, ii, e1))
    case True{} False{}:
      wet_5.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv, o1, o2, Li.stay(b, On.quick()), q, Li.roll_stay(b, 3n, n, On.quick(), Cs.parts(tm, late, np, nb), t, On.lane(5n, 2n, Game.North{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold), so, (%Equal.sym(Maybe<&2, G.Work>, Li.offer(3n, Cs.parts(tm, late, np, nb), t, On.lane(5n, 2n, Game.North{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)), None{}, Pl.offer_L(False{}, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, late, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), B.permute(np, Cs.sides_p()), B.permute(nb, Cs.sides_b()), t, done, todo, sold, e2)) : M.Yes(Bool.not(Li.at_end(b, On.quick())) || Bool.not(Li.is_given(_))); Lo.or_right(Bool.not(Li.at_end(b, On.quick())), True{}, {==}))),
        In.in_held(rsK, On.quick(), mK, okK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, 0n, b, low, n, ii, so, Lo.not_ten(q, 10n, e2), topP, tt, f5L, f4L))
    case True{} True{}:
      wet_5.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv, o1, o2, Li.pass(b, On.quick()), 1n+q, Li.roll_pass(b, 3n, n, On.quick(), Cs.parts(tm, late, np, nb), t, On.lane(5n, 2n, Game.North{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold), Pl.work(Pl.Mp{1n+q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold), so, Lo.two_of(rsK, On.quick(), mK, True{}, okK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, 1n, b, low, n, ii), e1, Pl.offer_L(True{}, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, late, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), B.permute(np, Cs.sides_p()), B.permute(nb, Cs.sides_b()), t, done, todo, sold, e2)),
        In.in_pass(rsK, On.quick(), mK, okK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, 0n, b, low, n, fEL, ii, so, e1))

def wet_5.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u5 == 1n : Nat}), +so: M.Yes(Li.some(b)), +ii: In.In(rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, u5, b, low, n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold))):
  (+o1, +o2) = own
  wet_5.at(Li.at_end(b, On.quick()), Nat.is_lt(q, 10n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv, o1, o2, so, (%o2 : In.In(rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, _, b, low, n); ii), {==}, {==}, behind_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))

def wet_5(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +so: M.Yes(Li.some(b))) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold))):
  wet_5.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv,
    Or.seat_own(5n, done, todo, n, u5, seat_of_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), {==}), so, in_of_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, On.Bt{b, low, n}, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))

def vis_5(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 5n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match L:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P3{h0, h1, h2}, low, n, inv, {==})

# ---- Block 6 ----

def dry_6.at(cc: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{Li.P0{}, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +hg: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u6 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, n}, O, x0, x1, done, todo, sold))):
  match cc:
    case True{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, L, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x0, x1, done, M.swap(todo), sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, 0n, u7}, (Cs.sleep_D(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), hg),
        ((Co.ord_nap(6n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, 0n, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.awake(Lo.nap(O)), naps(L, On.Bt{Li.P0{}, low, n}, O, x0, x1), Or.slept(Lo.nap(O)), naps(L, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, o2, {==}, {==}, {==}, {==}, {==}, Lo.awake_off(n, 1n+n, o1, hg), {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{1n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vL, (In.in_nap(rsK, N, qk, 0n, ED, 0n, lagB, a, 0n, low, n, 1n+n, fED, (%o2 : In.In(rsK, N, qk, 0n, ED, 0n, lagB, a, _, Li.P0{}, low, n); vD), iK, jK, le), (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))
    case False{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, L, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x0, x1, 6n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, 0n, u7}, (Cs.idle_D(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), hg),
        (((%Lo.awake_as(n, Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), False{}, o1, hg) : Co.Ord(f, 6n <> done, todo, u0, u1, u5, 0n, u7, Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(O)), naps(L, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x0, x1), Or.slept(Lo.nap(O))); ord_less(f, 6n <> done, todo, u0, u1, u5, 0n, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(O)), naps(L, On.Bt{Li.P0{}, low, n}, O, x0, x1), Or.slept(Lo.nap(O)), naps(L, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x0, x1), Or.slept(Lo.nap(O)), Co.ord_go(6n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, 0n, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(O)), naps(L, On.Bt{Li.P0{}, low, n}, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, o2, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, hg, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O))))), (vL, (In.in_nap(rsK, N, qk, 0n, ED, 0n, lagB, a, 0n, low, n, 1n+n, fED, (%o2 : In.In(rsK, N, qk, 0n, ED, 0n, lagB, a, _, Li.P0{}, low, n); vD), iK, jK, le), (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def dry_6.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{Li.P0{}, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u6 == 1n : Nat}), +l2: T.Le(n, 60n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, n}, O, x0, x1, done, todo, sold))):
  (+o1, +o2) = own
  dry_6.at(Nat.is_eq(1n+n, 60n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv, {==}, o1, o2, Lo.below(n, 60n, l2, o1))

def seat_of_6(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Or.Seat(Tu.Of{6n}, done, todo, Or.awake(Lo.nap(D)), u6):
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
  seat_6(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo)

def in_of_6(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Lo.In_b(D, rsK, N, qk, 0n, ED, 0n, lagB, a, u6):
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
  vD

def dry_6(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{Li.P0{}, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, n}, O, x0, x1, done, todo, sold))):
  dry_6.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv,
    Or.seat_own(6n, done, todo, n, u6, seat_of_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{Li.P0{}, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), {==}),
    Lo.dry_le(rsK, N, qk, 0n, ED, 0n, lagB, a, u6, low, n, in_of_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{Li.P0{}, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)))

def wet_6.end(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u6 == 1n : Nat}, +v: Li.Slid, +st2: Nat, +h: {G.roll(Li.load(0n, b), n, On.quick(), M.one(), Cs.parts(tm, late, np, nb), t, On.lane(6n, 3n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == G.Moved{Li.cell_of(0n, v), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{st2, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)} : G.Moved},
  +i2: In.In_s(v, rsK, N, qk, 0n, ED, 0n, lagB, st2, 0n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold))):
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
  (St{q, y, pP, tP, st2, e, pB, tB, L, Lo.bt(v), O, x0, x1, 6n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, 0n, u7}, (Cs.rolls_D(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, v, q, st2, sold, h),
    (((%Lo.awake_as(n, Lo.nap(Lo.bt(v)), False{}, o1, Lo.slid_nap(v)) : Co.Ord(f, 6n <> done, todo, u0, u1, u5, 0n, u7, Or.awake(Lo.nap(L)), _, Or.awake(Lo.nap(O)), naps(L, Lo.bt(v), O, x0, x1), Or.slept(Lo.nap(O))); ord_less(f, 6n <> done, todo, u0, u1, u5, 0n, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), naps(L, On.Bt{b, low, n}, O, x0, x1), Or.slept(Lo.nap(O)), naps(L, Lo.bt(v), O, x0, x1), Or.slept(Lo.nap(O)), Co.ord_go(6n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, 0n, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), naps(L, On.Bt{b, low, n}, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, o2, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(Lo.bt(v))), Or.slept(Lo.nap(O)), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{b, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(Lo.bt(v)), 60n), False{}, Lo.slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O))))), (vL, (Lo.slid_b(v, rsK, N, qk, 0n, ED, 0n, lagB, st2, 0n, i2), (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, vdP))))))))))))))))))))), vg)))

def wet_6.at(c1: Bool, c2: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u6 == 1n : Nat}, +so: M.Yes(Li.some(b)), +ii: In.In(rsK, N, qk, 0n, ED, 0n, lagB, a, 1n, b, low, n), +e1: {Li.at_end(b, On.quick()) == c1 : Bool}, +e2: {Nat.is_lt(a, 10n) == c2 : Bool}, +tt: T.Le(lagB, Nat.add(topB, N))) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold))):
  match c1 c2:
    case False{} c2:
      wet_6.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv, o1, o2, Li.stay(b, On.quick()), a, Li.roll_stay(b, 0n, n, On.quick(), Cs.parts(tm, late, np, nb), t, On.lane(6n, 3n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.quick()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(0n, Cs.parts(tm, late, np, nb), t, On.lane(6n, 3n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold))))); {==})),
        In.in_on(rsK, On.quick(), mK, okK, N, qk, 0n, ED, 0n, lagB, a, 0n, b, low, n, fED, ii, e1))
    case True{} False{}:
      wet_6.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv, o1, o2, Li.stay(b, On.quick()), a, Li.roll_stay(b, 0n, n, On.quick(), Cs.parts(tm, late, np, nb), t, On.lane(6n, 3n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold), so, (%Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, Cs.parts(tm, late, np, nb), t, On.lane(6n, 3n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)), None{}, Pl.offer_D(False{}, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, late, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), B.permute(np, Cs.sides_p()), B.permute(nb, Cs.sides_b()), t, done, todo, sold, e2)) : M.Yes(Bool.not(Li.at_end(b, On.quick())) || Bool.not(Li.is_given(_))); Lo.or_right(Bool.not(Li.at_end(b, On.quick())), True{}, {==}))),
        In.in_held(rsK, On.quick(), mK, okK, N, qk, 0n, ED, 0n, lagB, a, 0n, b, low, n, ii, so, Lo.not_ten(a, 10n, e2), topB, tt, f5D, f4D))
    case True{} True{}:
      wet_6.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv, o1, o2, Li.pass(b, On.quick()), 1n+a, Li.roll_pass(b, 0n, n, On.quick(), Cs.parts(tm, late, np, nb), t, On.lane(6n, 3n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{1n+a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold), so, Lo.two_of(rsK, On.quick(), mK, True{}, okK, N, qk, 0n, ED, 0n, lagB, a, 1n, b, low, n, ii), e1, Pl.offer_D(True{}, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, late, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), B.permute(np, Cs.sides_p()), B.permute(nb, Cs.sides_b()), t, done, todo, sold, e2)),
        In.in_pass(rsK, On.quick(), mK, okK, N, qk, 0n, ED, 0n, lagB, a, 0n, b, low, n, fED, ii, so, e1))

def wet_6.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u6 == 1n : Nat}), +so: M.Yes(Li.some(b)), +ii: In.In(rsK, N, qk, 0n, ED, 0n, lagB, a, u6, b, low, n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold))):
  (+o1, +o2) = own
  wet_6.at(Li.at_end(b, On.quick()), Nat.is_lt(a, 10n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv, o1, o2, so, (%o2 : In.In(rsK, N, qk, 0n, ED, 0n, lagB, a, _, b, low, n); ii), {==}, {==}, behind_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))

def wet_6(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +so: M.Yes(Li.some(b))) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold))):
  wet_6.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, b, low, n, inv,
    Or.seat_own(6n, done, todo, n, u6, seat_of_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), {==}), so, in_of_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, On.Bt{b, low, n}, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))

def vis_6(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 6n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match D:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P3{h0, h1, h2}, low, n, inv, {==})

# ---- The outlet belt ----

def sold_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> T.Le(kB, Nat.add(m0, Nat.add(sold, Lo.held(O)))):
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
  vc

def dry_7.at(cc: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +hg: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u7 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, todo, sold))):
  match cc:
    case True{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, M.one(), 1n+n}, x0, x1, done, M.swap(todo), sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, 0n}, (Cs.sleep_O(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), hg),
        ((Co.ord_nap(7n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, 0n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), naps(L, D, On.Bt{Li.P0{}, low, n}, x0, x1), Or.slept(n), naps(L, D, On.Bt{Li.P0{}, M.one(), 1n+n}, x0, x1), Or.slept(1n+n), vo, {==}, {==}, {==}, {==}, o2, {==}, {==}, {==}, {==}, {==}, Lo.awake_off(n, 1n+n, o1, hg), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{2n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_trans(Or.slept(1n+n), 1n, 1n+Or.slept(n), Lo.slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le(Or.slept(n)))), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (({==}, le), (vnP, vdP))))))))))))))))))))), vg)))
    case False{}:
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
      (St{q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, M.one(), 1n+n}, x0, x1, 7n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, 0n}, (Cs.idle_O(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), hg),
        (((%Lo.awake_as(n, Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), False{}, o1, hg) : Co.Ord(f, 7n <> done, todo, u0, u1, u5, u6, 0n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), _, naps(L, D, On.Bt{Li.P0{}, M.one(), 1n+n}, x0, x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}))); ord_less(f, 7n <> done, todo, u0, u1, u5, u6, 0n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), naps(L, D, On.Bt{Li.P0{}, low, n}, x0, x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n})), naps(L, D, On.Bt{Li.P0{}, M.one(), 1n+n}, x0, x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Co.ord_go(7n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, 0n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), naps(L, D, On.Bt{Li.P0{}, low, n}, x0, x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n})), vo, {==}, {==}, {==}, {==}, o2, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{2n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, hg, 0n, {==}), Unit{}), {==}), A.le_trans(Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), 0n, Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n})), Lo.ones_of(Nat.is_eq(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, hg, 0n, {==}), A.zero_le(Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n})))))), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (({==}, le), (vnP, vdP))))))))))))))))))))), vg)))

def dry_7.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u7 == 1n : Nat}), +le: M.Both({low == M.one() : U32}, T.Le(n, 60n))) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, todo, sold))):
  (+o1, +o2) = own
  (l1, +l2) = le
  dry_7.at(Nat.is_eq(1n+n, 60n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv, {==}, o1, o2, Lo.below(n, 60n, l2, o1))

def seat_of_7(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Or.Seat(Tu.Of{7n}, done, todo, Or.awake(Lo.nap(O)), u7):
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
  seat_7(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo)

def out_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Ot.Out(O, rsO, rB, u1, u7):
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
  vu

def dry_7(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, todo, sold))):
  dry_7.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv,
    Or.seat_own(7n, done, todo, n, u7, seat_of_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), {==}),
    out_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))

def wet_7.end(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{b, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u7 == 1n : Nat}, +v: Li.Slid, +sold2: Nat, +h: {G.roll(Li.load(1n, b), n, On.slow(), M.one(), Cs.parts(tm, late, np, nb), t, On.lane(7n, 10n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{b, low, n}, x0, x1, done, todo, sold)) == G.Moved{Li.cell_of(1n, v), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{b, low, n}, x0, x1, done, todo, sold2)} : G.Moved},
  +ou: Ot.Out(Lo.bt(v), rsO, rB, u1, 0n), +sc: T.Le(kB, Nat.add(m0, Nat.add(sold2, Lo.held(Lo.bt(v)))))) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{b, low, n}, x0, x1, done, todo, sold))):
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
  (St{q, y, pP, tP, a, e, pB, tB, L, D, Lo.bt(v), x0, x1, 7n <> done, todo, sold2, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, 0n}, (Cs.rolls_O(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, b, low, n, v, q, a, sold2, h),
    (((%Lo.awake_as(n, Lo.nap(Lo.bt(v)), False{}, o1, Lo.slid_nap(v)) : Co.Ord(f, 7n <> done, todo, u0, u1, u5, u6, 0n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), _, naps(L, D, Lo.bt(v), x0, x1), Or.slept(Lo.nap(Lo.bt(v)))); ord_less(f, 7n <> done, todo, u0, u1, u5, u6, 0n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(On.Bt{b, low, n})), naps(L, D, On.Bt{b, low, n}, x0, x1), Or.slept(Lo.nap(On.Bt{b, low, n})), naps(L, D, Lo.bt(v), x0, x1), Or.slept(Lo.nap(Lo.bt(v))), Co.ord_go(7n, f, done, todo, u0, u1, u5, u6, u7, u0, u1, u5, u6, 0n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(On.Bt{b, low, n})), naps(L, D, On.Bt{b, low, n}, x0, x1), Or.slept(Lo.nap(On.Bt{b, low, n})), vo, {==}, {==}, {==}, {==}, o2, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{2n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(Lo.nap(Lo.bt(v))), Or.slept(x0), Or.slept(x1), Or.slept(Lo.nap(On.Bt{b, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(Lo.bt(v)), 60n), False{}, Lo.slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_trans(Or.slept(Lo.nap(Lo.bt(v))), 0n, Or.slept(Lo.nap(On.Bt{b, low, n})), Lo.ones_of(Nat.is_eq(Lo.nap(Lo.bt(v)), 60n), False{}, Lo.slid_nap(v), 0n, {==}), A.zero_le(Or.slept(Lo.nap(On.Bt{b, low, n})))))), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (sc, (vk, (vq, (vp, (ou, (vnP, vdP))))))))))))))))))))), vg)))

def wet_7.at(c1: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +h0: U32, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u7 == 1n : Nat}, +e1: {Li.at_end(Li.P1{h0}, On.slow()) == c1 : Bool}, +v: Nat, +k: Ta.K(rsO, Li.P1{h0}, low, v), +hv: T.Le(Nat.add(v, u1), Nat.add(1n+rB, 1n))) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, todo, sold))):
  match c1:
    case False{}:
      wet_7.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P1{h0}, low, n, inv, o1, o2, Li.stay(Li.P1{h0}, On.slow()), sold, Li.roll_stay(Li.P1{h0}, 1n, n, On.slow(), Cs.parts(tm, late, np, nb), t, On.lane(7n, 10n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, todo, sold), {==}, (%Equal.sym(Bool, Li.at_end(Li.P1{h0}, On.slow()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(1n, Cs.parts(tm, late, np, nb), t, On.lane(7n, 10n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, todo, sold))))); {==})),
        Lo.out_slid(Li.stay(Li.P1{h0}, On.slow()), rsO, 1n+rB, u1, 0n, Nat.sub(v, 1n), Ta.k_on(rsO, On.slow(), mO, False{}, okO, Li.P1{h0}, low, v, k, e1), In.clear_stay(Li.P1{h0}, On.slow()), Lo.one_less(v, u1, 1n+rB, Ta.k_shut(rsO, On.slow(), mO, False{}, okO, Li.P1{h0}, low, v, k, Lo.waits(Li.P1{h0}, low, {==})), hv)),
        sold_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))
    case True{}:
      wet_7.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P1{h0}, low, n, inv, o1, o2, Li.pass(Li.P1{h0}, On.slow()), 1n+sold, Li.roll_pass(Li.P1{h0}, 1n, n, On.slow(), Cs.parts(tm, late, np, nb), t, On.lane(7n, 10n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, todo, sold), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, todo, 1n+sold), {==}, Ta.k_two(rsO, On.slow(), mO, False{}, okO, Li.P1{h0}, low, v, k), e1, {==}),
        Lo.out_slid(Li.pass(Li.P1{h0}, On.slow()), rsO, 1n+rB, u1, 0n, Nat.sub(v, 1n), Ta.k_pass(rsO, On.slow(), mO, False{}, okO, Li.P1{h0}, low, v, k, e1), In.clear_pass(Li.P1{h0}, On.slow()), Lo.one_less(v, u1, 1n+rB, Ta.k_shut(rsO, On.slow(), mO, False{}, okO, Li.P1{h0}, low, v, k, Lo.waits(Li.P1{h0}, low, {==})), hv)),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{1n}}}}], [kB, m0, sold], (sold_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), Unit{}), {==}))

def wet_7.go2(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +h0: U32, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u7 == 1n : Nat}, sg: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, Li.P1{h0}, low, v), T.Le(Nat.add(v, u1), Nat.add(1n+rB, u7)))>) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, todo, sold))):
  (+v, kg) = sg
  (k, hv) = kg
  wet_7.at(Li.at_end(Li.P1{h0}, On.slow()), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, h0, low, n, inv, o1, o2, {==}, v, k, (%o2 : T.Le(Nat.add(v, u1), Nat.add(1n+rB, _)); hv))

def wet_7.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +h0: U32, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u7 == 1n : Nat}), op: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, Li.P1{h0}, low, v), T.Le(Nat.add(v, u1), Nat.add(1n+rB, u7)))>)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, todo, sold))):
  (o1, o2) = own
  (z0, sg) = op
  wet_7.go2(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, h0, low, n, inv, o1, o2, sg)

def wet_7(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +h0: U32, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, todo, sold))):
  wet_7.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, h0, low, n, inv, Or.seat_own(7n, done, todo, n, u7, seat_of_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), {==}), out_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))

# It holds two: the first leaves.
def pair_7(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P2{526133664, 0}, 526133664, 0n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u7 == 1n : Nat}, +o3: {u1 == 0n : Nat}, +o4: T.Le(28n, rB)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P2{526133664, 0}, 526133664, 0n}, x0, x1, done, todo, sold))):
  wet_7.end(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P2{526133664, 0}, 526133664, 0n, inv, {==}, o2, Li.pass(Li.P2{526133664, 0}, On.slow()), 1n+sold,
    Li.roll_pass(Li.P2{526133664, 0}, 1n, 0n, On.slow(), Cs.parts(tm, late, np, nb), t, On.lane(7n, 10n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P2{526133664, 0}, 526133664, 0n}, x0, x1, done, todo, sold), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P2{526133664, 0}, 526133664, 0n}, x0, x1, done, todo, 1n+sold), {==}, {==}, {==}, {==}),
    (%Equal.sym(Nat, u1, 0n, o3) : Ot.Out(Lo.bt(Li.pass(Li.P2{526133664, 0}, On.slow())), rsO, rB, _, 0n); Ot.pair_goes(rsO, mO, okO, iO, jO, rB, A.le_trans(mO, 29n, 1n+rB, fO, T.lin(T.Claim{T.K{29n}, T.Plus{T.K{1n}, T.V{0n}}}, [T.Claim{T.K{28n}, T.V{0n}}], [rB], (o4, Unit{}), {==})))),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{2n}}}}], [kB, m0, sold], (sold_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P2{526133664, 0}, 526133664, 0n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), Unit{}), {==}))

def pair_7.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +h0: U32, +h1: U32, +low: U32, +n: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P2{h0, h1}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), op: M.Both({On.Bt{Li.P2{h0, h1}, low, n} == Ot.pair() : On.Bt}, M.Both({u7 == 1n : Nat}, M.Both({u1 == 0n : Nat}, T.Le(28n, rB))))) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P2{h0, h1}, low, n}, x0, x1, done, todo, sold))):
  (+eq, r1) = op
  (o2, r2) = r1
  (o3, o4) = r2
  %Equal.sym(On.Bt, On.Bt{Li.P2{h0, h1}, low, n}, On.Bt{Li.P2{526133664, 0}, 526133664, 0n}, eq) : Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, _, x0, x1, done, todo, sold)))
  pair_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, (%eq : Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, _, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7); inv), o2, o3, o4)

def vis_7(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match O:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, h0, low, n, inv)
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      pair_7.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, h0, h1, low, n, inv, out_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P2{h0, h1}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      Empty.absurd(Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P3{h0, h1, h2}, low, n}, x0, x1, done, todo, sold))), out_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P3{h0, h1, h2}, low, n}, x0, x1, done, 7n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))
