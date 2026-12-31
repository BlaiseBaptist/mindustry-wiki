import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PyraLast.bend as Tl
import ./PyraSlow.bend as Sl
import ./Rate.bend as R
import ./SurgeClimb.bend as Cl
import ./SurgeClose.bend as C

# THE 5x3 FOR ONE SURGE SMELTER (15 tiles, cost 243) KEEPS UP AT EVERY RATE UP TO
# 4/5 SURGE ALLOY A SECOND, whatever pattern copper, lead, titanium and silicon come in
# as long as they keep the guarantee, and for every neighbour order: under Nominal timing
# it delivers the alloy, under Float the smelter does the work for it.
# Written by explore/surge/gen/gen_any.py and fill.py.
law surge_any:
  U.AnyUp(Rs.surge_alloy(), C.chosen(), R.Rate{4n, 4n})

def surge_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Sl.slow(), Tl.outs(), Sl.slow_closed(), Tl.outs_closed(), {==}, {==}, {==}, {==}, Cl.slow_soft(), rs, gs, r, l, le, h, g)
