import Base
import ../../model/FluidBest.bend as Bb
import ../../model/FluidClock.bend as C
import ../../model/FluidMade.bend as Md
import ../../model/FluidPodBest.bend as Pb
import ../../model/FluidPodFirst.bend as Pf
import ../../model/FluidTwinBest.bend as Tb
import ../../model/FluidTwinFirst.bend as Tf
import ../../model/GenLaw.bend as L
import ../../model/GenLiquids.bend as W
import ../../model/GenPour.bend as Gp
import ../../model/GenWet.bend as Wet
import ../../model/Rate.bend as R

# The laws of session fluids used on real requests: every condition
# is met by computation.

def order(+z: Pf.Goal, +w: R.Rate, +bs: +List<R.Rate>, +liquid: R.Rate) -> W.Order:
  W.Order{L.Request{Pf.recipe(z), w, bs}, Pf.drinks(z), [liquid]}

# 1 coal a second from 3 oil: one centrifuge, 4x2.
def one_coal() -> Wet.Best(order(Pf.Coal{}, R.Rate{1n, 0n}, [], R.Rate{3n, 0n}), Wet.design_of(order(Pf.Coal{}, R.Rate{1n, 0n}, [], R.Rate{3n, 0n}), Pf.print(Pf.Coal{}), 1n), 1n):
  Pb.best_pod(Pf.Coal{}, R.Rate{1n, 0n}, [], [R.Rate{3n, 0n}], {==}, {==}, ({==}, ({==}, Unit{})), {==})

# 3 coal a second from 9 oil: two centrifuges, 6x2.
def two_coal() -> Wet.Best(order(Pf.Coal{}, R.Rate{3n, 0n}, [], R.Rate{9n, 0n}), Wet.design_of(order(Pf.Coal{}, R.Rate{3n, 0n}, [], R.Rate{9n, 0n}), Tf.print(Pf.Coal{}), 1n), 1n):
  Tb.best_two(Pf.Coal{}, R.Rate{3n, 0n}, [], [R.Rate{9n, 0n}], {==}, {==}, ({==}, ({==}, Unit{})), {==}, {==})

# 1 spore pod a second from 30 water: two cultivators, 6x2.
def two_spores() -> Wet.Best(order(Pf.Spores{}, R.Rate{1n, 0n}, [], R.Rate{30n, 0n}), Wet.design_of(order(Pf.Spores{}, R.Rate{1n, 0n}, [], R.Rate{30n, 0n}), Tf.print(Pf.Spores{}), 1n), 1n):
  Tb.best_two(Pf.Spores{}, R.Rate{1n, 0n}, [], [R.Rate{30n, 0n}], {==}, {==}, ({==}, ({==}, Unit{})), {==}, {==})

# A maker whose goal is a liquid. there: what there is of the liquid it drinks.
def brew(+z: C.Brew, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> W.Order:
  W.Order{L.Request{Md.recipe(z), w, bs}, Md.drinks(z), there}

def one_slag() -> Gp.Best(brew(C.Slag{}, R.Rate{12n, 0n}, [R.Rate{6n, 0n}], []), Gp.design_of(brew(C.Slag{}, R.Rate{12n, 0n}, [R.Rate{6n, 0n}], []), Md.print(C.Slag{}), 1n), 1n):
  Bb.best_one(C.Slag{}, R.Rate{12n, 0n}, [R.Rate{6n, 0n}], [], {==}, {==}, Unit{}, {==})

def one_oil() -> Gp.Best(brew(C.Oil{}, R.Rate{9n, 0n}, [R.Rate{2n, 0n}], []), Gp.design_of(brew(C.Oil{}, R.Rate{9n, 0n}, [R.Rate{2n, 0n}], []), Md.print(C.Oil{}), 1n), 1n):
  Bb.best_one(C.Oil{}, R.Rate{9n, 0n}, [R.Rate{2n, 0n}], [], {==}, {==}, Unit{}, {==})

def one_cryo() -> Gp.Best(brew(C.Cryo{}, R.Rate{12n, 0n}, [R.Rate{1n, 0n}], [R.Rate{12n, 0n}]), Gp.design_of(brew(C.Cryo{}, R.Rate{12n, 0n}, [R.Rate{1n, 0n}], [R.Rate{12n, 0n}]), Md.print(C.Cryo{}), 1n), 1n):
  Bb.best_one(C.Cryo{}, R.Rate{12n, 0n}, [R.Rate{1n, 0n}], [R.Rate{12n, 0n}], {==}, {==}, ({==}, ({==}, Unit{})), {==})
