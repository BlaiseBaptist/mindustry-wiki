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
import ./SizesPass.bend as Pa
import ./SizesRole.bend as R
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesWay.bend as W

# What one block of a print may hand to one that it touches goes from cell to cell on the board.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Two of their cells touch ----

def pair_go(+w: Nat, +h: Nat, +n: Nat, +m: Nat, zn: Pa.Two(n), zm: Pa.Two(m), +a: S.Cell, +b: S.Cell, +ma: Yes(S.has(S.cells(w, h), a)), +mb: Yes(S.has(S.cells(w, h), b)), p11: Yes(G.pairs(S.cells(w, h), S.cells(w, h), 1n, 1n)), p12: Yes(G.pairs(S.cells(w, h), S.cells(w, h), 1n, 2n)), p21: Yes(G.pairs(S.cells(w, h), S.cells(w, h), 2n, 1n)), p22: Yes(G.pairs(S.cells(w, h), S.cells(w, h), 2n, 2n))) -> Yes(G.pair(K.touch(a, n, b, m), a, n, b, m)):
  match zn zm:
    case Inl{x} Inl{y}:
      %Equal.sym(Nat, n, 1n, x) : Yes(G.pair(K.touch(a, _, b, m), a, _, b, m))
      %Equal.sym(Nat, m, 1n, y) : Yes(G.pair(K.touch(a, 1n, b, _), a, 1n, b, _))
      G.pairs_get(S.cells(w, h), S.cells(w, h), 1n, 1n, a, b, p11, ma, mb)
    case Inl{x} Inr{y}:
      %Equal.sym(Nat, n, 1n, x) : Yes(G.pair(K.touch(a, _, b, m), a, _, b, m))
      %Equal.sym(Nat, m, 2n, y) : Yes(G.pair(K.touch(a, 1n, b, _), a, 1n, b, _))
      G.pairs_get(S.cells(w, h), S.cells(w, h), 1n, 2n, a, b, p12, ma, mb)
    case Inr{x} Inl{y}:
      %Equal.sym(Nat, n, 2n, x) : Yes(G.pair(K.touch(a, _, b, m), a, _, b, m))
      %Equal.sym(Nat, m, 1n, y) : Yes(G.pair(K.touch(a, 2n, b, _), a, 2n, b, _))
      G.pairs_get(S.cells(w, h), S.cells(w, h), 2n, 1n, a, b, p21, ma, mb)
    case Inr{x} Inr{y}:
      %Equal.sym(Nat, n, 2n, x) : Yes(G.pair(K.touch(a, _, b, m), a, _, b, m))
      %Equal.sym(Nat, m, 2n, y) : Yes(G.pair(K.touch(a, 2n, b, _), a, 2n, b, _))
      G.pairs_get(S.cells(w, h), S.cells(w, h), 2n, 2n, a, b, p22, ma, mb)

def pair_yes(+w: Nat, +h: Nat, +g: Yes(G.geo(w, h)), +n: Nat, +m: Nat, +a: S.Cell, +b: S.Cell, zn: Pa.Two(n), zm: Pa.Two(m), +ma: Yes(S.has(S.cells(w, h), a)), +mb: Yes(S.has(S.cells(w, h), b))) -> Yes(G.pair(K.touch(a, n, b, m), a, n, b, m)):
  +cs = {S.cells(w, h) : +List<S.Cell>}
  +x = {G.pairs(cs, cs, 1n, 1n) && G.pairs(cs, cs, 1n, 2n) : Bool}
  +y = {G.pairs(cs, cs, 2n, 1n) && G.pairs(cs, cs, 2n, 2n) : Bool}
  +gx = {Pl.and_l(x, y && G.solid(cs), g) : Yes(x)}
  +gy = {Pl.and_l(y, G.solid(cs), Pl.and_r(x, y && G.solid(cs), g)) : Yes(y)}
  pair_go(w, h, n, m, zn, zm, a, b, ma, mb, Pl.and_l(G.pairs(cs, cs, 1n, 1n), G.pairs(cs, cs, 1n, 2n), gx), Pl.and_r(G.pairs(cs, cs, 1n, 1n), G.pairs(cs, cs, 1n, 2n), gx), Pl.and_l(G.pairs(cs, cs, 2n, 1n), G.pairs(cs, cs, 2n, 2n), gy), Pl.and_r(G.pairs(cs, cs, 2n, 1n), G.pairs(cs, cs, 2n, 2n), gy))

