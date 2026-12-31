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
import ./SizesRole.bend as R
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesWay.bend as W

# From one block of a print to one it touches there is a way on the board, if it may hand something there.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Ways ----

def way_here(+raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, y: Yes(S.same(a, b))) -> W.Way(raw, rs, a, b):
  (Nil{}, y)

def way_one(+raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, y: Yes(S.has(K.next(rs, raw, rs, a, Nil{}), b))) -> W.Way(raw, rs, a, b):
  ([b], Pl.and_i(S.has(K.next(rs, raw, rs, a, Nil{}), b), S.same(b, b), y, Fl.same_self(b)))

def walk_join(ps: +List<S.Cell>, +qs: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, +c: S.Cell, +x: Yes(W.walk(ps, raw, rs, a, b)), +y: Yes(W.walk(qs, raw, rs, b, c))) -> Yes(W.walk(List.append(&2, S.Cell, ps, qs), raw, rs, a, c)):
  match ps:
    case Nil{}:
      %Equal.sym(S.Cell, a, b, S.same_eq(a, b, x)) : Yes(W.walk(qs, raw, rs, _, c))
      y
    case Con{+p, +r}:
      +n = {S.has(K.next(rs, raw, rs, a, Nil{}), p) : Bool}
      Pl.and_i(n, W.walk(List.append(&2, S.Cell, r, qs), raw, rs, p, c), Pl.and_l(n, W.walk(r, raw, rs, p, b), x), walk_join(r, qs, raw, rs, p, b, c, Pl.and_r(n, W.walk(r, raw, rs, p, b), x), y))

def way_join(+raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, +c: S.Cell, x: W.Way(raw, rs, a, b), y: W.Way(raw, rs, b, c)) -> W.Way(raw, rs, a, c):
  (+ps, u) = x
  (+qs, w) = y
  (List.append(&2, S.Cell, ps, qs), walk_join(ps, qs, raw, rs, a, b, c, u, w))

# ---- No block of side 3 ----

def Loose(-tiles: +List<B.Tile>, +t: B.Tile) -> Data:
  Yes(Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)))

def cell_free(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +u: S.Cell, +m: Yes(S.has(G.block(B.size(B.block_of(t)), c), u))) -> Yes(Ce.on_cell(t, S.base_x(tiles), S.base_y(tiles), u)):
  Hp.cov_in(t, S.base_x(tiles), S.base_y(tiles), c, u, s, Hp.block_in(B.size(B.block_of(t)), c, u, R.sizes(B.block_of(t)), m))

def cell_has(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +u: S.Cell, +m: Yes(S.has(G.block(B.size(B.block_of(t)), c), u))) -> Yes(S.has(Ce.free_of(tiles), u)):
  Hp.free_has(tiles, ins, os, nd, ok, u, Hp.free_at(tiles, ins, os, nd, ok, k, t, e, Pl.and_l(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), Pl.and_r(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), u, cell_free(tiles, ins, os, nd, ok, k, t, e, l, c, s, u, m)))

def cell_role(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +u: S.Cell, +m: Yes(S.has(G.block(B.size(B.block_of(t)), c), u))) -> {K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), u) == R.role_of(t, PF.ground(tiles, ins, os)) : K.Role}:
  Hp.role_at(tiles, ins, os, nd, ok, k, t, e, Pl.and_l(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), Pl.and_r(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), u, cell_free(tiles, ins, os, nd, ok, k, t, e, l, c, s, u, m))

def every_free(us: +List<S.Cell>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +m: Yes(K.every_in(us, G.block(B.size(B.block_of(t)), c)))) -> Yes(K.every_in(us, Ce.free_of(tiles))):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      +bs = {G.block(B.size(B.block_of(t)), c) : +List<S.Cell>}
      Pl.and_i(S.has(Ce.free_of(tiles), u), K.every_in(r, Ce.free_of(tiles)), cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, u, Pl.and_l(S.has(bs, u), K.every_in(r, bs), m)), every_free(r, tiles, ins, os, nd, ok, k, t, e, l, c, s, Pl.and_r(S.has(bs, u), K.every_in(r, bs), m)))

