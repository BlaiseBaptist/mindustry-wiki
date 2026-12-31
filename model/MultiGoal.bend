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
  T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Times{1n, T.V{1n}}}, [T.Claim{T.Times{29n, T.V{0n}}, T.Plus{T.Times{116n, T.V{2n}}, T.K{116n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{2n}}}}, T.Claim{T.Times{120n, T.Plus{T.K{1n}, T.V{2n}}}, T.V{1n}}], [a, 1n+A.pred(Nat.mul(120n, 1n+p)), p], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Plus{T.Times{116n, T.V{1n}}, T.K{116n}}}, [T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Times{108n, T.V{1n}}, T.K{108n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Times{108n, T.V{1n}}, T.K{108n}}}, [T.Claim{T.Times{25n, T.V{0n}}, T.Plus{T.Times{100n, T.V{1n}}, T.K{100n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.Plus{T.Times{100n, T.V{1n}}, T.K{100n}}}, [T.Claim{T.Times{23n, T.V{0n}}, T.Plus{T.Times{92n, T.V{1n}}, T.K{92n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.Plus{T.Times{92n, T.V{1n}}, T.K{92n}}}, [T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Times{84n, T.V{1n}}, T.K{84n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Times{84n, T.V{1n}}, T.K{84n}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Times{76n, T.V{1n}}, T.K{76n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Times{76n, T.V{1n}}, T.K{76n}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Times{68n, T.V{1n}}, T.K{68n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Times{68n, T.V{1n}}, T.K{68n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{60n, T.V{1n}}, T.K{60n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{60n, T.V{1n}}, T.K{60n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Times{52n, T.V{1n}}, T.K{52n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Times{52n, T.V{1n}}, T.K{52n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Times{44n, T.V{1n}}, T.K{44n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Times{44n, T.V{1n}}, T.K{44n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{36n, T.V{1n}}, T.K{36n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{36n, T.V{1n}}, T.K{36n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{28n, T.V{1n}}, T.K{28n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{28n, T.V{1n}}, T.K{28n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{20n, T.V{1n}}, T.K{20n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{20n, T.V{1n}}, T.K{20n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{12n, T.V{1n}}, T.K{12n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{12n, T.V{1n}}, T.K{12n}}}, [T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{1n, T.V{0n}}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], (l, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(3n, a), Nat.add(Nat.mul(12n, p), 12n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(5n, a), Nat.add(Nat.mul(20n, p), 20n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(7n, a), Nat.add(Nat.mul(28n, p), 28n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(9n, a), Nat.add(Nat.mul(36n, p), 36n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(11n, a), Nat.add(Nat.mul(44n, p), 44n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(13n, a), Nat.add(Nat.mul(52n, p), 52n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(15n, a), Nat.add(Nat.mul(60n, p), 60n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(17n, a), Nat.add(Nat.mul(68n, p), 68n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(19n, a), Nat.add(Nat.mul(76n, p), 76n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(21n, a), Nat.add(Nat.mul(84n, p), 84n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(23n, a), Nat.add(Nat.mul(92n, p), 92n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(25n, a), Nat.add(Nat.mul(100n, p), 100n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(27n, a), Nat.add(Nat.mul(108n, p), 108n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(29n, a), Nat.add(Nat.mul(116n, p), 116n))}, (l, (A.le_refl(Nat.mul(120n, 1n+p)), Unit{}))), {==})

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
