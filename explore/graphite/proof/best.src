import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Final.bend as F
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PressFirst.bend as Any
import ./PressMade.bend as Q
import ./PressSize.bend as Z
import ./Rate.bend as R

# The best answer for graphite up to 2/3 a second, what one press makes: the 3x2
# in one copy. It keeps up for every arrival pattern (PressFirst), and no print
# in any number of copies scores lower, since none has fewer than 6 tiles
# (PressSize). Written after KilnBest of claude/bend2-metaglass, by pre.py from
# best.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What one press makes a second: 2/3.
def one() -> R.Rate:
  R.Rate{2n, 2n}

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.graphite(), w, bs}

def shared_pos(w: R.Rate, +k: Nat, h: U.positive(w)) -> Yes(Nat.is_lt(0n, R.num(M.share(w, k)))):
  match w:
    case R.Rate{n, p}:
      h

def legal_of(-A: Data, -B: Type, z: A & B) -> A:
  (a, b) = z
  a

# Every number of presss has the limit 8.
def six(k: Nat) -> Nat:
  6n

def size_go(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, n: Nat, +want: U.positive(w), pn: Yes(Nat.is_lt(0n, n)), h: L.works(ask(w, bs), d, n)) -> Yes(Nat.is_le(6n, X.area(d))):
  match n:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(6n, X.area(d))), M.clash(pn))
    case 1n++k:
      Z.six(d, M.share(w, Nat.sub(1n+k, 1n)), L.shares(bs, Nat.sub(1n+k, 1n)), shared_pos(w, Nat.sub(1n+k, 1n), want), legal_of(Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(1n+k, 1n)))), L.keeps_any(ask(w, bs), d, 1n+k), h))

law press_size:
  X.Size(Rs.graphite(), one(), k => 6n)

def press_size():
  +w => +bs => +d => +n => +want => pn => h => size_go(w, bs, d, n, want, pn, h)

def least(m: Nat) -> Yes(Nat.is_le(six(1n), six(1n+m))):
  {==}

def lowest_one() -> {F.lowest(~six, 1n) == F.Plan{6n, 1n} : F.Plan}:
  {==}

def rival(+w: R.Rate, +bs: +List<R.Rate>, +e: G.Design, c: Nat, +want: U.positive(w), pc: Yes(Nat.is_lt(0n, c)), h: L.works(ask(w, bs), e, c)) -> F.Beats(F.Plan{6n, 1n}, F.Plan{X.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{6n, 1n}, F.Plan{X.area(e), 0n}), M.clash(pc))
    case 1n++k:
      F.beats_trans(F.Plan{6n, 1n}, F.Plan{6n, 1n+k}, F.Plan{X.area(e), 1n+k},
        (%lowest_one() : F.Beats(_, F.Plan{6n, 1n+k}); F.lowest_holds(~six, ~least, 1n, k, {==})),
        F.bigger(6n, X.area(e), 1n+k, size_go(w, bs, e, 1n+k, want, {==}, h)))

def floor(+w: R.Rate, +bs: +List<R.Rate>, +want: U.positive(w)) -> X.Floor(ask(w, bs), F.Plan{6n, 1n}):
  e => c => pc => h => rival(w, bs, e, c, want, pc, h)

def core() -> C.Core(Rs.graphite(), Q.print(), one()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.graphite(), Q.print()):
  r => {==}

# THE BEST ANSWER FOR ONE PRESS. w: any rate up to 2/3 graphite a second, not
# zero. bs: what there is of each item a second, enough coal for w. Then
# one copy of the 3x2 meets the request for every arrival pattern, luck and
# timing (GenLaw.works), and nothing that does scores lower, or the same with
# fewer copies.
law best_one:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, one())
  X.Best(ask(w, bs), C.design_of(Q.print(), ask(w, bs), 1n), 1n)

def best_one(w, bs, want, fit, le):
  X.best_print(Q.print(), one(), ask(w, bs), core(), still(), Any.one_press(), 1n, want, fit, le, F.Plan{6n, 1n}, {==}, floor(w, bs, want))

def its_size() -> {X.area(U.base_of(Q.print())) == 6n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Q.print())) == 107n : Nat}:
  {==}
