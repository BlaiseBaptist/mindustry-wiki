import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainBeat.bend as Be
import ./ChainBits.bend as Lo
import ./ChainGlassLoop.bend as Bp
import ./ChainGlassOrder.bend as Co
import ./ChainGlassPlant.bend as Pl
import ./ChainGlassPot.bend as Wp
import ./ChainGlassSteps.bend as Cs
import ./ChainOut.bend as Ot
import ./ChainStore.bend as Ws
import ./ChainTime.bend as Ti
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The visits of P and B of the 4x2 of ChainGlassPlant.bend keep the invariant of ChainGlassLoop.bend, and with them
# the whole update loop. Written by explore/chains2/gen/gen_mix.py.

def clock_P() -> M.Yes(Be.clock_ok(Rs.pulverizer_in_metaglass_from_scrap(), 0n, 1n)):
  {==}

def clock_B() -> M.Yes(Be.clock_ok(Rs.kiln_in_metaglass_from_scrap(), 1n, 0n)):
  {==}

def cold_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Lo.Cold(Lo.power(late, t), lagP, topP):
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
  vhP

def cold_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Lo.Cold(Lo.power(late, t), lagB, idB):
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
  vhB

def did_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Ti.Did(u0, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()):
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
  vdP

def time_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Be.Timed(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, sP, pP):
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
  vcP

def time_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Be.Timed(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, sB, pB):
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
  vcB

def left_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> {rP == Nat.sub(39n, sP) : Nat}:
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
  vrP

def left_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> {rB == Nat.sub(28n, sB) : Nat}:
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
  vrB

def more_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> {cB == Nat.sub(30n, sB) : Nat}:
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
  vmB

def at_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Ws.Behind(Sa, J, nP, lagP):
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
  veP

def at_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Ws.Behind(Sa, J, vB, lagB):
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
  veB

def sums_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> {nP == Nat.add(sP, vP) : Nat}:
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
  vss

def row_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Ti.Row(tm, vB, vP, Nat.add(y, e)):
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
  vk

def pot_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Wp.Pot(y, e, rB, u1, g):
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
  vp

def dial_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> T.Le(g, gd):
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
  A.le_trans(g, gd, gd, Ws.dial_most(B.fire_of(t), u0, gd, g, vg), A.le_refl(gd))

# ---- What each says about the other ----

# P is full: then its last item is 400 steps newer than the one that B used last, so P isn't far behind.
def full_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +fy: {Nat.is_lt(y, 10n) == False{} : Bool}) -> T.Le(lagP, topP):
  +bb = {Bp.behind_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv) : T.Le(lagB, Nat.add(topB, N))}
  +ss = {A.le_of_eq(Nat.add(sP, vP), nP, Equal.sym(Nat, nP, Nat.add(sP, vP), sums_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))) : T.Le(Nat.add(sP, vP), nP)}
  +ll = {Ti.row_long(Nat.add(y, e), tm, vB, vP, row_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)) : T.Le(Nat.add(Nat.mul(Nat.add(y, e), 40n), vB), vP)}
  +mm = {A.mul_le_mul_r(10n, Nat.add(y, e), 40n, T.lin(T.Claim{T.K{10n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{10n}, T.V{0n}}], [y, e], (Lo.not_ten(y, 10n, fy), Unit{}), {==})) : T.Le(400n, Nat.mul(Nat.add(y, e), 40n))}
  Ws.behind_less(Sa, J, nP, lagP, vB, lagB, 400n, topP, topB, N, at_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), at_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), bb,
    T.lin(T.Claim{T.Plus{T.K{400n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{3n}}, T.Claim{T.K{400n}, T.V{4n}}], [vB, nP, sP, vP, Nat.mul(Nat.add(y, e), 40n)], (ss, (ll, (mm, Unit{}))), {==}), fF)

# B has no sand: then none waits in P, and P is at most 40 steps past the item that B used last.
def lack_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +gl: T.Le(g, 5n), +fe: {Nat.is_le(1n, e) == False{} : Bool}) -> T.Le(lagB, idB):
  +bb = {Bp.behind_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv) : T.Le(lagP, Nat.add(topP, N))}
  +r9 = {Ti.left_most(28n, sB, rB, left_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)) : T.Le(rB, 28n)}
  +e0 = {Lo.few(0n, e, fe) : T.Le(e, 0n)}
  +y0 = {Wp.pot_none(y, e, rB, u1, g, pot_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), gl, r9, e0) : T.Le(y, 0n)}
  +vv = {A.le_of_eq(vP, vB, Equal.sym(Nat, vB, vP, Ti.row_none(Nat.add(y, e), tm, vB, vP, row_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [y, e], (y0, (e0, Unit{})), {==})))) : T.Le(vP, vB)}
  +ss = {A.le_of_eq(nP, Nat.add(sP, vP), sums_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)) : T.Le(nP, Nat.add(sP, vP))}
  +tt = {Ti.timed_most(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, sP, pP, time_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)) : T.Le(1n+sP, 41n)}
  Ws.behind_by(Sa, J, vB, lagB, nP, lagP, 40n, idB, topP, N, at_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), at_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), bb,
    T.lin(T.Claim{T.V{0n}, T.Plus{T.K{40n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.K{41n}}], [nP, vB, sP, vP], (ss, (vv, (tt, Unit{}))), {==}), fL)

# ---- P's dump, whatever its craft gave ----

def give_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +q2: Nat, +j0: Nat, +p2: U32, +t2: Nat, +e2: Nat, h: {G.cook(Cs.ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), Cs.parts(tm, late, np, nb), t, 0n, B.permute(np, Cs.sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+j0, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e2, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}, cor: Bp.Core(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q2, 1n+j0, p2, t2, a, e2, pB, tB, L, D, O, x0, x1, 0n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, 0n, u1, u5, u6, u7), +gl: T.Le(g, gd), +ef: {B.fire_of(t) == True{} : Bool},
  gv: Sigma<&2, &2, Nat, k => {G.dump(B.fire_of(t), Cs.parts(tm, late, np, nb), t, 0n, B.permute(np, Cs.sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+j0, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e2, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, j0, p2, 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e2, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}>) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  (+i, hd) = gv
  (Bp.St{q2, j0, p2, 1n+i, a, 1n+e2, pB, tB, L, D, O, x0, x1, 0n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, 0n, wP, nP, vP, 0n, u1, u5, u6, u7}, (Cs.visit_p(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, 1n+j0, p2, t2, e2, j0, 1n+i, 1n+e2, h, hd),
    ((vo, (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (Ti.row_give(tm, vB, vP, j0, e2, vk), (vq, (Wp.pot_drop(j0, e2, rB, u1, g, vp, A.le_trans(g, gd, 5n, gl, fg)), (vu, (vnP, vdP))))))))))))))))))))), (%Equal.sym(Bool, B.fire_of(t), True{}, ef) : Ws.Dial(_, 0n, gd, 0n); {==}))))

