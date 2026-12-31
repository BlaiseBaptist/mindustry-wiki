import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorSand.bend as Fl
import ./FloorSideOne.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PulvFirst.bend as Any
import ./PulvMade.bend as Q
import ./Rate.bend as R

# The best answer for sand from scrap up to 3/2 a second, what one pulverizer
# makes: the 3x1 in one copy. It keeps up for every arrival pattern (PulvFirst),
# and no print in any number of copies scores lower, since none has fewer than 3
# tiles (FloorSand). Written after PressBest of claude/bend2-graphite, by pre.py
# from best.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What one pulverizer makes a second: 3/2.
def one() -> R.Rate:
  R.Rate{3n, 1n}

# The same as FloorTable writes it.
def speed() -> R.Rate:
  Ta.speed(Fl.sand_kind())

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.sand(), w, bs}

def shared_pos(w: R.Rate, +k: Nat, h: U.positive(w)) -> U.positive(M.share(w, k)):
  match w:
    case R.Rate{n, p}:
      h

def three(k: Nat) -> Nat:
  3n

# Any machine at all takes three tiles.
def some_room(m: Nat, some: Yes(Nat.is_lt(0n, m))) -> Yes(Nat.is_le(3n, Rows.one_limit(m))):
  match m:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(3n, Rows.one_limit(0n))), M.clash(some))
    case 1n+k:
      Rows.one_least(k)

def size_go(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +pn: Yes(Nat.is_lt(0n, n)), h: L.works(ask(w, bs), d, n)) -> Yes(Nat.is_le(3n, X.area(d))):
  +m = {X.makers_for(M.share(w, Nat.sub(n, 1n)), speed()) : Nat}
  A.le_trans(3n, Rows.one_limit(m), X.area(d), some_room(m, X.some_maker(M.share(w, Nat.sub(n, 1n)), speed(), shared_pos(w, Nat.sub(n, 1n), want))),
    Fl.sand_size()(w)(bs)(d)(n)(want)(pn)(h))

def least(m: Nat) -> Yes(Nat.is_le(three(1n), three(1n+m))):
  {==}

def lowest_one() -> {F.lowest(~three, 1n) == F.Plan{3n, 1n} : F.Plan}:
  {==}

def rival(+w: R.Rate, +bs: +List<R.Rate>, +e: G.Design, c: Nat, +want: U.positive(w), pc: Yes(Nat.is_lt(0n, c)), h: L.works(ask(w, bs), e, c)) -> F.Beats(F.Plan{3n, 1n}, F.Plan{X.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{3n, 1n}, F.Plan{X.area(e), 0n}), M.clash(pc))
    case 1n++k:
      F.beats_trans(F.Plan{3n, 1n}, F.Plan{3n, 1n+k}, F.Plan{X.area(e), 1n+k},
        (%lowest_one() : F.Beats(_, F.Plan{3n, 1n+k}); F.lowest_holds(~three, ~least, 1n, k, {==})),
        F.bigger(3n, X.area(e), 1n+k, size_go(w, bs, e, 1n+k, want, {==}, h)))

def floor(+w: R.Rate, +bs: +List<R.Rate>, +want: U.positive(w)) -> X.Floor(ask(w, bs), F.Plan{3n, 1n}):
  e => c => pc => h => rival(w, bs, e, c, want, pc, h)

def core() -> C.Core(Rs.sand(), Q.print(), one()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.sand(), Q.print()):
  r => {==}

# THE BEST ANSWER FOR ONE PULVERIZER. w: any rate up to 3/2 sand a second, not
# zero. bs: what there is of each item a second, enough scrap for w. Then one
# copy of the 3x1 meets the request for every arrival pattern, luck and timing
# (GenLaw.works), and nothing that does scores lower, or the same with fewer
# copies.
law best_one:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, one())
  X.Best(ask(w, bs), C.design_of(Q.print(), ask(w, bs), 1n), 1n)

def best_one(w, bs, want, fit, le):
  X.best_print(Q.print(), one(), ask(w, bs), core(), still(), Any.one_pulverizer(), 1n, want, fit, le, F.Plan{3n, 1n}, {==}, floor(w, bs, want))

def its_size() -> {X.area(U.base_of(Q.print())) == 3n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Q.print())) == 67n : Nat}:
  {==}
