import Base
import ../../model/AnyUp.bend as Up
import ../../model/Blocks.bend as B
import ../../model/FiveBelt.bend as G
import ../../model/FiveBook.bend as Bk
import ../../model/FiveAny.bend as Fv
import ../../model/FiveDays.bend as Dy
import ../../model/FiveFar.bend as Fa
import ../../model/FiveNew.bend as Nw
import ../../model/FiveRide.bend as R5
import ../../model/Machine.bend as M
import ../../model/Table.bend as Tb
import ../../model/Timing.bend as T

# The join for five smelters. With halves of the invariant that say nothing only
# the bound on the lag is left to ask for, and with it the claim follows.

def only_the_bound(bd: Fa.Bounds(~R5.plain, 1230n), bd2: Fa.Bounds(~R5.plain, 1230n)) -> Up.AnyUp(G.five(), Tb.rate(150n)):
  Fv.five_plain(1230n, {==}, bd, bd2)

# A new print holds no silicon, and all five crafts are 39 steps from their end.
def new_holds(+l: B.Luck) -> {Dy.held(Nw.new_z(l)) == 0n : Nat}:
  {==}

def new_left(+l: B.Luck) -> {Bk.t_n(Bk.till(Nw.new_z(l))) == 195n : Nat}:
  {==}