def fin_P(fo: Bool, y2: Nat, ro: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +q2: Nat, +p2: U32, +t2: Nat, +e2: Nat, h: {G.cook(Cs.ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), Cs.parts(tm, late, np, nb), t, 0n, B.permute(np, Cs.sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e2, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}, cor: Bp.Core(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q2, y2, p2, t2, a, e2, pB, tB, L, D, O, x0, x1, 0n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, 0n, u1, u5, u6, u7), +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +ef: {B.fire_of(t) == fo : Bool}, +er: {Nat.is_lt(e2, 10n) == ro : Bool}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match fo y2 ro:
    case False{} +y2 +ro:
      (Bp.St{q2, y2, p2, t2, a, e2, pB, tB, L, D, O, x0, x1, 0n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, 0n, u1, u5, u6, u7}, (Cs.visit_p(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, y2, p2, t2, e2, y2, t2, e2, h, Cs.dump_calm(tm, late, np, nb, t, q, y, pP, tP, a, e2, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, y2, p2, t2, ef)), (cor, (%Equal.sym(Bool, B.fire_of(t), False{}, ef) : Ws.Dial(_, 0n, gd, g); gl))))
    case True{} 0n +ro:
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
      (Bp.St{q2, 0n, p2, t2, a, e2, pB, tB, L, D, O, x0, x1, 0n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, 0n, wP, nP, vP, 0n, u1, u5, u6, u7}, (Cs.visit_p(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, 0n, p2, t2, e2, 0n, t2, e2, h, Cs.dump_empty(tm, late, np, nb, t, q, y, pP, tP, a, e2, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, 0n, p2, t2)), ((vo, (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (Unit{}, (vu, (vnP, vdP))))))))))))))))))))), (%Equal.sym(Bool, B.fire_of(t), True{}, ef) : Ws.Dial(_, 0n, gd, 0n); {==}))))
    case True{} 1n++j0 True{}:
      give_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u1, u5, u6, u7, q2, j0, p2, t2, e2, h, cor, gl, ef, Cs.dump_gives(tm, late, np, nb, t, q, y, pP, tP, a, e2, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, j0, p2, t2, ef, er))
    case True{} 1n++j0 False{}:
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
      (Bp.St{q2, 1n+j0, p2, t2, a, e2, pB, tB, L, D, O, x0, x1, 0n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, 0n, wP, nP, vP, 0n, u1, u5, u6, u7}, (Cs.visit_p(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, 1n+j0, p2, t2, e2, 1n+j0, t2, e2, h, Cs.dump_keeps(tm, late, np, nb, t, q, y, pP, tP, a, e2, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, j0, p2, t2, ef, er)), ((vo, (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (vtB, (vhP, (vhB, (vc, (vk, (vq, (Wp.pot_full(1n+j0, e2, rB, u1, 0n, Lo.not_ten(e2, 10n, er), g1), (vu, (vnP, vdP))))))))))))))))))))), (%Equal.sym(Bool, B.fire_of(t), True{}, ef) : Ws.Dial(_, 0n, gd, 0n); {==}))))

# ---- P's craft ----

# It stands still in this tick.
def idle_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u0 == 1n : Nat}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +rd: {Cs.ready_p(late, t, y, q) == False{} : Bool}, +lw: T.Le(lagP, topP)) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  fin_P(B.fire_of(t), y, Nat.is_lt(e, 10n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u1, u5, u6, u7, q, pP, tP, e, Cs.cook_rest(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, rd), (Co.ord_go(0n, f, done, todo, u0, u1, u5, u6, u7, 0n, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, o2, {==}, {==}, {==}, {==}, {==}), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (Lo.flat(u0, N, lagP, topP, lw), (vtB, (vhP, (vhB, (vc, (vk, (vq, (vp, (vu, (vnP, Ti.did_none(wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap(), (%o2 : Ti.Did(_, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()); vdP))))))))))))))))))))))), gl, g1, {==}, {==})

# It works and the craft goes on.
def step_P(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u0 == 1n : Nat}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +rd: {Cs.ready_p(late, t, y, q) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())) == True{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +tt: T.Le(lagP, Nat.add(topP, N)), +dd: Ti.Did(1n, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()), gs: Ti.Step(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, 1n+sP, pP, Ti.on(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP))) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  (gt, gm) = gs
  fin_P(B.fire_of(t), y, Nat.is_lt(e, 10n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, 1n+sP, A.pred(rP), sB, rB, cB, vB, kB, Nat.sub(lagP, J), lagB, g, 1n, 1n+nP, vP, u1, u5, u6, u7, q, Ti.on(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), tP, e, Cs.cook_on(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, rd, el), (Co.ord_go(0n, f, done, todo, u0, u1, u5, u6, u7, 0n, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, o2, {==}, {==}, {==}, {==}, {==}), (Lo.works_b(L, rsK, N, qk, 0n, EL, Nat.mul(A.pred(rP), J), lagP, q, u5, J, Nat.mul(rP, J), q, vL, Lo.step_on(rP, q, qk, J)), (vD, (gt, (Ti.left_on(39n, sP, rP, vrP), (vcB, (vrB, (vmB, (Ws.behind_on(Sa, J, nP, lagP, veP), (veB, (Equal.cong(Nat, Nat, x => 1n+x, nP, Nat.add(sP, vP), vss), (Lo.flat(u0, N, Nat.sub(lagP, J), topP, Lo.less_top(lagP, J, N, topP, tt, fD)), (vtB, ((%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, Nat.sub(lagP, J), topP); Unit{}), (vhB, (vc, (vk, (vq, (vp, (vu, (Ti.count_on(wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap(), nP, n0P, dd, vnP), Ti.did_step(wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap(), Ti.on(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), dd, gm)))))))))))))))))))))), gl, g1, {==}, {==})

