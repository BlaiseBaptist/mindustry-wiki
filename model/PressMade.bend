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
import ./PressClock.bend as C
import ./PressOrder.bend as O
import ./PressSums.bend as S
import ./PressOne.bend as P
import ./PressTick.bend as Tk
import ./PressAny.bend as An
import ./Ports.bend as Po
import ./FourRuns.bend as Fo
import ./GenUp.bend as Up
import ./PressTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# The compiled 3x2 for one graphite press, for every order of neighbours. Written by
# explore/graphite/proof/pre.py from made.src.




# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot) -> G.Tile:
  G.Tile{b, x, y, r, None{}, None{}, []}

# The press, the belt that brings coal from the east and the belt below it that
# takes graphite out to the east.
def print() -> Up.Print:
  Up.Print{6n, 107n, G.Design{G.Layout{3n, 2n, [tile(G.Factory{Rs.graphite_press()}, 0n, 0n, Game.East{}), tile(G.Conveyor{}, 2n, 1n, Game.West{}), tile(G.Conveyor{}, 2n, 0n, Game.East{})]},
    [G.Inlet{2n, 1n, Game.East{}, 1n, R.Rate{4n, 2n}}], [Po.Outlet{2n, 0n, Game.East{}}], []}}

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def near0() -> +List<B.Way>:
  [way(1n, Game.East{}), way(2n, Game.East{})]

def near1() -> +List<B.Way>:
  [way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.East{})]

def near2() -> +List<B.Way>:
  [way(0n, Game.West{}), way(1n, Game.North{}), way(4n, Game.East{})]

def near3() -> +List<B.Way>:
  [way(1n, Game.West{}), way(4n, Game.South{})]

def places() -> +List<G.Tile>:
  [tile(G.Factory{Rs.graphite_press()}, 4n, 4n, Game.East{}), tile(G.Conveyor{}, 6n, 5n, Game.West{}), tile(G.Conveyor{}, 6n, 4n, Game.East{}), tile(G.Conveyor{}, 7n, 5n, Game.West{}), tile(G.Void{}, 7n, 4n, Game.East{})]

def belt(rot: Game.Rot, +f: Maybe<&2, Nat>) -> G.Part:
  match rot:
    case Game.East{}:
      G.Track{18790482, False{}, Game.East{}, f, G.belt_facing(G.tile_at(places(), f), Game.East{})}
    case other:
      G.Track{18790482, False{}, Game.West{}, f, G.belt_facing(G.tile_at(places(), f), Game.West{})}

def dawn() -> G.State:
  An.state(P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, [4n, 3n, 2n, 1n, 0n], 0n, 0n, False{})

def live(+t: M.Timing, +ws: +List<B.Way>, +f1: Maybe<&2, Nat>, +f2: Maybe<&2, Nat>, +f3: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[G.oven(t, Rs.graphite_press(), False{}, ws), belt(Game.West{}, f1), belt(Game.East{}, f2), belt(Game.West{}, f3), G.Sink{0n}],
    [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def ready(+t: M.Timing, +o: P.Order2, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{P.parts(t, o, 18790482, Some{1n}, True{}), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def begins(+t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) ->
    {live(t, B.permute(B.row_at(os, 0n), near0()), B.pick4(B.four(B.permute(B.row_at(os, 1n), near1())), Game.West{}), B.pick4(B.four(B.permute(B.row_at(os, 2n), near2())), Game.East{}),
      B.pick4(B.four(B.permute(B.row_at(os, 3n), near3())), Game.West{}), n, d) == Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  {==}

def front1(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.East{}))), Game.West{}) == Some{0n} : Maybe<&2, Nat>}:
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

def front2(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(0n, Game.West{}), way(1n, Game.North{}), way(4n, Game.East{}))), Game.East{}) == Some{4n} : Maybe<&2, Nat>}:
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

