import Base
import ./GenUp.bend as U
import ./GenWetRecipes.bend as Ws
import ./MultiBelts.bend as Mb
import ./MultiClose.bend as C
import ./PyraBelt.bend as Tb
import ./Rate.bend as R

# THE 3x4 FOR ONE MULTI-PRESS (12 tiles, cost 288 with its conduit) KEEPS UP AT
# EVERY RATE UP TO 4 GRAPHITE A SECOND, whatever pattern the coal comes in as long
# as it keeps the guarantee, for every neighbour order and both timings. Water is
# not in the item model: GenLiquids says what the pipes must bring.
law multi_any:
  U.AnyUp(Ws.graphite_with_water(), C.chosen(), R.Rate{4n, 0n})

def multi_any():
  +r => +some => +le => +cs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Mb.outs(), Tb.ins_closed(), Mb.ins_ok(), {==}, {==}, Mb.outs_ok(), {==}, {==}, cs, gs, r, l, le, h, g)