# The craft ends and B takes the sand.
def over_P.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, 0n, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u0 == 1n : Nat}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +ep: {Lo.power(late, t) == True{} : Bool}, +tt: T.Le(lagP, Nat.add(topP, N)), +dd: Ti.Did(1n, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()), +hq: T.Le(1n, q), gs: Ti.Step(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, 0n, pP, Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP)), +h40: T.Le(40n, 1n+sP),
  ck: Sigma<&2, &2, Nat, k => {G.cook(Cs.ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), Cs.parts(tm, late, np, nb), t, 0n, B.permute(np, Cs.sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), y, Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}>) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  (gt, gm) = gs
  (+i, h) = ck
  fin_P(B.fire_of(t), y, Nat.is_lt(1n+e, 10n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, 0n, 39n, sB, rB, cB, vB, kB, Nat.sub(lagP, J), lagB, g, 1n, 1n+nP, 1n+nP, u1, u5, u6, u7, Nat.sub(q, 1n), Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), 1n+i, 1n+e, h, (Co.ord_go(0n, f, done, todo, u0, u1, u5, u6, u7, 0n, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, o2, {==}, {==}, {==}, {==}, {==}), (Lo.works_b(L, rsK, N, qk, 0n, EL, Nat.mul(39n, J), lagP, Nat.sub(q, 1n), u5, J, Nat.mul(0n, J), q, vL, Ti.pay_steps(q, qk, J, hq, fq)), (vD, (gt, ({==}, (vcB, (vrB, (vmB, (Ws.behind_on(Sa, J, nP, lagP, veP), (veB, ({==}, (Lo.flat(u0, N, Nat.sub(lagP, J), topP, Lo.less_top(lagP, J, N, topP, tt, fD)), (vtB, ((%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, Nat.sub(lagP, J), topP); Unit{}), (vhB, (vc, (Ti.row_give(tm, vB, 1n+nP, y, e, Ti.row_end(tm, Nat.add(y, e), vB, vP, sP, nP, pP, vss, h40, vcP, vk)), (vq, (Wp.pot_more(y, e, rB, u1, g, vp), (vu, (Ti.count_on(wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap(), nP, n0P, dd, vnP), Ti.did_step(wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap(), Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), dd, gm)))))))))))))))))))))), gl, g1, {==}, {==})

# The craft ends and B is full.
def over_P.keep(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, 0n, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u0 == 1n : Nat}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +rd: {Cs.ready_p(late, t, y, q) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())) == False{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +tt: T.Le(lagP, Nat.add(topP, N)), +dd: Ti.Did(1n, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()), +hq: T.Le(1n, q), gs: Ti.Step(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, 0n, pP, Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP)), +h40: T.Le(40n, 1n+sP), +er: {Nat.is_lt(e, 10n) == False{} : Bool}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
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
  (gt, gm) = gs
  fin_P(B.fire_of(t), 1n+y, Nat.is_lt(e, 10n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, 0n, 39n, sB, rB, cB, vB, kB, Nat.sub(lagP, J), lagB, g, 1n, 1n+nP, 1n+nP, u1, u5, u6, u7, Nat.sub(q, 1n), Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), tP, e, Cs.cook_keeps(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, rd, el, er), (Co.ord_go(0n, f, done, todo, u0, u1, u5, u6, u7, 0n, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, o2, {==}, {==}, {==}, {==}, {==}), (Lo.works_b(L, rsK, N, qk, 0n, EL, Nat.mul(39n, J), lagP, Nat.sub(q, 1n), u5, J, Nat.mul(0n, J), q, vL, Ti.pay_steps(q, qk, J, hq, fq)), (vD, (gt, ({==}, (vcB, (vrB, (vmB, (Ws.behind_on(Sa, J, nP, lagP, veP), (veB, ({==}, (Lo.flat(u0, N, Nat.sub(lagP, J), topP, Lo.less_top(lagP, J, N, topP, tt, fD)), (vtB, ((%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, Nat.sub(lagP, J), topP); Unit{}), (vhB, (vc, (Ti.row_end(tm, Nat.add(y, e), vB, vP, sP, nP, pP, vss, h40, vcP, vk), (vq, (Wp.pot_full(1n+y, e, rB, u1, g, Lo.not_ten(e, 10n, er), g1), (vu, (Ti.count_on(wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap(), nP, n0P, dd, vnP), Ti.did_step(wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap(), Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), dd, gm)))))))))))))))))))))), gl, g1, {==}, {==})

def over_P(ro: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, 0n, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u0 == 1n : Nat}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +rd: {Cs.ready_p(late, t, y, q) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())) == False{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +tt: T.Le(lagP, Nat.add(topP, N)), +dd: Ti.Did(1n, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()), +hq: T.Le(1n, q), gs: M.Both(Ti.Step(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, 0n, pP, Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP)), T.Le(40n, 1n+sP)), +er: {Nat.is_lt(e, 10n) == ro : Bool}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match ro:
    case True{}:
      (ga, gb) = gs
      over_P.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, gl, g1, ep, tt, dd, hq, ga, gb, Cs.cook_gives(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, rd, el, er))
    case False{}:
      (ga, gb) = gs
      over_P.keep(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, gl, g1, rd, el, ep, tt, dd, hq, ga, gb, er)

def ready_P(+late: Bool, +t: B.Tick, +y: Nat, +q: Nat, +cp: Bool, +cy: Bool, +cq: Bool, +ep: {Lo.power(late, t) == cp : Bool}, +ey: {Nat.is_lt(y, 10n) == cy : Bool}, +eq: {Nat.is_le(1n, q) == cq : Bool}) ->
    {Cs.ready_p(late, t, y, q) == ((cp && cy) && (True{} && (cq && True{}))) : Bool}:
  %Equal.sym(Bool, Lo.power(late, t), cp, ep) : {((_ && Nat.is_lt(y, 10n)) && (Nat.is_le(0n, y) && (Nat.is_le(1n, q) && True{}))) == ((cp && cy) && (True{} && (cq && True{}))) : Bool}
  %Equal.sym(Bool, Nat.is_lt(y, 10n), cy, ey) : {((cp && _) && (Nat.is_le(0n, y) && (Nat.is_le(1n, q) && True{}))) == ((cp && cy) && (True{} && (cq && True{}))) : Bool}
  %Equal.sym(Bool, Nat.is_le(1n, q), cq, eq) : {((cp && cy) && (Nat.is_le(0n, y) && (_ && True{}))) == ((cp && cy) && (True{} && (cq && True{}))) : Bool}
  %Equal.sym(Bool, Nat.is_le(0n, y), True{}, A.zero_le(y)) : {((cp && cy) && (_ && (cq && True{}))) == ((cp && cy) && (True{} && (cq && True{}))) : Bool}
  {==}

