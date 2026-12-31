import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Ports.bend as Po
import ./PulvAny.bend as An
import ./PulvClock.bend as C
import ./PulvGate.bend as Ga
import ./PulvOne.bend as P
import ./Rate.bend as R

# The compiled 3x1 for one pulverizer, for every order of neighbours.
# Written by explore/pulver/proof/pre.py from made.src, after PressMade of claude/bend2-graphite.


# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, l: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, r, None{}, None{}, l}

# From the west: the pulverizer, an unset sorter, the node. Scrap comes into the
# sorter from the north, sand leaves it to the south.
def print() -> Up.Print:
  Up.Print{3n, 67n, G.Design{G.Layout{3n, 1n, [tile(G.Factory{Rs.pulverizer()}, 0n, 0n, Game.East{}, []), tile(G.Sorter{}, 1n, 0n, Game.East{}, []), tile(G.Node{}, 2n, 0n, Game.East{}, [Game.Link{0n, 0n}])]},
    [G.Inlet{1n, 0n, Game.North{}, 1n, R.Rate{3n, 1n}}], [Po.Outlet{1n, 0n, Game.South{}}], [Game.Link{2n, 0n}]}}

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def dawn() -> G.State:
  An.state(P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, [6n, 5n, 4n, 3n, 0n], 0n, 0n, False{})

def places() -> +List<G.Tile>:
  G.places_of(G.site(G.Design{G.Layout{3n, 1n, G.tiles_of(Up.base_of(print()))}, [G.Inlet{1n, 0n, Game.North{}, 1n, R.Rate{3n, 1n}}], [Po.Outlet{1n, 0n, Game.South{}}], [Game.Link{2n, 0n}]}))

def belt(+s: U32, +f: Maybe<&2, Nat>) -> G.Part:
  G.Track{s, False{}, Game.South{}, f, G.belt_facing(G.tile_at(places(), f), Game.South{})}

def live(+t: M.Timing, +ws: +List<B.Way>, +near: B.Four, +f3: Maybe<&2, Nat>, +f4: Maybe<&2, Nat>, +vs: +List<B.Way>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[G.Oven{True{}, True{}, C.gain(t), C.full(t), ws}, G.Gate{B.Sort{}, None{}, near}, G.Fixed{}, belt(43003360, f3), belt(18790482, f4),
    belt(18790482, B.pick4(B.four(vs), Game.South{})), G.Sink{0n}], [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def ready(+t: M.Timing, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{P.parts(t, 43003360, 18790482), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def begins(t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) -> {live(t, B.permute(B.row_at(os, 0n), [way(1n, Game.East{})]), B.four(B.permute(B.row_at(os, 1n), [way(0n, Game.West{}), way(2n, Game.East{}), way(3n, Game.North{}), way(4n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 3n), [way(1n, Game.South{}), way(5n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(1n, Game.North{}), way(6n, Game.South{})])), Game.South{}), B.permute(B.row_at(os, 5n), [way(3n, Game.South{})]), n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def south3(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(1n, Game.South{}), way(5n, Game.North{}))), Game.South{}) == Some{1n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def south4(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(1n, Game.North{}), way(6n, Game.South{}))), Game.South{}) == Some{6n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

law begins_ready:
  for +t: M.Timing
  for l: B.Luck
  for +n: Nat
  for +d: Nat
  {ready(t, n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, l) : G.Live}

def begins_ready(t, l, n, d):
  match l:
    case B.Luck{+os, +us}:
      %begins(t, os, us, n, d) : {ready(t, n, d) == _ : G.Live}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(os, 0n), [way(1n, Game.East{})]), [way(1n, Game.East{})], Fo.permute_one(B.row_at(os, 0n), way(1n, Game.East{}))) : {ready(t, n, d) == live(t, _, B.four(B.permute(B.row_at(os, 1n), [way(0n, Game.West{}), way(2n, Game.East{}), way(3n, Game.North{}), way(4n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 3n), [way(1n, Game.South{}), way(5n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(1n, Game.North{}), way(6n, Game.South{})])), Game.South{}), B.permute(B.row_at(os, 5n), [way(3n, Game.South{})]), n, d) : G.Live}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(os, 1n), [way(0n, Game.West{}), way(2n, Game.East{}), way(3n, Game.North{}), way(4n, Game.South{})])), B.Four{Some{2n}, Some{3n}, Some{0n}, Some{4n}}, Ga.gate_four(B.row_at(os, 1n), 0n, 2n, 3n, 4n)) : {ready(t, n, d) == live(t, [way(1n, Game.East{})], _, B.pick4(B.four(B.permute(B.row_at(os, 3n), [way(1n, Game.South{}), way(5n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(1n, Game.North{}), way(6n, Game.South{})])), Game.South{}), B.permute(B.row_at(os, 5n), [way(3n, Game.South{})]), n, d) : G.Live}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(os, 3n), [way(1n, Game.South{}), way(5n, Game.North{})])), Game.South{}), Some{1n}, Fo.front_two(B.row_at(os, 3n), way(1n, Game.South{}), way(5n, Game.North{}), Game.South{}, Some{1n}, k => south3(k))) : {ready(t, n, d) == live(t, [way(1n, Game.East{})], B.Four{Some{2n}, Some{3n}, Some{0n}, Some{4n}}, _, B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(1n, Game.North{}), way(6n, Game.South{})])), Game.South{}), B.permute(B.row_at(os, 5n), [way(3n, Game.South{})]), n, d) : G.Live}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(1n, Game.North{}), way(6n, Game.South{})])), Game.South{}), Some{6n}, Fo.front_two(B.row_at(os, 4n), way(1n, Game.North{}), way(6n, Game.South{}), Game.South{}, Some{6n}, k => south4(k))) : {ready(t, n, d) == live(t, [way(1n, Game.East{})], B.Four{Some{2n}, Some{3n}, Some{0n}, Some{4n}}, Some{1n}, _, B.permute(B.row_at(os, 5n), [way(3n, Game.South{})]), n, d) : G.Live}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(os, 5n), [way(3n, Game.South{})]), [way(3n, Game.South{})], Fo.permute_one(B.row_at(os, 5n), way(3n, Game.South{}))) : {ready(t, n, d) == live(t, [way(1n, Game.East{})], B.Four{Some{2n}, Some{3n}, Some{0n}, Some{4n}}, Some{1n}, Some{6n}, _, n, d) : G.Live}
      {==}
