import Base
import ./Arith.bend as A
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./Game.bend as Game
import ./Machine.bend as M
import ./RandBest.bend as Best
import ./RandBestTwo.bend as Two
import ./RandLaw.bend as L
import ./RandPair.bend as P
import ./RandPairOne.bend as One
import ./RandRates.bend as Rt
import ./RandRecipes.bend as Rs
import ./Rate.bend as R
import ./Timing.bend as T

# The mixed 6x2 for every request: n copies of it serve every request that 2n separators can meet
# at all, if there is slag for them. And it is the best print for every request that takes more
# than one separator and no more than two.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Two machines a copy.
def Fits(+w: R.Rate, +n: Nat) -> Data:
  Rt.Fits(w, Nat.mul(n, 2n))

def can(+w: R.Rate, +n: Nat, h: Fits(w, n)) -> P.Can(L.work_rate(Rs.separating(), w), n):
  +r = {L.work_rate(Rs.separating(), w) : R.Rate}
  %A.mul_assoc(n, 2n, 35n) : T.Le(Nat.mul(R.num(r), 35n), Nat.mul(R.den(r), _))
  Rt.can(w, Nat.mul(n, 2n), h)

def twelves(+x: Nat, +y: Nat) -> {Nat.mul(12n, Nat.mul(x, Nat.mul(y, 2n))) == Nat.mul(24n, Nat.mul(x, y)) : Nat}:
  %A.mul_assoc(x, y, 2n) : {Nat.mul(12n, _) == Nat.mul(24n, Nat.mul(x, y)) : Nat}
  %A.mul_comm(2n, Nat.mul(x, y)) : {Nat.mul(12n, _) == Nat.mul(24n, Nat.mul(x, y)) : Nat}
  %A.mul_assoc(12n, 2n, Nat.mul(x, y)) : {_ == Nat.mul(24n, Nat.mul(x, y)) : Nat}
  {==}

# 7/3 of a share of w is at most the 8 a second of the one source.
def slag(w: R.Rate, +j: Nat, h: Fits(w, 1n+j)) -> Yes(R.is_le(GL.times(R.Rate{7n, 2n}, M.share(w, j)), R.Rate{8n, 0n})):
  match w:
    case R.Rate{+a, +p}:
      +q = {Nat.add(p, Nat.mul(j, 1n+p)) : Nat}
      %A.mul_comm(1n, Nat.mul(7n, a)) : T.Le(_, Nat.mul(8n, 1n+Nat.add(Nat.mul(2n, 1n+q), q)))
      %Equal.sym(Nat, Nat.mul(1n, Nat.mul(7n, a)), Nat.mul(7n, a), A.add_zero(Nat.mul(7n, a))) : T.Le(_, Nat.mul(8n, 1n+Nat.add(Nat.mul(2n, 1n+q), q)))
      %Equal.sym(Nat, 1n+Nat.add(Nat.mul(2n, 1n+q), q), Nat.mul(3n, 1n+q), Rt.den_three(q)) : T.Le(Nat.mul(7n, a), Nat.mul(8n, _))
      %A.mul_assoc(8n, 3n, 1n+q) : T.Le(Nat.mul(7n, a), _)
      %A.mul_comm(1n+p, 1n+j) : T.Le(Nat.mul(7n, a), Nat.mul(24n, _))
      %twelves(1n+p, 1n+j) : T.Le(Nat.mul(7n, a), _)
      Rt.told(a, p, Nat.mul(1n+j, 2n), h)

# The slag there is for each copy.
def Slag(+b: R.Rate, +e: Nat) -> Data:
  Yes(R.is_le(R.Rate{8n, 0n}, M.share(b, e)))

