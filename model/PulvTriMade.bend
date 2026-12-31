import Base
import ./Blocks.bend as B
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Ports.bend as Po
import ./PulvClock.bend as C
import ./PulvGate.bend as Ga
import ./PulvManyPair.bend as Pa
import ./PulvTri.bend as F
import ./PyraLine.bend as Li
import ./Rate.bend as R

# The compiled 7x1 for three pulverizers, for every order of neighbours.
# Written by explore/pulver/proof/pre.py from triMade.src.

def tile(b: G.Block, x: Nat, i: Maybe<&2, Nat>, r: Game.Rot, l: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, 0n, r, i, None{}, l}

# From the west: the node, a pulverizer, an unset sorter, a pulverizer, an unloader set
# to scrap, a pulverizer, a conveyor to the south.
def print() -> Up.Print:
  Up.Print{7n, 233n, G.Design{G.Layout{7n, 1n, [tile(G.Factory{Rs.pulverizer()}, 1n, None{}, Game.East{}, []), tile(G.Factory{Rs.pulverizer()}, 3n, None{}, Game.East{}, []), tile(G.Factory{Rs.pulverizer()}, 5n, None{}, Game.East{}, []),
    tile(G.Sorter{}, 2n, None{}, Game.East{}, []), tile(G.Unloader{}, 4n, Some{1n}, Game.East{}, []), tile(G.Conveyor{}, 6n, None{}, Game.South{}, []), tile(G.Node{}, 0n, None{}, Game.East{}, [Game.Link{3n, 0n}, Game.Link{5n, 0n}])]},
    [G.Inlet{2n, 0n, Game.North{}, 1n, R.Rate{9n, 1n}}], [Po.Outlet{2n, 0n, Game.South{}}, Po.Outlet{6n, 0n, Game.South{}}], [Game.Link{0n, 0n}]}}

def dawn(+west: Bool, +u: Nat, +v: Nat) -> G.State:
  G.State{F.cells(F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, Pa.Free{True{}}, B.Sides{False{}, False{}, False{}, False{}}, F.Lift{0, west, u, v}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, 0n), [0n, 1n, 2n, 4n, 5n, 7n, 8n, 9n, 10n, 11n], [0n], 0n, False{}, False{}}

def places() -> +List<G.Tile>:
  G.places_of(G.site(G.Design{G.Layout{7n, 1n, G.tiles_of(Up.base_of(print()))}, [G.Inlet{2n, 0n, Game.North{}, 1n, R.Rate{9n, 1n}}], [Po.Outlet{2n, 0n, Game.South{}}, Po.Outlet{6n, 0n, Game.South{}}], [Game.Link{0n, 0n}]}))

def track(+s: U32, +f: Maybe<&2, Nat>) -> G.Part:
  G.Track{s, False{}, Game.South{}, f, G.belt_facing(G.tile_at(places(), f), Game.South{})}

def lift_if(c: G.Cell, +ps: +List<B.Partner>) -> G.Cell:
  match c:
    case G.Lift{timer, last, old}:
      G.Lift{timer, last, ps}
    case o:
      o

def set_lift(cs: +List<G.Cell>, +ps: +List<B.Partner>) -> +List<G.Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, rest}:
      lift_if(c, ps) <> set_lift(rest, ps)

# The state with these partners of the unloader.
def lift_as(s: G.State, +ps: +List<B.Partner>) -> G.State:
  match s:
    case G.State{cells, order, levels, clock, warm, flag}:
      G.State{set_lift(cells, ps), order, levels, clock, warm, flag}

def dawn_with(+ps: +List<B.Partner>) -> G.State:
  lift_as(dawn(True{}, 0n, 0n), ps)

