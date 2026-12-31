import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PulvClock.bend as C
import ./PulvExit.bend as E
import ./PulvLane.bend as La
import ./PulvOne.bend as P
import ./PulvSplit.bend as X
import ./PulvSums.bend as S
import ./Timing.bend as T
import ./PulvPair.bend as Q
import ./PulvTwin.bend as W
import ./FourRuns.bend as Fo
import ./GenLaw.bend as GL
import ./GenUp.bend as Up
import ./Ports.bend as Po
import ./PulvAny2.bend as Ay
import ./PulvGate.bend as Ga
import ./Rate.bend as R

# The compiled 4x1 for two pulverizers, for every order of neighbours.
# Written by explore/pulver/proof/pre.py from made2.src, after PressMade2 of claude/bend2-graphite.

# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, l: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, r, None{}, None{}, l}

# From the west: a pulverizer, an unset sorter, a pulverizer, the node. Scrap comes
# into the sorter from the north, sand leaves it to the south.
def print() -> Up.Print:
  Up.Print{4n, 122n, G.Design{G.Layout{4n, 1n, [tile(G.Factory{Rs.pulverizer()}, 0n, 0n, Game.East{}, []), tile(G.Factory{Rs.pulverizer()}, 2n, 0n, Game.East{}, []), tile(G.Sorter{}, 1n, 0n, Game.East{}, []),
    tile(G.Node{}, 3n, 0n, Game.East{}, [Game.Link{0n, 0n}])]},
    [G.Inlet{1n, 0n, Game.North{}, 1n, R.Rate{3n, 0n}}], [Po.Outlet{1n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}}

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def first() -> W.St:
  W.St{0n, 0n, 0, 0n, 0n, 0n, 0, 0n, False{}, P.R0{}, M.one(), 0n, P.R0{}, M.one(), 0n, 0n, 0n}

def dawn() -> G.State:
  Ay.state(first(), [7n, 6n, 5n, 4n, 1n, 0n], 0n, 0n, False{})

def places() -> +List<G.Tile>:
  G.places_of(G.site(G.Design{G.Layout{4n, 1n, G.tiles_of(Up.base_of(print()))}, [G.Inlet{1n, 0n, Game.North{}, 1n, R.Rate{3n, 0n}}], [Po.Outlet{1n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}))

def track(+s: U32, +f: Maybe<&2, Nat>) -> G.Part:
  G.Track{s, False{}, Game.South{}, f, G.belt_facing(G.tile_at(places(), f), Game.South{})}

def live(+t: M.Timing, +w0: +List<B.Way>, +w1: +List<B.Way>, +near: B.Four, +f4: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, +f6: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[G.Oven{True{}, True{}, C.gain(t), C.full(t), w0}, G.Oven{True{}, True{}, C.gain(t), C.full(t), w1}, G.Gate{B.Sort{}, None{}, near}, G.Fixed{}, track(43003360, f4), track(18790482, f5), track(18790482, f6), G.Sink{0n}],
    [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def ready(+t: M.Timing, +ob: Q.Order2, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{Q.parts(t, ob, 18790482, 43003360), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def begins(t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) -> {live(t, B.permute(B.row_at(os, 0n), [way(2n, Game.East{})]), B.permute(B.row_at(os, 1n), [way(2n, Game.West{}), way(3n, Game.East{})]), B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.East{}), way(4n, Game.North{}), way(5n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(2n, Game.South{}), way(6n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(2n, Game.North{}), way(7n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 6n), [way(4n, Game.South{})])), Game.South{}), n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def south4(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(2n, Game.South{}), way(6n, Game.North{}))), Game.South{}) == Some{2n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def south5(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(2n, Game.North{}), way(7n, Game.South{}))), Game.South{}) == Some{7n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def south6(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, [way(4n, Game.South{})])), Game.South{}) == Some{4n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, [way(4n, Game.South{})]), [way(4n, Game.South{})], Fo.permute_one(cs, way(4n, Game.South{}))) : {B.pick4(B.four(_), Game.South{}) == Some{4n} : Maybe<&2, Nat>}
  {==}

def order(o: Fo.Two) -> Q.Order2:
  match o:
    case Fo.T12{}:
      Q.T12{}
    case Fo.T21{}:
      Q.T21{}

def ready_is(t: M.Timing, ob: Fo.Two, +n: Nat, +d: Nat) -> {ready(t, order(ob), n, d) == live(t, [way(2n, Game.East{})], Fo.two(ob, way(2n, Game.West{}), way(3n, Game.East{})), Q.around(), Some{2n}, Some{7n}, Some{4n}, n, d) : G.Live}:
  match t ob:
    case M.Float{} Fo.T12{}:
      {==}
    case M.Float{} Fo.T21{}:
      {==}
    case M.Nominal{} Fo.T12{}:
      {==}
    case M.Nominal{} Fo.T21{}:
      {==}

def set_live(+t: M.Timing, +w0: +List<B.Way>, +v0: +List<B.Way>, +w1: +List<B.Way>, +v1: +List<B.Way>, +fo: B.Four, +f4: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, +f6: Maybe<&2, Nat>, +n: Nat, +d: Nat,
  e0: {w0 == v0 : +List<B.Way>}, e1: {w1 == v1 : +List<B.Way>}, e2: {fo == Q.around() : B.Four}, e4: {f4 == Some{2n} : Maybe<&2, Nat>}, e5: {f5 == Some{7n} : Maybe<&2, Nat>}, e6: {f6 == Some{4n} : Maybe<&2, Nat>}) ->
    {live(t, v0, v1, Q.around(), Some{2n}, Some{7n}, Some{4n}, n, d) == live(t, w0, w1, fo, f4, f5, f6, n, d) : G.Live}:
  %e0 : {live(t, _, v1, Q.around(), Some{2n}, Some{7n}, Some{4n}, n, d) == live(t, w0, w1, fo, f4, f5, f6, n, d) : G.Live}
  %e1 : {live(t, w0, _, Q.around(), Some{2n}, Some{7n}, Some{4n}, n, d) == live(t, w0, w1, fo, f4, f5, f6, n, d) : G.Live}
  %e2 : {live(t, w0, w1, _, Some{2n}, Some{7n}, Some{4n}, n, d) == live(t, w0, w1, fo, f4, f5, f6, n, d) : G.Live}
  %e4 : {live(t, w0, w1, fo, _, Some{7n}, Some{4n}, n, d) == live(t, w0, w1, fo, f4, f5, f6, n, d) : G.Live}
  %e5 : {live(t, w0, w1, fo, f4, _, Some{4n}, n, d) == live(t, w0, w1, fo, f4, f5, f6, n, d) : G.Live}
  %e6 : {live(t, w0, w1, fo, f4, f5, _, n, d) == live(t, w0, w1, fo, f4, f5, f6, n, d) : G.Live}
  {==}

def begins_at(+t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat, q: &o:Fo.Two -> {B.permute(B.row_at(os, 1n), [way(2n, Game.West{}), way(3n, Game.East{})]) == Fo.two(o, way(2n, Game.West{}), way(3n, Game.East{})) : +List<B.Way>}) -> &ob:Q.Order2 -> {ready(t, ob, n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  (+ob, e1) = q
  +v0 = {[way(2n, Game.East{})] : +List<B.Way>}
  +v1 = {Fo.two(ob, way(2n, Game.West{}), way(3n, Game.East{})) : +List<B.Way>}
  (order(ob), Equal.trans(G.Live, ready(t, order(ob), n, d), live(t, v0, v1, Q.around(), Some{2n}, Some{7n}, Some{4n}, n, d), Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}), ready_is(t, ob, n, d),
    Equal.trans(G.Live, live(t, v0, v1, Q.around(), Some{2n}, Some{7n}, Some{4n}, n, d), live(t, B.permute(B.row_at(os, 0n), [way(2n, Game.East{})]), B.permute(B.row_at(os, 1n), [way(2n, Game.West{}), way(3n, Game.East{})]), B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.East{}), way(4n, Game.North{}), way(5n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(2n, Game.South{}), way(6n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(2n, Game.North{}), way(7n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 6n), [way(4n, Game.South{})])), Game.South{}), n, d), Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}),
      set_live(t, B.permute(B.row_at(os, 0n), [way(2n, Game.East{})]), v0, B.permute(B.row_at(os, 1n), [way(2n, Game.West{}), way(3n, Game.East{})]), v1, B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.East{}), way(4n, Game.North{}), way(5n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(2n, Game.South{}), way(6n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(2n, Game.North{}), way(7n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 6n), [way(4n, Game.South{})])), Game.South{}), n, d, Fo.permute_one(B.row_at(os, 0n), way(2n, Game.East{})), e1, Ga.gate_four(B.row_at(os, 2n), 0n, 1n, 4n, 5n),
        Fo.front_two(B.row_at(os, 4n), way(2n, Game.South{}), way(6n, Game.North{}), Game.South{}, Some{2n}, k => south4(k)),
        Fo.front_two(B.row_at(os, 5n), way(2n, Game.North{}), way(7n, Game.South{}), Game.South{}, Some{7n}, k => south5(k)), south6(B.row_at(os, 6n))),
      begins(t, os, us, n, d))))

def begins_ready(+t: M.Timing, l: B.Luck, +n: Nat, +d: Nat) -> &ob:Q.Order2 -> {ready(t, ob, n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      begins_at(t, os, us, n, d, Fo.permute_two(B.row_at(os, 1n), way(2n, Game.West{}), way(3n, Game.East{})))
