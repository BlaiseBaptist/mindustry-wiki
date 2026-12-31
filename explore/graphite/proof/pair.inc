import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressExit.bend as E
import ./PressOne.bend as P
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PressSplit.bend as X
import ./PressSums.bend as S
import ./Timing.bend as T
#= Plant = +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool
#= plant = t, oa, ob, tk, s, sf, f5, al
#= Parts = parts(t, oa, ob, s, sf, f5, al)
#= Press0 = +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat
#= press0 = a0, m0, p0, t0
#= Press1 = +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat
#= press1 = a1, m1, p1, t1
#= Belts = +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat
#= belts = u, low3, n3, r, low4, n4, n5
#= Cells = $Press0, $Press1, +b: Bool, $Belts
#= cell = $press0, $press1, b, $belts
#= Lists = +rest: +List<Nat>, +done: +List<Nat>
#= Lane4 = B.Lane{4n, Some{2n}, Game.South{}}
#= Lane3 = B.Lane{3n, Some{6n}, Game.South{}}
#= Lane5 = B.Lane{5n, f5, Game.South{}}
#= Now = G.Work{cells($cell), done, rest, sold, False{}, False{}}
