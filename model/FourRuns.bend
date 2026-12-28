import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Blocks.bend as B
import ./Rate.bend as R
import ./Timing.bend as T
import ./Cycle.bend as C
import ../Inventory.bend as I

# The 4x2 print for one smelter on the tick model of Blocks.bend, for every
# neighbour order (Luck), every supply and both timings. See REPORT.md for
# what is proved here and what is not.
#
#     C S S N      C  conveyor pointing east: the sand inlet, fed from the west
#     C S S C      C  conveyor pointing east: the coal inlet; the right C: outlet
#
# Site indices: 0 smelter, 1 coal belt, 2 sand belt, 3 outlet belt, 4 node,
# 5 and 6 the belts the supply stands on, 7 the sink behind the outlet.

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

def p4x2(cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{cn, cd}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{sn, sd}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def places() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 5n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 4n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 7n, 5n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
   B.Tile{B.Conveyor{}, 3n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 3n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Void{}, 8n, 4n, Game.East{}, None{}, None{}, []}]

def belt(front: Maybe<&2, Nat>) -> B.Part:
  B.track(18790482, False{}, Game.East{}, front, places())

def feeds(cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> +List<B.Feed>:
  [B.Feed{Some{1n}, Game.East{}, 5n, M.Coal{}, R.per_tick(R.Rate{cn, cd})},
   B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, R.per_tick(R.Rate{sn, sd})}]

def raw(oven: B.Part, f1: Maybe<&2, Nat>, f2: Maybe<&2, Nat>, f3: Maybe<&2, Nat>, f5: Maybe<&2, Nat>,
  f6: Maybe<&2, Nat>, fs: +List<B.Feed>) -> B.Plant:
  B.Plant{[oven, belt(f1), belt(f2), belt(f3), B.Fixed{}, belt(f5), belt(f6), B.Sink{}], fs}

def ways0() -> +List<B.Way>:
  [way(1n, Game.West{}), way(2n, Game.West{}), way(3n, Game.East{}), way(4n, Game.East{})]

# The smelter's neighbours in the order the luck gives them.
def near_of(l: B.Luck) -> +List<B.Way>:
  match l:
    case B.Luck{o, u}:
      B.permute(B.row_at(o, 0n), ways0())

def plant(t: M.Timing, near: +List<B.Way>, fs: +List<B.Feed>) -> B.Plant:
  raw(B.oven(t, True{}, near), Some{0n}, Some{0n}, Some{7n}, Some{1n}, Some{2n}, fs)

# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) ->
    {B.compile(B.Job{p4x2(cn, cd, sn, sd), t, l}) == plant(t, near_of(l), feeds(cn, cd, sn, sd)) : B.Plant}:
  match l:
    case B.Luck{o, u}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 1n), [way(0n, Game.East{}), way(2n, Game.North{}), way(5n, Game.West{})])), Game.East{}), Some{0n},
        front_three(B.row_at(o, 1n), way(0n, Game.East{}), way(2n, Game.North{}), way(5n, Game.West{}), Game.East{}, Some{0n}, f1_all)) :
        {raw(B.oven(t, True{}, near_of(B.Luck{o, u})), _,
          B.pick4(B.four(B.permute(B.row_at(o, 2n), [way(0n, Game.East{}), way(1n, Game.South{}), way(6n, Game.West{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 3n), [way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [way(1n, Game.East{}), way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : B.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 2n), [way(0n, Game.East{}), way(1n, Game.South{}), way(6n, Game.West{})])), Game.East{}), Some{0n},
        front_three(B.row_at(o, 2n), way(0n, Game.East{}), way(1n, Game.South{}), way(6n, Game.West{}), Game.East{}, Some{0n}, f2_all)) :
        {raw(B.oven(t, True{}, near_of(B.Luck{o, u})), Some{0n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 3n), [way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [way(1n, Game.East{}), way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : B.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 3n), [way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{})])), Game.East{}), Some{7n},
        front_three(B.row_at(o, 3n), way(0n, Game.West{}), way(4n, Game.North{}), way(7n, Game.East{}), Game.East{}, Some{7n}, f3_all)) :
        {raw(B.oven(t, True{}, near_of(B.Luck{o, u})), Some{0n}, Some{0n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [way(1n, Game.East{}), way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : B.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 5n), [way(1n, Game.East{}), way(6n, Game.North{})])), Game.East{}), Some{1n},
        front_two(B.row_at(o, 5n), way(1n, Game.East{}), way(6n, Game.North{}), Game.East{}, Some{1n}, f5_all)) :
        {raw(B.oven(t, True{}, near_of(B.Luck{o, u})), Some{0n}, Some{0n}, Some{7n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : B.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(5n, Game.South{})])), Game.East{}), Some{2n},
        front_two(B.row_at(o, 6n), way(2n, Game.East{}), way(5n, Game.South{}), Game.East{}, Some{2n}, f6_all)) :
        {raw(B.oven(t, True{}, near_of(B.Luck{o, u})), Some{0n}, Some{0n}, Some{7n}, Some{1n}, _,
          feeds(cn, cd, sn, sd)) == plant(t, near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : B.Plant}
      {==}

def parts(g: U32, fu: U32, near: +List<B.Way>) -> +List<B.Part>:
  [B.Oven{True{}, g, fu, near}, belt(Some{0n}), belt(Some{0n}), belt(Some{7n}), B.Fixed{}, belt(Some{1n}), belt(Some{2n}),
   B.Sink{}]

# ---- The state, in short ----

# The items of a belt carry one item kind, so their positions say all.
type Pos is Data:
  P0{}
  P1{p: U32}
  P2{p: U32, q: U32}
  P3{p: U32, q: U32, r: U32}

def load(+i: M.Item, b: Pos) -> M.Load:
  match b:
    case P0{}:
      M.Empty{}
    case P1{p}:
      M.One{i, p}
    case P2{p, q}:
      M.Two{i, p, i, q}
    case P3{p, q, r}:
      M.Three{i, p, i, q, i, r}

# a, s, m: coal, sand and silicon in the smelter; pr its progress; tn where its
# next search of the neighbours starts. b, lo, n: items, lowest position and
# idle ticks of the coal belt (1), the sand belt (2) and the outlet belt (3).
# n5, n6: idle ticks of the two empty belts the supply stands on.
type Z is Data:
  Z{a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, b1: Pos, lo1: U32, n1: Nat, b2: Pos, lo2: U32, n2: Nat,
    b3: Pos, lo3: U32, n3: Nat, n5: Nat, n6: Nat}

def cells(z: Z) -> +List<B.Cell>:
  match z:
    case Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}:
      [B.Smelt{a, s, m, pr, tn}, B.Belt{load(M.Coal{}, b1), lo1, n1}, B.Belt{load(M.Sand{}, b2), lo2, n2},
       B.Belt{load(M.Silicon{}, b3), lo3, n3}, B.Still{}, B.Belt{M.Empty{}, M.one(), n5},
       B.Belt{M.Empty{}, M.one(), n6}, B.Still{}]

