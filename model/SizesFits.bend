import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Machine.bend as M
import ./NoCross.bend as N
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesNear.bend as Ne
import ./SizesPorts.bend as Po
import ./Tight.bend as Ti
import ./Timing.bend as T

# What the scan of SizesDraw.bend says about a print: its drawing is one of those the scan leaves.

# ---- The scan meets the drawing ----

def scan_step(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>,
    +e: {S.corner_at(us, p, q, c) == b : Bool}, +y: D.Yes(D.scan(r, k, all, w, h, left, acc) && (S.crosses(acc, c) || D.scan(r, k, all, w, h, left, c <> acc))),
    no: D.Yes(b) -> D.Yes(S.crosses(acc, c)) -> Empty) -> D.Yes(D.scan(r, k, all, w, h, left, S.keep(b, c, acc))):
  match b:
    case True{}:
      PF.or_no(S.crosses(acc, c), D.scan(r, k, all, w, h, left, c <> acc), Pl.not_i(S.crosses(acc, c), no({==})),
        Pl.and_r(D.scan(r, k, all, w, h, left, acc), S.crosses(acc, c) || D.scan(r, k, all, w, h, left, c <> acc), y))
    case False{}:
      Pl.and_l(D.scan(r, k, all, w, h, left, acc), S.crosses(acc, c) || D.scan(r, k, all, w, h, left, c <> acc), y)

def scan_sound(cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>,
    +a: D.Yes(B.apart(us)), +e: D.Yes(S.every(acc, us, p, q)), +y: D.Yes(D.scan(cs, k, all, w, h, left, acc)), +n: D.Yes(Nat.is_le(k, Nat.add(S.cnt(cs, us, p, q), S.len(acc))))) ->
    D.Yes(D.leaf(all, k, w, h, left, S.gather(cs, us, p, q, acc))):
  match cs:
    case Nil{}:
      S.second(Nat.is_le(k, S.len(acc)), D.leaf(all, k, w, h, left, acc), y, n)
    case Con{+c, +r}:
      +b = {S.corner_at(us, p, q, c) : Bool}
      +rest = {D.scan(r, k, all, w, h, left, acc) && (S.crosses(acc, c) || D.scan(r, k, all, w, h, left, c <> acc)) : Bool}
      scan_sound(r, k, all, w, h, left, us, p, q, S.keep(b, c, acc), a, S.every_keep(b, c, acc, us, p, q, {==}, e),
        scan_step(b, c, r, k, all, w, h, left, us, p, q, acc, {==},
          S.second(Nat.is_le(k, Nat.add(1n+S.len(r), S.len(acc))), rest, y, A.le_trans(k, Nat.add(S.cnt(c <> r, us, p, q), S.len(acc)), Nat.add(1n+S.len(r), S.len(acc)), n,
            A.add_le_add_r(S.cnt(c <> r, us, p, q), 1n+S.len(r), S.len(acc), S.cnt_le(c <> r, us, p, q)))),
          z => x => S.cell_cross(c, acc, us, p, q, a, e, z, x)),
        (%S.len_keep(b, c, S.cnt(r, us, p, q), acc) : {Nat.is_le(k, _) == True{} : Bool} n))

def box_does(b: S.Cell, +areas: +List<Nat>, +k: Nat, +all: Bool, +left: +List<S.Drawing>) -> Bool:
  match b:
    case S.Cell{+w, +h}:
      Bool.not(B.has_nat(areas, Nat.mul(w, h))) || D.box_scan(w, h, k, all, left)

def box_asked(b: S.Cell, +areas: +List<Nat>) -> Bool:
  match b:
    case S.Cell{+w, +h}:
      B.has_nat(areas, Nat.mul(w, h))

def box_go(b: S.Cell, +areas: +List<Nat>, +k: Nat, +all: Bool, +left: +List<S.Drawing>, m: D.Yes(box_asked(b, areas)), y: D.Yes(box_does(b, areas, k, all, left))) -> D.Yes(D.box_of(b, k, all, left)):
  match b:
    case S.Cell{+w, +h}:
      S.second(B.has_nat(areas, Nat.mul(w, h)), D.box_scan(w, h, k, all, left), y, m)

def box_same(+c: S.Cell, +b: S.Cell, +areas: +List<Nat>, +k: Nat, +all: Bool, +left: +List<S.Drawing>, +e: {c == b : S.Cell}, m: D.Yes(box_asked(b, areas)), y: D.Yes(box_does(c, areas, k, all, left))) -> D.Yes(D.box_of(b, k, all, left)):
  box_go(b, areas, k, all, left, m, (%e : D.Yes(box_does(_, areas, k, all, left)) y))

