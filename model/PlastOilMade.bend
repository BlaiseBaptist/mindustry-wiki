import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidOne.bend as Q0
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenGiftRecipes.bend as Rs
import ./GenLaw.bend as GL
import ./GenUp.bend as Up
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastOilAny.bend as An
import ./PlastOilBest.bend as Be
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as Z
import ./PlastOne.bend as P0
import ./Rate.bend as R
import ./Timing.bend as T

# The compiled 4x3 of plastanium with its own oil (PlastOilBest.four_three), for every order
# of neighbours. Written by explore/plastoil/join/pre.py from made.src.

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

# The neighbours of each block: 0 the compressor, 1 the belt with titanium, 2 the belt out, 3 the
# node, 4 the press, 5 the belt with pods, 6 and 7 the belts outside, 8 what takes the plastanium.
def near0() -> +List<B.Way>:
  [way(1n, Game.North{}), way(2n, Game.North{}), way(4n, Game.West{})]

def near1() -> +List<B.Way>:
  [way(0n, Game.South{}), way(2n, Game.East{}), way(3n, Game.West{}), way(6n, Game.North{})]

def near2() -> +List<B.Way>:
  [way(0n, Game.South{}), way(1n, Game.West{}), way(8n, Game.East{})]

def near4() -> +List<B.Way>:
  [way(0n, Game.East{}), way(3n, Game.North{}), way(5n, Game.North{})]

def near5() -> +List<B.Way>:
  [way(3n, Game.East{}), way(4n, Game.South{}), way(7n, Game.North{})]

def near6() -> +List<B.Way>:
  [way(1n, Game.South{})]

def near7() -> +List<B.Way>:
  [way(5n, Game.South{})]

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, r, None{}, None{}, links}

def places() -> +List<G.Tile>:
  [tile(G.Factory{K.press()}, 6n, 4n, Game.East{}, []), tile(G.Conveyor{}, 6n, 6n, Game.South{}, []), tile(G.Conveyor{}, 7n, 6n, Game.East{}, []),
    tile(G.Node{}, 5n, 6n, Game.East{}, [Game.Link{4n, 4n}, Game.Link{6n, 4n}]), tile(G.Factory{K.maker(Z.Oil{})}, 4n, 4n, Game.East{}, []), tile(G.Conveyor{}, 4n, 6n, Game.South{}, []),
    tile(G.Conveyor{}, 6n, 7n, Game.South{}, []), tile(G.Conveyor{}, 4n, 7n, Game.South{}, []), tile(G.Void{}, 8n, 6n, Game.East{}, [])]

def belt(rot: Game.Rot, +f: Maybe<&2, Nat>) -> G.Part:
  match rot:
    case Game.East{}:
      G.Track{18790482, False{}, Game.East{}, f, G.belt_facing(G.tile_at(places(), f), Game.East{})}
    case other:
      G.Track{18790482, False{}, Game.South{}, f, G.belt_facing(G.tile_at(places(), f), Game.South{})}

# The press runs on the game's floats when the compressor does.
def brew(t: M.Timing) -> Z.Brew:
  match t:
    case M.Nominal{}:
      Z.Even{}
    case M.Float{}:
      Z.Oil{}

def dawn(+z: Z.Brew) -> G.State:
  An.state(P0.St{0n, 0, 0n, P0.R0{}, M.one(), 0n, P0.O0{}, M.one(), 0n, 0n, 0n}, Q0.St{0n, 0, 0n, Q0.R0{}, M.one(), 0n, 0n}, z, [8n, 7n, 6n, 5n, 4n, 2n, 1n, 0n], 0n, 0n, 0n, False{})

# gg: the makers that are counted.
def live(+t: M.Timing, +gg: Nat, +ws: +List<B.Way>, +wz: +List<B.Way>, +f1: Maybe<&2, Nat>, +f2: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, +f6: Maybe<&2, Nat>, +f7: Maybe<&2, Nat>, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat) -> G.Live:
  G.Live{G.Plant{[G.oven(t, K.press(), True{}, ws), belt(Game.South{}, f1), belt(Game.East{}, f2), G.Fixed{}, G.oven(t, K.maker(Z.Oil{}), True{}, wz), belt(Game.South{}, f5), belt(Game.South{}, f6), belt(Game.South{}, f7), G.Sink{1n}],
    [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.per_tick(R.Rate{n, d})}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.per_tick(R.Rate{nz, dz})}], gg}, dawn(brew(t))}

