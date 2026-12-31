import Base
import ../../model/Machine.bend as M
import ../../model/LinkStock.bend as Stock
import ../../model/LinkMill.bend as Mill
import ../../model/LinkHerd.bend as Herd
import ../../model/LinkChains.bend as Chains
import ../../model/LinkSize.bend as Size

# The chain laws aren't empty: a steady supply is on time all along, and silicon
# is made. One silicon every 40 ticks: 2 scrap in 40 ticks a pulverizer pair (one
# each), 1 coal. Checked by bend itself; too much computing for the kernel.

def lanes_ok(ls: +List<Stock.Lane>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{Stock.Lane{rate, late, debt}, r}:
      Nat.is_le(debt, late) && lanes_ok(r)

def slots_ok(xs: +List<Stock.Slot>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Stock.Slot{need, cap, have, lanes}, r}:
      lanes_ok(lanes) && slots_ok(r)

def ups_ok(us: +List<Herd.Upper>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case Con{Herd.Upper{num, over, spare, base, work}, r}:
      slots_ok(Herd.slots_of(work)) && ups_ok(r)

def net_ok(n: Herd.Net) -> Bool:
  match n:
    case Herd.Net{ups, low}:
      ups_ok(ups) && slots_ok(Herd.slots_of(low))

def day(b: Nat) -> Herd.Day:
  +n = b
  +one = {Con{Con{n, Nil{}}, Nil{}} : +List<+List<Nat>>}
  Herd.Day{Con{one, Con{one, Nil{}}}, one, 2n}

# k ticks to go; an item comes when the clock is at 0, then after 40 ticks. What is
# made, or 0 if a link was ever too late.
def run(k: Nat, clock: Nat, +n: Herd.Net, +made: Nat, ok: Bool) -> Nat:
  match k clock ok:
    case k clock False{}:
      0n
    case 0n clock True{}:
      made
    case 1n+j 0n True{}:
      +m = Herd.net_after(Chains.silicon_mill(1n, 40n), 10n, day(1n), n)
      run(j, 39n, m, Nat.add(made, Herd.net_gives(Chains.silicon_mill(1n, 40n), 10n, day(1n), n)), net_ok(m))
    case 1n+j 1n+c True{}:
      +m = Herd.net_after(Chains.silicon_mill(1n, 40n), 10n, day(0n), n)
      run(j, c, m, Nat.add(made, Herd.net_gives(Chains.silicon_mill(1n, 40n), 10n, day(0n), n)), net_ok(m))

# The first silicon after 79 ticks, then one every 40.
def steady() -> {run(160n, 0n, Chains.silicon_net(1n, 40n), 0n, True{}) == 3n : Nat}:
  {==}

# The 3x3 print silicon-9 meets the size limit exactly.
def print9() -> +List<+List<Size.Tile>>:
  [[Size.Crush{}, Size.Port{1n}, Size.Crush{}], [Size.Node{}, Size.Final{}, Size.Final{}], [Size.Port{2n}, Size.Final{}, Size.Final{}]]

def fits9() -> Size.Rows(3n, 0n, 3n, 3n, print9()):
  ((Unit{}, (Unit{}, (Unit{}, Unit{}))), ((Unit{}, (Unit{}, (Unit{}, Unit{}))), ((Unit{}, (Unit{}, (Unit{}, Unit{}))), Unit{})))

def holds9() -> Size.Holds(4n, 2n, 3n, print9()):
  (Unit{}, (Unit{}, (Unit{}, Unit{})))
