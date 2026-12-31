import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorCrucible.bend as Fc
import ./FloorSideCrucible.bend as Rows
import ./FloorTable.bend as Ft
import ./GenBest.bend as Best
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./MultiClose.bend as Mc
import ./MultiDuoAny.bend as Ca
import ./MultiDuoClose.bend as Cl
import ./Rate.bend as R
import ./Timing.bend as T

# THE BEST ANSWER FOR SILICON IN TWO CRUCIBLES: more than 16/3 silicon a second, what one
# crucible makes, up to 32/3. That nothing smaller works is
# FloorCrucible.crucible_silicon_size (session bend2-floor, 16ff6b50).
# Written by explore/multi/fill.py from explore/multi/src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def top() -> R.Rate:
  R.Rate{32n, 2n}

def one() -> R.Rate:
  Ft.speed(Fc.crucible_silicon_kind())

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.crucible_silicon(), w, bs}

def core() -> C.Core(Rs.crucible_silicon(), Cl.chosen(), top()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.crucible_silicon(), Cl.chosen()):
  r => {==}

def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{32n, 2n})) -> Yes(Nat.is_le(Nat.mul(a, 90n), Nat.mul(2n, 1n+A.pred(Nat.mul(480n, 1n+p))))):
  +l = {(%A.mul_comm(a, 3n) : T.Le(_, Nat.mul(32n, 1n+p)); le) : T.Le(Nat.mul(3n, a), Nat.mul(32n, 1n+p))}
  %A.mul_comm(90n, a) : Yes(Nat.is_le(_, Nat.mul(2n, 1n+A.pred(Nat.mul(480n, 1n+p)))))
  T.lin(T.Claim{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, [T.Claim{T.Times{90n, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{480n, T.V{2n}}}, T.K{480n}}}, T.Claim{T.Times{480n, T.Plus{T.K{1n}, T.V{2n}}}, T.V{1n}}], [a, 1n+A.pred(Nat.mul(480n, 1n+p)), p], ({T.lin(T.Claim{T.Times{90n, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{480n, T.V{2n}}}, T.K{480n}}}, [T.Claim{T.Times{87n, T.V{0n}}, T.Plus{T.Times{928n, T.V{2n}}, T.K{928n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{2n}}}}, T.Claim{T.Times{480n, T.Plus{T.K{1n}, T.V{2n}}}, T.V{1n}}], [a, 1n+A.pred(Nat.mul(480n, 1n+p)), p], ({T.lin(T.Claim{T.Times{87n, T.V{0n}}, T.Plus{T.Times{928n, T.V{1n}}, T.K{928n}}}, [T.Claim{T.Times{81n, T.V{0n}}, T.Plus{T.Times{864n, T.V{1n}}, T.K{864n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{81n, T.V{0n}}, T.Plus{T.Times{864n, T.V{1n}}, T.K{864n}}}, [T.Claim{T.Times{75n, T.V{0n}}, T.Plus{T.Times{800n, T.V{1n}}, T.K{800n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{75n, T.V{0n}}, T.Plus{T.Times{800n, T.V{1n}}, T.K{800n}}}, [T.Claim{T.Times{69n, T.V{0n}}, T.Plus{T.Times{736n, T.V{1n}}, T.K{736n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{69n, T.V{0n}}, T.Plus{T.Times{736n, T.V{1n}}, T.K{736n}}}, [T.Claim{T.Times{63n, T.V{0n}}, T.Plus{T.Times{672n, T.V{1n}}, T.K{672n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{63n, T.V{0n}}, T.Plus{T.Times{672n, T.V{1n}}, T.K{672n}}}, [T.Claim{T.Times{57n, T.V{0n}}, T.Plus{T.Times{608n, T.V{1n}}, T.K{608n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{57n, T.V{0n}}, T.Plus{T.Times{608n, T.V{1n}}, T.K{608n}}}, [T.Claim{T.Times{51n, T.V{0n}}, T.Plus{T.Times{544n, T.V{1n}}, T.K{544n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{51n, T.V{0n}}, T.Plus{T.Times{544n, T.V{1n}}, T.K{544n}}}, [T.Claim{T.Times{45n, T.V{0n}}, T.Plus{T.Times{480n, T.V{1n}}, T.K{480n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{45n, T.V{0n}}, T.Plus{T.Times{480n, T.V{1n}}, T.K{480n}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.Plus{T.Times{416n, T.V{1n}}, T.K{416n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{39n, T.V{0n}}, T.Plus{T.Times{416n, T.V{1n}}, T.K{416n}}}, [T.Claim{T.Times{33n, T.V{0n}}, T.Plus{T.Times{352n, T.V{1n}}, T.K{352n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{33n, T.V{0n}}, T.Plus{T.Times{352n, T.V{1n}}, T.K{352n}}}, [T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Times{288n, T.V{1n}}, T.K{288n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Times{288n, T.V{1n}}, T.K{288n}}}, [T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Times{224n, T.V{1n}}, T.K{224n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Times{224n, T.V{1n}}, T.K{224n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{160n, T.V{1n}}, T.K{160n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{160n, T.V{1n}}, T.K{160n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{96n, T.V{1n}}, T.K{96n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{96n, T.V{1n}}, T.K{96n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{32n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], (l, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(9n, a), Nat.add(Nat.mul(96n, p), 96n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(15n, a), Nat.add(Nat.mul(160n, p), 160n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(21n, a), Nat.add(Nat.mul(224n, p), 224n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(27n, a), Nat.add(Nat.mul(288n, p), 288n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(33n, a), Nat.add(Nat.mul(352n, p), 352n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(39n, a), Nat.add(Nat.mul(416n, p), 416n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(45n, a), Nat.add(Nat.mul(480n, p), 480n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(51n, a), Nat.add(Nat.mul(544n, p), 544n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(57n, a), Nat.add(Nat.mul(608n, p), 608n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(63n, a), Nat.add(Nat.mul(672n, p), 672n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(69n, a), Nat.add(Nat.mul(736n, p), 736n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(75n, a), Nat.add(Nat.mul(800n, p), 800n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(81n, a), Nat.add(Nat.mul(864n, p), 864n))}, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(87n, a), Nat.add(Nat.mul(928n, p), 928n))}, (l, (A.le_refl(Nat.mul(480n, 1n+p)), Unit{}))), {==}) : T.Le(Nat.mul(90n, a), Nat.add(Nat.add(1n+A.pred(Nat.mul(480n, 1n+p)), Nat.mul(480n, p)), 480n))}, (A.le_refl(Nat.mul(480n, 1n+p)), Unit{})), {==})

# What one crucible can do is at most 16/3 a second.
def of_one(+a: Nat, +p: Nat, +c: Nat, +h: Yes(Nat.is_le(Nat.mul(a, 90n), Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p))))), +c1: T.Le(c, 1n)) -> R.Le(R.Rate{a, p}, R.Rate{16n, 2n}):
  +m = {A.mul_le_mul_r(c, 1n, 1n+A.pred(Nat.mul(480n, 1n+p)), c1) : T.Le(Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p))), Nat.mul(1n, 1n+A.pred(Nat.mul(480n, 1n+p))))}
  +k = {(%A.mul_comm(a, 90n) : T.Le(_, Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p)))); h) : T.Le(Nat.mul(90n, a), Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p))))}
  +z = {Mc.cancel(29n, Nat.mul(3n, a), Nat.mul(16n, 1n+p), T.lin(T.Claim{T.Times{30n, T.Times{3n, T.V{0n}}}, T.Times{30n, T.Times{16n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.Times{90n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{1n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{480n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p, Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p))), 1n+A.pred(Nat.mul(480n, 1n+p))], (k, (m, (A.le_refl(Nat.mul(480n, 1n+p)), Unit{}))), {==}), A.lt_or_ge(Nat.mul(16n, 1n+p), Nat.mul(3n, a))) : T.Le(Nat.mul(3n, a), Nat.mul(16n, 1n+p))}
  %A.mul_comm(3n, a) : T.Le(_, Nat.mul(16n, 1n+p))
  z

def some_two(+a: Nat, +p: Nat, +over: {R.is_le(R.Rate{a, p}, R.Rate{16n, 2n}) == False{} : Bool}, o: {Nat.is_lt(1n, Best.makers_for(R.Rate{a, p}, one())) == True{} : Bool} | {Nat.is_le(Best.makers_for(R.Rate{a, p}, one()), 1n) == True{} : Bool}) -> T.Le(2n, Best.makers_for(R.Rate{a, p}, one())):
  match o:
    case Inl{h}:
      A.succ_le_of_lt(1n, Best.makers_for(R.Rate{a, p}, one()), h)
    case Inr{+h}:
      Empty.absurd(T.Le(2n, Best.makers_for(R.Rate{a, p}, one())), A.true_false(Equal.trans(Bool, True{}, R.is_le(R.Rate{a, p}, R.Rate{16n, 2n}), False{},
        Equal.sym(Bool, R.is_le(R.Rate{a, p}, R.Rate{16n, 2n}), True{}, of_one(a, p, Best.makers_for(R.Rate{a, p}, one()), F.ceil_enough(Nat.mul(a, 90n), A.pred(Nat.mul(480n, 1n+p))), h)), over)))

# More than 16/3 and up to 32/3 silicon a second is the work of two crucibles.
def two_crucibles_are(w: R.Rate, +over: {R.is_le(w, R.Rate{16n, 2n}) == False{} : Bool}, +le: R.Le(w, top())) -> {Best.makers_for(w, one()) == 2n : Nat}:
  match w:
    case R.Rate{+a, +p}:
      A.le_antisym(Best.makers_for(R.Rate{a, p}, one()), 2n,
        F.ceil_least(Nat.mul(a, 90n), A.pred(Nat.mul(480n, 1n+p)), 2n, slack(a, p, le)), some_two(a, p, over, A.lt_or_ge(1n, Best.makers_for(R.Rate{a, p}, one()))))

# w: any rate above 16/3 and up to 32/3 silicon a second. bs: what there is of each item a
# second, enough sand, coal and pyratite for w. Then one copy of the 6x4 (24 tiles, cost 620)
# meets the request for every arrival pattern, luck and timing (GenLaw.works), and nothing
# built of crucibles that does scores lower, or the same with fewer copies: with any
# number of crucibles, idle ones too, and small and large nodes.
law two_crucibles:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +over: {R.is_le(w, R.Rate{16n, 2n}) == False{} : Bool}
  for +le: R.Le(w, top())
  Best.Best(ask(w, bs), C.design_of(Cl.chosen(), ask(w, bs), 1n), 1n)

def two_crucibles(w, bs, want, fit, over, le):
  Best.best_for(~(m => Rows.crucible_limit(m)), ~(m => Rows.crucible_least(m)), one(), {==}, Cl.chosen(), top(), ask(w, bs), core(), still(), Ca.two_crucibles_any(), Fc.crucible_silicon_size(), 1n, want, fit, le, 2n, two_crucibles_are(w, over, le), {==})

def its_size() -> {Best.area(U.base_of(Cl.chosen())) == 24n : Nat}:
  {==}

def its_cost() -> {Best.cost(U.base_of(Cl.chosen())) == 620n : Nat}:
  {==}
