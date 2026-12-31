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
  @lin{{ 90*a <= 2*b ||| 3*a <= 32*(1+p) :: l ||| 480*(1+p) <= b :: A.le_refl(Nat.mul(480n, 1n+p)) ||| b := 1n+A.pred(Nat.mul(480n, 1n+p)) }}

# What one crucible can do is at most 16/3 a second.
def of_one(+a: Nat, +p: Nat, +c: Nat, +h: Yes(Nat.is_le(Nat.mul(a, 90n), Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p))))), +c1: T.Le(c, 1n)) -> R.Le(R.Rate{a, p}, R.Rate{16n, 2n}):
  +m = {A.mul_le_mul_r(c, 1n, 1n+A.pred(Nat.mul(480n, 1n+p)), c1) : T.Le(Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p))), Nat.mul(1n, 1n+A.pred(Nat.mul(480n, 1n+p))))}
  +k = {(%A.mul_comm(a, 90n) : T.Le(_, Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p)))); h) : T.Le(Nat.mul(90n, a), Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p))))}
  +z = {Mc.cancel(29n, Nat.mul(3n, a), Nat.mul(16n, 1n+p), @lin{{ 30*(3*a) <= 30*(16*(1+p)) ||| 90*a <= x :: k ||| x <= 1*b :: m ||| b <= 480*(1+p) :: A.le_refl(Nat.mul(480n, 1n+p)) ||| x := Nat.mul(c, 1n+A.pred(Nat.mul(480n, 1n+p))) ||| b := 1n+A.pred(Nat.mul(480n, 1n+p)) }}, A.lt_or_ge(Nat.mul(16n, 1n+p), Nat.mul(3n, a))) : T.Le(Nat.mul(3n, a), Nat.mul(16n, 1n+p))}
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