def ready_B(+late: Bool, +t: B.Tick, +a: Nat, +e: Nat, +cp: Bool, +ca: Bool, +ce: Bool, +ep: {Lo.power(late, t) == cp : Bool}, +ea: {Nat.is_le(1n, a) == ca : Bool}, +ee: {Nat.is_le(1n, e) == ce : Bool}) ->
    {Cs.ready_b(late, t, a, e) == ((cp && True{}) && (ca && (ce && True{}))) : Bool}:
  %Equal.sym(Bool, Lo.power(late, t), cp, ep) : {((_ && True{}) && (Nat.is_le(1n, a) && (Nat.is_le(1n, e) && True{}))) == ((cp && True{}) && (ca && (ce && True{}))) : Bool}
  %Equal.sym(Bool, Nat.is_le(1n, a), ca, ea) : {((cp && True{}) && (_ && (Nat.is_le(1n, e) && True{}))) == ((cp && True{}) && (ca && (ce && True{}))) : Bool}
  %Equal.sym(Bool, Nat.is_le(1n, e), ce, ee) : {((cp && True{}) && (ca && (_ && True{}))) == ((cp && True{}) && (ca && (ce && True{}))) : Bool}
  {==}

# At its end no step is left.
def none_left(+m: Nat, +s: Nat, +r: Nat, -A1: Data, g: M.Both(A1, T.Le(1n+m, 1n+s)), +e: {r == Nat.sub(m, s) : Nat}) -> {r == 0n : Nat}:
  (a, b) = g
  Ti.left_none(m, s, r, e, b)

def works_P(cl: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u0 == 1n : Nat}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +dd: Ti.Did(1n, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()), +ep: {Lo.power(late, t) == True{} : Bool}, +rd: {Cs.ready_p(late, t, y, q) == True{} : Bool}, +hq: T.Le(1n, q), +el: {U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())) == cl : Bool}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match cl:
    case True{}:
      step_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, gl, g1, rd, el, ep, Bp.behind_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), dd, Ti.goes(tm, Rs.pulverizer_in_metaglass_from_scrap(), 0n, 1n, sP, pP, clock_P(), time_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), el))
    case False{}:
      +ge = {Ti.ends(tm, Rs.pulverizer_in_metaglass_from_scrap(), 0n, 1n, sP, pP, clock_P(), time_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), el) : M.Both(Ti.Step(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, 0n, pP, Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP)), T.Le(40n, 1n+sP))}
      over_P(Nat.is_lt(e, 10n), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, (%none_left(39n, sP, rP, Ti.Step(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, 0n, pP, Ti.over(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP)), ge, left_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)) : Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, _, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7); inv), o2, gl, g1, rd, el, ep, Bp.behind_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), dd, hq, ge, {==})

def choose_P(cp: Bool, cy: Bool, cq: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u0 == 1n : Nat}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +dd: Ti.Did(1n, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()), +ep: {Lo.power(late, t) == cp : Bool}, +ey: {Nat.is_lt(y, 10n) == cy : Bool}, +eq: {Nat.is_le(1n, q) == cq : Bool}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match cp cy cq:
    case False{} +cy +cq:
      idle_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, gl, g1, Equal.trans(Bool, Cs.ready_p(late, t, y, q), False{}, False{}, ready_P(late, t, y, q, False{}, cy, cq, ep, ey, eq), {==}), (%ep : Lo.Cold(_, lagP, topP); cold_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)))
    case True{} False{} +cq:
      idle_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, gl, g1, Equal.trans(Bool, Cs.ready_p(late, t, y, q), False{}, False{}, ready_P(late, t, y, q, True{}, False{}, cq, ep, ey, eq), {==}), full_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, ey))
    case True{} True{} False{}:
      idle_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, gl, g1, Equal.trans(Bool, Cs.ready_p(late, t, y, q), False{}, False{}, ready_P(late, t, y, q, True{}, True{}, False{}, ep, ey, eq), {==}), Lo.idle_b(L, rsK, N, qk, 0n, EL, Nat.mul(rP, J), lagP, q, u5, Bp.in_of_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), fEL, 0n, topP, Nat.mul(39n, J), Lo.few(0n, q, eq), A.mul_le_mul_r(rP, 39n, J, Ti.left_most(39n, sP, rP, left_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))), f9L))
    case True{} True{} True{}:
      works_P(U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, gl, g1, dd, ep, Equal.trans(Bool, Cs.ready_p(late, t, y, q), True{}, True{}, ready_P(late, t, y, q, True{}, True{}, True{}, ep, ey, eq), {==}), eq, {==})

def vis_0.on(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u0 == 1n : Nat}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  choose_P(Lo.power(late, t), Nat.is_lt(y, 10n), Nat.is_le(1n, q), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, dial_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), Bp.one_1(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), (%o2 : Ti.Did(_, wP, pP, p0P, tm, Rs.pulverizer_in_metaglass_from_scrap()); did_P(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)), {==}, {==}, {==})

def vis_0.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), own: M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u0 == 1n : Nat})) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  (o1, o2) = own
  vis_0.on(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2)

def vis_0(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  vis_0.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, Or.seat_own(0n, done, todo, 0n, u0, Bp.seat_of_0(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 0n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), {==}))

# ---- B ----

def idle_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +rd: {Cs.ready_b(late, t, a, e) == False{} : Bool}, +lw: T.Le(lagB, idB)) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  (cor, vg) = inv
  (vo, z0) = cor
  (vL, z1) = z0
  (vD, z2) = z1
  (vcP, z3) = z2
  (vrP, z4) = z3
  (vcB, z5) = z4
  (vrB, z6) = z5
  (+vmB, z7) = z6
  (veP, z8) = z7
  (veB, z9) = z8
  (vss, z10) = z9
  (vtP, z11) = z10
  (vtB, z12) = z11
  (vhP, z13) = z12
  (vhB, z14) = z13
  (vc, z15) = z14
  (vk, z16) = z15
  (+vq, z17) = z16
  (vp, z18) = z17
  (vu, z19) = z18
  (vnP, vdP) = z19
  (Bp.St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, 1n <> done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, 0n, u5, u6, u7}, (Cs.rest_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, rd),
    ((Co.ord_go(1n, f, done, todo, u0, u1, u5, u6, u7, u0, 0n, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, o2, {==}, {==}, {==}, {==}), (vL, (vD, (vcP, (vrP, (vcB, (vrB, (vmB, (veP, (veB, (vss, (vtP, (Ti.top_rest(lagB, cB, J, N, idB, topB, 30n, lw, Ti.left_most(30n, sB, cB, vmB), fT), (vhP, (vhB, (vc, (vk, (vq, (Wp.pot_rest(y, e, rB, g, (%o2 : Wp.Pot(y, e, rB, _, g); vp)), (Ot.out_done(O, rsO, rB, u7, (%o2 : Ot.Out(O, rsO, rB, _, u7); vu), rB, A.le_succ(rB)), (vnP, vdP))))))))))))))))))))), vg)))

