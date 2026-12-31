import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./MultiAny.bend as Ma
import ./MultiBelts.bend as Mb
import ./MultiCruClose.bend as C
import ./MultiOne.bend as On
import ./PyraBelt.bend as Tb
import ./PyraPairExit.bend as Ex
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The table for the conveyor outside is checked for the speed as a number; the kernel
# must not compare the two forms inside that check, so an equation exchanges them.
def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def slow_fine() -> M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), _, 35n, True{}))
  Ts.slow_closed()

def slow_rises() -> M.Yes(Ex.rises(Ts.slow(), Ts.slow())):
  {==}

# THE 3x4 FOR ONE SILICON CRUCIBLE (12 tiles, cost 311) KEEPS UP AT EVERY RATE UP TO
# 4 SILICON A SECOND, whatever pattern sand, coal and pyratite come in as long as
# they keep the guarantee, for every neighbour order and both timings.
law crucible_any:
  U.AnyUp(Rs.crucible_silicon(), C.chosen(), R.Rate{4n, 0n})

def crucible_any():
  +r => +some => +le => +cs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), Ma.ins_fine(), Mb.ins_ok(), {==}, {==}, slow_fine(), {==}, {==}, slow_rises(), cs, gs, r, l, le, h, g)
