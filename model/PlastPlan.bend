import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastBalance.bend as Bl
import ./PlastCash.bend as Ca
import ./PlastClock.bend as C
import ./PlastHeld.bend as H
import ./PlastOne.bend as P
import ./PlastPair.bend as Q
import ./PlastRow.bend as R
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./Timing.bend as T
import ./PlastDuo.bend as W
import ./PlastSeat.bend as V
import ./GenLaw.bend as GL
import ./GenLiquids.bend as Wl
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Wr
import ./PlastEver.bend as Ev
import ./Ports.bend as Po
import ./Rate.bend as Ra

# The compiled 4x3 for two plastanium compressors, for every order of neighbours. Written by
# explore/plast/proof/pre.py from plan.src. The orders of four neighbours are from PressMade2
# (claude/bend2-graphite).

# ---- Four neighbours in any order ----

type Four is Data:
  K1{h: Fo.Three}
  K2{h: Fo.Three}
  K3{h: Fo.Three}
  K4{h: Fo.Three}

def orders(k: Four, +x: B.Way, +y: B.Way, +z: B.Way, +w: B.Way) -> +List<B.Way>:
  match k:
    case K1{h}:
      x <> Fo.three(h, y, z, w)
    case K2{h}:
      y <> Fo.three(h, x, z, w)
    case K3{h}:
      z <> Fo.three(h, x, y, w)
    case K4{h}:
      w <> Fo.three(h, x, y, z)

def lift1(+r: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +w: B.Way, p: &k:Fo.Three -> {B.permute(r, [y, z, w]) == Fo.three(k, y, z, w) : +List<B.Way>}) -> &k:Four -> {x <> B.permute(r, [y, z, w]) == orders(k, x, y, z, w) : +List<B.Way>}:
  (+k, e) = p
  (K1{k}, (%Equal.sym(+List<B.Way>, B.permute(r, [y, z, w]), Fo.three(k, y, z, w), e) : {x <> _ == x <> Fo.three(k, y, z, w) : +List<B.Way>}
    {==}))

def lift2(+r: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +w: B.Way, p: &k:Fo.Three -> {B.permute(r, [x, z, w]) == Fo.three(k, x, z, w) : +List<B.Way>}) -> &k:Four -> {y <> B.permute(r, [x, z, w]) == orders(k, x, y, z, w) : +List<B.Way>}:
  (+k, e) = p
  (K2{k}, (%Equal.sym(+List<B.Way>, B.permute(r, [x, z, w]), Fo.three(k, x, z, w), e) : {y <> _ == y <> Fo.three(k, x, z, w) : +List<B.Way>}
    {==}))

def lift3(+r: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +w: B.Way, p: &k:Fo.Three -> {B.permute(r, [x, y, w]) == Fo.three(k, x, y, w) : +List<B.Way>}) -> &k:Four -> {z <> B.permute(r, [x, y, w]) == orders(k, x, y, z, w) : +List<B.Way>}:
  (+k, e) = p
  (K3{k}, (%Equal.sym(+List<B.Way>, B.permute(r, [x, y, w]), Fo.three(k, x, y, w), e) : {z <> _ == z <> Fo.three(k, x, y, w) : +List<B.Way>}
    {==}))

def lift4(+r: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +w: B.Way, p: &k:Fo.Three -> {B.permute(r, [x, y, z]) == Fo.three(k, x, y, z) : +List<B.Way>}) -> &k:Four -> {w <> B.permute(r, [x, y, z]) == orders(k, x, y, z, w) : +List<B.Way>}:
  (+k, e) = p
  (K4{k}, (%Equal.sym(+List<B.Way>, B.permute(r, [x, y, z]), Fo.three(k, x, y, z), e) : {w <> _ == w <> Fo.three(k, x, y, z) : +List<B.Way>}
    {==}))

def permute_four(cs: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +w: B.Way) -> &k:Four -> {B.permute(cs, [x, y, z, w]) == orders(k, x, y, z, w) : +List<B.Way>}:
  match cs:
    case Nil{}:
      (K1{Fo.H1{Fo.T12{}}}, {==})
    case Con{0n, +r}:
      lift1(r, x, y, z, w, Fo.permute_three(r, y, z, w))
    case Con{1n, +r}:
      lift2(r, x, y, z, w, Fo.permute_three(r, x, z, w))
    case Con{2n, +r}:
      lift3(r, x, y, z, w, Fo.permute_three(r, x, y, w))
    case Con{3n+c, +r}:
      lift4(r, x, y, z, w, Fo.permute_three(r, x, y, z))

