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

# The compiled 4x2 for four pulverizers, for every order of neighbours.
# Written by explore/pulver/many/proof/pre.py from ManyMade.src, after PulvMade of claude/bend2-pulver.

# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, i: Maybe<&2, Nat>, l: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, r, i, None{}, l}

# As tests/fixtures/banks/pulver/k4-4x2.json. y grows to the north.
#   P g i P     g: underflow gate, scrap comes in from the north
#   P s P n     i: inverted sorter set to sand, s: unset sorter: sand leaves here
def print() -> Up.Print:
  Up.Print{8n, 242n, G.Design{G.Layout{4n, 2n, [tile(G.Factory{Rs.pulverizer()}, 0n, 0n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 2n, 0n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 0n, 1n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 3n, 1n, Game.East{}, None{}, []), tile(G.Sorter{}, 1n, 0n, Game.East{}, None{}, []), tile(G.Node{}, 3n, 0n, Game.East{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 1n}]), tile(G.Underflow{}, 1n, 1n, Game.East{}, None{}, []), tile(G.Inverted{}, 2n, 1n, Game.East{}, Some{0n}, [])]}, [G.Inlet{1n, 1n, Game.North{}, 1n, R.Rate{12n, 1n}}], [Po.Outlet{1n, 0n, Game.South{}}, Po.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}}

def new() -> Fs.St:
  Fs.St{F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, Pa.Free{True{}}, Pa.Free{True{}}, B.Sides{False{}, False{}, False{}, False{}}, B.Sides{False{}, False{}, False{}, False{}}, B.Sides{False{}, False{}, False{}, False{}}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, 0n, 0n}

def order() -> +List<Nat>:
  [13n, 12n, 11n, 10n, 9n, 8n, 3n, 2n, 1n, 0n]

def dawn() -> G.State:
  Tk.state_of(new(), order(), 0n, 0n, False{})

def ready(+t: M.Timing, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{F.parts(t, 43003360, 18790482, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def places() -> +List<G.Tile>:
  G.places_of(G.site(G.Design{G.Layout{4n, 2n, [tile(G.Factory{Rs.pulverizer()}, 0n, 0n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 2n, 0n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 0n, 1n, Game.East{}, None{}, []), tile(G.Factory{Rs.pulverizer()}, 3n, 1n, Game.East{}, None{}, []), tile(G.Sorter{}, 1n, 0n, Game.East{}, None{}, []), tile(G.Node{}, 3n, 0n, Game.East{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 1n}]), tile(G.Underflow{}, 1n, 1n, Game.East{}, None{}, []), tile(G.Inverted{}, 2n, 1n, Game.East{}, Some{0n}, [])]}, [G.Inlet{1n, 1n, Game.North{}, 1n, R.Rate{12n, 1n}}], [Po.Outlet{1n, 0n, Game.South{}}, Po.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}))

def belt(+s: U32, +dir: Game.Rot, +f: Maybe<&2, Nat>) -> G.Part:
  G.Track{s, False{}, dir, f, G.belt_facing(G.tile_at(places(), f), dir)}

def oven(+t: M.Timing, +ws: +List<B.Way>) -> G.Part:
  G.Oven{True{}, True{}, C.gain(t), C.full(t), ws}

def live_at(+t: M.Timing, +w0: +List<B.Way>, +w1: +List<B.Way>, +w2: +List<B.Way>, +w3: +List<B.Way>, +n4: B.Four, +n6: B.Four, +n7: B.Four, +f8: Maybe<&2, Nat>, +f9: Maybe<&2, Nat>, +f10: Maybe<&2, Nat>, +vs: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[oven(t, w0), oven(t, w1), oven(t, w2), oven(t, w3), G.Gate{B.Sort{}, None{}, n4}, G.Fixed{}, G.Gate{B.Under{}, None{}, n6}, G.Gate{B.Invert{}, Some{0n}, n7},
    belt(43003360, Game.South{}, f8), belt(18790482, Game.South{}, f9), belt(18790482, Game.North{}, f10), belt(18790482, Game.South{}, vs), G.Sink{0n}, G.Sink{0n}], [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def live(+t: M.Timing, +os: +List<B.Row>, +n4: B.Four, +n6: B.Four, +n7: B.Four, +f8: Maybe<&2, Nat>, +f9: Maybe<&2, Nat>, +f10: Maybe<&2, Nat>, +vs: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  live_at(t, B.permute(B.row_at(os, 0n), [F.way(2n, Game.North{}), F.way(4n, Game.East{})]), B.permute(B.row_at(os, 1n), F.near1()), B.permute(B.row_at(os, 2n), [F.way(0n, Game.South{}), F.way(6n, Game.East{})]), B.permute(B.row_at(os, 3n), [F.way(5n, Game.South{}), F.way(7n, Game.West{})]), n4, n6, n7, f8, f9, f10, vs, n, d)

def begins(t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) -> {live(t, os, B.four(B.permute(B.row_at(os, 4n), [F.way(0n, Game.West{}), F.way(1n, Game.East{}), F.way(6n, Game.North{}), F.way(9n, Game.South{})])), B.four(B.permute(B.row_at(os, 6n), [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})])), B.four(B.permute(B.row_at(os, 7n), [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})])), B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(6n, Game.South{}), F.way(10n, Game.East{}), F.way(11n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(4n, Game.North{}), F.way(12n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 10n), [F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), n, d) == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# ---- Every order ----

def gate6_0(k: Fo.Three) -> {B.four(F.way(2n, Game.West{}) <> Fo.three(k, F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{}))) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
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

def gate6_0_first(+cs: +List<Nat>, p: &k:Fo.Three -> {B.permute(cs, [F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})]) == Fo.three(k, F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})) : +List<B.Way>}) -> {B.four(F.way(2n, Game.West{}) <> B.permute(cs, [F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})])) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})]), Fo.three(k, F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})), q) : {B.four(F.way(2n, Game.West{}) <> _) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}
  gate6_0(k)

