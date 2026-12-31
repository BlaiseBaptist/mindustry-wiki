import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastPlace.bend as G
import ./LastSeat.bend as S
import ./LastStand.bend as T
import ./LastTake.bend as U
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# A step of a trail in the design is a walk on the strip.

# ---- A design with one of the ten drawings ----

# g: its frame. f: the strip. lx, ly: where the box starts.
type Env is Data:
  Env{g: G.Frame, f: +List<K.Sides>, lx: Nat, ly: Nat, tiles: +List<B.Tile>, ins: +List<P.Inlet>, outs: +List<P.Outlet>}

def frame(v: Env) -> G.Frame:
  match v:
    case Env{g, f, lx, ly, tiles, ins, outs}:
      g

def foot(v: Env) -> +List<K.Sides>:
  match v:
    case Env{g, f, lx, ly, tiles, ins, outs}:
      f

def left(v: Env) -> Nat:
  match v:
    case Env{g, f, lx, ly, tiles, ins, outs}:
      lx

def low(v: Env) -> Nat:
  match v:
    case Env{g, f, lx, ly, tiles, ins, outs}:
      ly

def tiles_of(v: Env) -> +List<B.Tile>:
  match v:
    case Env{g, f, lx, ly, tiles, ins, outs}:
      tiles

def ins_of(v: Env) -> +List<P.Inlet>:
  match v:
    case Env{g, f, lx, ly, tiles, ins, outs}:
      ins

def outs_of(v: Env) -> +List<P.Outlet>:
  match v:
    case Env{g, f, lx, ly, tiles, ins, outs}:
      outs

# All blocks of the site; how many are the print's own.
def site(+v: Env) -> +List<B.Tile>:
  C.ground(tiles_of(v), ins_of(v), outs_of(v))

def own(+v: Env) -> Nat:
  B.tlen(B.shift(tiles_of(v)))

def view(+v: Env) -> +List<V.View>:
  W.view(G.cells_of(frame(v)), frame(v), left(v), low(v), site(v), own(v), ins_of(v), outs_of(v))

def kind(+v: Env, +t: B.Tile, +k: Nat) -> K.K:
  W.kind(t, k, frame(v), left(v), low(v), site(v), own(v))

def stop(+v: Env, +a: C.Stop) -> K.Stop:
  W.stop(frame(v), left(v), low(v), site(v), own(v), a)

def carry(+v: Env, +i: K.Item, +a: K.Stop, +b: K.Stop) -> Type:
  R.Carry(i, foot(v), view(v), a, b)

# What the tables of LastFrames say, and that no two blocks overlap.
def Facts(+v: Env) -> Data:
  M.Both(M.Yes(B.apart(site(v))), M.Both(G.Yes(G.beside_ok(G.seats_of(frame(v)), frame(v), foot(v))), M.Both(G.Yes(G.seats_ok(G.seats_of(frame(v)), frame(v), foot(v))), G.Yes(T.ones(G.seats_of(frame(v)), G.cells_of(frame(v)))))))

def apart_of(+v: Env, h: Facts(v)) -> M.Yes(B.apart(site(v))):
  (a, r) = h
  a

def beside_of(+v: Env, h: Facts(v)) -> G.Yes(G.beside_ok(G.seats_of(frame(v)), frame(v), foot(v))):
  (a, r) = h
  (b, q) = r
  b

def seats_of(+v: Env, h: Facts(v)) -> G.Yes(G.seats_ok(G.seats_of(frame(v)), frame(v), foot(v))):
  (a, r) = h
  (b, q) = r
  (c, d) = q
  c

def ones_of(+v: Env, h: Facts(v)) -> G.Yes(T.ones(G.seats_of(frame(v)), G.cells_of(frame(v)))):
  (a, r) = h
  (b, q) = r
  (c, d) = q
  d

# ---- An own block on seat number s ----

def SeatNo(ps: +List<G.Seat>, s: Nat, +p: G.Seat) -> Data:
  match ps s:
    case Nil{} s:
      Empty
    case Con{+q, r} 0n:
      {q == p : G.Seat}
    case Con{q, r} 1n+i:
      SeatNo(r, i, p)

def seat_in(ps: +List<G.Seat>, s: Nat, +p: G.Seat, h: SeatNo(ps, s, p)) -> S.SeatIn(ps, p):
  match ps s:
    case Nil{} s:
      Empty.absurd(S.SeatIn(Nil{}, p), h)
    case Con{q, r} 0n:
      Inl{h}
    case Con{q, r} 1n+i:
      Inr{seat_in(r, i, p, h)}

