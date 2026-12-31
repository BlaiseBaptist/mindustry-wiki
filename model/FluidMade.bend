import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidSums.bend as S
import ./FluidTick.bend as Tk
import ./FluidAny.bend as An
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Rs
import ./GenLiquids.bend as W
import ./GenCopies.bend as Co
import ./Ports.bend as Po
import ./FourRuns.bend as Fo
import ./FluidTurns.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenPour.bend as Gp
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./Rate.bend as R
import ./Timing.bend as T

# The three compiled prints with one maker, for every order of neighbours.
# Written by explore/fluids/proof/pre.py from made.src.

def tile(b: G.Block, x: Nat, y: Nat, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, Game.East{}, None{}, None{}, links}

def recipe(z: C.Brew) -> G.Recipe:
  match z:
    case C.Slag{}:
      Rs.slag()
    case C.Oil{}:
      Rs.oil()
    case C.Cryo{}:
      Rs.cryofluid()

def drinks(z: C.Brew) -> +List<W.Drink>:
  match z:
    case C.Slag{}:
      Rs.slag_drinks()
    case C.Oil{}:
      Rs.oil_drinks()
    case C.Cryo{}:
      Rs.cryofluid_drinks()

# The most one maker makes a second.
def top(z: C.Brew) -> R.Rate:
  match z:
    case C.Slag{}:
      R.Rate{12n, 0n}
    case C.Oil{}:
      R.Rate{18n, 0n}
    case C.Cryo{}:
      R.Rate{12n, 0n}

# The items come in from the west on the belt at the lower left, the maker stands
# east of it. Slag: 2x2, a titanium conveyor. Oil and cryofluid: 4x2, a conveyor.
def dry(z: C.Brew) -> Up.Print:
  match z:
    case C.Slag{}:
      Up.Print{4n, 122n, G.Design{G.Layout{2n, 2n, [tile(G.Factory{Rs.melter()}, 1n, 0n, []), tile(G.Titanium{}, 0n, 0n, []), tile(G.Node{}, 0n, 1n, [Game.Link{1n, 0n}])]},
        [G.Inlet{0n, 0n, Game.West{}, 0n, R.Rate{6n, 0n}}], [], [Game.Link{0n, 1n}]}}
    case C.Oil{}:
      Up.Print{8n, 75n, G.Design{G.Layout{4n, 2n, [tile(G.Factory{Rs.spore_press()}, 1n, 0n, []), tile(G.Conveyor{}, 0n, 0n, []), tile(G.Node{}, 3n, 0n, [Game.Link{1n, 0n}])]},
        [G.Inlet{0n, 0n, Game.West{}, 0n, R.Rate{3n, 0n}}], [], [Game.Link{3n, 0n}]}}
    case C.Cryo{}:
      Up.Print{8n, 176n, G.Design{G.Layout{4n, 2n, [tile(G.Factory{Rs.cryofluid_mixer()}, 1n, 0n, []), tile(G.Conveyor{}, 0n, 0n, []), tile(G.Node{}, 3n, 0n, [Game.Link{1n, 0n}])]},
        [G.Inlet{0n, 0n, Game.West{}, 0n, R.Rate{1n, 1n}}], [], [Game.Link{3n, 0n}]}}

def speed(z: C.Brew) -> U32:
  match z:
    case C.Slag{}:
      43003360
    case C.Oil{}:
      18790482
    case C.Cryo{}:
      18790482

# The conduits. Cryofluid: water comes in above the belt.
def print(z: C.Brew) -> Gp.Print:
  match z:
    case C.Slag{}:
      Gp.Print{Wet.Print{dry(C.Slag{}), [W.Laid{W.Conduit{}, 1n, 1n, Game.North{}, None{}}], []}, Po.Outlet{1n, 1n, Game.North{}}}
    case C.Oil{}:
      Gp.Print{Wet.Print{dry(C.Oil{}), [W.Laid{W.Conduit{}, 3n, 1n, Game.East{}, None{}}], []}, Po.Outlet{3n, 1n, Game.East{}}}
    case C.Cryo{}:
      Gp.Print{Wet.Print{dry(C.Cryo{}), [W.Laid{W.Conduit{}, 3n, 1n, Game.East{}, None{}}, W.Laid{W.Conduit{}, 0n, 1n, Game.East{}, None{}}], [W.Source{0n, 1n, Game.West{}, R.Rate{12n, 0n}}]}, Po.Outlet{3n, 1n, Game.East{}}}

