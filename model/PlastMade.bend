import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./AnySupply.bend as Any
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastOne.bend as P
import ./PlastTick.bend as Tk
import ./PlastAny.bend as An
import ./Ports.bend as Po
import ./FourRuns.bend as Fo
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Wr
import ./PlastTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# The compiled 2x4 for one plastanium compressor, for every order of neighbours. Written by
# explore/plast/proof/pre.py from made.src.




# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, r, None{}, None{}, links}

# Titanium comes in below on the left and goes up into the compressor, plastanium goes
# down onto the belt on the right and out to the east. Above: the oil comes in through a
# conduit on the left, and the power node on the right feeds the compressor.
def wet() -> Wet.Print:
  Wet.Print{Up.Print{8n, 345n, G.Design{G.Layout{2n, 4n, [tile(G.Factory{Wr.plastanium_compressor()}, 0n, 1n, Game.East{}, []),
      tile(G.Conveyor{}, 0n, 0n, Game.North{}, []), tile(G.Conveyor{}, 1n, 0n, Game.East{}, []), tile(G.Node{}, 1n, 3n, Game.East{}, [Game.Link{0n, 1n}])]},
    [G.Inlet{0n, 0n, Game.South{}, 0n, R.Rate{2n, 0n}}], [Po.Outlet{1n, 0n, Game.East{}}], [Game.Link{1n, 3n}]}},
    [W.Laid{W.Conduit{}, 0n, 3n, Game.South{}, None{}}], [W.Source{0n, 3n, Game.North{}, R.Rate{15n, 0n}}]}

# Without its pipes.
def print() -> Up.Print:
  Wet.dry_print(wet())

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def near0() -> +List<B.Way>:
  [way(1n, Game.South{}), way(2n, Game.South{}), way(3n, Game.North{})]

def near1() -> +List<B.Way>:
  [way(0n, Game.North{}), way(2n, Game.East{}), way(4n, Game.South{})]

def near2() -> +List<B.Way>:
  [way(0n, Game.North{}), way(1n, Game.West{}), way(5n, Game.East{})]

def near3() -> +List<B.Way>:
  [way(1n, Game.North{})]

def places() -> +List<G.Tile>:
  [tile(G.Factory{Wr.plastanium_compressor()}, 4n, 5n, Game.East{}, []), tile(G.Conveyor{}, 4n, 4n, Game.North{}, []), tile(G.Conveyor{}, 5n, 4n, Game.East{}, []),
    tile(G.Node{}, 5n, 7n, Game.East{}, [Game.Link{4n, 5n}]), tile(G.Conveyor{}, 4n, 3n, Game.North{}, []), tile(G.Void{}, 6n, 4n, Game.East{}, [])]

def belt(rot: Game.Rot, +f: Maybe<&2, Nat>) -> G.Part:
  match rot:
    case Game.East{}:
      G.Track{18790482, False{}, Game.East{}, f, G.belt_facing(G.tile_at(places(), f), Game.East{})}
    case other:
      G.Track{18790482, False{}, Game.North{}, f, G.belt_facing(G.tile_at(places(), f), Game.North{})}

def dawn() -> G.State:
  An.state(P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, [5n, 4n, 2n, 1n, 0n], 0n, 0n, False{})

# gg: the maker whose work is counted.
def live(+t: M.Timing, +gg: Nat, +ws: +List<B.Way>, +f1: Maybe<&2, Nat>, +f2: Maybe<&2, Nat>, +f3: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[G.oven(t, Wr.plastanium_compressor(), True{}, ws), belt(Game.North{}, f1), belt(Game.East{}, f2), G.Fixed{}, belt(Game.North{}, f3), G.Sink{1n}],
    [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, dawn()}

def ready(+t: M.Timing, +o: Fo.Three, +gg: Nat, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{P.parts(t, o, 18790482, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, dawn()}

def begins(+t: M.Timing, +gg: Nat, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) ->
    {live(t, gg, B.permute(B.row_at(os, 0n), near0()), B.pick4(B.four(B.permute(B.row_at(os, 1n), near1())), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 2n), near2())), Game.East{}),
      B.pick4(B.four(B.permute(B.row_at(os, 4n), near3())), Game.North{}), n, d) == G.aim(gg, Up.begin(Wr.plastanium(), print(), [R.Rate{n, d}], t, B.Luck{os, us})) : G.Live}:
  {==}

def front1(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(0n, Game.North{}), way(2n, Game.East{}), way(4n, Game.South{}))), Game.North{}) == Some{0n} : Maybe<&2, Nat>}:
  match k:
    case Fo.H1{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H2{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H3{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}

def front2(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(0n, Game.North{}), way(1n, Game.West{}), way(5n, Game.East{}))), Game.East{}) == Some{5n} : Maybe<&2, Nat>}:
  match k:
    case Fo.H1{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H2{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H3{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}

def front3(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near3())), Game.North{}) == Some{1n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, near3()), near3(), Fo.permute_one(cs, way(1n, Game.North{}))) : {B.pick4(B.four(_), Game.North{}) == Some{1n} : Maybe<&2, Nat>}
  {==}

