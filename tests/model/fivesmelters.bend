import Base
import ../../model/Blocks.bend as B
import ../../model/KeepUp.bend as K
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb
import ../../model/FiveSmelters.bend as G

# What model/FiveSmelters.bend proves, used and with its edges.

def fits_the_row() -> Tb.Good(5n, G.five()):
  G.good()

def has_ports() -> K.TwoPorts(G.five()):
  G.ports()

def area(p: Tb.Print) -> Nat:
  match p:
    case Tb.Print{area, cost, base}:
      area

def cost(p: Tb.Print) -> Nat:
  match p:
    case Tb.Print{area, cost, base}:
      cost

def numbers() -> M.Both({area(G.five()) == 28n : Nat}, {cost(G.five()) == 494n : Nat}):
  ({==}, {==})

# The rates that it is supplied with stand at its two inlets, coal first.
def supplied(+c: R.Rate, +s: R.Rate) -> {K.feeds_in(B.site(Tb.made(G.five(), c, s))) == K.two_fed(K.feeds_in(B.site(Tb.base_of(G.five()))), c, s) : +List<B.Feed>}:
  {==}
