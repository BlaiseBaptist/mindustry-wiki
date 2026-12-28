import Base
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Blocks.bend as B
import ./Rate.bend as R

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
