import Base
import ../../model/GenGiftRecipes.bend as Rs
import ../../model/GenGifts.bend as Gf
import ../../model/GenSprings.bend as Sp
import ../../model/GenUp.bend as Up
import ../../model/PlastOilBest.bend as Be
import ../../model/PlastOilFirst.bend as First
import ../../model/Rate.bend as R

# The answer of PlastOilFirst, used on plain numbers. In the lists: titanium, plastanium, pods.

# One plastanium a second from 2 titanium and 2.5 spore pods, no oil from outside.
def order() -> Gf.Deal:
  Be.deal(R.Rate{1n, 0n}, [R.Rate{2n, 0n}, R.Rate{0n, 0n}, R.Rate{5n, 1n}], [R.Rate{0n, 0n}])

def one() -> Gf.Best(order(), Gf.design_of(order(), Be.own(), 1n), 1n):
  First.best(R.Rate{1n, 0n}, [R.Rate{2n, 0n}, R.Rate{0n, 0n}, R.Rate{5n, 1n}], [R.Rate{0n, 0n}], {==}, {==}, {==}, {==})

def one_cost() -> {Sp.cost(Gf.design_of(order(), Be.own(), 1n)) == 411n : Nat}:
  {==}

# A third of a plastanium a second, with more than enough: the same print.
def slow() -> Gf.Deal:
  Be.deal(R.Rate{1n, 2n}, [R.Rate{3n, 0n}, R.Rate{0n, 0n}, R.Rate{3n, 0n}], [R.Rate{0n, 0n}])

def third() -> Gf.Best(slow(), Gf.design_of(slow(), Be.own(), 1n), 1n):
  First.best(R.Rate{1n, 2n}, [R.Rate{3n, 0n}, R.Rate{0n, 0n}, R.Rate{3n, 0n}], [R.Rate{0n, 0n}], {==}, {==}, {==}, {==})

# What the print itself is proved to do.
def keeps_up() -> Up.AnyUp(Rs.plastanium_from_spores(), Be.items(), R.Rate{1n, 0n}):
  First.keeps_up()

def press_gives() -> Gf.AnyGive(Rs.plastanium_from_spores_gifts(), Rs.plastanium_from_spores(), Be.items(), R.Rate{1n, 0n}):
  First.press_gives()
