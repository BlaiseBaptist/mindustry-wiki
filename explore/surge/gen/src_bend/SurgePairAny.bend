import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraBelt.bend as Bq
import ./PyraSlow.bend as Sl
import ./Rate.bend as R
import ./SurgePairClose.bend as Pc
import ./SurgePairExit.bend as Ex
import ./SurgePairSoft.bend as Ps

# THE 6x4 FOR TWO SURGE SMELTERS (24 tiles, cost 491) KEEPS UP AT EVERY RATE UP TO
# 8/5 SURGE ALLOY A SECOND, whatever pattern copper, lead, titanium and silicon come in
# as long as they keep the guarantee, and for every neighbour order: under Nominal timing
# it delivers the alloy, under Float the smelters do the work for it.
# Written by explore/surge/gen/gen_pairany.py and fill.py.

# The rows of the slow table never move on by more than the way out allows.
def slow_rises() -> M.Yes(Ex.rises(Sl.slow(), Sl.slow())):
  {==}

law surge_pair_any:
  U.AnyUp(Rs.surge_alloy(), Pc.chosen(), R.Rate{8n, 4n})

def surge_pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    Pc.held(Bq.ins(), Sl.slow(), Bq.ins_closed(), Sl.slow_closed(), slow_rises(), {==}, {==}, {==}, {==}, Ps.ins_soft(), rs, gs, r, l, le, h, g)