def ready_is(t: M.Timing, +o: Fo.Three, +gg: Nat, +n: Nat, +d: Nat) -> {ready(t, o, gg, n, d) == live(t, gg, P.sides(o), Some{0n}, Some{5n}, Some{1n}, n, d) : G.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def set_live(+t: M.Timing, +gg: Nat, +ws: +List<B.Way>, +vs: +List<B.Way>, +f1: Maybe<&2, Nat>, +f2: Maybe<&2, Nat>, +f3: Maybe<&2, Nat>, +n: Nat, +d: Nat,
  e0: {ws == vs : +List<B.Way>}, e1: {f1 == Some{0n} : Maybe<&2, Nat>}, e2: {f2 == Some{5n} : Maybe<&2, Nat>}, e3: {f3 == Some{1n} : Maybe<&2, Nat>}) ->
    {live(t, gg, vs, Some{0n}, Some{5n}, Some{1n}, n, d) == live(t, gg, ws, f1, f2, f3, n, d) : G.Live}:
  %e0 : {live(t, gg, _, Some{0n}, Some{5n}, Some{1n}, n, d) == live(t, gg, ws, f1, f2, f3, n, d) : G.Live}
  %e1 : {live(t, gg, ws, _, Some{5n}, Some{1n}, n, d) == live(t, gg, ws, f1, f2, f3, n, d) : G.Live}
  %e2 : {live(t, gg, ws, f1, _, Some{1n}, n, d) == live(t, gg, ws, f1, f2, f3, n, d) : G.Live}
  %e3 : {live(t, gg, ws, f1, f2, _, n, d) == live(t, gg, ws, f1, f2, f3, n, d) : G.Live}
  {==}

def begins_at(+t: M.Timing, +gg: Nat, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat, p: &o:Fo.Three -> {B.permute(B.row_at(os, 0n), near0()) == P.sides(o) : +List<B.Way>}) ->
    &o:Fo.Three -> {ready(t, o, gg, n, d) == G.aim(gg, Up.begin(Wr.plastanium(), print(), [R.Rate{n, d}], t, B.Luck{os, us})) : G.Live}:
  (+o, e) = p
  +f1 = {B.pick4(B.four(B.permute(B.row_at(os, 1n), near1())), Game.North{}) : Maybe<&2, Nat>}
  +f2 = {B.pick4(B.four(B.permute(B.row_at(os, 2n), near2())), Game.East{}) : Maybe<&2, Nat>}
  +f3 = {B.pick4(B.four(B.permute(B.row_at(os, 4n), near3())), Game.North{}) : Maybe<&2, Nat>}
  +ws = {B.permute(B.row_at(os, 0n), near0()) : +List<B.Way>}
  +vs = {P.sides(o) : +List<B.Way>}
  (o, Equal.trans(G.Live, ready(t, o, gg, n, d), live(t, gg, vs, Some{0n}, Some{5n}, Some{1n}, n, d), G.aim(gg, Up.begin(Wr.plastanium(), print(), [R.Rate{n, d}], t, B.Luck{os, us})), ready_is(t, o, gg, n, d),
    Equal.trans(G.Live, live(t, gg, vs, Some{0n}, Some{5n}, Some{1n}, n, d), live(t, gg, ws, f1, f2, f3, n, d), G.aim(gg, Up.begin(Wr.plastanium(), print(), [R.Rate{n, d}], t, B.Luck{os, us})),
      set_live(t, gg, ws, vs, f1, f2, f3, n, d, e,
        Fo.front_three(B.row_at(os, 1n), way(0n, Game.North{}), way(2n, Game.East{}), way(4n, Game.South{}), Game.North{}, Some{0n}, k => front1(k)),
        Fo.front_three(B.row_at(os, 2n), way(0n, Game.North{}), way(1n, Game.West{}), way(5n, Game.East{}), Game.East{}, Some{5n}, k => front2(k)),
        front3(B.row_at(os, 4n))),
      begins(t, gg, os, us, n, d))))

def begins_ready(+t: M.Timing, +gg: Nat, l: B.Luck, +n: Nat, +d: Nat) -> &o:Fo.Three -> {ready(t, o, gg, n, d) == G.aim(gg, Up.begin(Wr.plastanium(), print(), [R.Rate{n, d}], t, l)) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      begins_at(t, gg, os, us, n, d, Fo.permute_three(B.row_at(os, 0n), way(1n, Game.South{}), way(2n, Game.South{}), way(3n, Game.North{})))

# Before anything is aimed at, no maker is counted.
def aimless(+t: M.Timing, l: B.Luck, +n: Nat, +d: Nat) -> {G.aim(0n, Up.begin(Wr.plastanium(), print(), [R.Rate{n, d}], t, l)) == Up.begin(Wr.plastanium(), print(), [R.Rate{n, d}], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      {==}
