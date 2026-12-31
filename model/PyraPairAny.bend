import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraAny.bend as An
import ./PyraBelt.bend as Tb
import ./PyraOne.bend as On
import ./PyraPairClose.bend as C
import ./PyraRise.bend as Ri
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# THE 4x3 FOR TWO PYRATITE MIXERS (12 tiles, cost 174) KEEPS UP AT EVERY RATE UP TO
# 3/2 PYRATITE A SECOND, whatever pattern lead, sand and coal come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the pyratite, under Float the mixers do the work for it.
law pyra_pair_any:
  U.AnyUp(Rs.pyratite(), C.chosen(), R.Rate{3n, 1n})

def pyra_pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), An.ins_ok(), An.slow_ok(), Ri.slow_rises(), {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