def boxes_at(bs: +List<S.Cell>, +areas: +List<Nat>, +k: Nat, +all: Bool, +left: +List<S.Drawing>, +w: Nat, +h: Nat, y: D.Yes(S.has(bs, S.Cell{w, h})),
    +m: D.Yes(B.has_nat(areas, Nat.mul(w, h))), +n: D.Yes(D.boxes(bs, areas, k, all, left))) -> D.Yes(D.box_scan(w, h, k, all, left)):
  match bs:
    case Nil{}:
      Empty.absurd(D.Yes(D.box_scan(w, h, k, all, left)), A.false_true(y))
    case Con{S.Cell{+a, +b}, +r}:
      +g = {Bool.not(B.has_nat(areas, Nat.mul(a, b))) || D.box_scan(a, b, k, all, left) : Bool}
      S.either(S.same(S.Cell{a, b}, S.Cell{w, h}), S.has(r, S.Cell{w, h}), D.Yes(D.box_scan(w, h, k, all, left)), y,
        e => box_same(S.Cell{a, b}, S.Cell{w, h}, areas, k, all, left, S.same_eq(S.Cell{a, b}, S.Cell{w, h}, e), m, Pl.and_l(g, D.boxes(r, areas, k, all, left), n)),
        e => boxes_at(r, areas, k, all, left, w, h, e, m, Pl.and_r(g, D.boxes(r, areas, k, all, left), n)))

def side_small(+w: Nat, +h: Nat, +y: D.Yes(Nat.is_le(Nat.mul(w, h), 39n)), +k: D.Yes(Nat.is_le(2n, h)), d: D.Yes(Nat.is_le(w, 19n)) | D.Yes(Nat.is_lt(19n, w))) -> D.Yes(Nat.is_le(w, 19n)):
  match d:
    case Inl{z}:
      z
    case Inr{z}:
      Empty.absurd(D.Yes(Nat.is_le(w, 19n)), A.false_true(A.le_trans(40n, Nat.mul(w, h), 39n, A.mul_le_mul(20n, w, 2n, h, A.succ_le_of_lt(19n, w, z), k), y)))

def box_met(+tiles: +List<B.Tile>, +top: Nat, +tt: D.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +k: Nat, +all: Bool, +left: +List<S.Drawing>, +c: D.Clean(top, k, all, areas, left), +wx: D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +a: D.Yes(B.apart(B.shift(tiles))), +n: D.Yes(Nat.is_le(k, PF.smelter_count(tiles))),
    +m: D.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: D.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 39n))) -> D.Yes(D.leaf(all, k, S.box_w(tiles), S.box_h(tiles), left, S.drawing(tiles))):
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +b = {B.bounds(tiles) : B.Bounds}
  +us = {B.shift(tiles) : +List<B.Tile>}
  +cs = {S.cells(A.pred(w), A.pred(h)) : +List<S.Cell>}
  +w2 = {S.two_side(b, Pl.X{}, wx) : D.Yes(Nat.is_le(2n, w))}
  +h2 = {S.two_side(b, Pl.Y{}, wy) : D.Yes(Nat.is_le(2n, h))}
  +ar = {(%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {Nat.is_le(_, 39n) == True{} : Bool} z) : D.Yes(Nat.is_le(Nat.mul(w, h), 39n))}
  scan_sound(cs, k, all, w, h, left, us, S.base_x(tiles), S.base_y(tiles), Nil{}, a, {==},
    boxes_at(S.cells(top, top), areas, k, all, left, w, h,
      S.in_cells(top, top, w, h, A.lt_le_trans(0n, 2n, w, {==}, w2), A.le_trans(w, 19n, top, side_small(w, h, ar, h2, A.le_or_gt(w, 19n)), tt), A.lt_le_trans(0n, 2n, h, {==}, h2),
        A.le_trans(h, 19n, top, side_small(h, w, (%A.mul_comm(w, h) : {Nat.is_le(_, 39n) == True{} : Bool} ar), w2, A.le_or_gt(h, 19n)), tt)),
      (%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {B.has_nat(areas, _) == True{} : Bool} m), c),
    (%Equal.sym(Nat, Nat.add(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), 0n), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), A.add_zero(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)))) :
       {Nat.is_le(k, _) == True{} : Bool}
     A.le_trans(k, PF.smelter_count(us), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), (%Equal.sym(Nat, PF.smelter_count(us), PF.smelter_count(tiles), S.count_shift(tiles)) : {Nat.is_le(k, _) == True{} : Bool} n),
       S.cnt_all(us, cs, S.base_x(tiles), S.base_y(tiles), a, S.fits_all(tiles, b, S.boxed_all(tiles))))))

