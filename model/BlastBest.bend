import Base
import ./BlastAny.bend as Ba
import ./BlastClose.bend as Bc
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorBlast.bend as Fl
import ./FloorSideTwo.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Rate.bend as R

# The best answer for blast compound up to 3/4 a second, what one mixer makes: the
# 4x2 of BlastOne.bend in one copy. It keeps up for every arrival pattern (BlastAny),
# and no print in any number of copies scores lower (FloorBlast). The rivals may
# have small and large power nodes.

# What one mixer makes a second: 3/4.
def one() -> R.Rate:
  R.Rate{3n, 3n}

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.blast_compound(), w, bs}

# The same speed as in FloorBlast.
def per() -> R.Rate:
  Ta.speed(Fl.blast_compound_kind())

def core() -> C.Core(Rs.blast_compound(), Bc.chosen(), one()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.blast_compound(), Bc.chosen()):
  r => {==}

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def shared_pos(w: R.Rate, +k: Nat, h: U.positive(w)) -> U.positive(M.share(w, k)):
  match w:
    case R.Rate{n, p}:
      h

# The limit of any number of mixers but none is at least that of one: 8 tiles.
def eight_least(m: Nat, pm: Yes(Nat.is_lt(0n, m))) -> Yes(Nat.is_le(8n, Rows.two_limit(m))):
  match m:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(8n, Rows.two_limit(0n))), A.false_true(pm))
    case 1n+k:
      Rows.two_least(k)

law blast_eight:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +d: G.Design
  for +n: Nat
  for +want: U.positive(w)
  for pn: Yes(Nat.is_lt(0n, n))
  for h: L.works(ask(w, bs), d, n)
  Yes(Nat.is_le(8n, X.area(d)))

def blast_eight(w, bs, d, n, want, pn, h):
  +m = X.makers_for(M.share(w, Nat.sub(n, 1n)), per())
  A.le_trans(8n, Rows.two_limit(m), X.area(d),
    eight_least(m, X.some_maker(M.share(w, Nat.sub(n, 1n)), per(), shared_pos(w, Nat.sub(n, 1n), want))),
    Fl.blast_compound_size()(w, bs, d, n, want, pn, h))

def eight(k: Nat) -> Nat:
  8n

def least(m: Nat) -> Yes(Nat.is_le(eight(1n), eight(1n+m))):
  {==}

def lowest_one() -> {F.lowest(~eight, 1n) == F.Plan{8n, 1n} : F.Plan}:
  {==}

def rival(+w: R.Rate, +bs: +List<R.Rate>, +e: G.Design, c: Nat, +want: U.positive(w), pc: Yes(Nat.is_lt(0n, c)), h: L.works(ask(w, bs), e, c)) -> F.Beats(F.Plan{8n, 1n}, F.Plan{X.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{8n, 1n}, F.Plan{X.area(e), 0n}), A.false_true(pc))
    case 1n++k:
      F.beats_trans(F.Plan{8n, 1n}, F.Plan{8n, 1n+k}, F.Plan{X.area(e), 1n+k},
        (%lowest_one() : F.Beats(_, F.Plan{8n, 1n+k}); F.lowest_holds(~eight, ~least, 1n, k, {==})),
        F.bigger(8n, X.area(e), 1n+k, blast_eight(w, bs, e, 1n+k, want, {==}, h)))

def floor(+w: R.Rate, +bs: +List<R.Rate>, +want: U.positive(w)) -> X.Floor(ask(w, bs), F.Plan{8n, 1n}):
  e => c => pc => h => rival(w, bs, e, c, want, pc, h)

# THE BEST ANSWER FOR ONE MIXER. w: any rate up to 3/4 blast compound a second, not
# zero. bs: what there is of each item a second, enough spore pods and pyratite for w.
# Then one copy of the 4x2 meets the request for every arrival pattern, luck and
# timing (GenLaw.works), and nothing that does scores lower, or the same with
# fewer copies.
law one_mixer:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, one())
  X.Best(ask(w, bs), C.design_of(Bc.chosen(), ask(w, bs), 1n), 1n)

def one_mixer(w, bs, want, fit, le):
  X.best_print(Bc.chosen(), one(), ask(w, bs), core(), still(), Ba.blast_any(), 1n, want, fit, le, F.Plan{8n, 1n}, {==}, floor(w, bs, want))

def its_size() -> {X.area(U.base_of(Bc.chosen())) == 8n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Bc.chosen())) == 61n : Nat}:
  {==}
