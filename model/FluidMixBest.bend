import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FluidClock.bend as C
import ./FluidMixFirst.bend as Df
import ./FluidMixMade.bend as Dm
import ./FluidSize.bend as Z
import ./FluidTwinBest.bend as Tb
import ./GenCopies.bend as Co
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as Gp
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Rs
import ./Machine.bend as M
import ./Rate.bend as R

# The best print for two cryofluid mixers, but for one open argument. It keeps up
# (FluidMixFirst), two or more copies of anything score higher (FluidSize), and a single
# print has 12 tiles or more (FluidMixSize). That one of 12 to 14 tiles doesn't do is
# not proved: whoever uses the law must bring it, as the argument small.
# Written by explore/fluids/proof/mix.py.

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
      15n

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
      Empty.absurd({15n == 8n : Nat}, M.clash(h))

# One copy of 15 tiles beats two or more copies of 8.
def copies_lose(+k: Nat) -> F.Beats(F.Plan{15n, 1n}, F.Plan{8n, 2n+k}):
  %tiles_one(F.ceil(2n, 1n+k), F.ceil_least(2n, 1n+k, 1n, A.zero_le(Nat.mul(1n, k)))) : F.Beats(F.Plan{15n, 1n}, F.Plan{_, 2n+k})
  F.lowest_holds(~(m => tiles(m)), ~(m => tiles_least(m)), 2n, 1n+k, {==})

def rival(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +want: Up.positive(w), small: @e:Gp.Well -> @h:Gp.works(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, e, 1n) -> Yes(Nat.is_le(15n, Gp.area(e))), +e: Gp.Well, c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: Gp.works(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, e, c)) -> F.Beats(F.Plan{15n, 1n}, F.Plan{Gp.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{15n, 1n}, F.Plan{Gp.area(e), 0n}), M.clash(pc))
    case 1n:
      F.bigger(15n, Gp.area(e), 1n, small(e, h))
    case 2n++k:
      F.beats_trans(F.Plan{15n, 1n}, F.Plan{8n, 2n+k}, F.Plan{Gp.area(e), 2n+k}, copies_lose(k), F.bigger(8n, Gp.area(e), 2n+k, Z.any_print(C.Cryo{}, w, bs, there, e, 2n+k, want, h)))

def floor(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +want: Up.positive(w), small: @e:Gp.Well -> @h:Gp.works(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, e, 1n) -> Yes(Nat.is_le(15n, Gp.area(e)))) -> Gp.Floor(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, F.Plan{15n, 1n}):
  e => c => pc => h => rival(w, bs, there, want, small, e, c, pc, h)

# THE BEST ANSWER FOR TWO CRYOFLUID MIXERS, if small holds. w: any rate of cryofluid up
# to 24 a second, what two mixers make. bs: the titanium there is a second, enough for
# w. small: no single print under 15 tiles keeps the request; at 12 a second or less
# that is false (one mixer does it), at 24 a search found none, and in between it was
# not looked at. Then one copy of the 5x3 keeps it for every arrival pattern, luck
# and Float timing (GenPour.works), and nothing that does scores lower, or the same with
# fewer copies.
law best_two_mixers:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: Co.Fits(L.Request{Rs.cryofluid(), w, bs})
  for +water: Wet.Water(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, Gp.wet_print(Dm.print()), Dm.top())
  for +le: R.Le(w, Dm.top())
  for small: @e:Gp.Well -> @h:Gp.works(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, e, 1n) -> Yes(Nat.is_le(15n, Gp.area(e)))
  Gp.Best(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, Gp.design_of(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, Dm.print(), 1n), 1n)

def best_two_mixers(w, bs, there, want, fit, water, le, small):
  Gp.best_print(Dm.print(), Dm.top(), W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, Dm.core(), Dm.placed(), Dm.laid(), Df.two_mixers(), 1n, want, fit, water, {==}, le, F.Plan{15n, 1n}, {==}, floor(w, bs, there, want, small))

def its_size() -> {Gp.print_area(Dm.print()) == 15n : Nat}:
  {==}

# The search's print costs 390 and passes the tests, but is not proved here.
def its_cost() -> {Gp.cost(Gp.made(Rs.cryofluid(), Rs.cryofluid_drinks(), Dm.print(), Dm.top())) == 393n : Nat}:
  {==}