def plant(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +wz: +List<B.Way>, +ra: R.Rate, +rb: R.Rate, +gg: Nat) -> G.Plant:
  G.Plant{K.parts(t, z, o, wz, 18790482, Some{1n}, True{}, Some{5n}, True{}), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gg}

def ready(+t: M.Timing, +o: Fo.Three, +wz: +List<B.Way>, +gg: Nat, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat) -> G.Live:
  G.Live{plant(t, brew(t), o, wz, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), dawn(brew(t))}

def begins(t: M.Timing, +gg: Nat, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat) ->
    {live(t, gg, B.permute(B.row_at(os, 0n), near0()), B.permute(B.row_at(os, 4n), near4()), B.pick4(B.four(B.permute(B.row_at(os, 1n), near1())), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 2n), near2())), Game.East{}), B.pick4(B.four(B.permute(B.row_at(os, 5n), near5())), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 6n), near6())), Game.South{}), B.pick4(B.four(B.permute(B.row_at(os, 7n), near7())), Game.South{}), n, d, nz, dz) == G.aim(gg, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], t, B.Luck{os, us})) : G.Live}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def front2_all(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(0n, Game.South{}), way(1n, Game.West{}), way(8n, Game.East{}))), Game.East{}) == Some{8n} : Maybe<&2, Nat>}:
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

def front2(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near2())), Game.East{}) == Some{8n} : Maybe<&2, Nat>}:
  Fo.front_three(cs, way(0n, Game.South{}), way(1n, Game.West{}), way(8n, Game.East{}), Game.East{}, Some{8n}, k => front2_all(k))

def front5_all(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(3n, Game.East{}), way(4n, Game.South{}), way(7n, Game.North{}))), Game.South{}) == Some{4n} : Maybe<&2, Nat>}:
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

def front5(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near5())), Game.South{}) == Some{4n} : Maybe<&2, Nat>}:
  Fo.front_three(cs, way(3n, Game.East{}), way(4n, Game.South{}), way(7n, Game.North{}), Game.South{}, Some{4n}, k => front5_all(k))

def front6(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near6())), Game.South{}) == Some{1n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, near6()), near6(), Fo.permute_one(cs, way(1n, Game.South{}))) : {B.pick4(B.four(_), Game.South{}) == Some{1n} : Maybe<&2, Nat>}
  {==}

def front7(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near7())), Game.South{}) == Some{5n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, near7()), near7(), Fo.permute_one(cs, way(5n, Game.South{}))) : {B.pick4(B.four(_), Game.South{}) == Some{5n} : Maybe<&2, Nat>}
  {==}

def front1_0(k: Fo.Three) -> {B.pick4(B.four(way(0n, Game.South{}) <> Fo.three(k, way(2n, Game.East{}), way(3n, Game.West{}), way(6n, Game.North{}))), Game.South{}) == Some{0n} : Maybe<&2, Nat>}:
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

def front1_1(k: Fo.Three) -> {B.pick4(B.four(way(2n, Game.East{}) <> Fo.three(k, way(0n, Game.South{}), way(3n, Game.West{}), way(6n, Game.North{}))), Game.South{}) == Some{0n} : Maybe<&2, Nat>}:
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

def front1_2(k: Fo.Three) -> {B.pick4(B.four(way(3n, Game.West{}) <> Fo.three(k, way(0n, Game.South{}), way(2n, Game.East{}), way(6n, Game.North{}))), Game.South{}) == Some{0n} : Maybe<&2, Nat>}:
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

def front1_3(k: Fo.Three) -> {B.pick4(B.four(way(6n, Game.North{}) <> Fo.three(k, way(0n, Game.South{}), way(2n, Game.East{}), way(3n, Game.West{}))), Game.South{}) == Some{0n} : Maybe<&2, Nat>}:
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

