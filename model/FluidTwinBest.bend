import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FluidPodFirst.bend as C
import ./FluidPodSize.bend as Z
import ./FluidTwinFirst.bend as T
import ./FluidTwinSize.bend as Ts
import ./GenCopies.bend as Co
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./Machine.bend as M
import ./Rate.bend as R

# The best print for two centrifuges or two cultivators: it keeps up (FluidTwinFirst),
# a single print with fewer tiles doesn't (FluidTwinSize), and two or more copies of
# anything score higher (FluidPodSize). Written by explore/fluids/proof/pre.py from
# twinbest.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}


# The tiles a copy needs for the work of m makers.
def tiles(m: Nat) -> Nat:
  match m:
    case 0n:
      8n
    case 1n:
      8n
    case 2n++i:
      12n

def tiles_least(m: Nat) -> Yes(Nat.is_le(8n, tiles(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n+i:
      {==}

def tiles_one(m: Nat, +h: Yes(Nat.is_le(m, 1n))) -> {tiles(m) == 8n : Nat}:
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n++i:
      Empty.absurd({12n == 8n : Nat}, M.clash(h))

# One copy of 12 tiles beats two or more copies of 8.
def copies_lose(+k: Nat) -> F.Beats(F.Plan{12n, 1n}, F.Plan{8n, 2n+k}):
  %tiles_one(F.ceil(2n, 1n+k), F.ceil_least(2n, 1n+k, 1n, A.zero_le(Nat.mul(1n, k)))) : F.Beats(F.Plan{12n, 1n}, F.Plan{_, 2n+k})
  F.lowest_holds(~(m => tiles(m)), ~(m => tiles_least(m)), 2n, 1n+k, {==})

def rival(+z: C.Goal, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +more: {R.is_le(w, C.top(z)) == False{} : Bool}, +e: W.Wet, c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: W.works(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, e, c)) -> F.Beats(F.Plan{12n, 1n}, F.Plan{Wet.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{12n, 1n}, F.Plan{Wet.area(e), 0n}), M.clash(pc))
    case 1n:
      F.bigger(12n, Wet.area(e), 1n, Ts.two_makers(z, w, bs, there, more, e, h))
    case 2n++k:
      F.beats_trans(F.Plan{12n, 1n}, F.Plan{8n, 2n+k}, F.Plan{Wet.area(e), 2n+k}, copies_lose(k), F.bigger(8n, Wet.area(e), 2n+k, Z.any_pod(z, w, bs, there, e, 2n+k, h)))

def floor(+z: C.Goal, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +more: {R.is_le(w, C.top(z)) == False{} : Bool}) -> Wet.Floor(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, F.Plan{12n, 1n}):
  e => c => pc => h => rival(z, w, bs, there, more, e, c, pc, h)

# THE BEST ANSWER FOR TWO MAKERS. z: coal from oil, or spores from water. w: any rate
# above what one maker makes (2 and 3/5 a second) and up to what two make (4 and 6/5).
# there: of the liquid there is enough for w. Then one copy of the 6x2 keeps the
# request for every order of neighbours and both timings, and nothing that does scores
# lower, or the same with fewer copies.
law best_two:
  for z: C.Goal
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: Co.Fits(L.Request{C.recipe(z), w, bs})
  for +water: Wet.Water(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, T.print(z), T.top(z))
  for +le: R.Le(w, T.top(z))
  for +more: {R.is_le(w, C.top(z)) == False{} : Bool}
  Wet.Best(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, Wet.design_of(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, T.print(z), 1n), 1n)

def best_two(z, w, bs, there, want, fit, water, le, more):
  match z:
    case C.Coal{}:
      Wet.best_print(T.print(C.Coal{}), T.top(C.Coal{}), W.Order{L.Request{C.recipe(C.Coal{}), w, bs}, C.drinks(C.Coal{}), there}, T.core(C.Coal{}), T.placed(C.Coal{}), T.laid(C.Coal{}), T.two_pods(C.Coal{}), 1n, want, fit, water, le, F.Plan{12n, 1n}, {==}, floor(C.Coal{}, w, bs, there, more))
    case C.Spores{}:
      Wet.best_print(T.print(C.Spores{}), T.top(C.Spores{}), W.Order{L.Request{C.recipe(C.Spores{}), w, bs}, C.drinks(C.Spores{}), there}, T.core(C.Spores{}), T.placed(C.Spores{}), T.laid(C.Spores{}), T.two_pods(C.Spores{}), 1n, want, fit, water, le, F.Plan{12n, 1n}, {==}, floor(C.Spores{}, w, bs, there, more))

def its_size(z: C.Goal) -> {Wet.print_area(T.print(z)) == 12n : Nat}:
  match z:
    case C.Coal{}:
      {==}
    case C.Spores{}:
      {==}

def cost_of(z: C.Goal) -> Nat:
  match z:
    case C.Coal{}:
      195n
    case C.Spores{}:
      135n

def its_cost(z: C.Goal) -> {Wet.cost(Wet.made(C.recipe(z), C.drinks(z), T.print(z), T.top(z))) == cost_of(z) : Nat}:
  match z:
    case C.Coal{}:
      {==}
    case C.Spores{}:
      {==}