def gate6_1(k: Fo.Three) -> {B.four(F.way(4n, Game.South{}) <> Fo.three(k, F.way(2n, Game.West{}), F.way(7n, Game.East{}), F.way(8n, Game.North{}))) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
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

def gate6_1_first(+cs: +List<Nat>, p: &k:Fo.Three -> {B.permute(cs, [F.way(2n, Game.West{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})]) == Fo.three(k, F.way(2n, Game.West{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})) : +List<B.Way>}) -> {B.four(F.way(4n, Game.South{}) <> B.permute(cs, [F.way(2n, Game.West{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})])) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(2n, Game.West{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})]), Fo.three(k, F.way(2n, Game.West{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})), q) : {B.four(F.way(4n, Game.South{}) <> _) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}
  gate6_1(k)

def gate6_2(k: Fo.Three) -> {B.four(F.way(7n, Game.East{}) <> Fo.three(k, F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(8n, Game.North{}))) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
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

def gate6_2_first(+cs: +List<Nat>, p: &k:Fo.Three -> {B.permute(cs, [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(8n, Game.North{})]) == Fo.three(k, F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(8n, Game.North{})) : +List<B.Way>}) -> {B.four(F.way(7n, Game.East{}) <> B.permute(cs, [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(8n, Game.North{})])) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(8n, Game.North{})]), Fo.three(k, F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(8n, Game.North{})), q) : {B.four(F.way(7n, Game.East{}) <> _) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}
  gate6_2(k)

def gate6_3(k: Fo.Three) -> {B.four(F.way(8n, Game.North{}) <> Fo.three(k, F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{}))) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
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

def gate6_3_first(+cs: +List<Nat>, p: &k:Fo.Three -> {B.permute(cs, [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{})]) == Fo.three(k, F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{})) : +List<B.Way>}) -> {B.four(F.way(8n, Game.North{}) <> B.permute(cs, [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{})])) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{})]), Fo.three(k, F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{})), q) : {B.four(F.way(8n, Game.North{}) <> _) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}
  gate6_3(k)

