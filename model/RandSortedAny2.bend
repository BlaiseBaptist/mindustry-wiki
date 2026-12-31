import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./Game.bend as Game
import ./Machine.bend as M
import ./RandBest.bend as Best
import ./RandLaw.bend as L
import ./RandSortedOne2.bend as One
import ./RandOne.bend as O
import ./RandRates.bend as Rt
import ./RandRecipes.bend as Rs
import ./Rate.bend as R

# The 4x2 sorted for graphite (item 2), for every request: n copies of it serve every request that
# n separators can meet at all, if there is slag for them.
# Written by explore/random/table/finals.py.

def dry_legal(w: R.Rate) -> Rt.Yes(GL.legal(O.sorted(2n), GL.Request{Rs.separating(), w, []})):
  {==}

def legal_at(+w: R.Rate, +b: R.Rate, +e: Nat, +h: Rt.Fits(w, 1n+e), +s: Rt.Yes(R.is_le(R.Rate{4n, 0n}, M.share(b, e)))) -> Rt.Legal(Some{2n}, w, b, One.plan(), e):
  M.joined(L.marked(Rt.ask(Some{2n}, w, b), One.plan()), (W.laid(Rs.separator_drinks(), L.wet_of(One.plan())) && W.enough(Rs.separator_drinks(), Rt.sources(L.wet_of(One.plan())), [b], M.share(w, e), e)) &&
    GL.legal(O.sorted(2n), GL.Request{Rs.separating(), M.share(w, e), []}), {==},
    M.joined(W.laid(Rs.separator_drinks(), L.wet_of(One.plan())) && W.enough(Rs.separator_drinks(), Rt.sources(L.wet_of(One.plan())), [b], M.share(w, e), e),
      GL.legal(O.sorted(2n), GL.Request{Rs.separating(), M.share(w, e), []}),
      M.joined(W.laid(Rs.separator_drinks(), L.wet_of(One.plan())), W.enough(Rs.separator_drinks(), Rt.sources(L.wet_of(One.plan())), [b], M.share(w, e), e), {==},
        Rt.enough_slag(w, b, e, 0n, 0n, Game.West{}, h, s)), dry_legal(M.share(w, e))))

law legal:
  for +w: R.Rate
  for +b: R.Rate
  for +j: Nat
  for +h: Rt.Fits(w, 1n+j)
  for +s: Rt.Yes(R.is_le(R.Rate{4n, 0n}, M.share(b, j)))
  Rt.Yes(L.legal(Rt.ask(Some{2n}, w, b), One.plan(), 1n+j))

def legal(w, b, j, h, s):
  %Rt.less_one(j) : Rt.Legal(Some{2n}, w, b, One.plan(), _)
  legal_at(w, b, j, h, s)

# w: the crafts wanted a second, up to 12/7 for each of the 1 + j copies. b: the slag there is,
# 4 a second for each copy.
law sorted_any:
  for +w: R.Rate
  for +b: R.Rate
  for +j: Nat
  for +h: Rt.Fits(w, 1n+j)
  for +s: Rt.Yes(R.is_le(R.Rate{4n, 0n}, M.share(b, j)))
  L.works(Rt.ask(Some{2n}, w, b), One.plan(), 1n+j)

def sorted_any(w, b, j, h, s):
  (legal(w, b, j, h, s), +rs => +gs => x => y => z => +l => +t =>
    One.keeps_at(t, l, L.work_rate(Rs.separating(), w), 1n+j, Rt.can(w, 1n+j, h), GL.asked(GL.supplied(L.dry(One.plan()), gs))))

# EVERY REQUEST THAT ONE SEPARATOR CAN MEET, GRAPHITE ON ITS OWN: the 4x2 in one copy is the best.
law sorted_best_any:
  for +w: R.Rate
  for +b: R.Rate
  for +h: Rt.Fits(w, 1n)
  for +s: Rt.Yes(R.is_le(R.Rate{4n, 0n}, M.share(b, 0n)))
  Best.Best(Rt.ask(Some{2n}, w, b), One.plan(), 1n)

def sorted_best_any(w, b, h, s):
  Best.eight_best(Some{2n}, w, [], [b], One.plan(), {==}, sorted_any(w, b, 0n, h, s))
