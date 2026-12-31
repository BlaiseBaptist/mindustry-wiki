#include pair.inc
import ./PulvPair.bend as Q
#use Q: Order2 T12 T21 parts cells crusher belt load_of nap_of low_of west east around place lets_in sent_if room goes after gives
#= Rs = +v1: Nat, +v2: Nat, +v4: Nat
#= rs = v1, v2, v4
#= Env = $Plant, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, $Rs, +k: Nat, +j: Nat
#= env = $plant, o1, gp, v, vf, $rs, k, j
#= Sup = +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat
#= sup = g, l, base, was, ps0, had0, ps1, had1
#= Count0 = +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat
#= count0 = left0, wait0, d0, c0, y0
#= Count1 = +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat
#= count1 = left1, wait1, d1, c1, y1
#= Way = +e: Nat, +c5: Nat, +z: Nat, +tag: Nat
#= way = e, c5, z, tag
#= Turns = +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat
#= turns = f0, f1, f4, f5, h6, f7
#= Ghosts = $Count0, $Count1, $Way, $Turns
#= ghosts = $count0, $count1, $way, $turns
#= Naps = [0n, 0n, 60n, 60n, nap_of(r, n4), nap_of(u, n5), n6, 0n]
#= Fs = [f0, f1, 0n, 0n, f4, f5, h6, f7]
#= Scrap = Nat.add(len(r), l)
#= Own0 = Own(t, tk, k, base, ps0, had0, p0, $count0, f0)
#= Own1 = Own(t, tk, k, base, ps1, had1, p1, $count1, f1)
#= Two = M.Both(M.Both(X.Side(k, g, $Scrap, Bool.not(b), a0, wait0, d0, e, f0, f4), $Own0), M.Both(X.Side(k, g, $Scrap, b, a1, wait1, d1, e, f1, f4), $Own1))
#= Ins = M.Both(Inward(o1, vf, r, e), Dry(r, f4, l))
#= Outs = M.Both(La.Lane(o1, v, $rs, u, c5), La.Open(c5, low_of(u, low5)))
#= Space = E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5)
#= Held = Nat.add(Nat.add(m0, m1), Nat.add(sold, was))
#= Score = T.Le(Nat.add(c0, c1), Nat.add(len(u), $Held))
#= Lot = +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat
#= lot = rest, done, mm
#= Fields = $Press0, $Press1, +b: Bool, $Belts, +sold: Nat
#= fields = $press0, $press1, b, $belts, sold
#= FewM = +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)