# The work of a tick: no wrong item has left.
def work(z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> B.Work:
  B.Work{cells(z), done, todo, sold, False{}, lost}

type St is Data:
  St{z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool}

def wk(x: St) -> B.Work:
  match x:
    case St{z, done, todo, sold, lost}:
      work(z, done, todo, sold, lost)

def gave(ok: Bool, w: B.Work) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

def speed() -> U32:
  18790482

# ---- An inlet belt, in short ----

# The smelter's stock of the belt's item, the belt's items and its lowest position.
type Out is Data:
  Out{x: Nat, b: Pos, lo: U32}

def m1(end: Bool, room: Bool, x: Nat, +p: U32) -> Out:
  match end:
    case False{}:
      Out{x, P1{p}, p}
    case True{}:
      match room:
        case True{}:
          Out{1n+x, P0{}, M.one()}
        case False{}:
          Out{x, P1{p}, p}

def mv1(+x: Nat, +p: U32) -> Out:
  m1(U32.is_le(M.one(), p), Nat.is_lt(x, 10n), x, p)

def stay2(x: Nat, +p: U32, +q: U32) -> Out:
  Out{x, P2{p, q}, M.lower(p, q)}

def m2(end: Bool, room: Bool, x: Nat, +p: U32, +q: U32) -> Out:
  match end:
    case False{}:
      stay2(x, p, M.follow(q, p, speed(), M.one()))
    case True{}:
      match room:
        case True{}:
          mv1(1n+x, M.lead(q, speed(), M.one()))
        case False{}:
          stay2(x, p, M.follow(q, p, speed(), M.one()))

def mv2(+x: Nat, +p: U32, +q: U32) -> Out:
  m2(U32.is_le(M.one(), p), Nat.is_lt(x, 10n), x, p, q)

def stay3(x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  Out{x, P3{p, q, r}, M.lower(M.lower(p, q), r)}

def stay3q(x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  stay3(x, p, q, M.follow(r, q, speed(), M.one()))

def m3(end: Bool, room: Bool, x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  match end:
    case False{}:
      stay3q(x, p, M.follow(q, p, speed(), M.one()), r)
    case True{}:
      match room:
        case True{}:
          mv2(1n+x, M.lead(q, speed(), M.one()), r)
        case False{}:
          stay3q(x, p, M.follow(q, p, speed(), M.one()), r)

def mv3(+x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  m3(U32.is_le(M.one(), p), Nat.is_lt(x, 10n), x, p, q, r)

# The order after a belt's update: a belt that fell asleep leaves it.
def rest(gone: Bool, z: Z, k: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> St:
  match gone:
    case True{}:
      St{z, done, M.swap(todo), sold, lost}
    case False{}:
      St{z, k <> done, todo, sold, lost}

def nap(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def out_x(o: Out) -> Nat:
  match o:
    case Out{x, b, lo}:
      x

def out_b(o: Out) -> Pos:
  match o:
    case Out{x, b, lo}:
      b

def out_lo(o: Out) -> U32:
  match o:
    case Out{x, b, lo}:
      lo

# A coal offered to the smelter goes in while it holds fewer than 10.
def give_coal.at(room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool},
  +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +f: B.From, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, f, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     gave(room, work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : Maybe<&2, B.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, e) :
        {B.sent(B.taken(B.guard(_, B.Smelt{1n+a, s, m, pr, tn})), parts(g, fu, near), t, Some{0n}, Game.East{}, f, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         Some{work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, e) :
        {Some{B.stored(B.guard(_, B.Smelt{1n+a, s, m, pr, tn}), False{}, Some{0n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} ==
         Some{work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a, 10n), False{}, e) :
        {B.sent(B.taken(B.guard(_, B.Smelt{1n+a, s, m, pr, tn})), parts(g, fu, near), t, Some{0n}, Game.East{}, f, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         None{} : Maybe<&2, B.Work>}
      {==}

def give_coal(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +f: B.From, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, f, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     gave(Nat.is_lt(a, 10n), work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : Maybe<&2, B.Work>}:
  give_coal.at(Nat.is_lt(a, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, f, done, todo, sold, lost)

# Belt 1 after its update, before it is put back: the work still holds its old cell.
def moved1(o: Out, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Moved:
  match o:
    case Out{x, b, lo}:
      B.Moved{B.Belt{load(M.Coal{}, b), lo, 0n}, work(Z{x, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def put1(o: Out, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Out{x, b, lo}:
      St{Z{x, s, m, pr, tn, b, lo, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, 1n <> done, todo, sold, lost}

def settled1(o: Out, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.settle(1n, moved1(o, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) == wk(put1(o, s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : B.Work}:
  match o:
    case Out{x, b, lo}:
      {==}

def one1.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.one.go(B.exits(end, parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Coal{}, p, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved1(m1(end, room, a, p), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_coal.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.one.go(_, M.Coal{}, p, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(m1(True{}, True{}, a, p), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          {==}
        case False{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_coal.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.one.go(_, M.Coal{}, p, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(m1(True{}, False{}, a, p), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          {==}

def move1_1(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move1(M.Coal{}, p, parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(mv1(a, p), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  one1.at(U32.is_le(M.one(), p), Nat.is_lt(a, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, done, todo, sold, lost)

def two1.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.two.go(B.exits(end, parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Coal{}, p, M.Coal{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved1(m2(end, room, a, p, q), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_coal.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.two.go(_, M.Coal{}, p, M.Coal{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved1(m2(True{}, True{}, a, p, q), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          move1_1(1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, speed(), M.one()), done, todo, sold, lost)
        case False{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_coal.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.two.go(_, M.Coal{}, p, M.Coal{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved1(m2(True{}, False{}, a, p, q), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          {==}

def move2_1(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move2(M.Coal{}, p, M.Coal{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(mv2(a, p, q), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  two1.at(U32.is_le(M.one(), p), Nat.is_lt(a, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, q, done, todo, sold, lost)

def three1.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.three.go(B.exits(end, parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Coal{}, p, M.Coal{}, q, M.Coal{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved1(m3(end, room, a, p, q, r), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_coal.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.three.go(_, M.Coal{}, p, M.Coal{}, q, M.Coal{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved1(m3(True{}, True{}, a, p, q, r), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          move2_1(1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, speed(), M.one()), r, done, todo, sold, lost)
        case False{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_coal.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.three.go(_, M.Coal{}, p, M.Coal{}, q, M.Coal{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved1(m3(True{}, False{}, a, p, q, r), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          {==}

def move3_1(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move3(M.Coal{}, p, M.Coal{}, q, M.Coal{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(mv3(a, p, q, r), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  three1.at(U32.is_le(M.one(), p), Nat.is_lt(a, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, q, r, done, todo, sold, lost)

# The update of belt 1, in short.
def vis1(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
      match b1:
        case P0{}:
          rest(Nat.is_eq(nap(n1), 60n), Z{a, s, m, pr, tn, P0{}, M.one(), nap(n1), b2, lo2, n2, b3, lo3, n3, n5, n6}, 1n, done, todo, sold, lost)
        case P1{+p}:
          put1(mv1(a, M.lead(p, speed(), M.one())), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
        case P2{+p, +q}:
          put1(mv2(a, M.lead(p, speed(), M.one()), q), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
        case P3{+p, +q, +r}:
          put1(mv3(a, M.lead(p, speed(), M.one()), q, r), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def idle1(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 1n, work(Z{a, s, m, pr, tn, P0{}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(rest(gone, Z{a, s, m, pr, tn, P0{}, M.one(), d, b2, lo2, n2, b3, lo3, n3, n5, n6}, 1n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit1(b1: Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{load(M.Coal{}, b1), lo1, n1}}, Some{belt(Some{0n})}, parts(g, fu, near), t, 1n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(vis1(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : B.Work}:
  match b1:
    case P0{}:
      idle1(Nat.is_eq(nap(n1), 60n), nap(n1), a, s, m, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case P1{+p}:
      %Equal.sym(B.Moved, B.move1(M.Coal{}, M.lead(p, speed(), M.one()), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved1(mv1(a, M.lead(p, speed(), M.one())), s, m, pr, tn, P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move1_1(a, s, m, pr, tn, P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), done, todo, sold, lost)) :
        {B.settle(1n, _) == wk(put1(mv1(a, M.lead(p, speed(), M.one())), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : B.Work}
      settled1(mv1(a, M.lead(p, speed(), M.one())), s, m, pr, tn, P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case P2{+p, +q}:
      %Equal.sym(B.Moved, B.move2(M.Coal{}, M.lead(p, speed(), M.one()), M.Coal{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved1(mv2(a, M.lead(p, speed(), M.one()), q), s, m, pr, tn, P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move2_1(a, s, m, pr, tn, P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), q, done, todo, sold, lost)) :
        {B.settle(1n, _) == wk(put1(mv2(a, M.lead(p, speed(), M.one()), q), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : B.Work}
      settled1(mv2(a, M.lead(p, speed(), M.one()), q), s, m, pr, tn, P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case P3{+p, +q, +r}:
      %Equal.sym(B.Moved, B.move3(M.Coal{}, M.lead(p, speed(), M.one()), M.Coal{}, q, M.Coal{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved1(mv3(a, M.lead(p, speed(), M.one()), q, r), s, m, pr, tn, P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move3_1(a, s, m, pr, tn, P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), q, r, done, todo, sold, lost)) :
        {B.settle(1n, _) == wk(put1(mv3(a, M.lead(p, speed(), M.one()), q, r), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : B.Work}
      settled1(mv3(a, M.lead(p, speed(), M.one()), q, r), s, m, pr, tn, P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

# A sand offered to the smelter goes in while it holds fewer than 10.
def give_sand.at(room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool},
  +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +f: B.From, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, f, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     gave(room, work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : Maybe<&2, B.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, e) :
        {B.sent(B.taken(B.guard(_, B.Smelt{a, 1n+s, m, pr, tn})), parts(g, fu, near), t, Some{0n}, Game.East{}, f, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         Some{work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, e) :
        {Some{B.stored(B.guard(_, B.Smelt{a, 1n+s, m, pr, tn}), False{}, Some{0n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} ==
         Some{work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), False{}, e) :
        {B.sent(B.taken(B.guard(_, B.Smelt{a, 1n+s, m, pr, tn})), parts(g, fu, near), t, Some{0n}, Game.East{}, f, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         None{} : Maybe<&2, B.Work>}
      {==}

def give_sand(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +f: B.From, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, f, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     gave(Nat.is_lt(s, 10n), work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : Maybe<&2, B.Work>}:
  give_sand.at(Nat.is_lt(s, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, f, done, todo, sold, lost)

# Belt 2 after its update, before it is put back: the work still holds its old cell.
def moved2(o: Out, +a: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Moved:
  match o:
    case Out{x, b, lo}:
      B.Moved{B.Belt{load(M.Sand{}, b), lo, 0n}, work(Z{a, x, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def put2(o: Out, +a: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Out{x, b, lo}:
      St{Z{a, x, m, pr, tn, b1, lo1, n1, b, lo, 0n, b3, lo3, n3, n5, n6}, 2n <> done, todo, sold, lost}

def settled2(o: Out, +a: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.settle(2n, moved2(o, a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) == wk(put2(o, a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : B.Work}:
  match o:
    case Out{x, b, lo}:
      {==}

def one2.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.one.go(B.exits(end, parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Sand{}, p, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved2(m1(end, room, s, p), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.one.go(_, M.Sand{}, p, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(m1(True{}, True{}, s, p), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          {==}
        case False{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.one.go(_, M.Sand{}, p, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(m1(True{}, False{}, s, p), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          {==}

def move1_2(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move1(M.Sand{}, p, parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(mv1(s, p), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  one2.at(U32.is_le(M.one(), p), Nat.is_lt(s, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, done, todo, sold, lost)

def two2.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.two.go(B.exits(end, parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Sand{}, p, M.Sand{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved2(m2(end, room, s, p, q), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.two.go(_, M.Sand{}, p, M.Sand{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved2(m2(True{}, True{}, s, p, q), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          move1_2(a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, speed(), M.one()), done, todo, sold, lost)
        case False{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.two.go(_, M.Sand{}, p, M.Sand{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved2(m2(True{}, False{}, s, p, q), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          {==}

def move2_2(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move2(M.Sand{}, p, M.Sand{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(mv2(s, p, q), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  two2.at(U32.is_le(M.one(), p), Nat.is_lt(s, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, q, done, todo, sold, lost)

def three2.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.three.go(B.exits(end, parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Sand{}, p, M.Sand{}, q, M.Sand{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved2(m3(end, room, s, p, q, r), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.three.go(_, M.Sand{}, p, M.Sand{}, q, M.Sand{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved2(m3(True{}, True{}, s, p, q, r), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          move2_2(a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, speed(), M.one()), r, done, todo, sold, lost)
        case False{}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {B.three.go(_, M.Sand{}, p, M.Sand{}, q, M.Sand{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved2(m3(True{}, False{}, s, p, q, r), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}
          {==}

def move3_2(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move3(M.Sand{}, p, M.Sand{}, q, M.Sand{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(mv3(s, p, q, r), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : B.Moved}:
  three2.at(U32.is_le(M.one(), p), Nat.is_lt(s, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, q, r, done, todo, sold, lost)

# The update of belt 2, in short.
def vis2(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
      match b2:
        case P0{}:
          rest(Nat.is_eq(nap(n2), 60n), Z{a, s, m, pr, tn, b1, lo1, n1, P0{}, M.one(), nap(n2), b3, lo3, n3, n5, n6}, 2n, done, todo, sold, lost)
        case P1{+p}:
          put2(mv1(s, M.lead(p, speed(), M.one())), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)
        case P2{+p, +q}:
          put2(mv2(s, M.lead(p, speed(), M.one()), q), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)
        case P3{+p, +q, +r}:
          put2(mv3(s, M.lead(p, speed(), M.one()), q, r), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def idle2(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 2n, work(Z{a, s, m, pr, tn, b1, lo1, n1, P0{}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(rest(gone, Z{a, s, m, pr, tn, b1, lo1, n1, P0{}, M.one(), d, b3, lo3, n3, n5, n6}, 2n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit2(b2: Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{load(M.Sand{}, b2), lo2, n2}}, Some{belt(Some{0n})}, parts(g, fu, near), t, 2n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(vis2(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : B.Work}:
  match b2:
    case P0{}:
      idle2(Nat.is_eq(nap(n2), 60n), nap(n2), a, s, m, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case P1{+p}:
      %Equal.sym(B.Moved, B.move1(M.Sand{}, M.lead(p, speed(), M.one()), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P1{p}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved2(mv1(s, M.lead(p, speed(), M.one())), a, m, pr, tn, b1, lo1, n1, P1{p}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move1_2(a, s, m, pr, tn, b1, lo1, n1, P1{p}, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), done, todo, sold, lost)) :
        {B.settle(2n, _) == wk(put2(mv1(s, M.lead(p, speed(), M.one())), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : B.Work}
      settled2(mv1(s, M.lead(p, speed(), M.one())), a, m, pr, tn, b1, lo1, n1, P1{p}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case P2{+p, +q}:
      %Equal.sym(B.Moved, B.move2(M.Sand{}, M.lead(p, speed(), M.one()), M.Sand{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved2(mv2(s, M.lead(p, speed(), M.one()), q), a, m, pr, tn, b1, lo1, n1, P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move2_2(a, s, m, pr, tn, b1, lo1, n1, P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), q, done, todo, sold, lost)) :
        {B.settle(2n, _) == wk(put2(mv2(s, M.lead(p, speed(), M.one()), q), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : B.Work}
      settled2(mv2(s, M.lead(p, speed(), M.one()), q), a, m, pr, tn, b1, lo1, n1, P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case P3{+p, +q, +r}:
      %Equal.sym(B.Moved, B.move3(M.Sand{}, M.lead(p, speed(), M.one()), M.Sand{}, q, M.Sand{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved2(mv3(s, M.lead(p, speed(), M.one()), q, r), a, m, pr, tn, b1, lo1, n1, P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move3_2(a, s, m, pr, tn, b1, lo1, n1, P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), q, r, done, todo, sold, lost)) :
        {B.settle(2n, _) == wk(put2(mv3(s, M.lead(p, speed(), M.one()), q, r), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : B.Work}
      settled2(mv3(s, M.lead(p, speed(), M.one()), q, r), a, m, pr, tn, b1, lo1, n1, P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

# ---- The outlet belt, in short: every item that reaches its end is sold ----

def e1(end: Bool, x: Nat, +p: U32) -> Out:
  match end:
    case False{}:
      Out{x, P1{p}, p}
    case True{}:
      Out{1n+x, P0{}, M.one()}

def ev1(x: Nat, +p: U32) -> Out:
  e1(U32.is_le(M.one(), p), x, p)

def e2(end: Bool, x: Nat, +p: U32, +q: U32) -> Out:
  match end:
    case False{}:
      stay2(x, p, M.follow(q, p, speed(), M.one()))
    case True{}:
      ev1(1n+x, M.lead(q, speed(), M.one()))

def ev2(x: Nat, +p: U32, +q: U32) -> Out:
  e2(U32.is_le(M.one(), p), x, p, q)

def e3(end: Bool, x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  match end:
    case False{}:
      stay3q(x, p, M.follow(q, p, speed(), M.one()), r)
    case True{}:
      ev2(1n+x, M.lead(q, speed(), M.one()), r)

def ev3(x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  e3(U32.is_le(M.one(), p), x, p, q, r)

def moved3(o: Out, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> B.Moved:
  match o:
    case Out{x, b, lo}:
      B.Moved{B.Belt{load(M.Silicon{}, b), lo, 0n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, x, lost)}

def put3(o: Out, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> St:
  match o:
    case Out{x, b, lo}:
      St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b, lo, 0n, n5, n6}, 3n <> done, todo, x, lost}

def settled3(o: Out, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) ->
    {B.settle(3n, moved3(o, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost)) == wk(put3(o, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)) : B.Work}:
  match o:
    case Out{x, b, lo}:
      {==}

def one3.at(end: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.one.go(B.exits(end, parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, M.Silicon{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Silicon{}, p, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved3(e1(end, sold, p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      {==}

def move1_3(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move1(M.Silicon{}, p, parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved3(ev1(sold, p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : B.Moved}:
  one3.at(U32.is_le(M.one(), p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, p, done, todo, sold, lost)

def two3.at(end: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.two.go(B.exits(end, parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, M.Silicon{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Silicon{}, p, M.Silicon{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved3(e2(end, sold, p, q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move1_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, speed(), M.one()), done, todo, 1n+sold, lost)

def move2_3(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move2(M.Silicon{}, p, M.Silicon{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved3(ev2(sold, p, q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : B.Moved}:
  two3.at(U32.is_le(M.one(), p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, p, q, done, todo, sold, lost)

def three3.at(end: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.three.go(B.exits(end, parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, M.Silicon{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), M.Silicon{}, p, M.Silicon{}, q, M.Silicon{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved3(e3(end, sold, p, q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move2_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, speed(), M.one()), r, done, todo, 1n+sold, lost)

def move3_3(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.move3(M.Silicon{}, p, M.Silicon{}, q, M.Silicon{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved3(ev3(sold, p, q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : B.Moved}:
  three3.at(U32.is_le(M.one(), p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, p, q, r, done, todo, sold, lost)

def vis3(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
      match b3:
        case P0{}:
          rest(Nat.is_eq(nap(n3), 60n), Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, M.one(), nap(n3), n5, n6}, 3n, done, todo, sold, lost)
        case P1{+p}:
          put3(ev1(sold, M.lead(p, speed(), M.one())), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)
        case P2{+p, +q}:
          put3(ev2(sold, M.lead(p, speed(), M.one()), q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)
        case P3{+p, +q, +r}:
          put3(ev3(sold, M.lead(p, speed(), M.one()), q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)

def idle3(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 3n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(rest(gone, Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, M.one(), d, n5, n6}, 3n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit3(b3: Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{load(M.Silicon{}, b3), lo3, n3}}, Some{belt(Some{7n})}, parts(g, fu, near), t, 3n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(vis3(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : B.Work}:
  match b3:
    case P0{}:
      idle3(Nat.is_eq(nap(n3), 60n), nap(n3), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, done, todo, sold, lost)
    case P1{+p}:
      %Equal.sym(B.Moved, B.move1(M.Silicon{}, M.lead(p, speed(), M.one()), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved3(ev1(sold, M.lead(p, speed(), M.one())), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6, done, todo, lost),
        move1_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), done, todo, sold, lost)) :
        {B.settle(3n, _) == wk(put3(ev1(sold, M.lead(p, speed(), M.one())), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)) : B.Work}
      settled3(ev1(sold, M.lead(p, speed(), M.one())), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6, done, todo, lost)
    case P2{+p, +q}:
      %Equal.sym(B.Moved, B.move2(M.Silicon{}, M.lead(p, speed(), M.one()), M.Silicon{}, q, speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved3(ev2(sold, M.lead(p, speed(), M.one()), q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6, done, todo, lost),
        move2_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), q, done, todo, sold, lost)) :
        {B.settle(3n, _) == wk(put3(ev2(sold, M.lead(p, speed(), M.one()), q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)) : B.Work}
      settled3(ev2(sold, M.lead(p, speed(), M.one()), q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6, done, todo, lost)
    case P3{+p, +q, +r}:
      %Equal.sym(B.Moved, B.move3(M.Silicon{}, M.lead(p, speed(), M.one()), M.Silicon{}, q, M.Silicon{}, r, speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved3(ev3(sold, M.lead(p, speed(), M.one()), q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6, done, todo, lost),
        move3_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, speed(), M.one()), q, r, done, todo, sold, lost)) :
        {B.settle(3n, _) == wk(put3(ev3(sold, M.lead(p, speed(), M.one()), q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)) : B.Work}
      settled3(ev3(sold, M.lead(p, speed(), M.one()), q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6, done, todo, lost)

# ---- The two empty belts, the node and the sink ----

def vis5(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
      rest(Nat.is_eq(nap(n5), 60n), Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, nap(n5), n6}, 5n, done, todo, sold, lost)

def vis6(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
      rest(Nat.is_eq(nap(n6), 60n), Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, nap(n6)}, 6n, done, todo, sold, lost)

def idle5(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 5n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(rest(gone, Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, d, n6}, 5n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def idle6(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 6n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(rest(gone, Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, d}, 6n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit5(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{M.Empty{}, M.one(), n5}}, Some{belt(Some{1n})}, parts(g, fu, near), t, 5n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(vis5(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : B.Work}:
  idle5(Nat.is_eq(nap(n5), 60n), nap(n5), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def visit6(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{M.Empty{}, M.one(), n6}}, Some{belt(Some{2n})}, parts(g, fu, near), t, 6n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(vis6(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : B.Work}:
  idle6(Nat.is_eq(nap(n6), 60n), nap(n6), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def visit4(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Still{}}, Some{B.Fixed{}}, parts(g, fu, near), t, 4n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, todo, sold, lost}) : B.Work}:
  {==}

def visit7(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Still{}}, Some{B.Sink{}}, parts(g, fu, near), t, 7n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, todo, sold, lost}) : B.Work}:
  {==}

# An index past the last block: the update loop is lost.
def visit8(+i: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(None{}, None{}, parts(g, fu, near), t, (8n+i), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+i) <> done, todo, sold, True{}}) : B.Work}:
  {==}

# ---- The smelter's neighbours ----

# The smelter touches the coal belt, the sand belt, the outlet belt and the node.
type Which is Data:
  N1{}
  N2{}
  N3{}
  N4{}

def wayk(k: Which) -> B.Way:
  match k:
    case N1{}:
      way(1n, Game.West{})
    case N2{}:
      way(2n, Game.West{})
    case N3{}:
      way(3n, Game.East{})
    case N4{}:
      way(4n, Game.East{})

def ways(ks: +List<Which>) -> +List<B.Way>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      wayk(k) <> ways(r)

# The outlet belt takes a silicon from the smelter when its entrance is open
# and it holds fewer than three items.
def can3(open: Bool, b3: Pos) -> Bool:
  match open:
    case False{}:
      False{}
    case True{}:
      match b3:
        case P0{}:
          True{}
        case P1{p}:
          True{}
        case P2{p, q}:
          True{}
        case P3{p, q, r}:
          False{}

def pushed(b: Pos) -> Pos:
  match b:
    case P0{}:
      P1{0}
    case P1{p}:
      P2{p, 0}
    case P2{p, q}:
      P3{p, q, 0}
    case P3{p, q, r}:
      P3{p, q, r}

def mpick(h: Bool, k: Nat, later: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match h:
    case True{}:
      Some{k}
    case False{}:
      later

# Where the search of the neighbours finds the outlet belt: its place in the list.
def mseek(ks: +List<Which>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool) -> Maybe<&2, Nat>:
  match ks:
    case Nil{}:
      None{}
    case Con{N1{}, r}:
      mseek(r, 1n+k, turn, late, ok)
    case Con{N2{}, r}:
      mseek(r, 1n+k, turn, late, ok)
    case Con{N3{}, r}:
      mpick(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, mseek(r, 1n+k, turn, late, ok))
    case Con{N4{}, r}:
      mseek(r, 1n+k, turn, late, ok)

def mor(x: Maybe<&2, Nat>, y: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match x:
    case Some{k}:
      Some{k}
    case None{}:
      y

def mscan(+ks: +List<Which>, +turn: Nat, +ok: Bool) -> Maybe<&2, Nat>:
  mor(mseek(ks, 0n, turn, True{}, ok), mseek(ks, 0n, turn, False{}, ok))

def sought(x: Maybe<&2, Nat>) -> Maybe<&2, B.Found>:
  match x:
    case None{}:
      None{}
    case Some{k}:
      Some{B.Found{k, 3n, Game.East{}, M.Silicon{}}}

def wanted(h: Bool) -> Maybe<&2, M.Item>:
  match h:
    case True{}:
      Some{M.Silicon{}}
    case False{}:
      None{}

def can_open(b3: Pos, +lo3: U32) -> {B.taken(B.belt_in(True{}, load(M.Silicon{}, b3), M.Silicon{}, 0, lo3)) == can3(True{}, b3) : Bool}:
  match b3:
    case P0{}:
      {==}
    case P1{p}:
      {==}
    case P2{p, q}:
      {==}
    case P3{p, q, r}:
      {==}

def acc3(open: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == open : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>) -> {B.accepts(3n, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{B.Belt{load(M.Silicon{}, b3), lo3, n3}}, Game.East{}, B.plain(0n), M.Silicon{}) == can3(open, b3) : Bool}:
  match open:
    case True{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), True{}, e) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, b3), M.Silicon{}, 0, lo3)) == can3(True{}, b3) : Bool}
      can_open(b3, lo3)
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), False{}, e) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, b3), M.Silicon{}, 0, lo3)) == False{} : Bool}
      {==}

def due_N1(now: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>) ->
    {B.due(now, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only(), wayk(N1{})) == None{} : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      {==}
    case False{}:
      {==}

def due_N2(now: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>) ->
    {B.due(now, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only(), wayk(N2{})) == None{} : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      {==}
    case False{}:
      {==}

def due_N4(now: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>) ->
    {B.due(now, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only(), wayk(N4{})) == None{} : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      {==}
    case False{}:
      {==}

def first3_w(ok: Bool) -> {B.first3(False{}, False{}, ok) == wanted(ok) : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def due_N3(now: Bool, +ok: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +e3: {B.accepts(3n, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{B.Belt{load(M.Silicon{}, b3), lo3, n3}}, Game.East{}, B.plain(0n), M.Silicon{}) == ok : Bool}) ->
    {B.due(now, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only(), wayk(N3{})) == wanted(now && ok) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      %Equal.sym(Bool, B.accepts(3n, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{B.Belt{load(M.Silicon{}, b3), lo3, n3}}, Game.East{}, B.plain(0n), M.Silicon{}), ok, e3) : {B.first3(False{}, False{}, _) == wanted(ok) : Maybe<&2, M.Item>}
      first3_w(ok)
    case False{}:
      {==}

def found_w(h: Bool, +k: Nat, rest: Unit -> Maybe<&2, B.Found>, later: Maybe<&2, Nat>,
  e: {rest(Unit{}) == sought(later) : Maybe<&2, B.Found>}) ->
    {B.found(wanted(h), wayk(N3{}), k, rest) == sought(mpick(h, k, later)) : Maybe<&2, B.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      e

# The search finds the outlet belt or nothing, whatever the order of the neighbours.
def seek_eq(ks: +List<Which>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {B.accepts(3n, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{B.Belt{load(M.Silicon{}, b3), lo3, n3}}, Game.East{}, B.plain(0n), M.Silicon{}) == ok : Bool}) ->
    {B.seek(ways(ks), k, turn, late, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()) == sought(mseek(ks, k, turn, late, ok)) : Maybe<&2, B.Found>}:
  match ks:
    case Nil{}:
      {==}
    case Con{N1{}, +r}:
      %Equal.sym(Maybe<&2, M.Item>, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only(), wayk(N1{})), None{},
        due_N1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near)) :
        {B.found(_, wayk(N1{}), k, u => B.seek(ways(r), 1n+k, turn, late, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only())) ==
         sought(mseek(r, 1n+k, turn, late, ok)) : Maybe<&2, B.Found>}
      seek_eq(r, 1n+k, turn, late, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)
    case Con{N2{}, +r}:
      %Equal.sym(Maybe<&2, M.Item>, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only(), wayk(N2{})), None{},
        due_N2(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near)) :
        {B.found(_, wayk(N2{}), k, u => B.seek(ways(r), 1n+k, turn, late, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only())) ==
         sought(mseek(r, 1n+k, turn, late, ok)) : Maybe<&2, B.Found>}
      seek_eq(r, 1n+k, turn, late, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)
    case Con{N3{}, +r}:
      %Equal.sym(Maybe<&2, M.Item>, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only(), wayk(N3{})), wanted(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok),
        due_N3(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)) :
        {B.found(_, wayk(N3{}), k, u => B.seek(ways(r), 1n+k, turn, late, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only())) ==
         sought(mpick(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, mseek(r, 1n+k, turn, late, ok))) : Maybe<&2, B.Found>}
      found_w(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, u => B.seek(ways(r), 1n+k, turn, late, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()),
        mseek(r, 1n+k, turn, late, ok), seek_eq(r, 1n+k, turn, late, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3))
    case Con{N4{}, +r}:
      %Equal.sym(Maybe<&2, M.Item>, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only(), wayk(N4{})), None{},
        due_N4(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near)) :
        {B.found(_, wayk(N4{}), k, u => B.seek(ways(r), 1n+k, turn, late, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only())) ==
         sought(mseek(r, 1n+k, turn, late, ok)) : Maybe<&2, B.Found>}
      seek_eq(r, 1n+k, turn, late, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)

def or_eq(x: Maybe<&2, Nat>, +ks: +List<Which>, +turn: Nat, +ok: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {B.accepts(3n, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{B.Belt{load(M.Silicon{}, b3), lo3, n3}}, Game.East{}, B.plain(0n), M.Silicon{}) == ok : Bool}) ->
    {B.or_early(sought(x), ways(ks), turn, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()) ==
     sought(mor(x, mseek(ks, 0n, turn, False{}, ok))) : Maybe<&2, B.Found>}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      seek_eq(ks, 0n, turn, False{}, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)

def scan_eq(+ks: +List<Which>, +turn: Nat, +ok: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {B.accepts(3n, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{B.Belt{load(M.Silicon{}, b3), lo3, n3}}, Game.East{}, B.plain(0n), M.Silicon{}) == ok : Bool}) ->
    {B.scan(ways(ks), turn, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()) == sought(mscan(ks, turn, ok)) : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways(ks), 0n, turn, True{}, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()),
    sought(mseek(ks, 0n, turn, True{}, ok)), seek_eq(ks, 0n, turn, True{}, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)) :
    {B.or_early(_, ways(ks), turn, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()) == sought(mscan(ks, turn, ok)) : Maybe<&2, B.Found>}
  or_eq(mseek(ks, 0n, turn, True{}, ok), ks, turn, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)

# ---- The smelter, in short ----

def and_false(b: Bool) -> {b && False{} == False{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def mseek_no(ks: +List<Which>, +k: Nat, +turn: Nat, +late: Bool) -> {mseek(ks, k, turn, late, False{}) == None{} : Maybe<&2, Nat>}:
  match ks:
    case Nil{}:
      {==}
    case Con{N1{}, r}:
      mseek_no(r, 1n+k, turn, late)
    case Con{N2{}, r}:
      mseek_no(r, 1n+k, turn, late)
    case Con{N3{}, +r}:
      %Equal.sym(Bool, Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && False{}, False{}, and_false(Bool.not(Bool.xor(Nat.is_le(turn, k), late)))) :
        {mpick(_, k, mseek(r, 1n+k, turn, late, False{})) == None{} : Maybe<&2, Nat>}
      mseek_no(r, 1n+k, turn, late)
    case Con{N4{}, r}:
      mseek_no(r, 1n+k, turn, late)

def mscan_no(+ks: +List<Which>, +turn: Nat) -> {mscan(ks, turn, False{}) == None{} : Maybe<&2, Nat>}:
  %Equal.sym(Maybe<&2, Nat>, mseek(ks, 0n, turn, True{}, False{}), None{}, mseek_no(ks, 0n, turn, True{})) :
    {mor(_, mseek(ks, 0n, turn, False{}, False{})) == None{} : Maybe<&2, Nat>}
  mseek_no(ks, 0n, turn, False{})

def sentz(x: Maybe<&2, Nat>, w: B.Work) -> Maybe<&2, B.Sent>:
  match x:
    case None{}:
      None{}
    case Some{k}:
      Some{B.Sent{1n+k, M.Silicon{}, w}}

def emit_ok_P0(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == True{} : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.emit(sought(x), parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(x, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P0{}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), True{}, e) :
        {Some{B.Sent{1n+k, M.Silicon{}, B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo3), Nat.is_eq(n3, 60n), Some{3n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, lo3, n3, n5, n6}, done, todo, sold, lost))}} ==
         Some{B.Sent{1n+k, M.Silicon{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P0{}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>}
      {==}

def emit_ok_P1(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == True{} : Bool}, +p: U32, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.emit(sought(x), parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(x, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P1{p}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), True{}, e) :
        {Some{B.Sent{1n+k, M.Silicon{}, B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo3), Nat.is_eq(n3, 60n), Some{3n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6}, done, todo, sold, lost))}} ==
         Some{B.Sent{1n+k, M.Silicon{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P1{p}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>}
      {==}

def emit_ok_P2(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == True{} : Bool}, +p: U32, +q: U32, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.emit(sought(x), parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(x, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P2{p, q}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), True{}, e) :
        {Some{B.Sent{1n+k, M.Silicon{}, B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo3), Nat.is_eq(n3, 60n), Some{3n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6}, done, todo, sold, lost))}} ==
         Some{B.Sent{1n+k, M.Silicon{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P2{p, q}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>}
      {==}

# The smelter offers a silicon: the outlet belt takes it or nobody does.
def unload_eq(open: Bool, +b3: Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == open : Bool}, +ks: +List<Which>, +turn: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.unload(parts(g, fu, near), t, 0n, ways(ks), turn, B.silicon_only(), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(mscan(ks, turn, can3(open, b3)), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}:
  match open:
    case False{}:
      %Equal.sym(Maybe<&2, B.Found>, B.scan(ways(ks), turn, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()), sought(mscan(ks, turn, False{})),
        scan_eq(ks, turn, False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, acc3(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near))) :
        {B.emit(_, parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(mscan(ks, turn, False{}), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, Nat>, mscan(ks, turn, False{}), None{}, mscan_no(ks, turn)) :
        {B.emit(sought(_), parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(mscan(ks, turn, False{}), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, Nat>, mscan(ks, turn, False{}), None{}, mscan_no(ks, turn)) :
        {None{} == sentz(_, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
      {==}
    case True{}:
      match b3:
        case P0{}:
          %Equal.sym(Maybe<&2, B.Found>, B.scan(ways(ks), turn, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()), sought(mscan(ks, turn, True{})),
            scan_eq(ks, turn, True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, lo3, n3, n5, n6, g, fu, near, acc3(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, lo3, n3, n5, n6, e, g, fu, near))) :
            {B.emit(_, parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P0{}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(mscan(ks, turn, True{}), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P0{}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
          emit_ok_P0(mscan(ks, turn, True{}), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, g, fu, near, t, done, todo, sold, lost)
        case P1{+p}:
          %Equal.sym(Maybe<&2, B.Found>, B.scan(ways(ks), turn, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()), sought(mscan(ks, turn, True{})),
            scan_eq(ks, turn, True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6, g, fu, near, acc3(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6, e, g, fu, near))) :
            {B.emit(_, parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P1{p}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(mscan(ks, turn, True{}), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P1{p}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
          emit_ok_P1(mscan(ks, turn, True{}), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, p, g, fu, near, t, done, todo, sold, lost)
        case P2{+p, +q}:
          %Equal.sym(Maybe<&2, B.Found>, B.scan(ways(ks), turn, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()), sought(mscan(ks, turn, True{})),
            scan_eq(ks, turn, True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6, g, fu, near, acc3(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6, e, g, fu, near))) :
            {B.emit(_, parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P2{p, q}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(mscan(ks, turn, True{}), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P2{p, q}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
          emit_ok_P2(mscan(ks, turn, True{}), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, p, q, g, fu, near, t, done, todo, sold, lost)
        case P3{+p, +q, +r}:
          %Equal.sym(Maybe<&2, B.Found>, B.scan(ways(ks), turn, parts(g, fu, near), cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6}), B.plain(0n), B.silicon_only()), sought(mscan(ks, turn, False{})),
            scan_eq(ks, turn, False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6, g, fu, near, acc3(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6, e, g, fu, near))) :
            {B.emit(_, parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(mscan(ks, turn, False{}), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P3{p, q, r}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
          %Equal.sym(Maybe<&2, Nat>, mscan(ks, turn, False{}), None{}, mscan_no(ks, turn)) :
            {B.emit(sought(_), parts(g, fu, near), t, B.plain(0n), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, P3{p, q, r}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(mscan(ks, turn, False{}), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P3{p, q, r}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
          %Equal.sym(Maybe<&2, Nat>, mscan(ks, turn, False{}), None{}, mscan_no(ks, turn)) :
            {None{} == sentz(_, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, pushed(P3{p, q, r}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, B.Sent>}
          {==}

# What the smelter's update changes: its own cell, the outlet belt's items and
# idle ticks, and the update order (a sleeping outlet belt is woken).
type Ov is Data:
  Ov{a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, b3: Pos, n3: Nat, todo: +List<Nat>}

# The silicon goes to the outlet belt (found at place k) or into the buffer.
def mcrafted(x: Maybe<&2, Nat>, a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, b3: Pos, +n3: Nat, todo: +List<Nat>) -> Ov:
  match x:
    case Some{k}:
      Ov{a, s, m, pr, 1n+k, pushed(b3), 0n, M.wake(Nat.is_eq(n3, 60n), 3n, todo)}
    case None{}:
      Ov{a, s, 1n+m, pr, tn, b3, n3, todo}

def mheat(unfinished: Bool, c: Nat, s2: Nat, m: Nat, +p: U32, fu: U32, +tn: Nat, +ks: +List<Which>, open: Bool, +b3: Pos,
  +n3: Nat, todo: +List<Nat>) -> Ov:
  match unfinished:
    case True{}:
      Ov{1n+c, 2n+s2, m, M.within(p), tn, b3, n3, todo}
    case False{}:
      mcrafted(mscan(ks, tn, can3(open, b3)), c, s2, m, M.within((p - fu : U32)), tn, b3, n3, todo)

def mcook(ready: Bool, a: Nat, s: Nat, m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, +ks: +List<Which>, open: Bool, +b3: Pos,
  +n3: Nat, todo: +List<Nat>) -> Ov:
  match ready a s:
    case True{} 1n+c 2n+s2:
      mheat(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), fu, tn, ks, open, b3, n3, todo)
    case _ c s2:
      Ov{c, s2, m, pr, tn, b3, n3, todo}

def mdump(fire: Bool, o: Ov, +ks: +List<Which>, open: Bool) -> Ov:
  match fire:
    case False{}:
      o
    case True{}:
      match o:
        case Ov{a, s, 0n, pr, tn, b3, n3, todo}:
          Ov{a, s, 0n, pr, tn, b3, n3, todo}
        case Ov{a, s, 1n+made, pr, +tn, +b3, +n3, todo}:
          mcrafted(mscan(ks, tn, can3(open, b3)), a, s, made, pr, tn, b3, n3, todo)

# The smelter after its update, before it is put back: the work still holds its old cell.
def moved0(o: Ov, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Moved:
  match o:
    case Ov{a, s, m, pr, tn, b3, n3, todo}:
      B.Moved{B.Smelt{a, s, m, pr, tn}, work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def put0(o: Ov, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Ov{a, s, m, pr, tn, b3, n3, todo}:
      St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 0n <> done, todo, sold, lost}

def settled0(o: Ov, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.settle(0n, moved0(o, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)) == wk(put0(o, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)) : B.Work}:
  match o:
    case Ov{a, s, m, pr, tn, b3, n3, todo}:
      {==}

def crafted_eq(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +b3: Pos, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.crafted(sentz(x, work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)), a, s, m, pr, tn, work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved0(mcrafted(x, a, s, m, pr, tn, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : B.Moved}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      {==}

def dumped_eq(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +b3: Pos, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.dumped(sentz(x, work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)), a, s, m, pr, tn, work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved0(mcrafted(x, a, s, m, pr, tn, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : B.Moved}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      {==}

def heat_eq(unfinished: Bool, +c: Nat, +s2: Nat, +m: Nat, +p: U32, +tn: Nat, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +b3: Pos, +n3: Nat, +open: Bool, +e: {U32.is_le(M.gap(), lo3) == open : Bool},
  +ks: +List<Which>, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.heat(unfinished, c, s2, m, p, fu, tn, parts(g, fu, near), t, 0n, ways(ks), work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved0(mheat(unfinished, c, s2, m, p, fu, tn, ks, open, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : B.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(parts(g, fu, near), t, 0n, ways(ks), tn, B.silicon_only(), work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), sentz(mscan(ks, tn, can3(open, b3)), work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)),
        unload_eq(open, b3, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, ks, tn, g, fu, near, t, done, todo, sold, lost)) :
        {B.crafted(_, c, s2, m, M.within((p - fu : U32)), tn, work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         moved0(mheat(False{}, c, s2, m, p, fu, tn, ks, open, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : B.Moved}
      crafted_eq(mscan(ks, tn, can3(open, b3)), c, s2, m, M.within((p - fu : U32)), tn, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, b3, n3, done, todo, sold, lost)

def cook_eq(ready: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +b3: Pos, +n3: Nat, +open: Bool, +e: {U32.is_le(M.gap(), lo3) == open : Bool},
  +ks: +List<Which>, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.cook(ready, a, s, m, pr, tn, g, fu, parts(g, fu, near), t, 0n, ways(ks), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved0(mcook(ready, a, s, m, pr, tn, g, fu, ks, open, b3, n3, todo), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : B.Moved}:
  match ready:
    case False{}:
      {==}
    case True{}:
      match a:
        case 0n:
          {==}
        case 1n+(+c):
          match s:
            case 0n:
              {==}
            case 1n:
              {==}
            case 2n+(+s2):
              heat_eq(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), tn, 1n+c, 2n+s2, m, pr, tn,
                b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, b3, n3, open, e, ks, g, fu, near, t, done, todo, sold, lost)

def dump_eq(fire: Bool, o: Ov, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +open: Bool, +e: {U32.is_le(M.gap(), lo3) == open : Bool}, +ks: +List<Which>, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.dump(fire, parts(g, fu, near), t, 0n, ways(ks), moved0(o, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)) ==
     moved0(mdump(fire, o, ks, open), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : B.Moved}:
  match fire:
    case False{}:
      {==}
    case True{}:
      match o:
        case Ov{+a, +s, 0n, +pr, +tn, +b3, +n3, +todo}:
          {==}
        case Ov{+a, +s, 1n+made, +pr, +tn, +b3, +n3, +todo}:
          %Equal.sym(Maybe<&2, B.Sent>, B.unload(parts(g, fu, near), t, 0n, ways(ks), tn, B.silicon_only(), work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), sentz(mscan(ks, tn, can3(open, b3)), work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)),
            unload_eq(open, b3, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, ks, tn, g, fu, near, t, done, todo, sold, lost)) :
            {B.dumped(_, a, s, made, pr, tn, work(Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved0(mcrafted(mscan(ks, tn, can3(open, b3)), a, s, made, pr, tn, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : B.Moved}
          dumped_eq(mscan(ks, tn, can3(open, b3)), a, s, made, pr, tn, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, b3, n3, done, todo, sold, lost)

def ready(+t: B.Tick, m: Nat) -> Bool:
  B.warm_of(t) && Nat.is_lt(m, 10n)

# The smelter's update, in short.
def vis0(z: Z, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
      put0(mdump(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), ks, U32.is_le(M.gap(), lo3)),
        b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)

def visit0(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Smelt{a, s, m, pr, tn}}, Some{B.Oven{True{}, g, fu, ways(ks)}}, parts(g, fu, ways(ks)), t, 0n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(vis0(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, todo, sold, lost)) : B.Work}:
  %Equal.sym(B.Moved, B.cook(ready(t, m), a, s, m, pr, tn, g, fu, parts(g, fu, ways(ks)), t, 0n, ways(ks), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
    moved0(mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost),
    cook_eq(ready(t, m), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, b3, n3, U32.is_le(M.gap(), lo3), {==}, ks, g, fu, ways(ks), t, done, todo, sold, lost)) :
    {B.settle(0n, B.dump(B.fire_of(t), parts(g, fu, ways(ks)), t, 0n, ways(ks), _)) == wk(vis0(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, todo, sold, lost)) : B.Work}
  %Equal.sym(B.Moved, B.dump(B.fire_of(t), parts(g, fu, ways(ks)), t, 0n, ways(ks),
      moved0(mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)),
    moved0(mdump(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), ks, U32.is_le(M.gap(), lo3)), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost),
    dump_eq(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, U32.is_le(M.gap(), lo3), {==},
      ks, g, fu, ways(ks), t, done, sold, lost)) :
    {B.settle(0n, _) == wk(vis0(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, todo, sold, lost)) : B.Work}
  settled0(mdump(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), ks, U32.is_le(M.gap(), lo3)), a, s, m, pr, tn,
    b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)

# The feed hands an item to belt 1 when the belt's entrance is open and it holds fewer than three.
def feed_in1.at(open: Bool, +b1: Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo1) == open : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == gave(can3(open, b1), work(Z{a, s, m, pr, tn, pushed(b1), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)) : Maybe<&2, B.Work>}:
  match open:
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo1), False{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, b1), M.Coal{}, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == None{} : Maybe<&2, B.Work>}
      {==}
    case True{}:
      match b1:
        case P0{}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P0{}), M.Coal{}, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, P0{}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(Z{a, s, m, pr, tn, pushed(P0{}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, B.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) :
            {Some{B.stored(B.belt_in(_ && True{}, load(M.Coal{}, P0{}), M.Coal{}, 0, lo1), Nat.is_eq(n1, 60n), Some{1n}, work(Z{a, s, m, pr, tn, P0{}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(Z{a, s, m, pr, tn, pushed(P0{}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, B.Work>}
          {==}
        case P1{+p}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P1{p}), M.Coal{}, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(Z{a, s, m, pr, tn, pushed(P1{p}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, B.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) :
            {Some{B.stored(B.belt_in(_ && True{}, load(M.Coal{}, P1{p}), M.Coal{}, 0, lo1), Nat.is_eq(n1, 60n), Some{1n}, work(Z{a, s, m, pr, tn, P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(Z{a, s, m, pr, tn, pushed(P1{p}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, B.Work>}
          {==}
        case P2{+p, +q}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P2{p, q}), M.Coal{}, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(Z{a, s, m, pr, tn, pushed(P2{p, q}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, B.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) :
            {Some{B.stored(B.belt_in(_ && True{}, load(M.Coal{}, P2{p, q}), M.Coal{}, 0, lo1), Nat.is_eq(n1, 60n), Some{1n}, work(Z{a, s, m, pr, tn, P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(Z{a, s, m, pr, tn, pushed(P2{p, q}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, B.Work>}
          {==}
        case P3{+p, +q, +r}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P3{p, q, r}), M.Coal{}, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == None{} : Maybe<&2, B.Work>}
          {==}

def feed_in1(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == gave(can3(U32.is_le(M.gap(), lo1), b1), work(Z{a, s, m, pr, tn, pushed(b1), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)) : Maybe<&2, B.Work>}:
  feed_in1.at(U32.is_le(M.gap(), lo1), b1, a, s, m, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, done, todo, sold, lost)

# The feed hands an item to belt 2 when the belt's entrance is open and it holds fewer than three.
def feed_in2.at(open: Bool, +b2: Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo2) == open : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == gave(can3(open, b2), work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(b2), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)) : Maybe<&2, B.Work>}:
  match open:
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo2), False{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, b2), M.Sand{}, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == None{} : Maybe<&2, B.Work>}
      {==}
    case True{}:
      match b2:
        case P0{}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P0{}), M.Sand{}, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P0{}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(P0{}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, B.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) :
            {Some{B.stored(B.belt_in(_ && True{}, load(M.Sand{}, P0{}), M.Sand{}, 0, lo2), Nat.is_eq(n2, 60n), Some{2n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P0{}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(P0{}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, B.Work>}
          {==}
        case P1{+p}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P1{p}), M.Sand{}, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P1{p}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(P1{p}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, B.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) :
            {Some{B.stored(B.belt_in(_ && True{}, load(M.Sand{}, P1{p}), M.Sand{}, 0, lo2), Nat.is_eq(n2, 60n), Some{2n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P1{p}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(P1{p}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, B.Work>}
          {==}
        case P2{+p, +q}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P2{p, q}), M.Sand{}, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(P2{p, q}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, B.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) :
            {Some{B.stored(B.belt_in(_ && True{}, load(M.Sand{}, P2{p, q}), M.Sand{}, 0, lo2), Nat.is_eq(n2, 60n), Some{2n}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(P2{p, q}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, B.Work>}
          {==}
        case P3{+p, +q, +r}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P3{p, q, r}), M.Sand{}, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == None{} : Maybe<&2, B.Work>}
          {==}

def feed_in2(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == gave(can3(U32.is_le(M.gap(), lo2), b2), work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(b2), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)) : Maybe<&2, B.Work>}:
  feed_in2.at(U32.is_le(M.gap(), lo2), b2, a, s, m, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, done, todo, sold, lost)

# ---- A feed's six rounds, in short ----

# Backlog, items placed, the belt's items and idle ticks, the update order.
type Fd is Data:
  Fd{level: Nat, count: Nat, b: Pos, n: Nat, todo: +List<Nat>}

def mfed(ok: Bool, k: Nat, level: Nat, unit: Nat, count: Nat, b: Pos, +n: Nat, todo: +List<Nat>) -> Fd:
  match ok:
    case True{}:
      Fd{Nat.sub(level, unit), 1n+count, pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), k, todo)}
    case False{}:
      Fd{level, count, b, n, todo}

def mfill.go(rounds: Nat, +k: Nat, +open: Bool, +unit: Nat, f: Fd) -> Fd:
  match rounds:
    case 0n:
      f
    case 1n+p:
      match f:
        case Fd{+level, count, +b, n, todo}:
          mfill.go(p, k, open, unit, mfed(Nat.is_le(unit, level) && can3(open, b), k, level, unit, count, b, n, todo))

def mcap(unit: Nat, f: Fd) -> Fd:
  match f:
    case Fd{level, count, b, n, todo}:
      Fd{Nat.min(level, Nat.mul(5n, unit)), count, b, n, todo}

def mfill(+k: Nat, +open: Bool, +num: Nat, +unit: Nat, level: Nat, b: Pos, n: Nat, todo: +List<Nat>) -> Fd:
  mcap(unit, mfill.go(6n, k, open, unit, Fd{Nat.add(num, level), 0n, b, n, todo}))

def fill_of1(f: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Fill:
  match f:
    case Fd{level, count, b, n, todo}:
      B.Fill{level, count, work(Z{a, s, m, pr, tn, b, lo1, n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def fed_gave1(c: Bool, +level: Nat, +unit: Nat, +count: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fed(gave(c, work(Z{a, s, m, pr, tn, pushed(b1), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)), level, unit, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of1(mfed(c, 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def fed1(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fed(B.ripe_give(ripe, parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), level, unit, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of1(mfed(ripe && can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(can3(U32.is_le(M.gap(), lo1), b1), work(Z{a, s, m, pr, tn, pushed(b1), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)), feed_in1(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, done, todo, sold, lost)) :
        {B.fed(_, level, unit, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         fill_of1(mfed(can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}
      fed_gave1(can3(U32.is_le(M.gap(), lo1), b1), level, unit, count, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def fillgo1(n: Nat, f: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fill.go(n, parts(g, fu, near), t, Some{1n}, Game.East{}, 5n, unit, M.Coal{}, fill_of1(f, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost)) ==
     fill_of1(mfill.go(n, 1n, U32.is_le(M.gap(), lo1), unit, f), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match f:
        case Fd{+level, +count, +b1, +n1, +todo}:
          %Equal.sym(B.Fill, B.fed(B.ripe_give(Nat.is_le(unit, level), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), M.Coal{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), level, unit, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            fill_of1(mfed(Nat.is_le(unit, level) && can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost),
            fed1(Nat.is_le(unit, level), level, unit, count, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, done, todo, sold, lost)) :
            {B.fill.go(p, parts(g, fu, near), t, Some{1n}, Game.East{}, 5n, unit, M.Coal{}, _) == fill_of1(mfill.go(p, 1n, U32.is_le(M.gap(), lo1), unit, mfed(Nat.is_le(unit, level) && can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo)), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}
          fillgo1(p, mfed(Nat.is_le(unit, level) && can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, unit, done, sold, lost)

def capped1(f: Fd, +unit: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.capped(unit, fill_of1(f, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost)) == fill_of1(mcap(unit, f), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  match f:
    case Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fill1(+rate: R.Rate, +level: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fill(B.Feed{Some{1n}, Game.East{}, 5n, M.Coal{}, rate}, parts(g, fu, near), t, level, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of1(mfill(1n, U32.is_le(M.gap(), lo1), R.num(rate), R.den(rate), level, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(B.Fill, B.fill.go(6n, parts(g, fu, near), t, Some{1n}, Game.East{}, 5n, unit, M.Coal{}, fill_of1(Fd{Nat.add(R.num(rate), level), 0n, b1, n1, todo}, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost)),
    fill_of1(mfill.go(6n, 1n, U32.is_le(M.gap(), lo1), unit, Fd{Nat.add(R.num(rate), level), 0n, b1, n1, todo}), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost),
    fillgo1(6n, Fd{Nat.add(R.num(rate), level), 0n, b1, n1, todo}, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, unit, done, sold, lost)) :
    {B.capped(unit, _) == fill_of1(mfill(1n, U32.is_le(M.gap(), lo1), R.num(rate), unit, level, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}
  capped1(mfill.go(6n, 1n, U32.is_le(M.gap(), lo1), unit, Fd{Nat.add(R.num(rate), level), 0n, b1, n1, todo}), unit, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost)

def fill_of2(f: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Fill:
  match f:
    case Fd{level, count, b, n, todo}:
      B.Fill{level, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b, lo2, n, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def fed_gave2(c: Bool, +level: Nat, +unit: Nat, +count: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fed(gave(c, work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(b2), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)), level, unit, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of2(mfed(c, 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def fed2(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fed(B.ripe_give(ripe, parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), level, unit, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of2(mfed(ripe && can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(can3(U32.is_le(M.gap(), lo2), b2), work(Z{a, s, m, pr, tn, b1, lo1, n1, pushed(b2), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)), feed_in2(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, done, todo, sold, lost)) :
        {B.fed(_, level, unit, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         fill_of2(mfed(can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}
      fed_gave2(can3(U32.is_le(M.gap(), lo2), b2), level, unit, count, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def fillgo2(n: Nat, f: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fill.go(n, parts(g, fu, near), t, Some{2n}, Game.East{}, 6n, unit, M.Sand{}, fill_of2(f, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost)) ==
     fill_of2(mfill.go(n, 2n, U32.is_le(M.gap(), lo2), unit, f), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match f:
        case Fd{+level, +count, +b2, +n2, +todo}:
          %Equal.sym(B.Fill, B.fed(B.ripe_give(Nat.is_le(unit, level), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), M.Sand{}, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), level, unit, count, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            fill_of2(mfed(Nat.is_le(unit, level) && can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost),
            fed2(Nat.is_le(unit, level), level, unit, count, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, done, todo, sold, lost)) :
            {B.fill.go(p, parts(g, fu, near), t, Some{2n}, Game.East{}, 6n, unit, M.Sand{}, _) == fill_of2(mfill.go(p, 2n, U32.is_le(M.gap(), lo2), unit, mfed(Nat.is_le(unit, level) && can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo)), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}
          fillgo2(p, mfed(Nat.is_le(unit, level) && can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, g, fu, near, t, unit, done, sold, lost)

def capped2(f: Fd, +unit: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.capped(unit, fill_of2(f, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost)) == fill_of2(mcap(unit, f), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  match f:
    case Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fill2(+rate: R.Rate, +level: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fill(B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, rate}, parts(g, fu, near), t, level, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(rate), R.den(rate), level, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(B.Fill, B.fill.go(6n, parts(g, fu, near), t, Some{2n}, Game.East{}, 6n, unit, M.Sand{}, fill_of2(Fd{Nat.add(R.num(rate), level), 0n, b2, n2, todo}, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost)),
    fill_of2(mfill.go(6n, 2n, U32.is_le(M.gap(), lo2), unit, Fd{Nat.add(R.num(rate), level), 0n, b2, n2, todo}), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost),
    fillgo2(6n, Fd{Nat.add(R.num(rate), level), 0n, b2, n2, todo}, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, g, fu, near, t, unit, done, sold, lost)) :
    {B.capped(unit, _) == fill_of2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(rate), unit, level, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : B.Fill}
  capped2(mfill.go(6n, 2n, U32.is_le(M.gap(), lo2), unit, Fd{Nat.add(R.num(rate), level), 0n, b2, n2, todo}), unit, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost)

# ---- The update loop, in short ----

def mvis(i: Nat, z: Z, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match i:
    case 0n:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          vis0(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, todo, sold, lost)
    case 1n:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          vis1(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 2n:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          vis2(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 3n:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          vis3(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 4n:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, todo, sold, lost}
    case 5n:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          vis5(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 6n:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          vis6(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 7n:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, todo, sold, lost}
    case 8n+(+j):
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+j) <> done, todo, sold, True{}}

def mrun(fuel: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, st: St) -> St:
  match fuel:
    case 0n:
      match st:
        case St{z, done, Nil{}, sold, lost}:
          St{z, done, Nil{}, sold, lost}
        case St{z, done, todo, sold, lost}:
          St{z, done, todo, sold, True{}}
    case 1n+f:
      match st:
        case St{z, done, Nil{}, sold, lost}:
          St{z, done, Nil{}, sold, lost}
        case St{z, done, Con{i, rest}, sold, lost}:
          mrun(f, ks, g, fu, t, mvis(i, z, ks, g, fu, t, done, rest, sold, lost))

# The model's update loop on the 4x2 is the short loop, for every order and fuel.
def run_eq(fuel: Nat, st: St, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick) ->
    {B.run(fuel, parts(g, fu, ways(ks)), t, wk(st)) == wk(mrun(fuel, ks, g, fu, t, st)) : B.Work}:
  match fuel:
    case 0n:
      match st:
        case St{z, done, todo, sold, lost}:
          match todo:
            case Nil{}:
              {==}
            case Con{i, rest}:
              {==}
    case 1n+(+f):
      match st:
        case St{z, +done, todo, +sold, +lost}:
          match z:
            case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
              match todo:
                case Nil{}:
                  {==}
                case Con{i, +rest}:
                  match i:
                    case 0n:
                      %Equal.sym(B.Work, B.visit(Some{B.Smelt{a, s, m, pr, tn}}, Some{B.Oven{True{}, g, fu, ways(ks)}}, parts(g, fu, ways(ks)), t, 0n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(vis0(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, rest, sold, lost)), visit0(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, vis0(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, rest, sold, lost))) : B.Work}
                      run_eq(f, vis0(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, rest, sold, lost), ks, g, fu, t)
                    case 1n:
                      %Equal.sym(B.Work, B.visit(Some{B.Belt{load(M.Coal{}, b1), lo1, n1}}, Some{belt(Some{0n})}, parts(g, fu, ways(ks)), t, 1n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(vis1(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit1(b1, a, s, m, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, vis1(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : B.Work}
                      run_eq(f, vis1(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 2n:
                      %Equal.sym(B.Work, B.visit(Some{B.Belt{load(M.Sand{}, b2), lo2, n2}}, Some{belt(Some{0n})}, parts(g, fu, ways(ks)), t, 2n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(vis2(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit2(b2, a, s, m, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, vis2(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : B.Work}
                      run_eq(f, vis2(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 3n:
                      %Equal.sym(B.Work, B.visit(Some{B.Belt{load(M.Silicon{}, b3), lo3, n3}}, Some{belt(Some{7n})}, parts(g, fu, ways(ks)), t, 3n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(vis3(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit3(b3, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, g, fu, ways(ks), t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, vis3(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : B.Work}
                      run_eq(f, vis3(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 4n:
                      %Equal.sym(B.Work, B.visit(Some{B.Still{}}, Some{B.Fixed{}}, parts(g, fu, ways(ks)), t, 4n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, rest, sold, lost}), visit4(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, rest, sold, lost})) : B.Work}
                      run_eq(f, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, rest, sold, lost}, ks, g, fu, t)
                    case 5n:
                      %Equal.sym(B.Work, B.visit(Some{B.Belt{M.Empty{}, M.one(), n5}}, Some{belt(Some{1n})}, parts(g, fu, ways(ks)), t, 5n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(vis5(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit5(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, vis5(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : B.Work}
                      run_eq(f, vis5(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 6n:
                      %Equal.sym(B.Work, B.visit(Some{B.Belt{M.Empty{}, M.one(), n6}}, Some{belt(Some{2n})}, parts(g, fu, ways(ks)), t, 6n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(vis6(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit6(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, vis6(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : B.Work}
                      run_eq(f, vis6(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 7n:
                      %Equal.sym(B.Work, B.visit(Some{B.Still{}}, Some{B.Sink{}}, parts(g, fu, ways(ks)), t, 7n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, rest, sold, lost}), visit7(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, rest, sold, lost})) : B.Work}
                      run_eq(f, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, rest, sold, lost}, ks, g, fu, t)
                    case 8n+(+j):
                      %Equal.sym(B.Work, B.visit(None{}, None{}, parts(g, fu, ways(ks)), t, (8n+j), work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+j) <> done, rest, sold, True{}}), visit8(j, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, done, rest, sold, lost)) :
                        {B.run(f, parts(g, fu, ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+j) <> done, rest, sold, True{}})) : B.Work}
                      run_eq(f, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+j) <> done, rest, sold, True{}}, ks, g, fu, t)

# ---- One tick of the 4x2, in short ----

# The whole state: the short cells, the update order, the two backlogs, the
# clock, whether power is on yet, and the fault flag.
type U is Data:
  U{z: Z, order: +List<Nat>, l1: Nat, l2: Nat, clock: Nat, warm: Bool, fault: Bool}

def state(u: U) -> B.State:
  match u:
    case U{z, order, l1, l2, clock, warm, fault}:
      B.State{cells(z), order, [l1, l2], clock, warm, fault}

# A tick's result: the new state, silicon sold, coal and sand taken in.
type Tk is Data:
  Tk{u: U, sold: Nat, coal: Nat, sand: Nat}

def fault_of(u: U) -> Bool:
  match u:
    case U{z, order, l1, l2, clock, warm, fault}:
      fault

def after_of(k: Tk) -> B.After:
  match k:
    case Tk{+u, sold, coal, sand}:
      B.After{state(u), M.Report{M.deliver(fault_of(u), sold), coal, sand}}

def feeds2(r1: R.Rate, r2: R.Rate) -> +List<B.Feed>:
  [B.Feed{Some{1n}, Game.East{}, 5n, M.Coal{}, r1}, B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, r2}]

def mt3(st: St, lv1: Nat, lv2: Nat, c1: Nat, c2: Nat, now: Nat, fault: Bool) -> Tk:
  match st:
    case St{z, done, todo, sold, lost}:
      Tk{U{z, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold, c1, c2}

def mt2(f2: Fd, lv1: Nat, c1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, now: Nat, fault: Bool) -> Tk:
  match f2:
    case Fd{level, count, b2, n2, todo}:
      mt3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)

def mt1(f1: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +r2: R.Rate, l2: Nat, +t: B.Tick, now: Nat, fault: Bool) -> Tk:
  match f1:
    case Fd{level, count, b1, n1, todo}:
      mt2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), level, count, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault)

def mtick(+ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, u: U) -> Tk:
  match u:
    case U{z, order, l1, l2, +clock, warm, fault}:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          mt1(mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r2, l2, B.tick_of(B.later(clock), warm), B.later(clock), fault)

def or_false(b: Bool) -> {b || False{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def tick3(st: St, +lv1: Nat, +lv2: Nat, +c1: Nat, +c2: Nat, +r1: R.Rate, +r2: R.Rate, +now: Nat, +fault: Bool) ->
    {B.close(B.Pour{[lv1, lv2], c1, c2, wk(st)}, now, fault) == after_of(mt3(st, lv1, lv2, c1, c2, now, fault)) : B.After}:
  match st:
    case St{z, +done, +todo, +sold, +lost}:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          %Equal.sym(Bool, lost || False{}, lost, or_false(lost)) :
            {B.finish(fault || _, cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), List.reverse.go(&2, Nat, done, todo), [lv1, lv2], now, sold, c1, c2) ==
             after_of(Tk{U{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold, c1, c2}) : B.After}
          {==}

def tick2(f2: Fd, +lv1: Nat, +c1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +t: B.Tick, +now: Nat,
  +fault: Bool, +wold: B.Work) ->
    {B.close(B.ran(parts(g, fu, ways(ks)), t, B.absorb(fill_of2(f2, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}), B.Pour{[lv1], c1, 0n, wold}, M.Sand{})), now, fault) ==
     after_of(mt2(f2, lv1, c1, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault)) : B.After}:
  match f2:
    case Fd{+level, +count, +b2, +n2, +todo}:
      %Equal.sym(B.Work, B.run(32n, parts(g, fu, ways(ks)), t, wk(St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}})), wk(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}})), run_eq(32n, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}, ks, g, fu, t)) :
        {B.close(B.Pour{[lv1, level], c1, count, _}, now, fault) == after_of(mt3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)) : B.After}
      tick3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, r1, r2, now, fault)

def tick1(f1: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +l2: Nat, +t: B.Tick, +now: Nat,
  +fault: Bool, +wold: B.Work) ->
    {B.close(B.ran(parts(g, fu, ways(ks)), t, B.pour([B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, r2}], parts(g, fu, ways(ks)), t, [l2],
       B.absorb(fill_of1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}), B.Pour{Nil{}, 0n, 0n, wold}, M.Coal{}))), now, fault) ==
     after_of(mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r2, l2, t, now, fault)) : B.After}:
  match f1:
    case Fd{+level, +count, +b1, +n1, +todo}:
      %Equal.sym(B.Fill, B.fill(B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, r2}, parts(g, fu, ways(ks)), t, l2, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{})), fill_of2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}),
        fill2(r2, l2, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, Nil{}, todo, 0n, False{})) :
        {B.close(B.ran(parts(g, fu, ways(ks)), t, B.absorb(_, B.Pour{[level], count, 0n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{})}, M.Sand{})), now, fault) ==
         after_of(mt2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), level, count, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault)) : B.After}
      tick2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), level, count, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, r1, r2, t, now, fault, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}))

# One tick of the model on the 4x2 is one tick of the short machine: for every
# neighbour order ks, craft clock (g, fu), supply (r1, r2) and state.
def tick_eq(u: U, +ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate) ->
    {B.tick(B.Plant{parts(g, fu, ways(ks)), feeds2(r1, r2)}, state(u)) == after_of(mtick(ks, g, fu, r1, r2, u)) : B.After}:
  match u:
    case U{z, +order, +l1, +l2, +clock, +warm, +fault}:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          +now = {B.later(clock) : Nat}
          +t = {B.tick_of(now, warm) : B.Tick}
          %Equal.sym(B.Fill, B.fill(B.Feed{Some{1n}, Game.East{}, 5n, M.Coal{}, r1}, parts(g, fu, ways(ks)), t, l1, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, order, 0n, False{})), fill_of1(mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}),
            fill1(r1, l1, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, Nil{}, order, 0n, False{})) :
            {B.close(B.ran(parts(g, fu, ways(ks)), t, B.pour([B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, r2}], parts(g, fu, ways(ks)), t, [l2], B.absorb(_, B.Pour{Nil{}, 0n, 0n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, order, 0n, False{})}, M.Coal{}))), now, fault) ==
             after_of(mt1(mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r2, l2, t, now, fault)) : B.After}
          tick1(mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r1, r2, l2, t, now, fault, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, order, 0n, False{}))

# ---- Every luck gives an order of the smelter's four neighbours ----

def nth_w(ks: +List<Which>, n: Nat) -> Maybe<&2, Which>:
  match ks:
    case Nil{}:
      None{}
    case Con{h, Nil{}}:
      Some{h}
    case Con{h, t}:
      match n:
        case 0n:
          Some{h}
        case 1n+p:
          nth_w(t, p)

def drop_w(ks: +List<Which>, n: Nat) -> +List<Which>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{h, Nil{}}:
      Nil{}
    case Con{h, t}:
      match n:
        case 0n:
          t
        case 1n+p:
          h <> drop_w(t, p)

def cons_w(w: Maybe<&2, Which>, ks: +List<Which>) -> +List<Which>:
  match w:
    case None{}:
      ks
    case Some{x}:
      x <> ks

def perm(codes: +List<Nat>, +ks: +List<Which>) -> +List<Which>:
  match codes:
    case Nil{}:
      ks
    case Con{+c, cs}:
      cons_w(nth_w(ks, c), perm(cs, drop_w(ks, c)))

def mway(w: Maybe<&2, Which>) -> Maybe<&2, B.Way>:
  match w:
    case None{}:
      None{}
    case Some{k}:
      Some{wayk(k)}

def nth_ways(r: +List<Which>, n: Nat, +k: Which) -> {B.nth(ways(k <> r), n) == mway(nth_w(k <> r, n)) : Maybe<&2, B.Way>}:
  match r:
    case Nil{}:
      {==}
    case Con{k2, r2}:
      match n:
        case 0n:
          {==}
        case 1n+p:
          nth_ways(r2, p, k2)

def drop_ways(r: +List<Which>, n: Nat, +k: Which) -> {B.drop(ways(k <> r), n) == ways(drop_w(k <> r, n)) : +List<B.Way>}:
  match r:
    case Nil{}:
      {==}
    case Con{+k2, +r2}:
      match n:
        case 0n:
          {==}
        case 1n+(+p):
          %Equal.sym(+List<B.Way>, B.drop(ways(k2 <> r2), p), ways(drop_w(k2 <> r2, p)), drop_ways(r2, p, k2)) :
            {wayk(k) <> _ == wayk(k) <> ways(drop_w(k2 <> r2, p)) : +List<B.Way>}
          {==}

def cons_ways(x: Maybe<&2, Which>, +ys: +List<Which>) -> {B.cons_way(mway(x), ways(ys)) == ways(cons_w(x, ys)) : +List<B.Way>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      {==}

# permute on the smelter's ways is perm on their names.
def perm_ways(cs: +List<Nat>, ks: +List<Which>) -> {B.permute(cs, ways(ks)) == ways(perm(cs, ks)) : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      match ks:
        case Nil{}:
          perm_ways(r, Nil{})
        case Con{+k, +t}:
          %Equal.sym(Maybe<&2, B.Way>, B.nth(ways(k <> t), c), mway(nth_w(k <> t, c)), nth_ways(t, c, k)) :
            {B.cons_way(_, B.permute(r, B.drop(ways(k <> t), c))) == ways(cons_w(nth_w(k <> t, c), perm(r, drop_w(k <> t, c)))) : +List<B.Way>}
          %Equal.sym(+List<B.Way>, B.drop(ways(k <> t), c), ways(drop_w(k <> t, c)), drop_ways(t, c, k)) :
            {B.cons_way(mway(nth_w(k <> t, c)), B.permute(r, _)) == ways(cons_w(nth_w(k <> t, c), perm(r, drop_w(k <> t, c)))) : +List<B.Way>}
          %Equal.sym(+List<B.Way>, B.permute(r, ways(drop_w(k <> t, c))), ways(perm(r, drop_w(k <> t, c))), perm_ways(r, drop_w(k <> t, c))) :
            {B.cons_way(mway(nth_w(k <> t, c)), _) == ways(cons_w(nth_w(k <> t, c), perm(r, drop_w(k <> t, c)))) : +List<B.Way>}
          cons_ways(nth_w(k <> t, c), perm(r, drop_w(k <> t, c)))

# The outlet belt stays among the neighbours.
def is3(k: Which) -> Bool:
  match k:
    case N3{}:
      True{}
    case o:
      False{}

def has3(ks: +List<Which>) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{k, r}:
      is3(k) || has3(r)

def hit(x: Maybe<&2, Which>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{k}:
      is3(k)

def or_true(b: Bool) -> M.Yes(b || True{}):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def picked(r: +List<Which>, n: Nat, k: Which, h: M.Yes(has3(k <> r))) -> M.Yes(hit(nth_w(k <> r, n)) || has3(drop_w(k <> r, n))):
  match r:
    case Nil{}:
      h
    case Con{+k2, +r2}:
      match n:
        case 0n:
          h
        case 1n+(+p):
          match k:
            case N1{}:
              picked(r2, p, k2, h)
            case N2{}:
              picked(r2, p, k2, h)
            case N3{}:
              or_true(hit(nth_w(k2 <> r2, p)))
            case N4{}:
              picked(r2, p, k2, h)

def kept3(x: Maybe<&2, Which>, +ys: +List<Which>, +zs: +List<Which>, a: M.Yes(hit(x) || has3(ys)),
  ih: M.Yes(has3(ys)) -> M.Yes(has3(zs))) -> M.Yes(has3(cons_w(x, zs))):
  match x:
    case None{}:
      ih(a)
    case Some{N1{}}:
      ih(a)
    case Some{N2{}}:
      ih(a)
    case Some{N3{}}:
      {==}
    case Some{N4{}}:
      ih(a)

def perm_has3(cs: +List<Nat>, ks: +List<Which>, h: M.Yes(has3(ks))) -> M.Yes(has3(perm(cs, ks))):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      match ks:
        case Nil{}:
          perm_has3(r, Nil{}, h)
        case Con{+k, +t}:
          kept3(nth_w(k <> t, c), drop_w(k <> t, c), perm(r, drop_w(k <> t, c)), picked(t, c, k, h),
            h2 => perm_has3(r, drop_w(k <> t, c), h2))

def is_some(x: Maybe<&2, Nat>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{k}:
      True{}

def pick_either(b: Bool, k: Nat, x: Maybe<&2, Nat>, y: Maybe<&2, Nat>) ->
    M.Yes(is_some(mpick(Bool.not(Bool.xor(b, True{})) && True{}, k, x)) || is_some(mpick(Bool.not(Bool.xor(b, False{})) && True{}, k, y))):
  match b:
    case True{}:
      {==}
    case False{}:
      or_true(is_some(x))

def seek_some(ks: +List<Which>, +k: Nat, +turn: Nat, h: M.Yes(has3(ks))) ->
    M.Yes(is_some(mseek(ks, k, turn, True{}, True{})) || is_some(mseek(ks, k, turn, False{}, True{}))):
  match ks:
    case Nil{}:
      h
    case Con{N1{}, r}:
      seek_some(r, 1n+k, turn, h)
    case Con{N2{}, r}:
      seek_some(r, 1n+k, turn, h)
    case Con{N3{}, +r}:
      pick_either(Nat.is_le(turn, k), k, mseek(r, 1n+k, turn, True{}, True{}), mseek(r, 1n+k, turn, False{}, True{}))
    case Con{N4{}, r}:
      seek_some(r, 1n+k, turn, h)

def mor_some(x: Maybe<&2, Nat>, y: Maybe<&2, Nat>, h: M.Yes(is_some(x) || is_some(y))) -> M.Yes(is_some(mor(x, y))):
  match x:
    case Some{k}:
      {==}
    case None{}:
      h

# With the outlet belt among the neighbours, an open belt is always found.
def scan_some(+ks: +List<Which>, +turn: Nat, h: M.Yes(has3(ks))) -> M.Yes(is_some(mscan(ks, turn, True{}))):
  mor_some(mseek(ks, 0n, turn, True{}, True{}), mseek(ks, 0n, turn, False{}, True{}), seek_some(ks, 0n, turn, h))

# ---- The short machine and the model, side by side ----

# What stays fixed: the neighbour order, the craft clock's gain and full mark,
# the two supplies per tick.
type Env is Data:
  Env{ks: +List<Which>, g: U32, fu: U32, r1: R.Rate, r2: R.Rate}

type Run is Data:
  Run{e: Env, u: U}

def u_of(k: Tk) -> U:
  match k:
    case Tk{u, sold, coal, sand}:
      u

def mstep(x: Run) -> Run:
  match x:
    case Run{Env{+ks, +g, +fu, +r1, +r2}, +u}:
      Run{Env{ks, g, fu, r1, r2}, u_of(mtick(ks, g, fu, r1, r2, u))}

# The model's state for a state of the short machine.
def emb(x: Run) -> B.Live:
  match x:
    case Run{Env{ks, g, fu, r1, r2}, u}:
      B.Live{B.Plant{parts(g, fu, ways(ks)), feeds2(r1, r2)}, state(u)}

def after_tk(k: Tk, +m: B.Plant) -> {B.after(m, after_of(k)) == B.Live{m, state(u_of(k))} : B.Live}:
  match k:
    case Tk{u, sold, coal, sand}:
      {==}

# A step of the model is a step of the short machine.
def step_eq(+x: Run) -> {B.step(emb(x)) == emb(mstep(x)) : B.Live}:
  match x:
    case Run{Env{+ks, +g, +fu, +r1, +r2}, +u}:
      %Equal.sym(B.After, B.tick(B.Plant{parts(g, fu, ways(ks)), feeds2(r1, r2)}, state(u)), after_of(mtick(ks, g, fu, r1, r2, u)), tick_eq(u, ks, g, fu, r1, r2)) :
        {B.after(B.Plant{parts(g, fu, ways(ks)), feeds2(r1, r2)}, _) == B.Live{B.Plant{parts(g, fu, ways(ks)), feeds2(r1, r2)}, state(u_of(mtick(ks, g, fu, r1, r2, u)))} : B.Live}
      after_tk(mtick(ks, g, fu, r1, r2, u), B.Plant{parts(g, fu, ways(ks)), feeds2(r1, r2)})

def all4() -> +List<Which>:
  [N1{}, N2{}, N3{}, N4{}]

# The order a luck gives the smelter's neighbours.
def order_of(l: B.Luck) -> +List<Which>:
  match l:
    case B.Luck{o, u}:
      perm(B.row_at(o, 0n), all4())

def order_has3(l: B.Luck) -> M.Yes(has3(order_of(l))):
  match l:
    case B.Luck{o, u}:
      perm_has3(B.row_at(o, 0n), all4(), {==})

def gain_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      13421773
    case M.Nominal{}:
      1

def full_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      M.one()
    case M.Nominal{}:
      40

def z0() -> Z:
  Z{0n, 0n, 0n, 0, 0n, P0{}, M.one(), 0n, P0{}, M.one(), 0n, P0{}, M.one(), 0n, 0n, 0n}

def u0() -> U:
  U{z0(), [0n, 1n, 2n, 3n, 5n, 6n, 7n], 0n, 0n, 0n, False{}, False{}}

def run0(+t: M.Timing, l: B.Luck, cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> Run:
  Run{Env{order_of(l), gain_of(t), full_of(t), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})}, u0()}

def plant_eq(t: M.Timing, l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) ->
    {plant(t, near_of(l), feeds(cn, cd, sn, sd)) ==
     B.Plant{parts(gain_of(t), full_of(t), ways(order_of(l))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}))} : B.Plant}:
  match t:
    case M.Float{}:
      match l:
        case B.Luck{+o, u}:
          %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 0n), ways(all4())), ways(perm(B.row_at(o, 0n), all4())), perm_ways(B.row_at(o, 0n), all4())) :
            {plant(M.Float{}, _, feeds(cn, cd, sn, sd)) ==
             B.Plant{parts(13421773, M.one(), ways(perm(B.row_at(o, 0n), all4()))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}))} : B.Plant}
          {==}
    case M.Nominal{}:
      match l:
        case B.Luck{+o, u}:
          %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 0n), ways(all4())), ways(perm(B.row_at(o, 0n), all4())), perm_ways(B.row_at(o, 0n), all4())) :
            {plant(M.Nominal{}, _, feeds(cn, cd, sn, sd)) ==
             B.Plant{parts(1, 40, ways(perm(B.row_at(o, 0n), all4()))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}))} : B.Plant}
          {==}

def started(l: B.Luck, cn: Nat, cd: Nat, sn: Nat, sd: Nat) ->
    {B.start(B.site(p4x2(cn, cd, sn, sd)), l, Bool.not(B.placed(p4x2(cn, cd, sn, sd)))) == state(u0()) : B.State}:
  match l:
    case B.Luck{o, u}:
      {==}

# The model's start state for the 4x2, for every timing, luck and supply.
def init_eq(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) ->
    {B.init(B.Job{p4x2(cn, cd, sn, sd), t, l}) == emb(run0(t, l, cn, cd, sn, sd)) : B.Live}:
  %Equal.sym(B.Plant, B.compile(B.Job{p4x2(cn, cd, sn, sd), t, l}), plant(t, near_of(l), feeds(cn, cd, sn, sd)), compiled(t, l, cn, cd, sn, sd)) :
    {B.Live{_, B.start(B.site(p4x2(cn, cd, sn, sd)), l, Bool.not(B.placed(p4x2(cn, cd, sn, sd))))} == emb(run0(t, l, cn, cd, sn, sd)) : B.Live}
  %Equal.sym(B.Plant, plant(t, near_of(l), feeds(cn, cd, sn, sd)),
    B.Plant{parts(gain_of(t), full_of(t), ways(order_of(l))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}))},
    plant_eq(t, l, cn, cd, sn, sd)) :
    {B.Live{_, B.start(B.site(p4x2(cn, cd, sn, sd)), l, Bool.not(B.placed(p4x2(cn, cd, sn, sd))))} == emb(run0(t, l, cn, cd, sn, sd)) : B.Live}
  %Equal.sym(B.State, B.start(B.site(p4x2(cn, cd, sn, sd)), l, Bool.not(B.placed(p4x2(cn, cd, sn, sd)))), state(u0()), started(l, cn, cd, sn, sd)) :
    {B.Live{B.Plant{parts(gain_of(t), full_of(t), ways(order_of(l))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}))}, _} ==
     emb(run0(t, l, cn, cd, sn, sd)) : B.Live}
  {==}

# ---- The dial of P8 for the tick model ----

# The craft progress of every smelter, in the order of the site.
def clocks(cells: +List<B.Cell>) -> +List<U32>:
  match cells:
    case Nil{}:
      Nil{}
    case Con{B.Smelt{coal, sand, made, progress, turn}, r}:
      progress <> clocks(r)
    case Con{o, r}:
      clocks(r)

def dial(x: B.Live) -> T.Dial:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      T.Dial{fault, clocks(cells)}

def mdial(x: Run) -> T.Dial:
  match x:
    case Run{e, U{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, fault}}:
      T.Dial{fault, [pr]}

def dial_emb(x: Run) -> {dial(emb(x)) == mdial(x) : T.Dial}:
  match x:
    case Run{Env{ks, g, fu, r1, r2}, U{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, fault}}:
      {==}

def work_same(+x: Run) -> {T.work_on(~B.Live, ~B.step, ~dial, emb(x)) == T.work_on(~Run, ~mstep, ~mdial, x) : Nat}:
  %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) : {T.between(M.Float{}, dial(emb(x)), dial(_)) == T.work_on(~Run, ~mstep, ~mdial, x) : Nat}
  %Equal.sym(T.Dial, dial(emb(mstep(x))), mdial(mstep(x)), dial_emb(mstep(x))) : {T.between(M.Float{}, dial(emb(x)), _) == T.work_on(~Run, ~mstep, ~mdial, x) : Nat}
  %Equal.sym(T.Dial, dial(emb(x)), mdial(x), dial_emb(x)) : {T.between(M.Float{}, _, mdial(mstep(x))) == T.work_on(~Run, ~mstep, ~mdial, x) : Nat}
  {==}

def made_same(n: Nat, +x: Run) ->
    {C.made(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~dial, y)), n, emb(x)) ==
     C.made(~Run, ~mstep, ~(y => T.work_on(~Run, ~mstep, ~mdial, y)), n, x) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+(+p):
      %Equal.sym(Nat, T.work_on(~B.Live, ~B.step, ~dial, emb(x)), T.work_on(~Run, ~mstep, ~mdial, x), work_same(x)) :
        {Nat.add(_, C.made(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~dial, y)), p, B.step(emb(x)))) ==
         Nat.add(T.work_on(~Run, ~mstep, ~mdial, x), C.made(~Run, ~mstep, ~(y => T.work_on(~Run, ~mstep, ~mdial, y)), p, mstep(x))) : Nat}
      %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) :
        {Nat.add(T.work_on(~Run, ~mstep, ~mdial, x), C.made(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~dial, y)), p, _)) ==
         Nat.add(T.work_on(~Run, ~mstep, ~mdial, x), C.made(~Run, ~mstep, ~(y => T.work_on(~Run, ~mstep, ~mdial, y)), p, mstep(x))) : Nat}
      %Equal.sym(Nat, C.made(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~dial, y)), p, emb(mstep(x))),
        C.made(~Run, ~mstep, ~(y => T.work_on(~Run, ~mstep, ~mdial, y)), p, mstep(x)), made_same(p, mstep(x))) :
        {Nat.add(T.work_on(~Run, ~mstep, ~mdial, x), _) == Nat.add(T.work_on(~Run, ~mstep, ~mdial, x), C.made(~Run, ~mstep, ~(y => T.work_on(~Run, ~mstep, ~mdial, y)), p, mstep(x))) : Nat}
      {==}

# Lost smelter-ticks of the short machine are the model's.
def tireless_emb(+x: Run, +k: Nat, claim: T.tireless(~Run, ~mstep, ~mdial, x, k)) -> T.tireless(~B.Live, ~B.step, ~dial, emb(x), k):
  (+c, all) = claim
  (c, +n => (%Equal.sym(Nat, C.made(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~dial, y)), n, emb(x)),
      C.made(~Run, ~mstep, ~(y => T.work_on(~Run, ~mstep, ~mdial, y)), n, x), made_same(n, x)) :
      I.covers(Nat.mul(k, n), Nat.add(Nat.mul(1n, _), c))
    all(n)))

# P8 for the 4x2 on the tick model follows from P8 for the short machine.
def tireless_4x2(+l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat,
  claim: T.tireless(~Run, ~mstep, ~mdial, run0(M.Float{}, l, cn, cd, sn, sd), 1n)) ->
    T.tireless(~B.Live, ~B.step, ~dial, B.init(B.Job{p4x2(cn, cd, sn, sd), M.Float{}, l}), 1n):
  %Equal.sym(B.Live, B.init(B.Job{p4x2(cn, cd, sn, sd), M.Float{}, l}), emb(run0(M.Float{}, l, cn, cd, sn, sd)), init_eq(M.Float{}, l, cn, cd, sn, sd)) :
    T.tireless(~B.Live, ~B.step, ~dial, _, 1n)
  tireless_emb(run0(M.Float{}, l, cn, cd, sn, sd), 1n, claim)

# ---- Part 2: the lost ticks are bounded ----

def Le(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}
# ---- How far an item is from the end of its belt ----

def k1() -> M.No(T.tall32(M.one())):
  {==}

def k2() -> M.No(T.tall32(536870912)):
  {==}

def k3() -> M.No(T.tall32(1073741824)):
  {==}

def k4() -> M.No(T.tall32(0)):
  {==}

def k5() -> M.No(T.tall32(18790450)):
  {==}

def k6() -> T.Below(M.gap(), M.one()):
  {==}

def k7() -> T.Below(0, M.one()):
  {==}

def k8() -> Le(0n, 1n):
  {==}

def k9() -> Le(12n, 18n):
  {==}

def k10() -> Le(29n, 29n):
  {==}

def k11() -> Le(29n, 53n):
  {==}

def k12() -> Le(12n, 29n):
  {==}

def k13() -> Le(1n, 40n):
  {==}

def k14() -> Le(1n, 20n):
  {==}

def k15() -> M.No(T.tall32(32)):
  {==}

def k16() -> Le(32n, T.val(32)):
  {==}

def k17() -> T.Under(M.one(), 1073741824):
  {==}

def k18() -> M.Yes(T.capped(M.one(), M.one())):
  {==}

def k19() -> M.No(T.tall32(96)):
  {==}

def k20() -> Le(96n, T.val(96)):
  {==}

def k21() -> Le(T.val(0), 0n):
  {==}

def k22() -> T.Under(speed(), 536870912):
  {==}

def k23() -> M.Yes(T.capped((M.one() + speed() : U32), 1073741824)):
  {==}

def k24() -> T.Below((18790450 + 32 : U32), speed()):
  {==}

def k25() -> M.No(T.tall32(M.gap())):
  {==}

def k26() -> M.No(T.tall32(214748464)):
  {==}

def k27() -> T.Below((M.gap() + 96 : U32), 214748464):
  {==}

def below_refl(+x: U32) -> T.Below(x, x):
  T.val_le(x, x, A.le_refl(T.val(x)))

def nlt_below(+a: U32, +b: U32, e: M.No(U32.is_lt(a, b))) -> T.Below(b, a):
  T.val_le(b, a, T.nlt_val(a, b, e))

def pos_pick(b: Bool, +o: U32, +x: U32, +y: U32, +D: U32, hx: T.Below(o, (x + D : U32)), hy: T.Below(o, (y + D : U32))) ->
    T.Below(o, (M.pick(b, x, y) + D : U32)):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def self_add(+o: U32, +D: U32, +to: M.No(T.tall32(o)), +tD: M.No(T.tall32(D))) -> T.Below(o, (o + D : U32)):
  T.val_le(o, (o + D : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val(o), T.val((o + D : U32)), T.val(D)], (T.add_least(o, D, to, tD), Unit{}), {==}))

def add_le(+a: U32, +b: U32, +h: U32, +k: U32, +th: M.No(T.tall32(h)), +tk: M.No(T.tall32(k)), +x: T.Below(a, h), +y: T.Below(b, k)) ->
    T.Below((a + b : U32), (h + k : U32)):
  T.val_le((a + b : U32), (h + k : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}], [T.val((a + b : U32)), T.val((h + k : U32)), T.val(k), T.val(b)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{4n}, T.V{5n}}], [T.val((a + b : U32)), T.val(k), T.val((h + k : U32)), T.val(b), T.val(a), T.val(h)], (T.add_most(a, b, T.small(a, h, x, th), T.small(b, k, y, tk)), (T.add_least(h, k, th, tk), (T.le_val(a, h, x), Unit{}))), {==}) : Le(Nat.add(T.val((a + b : U32)), T.val(k)), Nat.add(T.val((h + k : U32)), T.val(b)))}, (T.le_val(b, k, y), Unit{})), {==}))

def add_zero(+o: U32, +p: U32, +z: U32, +tp: M.No(T.tall32(p)), +tz: M.No(T.tall32(z)), +hz: Le(T.val(z), 0n), +h: T.Below(o, (p + z : U32))) -> T.Below(o, p):
  T.val_le(o, p, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{0n}}], [T.val(o), T.val(p), T.val((p + z : U32)), T.val(z)], (T.le_val(o, (p + z : U32), h), (T.add_most(p, z, tp, tz), (hz, Unit{}))), {==}))

# Adding a small constant k, counted as n.
def add_k(+w: U32, +k: U32, +n: Nat, +tw: M.No(T.tall32(w)), +tk: M.No(T.tall32(k)), +hk: Le(n, T.val(k))) -> Le(Nat.add(T.val(w), n), T.val((w + k : U32))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [T.val(w), n, T.val((w + k : U32)), T.val(k)], (T.add_least(w, k, tw, tk), (hk, Unit{})), {==})

# A sum of a position and a step no larger than s rounds to 32 less at worst and stays short.
def round_sum(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) ->
    M.Both(Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32))))):
  +ts = {T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2()) : M.No(T.tall32(s))}
  +top = {T.push_top(p, x, tp, T.lt_of(x, s, 536870912, xs, ys)) : T.Under((p + x : U32), 1073741824)}
  +le = {add_le(p, x, M.one(), s, k1(), ts, tp, xs) : T.Below((p + x : U32), (M.one() + s : U32))}
  (T.round_loses((p + x : U32), top),
    T.small(M.rounded((p + x : U32)), 1073741824, T.rounded_under((p + x : U32), (M.one() + s : U32), 1073741824, le, top, cap), k3()))

def round_lo(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)):
  T.first(Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32)))), round_sum(p, x, s, tp, xs, ys, cap))

def round_nt(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> M.No(T.tall32(M.rounded((p + x : U32)))):
  T.second(Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32)))), round_sum(p, x, s, tp, xs, ys, cap))

# The heart of a free move: r is the rounded sum p + s, and D1 <= D0 + w with w + 32 <= s.
def lead_core(+o: U32, +p: U32, +s: U32, +w: U32, +D1: U32, +D0: U32, +r: U32,
  +tp: M.No(T.tall32(p)), +ts: M.No(T.tall32(s)), +tw: M.No(T.tall32(w)), +t1: M.No(T.tall32(D1)), +t0: M.No(T.tall32(D0)), +tr: M.No(T.tall32(r)),
  +hr: Le(T.val((p + s : U32)), Nat.add(T.val(r), 32n)), +hw: T.Below((w + 32 : U32), s),
  +h: T.Below(o, (p + D1 : U32)), +t: T.Below(D1, (D0 + w : U32))) -> T.Below(o, (r + D0 : U32)):
  T.val_le(o, (r + D0 : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.K{32n}}}, T.Claim{T.Plus{T.V{4n}, T.K{32n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{3n}}, T.V{1n}}], [T.val(o), T.val((r + D0 : U32)), T.val((w + 32 : U32)), T.val(D0), T.val(w), T.val(r)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{32n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{6n}}}, T.Claim{T.V{6n}, T.Plus{T.V{4n}, T.K{32n}}}, T.Claim{T.V{1n}, T.V{5n}}], [T.val(o), T.val((w + 32 : U32)), T.val(D0), T.val(w), T.val(r), T.val(s), T.val((p + s : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{4n}}], [T.val(o), T.val(s), T.val(D0), T.val(w), T.val((p + s : U32)), T.val(p), T.val((D0 + w : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}], [T.val(o), T.val(p), T.val((D0 + w : U32)), T.val((p + D1 : U32)), T.val(D1)], (T.le_val(o, (p + D1 : U32), h), (T.add_most(p, D1, tp, t1), (T.le_val(D1, (D0 + w : U32), t), Unit{}))), {==}) : Le(T.val(o), Nat.add(T.val(p), T.val((D0 + w : U32))))}, (T.add_most(D0, w, t0, tw), (T.add_least(p, s, tp, ts), Unit{}))), {==}) : Le(Nat.add(T.val(o), T.val(s)), Nat.add(Nat.add(T.val(D0), T.val(w)), T.val((p + s : U32))))}, (hr, (T.le_val((w + 32 : U32), s, hw), Unit{}))), {==}) : Le(Nat.add(T.val(o), T.val((w + 32 : U32))), Nat.add(Nat.add(Nat.add(T.val(D0), T.val(w)), T.val(r)), 32n))}, (add_k(w, 32, 32n, tw, k15(), k16()), (T.add_least(r, D0, tr, t0), Unit{}))), {==}))

# The lead item: within D1 of the end before its move, within D0 after it.
def lead_gen(+p: U32, +s: U32, +w: U32, +D1: U32, +D0: U32,
  +tp: T.Below(p, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +t1: M.No(T.tall32(D1)), +t0: M.No(T.tall32(D0)), +hw: T.Below((w + 32 : U32), s),
  +h: T.Below(M.one(), (p + D1 : U32)), +t: T.Below(D1, (D0 + w : U32))) ->
    T.Below(M.one(), (M.lead(p, s, M.one()) + D0 : U32)):
  +r = {M.rounded((p + s : U32)) : U32}
  +ts = {T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2()) : M.No(T.tall32(s))}
  +hr = {round_lo(p, s, s, tp, below_refl(s), ys, cap) : Le(T.val((p + s : U32)), Nat.add(T.val(M.rounded((p + s : U32))), 32n))}
  +tr = {round_nt(p, s, s, tp, below_refl(s), ys, cap) : M.No(T.tall32(M.rounded((p + s : U32))))}
  +same = {self_add(M.one(), D0, k1(), t0) : T.Below(M.one(), (M.one() + D0 : U32))}
  +core = {lead_core(M.one(), p, s, w, D1, D0, r, T.small(p, M.one(), tp, k1()), ts, tw, t1, t0, tr, hr, hw, h, t) : T.Below(M.one(), (r + D0 : U32))}
  +low = {pos_pick(U32.is_lt(M.one(), r), M.one(), M.one(), r, D0, same, core) : T.Below(M.one(), (M.lower(r, M.one()) + D0 : U32))}
  pos_pick(U32.is_lt(M.one(), M.lower(r, M.one())), M.one(), M.one(), M.lower(r, M.one()), D0, same, low)

# max(a - b, 0) loses 32 at worst and stays on the belt.
def above_if(c: Bool, +a: U32, +b: U32, +z: U32, +ta: T.Below(a, M.one()), +hz: T.Below(z, M.one()), +e: {U32.is_lt(b, a) == c : Bool}) ->
    M.Both(Le(T.val(a), Nat.add(Nat.add(T.val(M.pick(c, M.rounded((a - b : U32)), z)), T.val(b)), 32n)),
      T.Below(M.pick(c, M.rounded((a - b : U32)), z), M.one())):
  match c:
    case True{}:
      +hb = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(b), T.val(a)], (T.lt_val(b, a, e), Unit{}), {==}) : Le(T.val(b), T.val(a))}
      +in = {T.below_trans((a - b : U32), a, M.one(), T.val_le((a - b : U32), a,
          T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val((a - b : U32)), T.val(a), T.val(b)], (T.sub_val(a, b, hb), Unit{}), {==})), ta) : T.Below((a - b : U32), M.one())}
      +top = {T.lt_of((a - b : U32), M.one(), 1073741824, in, k17()) : T.Under((a - b : U32), 1073741824)}
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.K{32n}}}], [T.val(a), T.val(M.rounded((a - b : U32))), T.val(b), T.val((a - b : U32))], (T.sub_keeps(a, b), (T.round_loses((a - b : U32), top), Unit{})), {==}),
        T.rounded_under((a - b : U32), M.one(), M.one(), in, top, k18()))
    case False{}:
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [T.val(a), T.val(z), T.val(b)], (T.nlt_val(b, a, e), Unit{}), {==}), hz)

def above_val(+a: U32, +b: U32, +ta: T.Below(a, M.one())) ->
    M.Both(Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one())):
  above_if(U32.is_lt(b, a), a, b, 0, ta, k7(), {==})

def above_lo(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)):
  T.first(Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val(a, b, ta))

def above_in(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> T.Below(M.above(a, b), M.one()):
  T.second(Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val(a, b, ta))

# M.follow with the gap as an argument.
def follow_g(+q: U32, ahead: U32, g: U32, s: U32, limit: U32) -> U32:
  M.within(M.lower(M.rounded((q + M.lower(M.above(M.above(ahead, g), q), s) : U32)), limit))

# A follower held up by the item ahead ends within Dp + g96 of the end.
def jam_core(+o: U32, +q: U32, +ahead: U32, +g: U32, +g96: U32, +Dp: U32, +D: U32, +A2: U32, +r: U32,
  +tq: M.No(T.tall32(q)), +ta: M.No(T.tall32(ahead)), +tA: M.No(T.tall32(A2)), +tr: M.No(T.tall32(r)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hg: T.Below((g + 96 : U32), g96), +hp: T.Below(o, (ahead + Dp : U32)), +t2: T.Below((Dp + g96 : U32), D),
  +f: Le(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n)),
  +hr: Le(T.val((q + A2 : U32)), Nat.add(T.val(r), 32n))) -> T.Below(o, (r + D : U32)):
  T.val_le(o, (r + D : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [T.val(o), T.val((r + D : U32)), T.val(r), T.val(D)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}, T.K{96n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.V{4n}, T.K{96n}}, T.V{5n}}], [T.val(o), T.val(r), T.val(D), T.val(g96), T.val(g), T.val((g + 96 : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{96n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}, T.K{96n}}}, T.Claim{T.V{6n}, T.V{4n}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{6n}}], [T.val(o), T.val(g96), T.val(g), T.val(r), T.val(D), T.val(Dp), T.val((Dp + g96 : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.K{96n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}, T.V{2n}}, T.K{64n}}}, T.Claim{T.Plus{T.V{5n}, T.V{4n}}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{3n}, T.K{32n}}}], [T.val(o), T.val(Dp), T.val(g), T.val(r), T.val(A2), T.val(q), T.val((q + A2 : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{64n}}}, [T.Claim{T.V{0n}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.V{6n}, T.V{1n}}}, T.Claim{T.V{6n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{64n}}}], [T.val(o), T.val(Dp), T.val(A2), T.val(q), T.val(g), T.val((ahead + Dp : U32)), T.val(ahead)], (T.le_val(o, (ahead + Dp : U32), hp), (T.add_most(ahead, Dp, ta, tDp), (f, Unit{}))), {==}) : Le(T.val(o), Nat.add(Nat.add(Nat.add(Nat.add(T.val(Dp), T.val(A2)), T.val(q)), T.val(g)), 64n))}, (T.add_least(q, A2, tq, tA), (hr, Unit{}))), {==}) : Le(T.val(o), Nat.add(Nat.add(Nat.add(T.val(Dp), T.val(g)), T.val(r)), 96n))}, (T.le_val((Dp + g96 : U32), D, t2), (T.add_least(Dp, g96, tDp, tg96), Unit{}))), {==}) : Le(Nat.add(T.val(o), T.val(g96)), Nat.add(Nat.add(Nat.add(T.val(g), T.val(r)), T.val(D)), 96n))}, (T.le_val((g + 96 : U32), g96, hg), (add_k(g, 96, 96n, tg, k19(), k20()), Unit{}))), {==}) : Le(T.val(o), Nat.add(T.val(r), T.val(D)))}, (T.add_least(r, D, tr, tD), Unit{})), {==}))

# The step of a follower is the speed s (free) or what is left behind the item ahead, A2.
def follow_st(c: Bool, +q: U32, +ahead: U32, +g: U32, +s: U32, +w: U32, +g96: U32, +Dq: U32, +Dp: U32, +D: U32, +A2: U32,
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDq: M.No(T.tall32(Dq)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hw: T.Below((w + 32 : U32), s), +hg: T.Below((g + 96 : U32), g96),
  +hq: T.Below(M.one(), (q + Dq : U32)), +hp: T.Below(M.one(), (ahead + Dp : U32)),
  +t1: T.Below(Dq, (D + w : U32)), +t2: T.Below((Dp + g96 : U32), D),
  +f: Le(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n)), +b2: T.Below(A2, M.one()),
  +e: {U32.is_lt(s, A2) == c : Bool}) ->
    T.Below(M.one(), (M.rounded((q + M.pick(c, s, A2) : U32)) + D : U32)):
  match c:
    case True{}:
      +hr = {round_lo(q, s, s, tq, below_refl(s), ys, cap) : Le(T.val((q + s : U32)), Nat.add(T.val(M.rounded((q + s : U32))), 32n))}
      +tr = {round_nt(q, s, s, tq, below_refl(s), ys, cap) : M.No(T.tall32(M.rounded((q + s : U32))))}
      lead_core(M.one(), q, s, w, Dq, D, M.rounded((q + s : U32)), T.small(q, M.one(), tq, k1()), T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2()), tw, tDq, tD, tr, hr, hw, hq, t1)
    case False{}:
      +xs = {nlt_below(s, A2, e) : T.Below(A2, s)}
      +hr = {round_lo(q, A2, s, tq, xs, ys, cap) : Le(T.val((q + A2 : U32)), Nat.add(T.val(M.rounded((q + A2 : U32))), 32n))}
      +tr = {round_nt(q, A2, s, tq, xs, ys, cap) : M.No(T.tall32(M.rounded((q + A2 : U32))))}
      +r = {M.rounded((q + A2 : U32)) : U32}
      jam_core(M.one(), q, ahead, g, g96, Dp, D, A2, r, T.small(q, M.one(), tq, k1()), T.small(ahead, M.one(), ta, k1()), T.small(A2, M.one(), b2, k1()), tr, tg, tg96, tDp, tD, hg, hp, t2, f, hr)

# A follower: within Dq before its move and behind an item within Dp, within D after it,
# if D >= Dq - w (free) and D >= Dp + g96 (held up by the item ahead).
def follow_gen(+q: U32, +ahead: U32, +g: U32, +s: U32, +w: U32, +g96: U32, +Dq: U32, +Dp: U32, +D: U32,
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDq: M.No(T.tall32(Dq)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hw: T.Below((w + 32 : U32), s), +hg: T.Below((g + 96 : U32), g96),
  +hq: T.Below(M.one(), (q + Dq : U32)), +hp: T.Below(M.one(), (ahead + Dp : U32)),
  +t1: T.Below(Dq, (D + w : U32)), +t2: T.Below((Dp + g96 : U32), D)) ->
    T.Below(M.one(), (follow_g(q, ahead, g, s, M.one()) + D : U32)):
  +A1 = {M.above(ahead, g) : U32}
  +A2 = {M.above(A1, q) : U32}
  +f1 = {above_lo(ahead, g, ta) : Le(T.val(ahead), Nat.add(Nat.add(T.val(A1), T.val(g)), 32n))}
  +b1 = {above_in(ahead, g, ta) : T.Below(A1, M.one())}
  +f2 = {above_lo(A1, q, b1) : Le(T.val(A1), Nat.add(Nat.add(T.val(A2), T.val(q)), 32n))}
  +b2 = {above_in(A1, q, b1) : T.Below(A2, M.one())}
  +f = {T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.K{64n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.K{32n}}}, T.Claim{T.V{4n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}], [T.val(ahead), T.val(A2), T.val(q), T.val(g), T.val(A1)], (f1, (f2, Unit{})), {==}) :
    Le(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n))}
  +r = {M.rounded((q + M.lower(A2, s) : U32)) : U32}
  +same = {self_add(M.one(), D, k1(), tD) : T.Below(M.one(), (M.one() + D : U32))}
  +core = {follow_st(U32.is_lt(s, A2), q, ahead, g, s, w, g96, Dq, Dp, D, A2, tq, ta, ys, cap, tw, tg, tg96, tDq, tDp, tD, hw, hg, hq, hp, t1, t2, f, b2, {==}) :
    T.Below(M.one(), (r + D : U32))}
  +low = {pos_pick(U32.is_lt(M.one(), r), M.one(), M.one(), r, D, same, core) : T.Below(M.one(), (M.lower(r, M.one()) + D : U32))}
  pos_pick(U32.is_lt(M.one(), M.lower(r, M.one())), M.one(), M.one(), M.lower(r, M.one()), D, same, low)


# ---- Distances by visits: del(d) is what d free visits cover at least ----

def dels() -> +List<U32>:
  [18790450, 37580900, 56371350, 75161800, 93952250, 112742700, 131533150, 150323600, 169114050, 187904500, 206694950, 225485400, 244275850, 263066300, 281856750, 300647200, 319437650, 338228100, 357018550, 375809000, 394599450, 413389900, 432180350, 450970800, 469761250, 488551700, 507342150, 526132600, 544923050, 563713500, 582503950, 601294400, 620084850, 638875300, 657665750, 676456200, 695246650, 714037100, 732827550, 751618000, 770408450, 789198900, 807989350, 826779800, 845570250, 864360700, 883151150, 901941600, 920732050, 939522500, 958312950, 977103400, 995893850, 1014684300, 1033474750, 1052265200, 1071055650, 1089846100, 1108636550, 1127427000, 1146217450, 1165007900, 1183798350, 1202588800, 1221379250, 1240169700]

def dels12() -> +List<U32>:
  [244275850, 263066300, 281856750, 300647200, 319437650, 338228100, 357018550, 375809000, 394599450, 413389900, 432180350, 450970800, 469761250, 488551700, 507342150, 526132600, 544923050, 563713500, 582503950, 601294400, 620084850, 638875300, 657665750, 676456200, 695246650, 714037100, 732827550, 751618000, 770408450, 789198900, 807989350, 826779800, 845570250, 864360700, 883151150, 901941600, 920732050, 939522500, 958312950, 977103400, 995893850, 1014684300, 1033474750, 1052265200, 1071055650, 1089846100, 1108636550, 1127427000, 1146217450, 1165007900, 1183798350, 1202588800, 1221379250, 1240169700]

def del(d: Nat) -> U32:
  T.lim_at(d, 0, dels())

def k28() -> T.Below(M.one(), (M.gap() + del(18n) : U32)):
  {==}

def k29() -> T.Under((M.gap() + del(17n) : U32), M.one()):
  {==}


# Each entry is short, at least the one before and at most 18790450 more.
def falls(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      Bool.not(T.tall32(x)) && (U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)))

def falls_ok() -> M.Yes(falls(dels(), 0)):
  {==}

def del_nt(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls(xs, low))) -> M.No(T.tall32(T.lim_at(d, low, xs))):
  match d:
    case 0n:
      tl
    case 1n+p:
      match xs:
        case Nil{}:
          tl
        case Con{+x, +rest}:
          del_nt(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 18790450 : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok))))

def del_up(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls(xs, low))) -> T.Below(T.lim_at(d, low, xs), T.lim_at(1n+d, low, xs)):
  match d:
    case 0n:
      match xs:
        case Nil{}:
          below_refl(low)
        case Con{+x, +rest}:
          M.left(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok))
    case 1n+p:
      match xs:
        case Nil{}:
          below_refl(low)
        case Con{+x, +rest}:
          del_up(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 18790450 : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok))))

def del_step(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls(xs, low))) ->
    T.Below(T.lim_at(1n+d, low, xs), (T.lim_at(d, low, xs) + 18790450 : U32)):
  match d:
    case 0n:
      match xs:
        case Nil{}:
          self_add(low, 18790450, tl, k5())
        case Con{+x, +rest}:
          M.left(U32.is_le(x, (low + 18790450 : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok)))
    case 1n+p:
      match xs:
        case Nil{}:
          self_add(low, 18790450, tl, k5())
        case Con{+x, +rest}:
          del_step(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 18790450 : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok))))

def del_ge(d: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls(xs, low))) -> T.Below(low, T.lim_at(d, low, xs)):
  match d:
    case 0n:
      below_refl(low)
    case 1n+(+p):
      match xs:
        case Nil{}:
          below_refl(low)
        case Con{+x, +rest}:
          T.below_trans(low, x, T.lim_at(p, x, rest),
            M.left(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok)),
            del_ge(p, x, rest, M.right(U32.is_le(x, (low + 18790450 : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok)))))

def del_mono_at(a: Nat, b: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls(xs, low)), h: Le(a, b)) ->
    T.Below(T.lim_at(a, low, xs), T.lim_at(b, low, xs)):
  match a b:
    case 0n q:
      del_ge(q, low, xs, ok)
    case 1n+p 0n:
      Empty.absurd(T.Below(T.lim_at(1n+p, low, xs), low), M.clash(h))
    case 1n+p 1n+q:
      match xs:
        case Nil{}:
          below_refl(low)
        case Con{+x, +rest}:
          del_mono_at(p, q, x, rest, M.right(U32.is_le(x, (low + 18790450 : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls(rest, x)), ok))), h)

def del_tall(+d: Nat) -> M.No(T.tall32(del(d))):
  del_nt(d, 0, dels(), k4(), falls_ok())

def del_mono(+a: Nat, +b: Nat, h: Le(a, b)) -> T.Below(del(a), del(b)):
  del_mono_at(a, b, 0, dels(), falls_ok(), h)

def del_next(+d: Nat) -> T.Below(del(1n+d), (del(d) + 18790450 : U32)):
  del_step(d, 0, dels(), k4(), falls_ok())

# Twelve visits cover the gap between two items and three roundings.
def far(xa: +List<U32>, xb: +List<U32>, +la: U32, +lb: U32) -> Bool:
  match xa xb:
    case Con{+x, ra} Con{+y, rb}:
      U32.is_le((la + 214748464 : U32), lb) && far(ra, rb, x, y)
    case _ _:
      U32.is_le((la + 214748464 : U32), lb)

def far_ok() -> M.Yes(far(dels(), dels12(), 0, 225485400)):
  {==}

def far_at(d: Nat, +la: U32, xa: +List<U32>, +lb: U32, xb: +List<U32>, +ok: M.Yes(far(xa, xb, la, lb)),
  +fa: Le(d, T.size_of(xa)), +fb: Le(d, T.size_of(xb))) -> T.Below((T.lim_at(d, la, xa) + 214748464 : U32), T.lim_at(d, lb, xb)):
  match d:
    case 0n:
      match xa xb:
        case Con{+x, +ra} Con{+y, +rb}:
          M.left(U32.is_le((la + 214748464 : U32), lb), far(ra, rb, x, y), ok)
        case Con{x, ra} Nil{}:
          ok
        case Nil{} rb:
          ok
    case 1n+p:
      match xa xb:
        case Con{+x, +ra} Con{+y, +rb}:
          far_at(p, x, ra, y, rb, M.right(U32.is_le((la + 214748464 : U32), lb), far(ra, rb, x, y), ok), fa, fb)
        case Con{x, ra} Nil{}:
          Empty.absurd(T.Below((T.lim_at(1n+p, la, Con{x, ra}) + 214748464 : U32), lb), M.clash(fb))
        case Nil{} rb:
          Empty.absurd(T.Below((la + 214748464 : U32), T.lim_at(1n+p, lb, rb)), M.clash(fa))

def del_far(+d: Nat, +fit: Le(d, 54n)) -> T.Below((del(d) + 214748464 : U32), del(12n+d)):
  far_at(d, 0, dels(), 225485400, dels12(), far_ok(), T.lin(T.Claim{T.V{0n}, T.K{66n}}, [T.Claim{T.V{0n}, T.K{54n}}], [d], (fit, Unit{}), {==}), fit)

# ---- A deadline: the item reaches the end within d visits if nothing stops it ----

def pos(d: Nat, p: U32) -> Data:
  T.Below(M.one(), (p + del(d) : U32))

def pos_new() -> pos(29n, 0):
  {==}

def pos_end(+p: U32, +tp: T.Below(p, M.one()), +h: pos(0n, p)) -> T.Below(M.one(), p):
  add_zero(M.one(), p, 0, T.small(p, M.one(), tp, k1()), k4(), k21(), h)

def pos_at(+p: U32, +tp: T.Below(p, M.one()), +h: T.Below(M.one(), p)) -> pos(0n, p):
  T.below_trans(M.one(), p, (p + 0 : U32), h, self_add(p, 0, T.small(p, M.one(), tp, k1()), k4()))

def pos_mono(+d: Nat, +e: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: Le(d, e), +h: pos(d, p)) -> pos(e, p):
  T.below_trans(M.one(), (p + del(d) : U32), (p + del(e) : U32), h,
    add_le(p, del(d), p, del(e), T.small(p, M.one(), tp, k1()), del_tall(e), below_refl(p), del_mono(d, e, le)))

def in_belt(+x: U32, h: M.AtMost(x)) -> T.Below(x, M.one()):
  nlt_below(M.one(), x, h)

# The lead item moves: one visit less.
def lead_far(+p: U32, +d: Nat, +tp: T.Below(p, M.one()), +h: pos(1n+d, p)) -> pos(d, M.lead(p, speed(), M.one())):
  lead_gen(p, speed(), 18790450, del(1n+d), del(d), tp, k22(), k23(), k5(), del_tall(1n+d), del_tall(d), k24(), h, del_next(d))

def pk(c: Bool, x: Nat, y: Nat) -> Nat:
  match c:
    case True{}:
      x
    case False{}:
      y

def mx(+a: Nat, +b: Nat) -> Nat:
  pk(Nat.is_le(a, b), b, a)

def le_mx_l.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le(a, pk(c, b, a)):
  match c:
    case True{}:
      e
    case False{}:
      A.le_refl(a)

def le_mx_l(+a: Nat, +b: Nat) -> Le(a, mx(a, b)):
  le_mx_l.if(Nat.is_le(a, b), a, b, {==})

def le_mx_r.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le(b, pk(c, b, a)):
  match c:
    case True{}:
      A.le_refl(b)
    case False{}:
      A.lt_le(b, a, A.lt_of_le_false(a, b, e))

def le_mx_r(+a: Nat, +b: Nat) -> Le(b, mx(a, b)):
  le_mx_r.if(Nat.is_le(a, b), a, b, {==})

def mx_add_le.if(c: Bool, -a: Nat, -b: Nat, -k: Nat, -r: Nat, ha: Le(Nat.add(a, k), r), hb: Le(Nat.add(b, k), r)) -> Le(Nat.add(pk(c, b, a), k), r):
  match c:
    case True{}:
      hb
    case False{}:
      ha

def mx_add_le(+a: Nat, +b: Nat, -k: Nat, -r: Nat, ha: Le(Nat.add(a, k), r), hb: Le(Nat.add(b, k), r)) -> Le(Nat.add(mx(a, b), k), r):
  mx_add_le.if(Nat.is_le(a, b), a, b, k, r, ha, hb)

# The same for a deadline that was one more a visit ago.
def mxp_add_le(a: Nat, +b: Nat, -k: Nat, -r: Nat, ha: Le(Nat.add(a, k), 1n+r), hb: Le(Nat.add(b, k), r)) -> Le(Nat.add(mx(A.pred(a), b), k), r):
  match a:
    case 0n:
      %Equal.sym(Bool, Nat.is_le(0n, b), True{}, A.zero_le(b)) : Le(Nat.add(pk(_, b, 0n), k), r)
      hb
    case 1n+(+p):
      mx_add_le(p, b, k, r, ha, hb)

def free_of(dq: Nat, +m: Nat, h: Le(A.pred(dq), m)) -> T.Below(del(dq), (del(m) + 18790450 : U32)):
  match dq:
    case 0n:
      T.below_trans(del(0n), del(m), (del(m) + 18790450 : U32), del_mono(0n, m, A.zero_le(m)), self_add(del(m), 18790450, del_tall(m), k5()))
    case 1n+(+k):
      T.below_trans(del(1n+k), (del(k) + 18790450 : U32), (del(m) + 18790450 : U32), del_next(k),
        T.shift_le(del(k), del(m), 18790450, del_tall(m), k5(), del_mono(k, m, h)))

# A follower moves: one visit less, or twelve more than the item ahead.
def follow_far(+q: U32, +ahead: U32, +dq: Nat, +dp: Nat, +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()),
  +hq: pos(dq, q), +hp: pos(dp, ahead), +fit: Le(dp, 54n)) -> pos(mx(A.pred(dq), 12n+dp), M.follow(q, ahead, speed(), M.one())):
  +m = {mx(A.pred(dq), 12n+dp) : Nat}
  follow_gen(q, ahead, M.gap(), speed(), 18790450, 214748464, del(dq), del(dp), del(m), tq, ta, k22(), k23(), k5(), k25(), k26(),
    del_tall(dq), del_tall(dp), del_tall(m), k24(), k27(), hq, hp, free_of(dq, m, le_mx_l(A.pred(dq), 12n+dp)),
    T.below_trans((del(dp) + 214748464 : U32), del(12n+dp), del(m), del_far(dp, fit), del_mono(12n+dp, m, le_mx_r(A.pred(dq), 12n+dp))))

# An item behind an open entrance is within 18 visits of the end.
def open18(+p: U32, +tp: T.Below(p, M.one()), +h: T.Below(M.gap(), p)) -> pos(18n, p):
  T.below_trans(M.one(), (M.gap() + del(18n) : U32), (p + del(18n) : U32), k28(),
    T.shift_le(M.gap(), p, del(18n), T.small(p, M.one(), tp, k1()), del_tall(18n), h))

def shut_core(+o: U32, +g: U32, +lo: U32, +D: U32, +tlo: M.No(T.tall32(lo)), +tg: M.No(T.tall32(g)), +tD: M.No(T.tall32(D)), +c: M.No(U32.is_le(g, lo)),
  +h: T.Below(o, (lo + D : U32)), +k: T.Under((g + D : U32), o)) -> Empty:
  T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{0n}}], [T.val(o), T.val(D), T.val(g), T.val((g + D : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{4n}}, T.V{2n}}], [T.val(o), T.val(D), T.val(g), T.val((lo + D : U32)), T.val(lo)], (T.le_val(o, (lo + D : U32), h), (T.add_most(lo, D, tlo, tD), (T.nle_val(g, lo, c), Unit{}))), {==}) : Le(Nat.add(T.val(o), 1n), Nat.add(T.val(D), T.val(g)))}, (T.add_least(g, D, tg, tD), (T.lt_val((g + D : U32), o, k), Unit{}))), {==}))

def shut18.if(c: Bool, +lo: U32, +d: Nat, +tlo: T.Below(lo, M.one()), +shut: M.No(U32.is_le(M.gap(), lo)), +h: pos(d, lo),
  +e: {Nat.is_le(18n, d) == c : Bool}) -> Le(18n, d):
  match c:
    case True{}:
      e
    case False{}:
      Empty.absurd(Le(18n, d), shut_core(M.one(), M.gap(), lo, del(17n), T.small(lo, M.one(), tlo, k1()), k25(), del_tall(17n), shut,
        pos_mono(d, 17n, lo, tlo, A.succ_le_of_lt(d, 18n, A.lt_of_le_false(18n, d, e)), h), k29()))

# An item behind a shut entrance is at least 18 visits from the end.
def shut18(+lo: U32, +d: Nat, +tlo: T.Below(lo, M.one()), +shut: M.No(U32.is_le(M.gap(), lo)), +h: pos(d, lo)) -> Le(18n, d):
  shut18.if(Nat.is_le(18n, d), lo, d, tlo, shut, h, {==})

def low_l.if(c: Bool, +a: U32, +b: U32, e: {U32.is_lt(b, a) == c : Bool}) -> T.Below(M.pick(c, b, a), a):
  match c:
    case True{}:
      T.lt_le(b, a, e)
    case False{}:
      below_refl(a)

def low_l(+a: U32, +b: U32) -> T.Below(M.lower(a, b), a):
  low_l.if(U32.is_lt(b, a), a, b, {==})

def low_r.if(c: Bool, +a: U32, +b: U32, e: {U32.is_lt(b, a) == c : Bool}) -> T.Below(M.pick(c, b, a), b):
  match c:
    case True{}:
      below_refl(b)
    case False{}:
      nlt_below(b, a, e)

def low_r(+a: U32, +b: U32) -> T.Below(M.lower(a, b), b):
  low_r.if(U32.is_lt(b, a), a, b, {==})

def pos_low(+d: Nat, +a: U32, +b: U32, ha: pos(d, a), hb: pos(d, b)) -> pos(d, M.lower(a, b)):
  pos_pick(U32.is_lt(b, a), M.one(), b, a, del(d), hb, ha)

# ---- The schedule of an inlet line ----

type Dl is Data:
  D0{}
  D1{d: Nat}
  D2{d: Nat, e: Nat}
  D3{d: Nat, e: Nat, f: Nat}

def yes_no(b: Bool, y: M.Yes(b), n: M.No(b)) -> Empty:
  match b:
    case True{}:
      A.false_true(Equal.sym(Bool, True{}, False{}, n))
    case False{}:
      A.false_true(y)

def pred_le(d: Nat) -> Le(A.pred(d), d):
  match d:
    case 0n:
      {==}
    case 1n+(+k):
      A.le_succ(k)

def le_succ_pred(d: Nat) -> Le(d, 1n+A.pred(d)):
  match d:
    case 0n:
      {==}
    case 1n+(+k):
      A.le_refl(1n+k)

def pred_step(e: Nat, h: Le(1n, e)) -> Le(1n+A.pred(e), e):
  match e:
    case 0n:
      Empty.absurd(Le(1n, 0n), M.clash(h))
    case 1n+(+k):
      A.le_refl(1n+k)

def mx_le.if(c: Bool, -a: Nat, -b: Nat, -r: Nat, ha: Le(a, r), hb: Le(b, r)) -> Le(pk(c, b, a), r):
  match c:
    case True{}:
      hb
    case False{}:
      ha

def mx_le(+a: Nat, +b: Nat, -r: Nat, ha: Le(a, r), hb: Le(b, r)) -> Le(mx(a, b), r):
  mx_le.if(Nat.is_le(a, b), a, b, r, ha, hb)

def mx_le3.if(c: Bool, -a: Nat, -b: Nat, -k: Nat, -j: Nat, -r: Nat, ha: Le(Nat.add(Nat.add(a, k), j), r), hb: Le(Nat.add(Nat.add(b, k), j), r)) ->
    Le(Nat.add(Nat.add(pk(c, b, a), k), j), r):
  match c:
    case True{}:
      hb
    case False{}:
      ha

def mx_le3(+a: Nat, +b: Nat, -k: Nat, -j: Nat, -r: Nat, ha: Le(Nat.add(Nat.add(a, k), j), r), hb: Le(Nat.add(Nat.add(b, k), j), r)) ->
    Le(Nat.add(Nat.add(mx(a, b), k), j), r):
  mx_le3.if(Nat.is_le(a, b), a, b, k, j, r, ha, hb)

# The lead item is not at the end after its move: it had at least one visit to go.
def not_end(d: Nat, +p1: U32, +ip1: T.Below(p1, M.one()), +e: M.No(U32.is_le(M.one(), p1)), +h: pos(A.pred(d), p1)) -> Le(1n+A.pred(d), d):
  match d:
    case 0n:
      Empty.absurd(Le(1n, 0n), yes_no(U32.is_le(M.one(), p1), pos_end(p1, ip1, h), e))
    case 1n+(+k):
      A.le_refl(1n+k)

# An inlet belt after its visit, x the stock of the smelter.
def moved(+x: Nat, b: Pos) -> Out:
  match b:
    case P0{}:
      Out{x, P0{}, M.one()}
    case P1{+p}:
      mv1(x, M.lead(p, speed(), M.one()))
    case P2{+p, +q}:
      mv2(x, M.lead(p, speed(), M.one()), q)
    case P3{+p, +q, +r}:
      mv3(x, M.lead(p, speed(), M.one()), q, r)

# What the entrance knows of the belt after a visit: lo is at or behind every item.
def LoF(b: Pos, dl: Dl, +lo: U32) -> Data:
  match b dl:
    case P0{} D0{}:
      T.Below(M.gap(), lo)
    case P1{+p} D1{+d}:
      M.Both(T.Below(lo, p), pos(d, lo))
    case P2{+p, +q} D2{+d, +e}:
      M.Both(T.Below(lo, p), M.Both(T.Below(lo, q), pos(e, lo)))
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      M.Both(T.Below(lo, p), M.Both(T.Below(lo, q), M.Both(T.Below(lo, r), pos(f, lo))))
    case _ _:
      Empty

# ---- A line with period 40 ----

def I40(+c: Nat, +x: Nat, +j: Nat, +d: Nat, +vs: Nat, +vb: Nat) -> Data:
  Le(Nat.add(Nat.add(d, 80n), vb), Nat.add(Nat.add(c, Nat.mul(40n, Nat.add(x, j))), vs))

def F40(+c: Nat, +x: Nat, +n: Nat, +tu: Nat) -> Data:
  Le(Nat.add(109n, tu), Nat.add(c, Nat.mul(40n, Nat.add(Nat.add(x, n), 1n))))

# c = cc + sigma, x the stock, vs and vb: the smelter and this belt were visited in this tick (0 or 1).
def Sch40(+c: Nat, +x: Nat, +vs: Nat, +vb: Nat, +tu: Nat, b: Pos, dl: Dl) -> Data:
  match b dl:
    case P0{} D0{}:
      F40(c, x, 0n, tu)
    case P1{+p} D1{+d}:
      M.Both(T.Below(p, M.one()), M.Both(pos(d, p), M.Both(I40(c, x, 1n, d, vs, vb), M.Both(F40(c, x, 1n, tu), Le(d, 53n)))))
    case P2{+p, +q} D2{+d, +e}:
      M.Both(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), M.Both(pos(d, p), M.Both(pos(e, q), M.Both(I40(c, x, 1n, d, vs, vb), M.Both(I40(c, x, 2n, e, vs, vb), M.Both(F40(c, x, 2n, tu), M.Both(Le(d, e), M.Both(Le(12n, e), M.Both(Le(e, 53n), Le(Nat.add(d, 12n), 53n)))))))))))
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      M.Both(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), M.Both(T.Below(r, M.one()), M.Both(pos(d, p), M.Both(pos(e, q), M.Both(pos(f, r), M.Both(I40(c, x, 1n, d, vs, vb), M.Both(I40(c, x, 2n, e, vs, vb), M.Both(I40(c, x, 3n, f, vs, vb), M.Both(F40(c, x, 3n, tu), M.Both(Le(d, e), M.Both(Le(e, f), M.Both(Le(12n, e), M.Both(Le(12n, f), M.Both(Le(f, 53n), M.Both(Le(Nat.add(e, 12n), 53n), Le(Nat.add(d, 24n), 53n)))))))))))))))))
    case _ _:
      Empty

# After the belt's visit: new deadlines for what is left on it.
def Res40(+c: Nat, +vs: Nat, +tu: Nat, o: Out) -> Data:
  match o:
    case Out{+x, +b, +lo}:
      Sigma<&2, &2, Dl, dl => M.Both(Sch40(c, x, vs, 1n, tu, b, dl), LoF(b, dl, lo))>

def core1_40.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +d: Nat,
  +ip1: T.Below(p1, M.one()), +pp1: pos(A.pred(d), p1), +i1: I40(c, x, 1n, d, vs, 0n), +ff: F40(c, x, 1n, tu), +bd: Le(d, 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res40(c, vs, tu, m1(end, room, x, p1)):
  match end:
    case False{}:
      (D1{A.pred(d)}, ((ip1, (pp1, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}))))), (below_refl(p1), pp1)))
    case True{}:
      match room:
        case True{}:
          (D0{}, (T.lin(T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{0n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), k6()))
        case False{}:
          (D1{A.pred(d)}, ((ip1, (pp1, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}), Unit{}))), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}))))), (below_refl(p1), pp1)))

def core1_40(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +d: Nat,
  +ip: T.Below(p, M.one()), +pp: pos(d, p), +i1: I40(c, x, 1n, d, vs, 0n), +ff: F40(c, x, 1n, tu), +bd: Le(d, 53n)) -> Res40(c, vs, tu, mv1(x, M.lead(p, speed(), M.one()))):
  core1_40.at(U32.is_le(M.one(), M.lead(p, speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, speed(), M.one()), d,
    in_belt(M.lead(p, speed(), M.one()), M.lead_ok(p, speed(), M.one())), lead_far(p, A.pred(d), ip, pos_mono(d, 1n+A.pred(d), p, ip, le_succ_pred(d), pp)), i1, ff, bd, {==}, {==})

def stay2_40(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +d: Nat, +e: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +pp1: pos(A.pred(d), p1), +pq: pos(e, q), +i1n: I40(c, x, 1n, A.pred(d), vs, 1n), +i2: I40(c, x, 2n, e, vs, 0n), +ff: F40(c, x, 2n, tu),
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n)) -> Res40(c, vs, tu, stay2(x, p1, M.follow(q, p1, speed(), M.one()))):
  +iQ = {in_belt(M.follow(q, p1, speed(), M.one()), M.follow_ok(q, p1, speed(), M.one())) : T.Below(M.follow(q, p1, speed(), M.one()), M.one())}
  +pQ = {follow_far(q, p1, e, A.pred(d), iq, ip1, pq, pp1, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==})) : pos(mx(A.pred(e), Nat.add(12n, A.pred(d))), M.follow(q, p1, speed(), M.one()))}
  +le12 = {le_mx_r(A.pred(e), Nat.add(12n, A.pred(d))) : Le(Nat.add(12n, A.pred(d)), mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +de1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d)))], (le12, Unit{}), {==}) : Le(A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +i2n = {mx_le3(A.pred(e), Nat.add(12n, A.pred(d)), 80n, 1n, Nat.add(Nat.add(c, Nat.mul(40n, Nat.add(x, 2n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(e), c, x, vs, e], (i2, (pred_step(e, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [e], (e12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}], [A.pred(d), c, x, vs], (i1n, Unit{}), {==})) : I40(c, x, 2n, mx(A.pred(e), Nat.add(12n, A.pred(d))), vs, 1n)}
  (D2{A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d)))}, ((ip1, (iQ, (pp1, (pQ, (i1n, (i2n, (ff, (de1, (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d))), A.pred(d)], (le12, Unit{}), {==}), (mx_le(A.pred(e), Nat.add(12n, A.pred(d)), 53n, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(e), e], (be, (pred_le(e), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==})), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}))))))))))),
    (low_l(p1, M.follow(q, p1, speed(), M.one())), (low_r(p1, M.follow(q, p1, speed(), M.one())), pos_low(mx(A.pred(e), Nat.add(12n, A.pred(d))), p1, M.follow(q, p1, speed(), M.one()), pos_mono(A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d))), p1, ip1, de1, pp1), pQ)))))

def core2_40.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +d: Nat, +e: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +pp1: pos(A.pred(d), p1), +pq: pos(e, q), +i1: I40(c, x, 1n, d, vs, 0n), +i2: I40(c, x, 2n, e, vs, 0n), +ff: F40(c, x, 2n, tu),
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res40(c, vs, tu, m2(end, room, x, p1, q)):
  match end:
    case False{}:
      stay2_40(c, x, vs, tu, p1, q, d, e, ip1, iq, pp1, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), i2, ff, de, e12, be, bd)
    case True{}:
      match room:
        case True{}:
          core1_40(c, 1n+x, vs, tu, q, e, iq, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [e, c, x, vs], (i2, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), be)
        case False{}:
          stay2_40(c, x, vs, tu, p1, q, d, e, ip1, iq, pp1, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}), Unit{}))), {==}), i2, ff, de, e12, be, bd)

def core2_40(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +q: U32, +d: Nat, +e: Nat,
  +ip: T.Below(p, M.one()), +iq: T.Below(q, M.one()), +pp: pos(d, p), +pq: pos(e, q), +i1: I40(c, x, 1n, d, vs, 0n), +i2: I40(c, x, 2n, e, vs, 0n), +ff: F40(c, x, 2n, tu),
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n)) -> Res40(c, vs, tu, mv2(x, M.lead(p, speed(), M.one()), q)):
  core2_40.at(U32.is_le(M.one(), M.lead(p, speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, speed(), M.one()), q, d, e,
    in_belt(M.lead(p, speed(), M.one()), M.lead_ok(p, speed(), M.one())), iq, lead_far(p, A.pred(d), ip, pos_mono(d, 1n+A.pred(d), p, ip, le_succ_pred(d), pp)), pq, i1, i2, ff, de, e12, be, bd, {==}, {==})

def stay3_40(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp1: pos(A.pred(d), p1), +pq: pos(e, q), +pr: pos(f, r),
  +i1n: I40(c, x, 1n, A.pred(d), vs, 1n), +i2: I40(c, x, 2n, e, vs, 0n), +i3: I40(c, x, 3n, f, vs, 0n), +ff: F40(c, x, 3n, tu),
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n)) ->
    Res40(c, vs, tu, stay3q(x, p1, M.follow(q, p1, speed(), M.one()), r)):
  +iQ = {in_belt(M.follow(q, p1, speed(), M.one()), M.follow_ok(q, p1, speed(), M.one())) : T.Below(M.follow(q, p1, speed(), M.one()), M.one())}
  +pQ = {follow_far(q, p1, e, A.pred(d), iq, ip1, pq, pp1, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==})) : pos(mx(A.pred(e), Nat.add(12n, A.pred(d))), M.follow(q, p1, speed(), M.one()))}
  +le12 = {le_mx_r(A.pred(e), Nat.add(12n, A.pred(d))) : Le(Nat.add(12n, A.pred(d)), mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +de1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d)))], (le12, Unit{}), {==}) : Le(A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +i2n = {mx_le3(A.pred(e), Nat.add(12n, A.pred(d)), 80n, 1n, Nat.add(Nat.add(c, Nat.mul(40n, Nat.add(x, 2n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(e), c, x, vs, e], (i2, (pred_step(e, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [e], (e12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}], [A.pred(d), c, x, vs], (i1n, Unit{}), {==})) : I40(c, x, 2n, mx(A.pred(e), Nat.add(12n, A.pred(d))), vs, 1n)}
  +be1 = {mx_add_le(A.pred(e), Nat.add(12n, A.pred(d)), 12n, 53n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(e), e], (be, (pred_le(e), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==})) : Le(Nat.add(mx(A.pred(e), Nat.add(12n, A.pred(d))), 12n), 53n)}
  +iR = {in_belt(M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one()), M.follow_ok(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())) : T.Below(M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one()), M.one())}
  +pR = {follow_far(r, M.follow(q, p1, speed(), M.one()), f, mx(A.pred(e), Nat.add(12n, A.pred(d))), ir, iQ, pr, pQ, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d)))], (be1, Unit{}), {==})) : pos(mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one()))}
  +lf12 = {le_mx_r(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))) : Le(Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))))}
  +ef1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))))], (lf12, Unit{}), {==}) : Le(mx(A.pred(e), Nat.add(12n, A.pred(d))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))))}
  +i3n = {mx_le3(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))), 80n, 1n, Nat.add(Nat.add(c, Nat.mul(40n, Nat.add(x, 3n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(f), c, x, vs, f], (i3, (pred_step(f, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [f], (f12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [mx(A.pred(e), Nat.add(12n, A.pred(d))), c, x, vs], (i2n, Unit{}), {==})) : I40(c, x, 3n, mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), vs, 1n)}
  +lo2 = {M.lower(p1, M.follow(q, p1, speed(), M.one())) : U32}
  (D3{A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))))}, ((ip1, (iQ, (iR, (pp1, (pQ, (pR, (i1n, (i2n, (i3n, (ff, (de1, (ef1, (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d))), A.pred(d)], (le12, Unit{}), {==}), (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), mx(A.pred(e), Nat.add(12n, A.pred(d)))], (lf12, Unit{}), {==}), (mx_le(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))), 53n, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(f), f], (bf, (pred_le(f), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d)))], (be1, Unit{}), {==})), (be1, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}))))))))))))))))),
    (T.below_trans(M.lower(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), lo2, p1, low_l(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), low_l(p1, M.follow(q, p1, speed(), M.one()))), (T.below_trans(M.lower(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), lo2, M.follow(q, p1, speed(), M.one()), low_l(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), low_r(p1, M.follow(q, p1, speed(), M.one()))), (low_r(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), pos_low(mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one()), pos_low(mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), p1, M.follow(q, p1, speed(), M.one()), pos_mono(A.pred(d), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), p1, ip1, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [A.pred(d), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), mx(A.pred(e), Nat.add(12n, A.pred(d)))], (de1, (ef1, Unit{})), {==}), pp1), pos_mono(mx(A.pred(e), Nat.add(12n, A.pred(d))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), M.follow(q, p1, speed(), M.one()), iQ, ef1, pQ)), pR))))))

def core3_40.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp1: pos(A.pred(d), p1), +pq: pos(e, q), +pr: pos(f, r),
  +i1: I40(c, x, 1n, d, vs, 0n), +i2: I40(c, x, 2n, e, vs, 0n), +i3: I40(c, x, 3n, f, vs, 0n), +ff: F40(c, x, 3n, tu),
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res40(c, vs, tu, m3(end, room, x, p1, q, r)):
  match end:
    case False{}:
      stay3_40(c, x, vs, tu, p1, q, r, d, e, f, ip1, iq, ir, pp1, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), i2, i3, ff, de, ef, e12, f12, bf, be, bd)
    case True{}:
      match room:
        case True{}:
          core2_40(c, 1n+x, vs, tu, q, r, e, f, iq, ir, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [e, c, x, vs], (i2, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}], [f, c, x, vs], (i3, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{2n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{3n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), ef, f12, bf, be)
        case False{}:
          stay3_40(c, x, vs, tu, p1, q, r, d, e, f, ip1, iq, ir, pp1, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}), Unit{}))), {==}), i2, i3, ff, de, ef, e12, f12, bf, be, bd)

def core3_40(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip: T.Below(p, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp: pos(d, p), +pq: pos(e, q), +pr: pos(f, r),
  +i1: I40(c, x, 1n, d, vs, 0n), +i2: I40(c, x, 2n, e, vs, 0n), +i3: I40(c, x, 3n, f, vs, 0n), +ff: F40(c, x, 3n, tu),
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n)) ->
    Res40(c, vs, tu, mv3(x, M.lead(p, speed(), M.one()), q, r)):
  core3_40.at(U32.is_le(M.one(), M.lead(p, speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, speed(), M.one()), q, r, d, e, f,
    in_belt(M.lead(p, speed(), M.one()), M.lead_ok(p, speed(), M.one())), iq, ir, lead_far(p, A.pred(d), ip, pos_mono(d, 1n+A.pred(d), p, ip, le_succ_pred(d), pp)), pq, pr,
    i1, i2, i3, ff, de, ef, e12, f12, bf, be, bd, {==}, {==})

def visit_40(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, b: Pos, dl: Dl, +sch: Sch40(c, x, vs, 0n, tu, b, dl)) -> Res40(c, vs, tu, moved(x, b)):
  match b dl:
    case P0{} D0{}:
      (D0{}, (sch, k6()))
    case P1{+p} D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      core1_40(c, x, vs, tu, p, d, ip, pp, i1, ff, bd)
    case P2{+p, +q} D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      core2_40(c, x, vs, tu, p, q, d, e, ip, iq, pp, pq, i1, i2, ff, de, e12, be, bd)
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      core3_40(c, x, vs, tu, p, q, r, d, e, f, ip, iq, ir, pp, pq, pr, i1, i2, i3, ff, de, ef, e12, f12, bf, be, bd)
    case P0{} D1{+d}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P0{})), sch)
    case P0{} D2{+d, +e}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P0{})), sch)
    case P0{} D3{+d, +e, +f}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P0{})), sch)
    case P1{+p} D0{}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P1{p})), sch)
    case P1{+p} D2{+d, +e}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P1{p})), sch)
    case P1{+p} D3{+d, +e, +f}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P1{p})), sch)
    case P2{+p, +q} D0{}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P2{p, q})), sch)
    case P2{+p, +q} D1{+d}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P2{p, q})), sch)
    case P2{+p, +q} D3{+d, +e, +f}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P2{p, q})), sch)
    case P3{+p, +q, +r} D0{}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P3{p, q, r})), sch)
    case P3{+p, +q, +r} D1{+d}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P3{p, q, r})), sch)
    case P3{+p, +q, +r} D2{+d, +e}:
      Empty.absurd(Res40(c, vs, tu, moved(x, P3{p, q, r})), sch)

# ---- A line with period 20 ----

def I20(+c: Nat, +x: Nat, +j: Nat, +d: Nat, +vs: Nat, +vb: Nat) -> Data:
  Le(Nat.add(Nat.add(d, 80n), vb), Nat.add(Nat.add(c, Nat.mul(20n, Nat.add(x, j))), vs))

def F20(+c: Nat, +x: Nat, +n: Nat, +tu: Nat) -> Data:
  Le(Nat.add(109n, tu), Nat.add(c, Nat.mul(20n, Nat.add(Nat.add(x, n), 1n))))

# c = cc + sigma, x the stock, vs and vb: the smelter and this belt were visited in this tick (0 or 1).
def Sch20(+c: Nat, +x: Nat, +vs: Nat, +vb: Nat, +tu: Nat, b: Pos, dl: Dl) -> Data:
  match b dl:
    case P0{} D0{}:
      F20(c, x, 0n, tu)
    case P1{+p} D1{+d}:
      M.Both(T.Below(p, M.one()), M.Both(pos(d, p), M.Both(I20(c, x, 1n, d, vs, vb), M.Both(F20(c, x, 1n, tu), Le(d, 53n)))))
    case P2{+p, +q} D2{+d, +e}:
      M.Both(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), M.Both(pos(d, p), M.Both(pos(e, q), M.Both(I20(c, x, 1n, d, vs, vb), M.Both(I20(c, x, 2n, e, vs, vb), M.Both(F20(c, x, 2n, tu), M.Both(Le(d, e), M.Both(Le(12n, e), M.Both(Le(e, 53n), Le(Nat.add(d, 12n), 53n)))))))))))
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      M.Both(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), M.Both(T.Below(r, M.one()), M.Both(pos(d, p), M.Both(pos(e, q), M.Both(pos(f, r), M.Both(I20(c, x, 1n, d, vs, vb), M.Both(I20(c, x, 2n, e, vs, vb), M.Both(I20(c, x, 3n, f, vs, vb), M.Both(F20(c, x, 3n, tu), M.Both(Le(d, e), M.Both(Le(e, f), M.Both(Le(12n, e), M.Both(Le(12n, f), M.Both(Le(f, 53n), M.Both(Le(Nat.add(e, 12n), 53n), Le(Nat.add(d, 24n), 53n)))))))))))))))))
    case _ _:
      Empty

# After the belt's visit: new deadlines for what is left on it.
def Res20(+c: Nat, +vs: Nat, +tu: Nat, o: Out) -> Data:
  match o:
    case Out{+x, +b, +lo}:
      Sigma<&2, &2, Dl, dl => M.Both(Sch20(c, x, vs, 1n, tu, b, dl), LoF(b, dl, lo))>

def core1_20.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +d: Nat,
  +ip1: T.Below(p1, M.one()), +pp1: pos(A.pred(d), p1), +i1: I20(c, x, 1n, d, vs, 0n), +ff: F20(c, x, 1n, tu), +bd: Le(d, 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res20(c, vs, tu, m1(end, room, x, p1)):
  match end:
    case False{}:
      (D1{A.pred(d)}, ((ip1, (pp1, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}))))), (below_refl(p1), pp1)))
    case True{}:
      match room:
        case True{}:
          (D0{}, (T.lin(T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{0n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), k6()))
        case False{}:
          (D1{A.pred(d)}, ((ip1, (pp1, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{110n}, T.Times{11n, T.V{2n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(110n, Nat.mul(11n, x))}, (A.le_of_lt_false(x, 10n, e2), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}), Unit{}))), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}))))), (below_refl(p1), pp1)))

def core1_20(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +d: Nat,
  +ip: T.Below(p, M.one()), +pp: pos(d, p), +i1: I20(c, x, 1n, d, vs, 0n), +ff: F20(c, x, 1n, tu), +bd: Le(d, 53n)) -> Res20(c, vs, tu, mv1(x, M.lead(p, speed(), M.one()))):
  core1_20.at(U32.is_le(M.one(), M.lead(p, speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, speed(), M.one()), d,
    in_belt(M.lead(p, speed(), M.one()), M.lead_ok(p, speed(), M.one())), lead_far(p, A.pred(d), ip, pos_mono(d, 1n+A.pred(d), p, ip, le_succ_pred(d), pp)), i1, ff, bd, {==}, {==})

def stay2_20(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +d: Nat, +e: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +pp1: pos(A.pred(d), p1), +pq: pos(e, q), +i1n: I20(c, x, 1n, A.pred(d), vs, 1n), +i2: I20(c, x, 2n, e, vs, 0n), +ff: F20(c, x, 2n, tu),
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n)) -> Res20(c, vs, tu, stay2(x, p1, M.follow(q, p1, speed(), M.one()))):
  +iQ = {in_belt(M.follow(q, p1, speed(), M.one()), M.follow_ok(q, p1, speed(), M.one())) : T.Below(M.follow(q, p1, speed(), M.one()), M.one())}
  +pQ = {follow_far(q, p1, e, A.pred(d), iq, ip1, pq, pp1, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==})) : pos(mx(A.pred(e), Nat.add(12n, A.pred(d))), M.follow(q, p1, speed(), M.one()))}
  +le12 = {le_mx_r(A.pred(e), Nat.add(12n, A.pred(d))) : Le(Nat.add(12n, A.pred(d)), mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +de1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d)))], (le12, Unit{}), {==}) : Le(A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +i2n = {mx_le3(A.pred(e), Nat.add(12n, A.pred(d)), 80n, 1n, Nat.add(Nat.add(c, Nat.mul(20n, Nat.add(x, 2n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(e), c, x, vs, e], (i2, (pred_step(e, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [e], (e12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}], [A.pred(d), c, x, vs], (i1n, Unit{}), {==})) : I20(c, x, 2n, mx(A.pred(e), Nat.add(12n, A.pred(d))), vs, 1n)}
  (D2{A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d)))}, ((ip1, (iQ, (pp1, (pQ, (i1n, (i2n, (ff, (de1, (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d))), A.pred(d)], (le12, Unit{}), {==}), (mx_le(A.pred(e), Nat.add(12n, A.pred(d)), 53n, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(e), e], (be, (pred_le(e), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==})), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}))))))))))),
    (low_l(p1, M.follow(q, p1, speed(), M.one())), (low_r(p1, M.follow(q, p1, speed(), M.one())), pos_low(mx(A.pred(e), Nat.add(12n, A.pred(d))), p1, M.follow(q, p1, speed(), M.one()), pos_mono(A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d))), p1, ip1, de1, pp1), pQ)))))

def core2_20.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +d: Nat, +e: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +pp1: pos(A.pred(d), p1), +pq: pos(e, q), +i1: I20(c, x, 1n, d, vs, 0n), +i2: I20(c, x, 2n, e, vs, 0n), +ff: F20(c, x, 2n, tu),
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res20(c, vs, tu, m2(end, room, x, p1, q)):
  match end:
    case False{}:
      stay2_20(c, x, vs, tu, p1, q, d, e, ip1, iq, pp1, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), i2, ff, de, e12, be, bd)
    case True{}:
      match room:
        case True{}:
          core1_20(c, 1n+x, vs, tu, q, e, iq, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [e, c, x, vs], (i2, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), be)
        case False{}:
          stay2_20(c, x, vs, tu, p1, q, d, e, ip1, iq, pp1, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{110n}, T.Times{11n, T.V{2n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(110n, Nat.mul(11n, x))}, (A.le_of_lt_false(x, 10n, e2), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}), Unit{}))), {==}), i2, ff, de, e12, be, bd)

def core2_20(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +q: U32, +d: Nat, +e: Nat,
  +ip: T.Below(p, M.one()), +iq: T.Below(q, M.one()), +pp: pos(d, p), +pq: pos(e, q), +i1: I20(c, x, 1n, d, vs, 0n), +i2: I20(c, x, 2n, e, vs, 0n), +ff: F20(c, x, 2n, tu),
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n)) -> Res20(c, vs, tu, mv2(x, M.lead(p, speed(), M.one()), q)):
  core2_20.at(U32.is_le(M.one(), M.lead(p, speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, speed(), M.one()), q, d, e,
    in_belt(M.lead(p, speed(), M.one()), M.lead_ok(p, speed(), M.one())), iq, lead_far(p, A.pred(d), ip, pos_mono(d, 1n+A.pred(d), p, ip, le_succ_pred(d), pp)), pq, i1, i2, ff, de, e12, be, bd, {==}, {==})

def stay3_20(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp1: pos(A.pred(d), p1), +pq: pos(e, q), +pr: pos(f, r),
  +i1n: I20(c, x, 1n, A.pred(d), vs, 1n), +i2: I20(c, x, 2n, e, vs, 0n), +i3: I20(c, x, 3n, f, vs, 0n), +ff: F20(c, x, 3n, tu),
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n)) ->
    Res20(c, vs, tu, stay3q(x, p1, M.follow(q, p1, speed(), M.one()), r)):
  +iQ = {in_belt(M.follow(q, p1, speed(), M.one()), M.follow_ok(q, p1, speed(), M.one())) : T.Below(M.follow(q, p1, speed(), M.one()), M.one())}
  +pQ = {follow_far(q, p1, e, A.pred(d), iq, ip1, pq, pp1, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==})) : pos(mx(A.pred(e), Nat.add(12n, A.pred(d))), M.follow(q, p1, speed(), M.one()))}
  +le12 = {le_mx_r(A.pred(e), Nat.add(12n, A.pred(d))) : Le(Nat.add(12n, A.pred(d)), mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +de1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d)))], (le12, Unit{}), {==}) : Le(A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +i2n = {mx_le3(A.pred(e), Nat.add(12n, A.pred(d)), 80n, 1n, Nat.add(Nat.add(c, Nat.mul(20n, Nat.add(x, 2n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(e), c, x, vs, e], (i2, (pred_step(e, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [e], (e12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}], [A.pred(d), c, x, vs], (i1n, Unit{}), {==})) : I20(c, x, 2n, mx(A.pred(e), Nat.add(12n, A.pred(d))), vs, 1n)}
  +be1 = {mx_add_le(A.pred(e), Nat.add(12n, A.pred(d)), 12n, 53n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(e), e], (be, (pred_le(e), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==})) : Le(Nat.add(mx(A.pred(e), Nat.add(12n, A.pred(d))), 12n), 53n)}
  +iR = {in_belt(M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one()), M.follow_ok(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())) : T.Below(M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one()), M.one())}
  +pR = {follow_far(r, M.follow(q, p1, speed(), M.one()), f, mx(A.pred(e), Nat.add(12n, A.pred(d))), ir, iQ, pr, pQ, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d)))], (be1, Unit{}), {==})) : pos(mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one()))}
  +lf12 = {le_mx_r(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))) : Le(Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))))}
  +ef1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))))], (lf12, Unit{}), {==}) : Le(mx(A.pred(e), Nat.add(12n, A.pred(d))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))))}
  +i3n = {mx_le3(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))), 80n, 1n, Nat.add(Nat.add(c, Nat.mul(20n, Nat.add(x, 3n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(f), c, x, vs, f], (i3, (pred_step(f, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [f], (f12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [mx(A.pred(e), Nat.add(12n, A.pred(d))), c, x, vs], (i2n, Unit{}), {==})) : I20(c, x, 3n, mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), vs, 1n)}
  +lo2 = {M.lower(p1, M.follow(q, p1, speed(), M.one())) : U32}
  (D3{A.pred(d), mx(A.pred(e), Nat.add(12n, A.pred(d))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))))}, ((ip1, (iQ, (iR, (pp1, (pQ, (pR, (i1n, (i2n, (i3n, (ff, (de1, (ef1, (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d))), A.pred(d)], (le12, Unit{}), {==}), (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), mx(A.pred(e), Nat.add(12n, A.pred(d)))], (lf12, Unit{}), {==}), (mx_le(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))), 53n, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(f), f], (bf, (pred_le(f), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}], [mx(A.pred(e), Nat.add(12n, A.pred(d)))], (be1, Unit{}), {==})), (be1, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}))))))))))))))))),
    (T.below_trans(M.lower(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), lo2, p1, low_l(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), low_l(p1, M.follow(q, p1, speed(), M.one()))), (T.below_trans(M.lower(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), lo2, M.follow(q, p1, speed(), M.one()), low_l(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), low_r(p1, M.follow(q, p1, speed(), M.one()))), (low_r(lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one())), pos_low(mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), lo2, M.follow(r, M.follow(q, p1, speed(), M.one()), speed(), M.one()), pos_low(mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), p1, M.follow(q, p1, speed(), M.one()), pos_mono(A.pred(d), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), p1, ip1, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [A.pred(d), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), mx(A.pred(e), Nat.add(12n, A.pred(d)))], (de1, (ef1, Unit{})), {==}), pp1), pos_mono(mx(A.pred(e), Nat.add(12n, A.pred(d))), mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d))))), M.follow(q, p1, speed(), M.one()), iQ, ef1, pQ)), pR))))))

