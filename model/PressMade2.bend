import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressExit.bend as E
import ./PressOne.bend as P
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PressSplit.bend as X
import ./PressSums.bend as S
import ./Timing.bend as T
import ./PressPair.bend as Q
import ./PressSide.bend as Sd
import ./PressTwin.bend as W
import ./FourRuns.bend as Fo
import ./GenLaw.bend as GL
import ./GenUp.bend as Up
import ./Ports.bend as Po
import ./PressAny2.bend as An
import ./Rate.bend as R

# The compiled 5x2 for two graphite presses, for every order of neighbours. Written by
# explore/graphite/proof/made2.py and pre.py.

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

def sorter_sees(k: Four) -> {B.four(orders(k, way(0n, Game.West{}), way(1n, Game.East{}), way(3n, Game.South{}), way(4n, Game.North{}))) == Q.around() : B.Four}:
  match k:
    case K1{h}:
      match h:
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
    case K2{h}:
      match h:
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
    case K3{h}:
      match h:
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
    case K4{h}:
      match h:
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

def under() -> B.Four:
  B.Four{Some{1n}, Some{2n}, Some{0n}, Some{6n}}

def belt_sees(k: Four) -> {B.four(orders(k, way(0n, Game.West{}), way(1n, Game.East{}), way(2n, Game.North{}), way(6n, Game.South{}))) == under() : B.Four}:
  match k:
    case K1{h}:
      match h:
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
    case K2{h}:
      match h:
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
    case K3{h}:
      match h:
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
    case K4{h}:
      match h:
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

# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, item: Maybe<&2, Nat>) -> G.Tile:
  G.Tile{b, x, y, r, item, None{}, []}

# A press on each side. Between them, above, a sorter set to graphite that shares
# out the coal from the north; below it the belt that takes graphite out to the south.
def print() -> Up.Print:
  Up.Print{10n, 215n, G.Design{G.Layout{5n, 2n, [tile(G.Factory{Rs.graphite_press()}, 0n, 0n, Game.East{}, None{}), tile(G.Factory{Rs.graphite_press()}, 3n, 0n, Game.East{}, None{}),
    tile(G.Sorter{}, 2n, 1n, Game.East{}, Some{0n}), tile(G.Conveyor{}, 2n, 0n, Game.South{}, None{})]},
    [G.Inlet{2n, 1n, Game.North{}, 1n, R.Rate{8n, 2n}}], [Po.Outlet{2n, 0n, Game.South{}}], []}}

def places() -> +List<G.Tile>:
  [tile(G.Factory{Rs.graphite_press()}, 4n, 4n, Game.East{}, None{}), tile(G.Factory{Rs.graphite_press()}, 7n, 4n, Game.East{}, None{}), tile(G.Sorter{}, 6n, 5n, Game.East{}, Some{0n}), tile(G.Conveyor{}, 6n, 4n, Game.South{}, None{}),
    tile(G.Titanium{}, 6n, 6n, Game.South{}, None{}), tile(G.Conveyor{}, 6n, 7n, Game.South{}, None{}), tile(G.Void{}, 6n, 3n, Game.South{}, None{})]

def track(+s: U32, +f: Maybe<&2, Nat>) -> G.Part:
  G.Track{s, False{}, Game.South{}, f, G.belt_facing(G.tile_at(places(), f), Game.South{})}

def first() -> W.St:
  W.St{0n, 0n, 0, 0n, 0n, 0n, 0, 0n, False{}, P.R0{}, M.one(), 0n, P.R0{}, M.one(), 0n, 0n, 0n}

def dawn() -> G.State:
  An.state(first(), [6n, 5n, 4n, 3n, 1n, 0n], 0n, 0n, False{})

