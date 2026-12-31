import Base
import ./GenUp.bend as U
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./MultiBelts.bend as Mb
import ./MultiClose.bend as C
import ./MultiOne.bend as On
import ./PyraBelt.bend as Tb
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# PyraBelt checks its table for the speed as a number. The kernel must not compare
# the two forms inside that check (it would run it), so an equation exchanges them.
def quick_is() -> {On.quick() == 43003360 : U32}:
  {==}

def ins_fine() -> M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), On.quick(), 15n, True{})):
  %Equal.sym(U32, On.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), _, 15n, True{}))
  Tb.ins_closed()

# THE 3x4 FOR ONE MULTI-PRESS (12 tiles, cost 288 with its conduit) KEEPS UP AT
# EVERY RATE UP TO 4 GRAPHITE A SECOND, whatever pattern the coal comes in as long
# as it keeps the guarantee, for every neighbour order and both timings. Water is
# not in the item model: GenLiquids says what the pipes must bring.
law multi_any:
  U.AnyUp(Ws.graphite_with_water(), C.chosen(), R.Rate{4n, 0n})

def multi_any():
  +r => +some => +le => +cs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Mb.outs(), ins_fine(), Mb.ins_ok(), {==}, {==}, Mb.outs_ok(), {==}, {==}, cs, gs, r, l, le, h, g)