def self_cell(+n: Nat, z: {n == 1n : Nat} | ({n == 2n : Nat} | {n == 3n : Nat}), c: S.Cell) -> Yes(S.has(G.block(n, c), c)):
  match z c:
    case Inl{e} S.Cell{+i, +j}:
      %Equal.sym(Nat, n, 1n, e) : Yes(S.has(G.block(_, S.Cell{i, j}), S.Cell{i, j}))
      PF.or_l(S.same(S.Cell{i, j}, S.Cell{i, j}), False{}, Fl.same_self(S.Cell{i, j}))
    case Inr{Inl{e}} S.Cell{+i, +j}:
      %Equal.sym(Nat, n, 2n, e) : Yes(S.has(G.block(_, S.Cell{i, j}), S.Cell{i, j}))
      PF.or_l(S.same(S.Cell{i, j}, S.Cell{i, j}), S.has([S.Cell{1n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}], S.Cell{i, j}), Fl.same_self(S.Cell{i, j}))
    case Inr{Inr{e}} S.Cell{+i, +j}:
      %Equal.sym(Nat, n, 3n, e) : Yes(S.has(G.block(_, S.Cell{i, j}), S.Cell{i, j}))
      PF.or_l(S.same(S.Cell{i, j}, S.Cell{i, j}), S.has([S.Cell{1n+i, j}, S.Cell{2n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}, S.Cell{2n+i, 1n+j}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], S.Cell{i, j}), Fl.same_self(S.Cell{i, j}))

def own_cell(+t: B.Tile, +c: S.Cell) -> Yes(S.has(G.block(B.size(B.block_of(t)), c), c)):
  self_cell(B.size(B.block_of(t)), R.sizes(B.block_of(t)), c)

def Two(-n: Nat) -> Type:
  {n == 1n : Nat} | {n == 2n : Nat}

def two_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), z: {B.size(B.block_of(t)) == 1n : Nat} | ({B.size(B.block_of(t)) == 2n : Nat} | {B.size(B.block_of(t)) == 3n : Nat})) -> Two(B.size(B.block_of(t))):
  match z:
    case Inl{q}:
      Inl{q}
    case Inr{Inl{q}}:
      Inr{q}
    case Inr{Inr{+q}}:
      Empty.absurd(Two(B.size(B.block_of(t))), W.not_two(K.every_in(G.block(3n, c), Ce.free_of(tiles)), (%q : Yes(K.every_in(G.block(_, c), Ce.free_of(tiles))) every_free(G.block(B.size(B.block_of(t)), c), tiles, ins, os, nd, ok, k, t, e, l, c, s, Fl.every_self(G.block(B.size(B.block_of(t)), c)))),
        G.three_get(Ce.free_of(tiles), Ce.free_of(tiles), c, Hp.ok_three(tiles, ins, os, nd, ok), cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, c, own_cell(t, c)))))

def two_size(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c))) -> Two(B.size(B.block_of(t))):
  two_go(tiles, ins, os, nd, ok, k, t, e, l, c, s, R.sizes(B.block_of(t)))

# ---- From one cell of a block to another ----

def Touch(-u: S.Cell, -v: S.Cell) -> Type:
  &d:Game.Rot -> {Some{d} == K.touch(u, 1n, v, 1n) : Maybe<&2, Game.Rot>}

def some_touch(m: Maybe<&2, Game.Rot>, h: Yes(G.some_side(m))) -> &d:Game.Rot -> {Some{d} == m : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      Empty.absurd(&d:Game.Rot -> {Some{d} == None{} : Maybe<&2, Game.Rot>}, A.false_true(h))
    case Some{+d}:
      (d, {==})

def any_any(raw: Bool) -> Yes(True{}):
  {==}

def near_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(Ce.free_of(tiles), u)), +mv: Yes(S.has(Ce.free_of(tiles), v)), +au: {K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), u) == K.Any{} : K.Role}, +av: {K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), v) == K.Any{} : K.Role}, h: Touch(u, v)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v):
  (+d, e) = h
  way_one(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v, St.free_free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), raw, u, v, d, mu, mv, e, (%Equal.sym(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), u), K.Any{}, au) : Yes(K.beside(raw, _, d, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), v)))
    %Equal.sym(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), v), K.Any{}, av) : Yes(K.beside(raw, K.Any{}, d, _))
    any_any(raw))))