# Block k, the tile t, is the print's own, no smelter and no item void, and has the seat p.
def Seated(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat) -> Data:
  M.Both(C.At(site(v), k, t), M.Both(M.Yes(Nat.is_lt(k, own(v))), M.Both({W.is_oven(B.block_of(t)) == False{} : Bool}, M.Both({C.is_void(B.block_of(t)) == False{} : Bool},
    M.Both(T.Sits(t, left(v), low(v), G.at_of(p)), M.Both({B.size(B.block_of(t)) == G.size_of(p) : Nat}, SeatNo(G.seats_of(frame(v)), s, p)))))))

def s_at(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Seated(v, k, t, s, p)) -> C.At(site(v), k, t):
  (a, r) = h
  a

def s_lt(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Seated(v, k, t, s, p)) -> M.Yes(Nat.is_lt(k, own(v))):
  (a, r) = h
  (b, r2) = r
  b

def s_no(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Seated(v, k, t, s, p)) -> {W.is_oven(B.block_of(t)) == False{} : Bool}:
  (a, r) = h
  (b, r2) = r
  (c, r3) = r2
  c

def s_nv(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Seated(v, k, t, s, p)) -> {C.is_void(B.block_of(t)) == False{} : Bool}:
  (a, r) = h
  (b, r2) = r
  (c, r3) = r2
  (d, r4) = r3
  d

def s_sits(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Seated(v, k, t, s, p)) -> T.Sits(t, left(v), low(v), G.at_of(p)):
  (a, r) = h
  (b, r2) = r
  (c, r3) = r2
  (d, r4) = r3
  (e, r5) = r4
  e

def s_size(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Seated(v, k, t, s, p)) -> {B.size(B.block_of(t)) == G.size_of(p) : Nat}:
  (a, r) = h
  (b, r2) = r
  (c, r3) = r2
  (d, r4) = r3
  (e, r5) = r4
  (f, g) = r5
  f

def s_in(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Seated(v, k, t, s, p)) -> S.SeatIn(G.seats_of(frame(v)), p):
  (a, r) = h
  (b, r2) = r
  (c, r3) = r2
  (d, r4) = r3
  (e, r5) = r4
  (f, g) = r5
  seat_in(G.seats_of(frame(v)), s, p, g)

def has_of(+v: Env, +fa: Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: Seated(v, k, t, s, p)) -> T.SeatHas(p, frame(v), foot(v)):
  T.seat_has(G.seats_of(frame(v)), p, frame(v), foot(v), s_in(v, k, t, s, p, h), seats_of(v, fa))

# Its kind stands on all of its tiles.
def are_of(+v: Env, +fa: Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: Seated(v, k, t, s, p)) -> R.Are(G.js_of(p), view(v), kind(v, t, k)):
  T.tiles_kind(G.js_of(p), t, k, frame(v), left(v), low(v), site(v), own(v), ins_of(v), outs_of(v), G.size_of(p), G.at_of(p), s_at(v, k, t, s, p, h), apart_of(v, fa), s_sits(v, k, t, s, p, h), s_size(v, k, t, s, p, h),
    T.covers_of(p, frame(v), foot(v), has_of(v, fa, k, t, s, p, h)))

# The number of its stop is one of its tiles.
def num_js(+v: Env, +fa: Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: Seated(v, k, t, s, p)) -> G.Yes(G.has_no(G.js_of(p), T.num_of(t, frame(v), left(v), low(v)))):
  %Equal.sym(Nat, T.num_of(t, frame(v), left(v), low(v)), G.number_of(G.cells_of(frame(v)), G.at_of(p)), T.num_sits(t, frame(v), left(v), low(v), G.at_of(p), s_sits(v, k, t, s, p, h))) : G.Yes(G.has_no(G.js_of(p), _))
  T.number_in(p, frame(v), foot(v), has_of(v, fa, k, t, s, p, h))

def at(+v: Env, +t: B.Tile, +d: Game.Rot, +n: Nat) -> K.Stop:
  T.at_own(t, frame(v), left(v), low(v), d, n)

def dir(+v: Env, +t: B.Tile, +d: Game.Rot) -> Game.Rot:
  W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(frame(v)), d))

def stop_at(+v: Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: Seated(v, k, t, s, p), +d: Game.Rot, +n: Nat) -> {stop(v, C.Stop{k, d, n}) == at(v, t, d, n) : K.Stop}:
  T.stop_own(site(v), own(v), k, d, n, t, frame(v), left(v), low(v), s_at(v, k, t, s, p, h), s_lt(v, k, t, s, p, h), s_no(v, k, t, s, p, h))

