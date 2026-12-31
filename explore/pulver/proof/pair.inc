import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PulvClock.bend as C
import ./PulvExit.bend as E
import ./PulvLane.bend as La
import ./PulvOne.bend as P
import ./PulvSplit.bend as X
import ./PulvSums.bend as S
import ./Timing.bend as T
#use P: In Ride R0 R1 R2 R3 in_lead in_follow Dry oven Riding len
#= Plant = +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32
#= plant = t, ob, tk, s, sf
#= Parts = parts(t, ob, s, sf)
#= Press0 = +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat
#= press0 = a0, m0, p0, t0
#= Press1 = +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat
#= press1 = a1, m1, p1, t1
#= Belts = +r: Ride, +low4: U32, +n4: Nat, +u: Ride, +low5: U32, +n5: Nat, +n6: Nat
#= belts = r, low4, n4, u, low5, n5, n6
#= Cells = $Press0, $Press1, +b: Bool, $Belts
#= cell = $press0, $press1, b, $belts
#= Lists = +rest: +List<Nat>, +done: +List<Nat>
#= lists = rest, done
#= Lane4 = B.Lane{4n, Some{2n}, Game.South{}}
#= Lane5 = B.Lane{5n, Some{7n}, Game.South{}}
#= Now = G.Work{cells($cell), done, rest, sold, False{}, False{}}