def live(+t: M.Timing, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +near: B.Four, +f5: Maybe<&2, Nat>, +f7: Maybe<&2, Nat>, +f8: Maybe<&2, Nat>, +f9: Maybe<&2, Nat>, +ps: +List<B.Partner>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[F.cook_part(t, F.near0(), c0), F.cook_part(t, F.near1(), c1), F.cook_part(t, F.near2(), c2), G.Gate{B.Sort{}, None{}, near}, G.Lifter{Some{1n}, 2n, F.grain(), F.unit(t), F.due(t)},
    track(18790482, f5), G.Fixed{}, track(43003360, f7), track(18790482, f8), track(18790482, f9), G.Sink{0n}, G.Sink{0n}], [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn_with(ps)}

def ready(+t: M.Timing, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +west: Bool, +u: Nat, +v: Nat, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{F.parts(t, 43003360, 18790482, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn(west, u, v)}

def begins(t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) -> {live(t, B.row_at(os, 0n), B.row_at(os, 1n), B.row_at(os, 2n), B.four(B.permute(B.row_at(os, 3n), [F.way(0n, Game.West{}), F.way(1n, Game.East{}), F.way(7n, Game.North{}), F.way(8n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 5n), [F.way(2n, Game.West{}), F.way(11n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 7n), [F.way(3n, Game.South{}), F.way(9n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(3n, Game.North{}), F.way(10n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(7n, Game.South{})])), Game.South{}), B.ranks(B.partners(B.permute(B.row_at(os, 4n), [F.way(1n, Game.West{}), F.way(2n, Game.East{})]), B.row_at(us, 4n))), n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def south5(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, F.way(2n, Game.West{}), F.way(11n, Game.South{}))), Game.South{}) == Some{11n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def south7(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, F.way(3n, Game.South{}), F.way(9n, Game.North{}))), Game.South{}) == Some{3n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def south8(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, F.way(3n, Game.North{}), F.way(10n, Game.South{}))), Game.South{}) == Some{10n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def south9(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, [F.way(7n, Game.South{})])), Game.South{}) == Some{7n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(7n, Game.South{})]), [F.way(7n, Game.South{})], Fo.permute_one(cs, F.way(7n, Game.South{}))) : {B.pick4(B.four(_), Game.South{}) == Some{7n} : Maybe<&2, Nat>}
  {==}

def ready_is(t: M.Timing, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, west: Bool, +u: Nat, +v: Nat, +n: Nat, +d: Nat) -> {ready(t, c0, c1, c2, west, u, v, n, d) == live(t, c0, c1, c2, B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}}, Some{11n}, Some{3n}, Some{10n}, Some{7n}, F.pals(west, u, v), n, d) : G.Live}:
  match t west:
    case M.Float{} True{}:
      {==}
    case M.Float{} False{}:
      {==}
    case M.Nominal{} True{}:
      {==}
    case M.Nominal{} False{}:
      {==}

def set_live(+t: M.Timing, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +near: B.Four, +f5: Maybe<&2, Nat>, +f7: Maybe<&2, Nat>, +f8: Maybe<&2, Nat>, +f9: Maybe<&2, Nat>, +ps: +List<B.Partner>, +qs: +List<B.Partner>, +n: Nat, +d: Nat, e0: {near == B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}} : B.Four}, e5: {f5 == Some{11n} : Maybe<&2, Nat>}, e7: {f7 == Some{3n} : Maybe<&2, Nat>}, e8: {f8 == Some{10n} : Maybe<&2, Nat>}, e9: {f9 == Some{7n} : Maybe<&2, Nat>}, e: {ps == qs : +List<B.Partner>}) ->
    {live(t, c0, c1, c2, B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}}, Some{11n}, Some{3n}, Some{10n}, Some{7n}, qs , n, d) == live(t, c0, c1, c2, near, f5, f7, f8, f9, ps, n, d) : G.Live}:
  %e0 : {live(t, c0, c1, c2, _, Some{11n}, Some{3n}, Some{10n}, Some{7n}, qs , n, d) == live(t, c0, c1, c2, near, f5, f7, f8, f9, ps, n, d) : G.Live}
  %e5 : {live(t, c0, c1, c2, near, _, Some{3n}, Some{10n}, Some{7n}, qs , n, d) == live(t, c0, c1, c2, near, f5, f7, f8, f9, ps, n, d) : G.Live}
  %e7 : {live(t, c0, c1, c2, near, f5, _, Some{10n}, Some{7n}, qs , n, d) == live(t, c0, c1, c2, near, f5, f7, f8, f9, ps, n, d) : G.Live}
  %e8 : {live(t, c0, c1, c2, near, f5, f7, _, Some{7n}, qs , n, d) == live(t, c0, c1, c2, near, f5, f7, f8, f9, ps, n, d) : G.Live}
  %e9 : {live(t, c0, c1, c2, near, f5, f7, f8, _, qs , n, d) == live(t, c0, c1, c2, near, f5, f7, f8, f9, ps, n, d) : G.Live}
  %e : {live(t, c0, c1, c2, near, f5, f7, f8, f9, _ , n, d) == live(t, c0, c1, c2, near, f5, f7, f8, f9, ps, n, d) : G.Live}
  {==}

# The unloader starts with its two pulverizers in one order or the other.
def Pals(+ps: +List<B.Partner>) -> Type:
  &west:Bool -> &u:Nat -> &v:Nat -> {ps == F.pals(west, u, v) : +List<B.Partner>}

def pals_two(o: Fo.Two, +us: +List<Nat>) -> Pals(B.ranks(B.partners(Fo.two(o, F.way(1n, Game.West{}), F.way(2n, Game.East{})), us))):
  match o:
    case Fo.T12{}:
      (True{}, (B.below([B.Partner{1n, Game.West{}, Po.head0(us)}, B.Partner{2n, Game.East{}, Po.head0(Po.tail0(us))}], Po.head0(us)), (B.below([B.Partner{1n, Game.West{}, Po.head0(us)}, B.Partner{2n, Game.East{}, Po.head0(Po.tail0(us))}], Po.head0(Po.tail0(us))), {==})))
    case Fo.T21{}:
      (False{}, (B.below([B.Partner{2n, Game.East{}, Po.head0(us)}, B.Partner{1n, Game.West{}, Po.head0(Po.tail0(us))}], Po.head0(us)), (B.below([B.Partner{2n, Game.East{}, Po.head0(us)}, B.Partner{1n, Game.West{}, Po.head0(Po.tail0(us))}], Po.head0(Po.tail0(us))), {==})))

