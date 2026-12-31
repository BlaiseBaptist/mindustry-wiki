import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraBelt.bend as Bq
import ./PyraSlow.bend as Sl
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./SurgeOne.bend as On
import ./SurgePair.bend as Pa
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

def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def quick_is() -> {Pa.quick() == 43003360 : U32}:
  {==}

# The tables with the speed by its name. (The kernel must not compare the name with its
# number inside the check of a table: it would run the whole check.)
def ins_ok() -> M.Yes(Ta.pages_fine(Bq.ins(), Bq.ins(), Pa.quick(), 15n, True{})):
  %Equal.sym(U32, Pa.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Bq.ins(), Bq.ins(), _, 15n, True{}))
  Bq.ins_closed()

def slow_ok() -> M.Yes(Ta.pages_fine(Sl.slow(), Sl.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Sl.slow(), Sl.slow(), _, 35n, True{}))
  Sl.slow_closed()

law surge_pair_any:
  U.AnyUp(Rs.surge_alloy(), Pc.chosen(), R.Rate{8n, 4n})

def surge_pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    Pc.held(Bq.ins(), Sl.slow(), ins_ok(), slow_ok(), slow_rises(), {==}, {==}, {==}, {==}, Ps.ins_soft(), rs, gs, r, l, le, h, g)