def laid(z: C.Brew) -> Gp.Laid(recipe(z), drinks(z), print(z)):
  match z:
    case C.Slag{}:
      r => {==}
    case C.Oil{}:
      r => {==}
    case C.Cryo{}:
      r => {==}

def core(z: C.Brew) -> Gp.Core(recipe(z), dry(z), top(z)):
  match z:
    case C.Slag{}:
      ({==}, ({==}, ({==}, {==})))
    case C.Oil{}:
      ({==}, ({==}, ({==}, {==})))
    case C.Cryo{}:
      ({==}, ({==}, ({==}, {==})))

def placed(z: C.Brew) -> Co.Placed(recipe(z), dry(z)):
  match z:
    case C.Slag{}:
      r => {==}
    case C.Oil{}:
      r => {==}
    case C.Cryo{}:
      r => {==}

# ---- The compiled plants ----

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

# The neighbours of the maker, the belt and the belt outside.
def near0(z: C.Brew) -> +List<B.Way>:
  match z:
    case C.Slag{}:
      [way(1n, Game.West{})]
    case C.Oil{}:
      [way(1n, Game.West{}), way(2n, Game.East{})]
    case C.Cryo{}:
      [way(1n, Game.West{}), way(2n, Game.East{})]

def near1(z: C.Brew) -> +List<B.Way>:
  match z:
    case C.Slag{}:
      [way(0n, Game.East{}), way(2n, Game.North{}), way(3n, Game.West{})]
    case C.Oil{}:
      [way(0n, Game.East{}), way(3n, Game.West{})]
    case C.Cryo{}:
      [way(0n, Game.East{}), way(3n, Game.West{})]

def near3() -> +List<B.Way>:
  [way(1n, Game.East{})]

def dawn(+z: C.Brew) -> G.State:
  An.state(z, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, 0n}, [3n, 1n, 0n], 0n, 0n, False{})

# The belt outside faces the first one, so nothing stops in between.
def live(+z: C.Brew, +ws: +List<B.Way>, +f1: Maybe<&2, Nat>, +f3: Maybe<&2, Nat>, +a1: Bool, +a3: Bool, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}, G.Track{speed(z), False{}, Game.East{}, f1, a1}, G.Fixed{}, G.Track{18790482, False{}, Game.East{}, f3, a3}], [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, dawn(z)}

def ready(+z: C.Brew, +ws: +List<B.Way>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{P.parts(z, ws, speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, dawn(z)}

def places(z: C.Brew) -> +List<G.Tile>:
  match z:
    case C.Slag{}:
      [tile(G.Factory{Rs.melter()}, 5n, 4n, []), tile(G.Titanium{}, 4n, 4n, []), tile(G.Node{}, 4n, 5n, [Game.Link{5n, 4n}]), tile(G.Conveyor{}, 3n, 4n, [])]
    case C.Oil{}:
      [tile(G.Factory{Rs.spore_press()}, 5n, 4n, []), tile(G.Conveyor{}, 4n, 4n, []), tile(G.Node{}, 7n, 4n, [Game.Link{5n, 4n}]), tile(G.Conveyor{}, 3n, 4n, [])]
    case C.Cryo{}:
      [tile(G.Factory{Rs.cryofluid_mixer()}, 5n, 4n, []), tile(G.Conveyor{}, 4n, 4n, []), tile(G.Node{}, 7n, 4n, [Game.Link{5n, 4n}]), tile(G.Conveyor{}, 3n, 4n, [])]

def aimed(+z: C.Brew, +n: Nat, +d: Nat, +l: B.Luck) -> G.Live:
  G.aim(P.name(z), Up.begin(recipe(z), dry(z), [R.Rate{n, d}], M.Float{}, l))

def begins(z: C.Brew, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) ->
    {live(z, B.permute(B.row_at(os, 0n), near0(z)), B.pick4(B.four(B.permute(B.row_at(os, 1n), near1(z))), Game.East{}), B.pick4(B.four(B.permute(B.row_at(os, 3n), near3())), Game.East{}), G.belt_facing(G.tile_at(places(z), B.pick4(B.four(B.permute(B.row_at(os, 1n), near1(z))), Game.East{})), Game.East{}), G.belt_facing(G.tile_at(places(z), B.pick4(B.four(B.permute(B.row_at(os, 3n), near3())), Game.East{})), Game.East{}), n, d) == aimed(z, n, d, B.Luck{os, us}) : G.Live}:
  match z:
    case C.Slag{}:
      {==}
    case C.Oil{}:
      {==}
    case C.Cryo{}:
      {==}

def front_slag(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(0n, Game.East{}), way(2n, Game.North{}), way(3n, Game.West{}))), Game.East{}) == Some{0n} : Maybe<&2, Nat>}:
  match k:
    case Fo.H1{Fo.T12{}}:
      {==}
    case Fo.H1{Fo.T21{}}:
      {==}
    case Fo.H2{Fo.T12{}}:
      {==}
    case Fo.H2{Fo.T21{}}:
      {==}
    case Fo.H3{Fo.T12{}}:
      {==}
    case Fo.H3{Fo.T21{}}:
      {==}

