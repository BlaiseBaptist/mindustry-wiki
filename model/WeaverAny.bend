import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PyraBelt.bend as Tb
import ./WeaverClose.bend as C
import ./PyraLast.bend as Tl
import ./PyraSlow.bend as Ts
import ./WeaverQuick.bend as Q
import ./WeaverSlow.bend as W
import ./Rate.bend as R

# THE 4x2 FOR ONE PHASE WEAVER (8 tiles, cost 338) KEEPS UP AT EVERY RATE UP TO
# 1/2 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the phase fabric, under Float the weaver does the work for it.
law weaver_any:
  U.AnyUp(Rs.phase_fabric(), C.chosen(), R.Rate{1n, 1n})

def weaver_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), Tl.outs(), Tb.ins_closed(), Ts.slow_closed(), Tl.outs_closed(), {==}, {==}, {==}, {==}, {==}, {==}, Q.ins_step(), W.slow_step(), rs, gs, r, l, le, h, g)
