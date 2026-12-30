import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./KilnClock.bend as K
import ./Rate.bend as R
import ./Timing.bend as T

# The 4x2 print for one kiln (metaglass from lead and sand) on the tick model of
# GenBlocks.bend, for every neighbour order (Luck), every supply and both
# timings: the model is a short machine whose state is a few numbers. Written by
# explore/metaglass/gen/gen.py after the pattern of FourRuns.bend, from which
# everything that doesn't depend on the maker is taken.
#
#     C K K N      C  conveyor pointing east: the sand inlet, fed from the west
#     C K K C      C  conveyor pointing east: the lead inlet; the right C: outlet
#
# Site indices: 0 kiln, 1 lead belt, 2 sand belt, 3 outlet belt, 4 node,
# 5 and 6 the belts the supply stands on, 7 the sink behind the outlet.
# Items: 0 lead, 1 metaglass, 2 sand.

# ---- Neighbour orders ----

def permute_nil(cs: +List<Nat>) -> {B.permute(cs, []) == [] : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{c, r}:
      permute_nil(r)

def permute_one(cs: +List<Nat>, +x: B.Way) -> {B.permute(cs, [x]) == [x] : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, []), [], permute_nil(r)) : {x <> _ == [x] : +List<B.Way>}
      {==}

type Two is Data:
  T12{}
  T21{}

def two(o: Two, x: B.Way, y: B.Way) -> +List<B.Way>:
  match o:
    case T12{}:
      [x, y]
    case T21{}:
      [y, x]

def permute_two(cs: +List<Nat>, +x: B.Way, +y: B.Way) -> &o:Two -> {B.permute(cs, [x, y]) == two(o, x, y) : +List<B.Way>}:
  match cs:
    case Nil{}:
      (T12{}, {==})
    case Con{0n, +r}:
      (T12{}, (%Equal.sym(+List<B.Way>, B.permute(r, [y]), [y], permute_one(r, y)) : {x <> _ == [x, y] : +List<B.Way>}
        {==}))
    case Con{1n+c, +r}:
      (T21{}, (%Equal.sym(+List<B.Way>, B.permute(r, [x]), [x], permute_one(r, x)) : {y <> _ == [y, x] : +List<B.Way>}
        {==}))

type Three is Data:
  H1{o: Two}
  H2{o: Two}
  H3{o: Two}

def three(k: Three, x: B.Way, y: B.Way, z: B.Way) -> +List<B.Way>:
  match k:
    case H1{o}:
      x <> two(o, y, z)
    case H2{o}:
      y <> two(o, x, z)
    case H3{o}:
      z <> two(o, x, y)

def lift1(+r: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way,
  p: &o:Two -> {B.permute(r, [y, z]) == two(o, y, z) : +List<B.Way>}) ->
    &k:Three -> {x <> B.permute(r, [y, z]) == three(k, x, y, z) : +List<B.Way>}:
  (o, e) = p
  (H1{o}, (%e : {x <> B.permute(r, [y, z]) == x <> _ : +List<B.Way>}
    {==}))

def lift2(+r: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way,
  p: &o:Two -> {B.permute(r, [x, z]) == two(o, x, z) : +List<B.Way>}) ->
    &k:Three -> {y <> B.permute(r, [x, z]) == three(k, x, y, z) : +List<B.Way>}:
  (o, e) = p
  (H2{o}, (%e : {y <> B.permute(r, [x, z]) == y <> _ : +List<B.Way>}
    {==}))

def lift3(+r: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way,
  p: &o:Two -> {B.permute(r, [x, y]) == two(o, x, y) : +List<B.Way>}) ->
    &k:Three -> {z <> B.permute(r, [x, y]) == three(k, x, y, z) : +List<B.Way>}:
  (o, e) = p
  (H3{o}, (%e : {z <> B.permute(r, [x, y]) == z <> _ : +List<B.Way>}
    {==}))

def permute_three(cs: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way) ->
    &k:Three -> {B.permute(cs, [x, y, z]) == three(k, x, y, z) : +List<B.Way>}:
  match cs:
    case Nil{}:
      (H1{T12{}}, {==})
    case Con{0n, +r}:
      lift1(r, x, y, z, permute_two(r, y, z))
    case Con{1n, +r}:
      lift2(r, x, y, z, permute_two(r, x, z))
    case Con{2n+c, +r}:
      lift3(r, x, y, z, permute_two(r, x, y))