def front1_at(+h: B.Way, +ws: +List<B.Way>, +x: B.Way, +y: B.Way, +z: B.Way, all: @k:Fo.Three -> {B.pick4(B.four(h <> Fo.three(k, x, y, z)), Game.South{}) == Some{0n} : Maybe<&2, Nat>},
  p: &k:Fo.Three -> {ws == Fo.three(k, x, y, z) : +List<B.Way>}) -> {B.pick4(B.four(h <> ws), Game.South{}) == Some{0n} : Maybe<&2, Nat>}:
  (k, e) = p
  %Equal.sym(+List<B.Way>, ws, Fo.three(k, x, y, z), e) : {B.pick4(B.four(h <> _), Game.South{}) == Some{0n} : Maybe<&2, Nat>}
  all(k)

def front1(cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, near1())), Game.South{}) == Some{0n} : Maybe<&2, Nat>}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      front1_at(way(0n, Game.South{}), B.permute(r, [way(2n, Game.East{}), way(3n, Game.West{}), way(6n, Game.North{})]), way(2n, Game.East{}), way(3n, Game.West{}), way(6n, Game.North{}), k => front1_0(k), Fo.permute_three(r, way(2n, Game.East{}), way(3n, Game.West{}), way(6n, Game.North{})))
    case Con{1n, +r}:
      front1_at(way(2n, Game.East{}), B.permute(r, [way(0n, Game.South{}), way(3n, Game.West{}), way(6n, Game.North{})]), way(0n, Game.South{}), way(3n, Game.West{}), way(6n, Game.North{}), k => front1_1(k), Fo.permute_three(r, way(0n, Game.South{}), way(3n, Game.West{}), way(6n, Game.North{})))
    case Con{2n, +r}:
      front1_at(way(3n, Game.West{}), B.permute(r, [way(0n, Game.South{}), way(2n, Game.East{}), way(6n, Game.North{})]), way(0n, Game.South{}), way(2n, Game.East{}), way(6n, Game.North{}), k => front1_2(k), Fo.permute_three(r, way(0n, Game.South{}), way(2n, Game.East{}), way(6n, Game.North{})))
    case Con{3n+c, +r}:
      front1_at(way(6n, Game.North{}), B.permute(r, [way(0n, Game.South{}), way(2n, Game.East{}), way(3n, Game.West{})]), way(0n, Game.South{}), way(2n, Game.East{}), way(3n, Game.West{}), k => front1_3(k), Fo.permute_three(r, way(0n, Game.South{}), way(2n, Game.East{}), way(3n, Game.West{})))