def gate6(cs: +List<Nat>) -> {B.four(B.permute(cs, [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})])) == B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}} : B.Four}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      gate6_0_first(r, Fo.permute_three(r, F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})))
    case Con{1n, +r}:
      gate6_1_first(r, Fo.permute_three(r, F.way(2n, Game.West{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})))
    case Con{2n, +r}:
      gate6_2_first(r, Fo.permute_three(r, F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(8n, Game.North{})))
    case Con{3n+j, +r}:
      gate6_3_first(r, Fo.permute_three(r, F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{})))

def gate7_0(k: Fo.Three) -> {B.four(F.way(1n, Game.South{}) <> Fo.three(k, F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{}))) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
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

def gate7_0_first(+cs: +List<Nat>, p: &k:Fo.Three -> {B.permute(cs, [F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})]) == Fo.three(k, F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})) : +List<B.Way>}) -> {B.four(F.way(1n, Game.South{}) <> B.permute(cs, [F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})])) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})]), Fo.three(k, F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})), q) : {B.four(F.way(1n, Game.South{}) <> _) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}
  gate7_0(k)

def gate7_1(k: Fo.Three) -> {B.four(F.way(3n, Game.East{}) <> Fo.three(k, F.way(1n, Game.South{}), F.way(6n, Game.West{}), F.way(10n, Game.North{}))) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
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

def gate7_1_first(+cs: +List<Nat>, p: &k:Fo.Three -> {B.permute(cs, [F.way(1n, Game.South{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})]) == Fo.three(k, F.way(1n, Game.South{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})) : +List<B.Way>}) -> {B.four(F.way(3n, Game.East{}) <> B.permute(cs, [F.way(1n, Game.South{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})])) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(1n, Game.South{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})]), Fo.three(k, F.way(1n, Game.South{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})), q) : {B.four(F.way(3n, Game.East{}) <> _) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}
  gate7_1(k)

def gate7_2(k: Fo.Three) -> {B.four(F.way(6n, Game.West{}) <> Fo.three(k, F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(10n, Game.North{}))) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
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

def gate7_2_first(+cs: +List<Nat>, p: &k:Fo.Three -> {B.permute(cs, [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(10n, Game.North{})]) == Fo.three(k, F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(10n, Game.North{})) : +List<B.Way>}) -> {B.four(F.way(6n, Game.West{}) <> B.permute(cs, [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(10n, Game.North{})])) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(10n, Game.North{})]), Fo.three(k, F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(10n, Game.North{})), q) : {B.four(F.way(6n, Game.West{}) <> _) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}
  gate7_2(k)

def gate7_3(k: Fo.Three) -> {B.four(F.way(10n, Game.North{}) <> Fo.three(k, F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{}))) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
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

def gate7_3_first(+cs: +List<Nat>, p: &k:Fo.Three -> {B.permute(cs, [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{})]) == Fo.three(k, F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{})) : +List<B.Way>}) -> {B.four(F.way(10n, Game.North{}) <> B.permute(cs, [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{})])) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{})]), Fo.three(k, F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{})), q) : {B.four(F.way(10n, Game.North{}) <> _) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}
  gate7_3(k)

def gate7(cs: +List<Nat>) -> {B.four(B.permute(cs, [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})])) == B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}} : B.Four}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      gate7_0_first(r, Fo.permute_three(r, F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})))
    case Con{1n, +r}:
      gate7_1_first(r, Fo.permute_three(r, F.way(1n, Game.South{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})))
    case Con{2n, +r}:
      gate7_2_first(r, Fo.permute_three(r, F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(10n, Game.North{})))
    case Con{3n+j, +r}:
      gate7_3_first(r, Fo.permute_three(r, F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{})))

def front8(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, F.way(6n, Game.South{}), F.way(10n, Game.East{}), F.way(11n, Game.North{}))), Game.South{}) == Some{6n} : Maybe<&2, Nat>}:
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

def front10(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{}))), Game.North{}) == Some{13n} : Maybe<&2, Nat>}:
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

