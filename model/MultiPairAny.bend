import Base
import ./GenUp.bend as U
import ./GenWetRecipes.bend as Ws
import ./MultiAny.bend as Ma
import ./MultiBelts.bend as Mb
import ./MultiDuoAny.bend as Du
import ./MultiPairClose.bend as C
import ./MultiQuick.bend as Mq
import ./MultiQuickUp.bend as Qu
import ./Rate.bend as R

# THE 6x4 FOR TWO MULTI-PRESSES (24 tiles, cost 572 with its liquid router) KEEPS UP AT
# EVERY RATE UP TO 22/3 GRAPHITE A SECOND, all that a titanium belt of coal can feed,
# whatever pattern the coal comes in as long as it keeps the guarantee, for every
# neighbour order and both timings. Water is not in the item model: GenLiquids says what
# the pipes must bring, and tests/model/two-presses.bend that these pipes do.
law two_presses_any:
  U.AnyUp(Ws.graphite_with_water(), C.chosen(), R.Rate{22n, 2n})

def two_presses_any():
  +r => +some => +le => +cs => +h => +gs => +g => +fit => +l =>
    C.held(Mq.swift(), Mb.outs(), Du.swift_fine(), (Qu.swift_rises(), {==}), {==}, {==}, Mb.outs_ok(), {==}, {==}, cs, gs, r, l, le, h, g)
