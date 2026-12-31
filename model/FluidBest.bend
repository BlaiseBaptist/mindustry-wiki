import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FluidClock.bend as C
import ./FluidFirst.bend as One
import ./FluidMade.bend as Md
import ./FluidSize.bend as Z
import ./GenCopies.bend as Co
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as Gp
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./Machine.bend as M
import ./Rate.bend as R

# The best print for one maker of slag, oil or cryofluid: it keeps up for every
# arrival pattern (FluidFirst), and no print in any number of copies scores lower,
# since none has fewer tiles (FluidSize). Written by explore/fluids/proof/pre.py
# from best.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}


def steps(z: C.Brew, +k: Nat) -> F.Beats(F.Plan{Z.least(z), 1n}, F.Plan{Z.least(z), 1n+k}):
  match z:
    case C.Slag{}:
      F.lowest_holds(~(k => 4n), ~(m => {==}), 1n, k, {==})
    case C.Oil{}:
      F.lowest_holds(~(k => 8n), ~(m => {==}), 1n, k, {==})
    case C.Cryo{}:
      F.lowest_holds(~(k => 8n), ~(m => {==}), 1n, k, {==})

def rival(+z: C.Brew, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +e: Gp.Well, c: Nat, +want: Up.positive(w), pc: Yes(Nat.is_lt(0n, c)), h: Gp.works(W.Order{L.Request{Md.recipe(z), w, bs}, Md.drinks(z), there}, e, c)) -> F.Beats(F.Plan{Z.least(z), 1n}, F.Plan{Gp.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{Z.least(z), 1n}, F.Plan{Gp.area(e), 0n}), M.clash(pc))
    case 1n++k:
      F.beats_trans(F.Plan{Z.least(z), 1n}, F.Plan{Z.least(z), 1n+k}, F.Plan{Gp.area(e), 1n+k}, steps(z, k), F.bigger(Z.least(z), Gp.area(e), 1n+k, Z.any_print(z, w, bs, there, e, 1n+k, want, h)))

def floor(+z: C.Brew, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +want: Up.positive(w)) -> Gp.Floor(W.Order{L.Request{Md.recipe(z), w, bs}, Md.drinks(z), there}, F.Plan{Z.least(z), 1n}):
  e => c => pc => h => rival(z, w, bs, there, e, c, want, pc, h)

# THE BEST ANSWER FOR ONE MAKER. z: slag, oil or cryofluid. w: any rate up to what
# one maker makes (12, 18, 12 a second), not zero. bs: what there is of each item a
# second, there: of water, both enough for w. Then one copy of the print keeps
# the request for every arrival pattern, luck and Float timing (GenPour.works), and
# nothing that does scores lower, or the same with fewer copies.
law best_one:
  for z: C.Brew
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: Co.Fits(L.Request{Md.recipe(z), w, bs})
  for +water: Wet.Water(W.Order{L.Request{Md.recipe(z), w, bs}, Md.drinks(z), there}, Gp.wet_print(Md.print(z)), Md.top(z))
  for +le: R.Le(w, Md.top(z))
  Gp.Best(W.Order{L.Request{Md.recipe(z), w, bs}, Md.drinks(z), there}, Gp.design_of(W.Order{L.Request{Md.recipe(z), w, bs}, Md.drinks(z), there}, Md.print(z), 1n), 1n)

def best_one(z, w, bs, there, want, fit, water, le):
  match z:
    case C.Slag{}:
      Gp.best_print(Md.print(C.Slag{}), Md.top(C.Slag{}), W.Order{L.Request{Md.recipe(C.Slag{}), w, bs}, Md.drinks(C.Slag{}), there}, Md.core(C.Slag{}), Md.placed(C.Slag{}), Md.laid(C.Slag{}), One.one_maker(C.Slag{}), 1n, want, fit, water, {==}, le, F.Plan{Z.least(C.Slag{}), 1n}, {==}, floor(C.Slag{}, w, bs, there, want))
    case C.Oil{}:
      Gp.best_print(Md.print(C.Oil{}), Md.top(C.Oil{}), W.Order{L.Request{Md.recipe(C.Oil{}), w, bs}, Md.drinks(C.Oil{}), there}, Md.core(C.Oil{}), Md.placed(C.Oil{}), Md.laid(C.Oil{}), One.one_maker(C.Oil{}), 1n, want, fit, water, {==}, le, F.Plan{Z.least(C.Oil{}), 1n}, {==}, floor(C.Oil{}, w, bs, there, want))
    case C.Cryo{}:
      Gp.best_print(Md.print(C.Cryo{}), Md.top(C.Cryo{}), W.Order{L.Request{Md.recipe(C.Cryo{}), w, bs}, Md.drinks(C.Cryo{}), there}, Md.core(C.Cryo{}), Md.placed(C.Cryo{}), Md.laid(C.Cryo{}), One.one_maker(C.Cryo{}), 1n, want, fit, water, {==}, le, F.Plan{Z.least(C.Cryo{}), 1n}, {==}, floor(C.Cryo{}, w, bs, there, want))

# Its tiles: 4, 8 and 8.
def its_size(z: C.Brew) -> {Gp.print_area(Md.print(z)) == Z.least(z) : Nat}:
  match z:
    case C.Slag{}:
      {==}
    case C.Oil{}:
      {==}
    case C.Cryo{}:
      {==}

def cost_of(z: C.Brew) -> Nat:
  match z:
    case C.Slag{}:
      122n
    case C.Oil{}:
      75n
    case C.Cryo{}:
      176n

def its_cost(z: C.Brew) -> {Gp.cost(Gp.made(Md.recipe(z), Md.drinks(z), Md.print(z), Md.top(z))) == cost_of(z) : Nat}:
  match z:
    case C.Slag{}:
      {==}
    case C.Oil{}:
      {==}
    case C.Cryo{}:
      {==}