def front9(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, F.way(4n, Game.North{}), F.way(12n, Game.South{}))), Game.South{}) == Some{12n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def front11(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, F.way(8n, Game.South{}), F.way(13n, Game.East{}))), Game.South{}) == Some{8n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

# Two neighbours the other way round: some other order gives the same.
def Turned(+x: B.Way, +y: B.Way, +ws: +List<B.Way>) -> Type:
  &c:+List<Nat> -> {ws == B.permute(c, [y, x]) : +List<B.Way>}

def turned_two(o: Fo.Two, +x: B.Way, +y: B.Way) -> Turned(x, y, Fo.two(o, x, y)):
  match o:
    case Fo.T12{}:
      ([1n], {==})
    case Fo.T21{}:
      ([0n], {==})

def turned_at(+cs: +List<Nat>, +x: B.Way, +y: B.Way, p: &o:Fo.Two -> {B.permute(cs, [x, y]) == Fo.two(o, x, y) : +List<B.Way>}) -> Turned(x, y, B.permute(cs, [x, y])):
  (o, e) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [x, y]), Fo.two(o, x, y), e) : Turned(x, y, _)
  turned_two(o, x, y)

def turned(+cs: +List<Nat>, +x: B.Way, +y: B.Way) -> Turned(x, y, B.permute(cs, [x, y])):
  turned_at(cs, x, y, Fo.permute_two(cs, x, y))

# The start of the print, whatever order the game lists the neighbours in: c0 to c3 are the orders for the pulverizers.
def Ready(+t: M.Timing, +n: Nat, +d: Nat, +x: G.Live) -> Type:
  &c0:+List<Nat> -> &c1:+List<Nat> -> &c2:+List<Nat> -> &c3:+List<Nat> -> {ready(t, c0, c1, c2, c3, n, d) == x : G.Live}

def settled(+t: M.Timing, +os: +List<B.Row>, +n: Nat, +d: Nat) -> {live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) == live(t, os, B.four(B.permute(B.row_at(os, 4n), [F.way(0n, Game.West{}), F.way(1n, Game.East{}), F.way(6n, Game.North{}), F.way(9n, Game.South{})])), B.four(B.permute(B.row_at(os, 6n), [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})])), B.four(B.permute(B.row_at(os, 7n), [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})])), B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(6n, Game.South{}), F.way(10n, Game.East{}), F.way(11n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(4n, Game.North{}), F.way(12n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 10n), [F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), n, d) : G.Live}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(os, 4n), [F.way(0n, Game.West{}), F.way(1n, Game.East{}), F.way(6n, Game.North{}), F.way(9n, Game.South{})])), B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, Ga.gate_four(B.row_at(os, 4n), 0n, 1n, 6n, 9n)) : {live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) == live(t, os, _, B.four(B.permute(B.row_at(os, 6n), [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})])), B.four(B.permute(B.row_at(os, 7n), [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})])), B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(6n, Game.South{}), F.way(10n, Game.East{}), F.way(11n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(4n, Game.North{}), F.way(12n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 10n), [F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), n, d) : G.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(os, 6n), [F.way(2n, Game.West{}), F.way(4n, Game.South{}), F.way(7n, Game.East{}), F.way(8n, Game.North{})])), B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, gate6(B.row_at(os, 6n))) : {live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) == live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, _, B.four(B.permute(B.row_at(os, 7n), [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})])), B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(6n, Game.South{}), F.way(10n, Game.East{}), F.way(11n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(4n, Game.North{}), F.way(12n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 10n), [F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), n, d) : G.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(os, 7n), [F.way(1n, Game.South{}), F.way(3n, Game.East{}), F.way(6n, Game.West{}), F.way(10n, Game.North{})])), B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, gate7(B.row_at(os, 7n))) : {live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) == live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, _, B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(6n, Game.South{}), F.way(10n, Game.East{}), F.way(11n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(4n, Game.North{}), F.way(12n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 10n), [F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), n, d) : G.Live}
  %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(os, 8n), [F.way(6n, Game.South{}), F.way(10n, Game.East{}), F.way(11n, Game.North{})])), Game.South{}), Some{6n}, Fo.front_three(B.row_at(os, 8n), F.way(6n, Game.South{}), F.way(10n, Game.East{}), F.way(11n, Game.North{}), Game.South{}, Some{6n}, k => front8(k))) : {live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) == live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, _, B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(4n, Game.North{}), F.way(12n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 10n), [F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), n, d) : G.Live}
  %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(os, 9n), [F.way(4n, Game.North{}), F.way(12n, Game.South{})])), Game.South{}), Some{12n}, Fo.front_two(B.row_at(os, 9n), F.way(4n, Game.North{}), F.way(12n, Game.South{}), Game.South{}, Some{12n}, k => front9(k))) : {live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) == live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, _, B.pick4(B.four(B.permute(B.row_at(os, 10n), [F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), n, d) : G.Live}
  %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(os, 10n), [F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{})])), Game.North{}), Some{13n}, Fo.front_three(B.row_at(os, 10n), F.way(7n, Game.South{}), F.way(8n, Game.West{}), F.way(13n, Game.North{}), Game.North{}, Some{13n}, k => front10(k))) : {live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) == live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, _, B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), n, d) : G.Live}
  %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(os, 11n), [F.way(8n, Game.South{}), F.way(13n, Game.East{})])), Game.South{}), Some{8n}, Fo.front_two(B.row_at(os, 11n), F.way(8n, Game.South{}), F.way(13n, Game.East{}), Game.South{}, Some{8n}, k => front11(k))) : {live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) == live(t, os, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, _, n, d) : G.Live}
  {==}

