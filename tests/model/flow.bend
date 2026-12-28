import Base
import ../../Inventory.bend as I
import ../../model/Cycle.bend as C
import ../../model/Flow.bend as F
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# Checked by --verdict: Flow's infos on concrete prints.

def tile(b: G.Block, x: Nat, y: Nat, links: +List<G.Link>) -> G.Tile:
  G.Tile{b, x, y, G.East{}, links}

# The 4x2 print: coal at (0,0), sand at (0,1), silicon out at (3,0).
def print4x2() -> P.Design:
  P.Design{G.Layout{4n, 2n, [tile(G.Smelter{}, 1n, 0n, []), tile(G.Conveyor{}, 0n, 0n, []),
      tile(G.Conveyor{}, 0n, 1n, []), tile(G.Conveyor{}, 3n, 0n, []), tile(G.Node{}, 3n, 1n, [G.Link{1n, 0n}])]},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, R.Rate{3n, 1n}}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, G.East{}}], [G.Link{3n, 1n}]}

# One info per part: the smelter is live and counted, the outlet belt is open.
def infos4x2() -> +List<F.Info>:
  [F.Core{False{}, False{}, True{}, True{}}, F.Lane{False{}, True{}, False{}}, F.Lane{True{}, False{}, False{}},
    F.Lane{True{}, True{}, True{}}, F.Rest{}, F.Lane{True{}, True{}, False{}}, F.Lane{True{}, True{}, False{}},
    F.Rest{}]

def sound4x2() -> M.Yes(F.sound(infos4x2(), P.compile(P.job(print4x2())))):
  {==}

def awake4x2() -> {F.lawake(infos4x2(), P.init(P.job(print4x2()))) == 1n : Nat}:
  {==}

# So whatever rate the 4x2 print sustains is at most one smelter's 1/40 a tick.
def cap4x2(+num: Nat, +den: Nat,
  s: C.sustained(~P.Live, ~P.step, ~P.silicon, num, den, P.init(P.job(print4x2())))) ->
    I.covers(Nat.mul(40n, num), Nat.mul(den, 1n)):
  F.enough(P.job(print4x2()), infos4x2(), num, den, sound4x2(), s)

# With the smelter not counted the infos are not sound: its silicon would
# reach the open outlet belt for free.
def uncounted() -> +List<F.Info>:
  [F.Core{False{}, False{}, True{}, False{}}, F.Lane{False{}, True{}, False{}}, F.Lane{True{}, False{}, False{}},
    F.Lane{True{}, True{}, True{}}, F.Rest{}, F.Lane{True{}, True{}, False{}}, F.Lane{True{}, True{}, False{}},
    F.Rest{}]

def uncounted_unsound() -> M.No(F.sound(uncounted(), P.compile(P.job(print4x2())))):
  {==}

# A smelter marked without coal while a coal belt feeds it is not sound either.
def starved() -> +List<F.Info>:
  [F.Core{True{}, False{}, False{}, False{}}, F.Lane{False{}, True{}, False{}}, F.Lane{True{}, False{}, False{}},
    F.Lane{True{}, True{}, True{}}, F.Rest{}, F.Lane{True{}, True{}, False{}}, F.Lane{True{}, True{}, False{}},
    F.Rest{}]

def starved_unsound() -> M.No(F.sound(starved(), P.compile(P.job(print4x2())))):
  {==}