# From its stop to its tile j, and back.
def to_tile(+v: Env, +fa: Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: Seated(v, k, t, s, p), +d: Game.Rot, +n: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j))) ->
    carry(v, i, at(v, t, d, n), K.At{j, dir(v, t, d), n}):
  T.within(i, foot(v), view(v), p, T.num_of(t, frame(v), left(v), low(v)), j, t, k, frame(v), left(v), low(v), site(v), own(v), d, n, T.ones_at(G.seats_of(frame(v)), p, G.cells_of(frame(v)), s_in(v, k, t, s, p, h), ones_of(v, fa)),
    has_of(v, fa, k, t, s, p, h), are_of(v, fa, k, t, s, p, h), s_no(v, k, t, s, p, h), s_size(v, k, t, s, p, h), po, num_js(v, fa, k, t, s, p, h), mj)

def of_tile(+v: Env, +fa: Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: Seated(v, k, t, s, p), +d: Game.Rot, +n: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j))) ->
    carry(v, i, K.At{j, dir(v, t, d), n}, at(v, t, d, n)):
  T.within(i, foot(v), view(v), p, j, T.num_of(t, frame(v), left(v), low(v)), t, k, frame(v), left(v), low(v), site(v), own(v), d, n, T.ones_at(G.seats_of(frame(v)), p, G.cells_of(frame(v)), s_in(v, k, t, s, p, h), ones_of(v, fa)),
    has_of(v, fa, k, t, s, p, h), are_of(v, fa, k, t, s, p, h), s_no(v, k, t, s, p, h), s_size(v, k, t, s, p, h), po, mj, num_js(v, fa, k, t, s, p, h))

# ---- Two blocks that touch ----

def lt_three(+m: Nat, l: M.Yes(Nat.is_le(m, 2n))) -> M.Yes(Nat.is_lt(m, 3n)):
  Equal.trans(Bool, Nat.is_lt(m, 3n), Nat.is_le(1n+m, 3n), True{}, A.lt_succ_le(m, 3n), l)

def lands_body(+j: Nat, +v: Nat, +d: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.body(j), C.Stop{v, d, m}))) -> M.Yes(K.east(d, m)):
  +r = {M.right(Nat.is_eq(j, v), P.same_rot(Game.East{}, d) && Nat.is_eq(0n, m), a) : M.Yes(P.same_rot(Game.East{}, d) && Nat.is_eq(0n, m))}
  %C.rot_true(Game.East{}, d, M.left(P.same_rot(Game.East{}, d), Nat.is_eq(0n, m), r)) : M.Yes(K.east(_, m))
  %C.nat_true(0n, m, M.right(P.same_rot(Game.East{}, d), Nat.is_eq(0n, m), r)) : M.Yes(K.east(Game.East{}, _))
  {==}

# How the item stands in the block that took it.
def lands(b: B.Block, +j: Nat, +o: Game.Rot, +n: Nat, +v: Nat, +d: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.arrive(b, j, o, n), C.Stop{v, d, m})), +l: M.Yes(Nat.is_le(m, 2n))) -> M.Yes(I.poised(b, d, m)):
  match b:
    case B.Smelter{}:
      lands_body(j, v, d, m, a)
    case B.Node{}:
      lands_body(j, v, d, m, a)
    case B.Conveyor{}:
      lands_body(j, v, d, m, a)
    case B.Titanium{}:
      lands_body(j, v, d, m, a)
    case B.Armored{}:
      lands_body(j, v, d, m, a)
    case B.Plastanium{}:
      lands_body(j, v, d, m, a)
    case B.Junction{}:
      U.is_zero(m, M.right(P.same_rot(o, d), Nat.is_eq(0n, m), M.right(Nat.is_eq(j, v), P.same_rot(o, d) && Nat.is_eq(0n, m), a)))
    case B.Bridge{}:
      lands_body(j, v, d, m, a)
    case B.Phase{}:
      lands_body(j, v, d, m, a)
    case B.Sorter{}:
      lt_three(m, l)
    case B.Inverted{}:
      lt_three(m, l)
    case B.Router{}:
      lands_body(j, v, d, m, a)
    case B.Distributor{}:
      lands_body(j, v, d, m, a)
    case B.Overflow{}:
      lt_three(m, l)
    case B.Underflow{}:
      lt_three(m, l)
    case B.Unloader{}:
      lands_body(j, v, d, m, a)
    case B.Driver{}:
      lands_body(j, v, d, m, a)
    case B.Void{}:
      lands_body(j, v, d, m, a)

