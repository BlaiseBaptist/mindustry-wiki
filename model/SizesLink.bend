import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fw
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesCells.bend as Ce
import ./SizesFlood.bend as Fl
import ./SizesGeo.bend as G
import ./SizesHop.bend as Hp
import ./SizesKind.bend as K
import ./SizesLine.bend as Li
import ./SizesPass.bend as Pa
import ./SizesRole.bend as R
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesWay.bend as W

# Along the link of a bridge or phase conveyor there is a way on the board, also by way of one outside an inlet.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def at_x(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      x

def at_y(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      y

def to_of(t: B.Tile) -> Maybe<&2, Game.Link>:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      to

# ---- What a link that holds says ----

# t links to u in the direction d.
def Linked(+t: B.Tile, +u: B.Tile, +d: Game.Rot) -> Data:
  M.Both(Li.Lined(at_x(t), at_y(t), at_x(u), at_y(u), d), Yes(B.points_at(to_of(t), at_x(u), at_y(u))))

def way_to(w: B.Way) -> Nat:
  match w:
    case B.Way{k, d}:
      k

def way_dir(w: B.Way) -> Game.Rot:
  match w:
    case B.Way{k, d}:
      d

def way_in(m: Maybe<&2, B.Way>, +w: B.Way) -> B.Way:
  match m:
    case None{}:
      w
    case Some{v}:
      v

def way_is(yes: Bool, +w: B.Way, +v: B.Way, e: {B.way_or(yes, w) == Some{v} : Maybe<&2, B.Way>}) -> {w == v : B.Way}:
  match yes:
    case True{}:
      Equal.cong(Maybe<&2, B.Way>, B.Way, m => way_in(m, w), Some{w}, Some{v}, e)
    case False{}:
      Empty.absurd({w == v : B.Way}, C.no_way_some(v, e))

def linked_go(-b: B.Block, +x: Nat, +y: Nat, -r: Game.Rot, -i: Maybe<&2, M.Item>, -ls: +List<Game.Link>, +tx: Nat, +ty: Nat, +qx: Nat, +qy: Nat, +d: Game.Rot, +ex: {qx == tx : Nat}, +ey: {qy == ty : Nat}, +l: Yes(Nat.is_eq(x, tx) || Nat.is_eq(y, ty)), +q: {B.link_dir(x, y, tx, ty) == d : Game.Rot}) ->
    M.Both(Li.Lined(x, y, qx, qy, d), Yes(Nat.is_eq(tx, qx) && Nat.is_eq(ty, qy))):
  %Equal.sym(Nat, qx, tx, ex) : M.Both(Li.Lined(x, y, _, qy, d), Yes(Nat.is_eq(tx, _) && Nat.is_eq(ty, qy)))
  %Equal.sym(Nat, qy, ty, ey) : M.Both(Li.Lined(x, y, tx, _, d), Yes(Nat.is_eq(tx, tx) && Nat.is_eq(ty, _)))
  ((l, q), Pl.and_i(Nat.is_eq(tx, tx), Nat.is_eq(ty, ty), A.is_eq_refl(tx), A.is_eq_refl(ty)))

def hit_linked(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +tx: Nat, +ty: Nat, +j: Nat, +u: B.Tile, +d: Game.Rot, +sp: C.Spotted(ts, s), +eu: Fw.TileAt(ts, j, u), +e: {B.link_hit(s, b, x, y, tx, ty) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Linked(B.Tile{b, x, y, r, i, Some{Game.Link{tx, ty}}, ls}, u, d):
  match s:
    case None{}:
      Empty.absurd(Linked(B.Tile{b, x, y, r, i, Some{Game.Link{tx, ty}}, ls}, u, d), C.no_way_some(B.Way{j, d}, e))
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}}}:
      +l5 = {Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qt, x, y))) : Bool}
      +l4 = {(Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && l5 : Bool}
      +l3 = {Nat.is_eq(qy, ty) && l4 : Bool}
      +l2 = {Nat.is_eq(qx, tx) && l3 : Bool}
      +w = {B.Way{k, B.link_dir(x, y, tx, ty)} : B.Way}
      +y1 = {C.way_yes(B.same_span(b, qb) && l2, w, j, d, e) : Yes(B.same_span(b, qb) && l2)}
      +y2 = {Pl.and_r(B.same_span(b, qb), l2, y1) : Yes(l2)}
      +y3 = {Pl.and_r(Nat.is_eq(qx, tx), l3, y2) : Yes(l3)}
      +y4 = {Pl.and_r(Nat.is_eq(qy, ty), l4, y3) : Yes(l4)}
      +v = {way_is(B.same_span(b, qb) && l2, w, B.Way{j, d}, e) : {w == B.Way{j, d} : B.Way}}
      +ek = {Equal.cong(B.Way, Nat, way_to, w, B.Way{j, d}, v) : {k == j : Nat}}
      +q = {Equal.cong(B.Way, Game.Rot, way_dir, w, B.Way{j, d}, v) : {B.link_dir(x, y, tx, ty) == d : Game.Rot}}
      %Fw.tile_uniq(ts, j, B.Tile{qb, qx, qy, qr, qi, qt, ql}, u, (%ek : Fw.TileAt(ts, _, B.Tile{qb, qx, qy, qr, qi, qt, ql}) sp), eu) : Linked(B.Tile{b, x, y, r, i, Some{Game.Link{tx, ty}}, ls}, _, d)
      linked_go(b, x, y, r, i, ls, tx, ty, qx, qy, d, PF.same_nat(qx, tx, Pl.and_l(Nat.is_eq(qx, tx), l3, y2)), PF.same_nat(qy, ty, Pl.and_l(Nat.is_eq(qy, ty), l4, y3)), Pl.and_l(Nat.is_eq(x, tx) || Nat.is_eq(y, ty), l5, y4), q)

def linked(+ts: +List<B.Tile>, t: B.Tile, +j: Nat, +u: B.Tile, +d: Game.Rot, +eu: Fw.TileAt(ts, j, u), +e: {B.link_way(ts, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Linked(t, u, d):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, None{}, +ls}:
      Empty.absurd(Linked(B.Tile{b, x, y, r, i, None{}, ls}, u, d), C.no_way_some(B.Way{j, d}, e))
    case B.Tile{+b, +x, +y, +r, +i, Some{Game.Link{+tx, +ty}}, +ls}:
      hit_linked(B.find(ts, 0n, tx, ty), ts, b, x, y, r, i, ls, tx, ty, j, u, d, C.spotted(ts, 0n, ts, tx, ty, {==}), eu, e)

# ---- Along a line ----

def not_yes(b: Bool, h: Yes(b) | Yes(Bool.not(b)), -r: Type, f: Yes(b) -> r, g: Yes(Bool.not(b)) -> r) -> r:
  match h:
    case Inl{y}:
      f(y)
    case Inr{y}:
      g(y)

def rot_self(d: Game.Rot) -> Yes(P.same_rot(d, d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def sat_x(t: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, h: Yes(Hp.sits(t, p, q, S.Cell{i, j}))) -> {at_x(t) == Nat.add(p, i) : Nat}:
  match t:
    case B.Tile{b, +x, +y, r, s, o, ls}:
      PF.same_nat(x, Nat.add(p, i), Pl.and_l(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h))

def sat_y(t: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, h: Yes(Hp.sits(t, p, q, S.Cell{i, j}))) -> {at_y(t) == Nat.add(q, j) : Nat}:
  match t:
    case B.Tile{b, +x, +y, r, s, o, ls}:
      PF.same_nat(y, Nat.add(q, j), Pl.and_r(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h))

def ahead_of(c: S.Cell, b: S.Cell, +t: B.Tile, +u: B.Tile, +p: Nat, +q: Nat, +d: Game.Rot, +s: Yes(Hp.sits(t, p, q, c)), +z: Yes(Hp.sits(u, p, q, b)), +n: Yes(Bool.not(S.same(c, b))), +l: Li.Lined(at_x(t), at_y(t), at_x(u), at_y(u), d)) -> {Some{d} == K.ahead(c, b) : Maybe<&2, Game.Rot>}:
  match c b:
    case S.Cell{+i, +j} S.Cell{+a, +e}:
      Li.lined_cells(p, q, i, j, a, e, d, n,
        (%sat_x(t, p, q, i, j, s) : Li.Lined(_, Nat.add(q, j), Nat.add(p, a), Nat.add(q, e), d)
         %sat_y(t, p, q, i, j, s) : Li.Lined(at_x(t), _, Nat.add(p, a), Nat.add(q, e), d)
         %sat_x(u, p, q, a, e, z) : Li.Lined(at_x(t), at_y(t), _, Nat.add(q, e), d)
         %sat_y(u, p, q, a, e, z) : Li.Lined(at_x(t), at_y(t), at_x(u), _, d)
         l))

# t sends in the direction d, u lies there and is a bridge or phase conveyor too.
def glide(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, S.base_x(tiles), S.base_y(tiles), b)), +d: Game.Rot,
    +r: {R.role_of(t, PF.ground(tiles, ins, os)) == K.Link{d} : K.Role}, +h: Yes(K.spans(R.role_of(u, PF.ground(tiles, ins, os)))), +ln: Li.Lined(at_x(t), at_y(t), at_x(u), at_y(u), d)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  not_yes(S.same(c, b), Pl.decide(S.same(c, b)), W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b), y => Pa.way_here(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b, y),
    y => Pa.way_one(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b, St.free_far(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), raw, c, b, d, Pa.cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, c, Pa.own_cell(t, c)), Pa.cell_has(tiles, ins, os, nd, ok, j, u, f, o, b, z, b, Pa.own_cell(u, b)), ahead_of(c, b, t, u, S.base_x(tiles), S.base_y(tiles), d, s, z, y, ln),
      (%Equal.sym(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), c), K.Link{d}, Equal.trans(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), c), R.role_of(t, PF.ground(tiles, ins, os)), K.Link{d}, Pa.cell_role(tiles, ins, os, nd, ok, k, t, e, l, c, s, c, Pa.own_cell(t, c)), r)) : Yes(K.flies(_, d, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), b)))
       %Equal.sym(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), b), R.role_of(u, PF.ground(tiles, ins, os)), Pa.cell_role(tiles, ins, os, nd, ok, j, u, f, o, b, z, b, Pa.own_cell(u, b))) : Yes(K.flies(K.Link{d}, d, _))
       Pl.and_i(P.same_rot(d, d), K.spans(R.role_of(u, PF.ground(tiles, ins, os))), rot_self(d), h)))))