def front3(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(1n, Game.West{}), way(4n, Game.South{}))), Game.West{}) == Some{1n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def order(o: Fo.Two) -> P.Order2:
  match o:
    case Fo.T12{}:
      P.T12{}
    case Fo.T21{}:
      P.T21{}

def ready_is(t: M.Timing, o: Fo.Two, +n: Nat, +d: Nat) -> {ready(t, order(o), n, d) == live(t, Fo.two(o, way(1n, Game.East{}), way(2n, Game.East{})), Some{0n}, Some{4n}, Some{1n}, n, d) : G.Live}:
  match t o:
    case M.Float{} Fo.T12{}:
      {==}
    case M.Float{} Fo.T21{}:
      {==}
    case M.Nominal{} Fo.T12{}:
      {==}
    case M.Nominal{} Fo.T21{}:
      {==}

def set_live(+t: M.Timing, +ws: +List<B.Way>, +vs: +List<B.Way>, +f1: Maybe<&2, Nat>, +f2: Maybe<&2, Nat>, +f3: Maybe<&2, Nat>, +n: Nat, +d: Nat,
  e0: {ws == vs : +List<B.Way>}, e1: {f1 == Some{0n} : Maybe<&2, Nat>}, e2: {f2 == Some{4n} : Maybe<&2, Nat>}, e3: {f3 == Some{1n} : Maybe<&2, Nat>}) ->
    {live(t, vs, Some{0n}, Some{4n}, Some{1n}, n, d) == live(t, ws, f1, f2, f3, n, d) : G.Live}:
  %e0 : {live(t, _, Some{0n}, Some{4n}, Some{1n}, n, d) == live(t, ws, f1, f2, f3, n, d) : G.Live}
  %e1 : {live(t, ws, _, Some{4n}, Some{1n}, n, d) == live(t, ws, f1, f2, f3, n, d) : G.Live}
  %e2 : {live(t, ws, f1, _, Some{1n}, n, d) == live(t, ws, f1, f2, f3, n, d) : G.Live}
  %e3 : {live(t, ws, f1, f2, _, n, d) == live(t, ws, f1, f2, f3, n, d) : G.Live}
  {==}

def begins_at(+t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat, p: &o:Fo.Two -> {B.permute(B.row_at(os, 0n), near0()) == Fo.two(o, way(1n, Game.East{}), way(2n, Game.East{})) : +List<B.Way>}) ->
    &o:P.Order2 -> {ready(t, o, n, d) == Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  (+o, e) = p
  +f1 = {B.pick4(B.four(B.permute(B.row_at(os, 1n), near1())), Game.West{}) : Maybe<&2, Nat>}
  +f2 = {B.pick4(B.four(B.permute(B.row_at(os, 2n), near2())), Game.East{}) : Maybe<&2, Nat>}
  +f3 = {B.pick4(B.four(B.permute(B.row_at(os, 3n), near3())), Game.West{}) : Maybe<&2, Nat>}
  +ws = {B.permute(B.row_at(os, 0n), near0()) : +List<B.Way>}
  +vs = {Fo.two(o, way(1n, Game.East{}), way(2n, Game.East{})) : +List<B.Way>}
  (order(o), Equal.trans(G.Live, ready(t, order(o), n, d), live(t, vs, Some{0n}, Some{4n}, Some{1n}, n, d), Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us}), ready_is(t, o, n, d),
    Equal.trans(G.Live, live(t, vs, Some{0n}, Some{4n}, Some{1n}, n, d), live(t, ws, f1, f2, f3, n, d), Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us}),
      set_live(t, ws, vs, f1, f2, f3, n, d, e,
        Fo.front_three(B.row_at(os, 1n), way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.East{}), Game.West{}, Some{0n}, k => front1(k)),
        Fo.front_three(B.row_at(os, 2n), way(0n, Game.West{}), way(1n, Game.North{}), way(4n, Game.East{}), Game.East{}, Some{4n}, k => front2(k)),
        Fo.front_two(B.row_at(os, 3n), way(1n, Game.West{}), way(4n, Game.South{}), Game.West{}, Some{1n}, k => front3(k))),
      begins(t, os, us, n, d))))

def begins_ready(+t: M.Timing, l: B.Luck, +n: Nat, +d: Nat) -> &o:P.Order2 -> {ready(t, o, n, d) == Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      begins_at(t, os, us, n, d, Fo.permute_two(B.row_at(os, 0n), way(1n, Game.East{}), way(2n, Game.East{})))

