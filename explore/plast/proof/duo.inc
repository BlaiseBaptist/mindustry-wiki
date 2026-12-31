import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastBalance.bend as Bl
import ./PlastCash.bend as Ca
import ./PlastClock.bend as C
import ./PlastHeld.bend as H
import ./PlastOne.bend as P
import ./PlastPair.bend as Q
import ./PlastRow.bend as R
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./Timing.bend as T
#use Q: parts cells oven ways_a ways_b lets_in next_turn sent_if room gift
#= Plant = +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool
#= plant = t, oa, ob, tk, s5, s6, f7, al
#= Parts = parts(t, oa, ob, s5, s6, f7, al)
#= PressA = +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat
#= pressA = a0, m0, p0, t0
#= PressB = +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat
#= pressB = a1, m1, p1, t1
#= In = +r: P.Ride, +low5: U32, +n5: Nat
#= in_ = r, low5, n5
#= Out = +u: P.Ride, +low6: U32, +n6: Nat
#= out_ = u, low6, n6
#= Cells = $PressA, $PressB, $In, $Out, +n7: Nat
#= cell = $pressA, $pressB, $in_, $out_, n7
#= Env = $Plant, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat
#= env = $plant, o1, gp, v5, v6, k, j
#= Sup = +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32
#= sup = g, l, base, was, ws, q0, q1
#= Fields = $Cells, +sold: Nat
#= fields = $cell, sold
#= CountA = +la: Nat, +wa: Nat
#= countA = la, wa
#= CountB = +lb: Nat, +wb: Nat
#= countB = lb, wb
#= Way = +d: Nat, +i: Nat, +e5: D.Due
#= way = d, i, e5
#= Off = +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due
#= off = c, z, ready, e6
#= Turns = +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat
#= turns = f0, f1, f5, f6, h7, f8
#= Ghosts = $CountA, $CountB, $Way, $Off, $Turns
#= ghosts = $countA, $countB, $way, $off, $turns
#= Naps = [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n]
#= Fs = [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8]
#= Made = Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))
#= Warm = B.warm_of(tk)
#= Gears = $Fire, +j4: T.Le(j, 4n), +fast: Fast(s5, o1, gp, v5), +slow: Slow(s6, o1, gp, v6)
#= Fire = +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}
#= gears = fj, j4, fast, slow
#= Lot = +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat
#= lot = rest, done, mm
#= Now = G.Work{cells($cell), done, rest, sold, False{}, False{}}
