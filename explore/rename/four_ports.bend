import Base
import ../../model/Blocks.bend as B
import ../../model/Cycle.bend as C
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb
import ../../model/FourPrint.bend as Pr
import ../../model/SwapStep.bend as St

# Computed: the 6x4 with its two inlets swapped runs as the 6x4 does, with the
# numbers 11/12 and 13/14 changed and the two backlogs swapped.
def swapped(d: B.Design) -> B.Design:
  match d:
    case B.Design{l, Con{a, Con{b, r}}, outs, grid}:
      B.Design{l, b <> a <> r, outs, grid}
    case d:
      d

def turned(s: B.State) -> B.State:
  match s:
    case B.State{cells, order, Con{a, Con{b, r}}, clock, warm, fault}:
      B.State{cells, order, b <> a <> r, clock, warm, fault}
    case s:
      s

def code(s: B.State) -> Nat:
  M.number(B.state_bits(s))

def moved(x: B.Live) -> B.State:
  turned(B.live_state(St.e_Live(13n, St.e_Live(11n, x))))

def reorder(x: B.Live, o: +List<Nat>) -> B.Live:
  match x:
    case B.Live{p, B.State{cells, order, levels, clock, warm, fault}}:
      B.Live{p, B.State{cells, o, levels, clock, warm, fault}}

def order_of(s: B.State) -> +List<Nat>:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      order

def same_bits(a: +List<Bool>, b: +List<Bool>) -> Bool:
  match a b:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{y, s}:
      Bool.not(Bool.xor(x, y)) && same_bits(r, s)
    case x y:
      False{}

def agree(n: Nat, +x: B.Live, +y: B.Live) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      Nat.add(M.ones(Bool.not(same_bits(B.state_bits(moved(x)), B.state_bits(B.live_state(y))))), agree(p, B.step(x), B.step(y)))

def four() -> B.Design:
  Tb.design_of(Pr.four(), R.Request{R.Rate{4n,1n},R.Rate{4n,1n},R.Rate{8n,1n}}, 1n)

def pair(+x: B.Live, y: B.Live) -> Nat:
  agree(1500n, x, reorder(y, order_of(moved(x))))

# The number of ticks, of 1500, in which they differ.
def main() -> Nat:
  pair(B.init(B.job(four())), B.init(B.job(swapped(four()))))