def core3_20.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp1: pos(A.pred(d), p1), +pq: pos(e, q), +pr: pos(f, r),
  +i1: I20(c, x, 1n, d, vs, 0n), +i2: I20(c, x, 2n, e, vs, 0n), +i3: I20(c, x, 3n, f, vs, 0n), +ff: F20(c, x, 3n, tu),
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res20(c, vs, tu, m3(end, room, x, p1, q, r)):
  match end:
    case False{}:
      stay3_20(c, x, vs, tu, p1, q, r, d, e, f, ip1, iq, ir, pp1, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), i2, i3, ff, de, ef, e12, f12, bf, be, bd)
    case True{}:
      match room:
        case True{}:
          core2_20(c, 1n+x, vs, tu, q, r, e, f, iq, ir, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [e, c, x, vs], (i2, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}], [f, c, x, vs], (i3, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{2n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{3n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), ef, f12, bf, be)
        case False{}:
          stay3_20(c, x, vs, tu, p1, q, r, d, e, f, ip1, iq, ir, pp1, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{110n}, T.Times{11n, T.V{2n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(90n, Nat.mul(9n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : Le(110n, Nat.mul(11n, x))}, (A.le_of_lt_false(x, 10n, e2), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (pred_le(d), Unit{})), {==}), Unit{}))), {==}), i2, i3, ff, de, ef, e12, f12, bf, be, bd)

