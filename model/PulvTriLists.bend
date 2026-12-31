import Base
import ./Machine.bend as M
import ./PulvTriFront.bend as Fr
import ./PyraBelt.bend as Be

# PulvTriFront for the titanium belt: every state it can be in is in the list of PyraBelt.
# Written by explore/pulver/proof/pre.py from triLists.src.

def fast_leads() -> M.Yes(Fr.book_leads(Be.ins(), 43003360)):
  {==}