def meet(+w: Nat, +h: Nat, +g: Yes(G.geo(w, h)), +n: Nat, +m: Nat, +a: S.Cell, +b: S.Cell, zn: Pa.Two(n), zm: Pa.Two(m), +ma: Yes(S.has(S.cells(w, h), a)), +mb: Yes(S.has(S.cells(w, h), b)), +d: Game.Rot, q: {K.touch(a, n, b, m) == Some{d} : Maybe<&2, Game.Rot>}) -> G.Meet(G.block(n, a), G.block(m, b), a, n, b, m, d):
  G.meet_of(K.touch(a, n, b, m), a, n, b, m, d, q, pair_yes(w, h, g, n, m, a, b, zn, zm, ma, mb))

def fit_uv(+a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell, +v: S.Cell, h: Yes(G.fits(a, n, c, m, d, u, v))) -> {Some{d} == K.touch(u, 1n, v, 1n) : Maybe<&2, Game.Rot>}:
  G.on_is(K.touch(u, 1n, v, 1n), d, Pl.and_l(G.on(K.touch(u, 1n, v, 1n), d), G.on(K.touch(a, n, v, 1n), d) && G.on(K.touch(u, 1n, c, m), d), h))

def fit_av(+a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell, +v: S.Cell, h: Yes(G.fits(a, n, c, m, d, u, v))) -> {Some{d} == K.touch(a, n, v, 1n) : Maybe<&2, Game.Rot>}:
  G.on_is(K.touch(a, n, v, 1n), d, Pl.and_l(G.on(K.touch(a, n, v, 1n), d), G.on(K.touch(u, 1n, c, m), d), Pl.and_r(G.on(K.touch(u, 1n, v, 1n), d), G.on(K.touch(a, n, v, 1n), d) && G.on(K.touch(u, 1n, c, m), d), h)))

def fit_uc(+a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell, +v: S.Cell, h: Yes(G.fits(a, n, c, m, d, u, v))) -> {Some{d} == K.touch(u, 1n, c, m) : Maybe<&2, Game.Rot>}:
  G.on_is(K.touch(u, 1n, c, m), d, Pl.and_r(G.on(K.touch(a, n, v, 1n), d), G.on(K.touch(u, 1n, c, m), d), Pl.and_r(G.on(K.touch(u, 1n, v, 1n), d), G.on(K.touch(a, n, v, 1n), d) && G.on(K.touch(u, 1n, c, m), d), h)))

# ---- The lower left cells lie in the box ----

def cell_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c))) -> Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), c)):
  Pa.cells_sub(S.cells(S.box_w(tiles), S.box_h(tiles)), S.drawing(tiles), c, Pa.cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, c, Pa.own_cell(t, c)))

def oven_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +c: S.Cell, +m: Yes(S.has(S.drawing(tiles), c))) -> Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), c)):
  Fl.every_get(S.drawing(tiles), S.cells(S.box_w(tiles), S.box_h(tiles)), c, Hp.ok_in(tiles, ins, os, nd, ok), m)

# ---- The three ways to touch ----

def loose_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, S.base_x(tiles), S.base_y(tiles), b)), +d: Game.Rot, +h: Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, R.role_of(u, PF.ground(tiles, ins, os)))), y: G.Meet(G.block(B.size(B.block_of(t)), c), G.block(B.size(B.block_of(u)), b), c, B.size(B.block_of(t)), b, B.size(B.block_of(u)), d)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  (+x, y1) = y
  (+v, y2) = y1
  (+mx, y3) = y2
  (+mv, y4) = y3
  Pa.way_join(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, x, b, Pa.inside(tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, c, x, Pa.own_cell(t, c), mx), Pa.way_join(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), x, v, b, Pa.way_one(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), x, v,
    St.free_free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), raw, x, v, d, Pa.cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, x, mx), Pa.cell_has(tiles, ins, os, nd, ok, j, u, f, o, b, z, v, mv), fit_uv(c, B.size(B.block_of(t)), b, B.size(B.block_of(u)), d, x, v, y4),
      (%Equal.sym(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), x), R.role_of(t, PF.ground(tiles, ins, os)), Pa.cell_role(tiles, ins, os, nd, ok, k, t, e, l, c, s, x, mx)) : Yes(K.beside(raw, _, d, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), v)))
        %Equal.sym(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), v), R.role_of(u, PF.ground(tiles, ins, os)), Pa.cell_role(tiles, ins, os, nd, ok, j, u, f, o, b, z, v, mv)) : Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, _))
        h))), Pa.inside(tiles, ins, os, nd, ok, raw, j, u, f, o, b, z, v, b, mv, Pa.own_cell(u, b))))