def core3_20(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip: T.Below(p, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp: pos(d, p), +pq: pos(e, q), +pr: pos(f, r),
  +i1: I20(c, x, 1n, d, vs, 0n), +i2: I20(c, x, 2n, e, vs, 0n), +i3: I20(c, x, 3n, f, vs, 0n), +ff: F20(c, x, 3n, tu),
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n)) ->
    Res20(c, vs, tu, mv3(x, M.lead(p, speed(), M.one()), q, r)):
  core3_20.at(U32.is_le(M.one(), M.lead(p, speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, speed(), M.one()), q, r, d, e, f,
    in_belt(M.lead(p, speed(), M.one()), M.lead_ok(p, speed(), M.one())), iq, ir, lead_far(p, A.pred(d), ip, pos_mono(d, 1n+A.pred(d), p, ip, le_succ_pred(d), pp)), pq, pr,
    i1, i2, i3, ff, de, ef, e12, f12, bf, be, bd, {==}, {==})

def visit_20(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, b: Pos, dl: Dl, +sch: Sch20(c, x, vs, 0n, tu, b, dl)) -> Res20(c, vs, tu, moved(x, b)):
  match b dl:
    case P0{} D0{}:
      (D0{}, (sch, k6()))
    case P1{+p} D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      core1_20(c, x, vs, tu, p, d, ip, pp, i1, ff, bd)
    case P2{+p, +q} D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      core2_20(c, x, vs, tu, p, q, d, e, ip, iq, pp, pq, i1, i2, ff, de, e12, be, bd)
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      core3_20(c, x, vs, tu, p, q, r, d, e, f, ip, iq, ir, pp, pq, pr, i1, i2, i3, ff, de, ef, e12, f12, bf, be, bd)
    case P0{} D1{+d}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P0{})), sch)
    case P0{} D2{+d, +e}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P0{})), sch)
    case P0{} D3{+d, +e, +f}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P0{})), sch)
    case P1{+p} D0{}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P1{p})), sch)
    case P1{+p} D2{+d, +e}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P1{p})), sch)
    case P1{+p} D3{+d, +e, +f}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P1{p})), sch)
    case P2{+p, +q} D0{}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P2{p, q})), sch)
    case P2{+p, +q} D1{+d}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P2{p, q})), sch)
    case P2{+p, +q} D3{+d, +e, +f}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P2{p, q})), sch)
    case P3{+p, +q, +r} D0{}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P3{p, q, r})), sch)
    case P3{+p, +q, +r} D1{+d}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P3{p, q, r})), sch)
    case P3{+p, +q, +r} D2{+d, +e}:
      Empty.absurd(Res20(c, vs, tu, moved(x, P3{p, q, r})), sch)

