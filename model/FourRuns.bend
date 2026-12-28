import Base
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

def pure_load(+i: M.Item, b: Pos) -> {B.load_pure(load(i, b), i) == True{} : Bool}:
  match i:
    case M.Coal{}:
      match b:
        case P0{}:
          {==}
        case P1{p}:
          {==}
        case P2{p, q}:
          {==}
        case P3{p, q, r}:
          {==}
    case M.Sand{}:
      match b:
        case P0{}:
          {==}
        case P1{p}:
          {==}
        case P2{p, q}:
          {==}
        case P3{p, q, r}:
          {==}
    case M.Silicon{}:
      match b:
        case P0{}:
          {==}
        case P1{p}:
          {==}
        case P2{p, q}:
          {==}
        case P3{p, q, r}:
          {==}

def tick3(st: St, +lv1: Nat, +lv2: Nat, +c1: Nat, +c2: Nat, +r1: R.Rate, +r2: R.Rate, +now: Nat, +fault: Bool) ->
    {B.close(feeds2(r1, r2), B.Pour{[lv1, lv2], c1, c2, wk(st)}, now, fault) == after_of(mt3(st, lv1, lv2, c1, c2, now, fault)) : B.After}:
  match st:
    case St{z, +done, +todo, +sold, +lost}:
      match z:
        case Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          %Equal.sym(Bool, B.load_pure(load(M.Coal{}, b1), M.Coal{}), True{}, pure_load(M.Coal{}, b1)) :
            {B.finish(fault || (lost || (False{} || Bool.not(_ && (B.load_pure(load(M.Sand{}, b2), M.Sand{}) && True{})))),
               cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), List.reverse.go(&2, Nat, done, todo), [lv1, lv2], now, sold, c1, c2) ==
             after_of(Tk{U{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold, c1, c2}) : B.After}
          %Equal.sym(Bool, B.load_pure(load(M.Sand{}, b2), M.Sand{}), True{}, pure_load(M.Sand{}, b2)) :
            {B.finish(fault || (lost || (False{} || Bool.not(_ && True{}))),
               cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), List.reverse.go(&2, Nat, done, todo), [lv1, lv2], now, sold, c1, c2) ==
             after_of(Tk{U{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold, c1, c2}) : B.After}
          %Equal.sym(Bool, lost || False{}, lost, or_false(lost)) :
            {B.finish(fault || _, cells(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), List.reverse.go(&2, Nat, done, todo), [lv1, lv2], now, sold, c1, c2) ==
             after_of(Tk{U{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold, c1, c2}) : B.After}
          {==}

def tick2(f2: Fd, +lv1: Nat, +c1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +t: B.Tick, +now: Nat,
  +fault: Bool, +wold: B.Work) ->
    {B.close(feeds2(r1, r2), B.ran(parts(g, fu, ways(ks)), t, B.absorb(fill_of2(f2, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}), B.Pour{[lv1], c1, 0n, wold}, M.Sand{})), now, fault) ==
     after_of(mt2(f2, lv1, c1, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault)) : B.After}:
  match f2:
    case Fd{+level, +count, +b2, +n2, +todo}:
      %Equal.sym(B.Work, B.run(32n, parts(g, fu, ways(ks)), t, wk(St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}})), wk(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}})), run_eq(32n, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}, ks, g, fu, t)) :
        {B.close(feeds2(r1, r2), B.Pour{[lv1, level], c1, count, _}, now, fault) == after_of(mt3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)) : B.After}
      tick3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, r1, r2, now, fault)

def tick1(f1: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +l2: Nat, +t: B.Tick, +now: Nat,
  +fault: Bool, +wold: B.Work) ->
    {B.close(feeds2(r1, r2), B.ran(parts(g, fu, ways(ks)), t, B.pour([B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, r2}], parts(g, fu, ways(ks)), t, [l2],
       B.absorb(fill_of1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}), B.Pour{Nil{}, 0n, 0n, wold}, M.Coal{}))), now, fault) ==
     after_of(mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r2, l2, t, now, fault)) : B.After}:
  match f1:
    case Fd{+level, +count, +b1, +n1, +todo}:
      %Equal.sym(B.Fill, B.fill(B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, r2}, parts(g, fu, ways(ks)), t, l2, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{})), fill_of2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}),
        fill2(r2, l2, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, ways(ks), t, Nil{}, todo, 0n, False{})) :
        {B.close(feeds2(r1, r2), B.ran(parts(g, fu, ways(ks)), t, B.absorb(_, B.Pour{[level], count, 0n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{})}, M.Sand{})), now, fault) ==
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
            {B.close(feeds2(r1, r2), B.ran(parts(g, fu, ways(ks)), t, B.pour([B.Feed{Some{2n}, Game.East{}, 6n, M.Sand{}, r2}], parts(g, fu, ways(ks)), t, [l2], B.absorb(_, B.Pour{Nil{}, 0n, 0n, work(Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, order, 0n, False{})}, M.Coal{}))), now, fault) ==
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