def touch_sits(p: B.Tile, q: B.Tile, +lx: Nat, +ly: Nat, +c: G.Cell, +e: G.Cell, h: T.Sits(p, lx, ly, c), k: T.Sits(q, lx, ly, e)) -> {G.touch_at(lx, ly, B.size(B.block_of(p)), c, B.size(B.block_of(q)), e) == B.touching(p, q) : Maybe<&2, Game.Rot>}:
  match p q:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl} B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
      (a, b) = h
      (u, w) = k
      %a : {G.touch(B.size(pb), _, G.sy(ly, c), B.size(qb), G.sx(lx, e), G.sy(ly, e)) == G.touch(B.size(pb), px, py, B.size(qb), qx, qy) : Maybe<&2, Game.Rot>}
      %b : {G.touch(B.size(pb), px, _, B.size(qb), G.sx(lx, e), G.sy(ly, e)) == G.touch(B.size(pb), px, py, B.size(qb), qx, qy) : Maybe<&2, Game.Rot>}
      %u : {G.touch(B.size(pb), px, py, B.size(qb), _, G.sy(ly, e)) == G.touch(B.size(pb), px, py, B.size(qb), qx, qy) : Maybe<&2, Game.Rot>}
      %w : {G.touch(B.size(pb), px, py, B.size(qb), qx, _) == G.touch(B.size(pb), px, py, B.size(qb), qx, qy) : Maybe<&2, Game.Rot>}
      {==}

def meet_of(+v: Env, +fa: Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: Seated(v, l, u, z, q), +o: Game.Rot, +e: {B.touching(t, u) == Some{o} : Maybe<&2, Game.Rot>}) ->
    S.Met(G.js_of(p), G.js_of(q), foot(v), G.tn(G.turn_of(frame(v)), o)):
  S.seats_meet(frame(v), foot(v), left(v), low(v), p, q, o, s_in(v, k, t, s, p, h), s_in(v, l, u, z, q, hq), beside_of(v, fa),
    (%s_size(v, k, t, s, p, h) : {G.touch_at(left(v), low(v), _, G.at_of(p), G.size_of(q), G.at_of(q)) == Some{o} : Maybe<&2, Game.Rot>}
      (%s_size(v, l, u, z, q, hq) : {G.touch_at(left(v), low(v), B.size(B.block_of(t)), G.at_of(p), _, G.at_of(q)) == Some{o} : Maybe<&2, Game.Rot>}
        Equal.trans(Maybe<&2, Game.Rot>, G.touch_at(left(v), low(v), B.size(B.block_of(t)), G.at_of(p), B.size(B.block_of(u)), G.at_of(q)), B.touching(t, u), Some{o}, touch_sits(t, u, left(v), low(v), G.at_of(p), G.at_of(q), s_sits(v, k, t, s, p, h), s_sits(v, l, u, z, q, hq)), e))))

# Block k hands the item to block l, which touches it on side o.
def side_met(+v: Env, +fa: Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +o: Game.Rot,
    +po: M.Yes(I.poised(B.block_of(t), d, n)), +pu: M.Yes(I.poised(B.block_of(u), e, m)), +g: M.Yes(K.ask(K.Give{i, dir(v, t, d), n, G.tn(G.turn_of(frame(v)), o)}, kind(v, t, k))), +w: M.Yes(K.ask(K.Take{G.tn(G.turn_of(frame(v)), o), n, dir(v, u, e), m}, kind(v, u, l))),
    x: S.Met(G.js_of(p), G.js_of(q), foot(v), G.tn(G.turn_of(frame(v)), o))) -> carry(v, i, at(v, t, d, n), at(v, u, e, m)):
  (+j, (+c, (+mj, (+mc, (+a, b0))))) = x
  +b = {b0 : {K.side(foot(v), c, K.back(G.tn(G.turn_of(frame(v)), o))) == K.By{j} : K.Side}}
  R.and_on(i, foot(v), view(v), at(v, t, d, n), K.At{j, dir(v, t, d), n}, at(v, u, e, m), to_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj),
    R.and_on(i, foot(v), view(v), K.At{j, dir(v, t, d), n}, K.At{c, dir(v, u, e), m}, at(v, u, e, m),
      R.near(i, foot(v), view(v), j, dir(v, t, d), n, c, dir(v, u, e), m, G.tn(G.turn_of(frame(v)), o), kind(v, t, k), kind(v, u, l), a, b, R.are_at(G.js_of(p), view(v), kind(v, t, k), j, are_of(v, fa, k, t, s, p, h), mj),
        R.are_at(G.js_of(q), view(v), kind(v, u, l), c, are_of(v, fa, l, u, z, q, hq), mc), g, w),
      of_tile(v, fa, i, l, u, z, q, hq, e, m, pu, c, mc)))