# ---- Counting in the update lists ----

def at0(x: Nat) -> Bool:
  Nat.is_eq(0n, x)

def at1(x: Nat) -> Bool:
  Nat.is_eq(1n, x)

def at2(x: Nat) -> Bool:
  Nat.is_eq(2n, x)

def at3(x: Nat) -> Bool:
  Nat.is_eq(3n, x)

def big(x: Nat) -> Bool:
  Nat.is_le(8n, x)

def any(x: Nat) -> Bool:
  True{}

# How many entries of xs pass f.
def cf(~f: Nat -> Bool, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(M.ones(f(x)), cf(~f, r))

def cf_app(~f: Nat -> Bool, xs: +List<Nat>, +ys: +List<Nat>) -> {cf(~f, List.append(&2, Nat, xs, ys)) == Nat.add(cf(~f, xs), cf(~f, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(Nat, cf(~f, List.append(&2, Nat, r, ys)), Nat.add(cf(~f, r), cf(~f, ys)), cf_app(~f, r, ys)) :
        {Nat.add(M.ones(f(x)), _) == Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), cf(~f, ys)) : Nat}
      A.le_antisym(Nat.add(M.ones(f(x)), Nat.add(cf(~f, r), cf(~f, ys))), Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), cf(~f, ys)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [M.ones(f(x)), cf(~f, r), cf(~f, ys)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [M.ones(f(x)), cf(~f, r), cf(~f, ys)], Unit{}, {==}))

def cf_rev(~f: Nat -> Bool, xs: +List<Nat>, +acc: +List<Nat>) -> {cf(~f, List.reverse.go(&2, Nat, xs, acc)) == Nat.add(cf(~f, xs), cf(~f, acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(Nat, cf(~f, List.reverse.go(&2, Nat, r, x <> acc)), Nat.add(cf(~f, r), Nat.add(M.ones(f(x)), cf(~f, acc))), cf_rev(~f, r, x <> acc)) :
        {_ == Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), cf(~f, acc)) : Nat}
      A.le_antisym(Nat.add(cf(~f, r), Nat.add(M.ones(f(x)), cf(~f, acc))), Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), cf(~f, acc)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}}, [], [cf(~f, r), M.ones(f(x)), cf(~f, acc)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [M.ones(f(x)), cf(~f, r), cf(~f, acc)], Unit{}, {==}))

