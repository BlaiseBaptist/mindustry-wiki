import Base
import ./BlastClose.bend as C
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraLast.bend as Tl
import ./PyraOne.bend as On
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The tables are checked for the speed as a number. The kernel must not compare the two
# forms inside the check of a table (it would run the check), so the speed is
# exchanged by an equation.
def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def slow_ok() -> M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), _, 35n, True{}))
  Ts.slow_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

# THE 4x2 FOR ONE BLAST MIXER (8 tiles, cost 61) KEEPS UP AT EVERY RATE UP TO 3/4
# BLAST COMPOUND A SECOND, whatever pattern spore pods and pyratite come in as long
# as they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the blast compound, under Float the mixer does the work for it.
law blast_any:
  U.AnyUp(Rs.blast_compound(), C.chosen(), R.Rate{3n, 3n})

def blast_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Ts.slow(), Tl.outs(), slow_ok(), outs_ok(), {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
