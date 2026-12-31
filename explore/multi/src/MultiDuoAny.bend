import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./MultiAny.bend as Ma
import ./MultiDuoClose.bend as C
import ./MultiOne.bend as On
import ./MultiQuick.bend as Mq
import ./MultiQuickUp.bend as Qu
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The table for titanium belts is checked for the speed as a number; the kernel must not
# compare the two forms inside that check, so an equation exchanges them.
def swift_fine() -> M.Yes(Ta.pages_fine(Mq.swift(), Mq.swift(), On.quick(), 15n, True{})):
  %Equal.sym(U32, On.quick(), 43003360, Ma.quick_is()) : M.Yes(Ta.pages_fine(Mq.swift(), Mq.swift(), _, 15n, True{}))
  Mq.swift_closed()

# THE 6x4 FOR TWO SILICON CRUCIBLES (24 tiles, cost 620) KEEPS UP AT EVERY RATE UP TO
# 32/3 SILICON A SECOND, all that two crucibles can make, whatever pattern sand, coal and
# pyratite come in as long as they keep the guarantee, for every neighbour order and both timings.
law two_crucibles_any:
  U.AnyUp(Rs.crucible_silicon(), C.chosen(), R.Rate{32n, 2n})

def two_crucibles_any():
  +r => +some => +le => +cs => +h => +gs => +g => +fit => +l =>
    C.held(Mq.swift(), Mq.swift(), swift_fine(), (Qu.swift_rises(), {==}), {==}, {==}, swift_fine(), {==}, {==}, Qu.swift_rises(), cs, gs, r, l, le, h, g)
