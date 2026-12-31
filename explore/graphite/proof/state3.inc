#include trio.inc
import ./PressSums3.bend as Z
import ./PressTries.bend as Ts
import ./PressOffers.bend as Of
import ./PressSide.bend as Sd
import ./PressTwin.bend as W
#use W: Outward Slow Fast slow_speed fast_speed anywhere from_middle len_more nap_more low_more outward_more
#use Ts: partners
#use Of: ways0 ways1 ways2 has4 Nb
#= Env = +t: M.Timing, +xa: +List<Nb>, +xb: +List<Nb>, +xc: +List<Nb>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +tk: B.Tick, +o1: U32, +gp: U32, +sv: Nat, +fv: Nat, +mid: U32, +k: Nat, +j: Nat
#= env = t, xa, xb, xc, s, sf, f9, al, tk, o1, gp, sv, fv, mid, k, j
#= plantx = t, ways0(xa), ways1(xb), ways2(xc), s, sf, f9, al
#= Px = parts3($plantx)
#= Sup = +g: Nat, +l: Nat, +base: Nat, +was: Nat
#= sup = g, l, base, was
#= Lift4 = +tm: U32, +last: Nat, +o: Ra.Order3, +us: Nat, +ux: Nat, +uy: Nat
#= lift4 = tm, last, o, us, ux, uy
#= liftp = tm, last, partners(o, us, ux, uy)
#= Fields = $PressA, $PressB, $PressC, $Mid, +b2: Bool, $Lift4, $Ends, +sold: Nat
#= fields = $pressA, $pressB, $pressC, $mid, b2, $lift4, $ends, sold
#= cellx = $pressA, $pressB, $pressC, $mid, b2, $liftp, $ends
#= Wx = G.Work{cells3($cellx), done, rest, sold, False{}, False{}}
#= Lefts = +left0: Nat, +wait0: Nat, +left1: Nat, +wait1: Nat, +left2: Nat, +wait2: Nat
#= lefts = left0, wait0, left1, wait1, left2, wait2
#= Owed = +d: Nat, +c: Nat, +yy: Nat, +vv: Nat
#= owed = d, c, yy, vv
#= Way = +w: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +w8: Nat, +un: Nat
#= way = w, e, eo, z, tag, w8, un
#= Turns = +f0: Nat, +f1: Nat, +f2: Nat, +f4: Nat, +f6: Nat, +f7: Nat, +f8: Nat, +h9: Nat, +h10: Nat, +h11: Nat
#= turns = f0, f1, f2, f4, f6, f7, f8, h9, h10, h11
#= Ghosts = $Lefts, $Owed, $Way, $Turns
#= ghosts = $lefts, $owed, $way, $turns
#= Naps = [0n, 0n, 0n, 60n, nap_of(u, n4), 60n, 0n, nap_of(r, n7), nap_of(v, n8), n9, 0n, 0n]
#= Fs = [f0, f1, f2, 0n, f4, 0n, f6, f7, f8, h9, h10, h11]
#= Lot = +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat
#= lot = rest, done, mm
#= Sum3 = Z.Sums(a0, a1, a2, P.len(r), l, w, e, bit(Bool.not(b)), bit(b2), last, un, left0, left1, left2, yy, vv, f0, f1, f2, f7, f6)
#= Held3 = Z.Held(m1, m2, wait1, wait2, w8, un, last, f1, f2, f6, f8)
#= Space = E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f4)
#= Crafts = M.Both(Craft(t, left0, wait0, p0), M.Both(Craft(t, left1, wait1, p1), Craft(t, left2, wait2, p2)))
#= Debts = M.Both(Paid3(k, base, Nat.add(left0, Nat.add(left1, left2)), d, c), M.Both(T.Le(d, Nat.mul(yy, k)), T.Le(d, Nat.add(Nat.mul(vv, k), g))))
#= Rides = M.Both(Coming(o1, gp, fv, r, low7, l, w, e, f7), M.Both(M.Both(Outward(o1, sv, u, eo), T.Le(eo, 15n)), M.Both(Going(o1, sv, v, low8, w8), Ticking(t, tm, un))))
#= Score = T.Le(c, Nat.add(P.len(u), Nat.add(P.len(v), Nat.add(Nat.add(m0, Nat.add(m1, m2)), Nat.add(sold, was)))))
#= Rest3 = M.Both($Sum3, M.Both($Held3, M.Both($Space, M.Both($Crafts, M.Both($Debts, M.Both($Rides, $Score))))))
#= Known = +t: M.Timing, +o1: U32, +gp: U32, +sv: Nat, +fv: Nat, +k: Nat, +j: Nat, $Sup
#= known = t, o1, gp, sv, fv, k, j, $sup