def step_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +rd: {Cs.ready_b(late, t, a, e) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == True{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +c1: T.Le(1n, cB), gs: Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 1n+sB, pB, Ti.on(tm, Rs.kiln_in_metaglass_from_scrap(), pB))) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  (cor, vg) = inv
  (vo, z0) = cor
  (vL, z1) = z0
  (vD, z2) = z1
  (vcP, z3) = z2
  (vrP, z4) = z3
  (vcB, z5) = z4
  (vrB, z6) = z5
  (+vmB, z7) = z6
  (veP, z8) = z7
  (veB, z9) = z8
  (vss, z10) = z9
  (vtP, z11) = z10
  (vtB, z12) = z11
  (vhP, z13) = z12
  (vhB, z14) = z13
  (vc, z15) = z14
  (vk, z16) = z15
  (+vq, z17) = z16
  (vp, z18) = z17
  (vu, z19) = z18
  (vnP, vdP) = z19
  (gt, gm) = gs
  (Bp.St{q, y, pP, tP, a, e, Ti.on(tm, Rs.kiln_in_metaglass_from_scrap(), pB), tB, L, D, O, x0, x1, 1n <> done, todo, sold, sP, rP, 1n+sB, A.pred(rB), A.pred(cB), vB, kB, lagP, lagB, g, wP, nP, vP, u0, 0n, u5, u6, u7}, (Cs.on_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, rd, el),
    ((Co.ord_go(1n, f, done, todo, u0, u1, u5, u6, u7, u0, 0n, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo, {==}, o2, {==}, {==}, {==}, {==}), (vL, (vD, (vcP, (vrP, (gt, (Ti.left_on(28n, sB, rB, vrB), (Ti.left_on(30n, sB, cB, vmB), (veP, (veB, (vss, (vtP, (Ti.top_step(lagB, cB, J, N, topB, (%o2 : T.Le(Nat.add(lagB, Nat.mul(cB, J)), Nat.add(topB, Nat.mul(_, N))); vtB), c1, fD), (vhP, ((%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, lagB, idB); Unit{}), (vc, (vk, (vq, (Wp.pot_on(y, e, rB, g, (%o2 : Wp.Pot(y, e, rB, _, g); vp)), (Ot.out_done(O, rsO, rB, u7, (%o2 : Ot.Out(O, rsO, rB, _, u7); vu), A.pred(rB), Lo.pred_up(rB)), (vnP, vdP))))))))))))))))))))), vg)))

# The craft ends: its item goes to the outlet belt, which is empty.
def over_B.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +n: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, M.one(), n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +ep: {Lo.power(late, t) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +c1: T.Le(1n, cB), gs: Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), +gp: Nat, +ga: T.Le(40n, gp), +gb: T.Le(gp, Ti.most(tm)), gr: Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))), ov: Sigma<&2, &2, Nat, k => {Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), n}, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{Nat.sub(a, 1n), Nat.sub(e, 1n), Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB), 1n+k}, L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1, 1n <> done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold) : G.Work}>) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), n}, x0, x1, done, todo, sold))):
  (cor, vg) = inv
  (vo, z0) = cor
  (vL, z1) = z0
  (vD, z2) = z1
  (vcP, z3) = z2
  (vrP, z4) = z3
  (vcB, z5) = z4
  (vrB, z6) = z5
  (+vmB, z7) = z6
  (veP, z8) = z7
  (veB, z9) = z8
  (vss, z10) = z9
  (vtP, z11) = z10
  (vtB, z12) = z11
  (vhP, z13) = z12
  (vhB, z14) = z13
  (vc, z15) = z14
  (vk, z16) = z15
  (+vq, z17) = z16
  (vp, z18) = z17
  (vu, z19) = z18
  (vnP, vdP) = z19
  (gt, gm) = gs
  (+i, h) = ov
  +fa = {Ws.behind_far(Sa, J, vB, lagB, 40n, gp, veB, ga) : T.Le(Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), Nat.sub(lagB, Nat.mul(40n, J)))}
  (Bp.St{q, y, pP, tP, Nat.sub(a, 1n), Nat.sub(e, 1n), Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB), 1n+i, L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1, 1n <> done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold, sP, rP, 0n, 28n, 30n, Nat.add(vB, gp), 1n+kB, lagP, Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), g, wP, nP, vP, u0, 0n, u5, u6, Nat.add(u7, M.ones(Nat.is_eq(n, 60n)))}, (h,
    (((%Lo.ones_two(Nat.is_eq(n, 60n)) : Co.Ord(f, 1n <> done, M.wake(Nat.is_eq(n, 60n), 7n, todo), u0, 0n, u5, u6, Nat.add(u7, M.ones(Nat.is_eq(n, 60n))), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), _, Bp.naps(L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1), 0n); Co.ord_give(Nat.is_eq(n, 60n), f, done, todo, u0, u1, u5, u6, u7, 0n, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(On.Bt{Li.P0{}, M.one(), n})), Bp.naps(L, D, On.Bt{Li.P0{}, M.one(), n}, x0, x1), Or.slept(n), Bp.naps(L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1), vo, o2, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [M.ones(Nat.is_eq(n, 60n)), Or.slept(Lo.nap(L)), Or.slept(Lo.nap(D)), Or.slept(x0), Or.slept(x1)], Unit{}, {==}), A.le_refl(Or.slept(n)))), (vL, (Ws.in_less(D, rsK, N, qk, 0n, ED, 0n, Nat.sub(lagB, Nat.mul(40n, J)), Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), Nat.sub(a, 1n), u6, Lo.works_b(D, rsK, N, qk, 0n, ED, 0n, lagB, Nat.sub(a, 1n), u6, Nat.mul(40n, J), 0n, a, vD, Ti.pay_all(a, qk, Nat.mul(40n, J), ha, fq)), fa), (vcP, (vrP, (gt, ({==}, ({==}, (veP, ({==}, (vss, (vtP, (Ti.top_over(lagB, cB, Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), J, N, idB, topB, Nat.mul(40n, J), 30n, (%o2 : T.Le(Nat.add(lagB, Nat.mul(cB, J)), Nat.add(topB, Nat.mul(_, N))); vtB), c1, fD, fa, A.mul_le_mul_r(30n, 40n, J, {==}), fT), (vhP, ((%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), idB); Unit{}), (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}], [kB, m0, sold], (vc, Unit{}), {==}), (gr, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{2n}}], [vB, gp, Ti.most(tm), Nat.mul(kB, Ti.most(tm))], (vq, (gb, Unit{})), {==}), (Wp.pot_over(y, e, g, (%o2 : Wp.Pot(y, e, 0n, _, g); vp), he), (Ot.out_new(rsO, Nat.add(u7, M.ones(Nat.is_eq(n, 60n))), mO, okO, iO, jO, 28n, fO), (vnP, vdP))))))))))))))))))))), vg)))