def loose_way(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, S.base_x(tiles), S.base_y(tiles), b)), +d: Game.Rot, +h: Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, R.role_of(u, PF.ground(tiles, ins, os)))), +q: {K.touch(c, B.size(B.block_of(t)), b, B.size(B.block_of(u))) == Some{d} : Maybe<&2, Game.Rot>}) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  loose_go(tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, j, u, f, o, b, z, d, h, meet(S.box_w(tiles), S.box_h(tiles), Hp.ok_geo(tiles, ins, os, nd, ok), B.size(B.block_of(t)), B.size(B.block_of(u)), c, b, Pa.two_size(tiles, ins, os, nd, ok, k, t, e, l, c, s), Pa.two_size(tiles, ins, os, nd, ok, j, u, f, o, b, z), cell_in(tiles, ins, os, nd, ok, k, t, e, l, c, s), cell_in(tiles, ins, os, nd, ok, j, u, f, o, b, z), d, q))

def into_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +b: S.Cell, +mb: Yes(S.has(S.drawing(tiles), b)), +d: Game.Rot, +h: Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, K.Oven{})), y: G.Meet(G.block(B.size(B.block_of(t)), c), G.block(2n, b), c, B.size(B.block_of(t)), b, 2n, d)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  (+x, y1) = y
  (+v, y2) = y1
  (+mx, y3) = y2
  (+mv, y4) = y3
  Pa.way_join(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, x, b, Pa.inside(tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, c, x, Pa.own_cell(t, c), mx), Pa.way_one(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), x, b,
    St.free_oven(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), raw, x, b, d, Pa.cell_has(tiles, ins, os, nd, ok, k, t, e, l, c, s, x, mx), Ce.oven_off(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), b, mb), mb, fit_uc(c, B.size(B.block_of(t)), b, 2n, d, x, v, y4),
      (%Equal.sym(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), x), R.role_of(t, PF.ground(tiles, ins, os)), Pa.cell_role(tiles, ins, os, nd, ok, k, t, e, l, c, s, x, mx)) : Yes(K.beside(raw, _, d, K.Oven{})) h))))

# Into a smelter.
def into_way(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +b: S.Cell, +mb: Yes(S.has(S.drawing(tiles), b)), +d: Game.Rot, +h: Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, K.Oven{})), +q: {K.touch(c, B.size(B.block_of(t)), b, 2n) == Some{d} : Maybe<&2, Game.Rot>}) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  into_go(tiles, ins, os, nd, ok, raw, k, t, e, l, c, s, b, mb, d, h, meet(S.box_w(tiles), S.box_h(tiles), Hp.ok_geo(tiles, ins, os, nd, ok), B.size(B.block_of(t)), 2n, c, b, Pa.two_size(tiles, ins, os, nd, ok, k, t, e, l, c, s), Inr{{==}}, cell_in(tiles, ins, os, nd, ok, k, t, e, l, c, s), oven_in(tiles, ins, os, nd, ok, b, mb), d, q))

def out_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +c: S.Cell, +mc: Yes(S.has(S.drawing(tiles), c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, S.base_x(tiles), S.base_y(tiles), b)), +d: Game.Rot, +h: Yes(K.beside(raw, K.Oven{}, d, R.role_of(u, PF.ground(tiles, ins, os)))), y: G.Meet(G.block(2n, c), G.block(B.size(B.block_of(u)), b), c, 2n, b, B.size(B.block_of(u)), d)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  (+x, y1) = y
  (+v, y2) = y1
  (+mx, y3) = y2
  (+mv, y4) = y3
  Pa.way_join(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, v, b, Pa.way_one(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, v,
    St.oven_free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), raw, c, v, d, Ce.oven_off(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c, mc), mc, Pa.cell_has(tiles, ins, os, nd, ok, j, u, f, o, b, z, v, mv), fit_av(c, 2n, b, B.size(B.block_of(u)), d, x, v, y4),
      (%Equal.sym(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), nd, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), v), R.role_of(u, PF.ground(tiles, ins, os)), Pa.cell_role(tiles, ins, os, nd, ok, j, u, f, o, b, z, v, mv)) : Yes(K.beside(raw, K.Oven{}, d, _)) h))), Pa.inside(tiles, ins, os, nd, ok, raw, j, u, f, o, b, z, v, b, mv, Pa.own_cell(u, b)))

# Out of a smelter.
def out_way(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +c: S.Cell, +mc: Yes(S.has(S.drawing(tiles), c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, S.base_x(tiles), S.base_y(tiles), b)), +d: Game.Rot, +h: Yes(K.beside(raw, K.Oven{}, d, R.role_of(u, PF.ground(tiles, ins, os)))), +q: {K.touch(c, 2n, b, B.size(B.block_of(u))) == Some{d} : Maybe<&2, Game.Rot>}) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  out_go(tiles, ins, os, nd, ok, raw, c, mc, j, u, f, o, b, z, d, h, meet(S.box_w(tiles), S.box_h(tiles), Hp.ok_geo(tiles, ins, os, nd, ok), 2n, B.size(B.block_of(u)), c, b, Inr{{==}}, Pa.two_size(tiles, ins, os, nd, ok, j, u, f, o, b, z), oven_in(tiles, ins, os, nd, ok, c, mc), cell_in(tiles, ins, os, nd, ok, j, u, f, o, b, z), d, q))