def ovens(+t: M.Timing, +os: +List<B.Row>, +n: Nat, +d: Nat, +r0: +List<B.Way>, +r2: +List<B.Way>, +r3: +List<B.Way>,
  o0: Turned(F.way(2n, Game.North{}), F.way(4n, Game.East{}), r0), o2: Turned(F.way(0n, Game.South{}), F.way(6n, Game.East{}), r2), o3: Turned(F.way(5n, Game.South{}), F.way(7n, Game.West{}), r3)) -> Ready(t, n, d, live_at(t, r0, B.permute(B.row_at(os, 1n), F.near1()), r2, r3, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d)):
  (+c0, e0) = o0
  (+c2, e2) = o2
  (+c3, e3) = o3
  (c0, (B.row_at(os, 1n), (c2, (c3, (%Equal.sym(+List<B.Way>, r0, B.permute(c0, F.near0()), e0) : {ready(t, c0, B.row_at(os, 1n), c2, c3, n, d) == live_at(t, _, B.permute(B.row_at(os, 1n), F.near1()), r2, r3, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) : G.Live}
    %Equal.sym(+List<B.Way>, r2, B.permute(c2, F.near2()), e2) : {ready(t, c0, B.row_at(os, 1n), c2, c3, n, d) == live_at(t, B.permute(c0, F.near0()), B.permute(B.row_at(os, 1n), F.near1()), _, r3, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) : G.Live}
    %Equal.sym(+List<B.Way>, r3, B.permute(c3, F.near3()), e3) : {ready(t, c0, B.row_at(os, 1n), c2, c3, n, d) == live_at(t, B.permute(c0, F.near0()), B.permute(B.row_at(os, 1n), F.near1()), B.permute(c2, F.near2()), _, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}, Some{6n}, Some{12n}, Some{13n}, Some{8n}, n, d) : G.Live}
    {==})))))

def begins_ready(+t: M.Timing, l: B.Luck, +n: Nat, +d: Nat) -> Ready(t, n, d, Up.begin(Rs.sand(), print(), [R.Rate{n, d}], t, l)):
  match l:
    case B.Luck{+os, +us}:
      %begins(t, os, us, n, d) : Ready(t, n, d, _)
      %settled(t, os, n, d) : Ready(t, n, d, _)
      ovens(t, os, n, d, B.permute(B.row_at(os, 0n), [F.way(2n, Game.North{}), F.way(4n, Game.East{})]), B.permute(B.row_at(os, 2n), [F.way(0n, Game.South{}), F.way(6n, Game.East{})]), B.permute(B.row_at(os, 3n), [F.way(5n, Game.South{}), F.way(7n, Game.West{})]), turned(B.row_at(os, 0n), F.way(2n, Game.North{}), F.way(4n, Game.East{})), turned(B.row_at(os, 2n), F.way(0n, Game.South{}), F.way(6n, Game.East{})), turned(B.row_at(os, 3n), F.way(5n, Game.South{}), F.way(7n, Game.West{})))