def over_B(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +n: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, M.one(), n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +rd: {Cs.ready_b(late, t, a, e) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == False{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +c1: T.Le(1n, cB), gs: Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), rw: Sigma<&2, &2, Nat, gp => M.Both(M.Both(T.Le(40n, gp), T.Le(gp, Ti.most(tm))), Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))))>) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), n}, x0, x1, done, todo, sold))):
  (+gp, r1) = rw
  (r2, gr) = r1
  (ga, gb) = r2
  over_B.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, n, inv, o2, ep, ha, he, c1, gs, gp, ga, gb, gr, Cs.over_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, n, x0, x1, done, todo, sold, rd, el))

# The same when the item before it leaves at the belt's next visit.
def over_B2.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{526133664}, 526133664, 0n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +ep: {Lo.power(late, t) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +c1: T.Le(1n, cB), +o7: {u7 == 1n : Nat}, gs: Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), +gp: Nat, +ga: T.Le(40n, gp), +gb: T.Le(gp, Ti.most(tm)), gr: Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))), ov: Sigma<&2, &2, Nat, k => {Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{526133664}, 526133664, 0n}, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{Nat.sub(a, 1n), Nat.sub(e, 1n), Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB), 1n+k}, L, D, On.Bt{Li.P2{526133664, 0}, 526133664, 0n}, x0, x1, 1n <> done, todo, sold) : G.Work}>) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{526133664}, 526133664, 0n}, x0, x1, done, todo, sold))):
  (cor, vg) = inv
  (vo, z0) = cor
  (vL, z1) = z0
  (vD, z2) = z1
  (vcP, z3) = z2
  (vrP, z4) = z3
  (vcB, z5) = z4
  (vrB, z6) = z5
  (+vmB, z7) = z6
  (veP, z8) = z7
  (veB, z9) = z8
  (vss, z10) = z9
  (vtP, z11) = z10
  (vtB, z12) = z11
  (vhP, z13) = z12
  (vhB, z14) = z13
  (vc, z15) = z14
  (vk, z16) = z15
  (+vq, z17) = z16
  (vp, z18) = z17
  (vu, z19) = z18
  (vnP, vdP) = z19
  (gt, gm) = gs
  (+i, h) = ov
  +fa = {Ws.behind_far(Sa, J, vB, lagB, 40n, gp, veB, ga) : T.Le(Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), Nat.sub(lagB, Nat.mul(40n, J)))}
  (Bp.St{q, y, pP, tP, Nat.sub(a, 1n), Nat.sub(e, 1n), Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB), 1n+i, L, D, On.Bt{Li.P2{526133664, 0}, 526133664, 0n}, x0, x1, 1n <> done, todo, sold, sP, rP, 0n, 28n, 30n, Nat.add(vB, gp), 1n+kB, lagP, Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), g, wP, nP, vP, u0, 0n, u5, u6, u7}, (h,
    ((Co.ord_go(1n, f, done, todo, u0, u1, u5, u6, u7, u0, 0n, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(On.Bt{Li.P1{526133664}, 526133664, 0n})), Bp.naps(L, D, On.Bt{Li.P1{526133664}, 526133664, 0n}, x0, x1), Or.slept(0n), vo, {==}, o2, {==}, {==}, {==}, {==}), (vL, (Ws.in_less(D, rsK, N, qk, 0n, ED, 0n, Nat.sub(lagB, Nat.mul(40n, J)), Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), Nat.sub(a, 1n), u6, Lo.works_b(D, rsK, N, qk, 0n, ED, 0n, lagB, Nat.sub(a, 1n), u6, Nat.mul(40n, J), 0n, a, vD, Ti.pay_all(a, qk, Nat.mul(40n, J), ha, fq)), fa), (vcP, (vrP, (gt, ({==}, ({==}, (veP, ({==}, (vss, (vtP, (Ti.top_over(lagB, cB, Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), J, N, idB, topB, Nat.mul(40n, J), 30n, (%o2 : T.Le(Nat.add(lagB, Nat.mul(cB, J)), Nat.add(topB, Nat.mul(_, N))); vtB), c1, fD, fa, A.mul_le_mul_r(30n, 40n, J, {==}), fT), (vhP, ((%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J)), idB); Unit{}), (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{1n}}}}], [kB, m0, sold], (vc, Unit{}), {==}), (gr, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{2n}}], [vB, gp, Ti.most(tm), Nat.mul(kB, Ti.most(tm))], (vq, (gb, Unit{})), {==}), (Wp.pot_over(y, e, g, (%o2 : Wp.Pot(y, e, 0n, _, g); vp), he), (({==}, (o7, ({==}, {==}))), (vnP, vdP))))))))))))))))))))), vg)))

def over_B2(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{526133664}, 526133664, 0n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +rd: {Cs.ready_b(late, t, a, e) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == False{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +c1: T.Le(1n, cB), +o7: {u7 == 1n : Nat}, gs: Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), rw: Sigma<&2, &2, Nat, gp => M.Both(M.Both(T.Le(40n, gp), T.Le(gp, Ti.most(tm))), Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))))>) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{526133664}, 526133664, 0n}, x0, x1, done, todo, sold))):
  (+gp, r1) = rw
  (r2, gr) = r1
  (ga, gb) = r2
  over_B2.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, ep, ha, he, c1, o7, gs, gp, ga, gb, gr, Cs.over_b2(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, 0n, x0, x1, done, todo, sold, rd, el))

def over_B0(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +low: U32, +n: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +rd: {Cs.ready_b(late, t, a, e) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == False{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +c1: T.Le(1n, cB), gs: Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), rw: Sigma<&2, &2, Nat, gp => M.Both(M.Both(T.Le(40n, gp), T.Le(gp, Ti.most(tm))), Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))))>, +lo: {M.one() == low : U32}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, todo, sold))):
  %lo : Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, _, n}, x0, x1, done, todo, sold)))
  over_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, n, (%Equal.sym(U32, M.one(), low, lo) : Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, _, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7); inv), o2, rd, el, ep, ha, he, c1, gs, rw)