# ---- A node that fits ----

def near_as(v: S.Cell, s: S.Cell, y: D.Yes(Ne.near(v, s))) -> D.Yes(D.near(v, s)):
  match v s:
    case S.Cell{i, j} S.Cell{g, l}:
      y

def outer_as(+w: Nat, +h: Nat, c: S.Cell) -> {W.outer_sides(w, h, c) == D.outer_sides(w, h, c) : Nat}:
  match c:
    case S.Cell{i, j}:
      {==}

def beside_as(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell) -> {W.beside(ts, s, c) == D.beside(ts, s, c) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(Bool, Bool, z => (Bool.not(S.same(t, s)) && S.has(S.ring(t), c)) || z, W.beside(r, s, c), D.beside(r, s, c), beside_as(r, s, c))

def narrow_as(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> {Ti.narrow(ts, s, c, w, h, ss, v) == D.narrow(ts, s, c, w, h, ss, v) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(Bool, Bool, z => (S.same(t, s) || (Bool.not(S.has(S.ring(t), c)) || Nat.is_le(S.len(S.frees(S.ring(t), w, h, ss, v)), 3n))) && z, Ti.narrow(r, s, c, w, h, ss, v), D.narrow(r, s, c, w, h, ss, v), narrow_as(r, s, c, w, h, ss, v))

def settled_as(fs: +List<S.Cell>, +s: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, y: D.Yes(Ti.settled(fs, s, w, h, ss, v))) -> D.Yes(D.settled(fs, s, w, h, ss, v)):
  match fs:
    case Nil{}:
      y
    case Con{+c, Nil{}}:
      %outer_as(w, h, c) : D.Yes(S.some(S.frees(S.around(c), w, h, ss, v)) || ((Nat.is_le(2n, _) && D.beside(ss, s, c)) || Bool.not(D.narrow(ss, s, c, w, h, ss, v))))
      %beside_as(ss, s, c) : D.Yes(S.some(S.frees(S.around(c), w, h, ss, v)) || ((Nat.is_le(2n, W.outer_sides(w, h, c)) && _) || Bool.not(D.narrow(ss, s, c, w, h, ss, v))))
      %narrow_as(ss, s, c, w, h, ss, v) : D.Yes(S.some(S.frees(S.around(c), w, h, ss, v)) || ((Nat.is_le(2n, W.outer_sides(w, h, c)) && W.beside(ss, s, c)) || Bool.not(_)))
      y
    case Con{c, Con{d, r}}:
      {==}

def all_as(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +y: D.Yes(Ti.all_settled(qs, w, h, ss, v))) -> D.Yes(D.all_settled(qs, w, h, ss, v)):
  match qs:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      +x = {Ti.settled(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v) : Bool}
      Pl.and_i(D.settled(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v), D.all_settled(r, w, h, ss, v),
        settled_as(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v, Pl.and_l(x, Ti.all_settled(r, w, h, ss, v), y)), all_as(r, w, h, ss, v, Pl.and_r(x, Ti.all_settled(r, w, h, ss, v), y)))

def open_three(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +n: D.Yes(S.node_in(tiles, v)), +wx: D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: D.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +so: D.Yes(B.some_outlet(os)), +cc: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) ->
    D.Yes(D.three_open(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.box_w(tiles), S.box_h(tiles))):
  +rs = {S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) : +List<S.Cell>}
  Pl.not_i(Po.no_three(rs, rs, S.box_w(tiles), S.box_h(tiles)), k => Po.three_from(tiles, ins, os, v, a, n, wx, wy, so, ok, ov, PF.pick(ins, M.Coal{}, cc), PF.pick(ins, M.Sand{}, cs), k))

def fits_node(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +n: D.Yes(S.node_in(tiles, v)), +wx: D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: D.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +so: D.Yes(B.some_outlet(os)), +cc: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{}))),
    +al: D.Yes(Ti.all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))) -> D.Yes(D.fits(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +o = {D.three_open(S.rims(S.cells(w, h), w, h, ss, v), w, h) : Bool}
  +t = {D.all_settled(ss, w, h, ss, v) : Bool}
  Pl.and_i(Bool.not(S.taken(ss, v)), D.two_rims(w, h, ss, v) && (t && o), Pl.not_i(S.taken(ss, v), k => S.node_free(tiles, v, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), n, k)),
    Pl.and_i(D.two_rims(w, h, ss, v), t && o, S.rims_all(tiles, ins, os, v, a, n, wx, wy, so, ok, ov, cc, cs),
      Pl.and_i(t, o, all_as(ss, w, h, ss, v, al), open_three(tiles, ins, os, v, a, n, wx, wy, ok, ov, so, cc, cs))))

def near_kept(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +s: S.Cell, y: D.Yes(b), n: D.Yes(D.near(c, s))) -> D.Yes(D.one_near(S.keep(b, c, r), s)):
  match b:
    case True{}:
      PF.or_l(D.near(c, s), D.one_near(r, s), n)
    case False{}:
      Empty.absurd(D.Yes(D.one_near(r, s)), A.false_true(y))

def near_later(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +s: S.Cell, y: D.Yes(D.one_near(r, s))) -> D.Yes(D.one_near(S.keep(b, c, r), s)):
  match b:
    case True{}:
      PF.or_r(D.near(c, s), D.one_near(r, s), y)
    case False{}:
      y

def spots_near(vs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +s: S.Cell, y: D.Yes(S.has(vs, v)), +f: D.Yes(D.fits(w, h, ss, v)), +n: D.Yes(D.near(v, s))) ->
    D.Yes(D.one_near(D.spots(vs, w, h, ss), s)):
  match vs:
    case Nil{}:
      y
    case Con{+c, +r}:
      S.either(S.same(c, v), S.has(r, v), D.Yes(D.one_near(S.keep(D.fits(w, h, ss, c), c, D.spots(r, w, h, ss)), s)), y,
        +e => near_kept(D.fits(w, h, ss, c), c, D.spots(r, w, h, ss), s, (%Equal.sym(S.Cell, c, v, S.same_eq(c, v, e)) : D.Yes(D.fits(w, h, ss, _)) f), (%Equal.sym(S.Cell, c, v, S.same_eq(c, v, e)) : D.Yes(D.near(_, s)) n)),
        e => near_later(D.fits(w, h, ss, c), c, D.spots(r, w, h, ss), s, spots_near(r, w, h, ss, v, s, e, f, n)))

# ---- Every smelter has a node that fits ----

def short(+tiles: +List<B.Tile>, +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti)) -> D.Yes(Nat.is_lt(i, List.length(&2, B.Tile, tiles))):
  %C.shift_len(tiles) : D.Yes(Nat.is_lt(i, _))
  W.get_lt(B.shift(tiles), i, ti, ei)

