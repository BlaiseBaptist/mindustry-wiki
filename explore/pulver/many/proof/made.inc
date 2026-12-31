import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Ports.bend as Po
import ./PulvClock.bend as C
import ./PulvGate.bend as Ga
import ./PulvManyFour.bend as F
import ./PulvManyPair.bend as Pa
import ./PulvManyState.bend as Fs
import ./PulvManyTick.bend as Tk
import ./PyraLine.bend as Li
import ./Rate.bend as R
#include state.inc

# The compiled 4x2 for four pulverizers, for every order of neighbours.
# Written by explore/pulver/many/proof/pre.py from ManyMade.src, after PulvMade of claude/bend2-pulver.

# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, i: Maybe<&2, Nat>, l: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, r, i, None{}, l}

# As tests/fixtures/banks/pulver/k4-4x2.json. y grows to the north.
#   P g i P     g: underflow gate, scrap comes in from the north
#   P s P n     i: inverted sorter set to sand, s: unset sorter: sand leaves here
#= TileList = [tile(G.Factory{Rs.pulverizer()}, 0n, 0n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 2n, 0n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 0n, 1n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 3n, 1n, Game.East{}, None{}, []), tile(G.Sorter{}, 1n, 0n, Game.East{}, None{}, []), tile(G.Node{}, 3n, 0n, Game.East{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 1n}]), tile(G.Underflow{}, 1n, 1n, Game.East{}, None{}, []), tile(G.Inverted{}, 2n, 1n, Game.East{}, Some{0n}, [])]
#= Ports = [G.Inlet{1n, 1n, Game.North{}, 1n, R.Rate{12n, 1n}}], [Po.Outlet{1n, 0n, Game.South{}}, Po.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 0n}]
def print() -> Up.Print:
  Up.Print{8n, 242n, G.Design{G.Layout{4n, 2n, $TileList}, $Ports}}

#= Xs = St{Mill{0n, 0, 0n}, Mill{0n, 0, 0n}, Mill{0n, 0, 0n}, Mill{0n, 0, 0n}, Pa.Free{True{}}, Pa.Free{True{}}, B.Sides{False{}, False{}, False{}, False{}}, B.Sides{False{}, False{}, False{}, False{}}, B.Sides{False{}, False{}, False{}, False{}}, Band{Li.P0{}, M.one(), 0n}, Band{Li.P0{}, M.one(), 0n}, Band{Li.P0{}, M.one(), 0n}, 0n, 0n}
def new() -> St:
  $Xs

def order() -> +List<Nat>:
  [13n, 12n, 11n, 10n, 9n, 8n, 3n, 2n, 1n, 0n]

def dawn() -> G.State:
  Tk.state_of(new(), order(), 0n, 0n, False{})

#= Feeds = [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}]
def ready(+t: M.Timing, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{F.parts(t, 43003360, 18790482, c0, c1, c2, c3), $Feeds, 0n}, dawn()}

def places() -> +List<G.Tile>:
  G.places_of(G.site(G.Design{G.Layout{4n, 2n, $TileList}, $Ports}))

def belt(+s: U32, +dir: Game.Rot, +f: Maybe<&2, Nat>) -> G.Part:
  G.Track{s, False{}, dir, f, G.belt_facing(G.tile_at(places(), f), dir)}

def oven(+t: M.Timing, +ws: +List<B.Way>) -> G.Part:
  G.Oven{True{}, True{}, C.gain(t), C.full(t), ws}

$RAW
def live_at(+t: M.Timing, +w0: +List<B.Way>, +w1: +List<B.Way>, +w2: +List<B.Way>, +w3: +List<B.Way>, +n4: B.Four, +n6: B.Four, +n7: B.Four, +f8: Maybe<&2, Nat>, +f9: Maybe<&2, Nat>, +f10: Maybe<&2, Nat>, +vs: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[oven(t, w0), oven(t, w1), oven(t, w2), oven(t, w3), G.Gate{B.Sort{}, None{}, n4}, G.Fixed{}, G.Gate{B.Under{}, None{}, n6}, G.Gate{B.Invert{}, Some{0n}, n7},
    belt(43003360, Game.South{}, f8), belt(18790482, Game.South{}, f9), belt(18790482, Game.North{}, f10), belt(18790482, Game.South{}, vs), G.Sink{0n}, G.Sink{0n}], $Feeds, 0n}, dawn()}

def live(+t: M.Timing, +os: +List<B.Row>, +n4: B.Four, +n6: B.Four, +n7: B.Four, +f8: Maybe<&2, Nat>, +f9: Maybe<&2, Nat>, +f10: Maybe<&2, Nat>, +vs: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  live_at(t, B.permute($Os 0n), [F.way(2n, Game.North{}), F.way(4n, Game.East{})]), B.permute($Os 1n), F.near1()), B.permute($Os 2n), [F.way(0n, Game.South{}), F.way(6n, Game.East{})]), B.permute($Os 3n), [F.way(5n, Game.South{}), F.way(7n, Game.West{})]), n4, n6, n7, f8, f9, f10, vs, n, d)

#= Raw = [R.Rate{n, d}], t, B.Luck{os, us}
#= Begin = Up.begin(Rs.sand(), print(), $Raw)
def begins(t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) -> {live(t, os, $N4, $N6, $N7, $Fr8, $Fr9, $Fr10, $V11, n, d) == $Begin : G.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}
