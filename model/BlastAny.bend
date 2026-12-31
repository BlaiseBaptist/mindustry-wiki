import Base
import ./BlastClose.bend as C
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PyraLast.bend as Tl
import ./PyraSlow.bend as Ts
import ./Rate.bend as R

# THE 4x2 FOR ONE BLAST MIXER (8 tiles, cost 61) KEEPS UP AT EVERY RATE UP TO 3/4
# BLAST COMPOUND A SECOND, whatever pattern spore pods and pyratite come in as long
# as they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the blast compound, under Float the mixer does the work for it.
law blast_any:
  U.AnyUp(Rs.blast_compound(), C.chosen(), R.Rate{3n, 3n})

def blast_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Ts.slow(), Tl.outs(), Ts.slow_closed(), Tl.outs_closed(), {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