def any_role(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +two: {B.size(B.block_of(t)) == 2n : Nat}, +u: S.Cell, +m: Yes(S.has(G.block(B.size(B.block_of(t)), c), u))) -> {K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), u) == K.Any{} : K.Role}:
  Equal.trans(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), u), R.role_of(t, PF.ground(tiles, ins, os)), K.Any{}, cell_role(tiles, ins, os, nd, ok, k, t, e, l, c, s, u, m), R.two_role(t, PF.ground(tiles, ins, os), Pl.and_l(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), A.is_eq_of_eq(B.size(B.block_of(t)), 2n, two)))

def near_way(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +two: {B.size(B.block_of(t)) == 2n : Nat}, +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(G.block(B.size(B.block_of(t)), c), u)), +mv: Yes(S.has(G.block(B.size(B.block_of(t)), c), v)), h: Yes(G.near(u, v))) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v):
  near_go(tiles, ins, os, nd, ok, raw, u, v, cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, u, mu), cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, v, mv), any_role(tiles, ins, os, nd, ok, k, t, e, l, c, s, two, u, mu), any_role(tiles, ins, os, nd, ok, k, t, e, l, c, s, two, v, mv), some_touch(K.touch(u, 1n, v, 1n), h))

def over_way(xs: +List<S.Cell>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +two: {B.size(B.block_of(t)) == 2n : Nat}, +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(G.block(B.size(B.block_of(t)), c), u)), +mv: Yes(S.has(G.block(B.size(B.block_of(t)), c), v)), +i: Yes(K.every_in(xs, G.block(B.size(B.block_of(t)), c))), h: Yes(G.over(xs, u, v))) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v):
  match xs:
    case Nil{}:
      Empty.absurd(W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v), A.false_true(h))
    case Con{+x, +r}:
      +bs = {G.block(B.size(B.block_of(t)), c) : +List<S.Cell>}
      +mx = {Pl.and_l(S.has(bs, x), K.every_in(r, bs), i) : Yes(S.has(bs, x))}
      S.either(G.near(u, x) && G.near(x, v), G.over(r, u, v), W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v), h,
        +y => way_join(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, x, v, near_way(tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, two, u, x, mu, mx, Pl.and_l(G.near(u, x), G.near(x, v), y)), near_way(tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, two, x, v, mx, mv, Pl.and_r(G.near(u, x), G.near(x, v), y))),
        y => over_way(r, tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, two, u, v, mu, mv, Pl.and_r(S.has(bs, x), K.every_in(r, bs), i), y))

def one_same(+c: S.Cell, +u: S.Cell, h: Yes(S.has([c], u))) -> {c == u : S.Cell}:
  S.either(S.same(c, u), False{}, {c == u : S.Cell}, h, +y => S.same_eq(c, u, y), y => Empty.absurd({c == u : S.Cell}, A.false_true(y)))

def one_way(+raw: Bool, +rs: +List<K.Row>, +c: S.Cell, +u: S.Cell, +v: S.Cell, a: {c == u : S.Cell}, b: {c == v : S.Cell}) -> W.Way(raw, rs, u, v):
  %a : W.Way(raw, rs, _, v)
  %b : W.Way(raw, rs, c, _)
  way_here(raw, rs, c, c, Fl.same_self(c))

def sub_go(b: Bool, +a: S.Cell, +r: +List<S.Cell>, -m: +List<S.Cell>, +c: S.Cell, h: (Yes(b) & Yes(S.same(a, c))) | Yes(S.has(m, c)), f: Yes(S.has(m, c)) -> Yes(S.has(r, c))) -> Yes(S.has(a <> r, c)):
  match h:
    case Inl{x}:
      (y, z) = x
      PF.or_l(S.same(a, c), S.has(r, c), z)
    case Inr{x}:
      PF.or_r(S.same(a, c), S.has(r, c), f(x))

