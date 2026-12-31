import Base
import ./Final.bend as F
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Ws
import ./MultiAny.bend as Ma
import ./MultiFloor.bend as Fl
import ./MultiGoal.bend as Go
import ./Rate.bend as R

# THE BEST ANSWER FOR GRAPHITE IN ONE MULTI-PRESS, nothing left open. w: any rate up
# to 4 graphite a second, not zero. bs, there: what there is of each item and
# of water a second, enough for w. Then one copy of the 3x4 (12 tiles, cost 288) meets the request
# for every arrival pattern of the coal, luck and timing (GenLiquids.works), and
# nothing built of multi-presses that does scores lower, or the same with fewer
# copies: with any number of presses, idle ones too, and small and large nodes.
law one_multi_press:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(L.Request{Ws.graphite_with_water(), w, bs})
  for +water: Wet.Water(Go.ask(w, bs, there), Go.print(), Go.one())
  for +le: R.Le(w, Go.one())
  Wet.Best(Go.ask(w, bs, there), Wet.design_of(Go.ask(w, bs, there), Go.print(), 1n), 1n)

def low_one(-X: F.Plan -> Type, h: X(F.lowest(~(m => Fl.limit(m)), 1n))) -> X(F.Plan{12n, 1n}):
  h

def one_multi_press(w, bs, there, want, fit, water, le):
  Go.best(w, bs, there, Ma.multi_any(), want, fit, water, le,
    low_one(p => Wet.Floor(Go.ask(w, bs, there), p),
      (%Go.one_press(w, want, le) : Wet.Floor(Go.ask(w, bs, there), F.lowest(~(m => Fl.limit(m)), _)); Fl.floor(w, bs, Ws.graphite_with_water_drinks(), there, want))))