def over_B1(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{b, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +rd: {Cs.ready_b(late, t, a, e) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == False{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +c1: T.Le(1n, cB), gs: Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), rw: Sigma<&2, &2, Nat, gp => M.Both(M.Both(T.Le(40n, gp), T.Le(gp, Ti.most(tm))), Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))))>, fr: Ot.Free(b, low, n, u7)) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{b, low, n}, x0, x1, done, todo, sold))):
  (+eq, o7) = fr
  %Equal.sym(On.Bt, On.Bt{b, low, n}, On.Bt{Li.P1{526133664}, 526133664, 0n}, eq) : Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, _, x0, x1, done, todo, sold)))
  over_B2(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, (%eq : Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, _, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7); inv), o2, rd, el, ep, ha, he, c1, o7, gs, rw)

def one_7(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> T.Le(u7, 1n):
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
  Lo.seat_most(Tu.Of{7n}, done, todo, Or.awake(Lo.nap(O)), u7, 1n, Bp.seat_7(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(O), 60n))))

def over_Bo(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, O: On.Bt, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +rd: {Cs.ready_b(late, t, a, e) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == False{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +c1: T.Le(1n, cB), gs: Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), rw: Sigma<&2, &2, Nat, gp => M.Both(M.Both(T.Le(40n, gp), T.Le(gp, Ti.most(tm))), Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))))>) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match O:
    case On.Bt{Li.P0{}, +low, +n}:
      over_B0(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, low, n, inv, o2, rd, el, ep, ha, he, c1, gs, rw, Ot.empty_most(low, n, Bp.out_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)))
    case On.Bt{Li.P1{+h0}, +low, +n}:
      over_B1(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P1{h0}, low, n, inv, o2, rd, el, ep, ha, he, c1, gs, rw, Ot.free(Li.P1{h0}, low, n, rsO, u7, mO, okO, nO, {==}, one_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), (%o2 : Ot.Out(On.Bt{Li.P1{h0}, low, n}, rsO, 0n, _, u7); Bp.out_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P1{h0}, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))))
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      over_B1(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P2{h0, h1}, low, n, inv, o2, rd, el, ep, ha, he, c1, gs, rw, Ot.free(Li.P2{h0, h1}, low, n, rsO, u7, mO, okO, nO, {==}, one_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P2{h0, h1}, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), (%o2 : Ot.Out(On.Bt{Li.P2{h0, h1}, low, n}, rsO, 0n, _, u7); Bp.out_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P2{h0, h1}, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))))
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      over_B1(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, Li.P3{h0, h1, h2}, low, n, inv, o2, rd, el, ep, ha, he, c1, gs, rw, Ot.free(Li.P3{h0, h1, h2}, low, n, rsO, u7, mO, okO, nO, {==}, one_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P3{h0, h1, h2}, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), (%o2 : Ot.Out(On.Bt{Li.P3{h0, h1, h2}, low, n}, rsO, 0n, _, u7); Bp.out_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P3{h0, h1, h2}, low, n}, x0, x1, done, 1n <> todo, sold, sP, rP, sB, 0n, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))))

def over_Br(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +rd: {Cs.ready_b(late, t, a, e) == True{} : Bool}, +el: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == False{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +ge: M.Both(Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), T.Le(29n, 1n+sB))) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  over_Bo(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, x0, x1, done, todo, sold, sP, rP, sB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, O, (%none_left(28n, sB, rB, Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), ge, left_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)) : Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, _, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7); inv), o2, rd, el, ep, ha, he, Ti.left_some(30n, sB, cB, more_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), Ti.timed_most(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, sB, pB, time_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))), M.fst(Ti.Step(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, 0n, pB, Ti.over(tm, Rs.kiln_in_metaglass_from_scrap(), pB)), T.Le(29n, 1n+sB), ge), Ti.row_use(e, tm, vB, vP, y, he, row_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)))

def works_B(cl: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +ep: {Lo.power(late, t) == True{} : Bool}, +rd: {Cs.ready_b(late, t, a, e) == True{} : Bool}, +ha: T.Le(1n, a), +he: T.Le(1n, e), +el: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == cl : Bool}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match cl:
    case True{}:
      step_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, rd, el, ep, Ti.left_some(30n, sB, cB, more_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), Ti.timed_most(tm, Rs.kiln_in_metaglass_from_scrap(), 0n, sB, pB, time_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv))), Ti.goes(tm, Rs.kiln_in_metaglass_from_scrap(), 1n, 0n, sB, pB, clock_B(), time_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), el))
    case False{}:
      over_Br(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, rd, el, ep, ha, he, Ti.ends(tm, Rs.kiln_in_metaglass_from_scrap(), 1n, 0n, sB, pB, clock_B(), time_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), el))

def choose_B(cp: Bool, ca: Bool, ce: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), +o2: {u1 == 1n : Nat}, +ep: {Lo.power(late, t) == cp : Bool}, +ea: {Nat.is_le(1n, a) == ca : Bool}, +ee: {Nat.is_le(1n, e) == ce : Bool}) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match cp ca ce:
    case False{} +ca +ce:
      idle_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, Equal.trans(Bool, Cs.ready_b(late, t, a, e), False{}, False{}, ready_B(late, t, a, e, False{}, ca, ce, ep, ea, ee), {==}), (%ep : Lo.Cold(_, lagB, idB); cold_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)))
    case True{} False{} +ce:
      idle_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, Equal.trans(Bool, Cs.ready_b(late, t, a, e), False{}, False{}, ready_B(late, t, a, e, True{}, False{}, ce, ep, ea, ee), {==}), Lo.idle_b(D, rsK, N, qk, 0n, ED, 0n, lagB, a, u6, Bp.in_of_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), fED, 0n, idB, 0n, Lo.few(0n, a, ea), {==}, f9D))
    case True{} True{} False{}:
      idle_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, Equal.trans(Bool, Cs.ready_b(late, t, a, e), False{}, False{}, ready_B(late, t, a, e, True{}, True{}, False{}, ep, ea, ee), {==}), lack_B(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, A.le_trans(g, gd, 5n, dial_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), fg), ee))
    case True{} True{} True{}:
      works_B(U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, ep, Equal.trans(Bool, Cs.ready_b(late, t, a, e), True{}, True{}, ready_B(late, t, a, e, True{}, True{}, True{}, ep, ea, ee), {==}), ea, ee, {==})

def vis_1.go(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7), own: M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u1 == 1n : Nat})) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  (o1, o2) = own
  choose_B(Lo.power(late, t), Nat.is_le(1n, a), Nat.is_le(1n, e), tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, o2, {==}, {==}, {==})

