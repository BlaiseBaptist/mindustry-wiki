import Base
import ../../model/Blocks.bend as B
import ../../model/Every.bend as E
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/RuleHome.bend as H

# The rates of the feeds: coal first, since the first inlet brings coal.
def order_mixed() -> {H.ordered([M.Coal{}, M.Sand{}, M.Coal{}], [R.Rate{1n, 0n}, R.Rate{2n, 0n}, R.Rate{3n, 0n}]) ==
    [R.Rate{1n, 0n}, R.Rate{3n, 0n}, R.Rate{2n, 0n}] : +List<R.Rate>}:
  {==}

# Above 11 a second the guarantee has to be at least 11, whatever the order.
def suits_low() -> {H.suit_all([R.Rate{3n, 0n}, R.Rate{12n, 0n}], [R.Rate{1n, 0n}, R.Rate{10n, 0n}]) == False{} : Bool}:
  {==}

def suits_high() -> {H.suit_all([R.Rate{12n, 0n}, R.Rate{3n, 0n}], [R.Rate{11n, 0n}, R.Rate{1n, 0n}]) == True{} : Bool}:
  {==}

# A request for nothing: the best answer is to build nothing.
def idle() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{5n, 0n}, R.Rate{5n, 0n}}

def idle_best() -> H.Best(idle()):
  H.best_of_all(idle(), L.Blank{}, {==})

# From any working answer the best follows, with no other argument.
def start_best(+q: R.Request, +d: B.Design, +n: Nat, +pos: E.Pos(n), w: Rule.works(q, d, n)) -> H.Best(q):
  H.best_of_all(q, L.Print{d, n}, (pos, w))
