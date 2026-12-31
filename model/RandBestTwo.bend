import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./GenLaw.bend as GL
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBest.bend as Best
import ./RandLaw.bend as L
import ./RandRecipes.bend as Rs
import ./RandSize.bend as Z
import ./RandTwoSize.bend as T
import ./RandWork.bend as K
import ./Rate.bend as R

# The best answer for two separators. A request that takes more than one of them takes two in one
# copy, which are 12 tiles or more (RandTwoSize), or two copies or more of 8 tiles each, which
# score 19.2 or more.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# More work than one separator can do.
def Big(+want: R.Rate) -> Data:
  Yes(Nat.is_lt(R.den(L.work_rate(Rs.separating(), want)), R.num(L.work_rate(Rs.separating(), want))))

def no_loop(+a: Nat, h: Yes(Nat.is_lt(a, a))) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(a, a), False{}, Equal.sym(Bool, Nat.is_lt(a, a), True{}, h), A.lt_irrefl(a)))

def two_of(+d: Nat, +a: Nat, m: Nat, +big: Yes(Nat.is_lt(d, a)), +h: Yes(Nat.is_le(a, Nat.mul(d, Nat.mul(1n, m))))) -> Yes(Nat.is_lt(1n, m)):
  match m:
    case 0n:
      Empty.absurd(Yes(Nat.is_lt(1n, 0n)), no_loop(d, A.lt_le_trans(d, a, d, big, A.le_trans(a, Nat.mul(d, 0n), d, h, (%A.mul_comm(0n, d) : Yes(Nat.is_le(_, d)); A.zero_le(d))))))
    case 1n:
      Empty.absurd(Yes(Nat.is_lt(1n, 1n)), no_loop(d, A.lt_le_trans(d, a, d, big, A.le_trans(a, Nat.mul(d, 1n), d, h, (%A.mul_comm(1n, d) : Yes(Nat.is_le(_, d)); %A.add_comm(0n, d) : Yes(Nat.is_le(_, d)); A.le_refl(d))))))
    case 2n+k:
      {==}

# What scores no better than 12 tiles in one copy.
def rivals(+b: Nat, c: Nat, pc: Yes(Nat.is_lt(0n, c)), +eight: Yes(Nat.is_le(8n, b)), one: {c == 1n : Nat} -> Yes(Nat.is_le(12n, b))) -> F.Beats(F.Plan{12n, 1n}, F.Plan{b, c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{12n, 1n}, F.Plan{b, 0n}), M.clash(pc))
    case 1n:
      F.bigger(12n, b, 1n, one({==}))
    case 2n++k:
      F.beats_trans(F.Plan{12n, 1n}, F.Plan{8n, 2n}, F.Plan{b, 2n+k}, Inl{{==}},
        F.beats_trans(F.Plan{8n, 2n}, F.Plan{8n, 2n+k}, F.Plan{b, 2n+k}, F.more(8n, 2n, 2n+k, A.zero_le(k)), F.bigger(8n, b, 2n+k, eight)))

def alone(+goal: Maybe<&2, Nat>, +want: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +big: Big(want), +e: L.Plan, +c: Nat, +h: Yes(L.legal(Best.separators(goal, want, bs, there), e, c)), +n: K.Enough(want, e, c), +one: {c == 1n : Nat}) -> Yes(Nat.is_le(12n, Z.area(e))):
  T.two_separators(goal, want, bs, there, e, c, h,
    two_of(R.den(L.work_rate(Rs.separating(), want)), R.num(L.work_rate(Rs.separating(), want)), GL.makers(K.tiles_in(e)), big,
      (%one : Yes(Nat.is_le(R.num(L.work_rate(Rs.separating(), want)), Nat.mul(R.den(L.work_rate(Rs.separating(), want)), Nat.mul(_, GL.makers(K.tiles_in(e))))));  n)))

def rival(+goal: Maybe<&2, Nat>, +want: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +big: Big(want), +e: L.Plan, +c: Nat, +pc: Yes(Nat.is_lt(0n, c)), w: L.works(Best.separators(goal, want, bs, there), e, c)) -> F.Beats(F.Plan{12n, 1n}, F.Plan{Z.area(e), c}):
  (+h, k) = w
  +n = {K.needs(goal, want, bs, there, e, c, (h, k)) : K.Enough(want, e, c)}
  rivals(Z.area(e), c, pc, Z.eight(goal, want, bs, there, e, c, h), +one => alone(goal, want, bs, there, big, e, c, h, n, one))

# A print of 12 tiles that serves a request for more than one separator is the best answer to it.
law two_best:
  for +goal: Maybe<&2, Nat>
  for +want: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +big: Big(want)
  for +p: L.Plan
  for +size: {Z.area(p) == 12n : Nat}
  for w: L.works(Best.separators(goal, want, bs, there), p, 1n)
  Best.Best(Best.separators(goal, want, bs, there), p, 1n)

def two_best(goal, want, bs, there, big, p, size, w):
  ({==}, (w, +e => +c => +pc => h => %Equal.sym(Nat, Z.area(p), 12n, size) : F.Beats(F.Plan{_, 1n}, F.Plan{Z.area(e), c})
    rival(goal, want, bs, there, big, e, c, pc, h)))