def sm_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: D.Yes(PF.sm(ti))) -> D.Yes(W.sm_at(C.ground(tiles, ins, os), i)):
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, C.ground(tiles, ins, os), i), Some{ti}, W.up_tile(tiles, ins, os, i, ti, ei)) : D.Yes(PF.sm_of(_))
  si

# A smelter tile works if as many work as stand.
def maker_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +hk: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: D.Yes(PF.sm(ti))) -> D.Yes(C.maker(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i)):
  W.all_makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, hk, i, short(tiles, i, ti, ei), sm_here(tiles, ins, os, i, ti, ei, si))

def spot_of(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))),
    +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +wx: D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: D.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +so: D.Yes(B.some_outlet(os)), +cc: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{}))), +s: S.Cell, b: Ne.Beam(tiles, s)) -> W.Bits(Ti.Tight(tiles, ins, os), D.one_near(D.spots(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)), s)):
  (+v, b1) = b
  (+n, b2) = b1
  (+i, y0) = b2
  +y = {y0 : D.Yes(Ne.near(v, s))}
  W.bits_map(Ti.Tight(tiles, ins, os), Ti.all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), D.one_near(D.spots(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)), s),
    Ti.settle_all(S.drawing(tiles), w, h, tiles, ins, os, grid, q, lg, hk, v, a, ok, n, ov, wx, wy, S.drawn(tiles)),
    +al => spots_near(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s, i, fits_node(tiles, ins, os, v, a, n, wx, wy, ok, ov, so, cc, cs, al), near_as(v, s, y)))