# The block a belt faces does not depend on the order of its neighbours.
def front_two.at(+cs: +List<Nat>, +x: B.Way, +y: B.Way, +d: Game.Rot, +r: Maybe<&2, Nat>,
  all: @o:Two -> {B.pick4(B.four(two(o, x, y)), d) == r : Maybe<&2, Nat>},
  p: &o:Two -> {B.permute(cs, [x, y]) == two(o, x, y) : +List<B.Way>}) ->
    {B.pick4(B.four(B.permute(cs, [x, y])), d) == r : Maybe<&2, Nat>}:
  (o, e) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [x, y]), two(o, x, y), e) : {B.pick4(B.four(_), d) == r : Maybe<&2, Nat>}
  all(o)

def front_two(+cs: +List<Nat>, +x: B.Way, +y: B.Way, +d: Game.Rot, +r: Maybe<&2, Nat>,
  all: @o:Two -> {B.pick4(B.four(two(o, x, y)), d) == r : Maybe<&2, Nat>}) ->
    {B.pick4(B.four(B.permute(cs, [x, y])), d) == r : Maybe<&2, Nat>}:
  front_two.at(cs, x, y, d, r, all, permute_two(cs, x, y))

def front_three.at(+cs: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +d: Game.Rot, +r: Maybe<&2, Nat>,
  all: @k:Three -> {B.pick4(B.four(three(k, x, y, z)), d) == r : Maybe<&2, Nat>},
  p: &k:Three -> {B.permute(cs, [x, y, z]) == three(k, x, y, z) : +List<B.Way>}) ->
    {B.pick4(B.four(B.permute(cs, [x, y, z])), d) == r : Maybe<&2, Nat>}:
  (k, e) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [x, y, z]), three(k, x, y, z), e) : {B.pick4(B.four(_), d) == r : Maybe<&2, Nat>}
  all(k)

def front_three(+cs: +List<Nat>, +x: B.Way, +y: B.Way, +z: B.Way, +d: Game.Rot, +r: Maybe<&2, Nat>,
  all: @k:Three -> {B.pick4(B.four(three(k, x, y, z)), d) == r : Maybe<&2, Nat>}) ->
    {B.pick4(B.four(B.permute(cs, [x, y, z])), d) == r : Maybe<&2, Nat>}:
  front_three.at(cs, x, y, z, d, r, all, permute_three(cs, x, y, z))

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def f1_all(k: Three) ->
    {B.pick4(B.four(three(k, way(0n, Game.East{}), way(2n, Game.North{}), way(5n, Game.West{}))), Game.East{}) == Some{0n} : Maybe<&2, Nat>}:
  match k:
    case H1{T12{}}:
      {==}
    case H1{T21{}}:
      {==}
    case H2{T12{}}:
      {==}
    case H2{T21{}}:
      {==}
    case H3{T12{}}:
      {==}
    case H3{T21{}}:
      {==}

def f2_all(k: Three) ->
    {B.pick4(B.four(three(k, way(0n, Game.East{}), way(1n, Game.South{}), way(6n, Game.West{}))), Game.East{}) == Some{0n} : Maybe<&2, Nat>}:
  match k:
    case H1{T12{}}:
      {==}
    case H1{T21{}}:
      {==}
    case H2{T12{}}:
      {==}
    case H2{T21{}}:
      {==}
    case H3{T12{}}:
      {==}
    case H3{T21{}}:
      {==}

def f3_all(k: Three) ->
    {B.pick4(B.four(three(k, way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{}))), Game.East{}) == Some{7n} : Maybe<&2, Nat>}:
  match k:
    case H1{T12{}}:
      {==}
    case H1{T21{}}:
      {==}
    case H2{T12{}}:
      {==}
    case H2{T21{}}:
      {==}
    case H3{T12{}}:
      {==}
    case H3{T21{}}:
      {==}

def f5_all(o: Two) ->
    {B.pick4(B.four(two(o, way(1n, Game.East{}), way(6n, Game.North{}))), Game.East{}) == Some{1n} : Maybe<&2, Nat>}:
  match o:
    case T12{}:
      {==}
    case T21{}:
      {==}

def f6_all(o: Two) ->
    {B.pick4(B.four(two(o, way(2n, Game.East{}), way(5n, Game.South{}))), Game.East{}) == Some{2n} : Maybe<&2, Nat>}:
  match o:
    case T12{}:
      {==}
    case T21{}:
      {==}