def cf_swapgo(~f: Nat -> Bool, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {cf(~f, M.swap.go(t, h, acc)) == Nat.add(Nat.add(M.ones(f(h)), cf(~f, t)), cf(~f, acc)) : Nat}:
  match t:
    case Nil{}:
      %Equal.sym(Nat, cf(~f, List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(cf(~f, acc), 0n), cf_rev(~f, acc, Nil{})) :
        {Nat.add(M.ones(f(h)), _) == Nat.add(Nat.add(M.ones(f(h)), 0n), cf(~f, acc)) : Nat}
      A.le_antisym(Nat.add(M.ones(f(h)), Nat.add(cf(~f, acc), 0n)), Nat.add(Nat.add(M.ones(f(h)), 0n), cf(~f, acc)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, [], [M.ones(f(h)), cf(~f, acc)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [M.ones(f(h)), cf(~f, acc)], Unit{}, {==}))
    case Con{+x, +r}:
      %Equal.sym(Nat, cf(~f, M.swap.go(r, x, h <> acc)), Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), Nat.add(M.ones(f(h)), cf(~f, acc))), cf_swapgo(~f, r, x, h <> acc)) :
        {_ == Nat.add(Nat.add(M.ones(f(h)), Nat.add(M.ones(f(x)), cf(~f, r))), cf(~f, acc)) : Nat}
      A.le_antisym(Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), Nat.add(M.ones(f(h)), cf(~f, acc))), Nat.add(Nat.add(M.ones(f(h)), Nat.add(M.ones(f(x)), cf(~f, r))), cf(~f, acc)), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{1n}}}, T.V{3n}}}, [], [M.ones(f(x)), cf(~f, r), M.ones(f(h)), cf(~f, acc)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{0n}, T.V{3n}}}}, [], [M.ones(f(h)), M.ones(f(x)), cf(~f, r), cf(~f, acc)], Unit{}, {==}))

def cf_swap(~f: Nat -> Bool, todo: +List<Nat>) -> {cf(~f, M.swap(todo)) == cf(~f, todo) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(Nat, cf(~f, M.swap.go(t, h, Nil{})), Nat.add(Nat.add(M.ones(f(h)), cf(~f, t)), 0n), cf_swapgo(~f, t, h, Nil{})) :
        {_ == Nat.add(M.ones(f(h)), cf(~f, t)) : Nat}
      A.le_antisym(Nat.add(Nat.add(M.ones(f(h)), cf(~f, t)), 0n), Nat.add(M.ones(f(h)), cf(~f, t)), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Plus{T.V{0n}, T.V{1n}}}, [], [M.ones(f(h)), cf(~f, t)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [M.ones(f(h)), cf(~f, t)], Unit{}, {==}))

def big8(j: Nat) -> M.Yes(Nat.is_le(8n, 8n+j)):
  match j:
    case 0n:
      {==}
    case 1n+k:
      {==}

# 1 for a belt that sleeps.
def zz(+n: Nat) -> Nat:
  M.ones(Nat.is_eq(n, 60n))

# t..: counts in todo, d..: in done, of the smelter, the three belts, ids past 7, and all; z: the sleeping belts.
# The smelter is listed once, a belt once unless it sleeps, and the lists stay short.
def CnN(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat) -> Data:
  M.Both(Le(Nat.add(t0, d0), 1n), M.Both(Le(1n, Nat.add(t0, d0)), M.Both(Le(Nat.add(Nat.add(t1, d1), z1), 1n), M.Both(Le(1n, Nat.add(Nat.add(t1, d1), z1)), M.Both(Le(Nat.add(Nat.add(t2, d2), z2), 1n), M.Both(Le(1n, Nat.add(Nat.add(t2, d2), z2)), M.Both(Le(Nat.add(Nat.add(t3, d3), z3), 1n), M.Both(Le(1n, Nat.add(Nat.add(t3, d3), z3)), M.Both(Le(Nat.add(tb, db), 0n), Le(Nat.add(Nat.add(Nat.add(Nat.add(tl, dl), z1), z2), z3), 7n))))))))))

def Cn(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat) -> Data:
  CnN(cf(~at0, todo), cf(~at1, todo), cf(~at2, todo), cf(~at3, todo), cf(~big, todo), cf(~any, todo),
    cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(n1), zz(n2), zz(n3))

def cn_pop0(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(Nat.add(1n, t0), t1, t2, t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, Nat.add(1n, d0), d1, d2, d3, db, Nat.add(1n, dl), z1, z2, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [t0, d0], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}], [tl, dl, z1, z2, z3], (c9, Unit{}), {==}))))))))))

def cn_move(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(t0, t1, t2, t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, Nat.add(1n, dl), z1, z2, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}], [tl, dl, z1, z2, z3], (c9, Unit{}), {==}))))))))))

def cn_drop(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(t0, t1, t2, t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, z1, z2, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}], [tl, dl, z1, z2, z3], (c9, Unit{}), {==}))))))))))

def cn_flip(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(0n, 0n, 0n, 0n, 0n, 0n, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(d0, d1, d2, d3, db, dl, 0n, 0n, 0n, 0n, 0n, 0n, z1, z2, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{1n}}], [d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, [T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{0n}}}], [d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}}], [d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}}], [d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}}], [d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{0n}}], [db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{7n}}], [dl, z1, z2, z3], (c9, Unit{}), {==}))))))))))

def cn_stay1(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(t0, Nat.add(1n, t1), t2, t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, d0, Nat.add(1n, d1), d2, d3, db, Nat.add(1n, dl), 0n, z2, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{0n}}}, [], [t1, d1], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{0n}}, T.V{2n}}, T.V{3n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{4n}}, T.V{2n}}, T.V{3n}}, T.K{7n}}], [tl, dl, z2, z3, z1], (c9, Unit{}), {==}))))))))))

def cn_gone1(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(t0, Nat.add(1n, t1), t2, t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, 1n, z2, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}}, [], [t1, d1], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.V{2n}}, T.V{3n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{4n}}, T.V{2n}}, T.V{3n}}, T.K{7n}}], [tl, dl, z2, z3, z1], (c9, Unit{}), {==}))))))))))

def cn_wake1(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +h: Le(1n, z1), +cn: CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(Nat.add(t0, 0n), Nat.add(t1, 1n), Nat.add(t2, 0n), Nat.add(t3, 0n), Nat.add(tb, 0n), Nat.add(tl, 1n), d0, d1, d2, d3, db, dl, 0n, z2, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.K{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.Claim{T.K{1n}, T.V{2n}}], [t1, d1, z1], (c2, (h, Unit{})), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.K{0n}}}, [], [t1, d1], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.K{0n}}, T.V{2n}}, T.V{3n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.V{2n}}, T.V{3n}}, T.K{7n}}, T.Claim{T.K{1n}, T.V{4n}}], [tl, dl, z2, z3, z1], (c9, (h, Unit{})), {==}))))))))))

def cn_stay2(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(t0, t1, Nat.add(1n, t2), t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, d0, d1, Nat.add(1n, d2), d3, db, Nat.add(1n, dl), z1, 0n, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{0n}}}, [], [t2, d2], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, T.K{0n}}, T.V{3n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.V{3n}}, T.K{7n}}], [tl, dl, z1, z3, z2], (c9, Unit{}), {==}))))))))))

def cn_gone2(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(t0, t1, Nat.add(1n, t2), t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, z1, 1n, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}}, [], [t2, d2], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.V{3n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.V{3n}}, T.K{7n}}], [tl, dl, z1, z3, z2], (c9, Unit{}), {==}))))))))))

def cn_wake2(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +h: Le(1n, z2), +cn: CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(Nat.add(t0, 0n), Nat.add(t1, 0n), Nat.add(t2, 1n), Nat.add(t3, 0n), Nat.add(tb, 0n), Nat.add(tl, 1n), d0, d1, d2, d3, db, dl, z1, 0n, z3):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.K{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.Claim{T.K{1n}, T.V{2n}}], [t2, d2, z2], (c4, (h, Unit{})), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.K{0n}}}, [], [t2, d2], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t3, d3, z3], (c7, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.V{2n}}, T.K{0n}}, T.V{3n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.V{3n}}, T.K{7n}}, T.Claim{T.K{1n}, T.V{4n}}], [tl, dl, z1, z3, z2], (c9, (h, Unit{})), {==}))))))))))

def cn_stay3(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(t0, t1, t2, Nat.add(1n, t3), tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, Nat.add(1n, d3), db, Nat.add(1n, dl), z1, z2, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{0n}}}, [], [t3, d3], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, T.V{3n}}, T.K{0n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}], [tl, dl, z1, z2, z3], (c9, Unit{}), {==}))))))))))

def cn_gone3(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: CnN(t0, t1, t2, Nat.add(1n, t3), tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, z1, z2, 1n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t3, d3, z3], (c6, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}}, [], [t3, d3], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{1n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}], [tl, dl, z1, z2, z3], (c9, Unit{}), {==}))))))))))

def cn_wake3(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +h: Le(1n, z3), +cn: CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> CnN(Nat.add(t0, 0n), Nat.add(t1, 0n), Nat.add(t2, 0n), Nat.add(t3, 1n), Nat.add(tb, 0n), Nat.add(tl, 1n), d0, d1, d2, d3, db, dl, z1, z2, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [t0, d0], (c0, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}], [t0, d0], (c1, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t1, d1, z1], (c2, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t1, d1, z1], (c3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}], [t2, d2, z2], (c4, Unit{}), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}], [t2, d2, z2], (c5, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.K{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.Claim{T.K{1n}, T.V{2n}}], [t3, d3, z3], (c6, (h, Unit{})), {==}), (T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.K{0n}}}, [], [t3, d3], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [tb, db], (c8, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{0n}}, T.K{7n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{7n}}, T.Claim{T.K{1n}, T.V{4n}}], [tl, dl, z1, z2, z3], (c9, (h, Unit{})), {==}))))))))))

# ---- Feeds ----

def mn(+a: Nat, +b: Nat) -> Nat:
  pk(Nat.is_le(a, b), a, b)

def mn_le_l.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le(pk(c, a, b), a):
  match c:
    case True{}:
      A.le_refl(a)
    case False{}:
      A.lt_le(b, a, A.lt_of_le_false(a, b, e))

def mn_le_l(+a: Nat, +b: Nat) -> Le(mn(a, b), a):
  mn_le_l.if(Nat.is_le(a, b), a, b, {==})

def mn_le_r.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le(pk(c, a, b), b):
  match c:
    case True{}:
      e
    case False{}:
      A.le_refl(b)

def mn_le_r(+a: Nat, +b: Nat) -> Le(mn(a, b), b):
  mn_le_r.if(Nat.is_le(a, b), a, b, {==})

def le_mn.if(c: Bool, -x: Nat, -a: Nat, -b: Nat, ha: Le(x, a), hb: Le(x, b)) -> Le(x, pk(c, a, b)):
  match c:
    case True{}:
      ha
    case False{}:
      hb

def le_mn(-x: Nat, +a: Nat, +b: Nat, ha: Le(x, a), hb: Le(x, b)) -> Le(x, mn(a, b)):
  le_mn.if(Nat.is_le(a, b), x, a, b, ha, hb)

def pos_mn.if(c: Bool, -d: Nat, -k: Nat, -p: U32, hd: pos(d, p), hk: pos(k, p)) -> pos(pk(c, d, k), p):
  match c:
    case True{}:
      hd
    case False{}:
      hk

def pos_mn(+d: Nat, +k: Nat, -p: U32, hd: pos(d, p), hk: pos(k, p)) -> pos(mn(d, k), p):
  pos_mn.if(Nat.is_le(d, k), d, k, p, hd, hk)

def pk_succ(c: Bool, -x: Nat, -y: Nat) -> {1n+pk(c, x, y) == pk(c, 1n+x, 1n+y) : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def min_eq(a: Nat, b: Nat) -> {Nat.min(a, b) == pk(Nat.is_le(a, b), a, b) : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+(+p) 1n+(+q):
      %Equal.sym(Nat, Nat.min(p, q), pk(Nat.is_le(p, q), p, q), min_eq(p, q)) : {1n+_ == pk(Nat.is_le(p, q), 1n+p, 1n+q) : Nat}
      pk_succ(Nat.is_le(p, q), p, q)

def min_le_l(+a: Nat, +b: Nat) -> Le(Nat.min(a, b), a):
  %Equal.sym(Nat, Nat.min(a, b), pk(Nat.is_le(a, b), a, b), min_eq(a, b)) : Le(_, a)
  mn_le_l(a, b)

def and_no(a: Bool, b: Bool, e: M.No(a && b), hb: M.Yes(b)) -> M.No(a):
  match a:
    case True{}:
      Empty.absurd(M.No(True{}), yes_no(b, hb, e))
    case False{}:
      {==}

def ones_yes(b: Bool, e: M.Yes(b)) -> Le(1n, M.ones(b)):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Le(1n, 0n), M.clash(e))

def ones_no(b: Bool, e: M.No(b)) -> Le(M.ones(b), 0n):
  match b:
    case True{}:
      Empty.absurd(Le(1n, 0n), yes_no(True{}, {==}, e))
    case False{}:
      {==}

# A feed that is held back keeps at least one tick of slack.
def one_up(tu: Nat) -> Nat:
  match tu:
    case 0n:
      1n
    case 1n+j:
      1n+j

def one_up_pos(tu: Nat) -> Le(1n, one_up(tu)):
  match tu:
    case 0n:
      {==}
    case 1n+j:
      A.zero_le(j)

# An open entrance: every deadline is at most 18.
def cut(dl: Dl) -> Dl:
  match dl:
    case D0{}:
      D0{}
    case D1{+d}:
      D1{mn(d, 18n)}
    case D2{+d, +e}:
      D2{mn(d, 18n), mn(e, 18n)}
    case D3{+d, +e, +f}:
      D3{mn(d, 18n), mn(e, 18n), mn(f, 18n)}

def snoc29(dl: Dl) -> Dl:
  match dl:
    case D0{}:
      D1{29n}
    case D1{d}:
      D2{d, 29n}
    case D2{d, e}:
      D3{d, e, 29n}
    case D3{d, e, f}:
      D3{d, e, f}

def Last29(dl: Dl) -> Data:
  match dl:
    case D0{}:
      Unit
    case D1{d}:
      Le(d, 29n)
    case D2{d, e}:
      Le(e, 29n)
    case D3{d, e, f}:
      Le(f, 29n)

# A belt with items is awake; no belt naps past 60.
def Nz(b: Pos, +n: Nat) -> Data:
  match b:
    case P0{}:
      Le(n, 60n)
    case P1{p}:
      {n == 0n : Nat}
    case P2{p, q}:
      {n == 0n : Nat}
    case P3{p, q, r}:
      {n == 0n : Nat}

def nz_pushed(b: Pos) -> Nz(pushed(b), 0n):
  match b:
    case P0{}:
      {==}
    case P1{p}:
      {==}
    case P2{p, q}:
      {==}
    case P3{p, q, r}:
      {==}

def go_shut(rounds: Nat, +k: Nat, +open: Bool, +unit: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>, +e: M.No(can3(open, b))) ->
    {mfill.go(rounds, k, open, unit, Fd{level, count, b, n, todo}) == Fd{level, count, b, n, todo} : Fd}:
  match rounds:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Bool, can3(open, b), False{}, e) : {mfill.go(p, k, open, unit, mfed(Nat.is_le(unit, level) && _, k, level, unit, count, b, n, todo)) == Fd{level, count, b, n, todo} : Fd}
      %Equal.sym(Bool, Nat.is_le(unit, level) && False{}, False{}, and_false(Nat.is_le(unit, level))) : {mfill.go(p, k, open, unit, mfed(_, k, level, unit, count, b, n, todo)) == Fd{level, count, b, n, todo} : Fd}
      go_shut(p, k, open, unit, level, count, b, n, todo, e)