def pals_of(+ws: +List<B.Way>, +us: +List<Nat>, h: &o:Fo.Two -> {ws == Fo.two(o, F.way(1n, Game.West{}), F.way(2n, Game.East{})) : +List<B.Way>}) -> Pals(B.ranks(B.partners(ws, us))):
  (+o, e) = h
  %Equal.sym(+List<B.Way>, ws, Fo.two(o, F.way(1n, Game.West{}), F.way(2n, Game.East{})), e) : Pals(B.ranks(B.partners(_, us)))
  pals_two(o, us)

def begins_at(+t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat, h: Pals(B.ranks(B.partners(B.permute(B.row_at(os, 4n), [F.way(1n, Game.West{}), F.way(2n, Game.East{})]), B.row_at(us, 4n))))) -> &west:Bool -> &u:Nat -> &v:Nat -> {ready(t, B.row_at(os, 0n), B.row_at(os, 1n), B.row_at(os, 2n), west, u, v, n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  (+west, h1) = h
  (+u, h2) = h1
  (+v, e) = h2
  (west, (u, (v, Equal.trans(G.Live, ready(t, B.row_at(os, 0n), B.row_at(os, 1n), B.row_at(os, 2n), west, u, v, n, d), live(t, B.row_at(os, 0n), B.row_at(os, 1n), B.row_at(os, 2n), B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}}, Some{11n}, Some{3n}, Some{10n}, Some{7n}, F.pals(west, u, v), n, d), Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}), ready_is(t, B.row_at(os, 0n), B.row_at(os, 1n), B.row_at(os, 2n), west, u, v, n, d),
    Equal.trans(G.Live, live(t, B.row_at(os, 0n), B.row_at(os, 1n), B.row_at(os, 2n), B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}}, Some{11n}, Some{3n}, Some{10n}, Some{7n}, F.pals(west, u, v), n, d), live(t, B.row_at(os, 0n), B.row_at(os, 1n), B.row_at(os, 2n), B.four(B.permute(B.row_at(os, 3n), [F.way(0n, Game.West{}), F.way(1n, Game.East{}), F.way(7n, Game.North{}), F.way(8n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 5n), [F.way(2n, Game.West{}), F.way(11n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 7n), [F.way(3n, Game.South{}), F.way(9n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(3n, Game.North{}), F.way(10n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(7n, Game.South{})])), Game.South{}), B.ranks(B.partners(B.permute(B.row_at(os, 4n), [F.way(1n, Game.West{}), F.way(2n, Game.East{})]), B.row_at(us, 4n))), n, d), Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}),
      set_live(t, B.row_at(os, 0n), B.row_at(os, 1n), B.row_at(os, 2n), B.four(B.permute(B.row_at(os, 3n), [F.way(0n, Game.West{}), F.way(1n, Game.East{}), F.way(7n, Game.North{}), F.way(8n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 5n), [F.way(2n, Game.West{}), F.way(11n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 7n), [F.way(3n, Game.South{}), F.way(9n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(3n, Game.North{}), F.way(10n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(7n, Game.South{})])), Game.South{}), B.ranks(B.partners(B.permute(B.row_at(os, 4n), [F.way(1n, Game.West{}), F.way(2n, Game.East{})]), B.row_at(us, 4n))), F.pals(west, u, v), n, d, Ga.gate_four(B.row_at(os, 3n), 0n, 1n, 7n, 8n),
        Fo.front_two(B.row_at(os, 5n), F.way(2n, Game.West{}), F.way(11n, Game.South{}), Game.South{}, Some{11n}, k => south5(k)),
        Fo.front_two(B.row_at(os, 7n), F.way(3n, Game.South{}), F.way(9n, Game.North{}), Game.South{}, Some{3n}, k => south7(k)),
        Fo.front_two(B.row_at(os, 8n), F.way(3n, Game.North{}), F.way(10n, Game.South{}), Game.South{}, Some{10n}, k => south8(k)), south9(B.row_at(os, 9n)), e),
      begins(t, os, us, n, d))))))

def begins_ready(+t: M.Timing, l: B.Luck, +n: Nat, +d: Nat) -> &c0:+List<Nat> -> &c1:+List<Nat> -> &c2:+List<Nat> -> &west:Bool -> &u:Nat -> &v:Nat -> {ready(t, c0, c1, c2, west, u, v, n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      (B.row_at(os, 0n), (B.row_at(os, 1n), (B.row_at(os, 2n), begins_at(t, os, us, n, d, pals_of(B.permute(B.row_at(os, 4n), [F.way(1n, Game.West{}), F.way(2n, Game.East{})]), B.row_at(us, 4n), Fo.permute_two(B.row_at(os, 4n), F.way(1n, Game.West{}), F.way(2n, Game.East{})))))))
