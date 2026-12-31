import Base
import ./Blocks.bend as B
import ./FluidOne.bend as Q0
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenGiftRecipes.bend as Rs
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PlastOilClock.bend as Z
import ./PlastOne.bend as P0

# Plastanium with its own oil (4 by 3): the blocks of the print and their states, as the
# compressor's half sees them (cells) and as the press's half does (cellz).
# Written by explore/plastoil/join/join.py from cells.src.
#
# Block 0 is the compressor, 1 the belt with titanium, 2 the belt out, 3 the power node,
# 4 the spore press, 5 the belt with pods, 6 and 7 the belts outside that would bring
# titanium and pods (always empty; the feeds hold the items themselves), 8 takes the plastanium.
# The items are 0 titanium, 1 plastanium, 2 spore pod, 3 none.
#
# The state of the compressor's half is that of PlastOne, of the press's half that of FluidOne.

# The compressor.
def press() -> G.Maker:
  Rs.plastanium_compressor_in_plastanium_from_spores()

# The spore press, for both timings.
def maker(+z: Z.Brew) -> G.Maker:
  G.Maker{14n, 2n, 65n, True{}, 20n, 26843546, 536870912, 10n, 3n, [0n, 0n, 1n, 0n], 3n, 0n}

def sides(+o: Fo.Three) -> +List<B.Way>:
  Fo.three(o, B.Way{1n, Game.North{}}, B.Way{2n, Game.North{}}, B.Way{4n, Game.West{}})

# fz, az: where the belt outside with pods leads, and whether it faces that belt.
def parts(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +wz: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(t), C.full(t), sides(o)}, G.Track{s, False{}, Game.South{}, Some{0n}, False{}},
    G.Track{s, False{}, Game.East{}, Some{8n}, False{}}, G.Fixed{}, G.Oven{True{}, True{}, Z.gain(z), Z.full(z), wz},
    G.Track{s, False{}, Game.South{}, Some{4n}, False{}}, G.Track{s, False{}, Game.South{}, f3, al}, G.Track{s, False{}, Game.South{}, fz, az}, G.Sink{1n}]

# The belt with pods.
def pods(r: Q0.Ride, +low: U32, +nap: Nat) -> G.Cell:
  match r:
    case Q0.R0{}:
      G.Belt{G.Empty{}, M.one(), nap}
    case Q0.R1{p}:
      G.Belt{G.One{2n, p}, low, 0n}
    case Q0.R2{p, q}:
      G.Belt{G.Two{2n, p, 2n, q}, low, 0n}
    case Q0.R3{p, q, y}:
      G.Belt{G.Three{2n, p, 2n, q, 2n, y}, low, 0n}

# ---- The other half ----

def press_cell(+z: Z.Brew, q: Q0.St) -> G.Cell:
  match q:
    case Q0.St{a, p, turn, r, low, n1, n3}:
      G.Craft{maker(z), [0n, 0n, a, 0n], p, turn}

def pod_cell(q: Q0.St) -> G.Cell:
  match q:
    case Q0.St{a, p, turn, r, +low, +n1, n3}:
      pods(r, low, n1)

def pod_out(q: Q0.St) -> G.Cell:
  match q:
    case Q0.St{a, p, turn, r, low, n1, n3}:
      G.Belt{G.Empty{}, M.one(), n3}

def comp_cell(x: P0.St) -> G.Cell:
  match x:
    case P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}:
      G.Craft{press(), [a, 0n, 0n, 0n], p, turn}

def metal_cell(x: P0.St) -> G.Cell:
  match x:
    case P0.St{a, p, turn, r, +low1, +n1, u, low2, n2, n3, sold}:
      P0.belt1(r, low1, n1)

def out_cell(x: P0.St) -> G.Cell:
  match x:
    case P0.St{a, p, turn, r, low1, n1, u, +low2, +n2, n3, sold}:
      P0.belt2(u, low2, n2)

def metal_out(x: P0.St) -> G.Cell:
  match x:
    case P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}:
      G.Belt{G.Empty{}, M.one(), n3}

def sold_of(x: P0.St) -> Nat:
  match x:
    case P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}:
      sold

def cells(+z: Z.Brew, +q: Q0.St, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat) -> +List<G.Cell>:
  [G.Craft{press(), [a, 0n, 0n, 0n], p, turn}, P0.belt1(r, low1, n1), P0.belt2(u, low2, n2), G.Still{}, press_cell(z, q), pod_cell(q), G.Belt{G.Empty{}, M.one(), n3}, pod_out(q), G.Still{}]

def cellz(+x: P0.St, +z: Z.Brew, +a: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat) -> +List<G.Cell>:
  [comp_cell(x), metal_cell(x), out_cell(x), G.Still{}, G.Craft{maker(z), [0n, 0n, a, 0n], p, turn}, pods(r, low, n1), metal_out(x), G.Belt{G.Empty{}, M.one(), n3}, G.Still{}]
