import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as U
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./MultiClose.bend as Cl
import ./Rate.bend as R
import ./Timing.bend as T

# The 3x4 for one multi-press with its conduit, and that it is the best answer as
# soon as two things are proved: that it keeps up (claim) and that nothing scores
# lower than 12 tiles in one copy (floor). Both are in MultiBest.bend.
# Written by explore/multi/fill.py from explore/multi/src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What one press makes a second: 4.
def one() -> R.Rate:
  R.Rate{4n, 0n}

# Water comes in from the north at (2, 3).
def print() -> Wet.Print:
  Wet.Print{Cl.chosen(), [W.Laid{W.Conduit{}, 2n, 3n, Game.South{}, None{}}], [W.Source{2n, 3n, Game.North{}, R.Rate{6n, 0n}}]}

def ask(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> W.Order:
  W.Order{L.Request{Ws.graphite_with_water(), w, bs}, Ws.graphite_with_water_drinks(), there}

# At most the work of one press.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) -> Yes(Nat.is_le(Nat.mul(a, 30n), Nat.mul(1n, 1n+A.pred(Nat.mul(120n, 1n+p))))):
  +l = {(%A.mul_comm(a, 1n) : T.Le(_, Nat.mul(4n, 1n+p)); le) : T.Le(Nat.mul(1n, a), Nat.mul(4n, 1n+p))}
  %A.mul_comm(30n, a) : Yes(Nat.is_le(_, Nat.mul(1n, 1n+A.pred(Nat.mul(120n, 1n+p)))))
  @lin{{ 30*a <= 1*x ||| 1*a <= 4*(1+p) :: l ||| 120*(1+p) <= x :: A.le_refl(Nat.mul(120n, 1n+p)) ||| x := 1n+A.pred(Nat.mul(120n, 1n+p)) }}

def one_press(w: R.Rate, +want: U.positive(w), +le: R.Le(w, one())) -> {Best.makers_for(w, R.Rate{120n, 29n}) == 1n : Nat}:
  match w:
    case R.Rate{+a, +p}:
      A.le_antisym(Best.makers_for(R.Rate{a, p}, R.Rate{120n, 29n}), 1n,
        F.ceil_least(Nat.mul(a, 30n), A.pred(Nat.mul(120n, 1n+p)), 1n, slack(a, p, le)), A.succ_le_of_lt(0n, Best.makers_for(R.Rate{a, p}, R.Rate{120n, 29n}), Best.some_maker(R.Rate{a, p}, R.Rate{120n, 29n}, want)))

def core() -> C.Core(Ws.graphite_with_water(), Cl.chosen(), one()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Ws.graphite_with_water(), Cl.chosen()):
  r => {==}

def laid() -> Wet.Laid(Ws.graphite_with_water(), Ws.graphite_with_water_drinks(), print()):
  r => {==}

def best(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, claim: U.AnyUp(Ws.graphite_with_water(), Cl.chosen(), one()), +want: U.positive(w), +fit: C.Fits(L.Request{Ws.graphite_with_water(), w, bs}), +water: Wet.Water(ask(w, bs, there), print(), one()), +le: R.Le(w, one()),
  floor: Wet.Floor(ask(w, bs, there), F.Plan{12n, 1n})) -> Wet.Best(ask(w, bs, there), Wet.design_of(ask(w, bs, there), print(), 1n), 1n):
  Wet.best_print(print(), one(), ask(w, bs, there), core(), still(), laid(), claim, 1n, want, fit, water, le, F.Plan{12n, 1n}, {==}, floor)

def its_size() -> {Wet.print_area(print()) == 12n : Nat}:
  {==}

def its_cost(+a: Nat, +p: Nat, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> {Wet.cost(Wet.design_of(ask(R.Rate{a, p}, bs, there), print(), 1n)) == 288n : Nat}:
  {==}
