import Base
import ./AutoPrints.bend as Ap
import ./AutoSpot.bend as Sp
import ./Blocks.bend as B
import ./BuiltUp.bend as Bd
import ./CoalSure.bend as Cs
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Rate.bend as R
import ./SandSure.bend as Ss
import ./Swap.bend as Sw
import ./Ports.bend as P
import ./Table.bend as Tb
import ./ThreeGood.bend as Gd

# The 4x2, the 2x6 and the 6x3 keep up in every order in which their blocks may have been
# built, with either inlet listed first. `sound` asks for a certificate that the kernel works
# out to True: what each block is for (Auto). With the other inlet first the blocks outside
# the two inlets get each other's numbers.

# p with its two inlets in the other order.
def back(p: Tb.Print) -> Tb.Print:
  match p:
    case Tb.Print{area, cost, B.Design{layout, ins, outs, grid}}:
      Tb.Print{area, cost, B.Design{layout, Sw.at(0n, P.Inlet, ins), outs, grid}}

# ---- 4x2 ----

def filed_one() -> +List<Nat>:
  [0n, 1n, 2n, 3n, 5n, 6n, 7n]

law one_coal:
  Cs.AnyBuilt(Tb.one(), Tb.rate(30n), filed_one())

def one_coal():
  Cs.sound(Tb.one(), Ap.ks_one(), [3n], 1n, False{}, 2n, False{}, 1n, 6n, filed_one(), 8n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))), {==}, {==})

law one_sand:
  Ss.AnyBuilt(back(Tb.one()), Tb.rate(30n), filed_one())

def one_sand():
  Ss.sound(back(Tb.one()), Ap.ks_one(), [3n], 1n, False{}, 2n, False{}, 1n, 6n, filed_one(), 8n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))), {==}, {==})

# ---- 2x6 ----

def filed_two() -> +List<Nat>:
  [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n]

law two_coal:
  Cs.AnyBuilt(Tb.two(), Tb.rate(60n), filed_two())

def two_coal():
  Cs.sound(Tb.two(), Ap.ks_two(), [3n], 6n, True{}, 7n, True{}, 2n, 7n, filed_two(), 11n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))), {==}, {==})

def back_two() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

law two_sand:
  Ss.AnyBuilt(back(Tb.two()), Tb.rate(60n), filed_two())

def two_sand():
  Ss.sound(back(Tb.two()), back_two(), [3n], 7n, True{}, 6n, True{}, 2n, 7n, filed_two(), 11n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))), {==}, {==})

# ---- 6x3 ----

def filed_three() -> +List<Nat>:
  [0n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n]

law three_coal:
  Cs.AnyBuilt(Gd.three(), Tb.rate(90n), filed_three())

def three_coal():
  Cs.sound(Gd.three(), Ap.ks_best3(), [6n, 10n], 8n, True{}, 9n, True{}, 3n, 10n, filed_three(), 15n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))), {==}, {==})

def back_three() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 6n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Melt{False{}, False{}, 10n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 6n, 2n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Drain{False{}, True{}, True{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

law three_sand:
  Ss.AnyBuilt(back(Gd.three()), Tb.rate(90n), filed_three())

def three_sand():
  Ss.sound(back(Gd.three()), back_three(), [6n, 10n], 9n, True{}, 8n, True{}, 3n, 10n, filed_three(), 15n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))), {==}, {==})
