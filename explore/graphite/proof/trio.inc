#include pair.inc
import ./PressPair.bend as Q
import ./PressRank.bend as Ra
#use Q: oven belt load_of nap_of low_of more lets_in
#= PlantT = +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool
#= plantT = t, wa, wb, wc, s, sf, f9, al
#= Pt = parts3($plantT)
#= PressA = +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat
#= PressB = +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat
#= PressC = +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat
#= pressA = a0, m0, p0, t0
#= pressB = a1, m1, p1, t1
#= pressC = a2, m2, p2, t2
#= Mid = +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat
#= mid = b, u, low4, n4
#= Lifts = +tm: U32, +last: Nat, +ps: +List<B.Partner>
#= lifts = tm, last, ps
#= Ends = +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat
#= ends = r, low7, n7, v, low8, n8, n9
#= All3 = $PressA, $PressB, $PressC, $Mid, +b2: Bool, $Lifts, $Ends
#= all3 = $pressA, $pressB, $pressC, $mid, b2, $lifts, $ends
#= Cs = cells3($all3)
#= W3 = G.Work{$Cs, done, rest, sold, False{}, False{}}
import ./PressTrio.bend as Tr
#use Tr: around1 around2 parts3 cells3 room roomy
