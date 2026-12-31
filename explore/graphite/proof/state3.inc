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