def four_by(+cs: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +w: B.Way, +r: B.Four, all: @k:Four -> {B.four(orders(k, x, y, z, w)) == r : B.Four},
  p: &k:Four -> {B.permute(cs, [x, y, z, w]) == orders(k, x, y, z, w) : +List<B.Way>}) -> {B.four(B.permute(cs, [x, y, z, w])) == r : B.Four}:
  (k, e) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [x, y, z, w]), orders(k, x, y, z, w), e) : {B.four(_) == r : B.Four}
  all(k)

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def gate_sees(k: Four) -> {B.four(orders(k, way(0n, Game.West{}), way(1n, Game.North{}), way(3n, Game.East{}), way(5n, Game.South{}))) == Q.by_gate() : B.Four}:
  match k:
    case K1{Fo.H1{Fo.T12{}}}:
      {==}
    case K1{Fo.H1{Fo.T21{}}}:
      {==}
    case K1{Fo.H2{Fo.T12{}}}:
      {==}
    case K1{Fo.H2{Fo.T21{}}}:
      {==}
    case K1{Fo.H3{Fo.T12{}}}:
      {==}
    case K1{Fo.H3{Fo.T21{}}}:
      {==}
    case K2{Fo.H1{Fo.T12{}}}:
      {==}
    case K2{Fo.H1{Fo.T21{}}}:
      {==}
    case K2{Fo.H2{Fo.T12{}}}:
      {==}
    case K2{Fo.H2{Fo.T21{}}}:
      {==}
    case K2{Fo.H3{Fo.T12{}}}:
      {==}
    case K2{Fo.H3{Fo.T21{}}}:
      {==}
    case K3{Fo.H1{Fo.T12{}}}:
      {==}
    case K3{Fo.H1{Fo.T21{}}}:
      {==}
    case K3{Fo.H2{Fo.T12{}}}:
      {==}
    case K3{Fo.H2{Fo.T21{}}}:
      {==}
    case K3{Fo.H3{Fo.T12{}}}:
      {==}
    case K3{Fo.H3{Fo.T21{}}}:
      {==}
    case K4{Fo.H1{Fo.T12{}}}:
      {==}
    case K4{Fo.H1{Fo.T21{}}}:
      {==}
    case K4{Fo.H2{Fo.T12{}}}:
      {==}
    case K4{Fo.H2{Fo.T21{}}}:
      {==}
    case K4{Fo.H3{Fo.T12{}}}:
      {==}
    case K4{Fo.H3{Fo.T21{}}}:
      {==}

def sorter_sees(k: Fo.Three) -> {B.four(Fo.three(k, way(1n, Game.North{}), way(2n, Game.West{}), way(6n, Game.South{}))) == Q.by_sorter() : B.Four}:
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

def three_by(+cs: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +r: B.Four, all: @k:Fo.Three -> {B.four(Fo.three(k, x, y, z)) == r : B.Four},
  p: &k:Fo.Three -> {B.permute(cs, [x, y, z]) == Fo.three(k, x, y, z) : +List<B.Way>}) -> {B.four(B.permute(cs, [x, y, z])) == r : B.Four}:
  (k, e) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [x, y, z]), Fo.three(k, x, y, z), e) : {B.four(_) == r : B.Four}
  all(k)

# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, item: Maybe<&2, Nat>, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, r, item, None{}, links}

# One compressor below on the left, one above on the right. Below, between them, an underflow
# gate takes titanium in from the south and offers it to both; the plastanium of the lower one
# goes through it into the sorter on its right, set to titanium, which lets it out to the
# south, and so does the upper one's. Above on the left the power node, that touches the lower
# one and is linked to the upper one, and a liquid router with oil that touches both.
def wet() -> Wet.Print:
  Wet.Print{Up.Print{12n, 688n, G.Design{G.Layout{4n, 3n, [tile(G.Factory{Wr.plastanium_compressor()}, 0n, 0n, Game.East{}, None{}, []), tile(G.Factory{Wr.plastanium_compressor()}, 2n, 1n, Game.East{}, None{}, []),
      tile(G.Underflow{}, 2n, 0n, Game.East{}, None{}, []), tile(G.Sorter{}, 3n, 0n, Game.East{}, Some{0n}, []), tile(G.Node{}, 0n, 2n, Game.East{}, None{}, [Game.Link{2n, 1n}])]},
    [G.Inlet{2n, 0n, Game.South{}, 0n, Ra.Rate{4n, 0n}}], [Po.Outlet{3n, 0n, Game.South{}}], [Game.Link{0n, 2n}]}},
    [Wl.Laid{Wl.Hub{}, 1n, 2n, Game.South{}, None{}}], [Wl.Source{1n, 2n, Game.North{}, Ra.Rate{30n, 0n}}]}