def front_two(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(0n, Game.East{}), way(3n, Game.West{}))), Game.East{}) == Some{0n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def front1(z: C.Brew, +cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near1(z))), Game.East{}) == Some{0n} : Maybe<&2, Nat>}:
  match z:
    case C.Slag{}:
      Fo.front_three(cs, way(0n, Game.East{}), way(2n, Game.North{}), way(3n, Game.West{}), Game.East{}, Some{0n}, k => front_slag(k))
    case C.Oil{}:
      Fo.front_two(cs, way(0n, Game.East{}), way(3n, Game.West{}), Game.East{}, Some{0n}, o => front_two(o))
    case C.Cryo{}:
      Fo.front_two(cs, way(0n, Game.East{}), way(3n, Game.West{}), Game.East{}, Some{0n}, o => front_two(o))

def front3(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near3())), Game.East{}) == Some{1n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, near3()), near3(), Fo.permute_one(cs, way(1n, Game.East{}))) : {B.pick4(B.four(_), Game.East{}) == Some{1n} : Maybe<&2, Nat>}
  {==}

def ready_is(z: C.Brew, +ws: +List<B.Way>, +n: Nat, +d: Nat) ->
    {ready(z, ws, n, d) == live(z, ws, Some{0n}, Some{1n}, G.belt_facing(G.tile_at(places(z), Some{0n}), Game.East{}), G.belt_facing(G.tile_at(places(z), Some{1n}), Game.East{}), n, d) : G.Live}:
  match z:
    case C.Slag{}:
      {==}
    case C.Oil{}:
      {==}
    case C.Cryo{}:
      {==}

def set_live(+z: C.Brew, +ws: +List<B.Way>, +f1: Maybe<&2, Nat>, +f3: Maybe<&2, Nat>, +n: Nat, +d: Nat, +e1: {f1 == Some{0n} : Maybe<&2, Nat>}, +e3: {f3 == Some{1n} : Maybe<&2, Nat>}) ->
    {ready(z, ws, n, d) == live(z, ws, f1, f3, G.belt_facing(G.tile_at(places(z), f1), Game.East{}), G.belt_facing(G.tile_at(places(z), f3), Game.East{}), n, d) : G.Live}:
  %Equal.sym(Maybe<&2, Nat>, f1, Some{0n}, e1) : {ready(z, ws, n, d) == live(z, ws, _, f3, G.belt_facing(G.tile_at(places(z), _), Game.East{}), G.belt_facing(G.tile_at(places(z), f3), Game.East{}), n, d) : G.Live}
  %Equal.sym(Maybe<&2, Nat>, f3, Some{1n}, e3) : {ready(z, ws, n, d) == live(z, ws, Some{0n}, _, G.belt_facing(G.tile_at(places(z), Some{0n}), Game.East{}), G.belt_facing(G.tile_at(places(z), _), Game.East{}), n, d) : G.Live}
  ready_is(z, ws, n, d)

# Every start of a print is one of the plants of FluidAny.
def begins_ready(+z: C.Brew, l: B.Luck, +n: Nat, +d: Nat) -> &ws:+List<B.Way> -> {ready(z, ws, n, d) == aimed(z, n, d, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      +ws = {B.permute(B.row_at(os, 0n), near0(z)) : +List<B.Way>}
      +f1 = {B.pick4(B.four(B.permute(B.row_at(os, 1n), near1(z))), Game.East{}) : Maybe<&2, Nat>}
      +f3 = {B.pick4(B.four(B.permute(B.row_at(os, 3n), near3())), Game.East{}) : Maybe<&2, Nat>}
      (ws, Equal.trans(G.Live, ready(z, ws, n, d), live(z, ws, f1, f3, G.belt_facing(G.tile_at(places(z), f1), Game.East{}), G.belt_facing(G.tile_at(places(z), f3), Game.East{}), n, d), aimed(z, n, d, B.Luck{os, us}),
        set_live(z, ws, f1, f3, n, d, front1(z, B.row_at(os, 1n)), front3(B.row_at(os, 3n))), begins(z, os, us, n, d)))