def vis_1(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  vis_1.go(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv, Or.seat_own(1n, done, todo, 0n, u1, Bp.seat_of_1(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, 1n <> todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), {==}))

# ---- The loop ----

def past_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Or.Cnt(Tu.Past{11n}, done, todo, 0n):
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
  Bp.ord_past(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo)

def fuel_of(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Or.Fuel(todo, Or.slept(Lo.nap(O)), f):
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
  Bp.ord_fuel(f, done, todo, u0, u1, u5, u6, u7, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(D)), Or.awake(Lo.nap(O)), Bp.naps(L, D, O, x0, x1), Or.slept(Lo.nap(O)), vo)

# Whichever block is next.
def any_visit(i: Nat, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), +f: Nat, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +sP: Nat, +rP: Nat, +sB: Nat, +rB: Nat, +cB: Nat, +vB: Nat, +kB: Nat, +lagP: Nat, +lagB: Nat, +g: Nat, +wP: Nat, +nP: Nat, +vP: Nat, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +inv: Bp.Inv(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, Con{i, todo}, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7)) -> Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, i, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))):
  match i:
    case 0n:
      vis_0(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 1n:
      vis_1(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 2n:
      Bp.vis_2(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 3n:
      Bp.vis_3(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 4n:
      Bp.vis_4(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 5n:
      Bp.vis_5(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 6n:
      Bp.vis_6(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 7n:
      Bp.vis_7(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 8n:
      Bp.vis_8(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 9n:
      Bp.vis_9(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 10n:
      Bp.vis_10(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)
    case 11n++j:
      Empty.absurd(Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, Cs.visit(tm, late, np, nb, t, 11n+j, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))), Or.in_range(11n+j, 11n, done, todo, past_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 1n+f, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, Con{11n+j, todo}, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), A.zero_le(j)))

def todo_of(x: Bp.St) -> +List<Nat>:
  match x:
    case Bp.St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}:
      todo

# At the end of the loop nothing is left to visit.
def End(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, Bp.St, x => M.Both({w == Bp.work_st(x) : G.Work}, M.Both(M.Yes(Lo.empty(todo_of(x))), Bp.Inv_st(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, x)))>>

def onward(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +f: Nat, +w: G.Work, rs2: Bp.Res(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, w), k: @+x: Bp.St -> @+h: Bp.Inv_st(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, x) -> End(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, G.run(f, Cs.parts(tm, late, np, nb), t, Bp.work_st(x)))) -> End(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, G.run(f, Cs.parts(tm, late, np, nb), t, w)):
  (+x, eh) = rs2
  (+e1, h) = eh
  %Equal.sym(G.Work, w, Bp.work_st(x), e1) : End(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, G.run(f, Cs.parts(tm, late, np, nb), t, _))
  k(x, h)

def loop(f: Nat, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +J: Nat, +qk: Nat, +topP: Nat, +topB: Nat, +idB: Nat, +EL: Nat, +ED: Nat, +Sa: Nat, +m0: Nat, +n0P: Nat, +gd: Nat, +p0P: U32, +mK: Nat, +mO: Nat, +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iK: M.Yes(Ta.at(rsK, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jK: {Ta.wait(rsK, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +nO: M.Yes(Ot.nigh_all(rsO)), +fD: T.Le(N, J), +fEL: T.Le(EL, Nat.mul(5n, qk)), +fED: T.Le(ED, Nat.mul(5n, qk)), +f5L: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f5D: T.Le(Nat.mul(mK, N), Nat.mul(5n, qk)), +f4L: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f4D: T.Le(Nat.add(topB, Nat.add(N, Nat.mul(mK, N))), Nat.add(Nat.mul(16n, qk), 0n)), +f9L: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(Nat.mul(39n, J), 0n))), topP), +f9D: T.Le(Nat.add(Nat.mul(0n, qk), Nat.add(Nat.mul(8n, qk), Nat.add(0n, 0n))), idB), +fq: T.Le(qk, Nat.mul(40n, J)), +fF: T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(400n, J))), +fL: T.Le(Nat.add(topP, Nat.add(N, Nat.mul(40n, J))), idB), +fT: T.Le(Nat.add(idB, Nat.mul(30n, J)), topB), +fO: T.Le(mO, 29n), +fg: T.Le(gd, 5n), x: Bp.St, +inv: Bp.Inv_st(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, f, x)) -> End(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, G.run(f, Cs.parts(tm, late, np, nb), t, Bp.work_st(x))):
  match f x:
    case 0n Bp.St{+q, +y, +pP, +tP, +a, +e, +pB, +tB, +L, +D, +O, +x0, +x1, +done, Nil{}, +sold, +sP, +rP, +sB, +rB, +cB, +vB, +kB, +lagP, +lagB, +g, +wP, +nP, +vP, +u0, +u1, +u5, +u6, +u7}:
      (0n, (Bp.St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, Nil{}, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, ({==}, ({==}, inv))))
    case 0n Bp.St{+q, +y, +pP, +tP, +a, +e, +pB, +tB, +L, +D, +O, +x0, +x1, +done, Con{+i, +rest}, +sold, +sP, +rP, +sB, +rB, +cB, +vB, +kB, +lagP, +lagB, +g, +wP, +nP, +vP, +u0, +u1, +u5, +u6, +u7}:
      Empty.absurd(End(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, G.run(0n, Cs.parts(tm, late, np, nb), t, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, Con{i, rest}, sold))), M.clash(fuel_of(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, 0n, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, Con{i, rest}, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv)))
    case 1n++j Bp.St{+q, +y, +pP, +tP, +a, +e, +pB, +tB, +L, +D, +O, +x0, +x1, +done, Nil{}, +sold, +sP, +rP, +sB, +rB, +cB, +vB, +kB, +lagP, +lagB, +g, +wP, +nP, +vP, +u0, +u1, +u5, +u6, +u7}:
      (1n+j, (Bp.St{q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, Nil{}, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7}, ({==}, ({==}, inv))))
    case 1n++j Bp.St{+q, +y, +pP, +tP, +a, +e, +pB, +tB, +L, +D, +O, +x0, +x1, +done, Con{+i, +rest}, +sold, +sP, +rP, +sB, +rB, +cB, +vB, +kB, +lagP, +lagB, +g, +wP, +nP, +vP, +u0, +u1, +u5, +u6, +u7}:
      onward(tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, j, Cs.visit(tm, late, np, nb, t, i, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, rest, sold)), any_visit(i, tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, j, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, rest, sold, sP, rP, sB, rB, cB, vB, kB, lagP, lagB, g, wP, nP, vP, u0, u1, u5, u6, u7, inv), x2 => h => loop(j, tm, late, np, nb, t, rsK, rsO, N, J, qk, topP, topB, idB, EL, ED, Sa, m0, n0P, gd, p0P, mK, mO, okK, okO, iK, iO, jK, jO, nO, fD, fEL, fED, f5L, f5D, f4L, f4D, f9L, f9D, fq, fF, fL, fT, fO, fg, x2, h))