def cn_push1(woke: Bool, +todo: +List<Nat>, +done: +List<Nat>, +n: Nat, +na: Nat, +nb: Nat, +e: {Nat.is_eq(n, 60n) == woke : Bool},
  +cn: Cn(todo, done, n, na, nb)) -> Cn(M.wake(woke, 1n, todo), done, 0n, na, nb):
  match woke:
    case True{}:
      %Equal.sym(Nat, cf(~at0, List.append(&2, Nat, todo, [1n])), Nat.add(cf(~at0, todo), 0n), cf_app(~at0, todo, [1n])) : CnN(_, cf(~at1, List.append(&2, Nat, todo, [1n])), cf(~at2, List.append(&2, Nat, todo, [1n])), cf(~at3, List.append(&2, Nat, todo, [1n])), cf(~big, List.append(&2, Nat, todo, [1n])), cf(~any, List.append(&2, Nat, todo, [1n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(0n), zz(na), zz(nb))
      %Equal.sym(Nat, cf(~at1, List.append(&2, Nat, todo, [1n])), Nat.add(cf(~at1, todo), 1n), cf_app(~at1, todo, [1n])) : CnN(Nat.add(cf(~at0, todo), 0n), _, cf(~at2, List.append(&2, Nat, todo, [1n])), cf(~at3, List.append(&2, Nat, todo, [1n])), cf(~big, List.append(&2, Nat, todo, [1n])), cf(~any, List.append(&2, Nat, todo, [1n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(0n), zz(na), zz(nb))
      %Equal.sym(Nat, cf(~at2, List.append(&2, Nat, todo, [1n])), Nat.add(cf(~at2, todo), 0n), cf_app(~at2, todo, [1n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 1n), _, cf(~at3, List.append(&2, Nat, todo, [1n])), cf(~big, List.append(&2, Nat, todo, [1n])), cf(~any, List.append(&2, Nat, todo, [1n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(0n), zz(na), zz(nb))
      %Equal.sym(Nat, cf(~at3, List.append(&2, Nat, todo, [1n])), Nat.add(cf(~at3, todo), 0n), cf_app(~at3, todo, [1n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 1n), Nat.add(cf(~at2, todo), 0n), _, cf(~big, List.append(&2, Nat, todo, [1n])), cf(~any, List.append(&2, Nat, todo, [1n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(0n), zz(na), zz(nb))
      %Equal.sym(Nat, cf(~big, List.append(&2, Nat, todo, [1n])), Nat.add(cf(~big, todo), 0n), cf_app(~big, todo, [1n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 1n), Nat.add(cf(~at2, todo), 0n), Nat.add(cf(~at3, todo), 0n), _, cf(~any, List.append(&2, Nat, todo, [1n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(0n), zz(na), zz(nb))
      %Equal.sym(Nat, cf(~any, List.append(&2, Nat, todo, [1n])), Nat.add(cf(~any, todo), 1n), cf_app(~any, todo, [1n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 1n), Nat.add(cf(~at2, todo), 0n), Nat.add(cf(~at3, todo), 0n), Nat.add(cf(~big, todo), 0n), _, cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(0n), zz(na), zz(nb))
      cn_wake1(cf(~at0, todo), cf(~at1, todo), cf(~at2, todo), cf(~at3, todo), cf(~big, todo), cf(~any, todo), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(n), zz(na), zz(nb), ones_yes(Nat.is_eq(n, 60n), e), cn)
    case False{}:
      %e : CnN(cf(~at0, todo), cf(~at1, todo), cf(~at2, todo), cf(~at3, todo), cf(~big, todo), cf(~any, todo), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), M.ones(_), zz(na), zz(nb))
      cn

def cn_push2(woke: Bool, +todo: +List<Nat>, +done: +List<Nat>, +n: Nat, +na: Nat, +nb: Nat, +e: {Nat.is_eq(n, 60n) == woke : Bool},
  +cn: Cn(todo, done, na, n, nb)) -> Cn(M.wake(woke, 2n, todo), done, na, 0n, nb):
  match woke:
    case True{}:
      %Equal.sym(Nat, cf(~at0, List.append(&2, Nat, todo, [2n])), Nat.add(cf(~at0, todo), 0n), cf_app(~at0, todo, [2n])) : CnN(_, cf(~at1, List.append(&2, Nat, todo, [2n])), cf(~at2, List.append(&2, Nat, todo, [2n])), cf(~at3, List.append(&2, Nat, todo, [2n])), cf(~big, List.append(&2, Nat, todo, [2n])), cf(~any, List.append(&2, Nat, todo, [2n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(0n), zz(nb))
      %Equal.sym(Nat, cf(~at1, List.append(&2, Nat, todo, [2n])), Nat.add(cf(~at1, todo), 0n), cf_app(~at1, todo, [2n])) : CnN(Nat.add(cf(~at0, todo), 0n), _, cf(~at2, List.append(&2, Nat, todo, [2n])), cf(~at3, List.append(&2, Nat, todo, [2n])), cf(~big, List.append(&2, Nat, todo, [2n])), cf(~any, List.append(&2, Nat, todo, [2n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(0n), zz(nb))
      %Equal.sym(Nat, cf(~at2, List.append(&2, Nat, todo, [2n])), Nat.add(cf(~at2, todo), 1n), cf_app(~at2, todo, [2n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 0n), _, cf(~at3, List.append(&2, Nat, todo, [2n])), cf(~big, List.append(&2, Nat, todo, [2n])), cf(~any, List.append(&2, Nat, todo, [2n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(0n), zz(nb))
      %Equal.sym(Nat, cf(~at3, List.append(&2, Nat, todo, [2n])), Nat.add(cf(~at3, todo), 0n), cf_app(~at3, todo, [2n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 0n), Nat.add(cf(~at2, todo), 1n), _, cf(~big, List.append(&2, Nat, todo, [2n])), cf(~any, List.append(&2, Nat, todo, [2n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(0n), zz(nb))
      %Equal.sym(Nat, cf(~big, List.append(&2, Nat, todo, [2n])), Nat.add(cf(~big, todo), 0n), cf_app(~big, todo, [2n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 0n), Nat.add(cf(~at2, todo), 1n), Nat.add(cf(~at3, todo), 0n), _, cf(~any, List.append(&2, Nat, todo, [2n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(0n), zz(nb))
      %Equal.sym(Nat, cf(~any, List.append(&2, Nat, todo, [2n])), Nat.add(cf(~any, todo), 1n), cf_app(~any, todo, [2n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 0n), Nat.add(cf(~at2, todo), 1n), Nat.add(cf(~at3, todo), 0n), Nat.add(cf(~big, todo), 0n), _, cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(0n), zz(nb))
      cn_wake2(cf(~at0, todo), cf(~at1, todo), cf(~at2, todo), cf(~at3, todo), cf(~big, todo), cf(~any, todo), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(n), zz(nb), ones_yes(Nat.is_eq(n, 60n), e), cn)
    case False{}:
      %e : CnN(cf(~at0, todo), cf(~at1, todo), cf(~at2, todo), cf(~at3, todo), cf(~big, todo), cf(~any, todo), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), M.ones(_), zz(nb))
      cn

def cn_push3(woke: Bool, +todo: +List<Nat>, +done: +List<Nat>, +n: Nat, +na: Nat, +nb: Nat, +e: {Nat.is_eq(n, 60n) == woke : Bool},
  +cn: Cn(todo, done, na, nb, n)) -> Cn(M.wake(woke, 3n, todo), done, na, nb, 0n):
  match woke:
    case True{}:
      %Equal.sym(Nat, cf(~at0, List.append(&2, Nat, todo, [3n])), Nat.add(cf(~at0, todo), 0n), cf_app(~at0, todo, [3n])) : CnN(_, cf(~at1, List.append(&2, Nat, todo, [3n])), cf(~at2, List.append(&2, Nat, todo, [3n])), cf(~at3, List.append(&2, Nat, todo, [3n])), cf(~big, List.append(&2, Nat, todo, [3n])), cf(~any, List.append(&2, Nat, todo, [3n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(nb), zz(0n))
      %Equal.sym(Nat, cf(~at1, List.append(&2, Nat, todo, [3n])), Nat.add(cf(~at1, todo), 0n), cf_app(~at1, todo, [3n])) : CnN(Nat.add(cf(~at0, todo), 0n), _, cf(~at2, List.append(&2, Nat, todo, [3n])), cf(~at3, List.append(&2, Nat, todo, [3n])), cf(~big, List.append(&2, Nat, todo, [3n])), cf(~any, List.append(&2, Nat, todo, [3n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(nb), zz(0n))
      %Equal.sym(Nat, cf(~at2, List.append(&2, Nat, todo, [3n])), Nat.add(cf(~at2, todo), 0n), cf_app(~at2, todo, [3n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 0n), _, cf(~at3, List.append(&2, Nat, todo, [3n])), cf(~big, List.append(&2, Nat, todo, [3n])), cf(~any, List.append(&2, Nat, todo, [3n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(nb), zz(0n))
      %Equal.sym(Nat, cf(~at3, List.append(&2, Nat, todo, [3n])), Nat.add(cf(~at3, todo), 1n), cf_app(~at3, todo, [3n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 0n), Nat.add(cf(~at2, todo), 0n), _, cf(~big, List.append(&2, Nat, todo, [3n])), cf(~any, List.append(&2, Nat, todo, [3n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(nb), zz(0n))
      %Equal.sym(Nat, cf(~big, List.append(&2, Nat, todo, [3n])), Nat.add(cf(~big, todo), 0n), cf_app(~big, todo, [3n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 0n), Nat.add(cf(~at2, todo), 0n), Nat.add(cf(~at3, todo), 1n), _, cf(~any, List.append(&2, Nat, todo, [3n])), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(nb), zz(0n))
      %Equal.sym(Nat, cf(~any, List.append(&2, Nat, todo, [3n])), Nat.add(cf(~any, todo), 1n), cf_app(~any, todo, [3n])) : CnN(Nat.add(cf(~at0, todo), 0n), Nat.add(cf(~at1, todo), 0n), Nat.add(cf(~at2, todo), 0n), Nat.add(cf(~at3, todo), 1n), Nat.add(cf(~big, todo), 0n), _, cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(nb), zz(0n))
      cn_wake3(cf(~at0, todo), cf(~at1, todo), cf(~at2, todo), cf(~at3, todo), cf(~big, todo), cf(~any, todo), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(nb), zz(n), ones_yes(Nat.is_eq(n, 60n), e), cn)
    case False{}:
      %e : CnN(cf(~at0, todo), cf(~at1, todo), cf(~at2, todo), cf(~at3, todo), cf(~big, todo), cf(~any, todo), cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(na), zz(nb), M.ones(_))
      cn

# ---- The feed of belt 1 (period 40) ----

# The backlog covers the time to the next release: 40 md unit + rho unit <= 40 md level + md unit tu.
def K40(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat) -> Data:
  Le(Nat.add(Nat.mul(40n, Nat.mul(md, u)), Nat.mul(rho, u)), Nat.add(Nat.mul(40n, Nat.mul(md, level)), Nat.mul(Nat.mul(md, u), tu)))

def k_cast40(+md: Nat, +u: Nat, +rho: Nat, -a: Nat, -b: Nat, +tu: Nat, e: {a == b : Nat}, k: K40(md, u, rho, a, tu)) -> K40(md, u, rho, b, tu):
  %e : K40(md, u, rho, _, tu)
  k

# A tick's supply is at least a tick's demand.
def k_supply40(+md: Nat, +u: Nat, +r: Nat, +kd: Nat, +num: Nat, +level: Nat, +tu: Nat, +k: K40(md, u, r, level, tu),
  +sup: Le(Nat.mul(kd, u), Nat.mul(40n, Nat.mul(md, num)))) -> K40(md, u, Nat.add(r, kd), Nat.add(num, level), tu):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{3n}, T.Times{40n, T.V{4n}}}, T.Times{40n, T.V{5n}}}}, T.Claim{T.Times{40n, T.Plus{T.V{5n}, T.V{4n}}}, T.Times{40n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(Nat.add(r, kd), u), Nat.mul(md, Nat.add(num, level)), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, level), Nat.mul(md, num)], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{40n, T.V{3n}}}, T.Times{40n, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{5n}}, T.Plus{T.Times{40n, T.V{3n}}, T.V{2n}}}, T.Claim{T.V{6n}, T.Times{40n, T.V{4n}}}, T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{6n}}}], [Nat.mul(md, u), Nat.mul(Nat.add(r, kd), u), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, level), Nat.mul(md, num), Nat.mul(r, u), Nat.mul(kd, u)], (k, (sup, (A.le_of_eq(Nat.mul(Nat.add(r, kd), u), Nat.add(Nat.mul(r, u), Nat.mul(kd, u)), A.add_mul(r, kd, u)), Unit{}))), {==}) : Le(Nat.add(Nat.mul(40n, Nat.mul(md, u)), Nat.mul(Nat.add(r, kd), u)), Nat.add(Nat.add(Nat.mul(Nat.mul(md, u), tu), Nat.mul(40n, Nat.mul(md, level))), Nat.mul(40n, Nat.mul(md, num))))}, (A.mul_le_mul_l(40n, Nat.add(Nat.mul(md, num), Nat.mul(md, level)), Nat.mul(md, Nat.add(num, level)), A.le_of_eq(Nat.add(Nat.mul(md, num), Nat.mul(md, level)), Nat.mul(md, Nat.add(num, level)), Equal.sym(Nat, Nat.mul(md, Nat.add(num, level)), Nat.add(Nat.mul(md, num), Nat.mul(md, level)), A.mul_add(md, num, level)))), Unit{})), {==})

# A release: one unit less backlog, 40 ticks more slack.
def k_round40(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat, +k: K40(md, u, rho, level, tu), +has: M.Yes(Nat.is_le(u, level))) ->
    K40(md, u, rho, Nat.sub(level, u), Nat.add(40n, tu)):
  +k2 = {k_cast40(md, u, rho, level, Nat.add(u, Nat.sub(level, u)), tu, Equal.sym(Nat, Nat.add(u, Nat.sub(level, u)), level, A.add_sub_of_le(u, level, has)), k) : K40(md, u, rho, Nat.add(u, Nat.sub(level, u)), tu)}
  T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, T.Claim{T.Times{40n, T.V{0n}}, T.V{4n}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, Nat.sub(level, u)), Nat.mul(Nat.mul(md, u), Nat.add(40n, tu)), Nat.mul(Nat.mul(md, u), 40n)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{4n}}, T.V{0n}}, T.Plus{T.Times{40n, T.V{5n}}, T.V{6n}}}, T.Claim{T.Times{40n, T.V{5n}}, T.Times{40n, T.Plus{T.V{4n}, T.V{2n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{3n}}], [Nat.mul(rho, u), Nat.mul(Nat.mul(md, u), 40n), Nat.mul(md, Nat.sub(level, u)), Nat.mul(Nat.mul(md, u), Nat.add(40n, tu)), Nat.mul(md, u), Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.mul(Nat.mul(md, u), tu)], (k2, (A.mul_le_mul_l(40n, Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.add(Nat.mul(md, u), Nat.mul(md, Nat.sub(level, u))), A.le_of_eq(Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.add(Nat.mul(md, u), Nat.mul(md, Nat.sub(level, u))), A.mul_add(md, u, Nat.sub(level, u)))), (A.le_of_eq(Nat.add(Nat.mul(Nat.mul(md, u), 40n), Nat.mul(Nat.mul(md, u), tu)), Nat.mul(Nat.mul(md, u), Nat.add(40n, tu)), Equal.sym(Nat, Nat.mul(Nat.mul(md, u), Nat.add(40n, tu)), Nat.add(Nat.mul(Nat.mul(md, u), 40n), Nat.mul(Nat.mul(md, u), tu)), A.mul_add(Nat.mul(md, u), 40n, tu))), Unit{}))), {==}) : Le(Nat.add(Nat.mul(rho, u), Nat.mul(Nat.mul(md, u), 40n)), Nat.add(Nat.mul(40n, Nat.mul(md, Nat.sub(level, u))), Nat.mul(Nat.mul(md, u), Nat.add(40n, tu))))}, (A.le_of_eq(Nat.mul(40n, Nat.mul(md, u)), Nat.mul(Nat.mul(md, u), 40n), A.mul_comm(40n, Nat.mul(md, u))), Unit{})), {==})

def k_pick40(c: Bool, +md: Nat, +u: Nat, +rho: Nat, -a: Nat, -b: Nat, +tu: Nat, ka: K40(md, u, rho, a, tu), kb: K40(md, u, rho, b, tu)) -> K40(md, u, rho, pk(c, a, b), tu):
  match c:
    case True{}:
      ka
    case False{}:
      kb

# The backlog is capped at five units, which is more than a tick's demand ever needs.
def k_cap40(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat, +k: K40(md, u, rho, level, tu), +rho2: Le(rho, Nat.add(md, md))) ->
    K40(md, u, rho, Nat.min(level, Nat.mul(5n, u)), tu):
  %Equal.sym(Nat, Nat.min(level, Nat.mul(5n, u)), pk(Nat.is_le(level, Nat.mul(5n, u)), level, Nat.mul(5n, u)), min_eq(level, Nat.mul(5n, u))) : K40(md, u, rho, _, tu)
  k_pick40(Nat.is_le(level, Nat.mul(5n, u)), md, u, rho, level, Nat.mul(5n, u), tu, k,
    T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{0n}, T.V{0n}}}, T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.V{0n}}}, T.Times{40n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, Nat.mul(5n, u)), Nat.mul(Nat.mul(md, u), tu), Nat.mul(Nat.add(md, md), u)], (A.mul_le_mul_r(rho, Nat.add(md, md), u, rho2), (A.le_of_eq(Nat.mul(Nat.add(md, md), u), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.add_mul(md, md, u)), (A.mul_le_mul_l(40n, Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.mul(5n, u)), A.le_trans(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Nat.mul(md, Nat.mul(5n, u)), A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Equal.sym(Nat, Nat.mul(md, Nat.add(u, u)), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.mul_add(md, u, u))), A.mul_le_mul_l(md, Nat.add(u, u), Nat.mul(5n, u), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.Times{5n, T.V{0n}}}, [], [u], Unit{}, {==})))), Unit{}))), {==}))

def k_up40(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, tu: Nat, +k: K40(md, u, rho, level, tu)) -> K40(md, u, rho, level, one_up(tu)):
  match tu:
    case 0n:
      T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), 1n), Nat.mul(Nat.mul(md, u), 0n)], (k, (A.mul_le_mul_l(Nat.mul(md, u), 0n, 1n, k8()), Unit{})), {==})
    case 1n+j:
      k

# A feed short of a unit still has slack: the next release is not due yet.
def k_pos40(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, tu: Nat, +k: K40(md, u, rho, level, tu), +lt: Le(1n+level, u), +md1: Le(1n, md)) -> Le(1n, tu):
  match tu:
    case 0n:
      T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{1n}}}, T.K{0n}}, T.Claim{T.K{40n}, T.Times{40n, T.V{1n}}}], [Nat.mul(rho, u), md], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{40n, T.V{2n}}, T.V{0n}}, T.Plus{T.Times{40n, T.V{3n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.Times{40n, T.Plus{T.V{1n}, T.V{3n}}}, T.Times{40n, T.V{2n}}}], [Nat.mul(rho, u), md, Nat.mul(md, u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), 0n)], (k, (A.le_of_eq(Nat.mul(Nat.mul(md, u), 0n), 0n, A.mul_zero(Nat.mul(md, u))), (A.mul_le_mul_l(40n, Nat.add(md, Nat.mul(md, level)), Nat.mul(md, u), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{4n}, T.V{2n}}], [md, Nat.mul(md, level), Nat.mul(md, u), Nat.mul(level, md), Nat.mul(md, 1n+level)], (A.le_of_eq(Nat.add(md, Nat.mul(level, md)), Nat.mul(md, 1n+level), Equal.sym(Nat, Nat.mul(md, 1n+level), Nat.mul(1n+level, md), A.mul_comm(md, 1n+level))), (A.le_of_eq(Nat.mul(md, level), Nat.mul(level, md), A.mul_comm(md, level)), (A.mul_le_mul_l(md, 1n+level, u, lt), Unit{}))), {==})), Unit{}))), {==}) : Le(Nat.add(Nat.mul(rho, u), Nat.mul(40n, md)), 0n)}, (A.mul_le_mul_l(40n, 1n, md, md1), Unit{})), {==})
    case 1n+j:
      A.zero_le(j)

# An open entrance lets every deadline drop to 18.
def repick40(+c: Nat, +x: Nat, +tu: Nat, b: Pos, dl: Dl, +lo: U32, +sch: Sch40(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +opn: T.Below(M.gap(), lo)) -> M.Both(Sch40(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl))):
  match b dl:
    case P0{} D0{}:
      (sch, Unit{})
    case P1{+p} D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      (+lp, +ld) = lof
      ((ip, (pos_mn(d, 18n, p, pp, open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(d, 18n), c, x, d], (i1, (mn_le_l(d, 18n), Unit{})), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(d, 18n)], (mn_le_r(d, 18n), Unit{}), {==}))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(d, 18n)], (mn_le_r(d, 18n), Unit{}), {==}))
    case P2{+p, +q} D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      (+lp, +l0) = lof
      (+lq, +ld) = l0
      ((ip, (iq, (pos_mn(d, 18n, p, pp, open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (pos_mn(e, 18n, q, pq, open18(q, iq, T.below_trans(M.gap(), lo, q, opn, lq))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(d, 18n), c, x, d], (i1, (mn_le_l(d, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(e, 18n), c, x, e], (i2, (mn_le_l(e, 18n), Unit{})), {==}), (ff, (le_mn(mn(d, 18n), e, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [mn(d, 18n), e, d], (mn_le_l(d, 18n), (de, Unit{})), {==}), mn_le_r(d, 18n)), (le_mn(12n, e, 18n, e12, k9()), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(e, 18n)], (mn_le_r(e, 18n), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(d, 18n)], (mn_le_r(d, 18n), Unit{}), {==}))))))))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(e, 18n)], (mn_le_r(e, 18n), Unit{}), {==}))
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      (+lp, +l0) = lof
      (+lq, +l1) = l0
      (+lr, +ld) = l1
      ((ip, (iq, (ir, (pos_mn(d, 18n, p, pp, open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (pos_mn(e, 18n, q, pq, open18(q, iq, T.below_trans(M.gap(), lo, q, opn, lq))), (pos_mn(f, 18n, r, pr, open18(r, ir, T.below_trans(M.gap(), lo, r, opn, lr))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(d, 18n), c, x, d], (i1, (mn_le_l(d, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(e, 18n), c, x, e], (i2, (mn_le_l(e, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{3n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.V{2n}, T.K{3n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(f, 18n), c, x, f], (i3, (mn_le_l(f, 18n), Unit{})), {==}), (ff, (le_mn(mn(d, 18n), e, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [mn(d, 18n), e, d], (mn_le_l(d, 18n), (de, Unit{})), {==}), mn_le_r(d, 18n)), (le_mn(mn(e, 18n), f, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [mn(e, 18n), f, e], (mn_le_l(e, 18n), (ef, Unit{})), {==}), mn_le_r(e, 18n)), (le_mn(12n, e, 18n, e12, k9()), (le_mn(12n, f, 18n, f12, k9()), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(f, 18n)], (mn_le_r(f, 18n), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(e, 18n)], (mn_le_r(e, 18n), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(d, 18n)], (mn_le_r(d, 18n), Unit{}), {==}))))))))))))))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(f, 18n)], (mn_le_r(f, 18n), Unit{}), {==}))
    case P0{} D1{+d}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P0{}, cut(D1{d})), Last29(cut(D1{d}))), sch)
    case P0{} D2{+d, +e}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P0{}, cut(D2{d, e})), Last29(cut(D2{d, e}))), sch)
    case P0{} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P0{}, cut(D3{d, e, f})), Last29(cut(D3{d, e, f}))), sch)
    case P1{+p} D0{}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P1{p}, cut(D0{})), Last29(cut(D0{}))), sch)
    case P1{+p} D2{+d, +e}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P1{p}, cut(D2{d, e})), Last29(cut(D2{d, e}))), sch)
    case P1{+p} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P1{p}, cut(D3{d, e, f})), Last29(cut(D3{d, e, f}))), sch)
    case P2{+p, +q} D0{}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P2{p, q}, cut(D0{})), Last29(cut(D0{}))), sch)
    case P2{+p, +q} D1{+d}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P2{p, q}, cut(D1{d})), Last29(cut(D1{d}))), sch)
    case P2{+p, +q} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P2{p, q}, cut(D3{d, e, f})), Last29(cut(D3{d, e, f}))), sch)
    case P3{+p, +q, +r} D0{}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P3{p, q, r}, cut(D0{})), Last29(cut(D0{}))), sch)
    case P3{+p, +q, +r} D1{+d}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P3{p, q, r}, cut(D1{d})), Last29(cut(D1{d}))), sch)
    case P3{+p, +q, +r} D2{+d, +e}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, tu, P3{p, q, r}, cut(D2{d, e})), Last29(cut(D2{d, e}))), sch)

# A new item at the entrance, due in 29 visits; the next release is 40 ticks further away.
def add40(+c: Nat, +x: Nat, +tu: Nat, b: Pos, dl: Dl, +sch: Sch40(c, x, 0n, 0n, tu, b, dl), +l29: Last29(dl), +room: M.Yes(can3(True{}, b))) -> M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl))):
  match b dl:
    case P0{} D0{}:
      ((k7(), (pos_new(), (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.V{1n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.K{109n}, T.V{2n}}, T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}}}}], [c, x, tu], (sch, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{109n}, T.Plus{T.K{40n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}}}}], [tu, c, x], (sch, Unit{}), {==}), k11())))), k10())
    case P1{+p} D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      ((ip, (k7(), (pp, (pos_new(), (i1, (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.V{1n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.K{109n}, T.V{2n}}, T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.K{1n}}, T.K{1n}}}}}], [c, x, tu], (ff, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{109n}, T.Plus{T.K{40n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), (l29, (k12(), (k11(), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{29n}}], [d], (l29, Unit{}), {==}))))))))))), k10())
    case P2{+p, +q} D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      ((ip, (iq, (k7(), (pp, (pq, (pos_new(), (i1, (i2, (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.V{1n}, T.K{3n}}}}, T.K{0n}}}, [], [c, x], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{109n}, T.Plus{T.K{40n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{3n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), (de, (l29, (e12, (k12(), (k11(), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{29n}}], [e], (l29, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{29n}}, T.Claim{T.V{0n}, T.V{1n}}], [d, e], (l29, (de, Unit{})), {==}))))))))))))))))), k10())
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P3{p, q, r}), snoc29(D3{d, e, f})), Last29(snoc29(D3{d, e, f}))), M.clash(room))
    case P0{} D1{+d}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P0{}), snoc29(D1{d})), Last29(snoc29(D1{d}))), sch)
    case P0{} D2{+d, +e}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P0{}), snoc29(D2{d, e})), Last29(snoc29(D2{d, e}))), sch)
    case P0{} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P0{}), snoc29(D3{d, e, f})), Last29(snoc29(D3{d, e, f}))), sch)
    case P1{+p} D0{}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P1{p}), snoc29(D0{})), Last29(snoc29(D0{}))), sch)
    case P1{+p} D2{+d, +e}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P1{p}), snoc29(D2{d, e})), Last29(snoc29(D2{d, e}))), sch)
    case P1{+p} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P1{p}), snoc29(D3{d, e, f})), Last29(snoc29(D3{d, e, f}))), sch)
    case P2{+p, +q} D0{}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P2{p, q}), snoc29(D0{})), Last29(snoc29(D0{}))), sch)
    case P2{+p, +q} D1{+d}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P2{p, q}), snoc29(D1{d})), Last29(snoc29(D1{d}))), sch)
    case P2{+p, +q} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P2{p, q}), snoc29(D3{d, e, f})), Last29(snoc29(D3{d, e, f}))), sch)
    case P3{+p, +q, +r} D0{}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P3{p, q, r}), snoc29(D0{})), Last29(snoc29(D0{}))), sch)
    case P3{+p, +q, +r} D1{+d}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P3{p, q, r}), snoc29(D1{d})), Last29(snoc29(D1{d}))), sch)
    case P3{+p, +q, +r} D2{+d, +e}:
      Empty.absurd(M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(P3{p, q, r}), snoc29(D2{d, e})), Last29(snoc29(D2{d, e}))), sch)

# A shut entrance: the last item is at least 18 visits from the end, which leaves a tick of slack.
def shut40(tu: Nat, +c: Nat, +x: Nat, b: Pos, dl: Dl, +lo: U32, +sch: Sch40(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +shut: M.No(U32.is_le(M.gap(), lo))) -> Sch40(c, x, 0n, 0n, one_up(tu), b, dl):
  match tu:
    case 1n+j:
      sch
    case 0n:
      match b dl:
        case P0{} D0{}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P0{}, D0{}), yes_no(U32.is_le(M.gap(), lo), lof, shut))
        case P1{+p} D1{+d}:
          (+ip, +r0) = sch
          (+pp, +r1) = r0
          (+i1, +r2) = r1
          (+ff, +bd) = r2
          (+lp, +ld) = lof
          (ip, (pp, (i1, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.V{1n}, T.K{1n}}}}, T.K{0n}}}], [c, x, d], (i1, Unit{}), {==}), bd))))
        case P2{+p, +q} D2{+d, +e}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+pp, +r2) = r1
          (+pq, +r3) = r2
          (+i1, +r4) = r3
          (+i2, +r5) = r4
          (+ff, +r6) = r5
          (+de, +r7) = r6
          (+e12, +r8) = r7
          (+be, +bd) = r8
          (+lp, +l0) = lof
          (+lq, +ld) = l0
          (ip, (iq, (pp, (pq, (i1, (i2, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.K{2n}}, T.K{1n}}}}}, [], [c, x], Unit{}, {==}), (de, (e12, (be, bd))))))))))
        case P3{+p, +q, +r} D3{+d, +e, +f}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+ir, +r2) = r1
          (+pp, +r3) = r2
          (+pq, +r4) = r3
          (+pr, +r5) = r4
          (+i1, +r6) = r5
          (+i2, +r7) = r6
          (+i3, +r8) = r7
          (+ff, +r9) = r8
          (+de, +r10) = r9
          (+ef, +r11) = r10
          (+e12, +r12) = r11
          (+f12, +r13) = r12
          (+bf, +r14) = r13
          (+be, +bd) = r14
          (+lp, +l0) = lof
          (+lq, +l1) = l0
          (+lr, +ld) = l1
          (ip, (iq, (ir, (pp, (pq, (pr, (i1, (i2, (i3, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.K{3n}}, T.K{1n}}}}}, [], [c, x], Unit{}, {==}), (de, (ef, (e12, (f12, (bf, (be, bd))))))))))))))))
        case P0{} D1{+d}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P0{}, D1{d}), sch)
        case P0{} D2{+d, +e}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P0{}, D2{d, e}), sch)
        case P0{} D3{+d, +e, +f}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P0{}, D3{d, e, f}), sch)
        case P1{+p} D0{}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P1{p}, D0{}), sch)
        case P1{+p} D2{+d, +e}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P1{p}, D2{d, e}), sch)
        case P1{+p} D3{+d, +e, +f}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P1{p}, D3{d, e, f}), sch)
        case P2{+p, +q} D0{}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P2{p, q}, D0{}), sch)
        case P2{+p, +q} D1{+d}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P2{p, q}, D1{d}), sch)
        case P2{+p, +q} D3{+d, +e, +f}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P2{p, q}, D3{d, e, f}), sch)
        case P3{+p, +q, +r} D0{}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P3{p, q, r}, D0{}), sch)
        case P3{+p, +q, +r} D1{+d}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P3{p, q, r}, D1{d}), sch)
        case P3{+p, +q, +r} D2{+d, +e}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P3{p, q, r}, D2{d, e}), sch)

# A full belt: the same from the third item, at least 12 visits from the end.
def full40(tu: Nat, +c: Nat, +x: Nat, +p: U32, +q: U32, +r: U32, dl: Dl, +sch: Sch40(c, x, 0n, 0n, tu, P3{p, q, r}, dl)) -> Sch40(c, x, 0n, 0n, one_up(tu), P3{p, q, r}, dl):
  match tu:
    case 1n+j:
      sch
    case 0n:
      match dl:
        case D3{+d, +e, +f}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+ir, +r2) = r1
          (+pp, +r3) = r2
          (+pq, +r4) = r3
          (+pr, +r5) = r4
          (+i1, +r6) = r5
          (+i2, +r7) = r6
          (+i3, +r8) = r7
          (+ff, +r9) = r8
          (+de, +r10) = r9
          (+ef, +r11) = r10
          (+e12, +r12) = r11
          (+f12, +r13) = r12
          (+bf, +r14) = r13
          (+be, +bd) = r14
          (ip, (iq, (ir, (pp, (pq, (pr, (i1, (i2, (i3, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.K{3n}}, T.K{1n}}}}}, [], [c, x], Unit{}, {==}), (de, (ef, (e12, (f12, (bf, (be, bd))))))))))))))))
        case D0{}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P3{p, q, r}, D0{}), sch)
        case D1{+d}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P3{p, q, r}, D1{d}), sch)
        case D2{+d, +e}:
          Empty.absurd(Sch40(c, x, 0n, 0n, 1n, P3{p, q, r}, D2{d, e}), sch)

# Between the rounds of a feed: the schedule with the items released so far (tu and dl are picked by the proof).
def FI40(+q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd) -> Data:
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => M.Both(Sch40(c, x, 0n, 0n, tu, b, dl), M.Both(Last29(dl), M.Both(K40(md, u, rho, level, tu), M.Both(Le(q, tu), M.Both(Nz(b, n), M.Both(Le(Nat.add(Nat.mul(count, u), level), tot), Cn(todo, done, n, na, nb)))))))>>

# After the feed.
def FO40(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd) -> Data:
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => M.Both(Sch40(c, x, 0n, 0n, tu, b, dl), M.Both(K40(md, u, rho, level, tu), M.Both(Le(1n, tu), M.Both(Nz(b, n), M.Both(Le(Nat.add(Nat.mul(count, u), level), tot), Cn(todo, done, n, na, nb))))))>>

def rel40(+q0: Nat, +q1: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(u, level)), +room: M.Yes(can3(True{}, b)), +le: Le(q1, 40n), +fi: FI40(q0, c, x, md, u, rho, tot, done, na, nb, Fd{level, count, b, n, todo})) ->
    FI40(q1, c, x, md, u, rho, tot, done, na, nb, Fd{Nat.sub(level, u), 1n+count, pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), 1n, todo)}):
  (+tu, +r0) = fi
  (+dl, +r1) = r0
  (+sch, +r0) = r1
  (+l29, +r1) = r0
  (+kk, +r2) = r1
  (+ql, +r3) = r2
  (+nz, +r4) = r3
  (+fr, +cn) = r4
  +ad = {add40(c, x, tu, b, dl, sch, l29, room) : M.Both(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)))}
  (Nat.add(40n, tu), (snoc29(dl), (T.first(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)), ad), (T.second(Sch40(c, x, 0n, 0n, Nat.add(40n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)), ad), (k_round40(md, u, rho, level, tu, kk, has), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{40n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{40n}}], [q1, tu], (le, Unit{}), {==}), (nz_pushed(b), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}], [u, Nat.mul(count, u), Nat.sub(level, u), tot, level], (fr, (A.le_of_eq(Nat.add(u, Nat.sub(level, u)), level, A.add_sub_of_le(u, level, has)), Unit{})), {==}), cn_push1(Nat.is_eq(n, 60n), todo, done, n, na, nb, {==}, cn)))))))))

def round40(ok: Bool, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(u, level) && can3(True{}, b) == ok : Bool}, +le: Le(q, 40n), +fi: FI40(q, c, x, md, u, rho, tot, done, na, nb, Fd{level, count, b, n, todo})) -> FI40(q, c, x, md, u, rho, tot, done, na, nb, mfed(ok, 1n, level, u, count, b, n, todo)):
  match ok:
    case True{}:
      rel40(q, q, c, x, md, u, rho, tot, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(u, level), can3(True{}, b), e), M.right(Nat.is_le(u, level), can3(True{}, b), e), le, fi)
    case False{}:
      fi

def go40(rounds: Nat, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +le: Le(q, 40n), +fi: FI40(q, c, x, md, u, rho, tot, done, na, nb, f)) -> FI40(q, c, x, md, u, rho, tot, done, na, nb, mfill.go(rounds, 1n, True{}, u, f)):
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case Fd{+level, +count, +b, +n, +todo}:
          go40(p, q, c, x, md, u, rho, tot, done, na, nb, mfed(Nat.is_le(u, level) && can3(True{}, b), 1n, level, u, count, b, n, todo), le, round40(Nat.is_le(u, level) && can3(True{}, b), q, c, x, md, u, rho, tot, done, na, nb, level, count, b, n, todo, {==}, le, fi))

# The first round: either an item goes in, or the backlog is short of a unit and K gives the slack.
def first40(ok: Bool, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(u, level) && can3(True{}, b) == ok : Bool}, +free: M.Yes(can3(True{}, b)), +md1: Le(1n, md), +fi: FI40(0n, c, x, md, u, rho, tot, done, na, nb, Fd{level, count, b, n, todo})) -> FI40(1n, c, x, md, u, rho, tot, done, na, nb, mfed(ok, 1n, level, u, count, b, n, todo)):
  match ok:
    case True{}:
      rel40(0n, 1n, c, x, md, u, rho, tot, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(u, level), can3(True{}, b), e), M.right(Nat.is_le(u, level), can3(True{}, b), e), k13(), fi)
    case False{}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r0) = r1
      (+l29, +r1) = r0
      (+kk, +r2) = r1
      (+ql, +r3) = r2
      (+nz, +r4) = r3
      (+fr, +cn) = r4
      (tu, (dl, (sch, (l29, (kk, (k_pos40(md, u, rho, level, tu, kk, A.succ_le_of_lt(level, u, A.lt_of_le_false(u, level, and_no(Nat.is_le(u, level), can3(True{}, b), e, free))), md1), (nz, (fr, cn))))))))

def fi_fo40(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +fi: FI40(1n, c, x, md, u, rho, tot, done, na, nb, f)) -> FO40(c, x, md, u, rho, tot, done, na, nb, f):
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r0) = r1
      (+l29, +r1) = r0
      (+kk, +r2) = r1
      (+ql, +r3) = r2
      (+nz, +r4) = r3
      (+fr, +cn) = r4
      (tu, (dl, (sch, (kk, (ql, (nz, (fr, cn)))))))

def cap40(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +rho2: Le(rho, Nat.add(md, md)), +fo: FO40(c, x, md, u, rho, tot, done, na, nb, f)) -> FO40(c, x, md, u, rho, tot, done, na, nb, mcap(u, f)):
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
      (+sch, +r0) = r1
      (+kk, +r1) = r0
      (+ql, +r2) = r1
      (+nz, +r3) = r2
      (+fr, +cn) = r3
      (tu, (dl, (sch, (k_cap40(md, u, rho, level, tu, kk, rho2), (ql, (nz, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [Nat.mul(count, u), Nat.min(level, Nat.mul(5n, u)), tot, level], (fr, (min_le_l(level, Nat.mul(5n, u)), Unit{})), {==}), cn)))))))

# An open entrance with room: the items go in.
def feed_open40(+c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +rc: Nat, +kd: Nat, +num: Nat, +level: Nat, +opn: T.Below(M.gap(), lo),
  +sch: Sch40(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kk: K40(md, u, rc, level, tu), +nz: Nz(b, n), +cn: Cn(todo, done, n, na, nb),
  +sup: Le(Nat.mul(kd, u), Nat.mul(40n, Nat.mul(md, num))), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md)), +free: M.Yes(can3(True{}, b))) ->
    FO40(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mcap(u, mfill.go(5n, 1n, True{}, u, mfed(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), 1n, Nat.add(num, level), u, 0n, b, n, todo)))):
  +rp = {repick40(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both(Sch40(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)))}
  cap40(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mfill.go(5n, 1n, True{}, u, mfed(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), 1n, Nat.add(num, level), u, 0n, b, n, todo)), rho2,
    fi_fo40(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mfill.go(5n, 1n, True{}, u, mfed(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), 1n, Nat.add(num, level), u, 0n, b, n, todo)),
      go40(5n, 1n, c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mfed(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), 1n, Nat.add(num, level), u, 0n, b, n, todo), k13(),
        first40(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, Nat.add(num, level), 0n, b, n, todo, {==}, free, md1,
          (tu, (cut(dl), (T.first(Sch40(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)), rp), (T.second(Sch40(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)), rp), (k_supply40(md, u, rc, kd, num, level, tu, kk, sup), (A.zero_le(tu), (nz, (A.le_refl(Nat.add(num, level)), cn))))))))))))

# The feed of belt 1: the schedule holds after it, with the demand of this tick added to the clock.
def feed40(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +rc: Nat, +kd: Nat, +num: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch40(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kk: K40(md, u, rc, level, tu), +nz: Nz(b, n), +cn: Cn(todo, done, n, na, nb),
  +sup: Le(Nat.mul(kd, u), Nat.mul(40n, Nat.mul(md, num))), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO40(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mfill(1n, open, num, u, level, b, n, todo)):
  match open:
    case False{}:
      %Equal.sym(Fd, mfill.go(6n, 1n, False{}, u, Fd{Nat.add(num, level), 0n, b, n, todo}), Fd{Nat.add(num, level), 0n, b, n, todo}, go_shut(6n, 1n, False{}, u, Nat.add(num, level), 0n, b, n, todo, {==})) : FO40(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mcap(u, _))
      cap40(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, Fd{Nat.add(num, level), 0n, b, n, todo}, rho2, (one_up(tu), (dl, (shut40(tu, c, x, b, dl, lo, sch, lof, eo), (k_up40(md, u, Nat.add(rc, kd), Nat.add(num, level), tu, k_supply40(md, u, rc, kd, num, level, tu, kk, sup)), (one_up_pos(tu), (nz, (A.le_refl(Nat.add(num, level)), cn))))))))
    case True{}:
      match b:
        case P0{}:
          feed_open40(c, x, tu, P0{}, dl, lo, n, todo, done, na, nb, md, u, rc, kd, num, level, eo, sch, lof, kk, nz, cn, sup, md1, rho2, {==})
        case P1{+p}:
          feed_open40(c, x, tu, P1{p}, dl, lo, n, todo, done, na, nb, md, u, rc, kd, num, level, eo, sch, lof, kk, nz, cn, sup, md1, rho2, {==})
        case P2{+p, +q}:
          feed_open40(c, x, tu, P2{p, q}, dl, lo, n, todo, done, na, nb, md, u, rc, kd, num, level, eo, sch, lof, kk, nz, cn, sup, md1, rho2, {==})
        case P3{+p, +q, +r}:
          %Equal.sym(Fd, mfill.go(6n, 1n, True{}, u, Fd{Nat.add(num, level), 0n, P3{p, q, r}, n, todo}), Fd{Nat.add(num, level), 0n, P3{p, q, r}, n, todo}, go_shut(6n, 1n, True{}, u, Nat.add(num, level), 0n, P3{p, q, r}, n, todo, {==})) : FO40(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mcap(u, _))
          cap40(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, Fd{Nat.add(num, level), 0n, P3{p, q, r}, n, todo}, rho2, (one_up(tu), (dl, (full40(tu, c, x, p, q, r, dl, sch), (k_up40(md, u, Nat.add(rc, kd), Nat.add(num, level), tu, k_supply40(md, u, rc, kd, num, level, tu, kk, sup)), (one_up_pos(tu), (nz, (A.le_refl(Nat.add(num, level)), cn))))))))

# ---- The feed of belt 2 (period 20) ----

# The backlog covers the time to the next release: 20 md unit + rho unit <= 20 md level + md unit tu.
def K20(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat) -> Data:
  Le(Nat.add(Nat.mul(20n, Nat.mul(md, u)), Nat.mul(rho, u)), Nat.add(Nat.mul(20n, Nat.mul(md, level)), Nat.mul(Nat.mul(md, u), tu)))

def k_cast20(+md: Nat, +u: Nat, +rho: Nat, -a: Nat, -b: Nat, +tu: Nat, e: {a == b : Nat}, k: K20(md, u, rho, a, tu)) -> K20(md, u, rho, b, tu):
  %e : K20(md, u, rho, _, tu)
  k

# A tick's supply is at least a tick's demand.
def k_supply20(+md: Nat, +u: Nat, +r: Nat, +kd: Nat, +num: Nat, +level: Nat, +tu: Nat, +k: K20(md, u, r, level, tu),
  +sup: Le(Nat.mul(kd, u), Nat.mul(20n, Nat.mul(md, num)))) -> K20(md, u, Nat.add(r, kd), Nat.add(num, level), tu):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{3n}, T.Times{20n, T.V{4n}}}, T.Times{20n, T.V{5n}}}}, T.Claim{T.Times{20n, T.Plus{T.V{5n}, T.V{4n}}}, T.Times{20n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(Nat.add(r, kd), u), Nat.mul(md, Nat.add(num, level)), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, level), Nat.mul(md, num)], ({T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{20n, T.V{3n}}}, T.Times{20n, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{5n}}, T.Plus{T.Times{20n, T.V{3n}}, T.V{2n}}}, T.Claim{T.V{6n}, T.Times{20n, T.V{4n}}}, T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{6n}}}], [Nat.mul(md, u), Nat.mul(Nat.add(r, kd), u), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, level), Nat.mul(md, num), Nat.mul(r, u), Nat.mul(kd, u)], (k, (sup, (A.le_of_eq(Nat.mul(Nat.add(r, kd), u), Nat.add(Nat.mul(r, u), Nat.mul(kd, u)), A.add_mul(r, kd, u)), Unit{}))), {==}) : Le(Nat.add(Nat.mul(20n, Nat.mul(md, u)), Nat.mul(Nat.add(r, kd), u)), Nat.add(Nat.add(Nat.mul(Nat.mul(md, u), tu), Nat.mul(20n, Nat.mul(md, level))), Nat.mul(20n, Nat.mul(md, num))))}, (A.mul_le_mul_l(20n, Nat.add(Nat.mul(md, num), Nat.mul(md, level)), Nat.mul(md, Nat.add(num, level)), A.le_of_eq(Nat.add(Nat.mul(md, num), Nat.mul(md, level)), Nat.mul(md, Nat.add(num, level)), Equal.sym(Nat, Nat.mul(md, Nat.add(num, level)), Nat.add(Nat.mul(md, num), Nat.mul(md, level)), A.mul_add(md, num, level)))), Unit{})), {==})

