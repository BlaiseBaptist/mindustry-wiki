import Base
import ../../model/GenLaw.bend as L
import ../../model/GenLiquids.bend as W
import ../../model/GenWet.bend as Wet
import ../../model/GenWetRecipes.bend as Wr
import ../../model/PlastBest.bend as Best
import ../../model/PlastMade.bend as Md
import ../../model/Rate.bend as R

# The answers of PlastBest, used on plain numbers.

# One plastanium a second from 2 titanium and 15 oil.
def order() -> W.Order:
  W.Order{L.Request{Wr.plastanium(), R.Rate{1n, 0n}, [R.Rate{2n, 0n}, R.Rate{0n, 0n}]}, Wr.plastanium_drinks(), [R.Rate{15n, 0n}]}

def one() -> Wet.Best(order(), Wet.design_of(order(), Md.wet(), 1n), 1n):
  Best.one_best(R.Rate{1n, 0n}, [R.Rate{2n, 0n}, R.Rate{0n, 0n}], [R.Rate{15n, 0n}], {==}, {==}, ({==}, ({==}, Unit{})), {==})

def one_cost() -> {Wet.cost(Wet.design_of(order(), Md.wet(), 1n)) == 346n : Nat}:
  {==}
