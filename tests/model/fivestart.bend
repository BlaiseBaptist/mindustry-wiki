import Base
import ../../model/Blocks.bend as B
import ../../model/FiveBelt.bend as Five
import ../../model/FiveBoard.bend as F
import ../../model/FiveStart.bend as S
import ../../model/KeepUp.bend as K
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R

# The start law, used with a luck that isn't plain: reversed neighbours of the unloader 6 and counters above zero.
def odd() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[2n, 1n]}], [B.Row{[]}, B.Row{[]}, B.Row{[3n, 1n]}]}

def begins() -> {K.begin(Five.five(), R.Rate{1n, 7n}, R.Rate{2n, 7n}, M.Nominal{}, odd()) ==
    B.Live{F.plant(M.Nominal{}, odd(), R.per_tick(R.Rate{1n, 7n}), R.per_tick(R.Rate{2n, 7n})), F.new_state(odd())} : B.Live}:
  S.init_is(M.Nominal{}, odd(), R.Rate{1n, 7n}, R.Rate{2n, 7n})

def blocks() -> {List.length(&2, B.Cell, F.new_cells(odd())) == 22n : Nat}:
  {==}