def ready_is(t: M.Timing, +o: Fo.Three, +wz: +List<B.Way>, +gg: Nat, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat) -> {ready(t, o, wz, gg, n, d, nz, dz) == live(t, gg, K.sides(o), wz, Some{0n}, Some{8n}, Some{4n}, Some{1n}, Some{5n}, n, d, nz, dz) : G.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def set_live(+t: M.Timing, +gg: Nat, +ws: +List<B.Way>, +vs: +List<B.Way>, +wz: +List<B.Way>, +f1: Maybe<&2, Nat>, +f2: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, +f6: Maybe<&2, Nat>, +f7: Maybe<&2, Nat>, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, e0: {ws == vs : +List<B.Way>}, e1: {f1 == Some{0n} : Maybe<&2, Nat>}, e2: {f2 == Some{8n} : Maybe<&2, Nat>}, e5: {f5 == Some{4n} : Maybe<&2, Nat>}, e6: {f6 == Some{1n} : Maybe<&2, Nat>}, e7: {f7 == Some{5n} : Maybe<&2, Nat>}) ->
    {live(t, gg, vs, wz, Some{0n}, Some{8n}, Some{4n}, Some{1n}, Some{5n}, n, d, nz, dz) == live(t, gg, ws, wz, f1, f2, f5, f6, f7, n, d, nz, dz) : G.Live}:
  %e0 : {live(t, gg, _, wz, Some{0n}, Some{8n}, Some{4n}, Some{1n}, Some{5n}, n, d, nz, dz) == live(t, gg, ws, wz, f1, f2, f5, f6, f7, n, d, nz, dz) : G.Live}
  %e1 : {live(t, gg, ws, wz, _, Some{8n}, Some{4n}, Some{1n}, Some{5n}, n, d, nz, dz) == live(t, gg, ws, wz, f1, f2, f5, f6, f7, n, d, nz, dz) : G.Live}
  %e2 : {live(t, gg, ws, wz, f1, _, Some{4n}, Some{1n}, Some{5n}, n, d, nz, dz) == live(t, gg, ws, wz, f1, f2, f5, f6, f7, n, d, nz, dz) : G.Live}
  %e5 : {live(t, gg, ws, wz, f1, f2, _, Some{1n}, Some{5n}, n, d, nz, dz) == live(t, gg, ws, wz, f1, f2, f5, f6, f7, n, d, nz, dz) : G.Live}
  %e6 : {live(t, gg, ws, wz, f1, f2, f5, _, Some{5n}, n, d, nz, dz) == live(t, gg, ws, wz, f1, f2, f5, f6, f7, n, d, nz, dz) : G.Live}
  %e7 : {live(t, gg, ws, wz, f1, f2, f5, f6, _, n, d, nz, dz) == live(t, gg, ws, wz, f1, f2, f5, f6, f7, n, d, nz, dz) : G.Live}
  {==}

def begins_at(+t: M.Timing, +gg: Nat, +os: +List<B.Row>, +us: +List<B.Row>, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, p: &o:Fo.Three -> {B.permute(B.row_at(os, 0n), near0()) == K.sides(o) : +List<B.Way>}) -> &o:Fo.Three -> &wz:+List<B.Way> -> {ready(t, o, wz, gg, n, d, nz, dz) == G.aim(gg, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], t, B.Luck{os, us})) : G.Live}:
  (+o, e) = p
  +ws = {B.permute(B.row_at(os, 0n), near0()) : +List<B.Way>}
  +wz = {B.permute(B.row_at(os, 4n), near4()) : +List<B.Way>}
  +f1 = {B.pick4(B.four(B.permute(B.row_at(os, 1n), near1())), Game.South{}) : Maybe<&2, Nat>}
  +f2 = {B.pick4(B.four(B.permute(B.row_at(os, 2n), near2())), Game.East{}) : Maybe<&2, Nat>}
  +f5 = {B.pick4(B.four(B.permute(B.row_at(os, 5n), near5())), Game.South{}) : Maybe<&2, Nat>}
  +f6 = {B.pick4(B.four(B.permute(B.row_at(os, 6n), near6())), Game.South{}) : Maybe<&2, Nat>}
  +f7 = {B.pick4(B.four(B.permute(B.row_at(os, 7n), near7())), Game.South{}) : Maybe<&2, Nat>}
  (o, (wz, Equal.trans(G.Live, ready(t, o, wz, gg, n, d, nz, dz), live(t, gg, K.sides(o), wz, Some{0n}, Some{8n}, Some{4n}, Some{1n}, Some{5n}, n, d, nz, dz), G.aim(gg, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], t, B.Luck{os, us})), ready_is(t, o, wz, gg, n, d, nz, dz),
    Equal.trans(G.Live, live(t, gg, K.sides(o), wz, Some{0n}, Some{8n}, Some{4n}, Some{1n}, Some{5n}, n, d, nz, dz), live(t, gg, ws, wz, f1, f2, f5, f6, f7, n, d, nz, dz), G.aim(gg, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], t, B.Luck{os, us})),
      set_live(t, gg, ws, K.sides(o), wz, f1, f2, f5, f6, f7, n, d, nz, dz, e, front1(B.row_at(os, 1n)), front2(B.row_at(os, 2n)), front5(B.row_at(os, 5n)), front6(B.row_at(os, 6n)), front7(B.row_at(os, 7n))),
      begins(t, gg, os, us, n, d, nz, dz)))))

# Every start of the print is one of the plants of PlastOilAny.
def begins_ready(+t: M.Timing, +gg: Nat, l: B.Luck, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat) -> &o:Fo.Three -> &wz:+List<B.Way> -> {ready(t, o, wz, gg, n, d, nz, dz) == G.aim(gg, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], t, l)) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      begins_at(t, gg, os, us, n, d, nz, dz, Fo.permute_three(B.row_at(os, 0n), way(1n, Game.North{}), way(2n, Game.North{}), way(4n, Game.West{})))

# Before anything is aimed at, no maker is counted.
def aimless(+t: M.Timing, l: B.Luck, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat) -> {G.aim(0n, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], t, l)) == Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      {==}