def enough(+w: R.Rate, +b: R.Rate, +e: Nat, +h: Fits(w, 1n+e), +s: Slag(b, e)) ->
    Yes(W.enough(Rs.separator_drinks(), [W.Source{2n, 0n, Game.South{}, R.Rate{8n, 0n}}], [b], M.share(w, e), e)):
  M.joined(R.is_le(GL.times(R.Rate{7n, 2n}, M.share(w, e)), R.Rate{8n, 0n}) && (R.is_le(R.Rate{8n, 0n}, M.share(b, e)) && R.is_le(R.Rate{8n, 0n}, W.most())), True{},
    M.joined(R.is_le(GL.times(R.Rate{7n, 2n}, M.share(w, e)), R.Rate{8n, 0n}), R.is_le(R.Rate{8n, 0n}, M.share(b, e)) && R.is_le(R.Rate{8n, 0n}, W.most()), slag(w, e, h),
      M.joined(R.is_le(R.Rate{8n, 0n}, M.share(b, e)), R.is_le(R.Rate{8n, 0n}, W.most()), s, {==})), {==})

def dry_legal(w: R.Rate) -> Yes(GL.legal(P.pair(), GL.Request{Rs.separating(), w, []})):
  {==}

def legal_at(+w: R.Rate, +b: R.Rate, +e: Nat, +h: Fits(w, 1n+e), +s: Slag(b, e)) -> Rt.Legal(None{}, w, b, One.plan(), e):
  M.joined(L.marked(Rt.ask(None{}, w, b), One.plan()), (W.laid(Rs.separator_drinks(), L.wet_of(One.plan())) && W.enough(Rs.separator_drinks(), Rt.sources(L.wet_of(One.plan())), [b], M.share(w, e), e)) &&
    GL.legal(P.pair(), GL.Request{Rs.separating(), M.share(w, e), []}), {==},
    M.joined(W.laid(Rs.separator_drinks(), L.wet_of(One.plan())) && W.enough(Rs.separator_drinks(), Rt.sources(L.wet_of(One.plan())), [b], M.share(w, e), e),
      GL.legal(P.pair(), GL.Request{Rs.separating(), M.share(w, e), []}),
      M.joined(W.laid(Rs.separator_drinks(), L.wet_of(One.plan())), W.enough(Rs.separator_drinks(), Rt.sources(L.wet_of(One.plan())), [b], M.share(w, e), e), {==},
        enough(w, b, e, h, s)), dry_legal(M.share(w, e))))

law legal:
  for +w: R.Rate
  for +b: R.Rate
  for +j: Nat
  for +h: Fits(w, 1n+j)
  for +s: Slag(b, j)
  Yes(L.legal(Rt.ask(None{}, w, b), One.plan(), 1n+j))

def legal(w, b, j, h, s):
  %Rt.less_one(j) : Rt.Legal(None{}, w, b, One.plan(), _)
  legal_at(w, b, j, h, s)

# w: the crafts wanted a second, up to 24/7 for each of the 1 + j copies. b: the slag there is,
# 8 a second for each copy.
law pair_any:
  for +w: R.Rate
  for +b: R.Rate
  for +j: Nat
  for +h: Fits(w, 1n+j)
  for +s: Slag(b, j)
  L.works(Rt.ask(None{}, w, b), One.plan(), 1n+j)

def pair_any(w, b, j, h, s):
  (legal(w, b, j, h, s), +rs => +gs => x => y => z => +l => +t =>
    One.keeps_at(t, l, L.work_rate(Rs.separating(), w), 1n+j, can(w, 1n+j, h), GL.asked(GL.supplied(L.dry(One.plan()), gs))))

# EVERY REQUEST THAT TAKES TWO SEPARATORS, OUTLETS MIXED: the 6x2 in one copy is the best.
law pair_best:
  for +w: R.Rate
  for +b: R.Rate
  for +big: Two.Big(w)
  for +h: Fits(w, 1n)
  for +s: Slag(b, 0n)
  Best.Best(Rt.ask(None{}, w, b), One.plan(), 1n)

def pair_best(w, b, big, h, s):
  Two.two_best(None{}, w, [], [b], big, One.plan(), {==}, pair_any(w, b, 0n, h, s))

# At full speed.
law pair_full:
  Best.Best(P.ask(), One.plan(), 1n)

def pair_full():
  Two.two_best(None{}, R.Rate{24n, 6n}, [], [R.Rate{8n, 0n}], {==}, One.plan(), {==}, One.pair_one())
