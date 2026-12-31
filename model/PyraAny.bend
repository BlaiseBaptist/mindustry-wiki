import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PyraBelt.bend as Tb
import ./PyraClose.bend as C
import ./PyraLast.bend as Tl
import ./PyraSlow.bend as Ts
import ./Rate.bend as R

# THE 4x2 FOR ONE PYRATITE MIXER (8 tiles, cost 89) KEEPS UP AT EVERY RATE UP TO
# 3/4 PYRATITE A SECOND, whatever pattern lead, sand and coal come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the pyratite, under Float the mixer does the work for it.
law pyra_any:
  U.AnyUp(Rs.pyratite(), C.chosen(), R.Rate{3n, 3n})

def pyra_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), Tl.outs(), Tb.ins_closed(), Ts.slow_closed(), Tl.outs_closed(), {==}, {==}, {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