def cells_sub(cs: +List<S.Cell>, +ss: +List<S.Cell>, +c: S.Cell, h: Yes(S.has(K.unused(cs, ss), c))) -> Yes(S.has(cs, c)):
  match cs:
    case Nil{}:
      h
    case Con{+b, +r}:
      sub_go(Bool.not(S.taken(ss, b)), b, r, K.unused(r, ss), c, Ce.keep_get(Bool.not(S.taken(ss, b)), b, K.unused(r, ss), c, h), y => cells_sub(r, ss, c, y))

def inside_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(G.block(B.size(B.block_of(t)), c), u)), +mv: Yes(S.has(G.block(B.size(B.block_of(t)), c), v)), z: Two(B.size(B.block_of(t)))) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v):
  match z:
    case Inl{+q}:
      one_way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, u, v, one_same(c, u, (%q : Yes(S.has(G.block(_, c), u)) mu)), one_same(c, v, (%q : Yes(S.has(G.block(_, c), v)) mv)))
    case Inr{+q}:
      +bs = {G.block(B.size(B.block_of(t)), c) : +List<S.Cell>}
      +gs = {Hp.ok_geo(tiles, ins, os, nd, ok) : Yes(G.geo(S.box_w(tiles), S.box_h(tiles)))}
      +so = {Pl.and_r(G.pairs(S.cells(S.box_w(tiles), S.box_h(tiles)), S.cells(S.box_w(tiles), S.box_h(tiles)), 2n, 1n) && G.pairs(S.cells(S.box_w(tiles), S.box_h(tiles)), S.cells(S.box_w(tiles), S.box_h(tiles)), 2n, 2n), G.solid(S.cells(S.box_w(tiles), S.box_h(tiles))), Pl.and_r(G.pairs(S.cells(S.box_w(tiles), S.box_h(tiles)), S.cells(S.box_w(tiles), S.box_h(tiles)), 1n, 1n) && G.pairs(S.cells(S.box_w(tiles), S.box_h(tiles)), S.cells(S.box_w(tiles), S.box_h(tiles)), 1n, 2n),
        (G.pairs(S.cells(S.box_w(tiles), S.box_h(tiles)), S.cells(S.box_w(tiles), S.box_h(tiles)), 2n, 1n) && G.pairs(S.cells(S.box_w(tiles), S.box_h(tiles)), S.cells(S.box_w(tiles), S.box_h(tiles)), 2n, 2n)) && G.solid(S.cells(S.box_w(tiles), S.box_h(tiles))), gs)) : Yes(G.solid(S.cells(S.box_w(tiles), S.box_h(tiles))))}
      +ja = {(%Equal.sym(Nat, B.size(B.block_of(t)), 2n, q) : Yes(G.joined_all(G.block(_, c), G.block(_, c))) G.solid_get(S.cells(S.box_w(tiles), S.box_h(tiles)), c, so, cells_sub(S.cells(S.box_w(tiles), S.box_h(tiles)), S.drawing(tiles), c, cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, c, own_cell(t, c))))) : Yes(G.joined_all(bs, bs))}
      S.either(S.same(u, v), G.near(u, v) || G.over(bs, u, v), W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v), G.joined_get(bs, bs, u, v, G.joined_all_get(bs, bs, u, ja, mu), mv), y => way_here(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v, y),
        y => S.either(G.near(u, v), G.over(bs, u, v), W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v), y, x => near_way(tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, q, u, v, mu, mv, x), x => over_way(bs, tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, q, u, v, mu, mv, Fl.every_self(bs), x)))

# From any cell of a block to any other.
def inside(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(G.block(B.size(B.block_of(t)), c), u)), +mv: Yes(S.has(G.block(B.size(B.block_of(t)), c), v))) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), u, v):
  inside_go(tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, u, v, mu, mv, two_size(tiles, ins, os, nd, ok, k, t, e, l, c, s))