# Without its pipes.
def print() -> Up.Print:
  Wet.dry_print(wet())

def places() -> +List<G.Tile>:
  [tile(G.Factory{Wr.plastanium_compressor()}, 4n, 4n, Game.East{}, None{}, []), tile(G.Factory{Wr.plastanium_compressor()}, 6n, 5n, Game.East{}, None{}, []), tile(G.Underflow{}, 6n, 4n, Game.East{}, None{}, []),
    tile(G.Sorter{}, 7n, 4n, Game.East{}, Some{0n}, []), tile(G.Node{}, 4n, 6n, Game.East{}, None{}, [Game.Link{6n, 5n}]), tile(G.Titanium{}, 6n, 3n, Game.North{}, None{}, []),
    tile(G.Conveyor{}, 7n, 3n, Game.South{}, None{}, []), tile(G.Conveyor{}, 6n, 2n, Game.North{}, None{}, []), tile(G.Void{}, 7n, 2n, Game.South{}, None{}, [])]

def track(+s: U32, +rot: Game.Rot, +f: Maybe<&2, Nat>) -> G.Part:
  G.Track{s, False{}, rot, f, G.belt_facing(G.tile_at(places(), f), rot)}

def first() -> W.St:
  W.St{0n, 0n, 0, 0n, 0n, 0n, 0, 0n, P.R0{}, M.one(), 0n, P.R0{}, M.one(), 0n, 0n, 0n}

def dawn() -> G.State:
  Ev.state(first(), [8n, 7n, 6n, 5n, 1n, 0n], 0n, 0n, False{})

# gg: the makers whose work is counted.
def live(+t: M.Timing, +gg: Nat, +w0: +List<B.Way>, +w1: +List<B.Way>, +fg: B.Four, +fs: B.Four, +f5: Maybe<&2, Nat>, +f6: Maybe<&2, Nat>, +f7: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[G.oven(t, Wr.plastanium_compressor(), True{}, w0), G.oven(t, Wr.plastanium_compressor(), True{}, w1), G.Gate{B.Under{}, None{}, fg}, G.Gate{B.Sort{}, Some{0n}, fs}, G.Fixed{},
    track(43003360, Game.North{}, f5), track(18790482, Game.South{}, f6), track(18790482, Game.North{}, f7), G.Sink{1n}], [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, dawn()}

def ready(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +gg: Nat, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{Q.parts(t, oa, ob, 43003360, 18790482, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, dawn()}

def begins(+t: M.Timing, +gg: Nat, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) -> {live(t, gg, B.permute(B.row_at(os, 0n), [way(1n, Game.East{}), way(2n, Game.East{}), way(4n, Game.North{})]), B.permute(B.row_at(os, 1n), [way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.South{})]), B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.North{}), way(3n, Game.East{}), way(5n, Game.South{})])), B.four(B.permute(B.row_at(os, 3n), [way(1n, Game.North{}), way(2n, Game.West{}), way(6n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(2n, Game.North{}), way(6n, Game.East{}), way(7n, Game.South{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 6n), [way(3n, Game.North{}), way(5n, Game.West{}), way(8n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 7n), [way(5n, Game.North{}), way(8n, Game.East{})])), Game.North{}), n, d) == G.aim(gg, Up.begin(Wr.plastanium(), print(), [Ra.Rate{n, d}], t, B.Luck{os, us})) : G.Live}:
  {==}

def front5(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(2n, Game.North{}), way(6n, Game.East{}), way(7n, Game.South{}))), Game.North{}) == Some{2n} : Maybe<&2, Nat>}:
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

def front6(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(3n, Game.North{}), way(5n, Game.West{}), way(8n, Game.South{}))), Game.South{}) == Some{8n} : Maybe<&2, Nat>}:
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