# ---- The 4x2 and its plant ----

def p4x2(cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.kiln()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 0n, Game.West{}, 0n, R.Rate{cn, cd}},
     G.Inlet{0n, 1n, Game.West{}, 2n, R.Rate{sn, sd}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def places() -> +List<G.Tile>:
  [G.Tile{G.Factory{Rs.kiln()}, 5n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Node{}, 7n, 5n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
   G.Tile{G.Conveyor{}, 3n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 3n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Void{}, 8n, 4n, Game.East{}, None{}, None{}, []}]

def belt(front: Maybe<&2, Nat>) -> G.Part:
  G.track(18790482, False{}, Game.East{}, front, places())

def feeds(cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> +List<G.Feed>:
  [G.Feed{Some{1n}, Game.East{}, 5n, 0n, R.per_tick(R.Rate{cn, cd})},
   G.Feed{Some{2n}, Game.East{}, 6n, 2n, R.per_tick(R.Rate{sn, sd})}]

def raw(oven: G.Part, f1: Maybe<&2, Nat>, f2: Maybe<&2, Nat>, f3: Maybe<&2, Nat>, f5: Maybe<&2, Nat>,
  f6: Maybe<&2, Nat>, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oven, belt(f1), belt(f2), belt(f3), G.Fixed{}, belt(f5), belt(f6), G.Sink{1n}], fs, 0n}

def ways0() -> +List<B.Way>:
  [way(1n, Game.West{}), way(2n, Game.West{}), way(3n, Game.East{}), way(4n, Game.East{})]

# The kiln's neighbours in the order the luck gives them.
def near_of(l: B.Luck) -> +List<B.Way>:
  match l:
    case B.Luck{o, u}:
      B.permute(B.row_at(o, 0n), ways0())

def plant(t: M.Timing, near: +List<B.Way>, fs: +List<G.Feed>) -> G.Plant:
  raw(G.oven(t, Rs.kiln(), True{}, near), Some{0n}, Some{0n}, Some{7n}, Some{1n}, Some{2n}, fs)

# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) ->
    {G.compile(G.Job{Rs.metaglass(), p4x2(cn, cd, sn, sd), t, l}) == plant(t, near_of(l), feeds(cn, cd, sn, sd)) : G.Plant}:
  match l:
    case B.Luck{o, u}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 1n), [way(0n, Game.East{}), way(2n, Game.North{}), way(5n, Game.West{})])), Game.East{}), Some{0n},
        front_three(B.row_at(o, 1n), way(0n, Game.East{}), way(2n, Game.North{}), way(5n, Game.West{}), Game.East{}, Some{0n}, f1_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, near_of(B.Luck{o, u})), _,
          B.pick4(B.four(B.permute(B.row_at(o, 2n), [way(0n, Game.East{}), way(1n, Game.South{}), way(6n, Game.West{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 3n), [way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [way(1n, Game.East{}), way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 2n), [way(0n, Game.East{}), way(1n, Game.South{}), way(6n, Game.West{})])), Game.East{}), Some{0n},
        front_three(B.row_at(o, 2n), way(0n, Game.East{}), way(1n, Game.South{}), way(6n, Game.West{}), Game.East{}, Some{0n}, f2_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, near_of(B.Luck{o, u})), Some{0n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 3n), [way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [way(1n, Game.East{}), way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 3n), [way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{})])), Game.East{}), Some{7n},
        front_three(B.row_at(o, 3n), way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{}), Game.East{}, Some{7n}, f3_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, near_of(B.Luck{o, u})), Some{0n}, Some{0n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [way(1n, Game.East{}), way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 5n), [way(1n, Game.East{}), way(6n, Game.North{})])), Game.East{}), Some{1n},
        front_two(B.row_at(o, 5n), way(1n, Game.East{}), way(6n, Game.North{}), Game.East{}, Some{1n}, f5_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, near_of(B.Luck{o, u})), Some{0n}, Some{0n}, Some{7n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}), Some{2n},
        front_two(B.row_at(o, 6n), way(2n, Game.East{}), way(5n, Game.South{}), Game.East{}, Some{2n}, f6_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, near_of(B.Luck{o, u})), Some{0n}, Some{0n}, Some{7n}, Some{1n}, _,
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      {==}