# ---- One hand-over ----

def no_ovens(raw: Bool, d: Game.Rot, -r: Type, h: Yes(K.beside(raw, K.Oven{}, d, K.Oven{}))) -> r:
  match raw:
    case True{}:
      Empty.absurd(r, A.false_true(h))
    case False{}:
      Empty.absurd(r, A.false_true(h))

def sm_split(+tiles: +List<B.Tile>, +t: B.Tile, +c: S.Cell, h: Yes((PF.sm(t) && S.has(S.drawing(tiles), c)) || (Bool.not(PF.sm(t)) && Bool.not(PF.nd(t))))) -> Yes(PF.sm(t) && S.has(S.drawing(tiles), c)) | Pa.Loose(tiles, t):
  S.either(PF.sm(t) && S.has(S.drawing(tiles), c), Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)), Yes(PF.sm(t) && S.has(S.drawing(tiles), c)) | Pa.Loose(tiles, t), h, y => Inl{y}, y => Inr{y})

def side_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +c: S.Cell, +s: Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +b: S.Cell, +z: Yes(Hp.sits(u, S.base_x(tiles), S.base_y(tiles), b)), +d: Game.Rot, +h: Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, R.role_of(u, PF.ground(tiles, ins, os)))), +q: {K.touch(c, B.size(B.block_of(t)), b, B.size(B.block_of(u))) == Some{d} : Maybe<&2, Game.Rot>},
    x: Yes(PF.sm(t) && S.has(S.drawing(tiles), c)) | Pa.Loose(tiles, t), y: Yes(PF.sm(u) && S.has(S.drawing(tiles), b)) | Pa.Loose(tiles, u)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  match x y:
    case Inl{+m} Inl{+n}:
      +st = {Pl.and_l(PF.sm(t), S.has(S.drawing(tiles), c), m) : Yes(PF.sm(t))}
      +su = {Pl.and_l(PF.sm(u), S.has(S.drawing(tiles), b), n) : Yes(PF.sm(u))}
      no_ovens(raw, d, W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b), (%R.sm_role(t, PF.ground(tiles, ins, os), st) : Yes(K.beside(raw, _, d, K.Oven{})) %R.sm_role(u, PF.ground(tiles, ins, os), su) : Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, _)) h))
    case Inl{+m} Inr{+n}:
      +st = {Pl.and_l(PF.sm(t), S.has(S.drawing(tiles), c), m) : Yes(PF.sm(t))}
      out_way(tiles, ins, os, nd, ok, raw, c, Pl.and_r(PF.sm(t), S.has(S.drawing(tiles), c), m), j, u, f, n, b, z, d, (%R.sm_role(t, PF.ground(tiles, ins, os), st) : Yes(K.beside(raw, _, d, R.role_of(u, PF.ground(tiles, ins, os)))) h), (%R.sm_size(B.block_of(t), st) : {K.touch(c, _, b, B.size(B.block_of(u))) == Some{d} : Maybe<&2, Game.Rot>} q))
    case Inr{+m} Inl{+n}:
      +su = {Pl.and_l(PF.sm(u), S.has(S.drawing(tiles), b), n) : Yes(PF.sm(u))}
      into_way(tiles, ins, os, nd, ok, raw, k, t, e, m, c, s, b, Pl.and_r(PF.sm(u), S.has(S.drawing(tiles), b), n), d, (%R.sm_role(u, PF.ground(tiles, ins, os), su) : Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, _)) h), (%R.sm_size(B.block_of(u), su) : {K.touch(c, B.size(B.block_of(t)), b, _) == Some{d} : Maybe<&2, Game.Rot>} q))
    case Inr{+m} Inr{+n}:
      loose_way(tiles, ins, os, nd, ok, raw, k, t, e, m, c, s, j, u, f, n, b, z, d, h, q)

def side_way(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +c: S.Cell, +x: Hp.Rep(tiles, t, c), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), +d: Game.Rot, +h: Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, R.role_of(u, PF.ground(tiles, ins, os)))), +q: {B.touching(t, u) == Some{d} : Maybe<&2, Game.Rot>}) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  (+s, m) = x
  (+z, n) = y
  side_go(tiles, ins, os, nd, ok, raw, k, t, e, c, s, j, u, f, b, z, d, h, (%Hp.touch_same(t, u, S.base_x(tiles), S.base_y(tiles), c, b, s, z) : {_ == Some{d} : Maybe<&2, Game.Rot>} q), sm_split(tiles, t, c, m), sm_split(tiles, u, b, n))
