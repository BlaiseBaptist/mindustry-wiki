import Base
import ../../model/Blocks.bend as B
import ../../model/Cycle.bend as C
import ../../model/Law.bend as L
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb

# Two inlets change places in the file. The feeds then run in another order, and
# two belts that wake in one tick are put into the update order in the order of
# the feeds. In the 4x2 with slow feeds both inlet belts (1 and 2) sleep, and wake
# together in tick 122: 1 before 2, or 2 before 1. Their numbers are the same in
# both files, so the two plants don't differ by the numbering alone.

def swapped(d: B.Design) -> B.Design:
  match d:
    case B.Design{l, Con{a, Con{b, r}}, outs, grid}:
      B.Design{l, b <> a <> r, outs, grid}
    case d:
      d

def slow() -> B.Design:
  Tb.made(Tb.one(), R.Rate{1n, 1n}, R.Rate{1n, 1n})

def after(+d: B.Design, n: Nat) -> +List<Nat>:
  L.filed_order(C.run(~B.Live, ~B.step, n, B.init(B.job(d))))

def asleep() -> {after(slow(), 119n) == [0n, 7n] : +List<Nat>}:
  {==}

def asleep_swapped() -> {after(swapped(slow()), 119n) == [0n, 7n] : +List<Nat>}:
  {==}

def woken() -> {after(slow(), 122n) == [0n, 7n, 1n, 2n] : +List<Nat>}:
  {==}

def woken_swapped() -> {after(swapped(slow()), 122n) == [0n, 7n, 2n, 1n] : +List<Nat>}:
  {==}
