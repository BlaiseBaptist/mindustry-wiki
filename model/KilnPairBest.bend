import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorMetaglass.bend as FM
import ./FloorSideTwo.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./KilnPairAny.bend as Any
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The best answer for metaglass above 2 and up to 4 a second, what two kilns make: the
# 2x6 in one copy, 12 tiles. It keeps up for every arrival pattern (KilnPairAny), and no
# print in any number of copies scores lower (FloorMetaglass, from claude/bend2-floor
# 16ff6b50). The rivals may have small and large power nodes.

# What one kiln makes a second: 60 / 30.
def one() -> R.Rate:
  Ta.speed(FM.metaglass_kind())

def limit(m: Nat) -> Nat:
  Rows.two_limit(m)

def limit_least(m: Nat) -> M.Yes(Nat.is_le(limit(1n), limit(1n+m))):
  Rows.two_least(m)

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.metaglass(), w, bs}

def thirty(+a: Nat, +p: Nat, +le: T.Le(a, Nat.mul(4n, 1n+p))) -> T.Le(Nat.mul(30n, a), Nat.mul(2n, Nat.mul(60n, 1n+p))):
  A.le_trans(Nat.mul(30n, a), Nat.mul(30n, Nat.mul(4n, 1n+p)), Nat.mul(2n, Nat.mul(60n, 1n+p)), A.mul_le_mul_l(30n, a, Nat.mul(4n, 1n+p), le),
    T.lin(T.Claim{T.Times{30n, T.Times{4n, T.Plus{T.K{1n}, T.V{0n}}}}, T.Times{2n, T.Times{60n, T.Plus{T.K{1n}, T.V{0n}}}}}, [], [p], Unit{}, {==}))