def live(+t: M.Timing, +w0: +List<B.Way>, +w1: +List<B.Way>, +fo: B.Four, +fb: B.Four, +f4: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{[G.oven(t, Rs.graphite_press(), False{}, w0), G.oven(t, Rs.graphite_press(), False{}, w1), G.Gate{B.Sort{}, Some{0n}, fo}, track(18790482, B.pick4(fb, Game.South{})), track(43003360, f4), track(18790482, f5), G.Sink{0n}],
    [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def ready(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +n: Nat, +d: Nat) -> G.Live:
  G.Live{G.Plant{Q.parts(t, oa, ob, 18790482, 43003360, Some{4n}, True{}), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()}

def begins(+t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat) -> {live(t, B.permute(B.row_at(os, 0n), [way(2n, Game.East{}), way(3n, Game.East{})]), B.permute(B.row_at(os, 1n), [way(2n, Game.West{}), way(3n, Game.West{})]), B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.East{}), way(3n, Game.South{}), way(4n, Game.North{})])), B.four(B.permute(B.row_at(os, 3n), [way(0n, Game.West{}), way(1n, Game.East{}), way(2n, Game.North{}), way(6n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(2n, Game.South{}), way(5n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(4n, Game.South{})])), Game.South{}), n, d) == Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  {==}

def front4(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(2n, Game.South{}), way(5n, Game.North{}))), Game.South{}) == Some{2n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def front5(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, [way(4n, Game.South{})])), Game.South{}) == Some{4n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, [way(4n, Game.South{})]), [way(4n, Game.South{})], Fo.permute_one(cs, way(4n, Game.South{}))) : {B.pick4(B.four(_), Game.South{}) == Some{4n} : Maybe<&2, Nat>}
  {==}

def order(o: Fo.Two) -> P.Order2:
  match o:
    case Fo.T12{}:
      P.T12{}
    case Fo.T21{}:
      P.T21{}

def ready_is(t: M.Timing, oa: Fo.Two, ob: Fo.Two, +n: Nat, +d: Nat) -> {ready(t, order(oa), order(ob), n, d) == live(t, Fo.two(oa, way(2n, Game.East{}), way(3n, Game.East{})), Fo.two(ob, way(2n, Game.West{}), way(3n, Game.West{})), Q.around(), under(), Some{2n}, Some{4n}, n, d) : G.Live}:
  match t oa ob:
    case M.Float{} Fo.T12{} Fo.T12{}:
      {==}
    case M.Float{} Fo.T12{} Fo.T21{}:
      {==}
    case M.Float{} Fo.T21{} Fo.T12{}:
      {==}
    case M.Float{} Fo.T21{} Fo.T21{}:
      {==}
    case M.Nominal{} Fo.T12{} Fo.T12{}:
      {==}
    case M.Nominal{} Fo.T12{} Fo.T21{}:
      {==}
    case M.Nominal{} Fo.T21{} Fo.T12{}:
      {==}
    case M.Nominal{} Fo.T21{} Fo.T21{}:
      {==}

def set_live(+t: M.Timing, +w0: +List<B.Way>, +v0: +List<B.Way>, +w1: +List<B.Way>, +v1: +List<B.Way>, +fo: B.Four, +fb: B.Four, +f4: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, +n: Nat, +d: Nat,
  e0: {w0 == v0 : +List<B.Way>}, e1: {w1 == v1 : +List<B.Way>}, e2: {fo == Q.around() : B.Four}, e3: {fb == under() : B.Four}, e4: {f4 == Some{2n} : Maybe<&2, Nat>}, e5: {f5 == Some{4n} : Maybe<&2, Nat>}) ->
    {live(t, v0, v1, Q.around(), under(), Some{2n}, Some{4n}, n, d) == live(t, w0, w1, fo, fb, f4, f5, n, d) : G.Live}:
  %e0 : {live(t, _, v1, Q.around(), under(), Some{2n}, Some{4n}, n, d) == live(t, w0, w1, fo, fb, f4, f5, n, d) : G.Live}
  %e1 : {live(t, w0, _, Q.around(), under(), Some{2n}, Some{4n}, n, d) == live(t, w0, w1, fo, fb, f4, f5, n, d) : G.Live}
  %e2 : {live(t, w0, w1, _, under(), Some{2n}, Some{4n}, n, d) == live(t, w0, w1, fo, fb, f4, f5, n, d) : G.Live}
  %e3 : {live(t, w0, w1, fo, _, Some{2n}, Some{4n}, n, d) == live(t, w0, w1, fo, fb, f4, f5, n, d) : G.Live}
  %e4 : {live(t, w0, w1, fo, fb, _, Some{4n}, n, d) == live(t, w0, w1, fo, fb, f4, f5, n, d) : G.Live}
  %e5 : {live(t, w0, w1, fo, fb, f4, _, n, d) == live(t, w0, w1, fo, fb, f4, f5, n, d) : G.Live}
  {==}

