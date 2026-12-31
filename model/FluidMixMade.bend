import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidAny.bend as An
import ./FluidClock.bend as C
import ./FluidDuo.bend as Du
import ./FluidDuoDay.bend as Dd
import ./FluidDuoAny.bend as Da
import ./FluidMade.bend as Md
import ./FluidOne.bend as P
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenCopies.bend as Co
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./GenPour.bend as Gp
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Rs
import ./Machine.bend as M
import ./Ports.bend as Po
import ./Rate.bend as R

# The print with two cryofluid mixers, 5x3, and what it compiles to for every order of
# neighbours. Written by explore/fluids/proof/pre.py from mixmade.src.
#
# The titanium comes in from the north on the overflow gate at (1, 2). South of it stands
# the first mixer, east of it the second. Water comes in from the east at (4, 0) over a
# bridge-conduit whose end (2, 0) touches both. The first mixer's cryofluid goes over a
# bridge-conduit from (0, 2) to (4, 2) and with the second's out at (4, 1), to the east.
# Bridge-conduits need no power.

def dry() -> Up.Print:
  Up.Print{15n, 0n, G.Design{G.Layout{5n, 3n, [Md.tile(G.Factory{Rs.cryofluid_mixer()}, 0n, 0n, []), Md.tile(G.Factory{Rs.cryofluid_mixer()}, 2n, 1n, []), Md.tile(G.Overflow{}, 1n, 2n, []), Md.tile(G.Node{}, 3n, 0n, [Game.Link{0n, 0n}, Game.Link{2n, 1n}])]},
    [G.Inlet{1n, 2n, Game.North{}, 0n, R.Rate{1n, 0n}}], [], [Game.Link{3n, 0n}]}}

def print() -> Gp.Print:
  Gp.Print{Wet.Print{dry(), [W.Laid{W.Near{}, 2n, 0n, Game.East{}, None{}}, W.Laid{W.Near{}, 4n, 0n, Game.East{}, Some{Game.Link{2n, 0n}}}, W.Laid{W.Near{}, 0n, 2n, Game.East{}, Some{Game.Link{4n, 2n}}}, W.Laid{W.Near{}, 4n, 2n, Game.East{}, None{}}, W.Laid{W.Conduit{}, 4n, 1n, Game.East{}, None{}}],
    [W.Source{4n, 0n, Game.East{}, R.Rate{24n, 0n}}]}, Po.Outlet{4n, 1n, Game.East{}}}

def top() -> R.Rate:
  R.Rate{24n, 0n}

def laid() -> Gp.Laid(Rs.cryofluid(), Rs.cryofluid_drinks(), print()):
  r => {==}

def core() -> Gp.Core(Rs.cryofluid(), dry(), top()):
  ({==}, ({==}, ({==}, {==})))

def placed() -> Co.Placed(Rs.cryofluid(), dry()):
  r => {==}

def dawn() -> G.State:
  Dd.state(C.Cryo{}, Dd.St{0n, 0n, 0, 0, P.R0{}, M.one(), 0n, 0n, Du.T45{}}, 0n, 0n, False{})

def aimed(+n: Nat, +d: Nat, +l: B.Luck) -> G.Live:
  G.aim(P.name(C.Cryo{}), Up.begin(Rs.cryofluid(), dry(), [R.Rate{n, d}], M.Float{}, l))

# ---- The compiled plant, for every order of neighbours ----

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def near0() -> +List<B.Way>:
  [way(1n, Game.East{}), way(2n, Game.North{})]

def near1() -> +List<B.Way>:
  [way(0n, Game.West{}), way(2n, Game.West{}), way(3n, Game.South{})]

def near2() -> +List<B.Way>:
  [way(0n, Game.South{}), way(1n, Game.East{}), way(4n, Game.North{})]

def near4() -> +List<B.Way>:
  [way(2n, Game.South{}), way(5n, Game.North{})]

def near5() -> +List<B.Way>:
  [way(4n, Game.South{})]

def places() -> +List<G.Tile>:
  [Md.tile(G.Factory{Rs.cryofluid_mixer()}, 4n, 4n, []), Md.tile(G.Factory{Rs.cryofluid_mixer()}, 6n, 5n, []), Md.tile(G.Overflow{}, 5n, 6n, []), Md.tile(G.Node{}, 7n, 4n, [Game.Link{4n, 4n}, Game.Link{6n, 5n}]), G.Tile{G.Titanium{}, 5n, 7n, Game.South{}, None{}, None{}, []}, G.Tile{G.Conveyor{}, 5n, 8n, Game.South{}, None{}, None{}, []}]

def live(+ws: +List<B.Way>, +vs: +List<B.Way>, +f: B.Four, +f4: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, +a4: Bool, +a5: Bool, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[G.Oven{True{}, True{}, C.gain(C.Cryo{}), C.full(C.Cryo{}), ws}, G.Oven{True{}, True{}, C.gain(C.Cryo{}), C.full(C.Cryo{}), vs}, G.Gate{B.Over{}, None{}, f}, G.Fixed{}, G.Track{43003360, False{}, Game.South{}, f4, a4}, G.Track{18790482, False{}, Game.South{}, f5, a5}], [G.Feed{Some{4n}, Game.South{}, 5n, 0n, R.per_tick(R.Rate{n, d})}], P.name(C.Cryo{})}, dawn()}

def begins(+os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) ->
    {live(B.permute(B.row_at(os, 0n), near0()), B.permute(B.row_at(os, 1n), near1()), B.four(B.permute(B.row_at(os, 2n), near2())), B.pick4(B.four(B.permute(B.row_at(os, 4n), near4())), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 5n), near5())), Game.South{}), G.belt_facing(G.tile_at(places(), B.pick4(B.four(B.permute(B.row_at(os, 4n), near4())), Game.South{})), Game.South{}), G.belt_facing(G.tile_at(places(), B.pick4(B.four(B.permute(B.row_at(os, 5n), near5())), Game.South{})), Game.South{}), n, d) == aimed(n, d, B.Luck{os, us}) : G.Live}:
  {==}