# A release: one unit less backlog, 20 ticks more slack.
def k_round20(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat, +k: K20(md, u, rho, level, tu), +has: M.Yes(Nat.is_le(u, level))) ->
    K20(md, u, rho, Nat.sub(level, u), Nat.add(20n, tu)):
  +k2 = {k_cast20(md, u, rho, level, Nat.add(u, Nat.sub(level, u)), tu, Equal.sym(Nat, Nat.add(u, Nat.sub(level, u)), level, A.add_sub_of_le(u, level, has)), k) : K20(md, u, rho, Nat.add(u, Nat.sub(level, u)), tu)}
  T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, T.Claim{T.Times{20n, T.V{0n}}, T.V{4n}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, Nat.sub(level, u)), Nat.mul(Nat.mul(md, u), Nat.add(20n, tu)), Nat.mul(Nat.mul(md, u), 20n)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{20n, T.V{4n}}, T.V{0n}}, T.Plus{T.Times{20n, T.V{5n}}, T.V{6n}}}, T.Claim{T.Times{20n, T.V{5n}}, T.Times{20n, T.Plus{T.V{4n}, T.V{2n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{3n}}], [Nat.mul(rho, u), Nat.mul(Nat.mul(md, u), 20n), Nat.mul(md, Nat.sub(level, u)), Nat.mul(Nat.mul(md, u), Nat.add(20n, tu)), Nat.mul(md, u), Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.mul(Nat.mul(md, u), tu)], (k2, (A.mul_le_mul_l(20n, Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.add(Nat.mul(md, u), Nat.mul(md, Nat.sub(level, u))), A.le_of_eq(Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.add(Nat.mul(md, u), Nat.mul(md, Nat.sub(level, u))), A.mul_add(md, u, Nat.sub(level, u)))), (A.le_of_eq(Nat.add(Nat.mul(Nat.mul(md, u), 20n), Nat.mul(Nat.mul(md, u), tu)), Nat.mul(Nat.mul(md, u), Nat.add(20n, tu)), Equal.sym(Nat, Nat.mul(Nat.mul(md, u), Nat.add(20n, tu)), Nat.add(Nat.mul(Nat.mul(md, u), 20n), Nat.mul(Nat.mul(md, u), tu)), A.mul_add(Nat.mul(md, u), 20n, tu))), Unit{}))), {==}) : Le(Nat.add(Nat.mul(rho, u), Nat.mul(Nat.mul(md, u), 20n)), Nat.add(Nat.mul(20n, Nat.mul(md, Nat.sub(level, u))), Nat.mul(Nat.mul(md, u), Nat.add(20n, tu))))}, (A.le_of_eq(Nat.mul(20n, Nat.mul(md, u)), Nat.mul(Nat.mul(md, u), 20n), A.mul_comm(20n, Nat.mul(md, u))), Unit{})), {==})

def k_pick20(c: Bool, +md: Nat, +u: Nat, +rho: Nat, -a: Nat, -b: Nat, +tu: Nat, ka: K20(md, u, rho, a, tu), kb: K20(md, u, rho, b, tu)) -> K20(md, u, rho, pk(c, a, b), tu):
  match c:
    case True{}:
      ka
    case False{}:
      kb

# The backlog is capped at five units, which is more than a tick's demand ever needs.
def k_cap20(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat, +k: K20(md, u, rho, level, tu), +rho2: Le(rho, Nat.add(md, md))) ->
    K20(md, u, rho, Nat.min(level, Nat.mul(5n, u)), tu):
  %Equal.sym(Nat, Nat.min(level, Nat.mul(5n, u)), pk(Nat.is_le(level, Nat.mul(5n, u)), level, Nat.mul(5n, u)), min_eq(level, Nat.mul(5n, u))) : K20(md, u, rho, _, tu)
  k_pick20(Nat.is_le(level, Nat.mul(5n, u)), md, u, rho, level, Nat.mul(5n, u), tu, k,
    T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{0n}, T.V{0n}}}, T.Claim{T.Times{20n, T.Plus{T.V{0n}, T.V{0n}}}, T.Times{20n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, Nat.mul(5n, u)), Nat.mul(Nat.mul(md, u), tu), Nat.mul(Nat.add(md, md), u)], (A.mul_le_mul_r(rho, Nat.add(md, md), u, rho2), (A.le_of_eq(Nat.mul(Nat.add(md, md), u), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.add_mul(md, md, u)), (A.mul_le_mul_l(20n, Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.mul(5n, u)), A.le_trans(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Nat.mul(md, Nat.mul(5n, u)), A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Equal.sym(Nat, Nat.mul(md, Nat.add(u, u)), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.mul_add(md, u, u))), A.mul_le_mul_l(md, Nat.add(u, u), Nat.mul(5n, u), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.Times{5n, T.V{0n}}}, [], [u], Unit{}, {==})))), Unit{}))), {==}))

def k_up20(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, tu: Nat, +k: K20(md, u, rho, level, tu)) -> K20(md, u, rho, level, one_up(tu)):
  match tu:
    case 0n:
      T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), 1n), Nat.mul(Nat.mul(md, u), 0n)], (k, (A.mul_le_mul_l(Nat.mul(md, u), 0n, 1n, k8()), Unit{})), {==})
    case 1n+j:
      k

# A feed short of a unit still has slack: the next release is not due yet.
def k_pos20(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, tu: Nat, +k: K20(md, u, rho, level, tu), +lt: Le(1n+level, u), +md1: Le(1n, md)) -> Le(1n, tu):
  match tu:
    case 0n:
      T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{20n, T.V{1n}}}, T.K{0n}}, T.Claim{T.K{20n}, T.Times{20n, T.V{1n}}}], [Nat.mul(rho, u), md], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{20n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{20n, T.V{2n}}, T.V{0n}}, T.Plus{T.Times{20n, T.V{3n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.Times{20n, T.Plus{T.V{1n}, T.V{3n}}}, T.Times{20n, T.V{2n}}}], [Nat.mul(rho, u), md, Nat.mul(md, u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), 0n)], (k, (A.le_of_eq(Nat.mul(Nat.mul(md, u), 0n), 0n, A.mul_zero(Nat.mul(md, u))), (A.mul_le_mul_l(20n, Nat.add(md, Nat.mul(md, level)), Nat.mul(md, u), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{4n}, T.V{2n}}], [md, Nat.mul(md, level), Nat.mul(md, u), Nat.mul(level, md), Nat.mul(md, 1n+level)], (A.le_of_eq(Nat.add(md, Nat.mul(level, md)), Nat.mul(md, 1n+level), Equal.sym(Nat, Nat.mul(md, 1n+level), Nat.mul(1n+level, md), A.mul_comm(md, 1n+level))), (A.le_of_eq(Nat.mul(md, level), Nat.mul(level, md), A.mul_comm(md, level)), (A.mul_le_mul_l(md, 1n+level, u, lt), Unit{}))), {==})), Unit{}))), {==}) : Le(Nat.add(Nat.mul(rho, u), Nat.mul(20n, md)), 0n)}, (A.mul_le_mul_l(20n, 1n, md, md1), Unit{})), {==})
    case 1n+j:
      A.zero_le(j)

# An open entrance lets every deadline drop to 18.
def repick20(+c: Nat, +x: Nat, +tu: Nat, b: Pos, dl: Dl, +lo: U32, +sch: Sch20(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +opn: T.Below(M.gap(), lo)) -> M.Both(Sch20(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl))):
  match b dl:
    case P0{} D0{}:
      (sch, Unit{})
    case P1{+p} D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      (+lp, +ld) = lof
      ((ip, (pos_mn(d, 18n, p, pp, open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(d, 18n), c, x, d], (i1, (mn_le_l(d, 18n), Unit{})), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(d, 18n)], (mn_le_r(d, 18n), Unit{}), {==}))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(d, 18n)], (mn_le_r(d, 18n), Unit{}), {==}))
    case P2{+p, +q} D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      (+lp, +l0) = lof
      (+lq, +ld) = l0
      ((ip, (iq, (pos_mn(d, 18n, p, pp, open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (pos_mn(e, 18n, q, pq, open18(q, iq, T.below_trans(M.gap(), lo, q, opn, lq))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(d, 18n), c, x, d], (i1, (mn_le_l(d, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(e, 18n), c, x, e], (i2, (mn_le_l(e, 18n), Unit{})), {==}), (ff, (le_mn(mn(d, 18n), e, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [mn(d, 18n), e, d], (mn_le_l(d, 18n), (de, Unit{})), {==}), mn_le_r(d, 18n)), (le_mn(12n, e, 18n, e12, k9()), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(e, 18n)], (mn_le_r(e, 18n), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(d, 18n)], (mn_le_r(d, 18n), Unit{}), {==}))))))))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(e, 18n)], (mn_le_r(e, 18n), Unit{}), {==}))
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      (+lp, +l0) = lof
      (+lq, +l1) = l0
      (+lr, +ld) = l1
      ((ip, (iq, (ir, (pos_mn(d, 18n, p, pp, open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (pos_mn(e, 18n, q, pq, open18(q, iq, T.below_trans(M.gap(), lo, q, opn, lq))), (pos_mn(f, 18n, r, pr, open18(r, ir, T.below_trans(M.gap(), lo, r, opn, lr))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(d, 18n), c, x, d], (i1, (mn_le_l(d, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(e, 18n), c, x, e], (i2, (mn_le_l(e, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{3n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.K{3n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [mn(f, 18n), c, x, f], (i3, (mn_le_l(f, 18n), Unit{})), {==}), (ff, (le_mn(mn(d, 18n), e, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [mn(d, 18n), e, d], (mn_le_l(d, 18n), (de, Unit{})), {==}), mn_le_r(d, 18n)), (le_mn(mn(e, 18n), f, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [mn(e, 18n), f, e], (mn_le_l(e, 18n), (ef, Unit{})), {==}), mn_le_r(e, 18n)), (le_mn(12n, e, 18n, e12, k9()), (le_mn(12n, f, 18n, f12, k9()), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(f, 18n)], (mn_le_r(f, 18n), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(e, 18n)], (mn_le_r(e, 18n), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(d, 18n)], (mn_le_r(d, 18n), Unit{}), {==}))))))))))))))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [mn(f, 18n)], (mn_le_r(f, 18n), Unit{}), {==}))
    case P0{} D1{+d}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P0{}, cut(D1{d})), Last29(cut(D1{d}))), sch)
    case P0{} D2{+d, +e}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P0{}, cut(D2{d, e})), Last29(cut(D2{d, e}))), sch)
    case P0{} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P0{}, cut(D3{d, e, f})), Last29(cut(D3{d, e, f}))), sch)
    case P1{+p} D0{}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P1{p}, cut(D0{})), Last29(cut(D0{}))), sch)
    case P1{+p} D2{+d, +e}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P1{p}, cut(D2{d, e})), Last29(cut(D2{d, e}))), sch)
    case P1{+p} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P1{p}, cut(D3{d, e, f})), Last29(cut(D3{d, e, f}))), sch)
    case P2{+p, +q} D0{}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P2{p, q}, cut(D0{})), Last29(cut(D0{}))), sch)
    case P2{+p, +q} D1{+d}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P2{p, q}, cut(D1{d})), Last29(cut(D1{d}))), sch)
    case P2{+p, +q} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P2{p, q}, cut(D3{d, e, f})), Last29(cut(D3{d, e, f}))), sch)
    case P3{+p, +q, +r} D0{}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P3{p, q, r}, cut(D0{})), Last29(cut(D0{}))), sch)
    case P3{+p, +q, +r} D1{+d}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P3{p, q, r}, cut(D1{d})), Last29(cut(D1{d}))), sch)
    case P3{+p, +q, +r} D2{+d, +e}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, tu, P3{p, q, r}, cut(D2{d, e})), Last29(cut(D2{d, e}))), sch)

# A new item at the entrance, due in 29 visits; the next release is 20 ticks further away.
def add20(+c: Nat, +x: Nat, +tu: Nat, b: Pos, dl: Dl, +sch: Sch20(c, x, 0n, 0n, tu, b, dl), +l29: Last29(dl), +room: M.Yes(can3(True{}, b))) -> M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl))):
  match b dl:
    case P0{} D0{}:
      ((k7(), (pos_new(), (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.V{1n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.K{109n}, T.V{2n}}, T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}}}}], [c, x, tu], (sch, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{109n}, T.Plus{T.K{20n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}}}}], [tu, c, x], (sch, Unit{}), {==}), k11())))), k10())
    case P1{+p} D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      ((ip, (k7(), (pp, (pos_new(), (i1, (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.V{1n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.K{109n}, T.V{2n}}, T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.Plus{T.V{1n}, T.K{1n}}, T.K{1n}}}}}], [c, x, tu], (ff, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{109n}, T.Plus{T.K{20n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), (l29, (k12(), (k11(), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{29n}}], [d], (l29, Unit{}), {==}))))))))))), k10())
    case P2{+p, +q} D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      ((ip, (iq, (k7(), (pp, (pq, (pos_new(), (i1, (i2, (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.V{1n}, T.K{3n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.K{109n}, T.V{2n}}, T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.Plus{T.V{1n}, T.K{2n}}, T.K{1n}}}}}], [c, x, tu], (ff, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{109n}, T.Plus{T.K{20n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{3n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{109n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), (de, (l29, (e12, (k12(), (k11(), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{29n}}], [e], (l29, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{29n}}, T.Claim{T.V{0n}, T.V{1n}}], [d, e], (l29, (de, Unit{})), {==}))))))))))))))))), k10())
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P3{p, q, r}), snoc29(D3{d, e, f})), Last29(snoc29(D3{d, e, f}))), M.clash(room))
    case P0{} D1{+d}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P0{}), snoc29(D1{d})), Last29(snoc29(D1{d}))), sch)
    case P0{} D2{+d, +e}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P0{}), snoc29(D2{d, e})), Last29(snoc29(D2{d, e}))), sch)
    case P0{} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P0{}), snoc29(D3{d, e, f})), Last29(snoc29(D3{d, e, f}))), sch)
    case P1{+p} D0{}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P1{p}), snoc29(D0{})), Last29(snoc29(D0{}))), sch)
    case P1{+p} D2{+d, +e}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P1{p}), snoc29(D2{d, e})), Last29(snoc29(D2{d, e}))), sch)
    case P1{+p} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P1{p}), snoc29(D3{d, e, f})), Last29(snoc29(D3{d, e, f}))), sch)
    case P2{+p, +q} D0{}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P2{p, q}), snoc29(D0{})), Last29(snoc29(D0{}))), sch)
    case P2{+p, +q} D1{+d}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P2{p, q}), snoc29(D1{d})), Last29(snoc29(D1{d}))), sch)
    case P2{+p, +q} D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P2{p, q}), snoc29(D3{d, e, f})), Last29(snoc29(D3{d, e, f}))), sch)
    case P3{+p, +q, +r} D0{}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P3{p, q, r}), snoc29(D0{})), Last29(snoc29(D0{}))), sch)
    case P3{+p, +q, +r} D1{+d}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P3{p, q, r}), snoc29(D1{d})), Last29(snoc29(D1{d}))), sch)
    case P3{+p, +q, +r} D2{+d, +e}:
      Empty.absurd(M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(P3{p, q, r}), snoc29(D2{d, e})), Last29(snoc29(D2{d, e}))), sch)

# A shut entrance: the last item is at least 18 visits from the end, which leaves a tick of slack.
def shut20(tu: Nat, +c: Nat, +x: Nat, b: Pos, dl: Dl, +lo: U32, +sch: Sch20(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +shut: M.No(U32.is_le(M.gap(), lo))) -> Sch20(c, x, 0n, 0n, one_up(tu), b, dl):
  match tu:
    case 1n+j:
      sch
    case 0n:
      match b dl:
        case P0{} D0{}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P0{}, D0{}), yes_no(U32.is_le(M.gap(), lo), lof, shut))
        case P1{+p} D1{+d}:
          (+ip, +r0) = sch
          (+pp, +r1) = r0
          (+i1, +r2) = r1
          (+ff, +bd) = r2
          (+lp, +ld) = lof
          (ip, (pp, (i1, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.Plus{T.V{1n}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.V{1n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.K{18n}, T.V{2n}}], [c, x, d], (i1, (shut18(lo, d, T.below_trans(lo, p, M.one(), lp, ip), shut, ld), Unit{})), {==}), bd))))
        case P2{+p, +q} D2{+d, +e}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+pp, +r2) = r1
          (+pq, +r3) = r2
          (+i1, +r4) = r3
          (+i2, +r5) = r4
          (+ff, +r6) = r5
          (+de, +r7) = r6
          (+e12, +r8) = r7
          (+be, +bd) = r8
          (+lp, +l0) = lof
          (+lq, +ld) = l0
          (ip, (iq, (pp, (pq, (i1, (i2, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.Plus{T.V{1n}, T.K{2n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.V{1n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.K{18n}, T.V{2n}}], [c, x, e], (i2, (shut18(lo, e, T.below_trans(lo, p, M.one(), lp, ip), shut, ld), Unit{})), {==}), (de, (e12, (be, bd))))))))))
        case P3{+p, +q, +r} D3{+d, +e, +f}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+ir, +r2) = r1
          (+pp, +r3) = r2
          (+pq, +r4) = r3
          (+pr, +r5) = r4
          (+i1, +r6) = r5
          (+i2, +r7) = r6
          (+i3, +r8) = r7
          (+ff, +r9) = r8
          (+de, +r10) = r9
          (+ef, +r11) = r10
          (+e12, +r12) = r11
          (+f12, +r13) = r12
          (+bf, +r14) = r13
          (+be, +bd) = r14
          (+lp, +l0) = lof
          (+lq, +l1) = l0
          (+lr, +ld) = l1
          (ip, (iq, (ir, (pp, (pq, (pr, (i1, (i2, (i3, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.Plus{T.V{1n}, T.K{3n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.V{1n}, T.K{3n}}}}, T.K{0n}}}, T.Claim{T.K{18n}, T.V{2n}}], [c, x, f], (i3, (shut18(lo, f, T.below_trans(lo, p, M.one(), lp, ip), shut, ld), Unit{})), {==}), (de, (ef, (e12, (f12, (bf, (be, bd))))))))))))))))
        case P0{} D1{+d}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P0{}, D1{d}), sch)
        case P0{} D2{+d, +e}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P0{}, D2{d, e}), sch)
        case P0{} D3{+d, +e, +f}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P0{}, D3{d, e, f}), sch)
        case P1{+p} D0{}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P1{p}, D0{}), sch)
        case P1{+p} D2{+d, +e}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P1{p}, D2{d, e}), sch)
        case P1{+p} D3{+d, +e, +f}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P1{p}, D3{d, e, f}), sch)
        case P2{+p, +q} D0{}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P2{p, q}, D0{}), sch)
        case P2{+p, +q} D1{+d}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P2{p, q}, D1{d}), sch)
        case P2{+p, +q} D3{+d, +e, +f}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P2{p, q}, D3{d, e, f}), sch)
        case P3{+p, +q, +r} D0{}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P3{p, q, r}, D0{}), sch)
        case P3{+p, +q, +r} D1{+d}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P3{p, q, r}, D1{d}), sch)
        case P3{+p, +q, +r} D2{+d, +e}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P3{p, q, r}, D2{d, e}), sch)

# A full belt: the same from the third item, at least 12 visits from the end.
def full20(tu: Nat, +c: Nat, +x: Nat, +p: U32, +q: U32, +r: U32, dl: Dl, +sch: Sch20(c, x, 0n, 0n, tu, P3{p, q, r}, dl)) -> Sch20(c, x, 0n, 0n, one_up(tu), P3{p, q, r}, dl):
  match tu:
    case 1n+j:
      sch
    case 0n:
      match dl:
        case D3{+d, +e, +f}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+ir, +r2) = r1
          (+pp, +r3) = r2
          (+pq, +r4) = r3
          (+pr, +r5) = r4
          (+i1, +r6) = r5
          (+i2, +r7) = r6
          (+i3, +r8) = r7
          (+ff, +r9) = r8
          (+de, +r10) = r9
          (+ef, +r11) = r10
          (+e12, +r12) = r11
          (+f12, +r13) = r12
          (+bf, +r14) = r13
          (+be, +bd) = r14
          (ip, (iq, (ir, (pp, (pq, (pr, (i1, (i2, (i3, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.Plus{T.V{1n}, T.K{3n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.K{80n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.Plus{T.V{1n}, T.K{3n}}}}, T.K{0n}}}, T.Claim{T.K{12n}, T.V{2n}}], [c, x, f], (i3, (f12, Unit{})), {==}), (de, (ef, (e12, (f12, (bf, (be, bd))))))))))))))))
        case D0{}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P3{p, q, r}, D0{}), sch)
        case D1{+d}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P3{p, q, r}, D1{d}), sch)
        case D2{+d, +e}:
          Empty.absurd(Sch20(c, x, 0n, 0n, 1n, P3{p, q, r}, D2{d, e}), sch)

# Between the rounds of a feed: the schedule with the items released so far (tu and dl are picked by the proof).
def FI20(+q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd) -> Data:
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => M.Both(Sch20(c, x, 0n, 0n, tu, b, dl), M.Both(Last29(dl), M.Both(K20(md, u, rho, level, tu), M.Both(Le(q, tu), M.Both(Nz(b, n), M.Both(Le(Nat.add(Nat.mul(count, u), level), tot), Cn(todo, done, na, n, nb)))))))>>

# After the feed.
def FO20(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd) -> Data:
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => M.Both(Sch20(c, x, 0n, 0n, tu, b, dl), M.Both(K20(md, u, rho, level, tu), M.Both(Le(1n, tu), M.Both(Nz(b, n), M.Both(Le(Nat.add(Nat.mul(count, u), level), tot), Cn(todo, done, na, n, nb))))))>>

def rel20(+q0: Nat, +q1: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(u, level)), +room: M.Yes(can3(True{}, b)), +le: Le(q1, 20n), +fi: FI20(q0, c, x, md, u, rho, tot, done, na, nb, Fd{level, count, b, n, todo})) ->
    FI20(q1, c, x, md, u, rho, tot, done, na, nb, Fd{Nat.sub(level, u), 1n+count, pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), 2n, todo)}):
  (+tu, +r0) = fi
  (+dl, +r1) = r0
  (+sch, +r0) = r1
  (+l29, +r1) = r0
  (+kk, +r2) = r1
  (+ql, +r3) = r2
  (+nz, +r4) = r3
  (+fr, +cn) = r4
  +ad = {add20(c, x, tu, b, dl, sch, l29, room) : M.Both(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)))}
  (Nat.add(20n, tu), (snoc29(dl), (T.first(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)), ad), (T.second(Sch20(c, x, 0n, 0n, Nat.add(20n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)), ad), (k_round20(md, u, rho, level, tu, kk, has), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{20n}}], [q1, tu], (le, Unit{}), {==}), (nz_pushed(b), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}], [u, Nat.mul(count, u), Nat.sub(level, u), tot, level], (fr, (A.le_of_eq(Nat.add(u, Nat.sub(level, u)), level, A.add_sub_of_le(u, level, has)), Unit{})), {==}), cn_push2(Nat.is_eq(n, 60n), todo, done, n, na, nb, {==}, cn)))))))))

def round20(ok: Bool, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(u, level) && can3(True{}, b) == ok : Bool}, +le: Le(q, 20n), +fi: FI20(q, c, x, md, u, rho, tot, done, na, nb, Fd{level, count, b, n, todo})) -> FI20(q, c, x, md, u, rho, tot, done, na, nb, mfed(ok, 2n, level, u, count, b, n, todo)):
  match ok:
    case True{}:
      rel20(q, q, c, x, md, u, rho, tot, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(u, level), can3(True{}, b), e), M.right(Nat.is_le(u, level), can3(True{}, b), e), le, fi)
    case False{}:
      fi

def go20(rounds: Nat, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +le: Le(q, 20n), +fi: FI20(q, c, x, md, u, rho, tot, done, na, nb, f)) -> FI20(q, c, x, md, u, rho, tot, done, na, nb, mfill.go(rounds, 2n, True{}, u, f)):
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case Fd{+level, +count, +b, +n, +todo}:
          go20(p, q, c, x, md, u, rho, tot, done, na, nb, mfed(Nat.is_le(u, level) && can3(True{}, b), 2n, level, u, count, b, n, todo), le, round20(Nat.is_le(u, level) && can3(True{}, b), q, c, x, md, u, rho, tot, done, na, nb, level, count, b, n, todo, {==}, le, fi))

# The first round: either an item goes in, or the backlog is short of a unit and K gives the slack.
def first20(ok: Bool, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(u, level) && can3(True{}, b) == ok : Bool}, +free: M.Yes(can3(True{}, b)), +md1: Le(1n, md), +fi: FI20(0n, c, x, md, u, rho, tot, done, na, nb, Fd{level, count, b, n, todo})) -> FI20(1n, c, x, md, u, rho, tot, done, na, nb, mfed(ok, 2n, level, u, count, b, n, todo)):
  match ok:
    case True{}:
      rel20(0n, 1n, c, x, md, u, rho, tot, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(u, level), can3(True{}, b), e), M.right(Nat.is_le(u, level), can3(True{}, b), e), k14(), fi)
    case False{}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r0) = r1
      (+l29, +r1) = r0
      (+kk, +r2) = r1
      (+ql, +r3) = r2
      (+nz, +r4) = r3
      (+fr, +cn) = r4
      (tu, (dl, (sch, (l29, (kk, (k_pos20(md, u, rho, level, tu, kk, A.succ_le_of_lt(level, u, A.lt_of_le_false(u, level, and_no(Nat.is_le(u, level), can3(True{}, b), e, free))), md1), (nz, (fr, cn))))))))

def fi_fo20(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +fi: FI20(1n, c, x, md, u, rho, tot, done, na, nb, f)) -> FO20(c, x, md, u, rho, tot, done, na, nb, f):
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r0) = r1
      (+l29, +r1) = r0
      (+kk, +r2) = r1
      (+ql, +r3) = r2
      (+nz, +r4) = r3
      (+fr, +cn) = r4
      (tu, (dl, (sch, (kk, (ql, (nz, (fr, cn)))))))

def cap20(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +rho2: Le(rho, Nat.add(md, md)), +fo: FO20(c, x, md, u, rho, tot, done, na, nb, f)) -> FO20(c, x, md, u, rho, tot, done, na, nb, mcap(u, f)):
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
      (+sch, +r0) = r1
      (+kk, +r1) = r0
      (+ql, +r2) = r1
      (+nz, +r3) = r2
      (+fr, +cn) = r3
      (tu, (dl, (sch, (k_cap20(md, u, rho, level, tu, kk, rho2), (ql, (nz, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [Nat.mul(count, u), Nat.min(level, Nat.mul(5n, u)), tot, level], (fr, (min_le_l(level, Nat.mul(5n, u)), Unit{})), {==}), cn)))))))

# An open entrance with room: the items go in.
def feed_open20(+c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +rc: Nat, +kd: Nat, +num: Nat, +level: Nat, +opn: T.Below(M.gap(), lo),
  +sch: Sch20(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kk: K20(md, u, rc, level, tu), +nz: Nz(b, n), +cn: Cn(todo, done, na, n, nb),
  +sup: Le(Nat.mul(kd, u), Nat.mul(20n, Nat.mul(md, num))), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md)), +free: M.Yes(can3(True{}, b))) ->
    FO20(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mcap(u, mfill.go(5n, 2n, True{}, u, mfed(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), 2n, Nat.add(num, level), u, 0n, b, n, todo)))):
  +rp = {repick20(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both(Sch20(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)))}
  cap20(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mfill.go(5n, 2n, True{}, u, mfed(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), 2n, Nat.add(num, level), u, 0n, b, n, todo)), rho2,
    fi_fo20(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mfill.go(5n, 2n, True{}, u, mfed(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), 2n, Nat.add(num, level), u, 0n, b, n, todo)),
      go20(5n, 1n, c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mfed(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), 2n, Nat.add(num, level), u, 0n, b, n, todo), k14(),
        first20(Nat.is_le(u, Nat.add(num, level)) && can3(True{}, b), c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, Nat.add(num, level), 0n, b, n, todo, {==}, free, md1,
          (tu, (cut(dl), (T.first(Sch20(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)), rp), (T.second(Sch20(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)), rp), (k_supply20(md, u, rc, kd, num, level, tu, kk, sup), (A.zero_le(tu), (nz, (A.le_refl(Nat.add(num, level)), cn))))))))))))

# The feed of belt 2: the schedule holds after it, with the demand of this tick added to the clock.
def feed20(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +rc: Nat, +kd: Nat, +num: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch20(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kk: K20(md, u, rc, level, tu), +nz: Nz(b, n), +cn: Cn(todo, done, na, n, nb),
  +sup: Le(Nat.mul(kd, u), Nat.mul(20n, Nat.mul(md, num))), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO20(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mfill(2n, open, num, u, level, b, n, todo)):
  match open:
    case False{}:
      %Equal.sym(Fd, mfill.go(6n, 2n, False{}, u, Fd{Nat.add(num, level), 0n, b, n, todo}), Fd{Nat.add(num, level), 0n, b, n, todo}, go_shut(6n, 2n, False{}, u, Nat.add(num, level), 0n, b, n, todo, {==})) : FO20(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mcap(u, _))
      cap20(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, Fd{Nat.add(num, level), 0n, b, n, todo}, rho2, (one_up(tu), (dl, (shut20(tu, c, x, b, dl, lo, sch, lof, eo), (k_up20(md, u, Nat.add(rc, kd), Nat.add(num, level), tu, k_supply20(md, u, rc, kd, num, level, tu, kk, sup)), (one_up_pos(tu), (nz, (A.le_refl(Nat.add(num, level)), cn))))))))
    case True{}:
      match b:
        case P0{}:
          feed_open20(c, x, tu, P0{}, dl, lo, n, todo, done, na, nb, md, u, rc, kd, num, level, eo, sch, lof, kk, nz, cn, sup, md1, rho2, {==})
        case P1{+p}:
          feed_open20(c, x, tu, P1{p}, dl, lo, n, todo, done, na, nb, md, u, rc, kd, num, level, eo, sch, lof, kk, nz, cn, sup, md1, rho2, {==})
        case P2{+p, +q}:
          feed_open20(c, x, tu, P2{p, q}, dl, lo, n, todo, done, na, nb, md, u, rc, kd, num, level, eo, sch, lof, kk, nz, cn, sup, md1, rho2, {==})
        case P3{+p, +q, +r}:
          %Equal.sym(Fd, mfill.go(6n, 2n, True{}, u, Fd{Nat.add(num, level), 0n, P3{p, q, r}, n, todo}), Fd{Nat.add(num, level), 0n, P3{p, q, r}, n, todo}, go_shut(6n, 2n, True{}, u, Nat.add(num, level), 0n, P3{p, q, r}, n, todo, {==})) : FO20(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, mcap(u, _))
          cap20(c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb, Fd{Nat.add(num, level), 0n, P3{p, q, r}, n, todo}, rho2, (one_up(tu), (dl, (full20(tu, c, x, p, q, r, dl, sch), (k_up20(md, u, Nat.add(rc, kd), Nat.add(num, level), tu, k_supply20(md, u, rc, kd, num, level, tu, kk, sup)), (one_up_pos(tu), (nz, (A.le_refl(Nat.add(num, level)), cn))))))))