# ---- By way of the one outside ----

def part_left(-a: Data, -b: Data, -c: Data, -d: Data, z: (a & b) & (c & d)) -> a:
  (x, y) = z
  (u, v) = x
  u

def in_left(+l: Nat, +w: Nat, +r: Nat, +t: Nat, +p: Nat, +q: Nat, +i: Yes(S.in_bounds(B.Bounds{l, w, r, t}, p, q))) -> Yes(Nat.is_le(l, p)):
  part_left(Yes(Nat.is_le(l, p)), Yes(Nat.is_lt(p, r)), Yes(Nat.is_le(w, q)), Yes(Nat.is_lt(q, t)), S.in_parts(B.Bounds{l, w, r, t}, p, q, i))

def part_right(-a: Data, -b: Data, -c: Data, -d: Data, z: (a & b) & (c & d)) -> b:
  (x, y) = z
  (u, v) = x
  v

def in_right(+l: Nat, +w: Nat, +r: Nat, +t: Nat, +p: Nat, +q: Nat, +i: Yes(S.in_bounds(B.Bounds{l, w, r, t}, p, q))) -> Yes(Nat.is_lt(p, r)):
  part_right(Yes(Nat.is_le(l, p)), Yes(Nat.is_lt(p, r)), Yes(Nat.is_le(w, q)), Yes(Nat.is_lt(q, t)), S.in_parts(B.Bounds{l, w, r, t}, p, q, i))