def front7(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(5n, Game.North{}), way(8n, Game.East{}))), Game.North{}) == Some{5n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def ready_is(t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +gg: Nat, +n: Nat, +d: Nat) -> {ready(t, oa, ob, gg, n, d) == live(t, gg, Fo.three(oa, way(1n, Game.East{}), way(2n, Game.East{}), way(4n, Game.North{})), Fo.three(ob, way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.South{})), Q.by_gate(), Q.by_sorter(), Some{2n}, Some{8n}, Some{5n}, n, d) : G.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def set_live(+t: M.Timing, +gg: Nat, +w0: +List<B.Way>, +v0: +List<B.Way>, +w1: +List<B.Way>, +v1: +List<B.Way>, +fg: B.Four, +fs: B.Four, +f5: Maybe<&2, Nat>, +f6: Maybe<&2, Nat>, +f7: Maybe<&2, Nat>, +n: Nat, +d: Nat,
  e0: {w0 == v0 : +List<B.Way>}, e1: {w1 == v1 : +List<B.Way>}, e2: {fg == Q.by_gate() : B.Four}, e3: {fs == Q.by_sorter() : B.Four}, e5: {f5 == Some{2n} : Maybe<&2, Nat>}, e6: {f6 == Some{8n} : Maybe<&2, Nat>}, e7: {f7 == Some{5n} : Maybe<&2, Nat>}) ->
    {live(t, gg, v0, v1, Q.by_gate(), Q.by_sorter(), Some{2n}, Some{8n}, Some{5n}, n, d) == live(t, gg, w0, w1, fg, fs, f5, f6, f7, n, d) : G.Live}:
  %e0 : {live(t, gg, _, v1, Q.by_gate(), Q.by_sorter(), Some{2n}, Some{8n}, Some{5n}, n, d) == live(t, gg, w0, w1, fg, fs, f5, f6, f7, n, d) : G.Live}
  %e1 : {live(t, gg, w0, _, Q.by_gate(), Q.by_sorter(), Some{2n}, Some{8n}, Some{5n}, n, d) == live(t, gg, w0, w1, fg, fs, f5, f6, f7, n, d) : G.Live}
  %e2 : {live(t, gg, w0, w1, _, Q.by_sorter(), Some{2n}, Some{8n}, Some{5n}, n, d) == live(t, gg, w0, w1, fg, fs, f5, f6, f7, n, d) : G.Live}
  %e3 : {live(t, gg, w0, w1, fg, _, Some{2n}, Some{8n}, Some{5n}, n, d) == live(t, gg, w0, w1, fg, fs, f5, f6, f7, n, d) : G.Live}
  %e5 : {live(t, gg, w0, w1, fg, fs, _, Some{8n}, Some{5n}, n, d) == live(t, gg, w0, w1, fg, fs, f5, f6, f7, n, d) : G.Live}
  %e6 : {live(t, gg, w0, w1, fg, fs, f5, _, Some{5n}, n, d) == live(t, gg, w0, w1, fg, fs, f5, f6, f7, n, d) : G.Live}
  %e7 : {live(t, gg, w0, w1, fg, fs, f5, f6, _, n, d) == live(t, gg, w0, w1, fg, fs, f5, f6, f7, n, d) : G.Live}
  {==}

def begins_at(+t: M.Timing, +gg: Nat, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat, p: &o:Fo.Three -> {B.permute(B.row_at(os, 0n), [way(1n, Game.East{}), way(2n, Game.East{}), way(4n, Game.North{})]) == Fo.three(o, way(1n, Game.East{}), way(2n, Game.East{}), way(4n, Game.North{})) : +List<B.Way>}, q: &o:Fo.Three -> {B.permute(B.row_at(os, 1n), [way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.South{})]) == Fo.three(o, way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.South{})) : +List<B.Way>}) -> &oa:Fo.Three -> &ob:Fo.Three -> {ready(t, oa, ob, gg, n, d) == G.aim(gg, Up.begin(Wr.plastanium(), print(), [Ra.Rate{n, d}], t, B.Luck{os, us})) : G.Live}:
  (+oa, e0) = p
  (+ob, e1) = q
  +v0 = {Fo.three(oa, way(1n, Game.East{}), way(2n, Game.East{}), way(4n, Game.North{})) : +List<B.Way>}
  +v1 = {Fo.three(ob, way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.South{})) : +List<B.Way>}
  (oa, (ob, Equal.trans(G.Live, ready(t, oa, ob, gg, n, d), live(t, gg, v0, v1, Q.by_gate(), Q.by_sorter(), Some{2n}, Some{8n}, Some{5n}, n, d), G.aim(gg, Up.begin(Wr.plastanium(), print(), [Ra.Rate{n, d}], t, B.Luck{os, us})), ready_is(t, oa, ob, gg, n, d),
    Equal.trans(G.Live, live(t, gg, v0, v1, Q.by_gate(), Q.by_sorter(), Some{2n}, Some{8n}, Some{5n}, n, d), live(t, gg, B.permute(B.row_at(os, 0n), [way(1n, Game.East{}), way(2n, Game.East{}), way(4n, Game.North{})]), B.permute(B.row_at(os, 1n), [way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.South{})]), B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.North{}), way(3n, Game.East{}), way(5n, Game.South{})])), B.four(B.permute(B.row_at(os, 3n), [way(1n, Game.North{}), way(2n, Game.West{}), way(6n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(2n, Game.North{}), way(6n, Game.East{}), way(7n, Game.South{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 6n), [way(3n, Game.North{}), way(5n, Game.West{}), way(8n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 7n), [way(5n, Game.North{}), way(8n, Game.East{})])), Game.North{}), n, d), G.aim(gg, Up.begin(Wr.plastanium(), print(), [Ra.Rate{n, d}], t, B.Luck{os, us})),
      set_live(t, gg, B.permute(B.row_at(os, 0n), [way(1n, Game.East{}), way(2n, Game.East{}), way(4n, Game.North{})]), v0, B.permute(B.row_at(os, 1n), [way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.South{})]), v1, B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.North{}), way(3n, Game.East{}), way(5n, Game.South{})])), B.four(B.permute(B.row_at(os, 3n), [way(1n, Game.North{}), way(2n, Game.West{}), way(6n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(2n, Game.North{}), way(6n, Game.East{}), way(7n, Game.South{})])), Game.North{}), B.pick4(B.four(B.permute(B.row_at(os, 6n), [way(3n, Game.North{}), way(5n, Game.West{}), way(8n, Game.South{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 7n), [way(5n, Game.North{}), way(8n, Game.East{})])), Game.North{}), n, d, e0, e1,
        four_by(B.row_at(os, 2n), way(0n, Game.West{}), way(1n, Game.North{}), way(3n, Game.East{}), way(5n, Game.South{}), Q.by_gate(), k => gate_sees(k), permute_four(B.row_at(os, 2n), way(0n, Game.West{}), way(1n, Game.North{}), way(3n, Game.East{}), way(5n, Game.South{}))),
        three_by(B.row_at(os, 3n), way(1n, Game.North{}), way(2n, Game.West{}), way(6n, Game.South{}), Q.by_sorter(), k => sorter_sees(k), Fo.permute_three(B.row_at(os, 3n), way(1n, Game.North{}), way(2n, Game.West{}), way(6n, Game.South{}))),
        Fo.front_three(B.row_at(os, 5n), way(2n, Game.North{}), way(6n, Game.East{}), way(7n, Game.South{}), Game.North{}, Some{2n}, k => front5(k)), Fo.front_three(B.row_at(os, 6n), way(3n, Game.North{}), way(5n, Game.West{}), way(8n, Game.South{}), Game.South{}, Some{8n}, k => front6(k)), Fo.front_two(B.row_at(os, 7n), way(5n, Game.North{}), way(8n, Game.East{}), Game.North{}, Some{5n}, k => front7(k))),
      begins(t, gg, os, us, n, d)))))

def begins_ready(+t: M.Timing, +gg: Nat, l: B.Luck, +n: Nat, +d: Nat) -> &oa:Fo.Three -> &ob:Fo.Three -> {ready(t, oa, ob, gg, n, d) == G.aim(gg, Up.begin(Wr.plastanium(), print(), [Ra.Rate{n, d}], t, l)) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      begins_at(t, gg, os, us, n, d, Fo.permute_three(B.row_at(os, 0n), way(1n, Game.East{}), way(2n, Game.East{}), way(4n, Game.North{})), Fo.permute_three(B.row_at(os, 1n), way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.South{})))

# Before anything is aimed at, no maker is counted.
def aimless(+t: M.Timing, l: B.Luck, +n: Nat, +d: Nat) -> {G.aim(0n, Up.begin(Wr.plastanium(), print(), [Ra.Rate{n, d}], t, l)) == Up.begin(Wr.plastanium(), print(), [Ra.Rate{n, d}], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      {==}
