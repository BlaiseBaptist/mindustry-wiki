import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorSideSurge.bend as Rows
import ./FloorSurge.bend as Z
import ./FloorTable.bend as Ft
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Rate.bend as R
import ./SurgeAny.bend as Any
import ./SurgeClose.bend as Q

# The best answer for surge alloy up to 4/5 a second, what one smelter makes: the 5x3
# in one copy. It keeps up for every arrival pattern (SurgeAny), and no print in any
# number of copies scores lower, since none has fewer than 15 tiles (FloorSurge of
# claude/bend2-floor). The rivals may have small and large power nodes.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What one smelter makes a second: 4/5.
def one() -> R.Rate:
  R.Rate{4n, 4n}

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.surge_alloy(), w, bs}

def shared_pos(w: R.Rate, +k: Nat, h: U.positive(w)) -> U.positive(M.share(w, k)):
  match w:
    case R.Rate{n, p}:
      h

# Every number of smelters has the limit 15.
def flat(k: Nat) -> Nat:
  15n

def at_least(m: Nat, +pm: Yes(Nat.is_lt(0n, m))) -> Yes(Nat.is_le(15n, Rows.surge_limit(m))):
  match m:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(15n, Rows.surge_limit(0n))), M.clash(pm))
    case 1n+k:
      Rows.surge_least(k)

def size_go(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +pn: Yes(Nat.is_lt(0n, n)), h: L.works(ask(w, bs), d, n)) -> Yes(Nat.is_le(15n, X.area(d))):
  +k = {X.makers_for(M.share(w, Nat.sub(n, 1n)), Ft.speed(Z.surge_alloy_kind())) : Nat}
  A.le_trans(15n, Rows.surge_limit(k), X.area(d),
    at_least(k, X.some_maker(M.share(w, Nat.sub(n, 1n)), Ft.speed(Z.surge_alloy_kind()), shared_pos(w, Nat.sub(n, 1n), want))),
    Z.surge_alloy_size()(w, bs, d, n, want, pn, h))

def least(m: Nat) -> Yes(Nat.is_le(flat(1n), flat(1n+m))):
  {==}

def lowest_one() -> {F.lowest(~flat, 1n) == F.Plan{15n, 1n} : F.Plan}:
  {==}

def rival(+w: R.Rate, +bs: +List<R.Rate>, +e: G.Design, c: Nat, +want: U.positive(w), pc: Yes(Nat.is_lt(0n, c)), h: L.works(ask(w, bs), e, c)) -> F.Beats(F.Plan{15n, 1n}, F.Plan{X.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{15n, 1n}, F.Plan{X.area(e), 0n}), M.clash(pc))
    case 1n++k:
      F.beats_trans(F.Plan{15n, 1n}, F.Plan{15n, 1n+k}, F.Plan{X.area(e), 1n+k},
        (%lowest_one() : F.Beats(_, F.Plan{15n, 1n+k}); F.lowest_holds(~flat, ~least, 1n, k, {==})),
        F.bigger(15n, X.area(e), 1n+k, size_go(w, bs, e, 1n+k, want, {==}, h)))

def floor(+w: R.Rate, +bs: +List<R.Rate>, +want: U.positive(w)) -> X.Floor(ask(w, bs), F.Plan{15n, 1n}):
  e => c => pc => h => rival(w, bs, e, c, want, pc, h)

def core() -> C.Core(Rs.surge_alloy(), Q.chosen(), one()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.surge_alloy(), Q.chosen()):
  r => {==}

# THE BEST ANSWER FOR ONE SMELTER. w: any rate up to 4/5 surge alloy a second, not
# zero. bs: what there is of each item a second, enough copper, lead, titanium and
# silicon for w. Then one copy of the 5x3 meets the request for every arrival pattern,
# luck and timing (GenLaw.works), and nothing that does scores lower, or the same with
# fewer copies.
law best_one:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, one())
  X.Best(ask(w, bs), C.design_of(Q.chosen(), ask(w, bs), 1n), 1n)

def best_one(w, bs, want, fit, le):
  X.best_print(Q.chosen(), one(), ask(w, bs), core(), still(), Any.surge_any(), 1n, want, fit, le, F.Plan{15n, 1n}, {==}, floor(w, bs, want))

# n copies of it serve n times as much (not the best answer from two smelters on).
law copies_keep_up:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +n: Nat
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +enough: C.Shared(ask(w, bs), n, one())
  L.works(ask(w, bs), C.design_of(Q.chosen(), ask(w, bs), n), n)

def copies_keep_up(w, bs, n, want, fit, enough):
  C.copies_work(Q.chosen(), one(), ask(w, bs), core(), still(), Any.surge_any(), n, want, fit, enough)

def its_size() -> {X.area(U.base_of(Q.chosen())) == 15n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Q.chosen())) == 243n : Nat}:
  {==}