# Above 2 a second one kiln isn't enough.
def two_most(+a: Nat, +p: Nat, +u: Nat, +hu: {1n+u == Nat.mul(60n, 1n+p) : Nat}, +le: T.Le(a, Nat.mul(4n, 1n+p))) -> T.Le(F.ceil(Nat.mul(a, 30n), u), 2n):
  F.ceil_least(Nat.mul(a, 30n), u, 2n,
    T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Times{30n, T.V{2n}}}, T.Claim{T.Times{30n, T.V{2n}}, T.Times{2n, T.Times{60n, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Claim{T.Times{2n, T.Times{60n, T.Plus{T.K{1n}, T.V{3n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}], [Nat.mul(a, 30n), u, a, p],
      (A.le_of_eq(Nat.mul(a, 30n), Nat.mul(30n, a), A.mul_comm(a, 30n)), (thirty(a, p, le), (A.mul_le_mul_l(2n, Nat.mul(60n, 1n+p), 1n+u, A.le_of_eq(Nat.mul(60n, 1n+p), 1n+u, Equal.sym(Nat, 1n+u, Nat.mul(60n, 1n+p), hu))), Unit{}))), {==}))

# c: the number of kilns.
def two_least(+a: Nat, +p: Nat, +u: Nat, +c: Nat, +hu: {1n+u == Nat.mul(60n, 1n+p) : Nat}, +more: T.Le(1n+Nat.mul(2n, 1n+p), a), +en: T.Le(Nat.mul(a, 30n), Nat.mul(c, 1n+u)), o: T.Le(c, 1n) | M.Yes(Nat.is_lt(1n, c))) -> T.Le(2n, c):
  match o:
    case Inr{e}:
      A.succ_le_of_lt(1n, c, e)
    case Inl{e}:
      Empty.absurd(T.Le(2n, c), A.lt_not_le(Nat.mul(60n, 1n+p), 1n+Nat.mul(60n, 1n+p), A.lt_succ(Nat.mul(60n, 1n+p)),
        A.le_trans(1n+Nat.mul(60n, 1n+p), Nat.mul(30n, a), Nat.mul(60n, 1n+p),
          A.le_trans(1n+Nat.mul(60n, 1n+p), Nat.mul(30n, 1n+Nat.mul(2n, 1n+p)), Nat.mul(30n, a), T.lin(T.Claim{T.Plus{T.K{1n}, T.Times{60n, T.Plus{T.K{1n}, T.V{0n}}}}, T.Times{30n, T.Plus{T.K{1n}, T.Times{2n, T.Plus{T.K{1n}, T.V{0n}}}}}}, [], [p], Unit{}, {==}), A.mul_le_mul_l(30n, 1n+Nat.mul(2n, 1n+p), a, more)),
          A.le_trans(Nat.mul(30n, a), Nat.mul(a, 30n), Nat.mul(60n, 1n+p), A.le_of_eq(Nat.mul(30n, a), Nat.mul(a, 30n), A.mul_comm(30n, a)),
            A.le_trans(Nat.mul(a, 30n), Nat.mul(c, 1n+u), Nat.mul(60n, 1n+p), en,
              A.le_trans(Nat.mul(c, 1n+u), Nat.mul(1n, 1n+u), Nat.mul(60n, 1n+p), A.mul_le_mul_r(c, 1n, 1n+u, e),
                (%hu : T.Le(Nat.mul(1n, 1n+u), _); A.le_of_eq(Nat.mul(1n, 1n+u), 1n+u, A.one_mul(1n+u)))))))))

def kilns(w: R.Rate, +more: M.No(R.is_le(w, R.Rate{2n, 0n})), +le: R.Le(w, R.Rate{4n, 0n})) -> {X.makers_for(w, one()) == 2n : Nat}:
  match w:
    case R.Rate{+a, +p}:
      +u = {A.pred(Nat.mul(60n, 1n+p)) : Nat}
      +m1 = {(%A.mul_one(a) : M.No(Nat.is_le(_, Nat.mul(2n, 1n+p))); more) : M.No(Nat.is_le(a, Nat.mul(2n, 1n+p)))}
      +l1 = {(%A.mul_one(a) : T.Le(_, Nat.mul(4n, 1n+p)); le) : T.Le(a, Nat.mul(4n, 1n+p))}
      A.le_antisym(F.ceil(Nat.mul(a, 30n), u), 2n, two_most(a, p, u, {==}, l1),
        two_least(a, p, u, F.ceil(Nat.mul(a, 30n), u), {==}, A.succ_le_of_lt(Nat.mul(2n, 1n+p), a, A.lt_of_le_false(a, Nat.mul(2n, 1n+p), m1)), F.ceil_enough(Nat.mul(a, 30n), u), A.le_or_gt(F.ceil(Nat.mul(a, 30n), u), 1n)))

def core() -> C.Core(Rs.metaglass(), Any.pair(), R.Rate{4n, 0n}):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.metaglass(), Any.pair()):
  r => {==}

# THE BEST ANSWER FOR TWO KILNS. w: any rate above 2 and up to 4 metaglass a second. bs:
# what there is of each item a second, enough lead and sand for w. Then one copy of the
# 2x6 meets the request for every arrival pattern, luck and timing (GenLaw.works), and
# nothing that does scores lower, or the same with fewer copies.
law two_kilns:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +more: M.No(R.is_le(w, R.Rate{2n, 0n}))
  for +le: R.Le(w, R.Rate{4n, 0n})
  X.Best(ask(w, bs), C.design_of(Any.pair(), ask(w, bs), 1n), 1n)

def two_kilns(w, bs, want, fit, more, le):
  X.best_for(~limit, ~limit_least, one(), {==}, Any.pair(), R.Rate{4n, 0n}, ask(w, bs), core(), still(), Any.pair_any(), FM.metaglass_size(), 1n, want, fit, le, 2n, kilns(w, more, le), {==})

def its_size() -> {X.area(U.base_of(Any.pair())) == 12n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Any.pair())) == 257n : Nat}:
  {==}
