import Base
import ./BlastChainBest.bend as Be
import ./BlastChainClose.bend as C
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraBelt.bend as Tb
import ./PyraLast.bend as Tl
import ./PyraOne.bend as On
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The tables are checked for the speeds as numbers. The kernel must not compare the two
# forms inside the check of a table (it would run the check), so the speeds are
# exchanged by equations.
def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def quick_is() -> {On.quick() == 43003360 : U32}:
  {==}

def slow_ok() -> M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), _, 35n, True{}))
  Ts.slow_closed()

def quick_ok() -> M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), On.quick(), 15n, True{})):
  %Equal.sym(U32, On.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), _, 15n, True{}))
  Tb.ins_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

# THE 4x3 THAT MAKES ITS OWN PYRATITE (12 tiles, cost 142) KEEPS UP AT EVERY RATE UP TO 3/4
# BLAST COMPOUND A SECOND, whatever pattern coal, lead, sand and spore pods come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it delivers
# the blast compound, under Float the blast mixer and the pyratite mixer do the work for it.
law chain_any:
  U.AnyUp(Rs.blast_from_coal(), Be.chain(), R.Rate{3n, 3n})

def chain_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Ts.slow(), Tb.ins(), Tl.outs(), slow_ok(), quick_ok(), outs_ok(), {==}, {==}, {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