def part_low(-a: Data, -b: Data, -c: Data, -d: Data, z: (a & b) & (c & d)) -> c:
  (x, y) = z
  (u, v) = y
  u

def in_low(+l: Nat, +w: Nat, +r: Nat, +t: Nat, +p: Nat, +q: Nat, +i: Yes(S.in_bounds(B.Bounds{l, w, r, t}, p, q))) -> Yes(Nat.is_le(w, q)):
  part_low(Yes(Nat.is_le(l, p)), Yes(Nat.is_lt(p, r)), Yes(Nat.is_le(w, q)), Yes(Nat.is_lt(q, t)), S.in_parts(B.Bounds{l, w, r, t}, p, q, i))

def part_top(-a: Data, -b: Data, -c: Data, -d: Data, z: (a & b) & (c & d)) -> d:
  (x, y) = z
  (u, v) = y
  v

def in_top(+l: Nat, +w: Nat, +r: Nat, +t: Nat, +p: Nat, +q: Nat, +i: Yes(S.in_bounds(B.Bounds{l, w, r, t}, p, q))) -> Yes(Nat.is_lt(q, t)):
  part_top(Yes(Nat.is_le(l, p)), Yes(Nat.is_lt(p, r)), Yes(Nat.is_le(w, q)), Yes(Nat.is_lt(q, t)), S.in_parts(B.Bounds{l, w, r, t}, p, q, i))

# A place in the box lies no further out than the block at an inlet.
def inner_of(b: B.Bounds, +p: Nat, +q: Nat, +u: Nat, +v: Nat, s: Game.Rot, +i: Yes(S.in_bounds(b, p, q)), +o: Yes(B.looks_out(b, u, v, s))) -> Yes(Li.inner(4n+p, 4n+q, 4n+u, 4n+v, s)):
  match b s:
    case B.Bounds{+l, +w, +r, +t} Game.East{}:
      A.succ_le_of_lt(p, 1n+u, A.lt_le_trans(p, r, 1n+u, in_right(l, w, r, t, p, q, i), o))
    case B.Bounds{+l, +w, +r, +t} Game.North{}:
      A.succ_le_of_lt(q, 1n+v, A.lt_le_trans(q, t, 1n+v, in_top(l, w, r, t, p, q, i), o))
    case B.Bounds{+l, +w, +r, +t} Game.West{}:
      A.le_trans(u, l, p, o, in_left(l, w, r, t, p, q, i))
    case B.Bounds{+l, +w, +r, +t} Game.South{}:
      A.le_trans(v, w, q, o, in_low(l, w, r, t, p, q, i))
