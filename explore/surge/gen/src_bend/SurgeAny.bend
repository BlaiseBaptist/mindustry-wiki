import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraLast.bend as Tl
import ./PyraSlow.bend as Sl
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./SurgeClimb.bend as Cl
import ./SurgeClose.bend as C
import ./SurgeOne.bend as On

# THE 5x3 FOR ONE SURGE SMELTER (15 tiles, cost 243) KEEPS UP AT EVERY RATE UP TO
# 4/5 SURGE ALLOY A SECOND, whatever pattern copper, lead, titanium and silicon come in
# as long as they keep the guarantee, and for every neighbour order: under Nominal timing
# it delivers the alloy, under Float the smelter does the work for it.
# Written by explore/surge/gen/gen_any.py and fill.py.

def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

# The tables with the speed by its name. (The kernel must not compare the name with its
# number inside the check of a table: it would run the whole check.)
def slow_ok() -> M.Yes(Ta.pages_fine(Sl.slow(), Sl.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Sl.slow(), Sl.slow(), _, 35n, True{}))
  Sl.slow_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

law surge_any:
  U.AnyUp(Rs.surge_alloy(), C.chosen(), R.Rate{4n, 4n})

def surge_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Sl.slow(), Tl.outs(), slow_ok(), outs_ok(), {==}, {==}, {==}, {==}, Cl.slow_soft(), rs, gs, r, l, le, h, g)
