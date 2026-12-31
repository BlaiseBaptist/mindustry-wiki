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
import ./WeaverAny.bend as Pa
import ./WeaverClose.bend as Any
import ./WeaverSize.bend as Z
import ./Machine.bend as M
import ./Rate.bend as R

# The best answer for phase fabric up to 1/2 a second, what one weaver makes: the 4x2
# in one copy. It keeps up for every arrival pattern (WeaverAny), and no print in
# any number of copies scores lower, since none has fewer than 8 tiles
# (WeaverSize). The rivals may have small and large power nodes.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What one weaver makes a second: 1/2.
def one() -> R.Rate:
  R.Rate{1n, 1n}

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.phase_fabric(), w, bs}

def shared_pos(w: R.Rate, +k: Nat, h: U.positive(w)) -> Yes(Nat.is_lt(0n, R.num(M.share(w, k)))):
  match w:
    case R.Rate{n, p}:
      h

def legal_of(-A: Data, -B: Type, z: A & B) -> A:
  (a, b) = z
  a

# Every number of weavers has the limit 8.
def eight(k: Nat) -> Nat:
  8n

def size_go(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, n: Nat, +want: U.positive(w), pn: Yes(Nat.is_lt(0n, n)), h: L.works(ask(w, bs), d, n)) -> Yes(Nat.is_le(8n, X.area(d))):
  match n:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(8n, X.area(d))), M.clash(pn))
    case 1n++k:
      Z.eight(d, M.share(w, Nat.sub(1n+k, 1n)), L.shares(bs, Nat.sub(1n+k, 1n)), shared_pos(w, Nat.sub(1n+k, 1n), want), legal_of(Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(1n+k, 1n)))), L.keeps_any(ask(w, bs), d, 1n+k), h))

law weaver_size:
  X.Size(Rs.phase_fabric(), one(), k => 8n)

def weaver_size():
  +w => +bs => +d => +n => +want => pn => h => size_go(w, bs, d, n, want, pn, h)

def least(m: Nat) -> Yes(Nat.is_le(eight(1n), eight(1n+m))):
  {==}

def lowest_one() -> {F.lowest(~eight, 1n) == F.Plan{8n, 1n} : F.Plan}:
  {==}

def rival(+w: R.Rate, +bs: +List<R.Rate>, +e: G.Design, c: Nat, +want: U.positive(w), pc: Yes(Nat.is_lt(0n, c)), h: L.works(ask(w, bs), e, c)) -> F.Beats(F.Plan{8n, 1n}, F.Plan{X.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{8n, 1n}, F.Plan{X.area(e), 0n}), M.clash(pc))
    case 1n++k:
      F.beats_trans(F.Plan{8n, 1n}, F.Plan{8n, 1n+k}, F.Plan{X.area(e), 1n+k},
        (%lowest_one() : F.Beats(_, F.Plan{8n, 1n+k}); F.lowest_holds(~eight, ~least, 1n, k, {==})),
        F.bigger(8n, X.area(e), 1n+k, size_go(w, bs, e, 1n+k, want, {==}, h)))

def floor(+w: R.Rate, +bs: +List<R.Rate>, +want: U.positive(w)) -> X.Floor(ask(w, bs), F.Plan{8n, 1n}):
  e => c => pc => h => rival(w, bs, e, c, want, pc, h)

def core() -> C.Core(Rs.phase_fabric(), Any.chosen(), one()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.phase_fabric(), Any.chosen()):
  r => {==}

# THE BEST ANSWER FOR ONE WEAVER. w: any rate up to 1/2 phase fabric a second, not
# zero. bs: what there is of each item a second, enough sand and thorium for w. Then
# one copy of the 4x2 meets the request for every arrival pattern, luck and
# timing (GenLaw.works), and nothing that does scores lower, or the same with
# fewer copies.
law one_weaver:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, one())
  X.Best(ask(w, bs), C.design_of(Any.chosen(), ask(w, bs), 1n), 1n)

def one_weaver(w, bs, want, fit, le):
  X.best_print(Any.chosen(), one(), ask(w, bs), core(), still(), Pa.weaver_any(), 1n, want, fit, le, F.Plan{8n, 1n}, {==}, floor(w, bs, want))

def its_size() -> {X.area(U.base_of(Any.chosen())) == 8n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Any.chosen())) == 338n : Nat}:
  {==}
