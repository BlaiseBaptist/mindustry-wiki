import Base
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T

# What it means that n copies of a print serve a request, for all blocks.
#
# Blocks.runs_always asks for the full silicon rate under Float timing too. The
# game's rounding costs a smelter one tick in 2,796,201, so no print makes 1.5
# silicon per second per smelter under Float, and that law refuses every print
# that runs at exactly its full rate. Here Nominal timing has to deliver the
# request, and under Float the smelters have to keep working at full speed, with
# a bounded number of ticks lost for ever (Timing.busy_on).

def clocks(cs: +List<B.Cell>) -> +List<U32>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{B.Smelt{coal, sand, made, p, turn}, r}:
      p <> clocks(r)
    case Con{c, r}:
      clocks(r)

def dial(x: B.Live) -> T.Dial:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      T.Dial{fault, clocks(cells)}

def busy(+j: B.Job, +q: Rate.Request, +n: Nat) -> Type:
  T.busy_on(~B.Live, ~B.step, ~dial, B.init(j), q, n)

# For every order of every block's neighbours and every start of the counters.
def works(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) &
    (@l:B.Luck -> B.serves(B.Job{d, M.Nominal{}, l}, q, n) & busy(B.Job{d, M.Float{}, l}, q, n))
