import Base
import ./Final.bend as F
import ./FluidClock.bend as C
import ./FluidDuoFirst.bend as Df
import ./FluidDuoMade.bend as Dm
import ./FluidDuoSize.bend as Ds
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

# The best print for two spore presses: it keeps up (FluidDuoFirst), a single print
# with fewer tiles doesn't (FluidDuoSize), and two or more copies of anything score
# higher (FluidSize). Written by explore/fluids/proof/pre.py from duobest.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}


def rival(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +want: Up.positive(w), +more: {R.is_le(w, Ds.most()) == False{} : Bool}, +e: Gp.Well, c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: Gp.works(W.Order{L.Request{Rs.oil(), w, bs}, Rs.oil_drinks(), there}, e, c)) -> F.Beats(F.Plan{12n, 1n}, F.Plan{Gp.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{12n, 1n}, F.Plan{Gp.area(e), 0n}), M.clash(pc))
    case 1n:
      F.bigger(12n, Gp.area(e), 1n, Ds.two_presses_size(w, bs, there, want, more, e, h))
    case 2n++k:
      F.beats_trans(F.Plan{12n, 1n}, F.Plan{8n, 2n+k}, F.Plan{Gp.area(e), 2n+k}, Tb.copies_lose(k), F.bigger(8n, Gp.area(e), 2n+k, Z.any_print(C.Oil{}, w, bs, there, e, 2n+k, want, h)))

def floor(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +want: Up.positive(w), +more: {R.is_le(w, Ds.most()) == False{} : Bool}) -> Gp.Floor(W.Order{L.Request{Rs.oil(), w, bs}, Rs.oil_drinks(), there}, F.Plan{12n, 1n}):
  e => c => pc => h => rival(w, bs, there, want, more, e, c, pc, h)

# THE BEST ANSWER FOR TWO SPORE PRESSES. w: any rate of oil above 200/11 a second
# (18.18; one press makes 18) and up to 36, what two make. bs: the spore pods there
# are a second, enough for w. Then one copy of the 4x3 keeps the request for every
# arrival pattern, luck and Float timing (GenPour.works), and nothing that does scores
# lower, or the same with fewer copies.
law best_two_presses:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: Co.Fits(L.Request{Rs.oil(), w, bs})
  for +water: Wet.Water(W.Order{L.Request{Rs.oil(), w, bs}, Rs.oil_drinks(), there}, Gp.wet_print(Dm.print()), Dm.top())
  for +le: R.Le(w, Dm.top())
  for +more: {R.is_le(w, Ds.most()) == False{} : Bool}
  Gp.Best(W.Order{L.Request{Rs.oil(), w, bs}, Rs.oil_drinks(), there}, Gp.design_of(W.Order{L.Request{Rs.oil(), w, bs}, Rs.oil_drinks(), there}, Dm.print(), 1n), 1n)

def best_two_presses(w, bs, there, want, fit, water, le, more):
  Gp.best_print(Dm.print(), Dm.top(), W.Order{L.Request{Rs.oil(), w, bs}, Rs.oil_drinks(), there}, Dm.core(), Dm.placed(), Dm.laid(), Df.two_presses(), 1n, want, fit, water, {==}, le, F.Plan{12n, 1n}, {==}, floor(w, bs, there, want, more))

def its_size() -> {Gp.print_area(Dm.print()) == 12n : Nat}:
  {==}

# A router in place of the gate costs 142 and passes the tests, but is not proved here.
def its_cost() -> {Gp.cost(Gp.made(Rs.oil(), Rs.oil_drinks(), Dm.print(), Dm.top())) == 145n : Nat}:
  {==}

# The request of two presses, 36 a second, is above what one makes.
def full_is_more() -> {R.is_le(Dm.top(), Ds.most()) == False{} : Bool}:
  {==}
