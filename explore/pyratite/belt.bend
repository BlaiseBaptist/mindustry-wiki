import Base
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

# Every state that a belt outside a print can be in when it hands its items to
# something that isn't a belt: the titanium belts that bring the items, and the
# conveyor that takes what is made. For each the number of visits until it takes
# another item from behind (for the conveyor: until it is empty). The kernel
# checks that nothing that can happen to the belt leads out of the list.
# Written by explore/pyratite/gen_belt.py from explore/pyratite/belt.bend.

# The titanium belts that bring the items.
def ins() -> +List<Ta.Row>:
  [ROWS_IN]

# The conveyor that takes the product. Nothing stands in its way.
def outs() -> +List<Ta.Row>:
  [ROWS_OUT]

def ins_closed() -> M.Yes(Ta.all_fine(ins(), ins(), 43003360, MOST_INn, True{})):
  {==}

def outs_closed() -> M.Yes(Ta.all_fine(outs(), outs(), 18790482, MOST_OUTn, False{})):
  {==}
