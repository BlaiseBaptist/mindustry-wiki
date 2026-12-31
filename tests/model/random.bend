import Base
import ../../model/Final.bend as F
import ../../model/GenLaw.bend as GL
import ../../model/Machine.bend as M
import ../../model/RandBest.bend as Best
import ../../model/RandLaw.bend as L
import ../../model/RandMixedAny.bend as Any
import ../../model/RandMixedOne.bend as One
import ../../model/RandRates.bend as Rt
import ../../model/RandSize.bend as Z
import ../../model/RandTwoSize.bend as Two
import ../../model/RandWork.bend as W
import ../../model/Rate.bend as R

# Uses of the laws about prints for separators.

# One craft a second, a slower request than the print can do, with 5 slag a second there.
def slow() -> Best.Best(Rt.ask(None{}, R.Rate{1n, 0n}, R.Rate{5n, 0n}), One.plan(), 1n):
  Any.mixed_best_any(R.Rate{1n, 0n}, R.Rate{5n, 0n}, {==}, {==})

# Three copies for 5 crafts a second.
def three() -> L.works(Rt.ask(None{}, R.Rate{5n, 0n}, R.Rate{12n, 0n}), One.plan(), 3n):
  Any.mixed_any(R.Rate{5n, 0n}, R.Rate{12n, 0n}, 2n, {==}, {==})

# Two copies don't do them.
def two_short(h: Rt.Fits(R.Rate{5n, 0n}, 2n)) -> Empty:
  M.clash(h)

# And no print with one separator does 2 crafts a second in one copy.
def one_short(w: L.works(Rt.ask(None{}, R.Rate{2n, 0n}, R.Rate{12n, 0n}), One.plan(), 1n)) -> Empty:
  M.clash(W.needs(None{}, R.Rate{2n, 0n}, [], [R.Rate{12n, 0n}], One.plan(), 1n, w))

# The print is legal and as small as the limit.
def tight() -> {Z.area(One.plan()) == 8n : Nat}:
  {==}
