import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FluidPodFirst.bend as C
import ./FluidPodSize.bend as Z
import ./GenCopies.bend as Co
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./Machine.bend as M
import ./Rate.bend as R

# The best print for one centrifuge or one cultivator: it keeps up (FluidPodFirst),
# and no print in any number of copies scores lower, since none has fewer tiles
# (FluidPodSize). Written by explore/fluids/proof/pre.py from podbest.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}


def rival(+z: C.Goal, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +e: W.Wet, c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: W.works(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, e, c)) -> F.Beats(F.Plan{8n, 1n}, F.Plan{Wet.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{8n, 1n}, F.Plan{Wet.area(e), 0n}), M.clash(pc))
    case 1n++k:
      F.beats_trans(F.Plan{8n, 1n}, F.Plan{8n, 1n+k}, F.Plan{Wet.area(e), 1n+k}, F.lowest_holds(~(k => 8n), ~(m => {==}), 1n, k, {==}), F.bigger(8n, Wet.area(e), 1n+k, Z.any_pod(z, w, bs, there, e, 1n+k, h)))

def floor(+z: C.Goal, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> Wet.Floor(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, F.Plan{8n, 1n}):
  e => c => pc => h => rival(z, w, bs, there, e, c, pc, h)

# THE BEST ANSWER FOR ONE MAKER. z: coal from oil, or spores from water. w: any rate
# up to what one maker makes (2 and 3/5 a second), not zero. there: of the liquid
# there is enough for w. Then one copy of the 4x2 keeps the request for every order
# of neighbours and both timings, and nothing that does scores lower, or the same
# with fewer copies.
law best_pod:
  for z: C.Goal
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: Co.Fits(L.Request{C.recipe(z), w, bs})
  for +water: Wet.Water(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, C.print(z), C.top(z))
  for +le: R.Le(w, C.top(z))
  Wet.Best(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, Wet.design_of(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, C.print(z), 1n), 1n)

def best_pod(z, w, bs, there, want, fit, water, le):
  match z:
    case C.Coal{}:
      Wet.best_print(C.print(C.Coal{}), C.top(C.Coal{}), W.Order{L.Request{C.recipe(C.Coal{}), w, bs}, C.drinks(C.Coal{}), there}, C.core(C.Coal{}), C.placed(C.Coal{}), C.laid(C.Coal{}), C.one_pod(C.Coal{}), 1n, want, fit, water, le, F.Plan{8n, 1n}, {==}, floor(C.Coal{}, w, bs, there))
    case C.Spores{}:
      Wet.best_print(C.print(C.Spores{}), C.top(C.Spores{}), W.Order{L.Request{C.recipe(C.Spores{}), w, bs}, C.drinks(C.Spores{}), there}, C.core(C.Spores{}), C.placed(C.Spores{}), C.laid(C.Spores{}), C.one_pod(C.Spores{}), 1n, want, fit, water, le, F.Plan{8n, 1n}, {==}, floor(C.Spores{}, w, bs, there))

def its_size(z: C.Goal) -> {Wet.print_area(C.print(z)) == 8n : Nat}:
  match z:
    case C.Coal{}:
      {==}
    case C.Spores{}:
      {==}

def cost_of(z: C.Goal) -> Nat:
  match z:
    case C.Coal{}:
      100n
    case C.Spores{}:
      70n

def its_cost(z: C.Goal) -> {Wet.cost(Wet.made(C.recipe(z), C.drinks(z), C.print(z), C.top(z))) == cost_of(z) : Nat}:
  match z:
    case C.Coal{}:
      {==}
    case C.Spores{}:
      {==}