def gate_three(k: Fo.Three) -> {B.four(Fo.three(k, way(0n, Game.South{}), way(1n, Game.East{}), way(4n, Game.North{}))) == B.Four{Some{1n}, Some{4n}, None{}, Some{0n}} : B.Four}:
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

def gate_as(+l: +List<B.Way>, h: &k:Fo.Three -> {l == Fo.three(k, way(0n, Game.South{}), way(1n, Game.East{}), way(4n, Game.North{})) : +List<B.Way>}) -> {B.four(l) == B.Four{Some{1n}, Some{4n}, None{}, Some{0n}} : B.Four}:
  (+k, e) = h
  %Equal.sym(+List<B.Way>, l, Fo.three(k, way(0n, Game.South{}), way(1n, Game.East{}), way(4n, Game.North{})), e) : {B.four(_) == B.Four{Some{1n}, Some{4n}, None{}, Some{0n}} : B.Four}
  gate_three(k)

def gate_is(+cs: +List<Nat>) -> {B.four(B.permute(cs, near2())) == B.Four{Some{1n}, Some{4n}, None{}, Some{0n}} : B.Four}:
  gate_as(B.permute(cs, near2()), Fo.permute_three(cs, way(0n, Game.South{}), way(1n, Game.East{}), way(4n, Game.North{})))

def south_two(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(2n, Game.South{}), way(5n, Game.North{}))), Game.South{}) == Some{2n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def front4(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near4())), Game.South{}) == Some{2n} : Maybe<&2, Nat>}:
  Fo.front_two(cs, way(2n, Game.South{}), way(5n, Game.North{}), Game.South{}, Some{2n}, o => south_two(o))

def front5(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near5())), Game.South{}) == Some{4n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, near5()), near5(), Fo.permute_one(cs, way(4n, Game.South{}))) : {B.pick4(B.four(_), Game.South{}) == Some{4n} : Maybe<&2, Nat>}
  {==}

def set_live(+ws: +List<B.Way>, +vs: +List<B.Way>, +f: B.Four, +f4: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, +n: Nat, +d: Nat, +e: {f == B.Four{Some{1n}, Some{4n}, None{}, Some{0n}} : B.Four}, +e4: {f4 == Some{2n} : Maybe<&2, Nat>}, +e5: {f5 == Some{4n} : Maybe<&2, Nat>}) ->
    {G.Live{Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), dawn()} == live(ws, vs, f, f4, f5, G.belt_facing(G.tile_at(places(), f4), Game.South{}), G.belt_facing(G.tile_at(places(), f5), Game.South{}), n, d) : G.Live}:
  %Equal.sym(B.Four, f, B.Four{Some{1n}, Some{4n}, None{}, Some{0n}}, e) : {G.Live{Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), dawn()} == live(ws, vs, _, f4, f5, G.belt_facing(G.tile_at(places(), f4), Game.South{}), G.belt_facing(G.tile_at(places(), f5), Game.South{}), n, d) : G.Live}
  %Equal.sym(Maybe<&2, Nat>, f4, Some{2n}, e4) : {G.Live{Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), dawn()} == live(ws, vs, B.Four{Some{1n}, Some{4n}, None{}, Some{0n}}, _, f5, G.belt_facing(G.tile_at(places(), _), Game.South{}), G.belt_facing(G.tile_at(places(), f5), Game.South{}), n, d) : G.Live}
  %Equal.sym(Maybe<&2, Nat>, f5, Some{4n}, e5) : {G.Live{Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), dawn()} == live(ws, vs, B.Four{Some{1n}, Some{4n}, None{}, Some{0n}}, Some{2n}, _, G.belt_facing(G.tile_at(places(), Some{2n}), Game.South{}), G.belt_facing(G.tile_at(places(), _), Game.South{}), n, d) : G.Live}
  {==}

# Every start of the print is one of the plants of FluidDuoAny.
def Starts(+n: Nat, +d: Nat, +l: B.Luck) -> Type:
  &ws:+List<B.Way> -> &vs:+List<B.Way> -> {G.Live{Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), dawn()} == aimed(n, d, l) : G.Live}

def begins_ready(l: B.Luck, +n: Nat, +d: Nat) -> Starts(n, d, l):
  match l:
    case B.Luck{+os, +us}:
      +ws = {B.permute(B.row_at(os, 0n), near0()) : +List<B.Way>}
      +vs = {B.permute(B.row_at(os, 1n), near1()) : +List<B.Way>}
      +f = {B.four(B.permute(B.row_at(os, 2n), near2())) : B.Four}
      +f4 = {B.pick4(B.four(B.permute(B.row_at(os, 4n), near4())), Game.South{}) : Maybe<&2, Nat>}
      +f5 = {B.pick4(B.four(B.permute(B.row_at(os, 5n), near5())), Game.South{}) : Maybe<&2, Nat>}
      (ws, (vs, Equal.trans(G.Live, G.Live{Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), dawn()}, live(ws, vs, f, f4, f5, G.belt_facing(G.tile_at(places(), f4), Game.South{}), G.belt_facing(G.tile_at(places(), f5), Game.South{}), n, d), aimed(n, d, B.Luck{os, us}),
        set_live(ws, vs, f, f4, f5, n, d, gate_is(B.row_at(os, 2n)), front4(B.row_at(os, 4n)), front5(B.row_at(os, 5n))), begins(os, us, n, d))))