def begins_at(+t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat, p: &o:Fo.Two -> {B.permute(B.row_at(os, 0n), [way(2n, Game.East{}), way(3n, Game.East{})]) == Fo.two(o, way(2n, Game.East{}), way(3n, Game.East{})) : +List<B.Way>}, q: &o:Fo.Two -> {B.permute(B.row_at(os, 1n), [way(2n, Game.West{}), way(3n, Game.West{})]) == Fo.two(o, way(2n, Game.West{}), way(3n, Game.West{})) : +List<B.Way>}) -> &oa:P.Order2 -> &ob:P.Order2 -> {ready(t, oa, ob, n, d) == Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us}) : G.Live}:
  (+oa, e0) = p
  (+ob, e1) = q
  +v0 = {Fo.two(oa, way(2n, Game.East{}), way(3n, Game.East{})) : +List<B.Way>}
  +v1 = {Fo.two(ob, way(2n, Game.West{}), way(3n, Game.West{})) : +List<B.Way>}
  (order(oa), (order(ob), Equal.trans(G.Live, ready(t, order(oa), order(ob), n, d), live(t, v0, v1, Q.around(), under(), Some{2n}, Some{4n}, n, d), Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us}), ready_is(t, oa, ob, n, d),
    Equal.trans(G.Live, live(t, v0, v1, Q.around(), under(), Some{2n}, Some{4n}, n, d), live(t, B.permute(B.row_at(os, 0n), [way(2n, Game.East{}), way(3n, Game.East{})]), B.permute(B.row_at(os, 1n), [way(2n, Game.West{}), way(3n, Game.West{})]), B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.East{}), way(3n, Game.South{}), way(4n, Game.North{})])), B.four(B.permute(B.row_at(os, 3n), [way(0n, Game.West{}), way(1n, Game.East{}), way(2n, Game.North{}), way(6n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(2n, Game.South{}), way(5n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(4n, Game.South{})])), Game.South{}), n, d), Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us}),
      set_live(t, B.permute(B.row_at(os, 0n), [way(2n, Game.East{}), way(3n, Game.East{})]), v0, B.permute(B.row_at(os, 1n), [way(2n, Game.West{}), way(3n, Game.West{})]), v1, B.four(B.permute(B.row_at(os, 2n), [way(0n, Game.West{}), way(1n, Game.East{}), way(3n, Game.South{}), way(4n, Game.North{})])), B.four(B.permute(B.row_at(os, 3n), [way(0n, Game.West{}), way(1n, Game.East{}), way(2n, Game.North{}), way(6n, Game.South{})])), B.pick4(B.four(B.permute(B.row_at(os, 4n), [way(2n, Game.South{}), way(5n, Game.North{})])), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 5n), [way(4n, Game.South{})])), Game.South{}), n, d, e0, e1,
        four_by(B.row_at(os, 2n), way(0n, Game.West{}), way(1n, Game.East{}), way(3n, Game.South{}), way(4n, Game.North{}), Q.around(), k => sorter_sees(k), permute_four(B.row_at(os, 2n), way(0n, Game.West{}), way(1n, Game.East{}), way(3n, Game.South{}), way(4n, Game.North{}))),
        four_by(B.row_at(os, 3n), way(0n, Game.West{}), way(1n, Game.East{}), way(2n, Game.North{}), way(6n, Game.South{}), under(), k => belt_sees(k), permute_four(B.row_at(os, 3n), way(0n, Game.West{}), way(1n, Game.East{}), way(2n, Game.North{}), way(6n, Game.South{}))),
        Fo.front_two(B.row_at(os, 4n), way(2n, Game.South{}), way(5n, Game.North{}), Game.South{}, Some{2n}, k => front4(k)), front5(B.row_at(os, 5n))),
      begins(t, os, us, n, d)))))

def begins_ready(+t: M.Timing, l: B.Luck, +n: Nat, +d: Nat) -> &oa:P.Order2 -> &ob:P.Order2 -> {ready(t, oa, ob, n, d) == Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      begins_at(t, os, us, n, d, Fo.permute_two(B.row_at(os, 0n), way(2n, Game.East{}), way(3n, Game.East{})), Fo.permute_two(B.row_at(os, 1n), way(2n, Game.West{}), way(3n, Game.West{})))
