import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraBelt.bend as Tb
import ./PyraClose.bend as C
import ./PyraLast.bend as Tl
import ./PyraOne.bend as On
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The tables are checked for the speeds as numbers. The kernel must not compare the two
# forms inside the check of a table (it would run the check), so the speeds are
# exchanged by an equation.
def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def quick_is() -> {On.quick() == 43003360 : U32}:
  {==}

def ins_ok() -> M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), On.quick(), 15n, True{})):
  %Equal.sym(U32, On.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), _, 15n, True{}))
  Tb.ins_closed()

def slow_ok() -> M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), _, 35n, True{}))
  Ts.slow_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

# THE 4x2 FOR ONE PYRATITE MIXER (8 tiles, cost 89) KEEPS UP AT EVERY RATE UP TO
# 3/4 PYRATITE A SECOND, whatever pattern lead, sand and coal come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the pyratite, under Float the mixer does the work for it.
law pyra_any:
  U.AnyUp(Rs.pyratite(), C.chosen(), R.Rate{3n, 3n})

def pyra_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), Tl.outs(), ins_ok(), slow_ok(), outs_ok(), {==}, {==}, {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