def spot_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))),
    +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +wx: D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: D.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +so: D.Yes(B.some_outlet(os)), +cc: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{}))), +s: S.Cell, at: W.Placed(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s)) -> W.Bits(Ti.Tight(tiles, ins, os), D.one_near(D.spots(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)), s)):
  (+i, h1) = at
  (+ti, h2) = h1
  (+ei, k0) = h2
  +kc = {k0 : D.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), s))}
  spot_of(w, h, tiles, ins, os, grid, q, lg, hk, a, wx, wy, ok, ov, so, cc, cs, s, Ne.beam_maker(w, h, tiles, ins, os, grid, i, ti, ei, s, kc, maker_at(w, h, tiles, ins, os, grid, hk, i, ti, ei, W.corner_sm(ti, S.base_x(tiles), S.base_y(tiles), s, kc))))

def all_near(qs: +List<S.Cell>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))),
    +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +wx: D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: D.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +so: D.Yes(B.some_outlet(os)), +cc: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{}))), +e: D.Yes(S.every(qs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)))) -> W.Bits(Ti.Tight(tiles, ins, os), D.each_near(qs, D.spots(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)))):
  match qs:
    case Nil{}:
      Inr{{==}}
    case Con{+s, +r}:
      W.bits_and(Ti.Tight(tiles, ins, os), D.one_near(D.spots(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)), s), D.each_near(r, D.spots(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles))),
        spot_at(w, h, tiles, ins, os, grid, q, lg, hk, a, wx, wy, ok, ov, so, cc, cs, s, W.corner_tile(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s, Pl.and_l(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e))),
        all_near(r, w, h, tiles, ins, os, grid, q, lg, hk, a, wx, wy, ok, ov, so, cc, cs, Pl.and_r(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e)))

law exact_left:
  for +d: B.Design
  for +q: Rate.Request
  for +k: Nat
  for +top: Nat
  for +tt: D.Yes(Nat.is_le(19n, top))
  for +areas: +List<Nat>
  for +left: +List<S.Drawing>
  for +cl: D.Clean(top, k, True{}, areas, left)
  for +lg: D.Yes(B.legal(d, q))
  for +s: D.Yes(Nat.is_le(k, S.smelters_of(d)))
  for +hk: D.Yes(Nat.is_le(S.smelters_of(d), C.makers(d)))
  for +m: D.Yes(B.has_nat(areas, PF.area(d)))
  for +z: D.Yes(Nat.is_le(PF.area(d), 39n))
  W.Bits(Ti.Tighten(d), S.listed(left, S.drawing_of(d)))

def exact_tiles(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +k: Nat, +top: Nat, +tt: D.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +left: +List<S.Drawing>, +cl: D.Clean(top, k, True{}, areas, left), +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +n: D.Yes(Nat.is_le(k, PF.smelter_count(tiles))),
    +hk: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +m: D.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: D.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 39n)), +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), f: S.Facts(tiles, ins, os)) ->
    W.Bits(Ti.Tight(tiles, ins, os), S.listed(left, S.drawing(tiles))):
  (+sm, f1) = f
  (+so, f2) = f1
  (+ok, f3) = f2
  (+ov, f4) = f3
  (c0, s0) = f4
  +cc = {c0 : D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{})))}
  +cs = {s0 : D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))}
  +wx = {S.wide_two(tiles, Pl.X{}, sm) : D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles))))}
  +wy = {S.wide_two(tiles, Pl.Y{}, sm) : D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles))))}
  W.bits_map(Ti.Tight(tiles, ins, os), D.each_near(S.drawing(tiles), D.spots(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles))), S.listed(left, S.drawing(tiles)),
    all_near(S.drawing(tiles), w, h, tiles, ins, os, grid, q, lg, hk, a, wx, wy, ok, ov, so, cc, cs, S.drawn(tiles)),
    y => S.second(D.each_near(S.drawing(tiles), D.spots(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles))), S.listed(left, S.drawing(tiles)), box_met(tiles, top, tt, areas, k, True{}, left, cl, wx, wy, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), n, m, z), y))

def exact_left(d, q, k, top, tt, areas, left, cl, lg, s, hk, m, z):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      exact_tiles(w, h, tiles, ins, os, grid, q, k, top, tt, areas, left, cl, lg, (%PF.smelters_are(tiles) : {Nat.is_le(k, _) == True{} : Bool} s), hk, m, z,
        Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), lg)),
        S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), lg)))
