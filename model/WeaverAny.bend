import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PyraBelt.bend as Tb
import ./WeaverClose.bend as C
import ./Machine.bend as M
import ./PyraLast.bend as Tl
import ./PyraTable.bend as Ta
import ./WeaverOne.bend as On
import ./PyraSlow.bend as Ts
import ./WeaverQuick.bend as Q
import ./WeaverSlow.bend as W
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

# THE 4x2 FOR ONE PHASE WEAVER (8 tiles, cost 338) KEEPS UP AT EVERY RATE UP TO
# 1/2 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the phase fabric, under Float the weaver does the work for it.
law weaver_any:
  U.AnyUp(Rs.phase_fabric(), C.chosen(), R.Rate{1n, 1n})

def weaver_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), Tl.outs(), ins_ok(), slow_ok(), outs_ok(), {==}, {==}, {==}, {==}, {==}, {==}, Q.ins_step(), W.slow_step(), rs, gs, r, l, le, h, g)
