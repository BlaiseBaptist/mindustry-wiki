import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./WeaverAny.bend as An
import ./PyraBelt.bend as Tb
import ./WeaverOne.bend as On
import ./WeaverPace.bend as Pc
import ./WeaverPairClose.bend as C
import ./WeaverPairExit.bend as Ex
import ./WeaverQuick.bend as Q
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The rows of the slow table never move on by more than the way out allows.
def slow_rises() -> M.Yes(Ex.rises(Ts.slow(), Ts.slow())):
  {==}

# The rows of the quick table keep to the pace of WeaverPace.bend. The rows are given as
# an equation, so that nothing has to run the check to compare its types.
def ins_pace() -> M.Yes(Pc.pages_pace(Tb.ins(), On.quick())):
  {==}

# THE 4x3 FOR TWO PHASE WEAVERS (12 tiles, cost 674) KEEPS UP AT EVERY RATE UP TO
# 1 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the phase fabric, under Float the weavers do the work for it.
law weaver_pair_any:
  U.AnyUp(Rs.phase_fabric(), C.chosen(), R.Rate{2n, 1n})

def weaver_pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), An.ins_ok(), An.slow_ok(), slow_rises(), ins_pace(), {==}, {==}, {==}, {==}, Q.ins_step(), rs, gs, r, l, le, h, g)
