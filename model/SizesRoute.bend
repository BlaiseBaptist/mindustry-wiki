import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fw
import ./Game.bend as Game
import ./Handover.bend as H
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
import ./SizesLink.bend as Lk
import ./SizesPass.bend as Pa
import ./SizesRole.bend as R
import ./SizesSide.bend as Sd
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesFar.bend as Fa
import ./SizesTrip.bend as Tr
import ./SizesWay.bend as W

# A list of blocks that an item goes through, some of them bridges outside the print, is a way on the board.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Over an outside bridge ----

def fix_ln(+x: Nat, +y: Nat, +d: Game.Rot, +a: Nat, +b: Nat, +a2: Nat, +b2: Nat, +ea: {a == a2 : Nat}, +eb: {b == b2 : Nat}, h: Li.Lined(x, y, a, b, d)) -> Li.Lined(x, y, a2, b2, d):
  %ea : Li.Lined(x, y, _, b2, d)
  %eb : Li.Lined(x, y, a, _, d)
  h

def at_cell(+tiles: +List<B.Tile>, +t: B.Tile, +c: S.Cell, +x: Hp.Rep(tiles, t, c)) -> Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)):
  Tr.one_of(Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), Yes((PF.sm(t) && S.has(S.drawing(tiles), c)) || (Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)))), x)

def over_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +i: Nat, +x: B.Tile, +ex: Fw.TileAt(B.shift(tiles), i, x), +lx: Pa.Loose(tiles, x), +c: S.Cell, +xc: Hp.Rep(tiles, x, c), +p: P.Inlet, +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +lu: Pa.Loose(tiles, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), +hx: {Lk.at_x(u) == 4n+C.in_x(p) : Nat}, +hy: {Lk.at_y(u) == 4n+C.in_y(p) : Nat}, +k: Nat, +d: Game.Rot, +r: {R.role_of(x, PF.ground(tiles, ins, os)) == K.Link{d} : K.Role}, +su: Yes(K.spans(R.role_of(u, PF.ground(tiles, ins, os)))),
    +inn: Yes(Li.inner(Lk.at_x(x), Lk.at_y(x), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))), +ln: Li.Lined(Lk.at_x(x), Lk.at_y(x), Li.link_x(B.ahead(4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p), 2n)), Li.link_y(B.ahead(4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p), 2n)), d),
    dc: Yes(Nat.is_eq(Lk.at_x(x), 4n+C.in_x(p)) && Nat.is_eq(Lk.at_y(x), 4n+C.in_y(p))) | Yes(Bool.not(Nat.is_eq(Lk.at_x(x), 4n+C.in_x(p)) && Nat.is_eq(Lk.at_y(x), 4n+C.in_y(p))))) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  match dc:
    case Inl{+z}:
      Pa.way_here(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b, Fa.one_place(x, u, S.base_x(tiles), S.base_y(tiles), c, b, at_cell(tiles, x, c, xc), at_cell(tiles, u, b, y),
        Equal.trans(Nat, Lk.at_x(x), 4n+C.in_x(p), Lk.at_x(u), PF.same_nat(Lk.at_x(x), 4n+C.in_x(p), Pl.and_l(Nat.is_eq(Lk.at_x(x), 4n+C.in_x(p)), Nat.is_eq(Lk.at_y(x), 4n+C.in_y(p)), z)), Equal.sym(Nat, Lk.at_x(u), 4n+C.in_x(p), hx)),
        Equal.trans(Nat, Lk.at_y(x), 4n+C.in_y(p), Lk.at_y(u), PF.same_nat(Lk.at_y(x), 4n+C.in_y(p), Pl.and_r(Nat.is_eq(Lk.at_x(x), 4n+C.in_x(p)), Nat.is_eq(Lk.at_y(x), 4n+C.in_y(p)), z)), Equal.sym(Nat, Lk.at_y(u), 4n+C.in_y(p), hy))))
    case Inr{+n}:
      Lk.glide(tiles, ins, os, nd, ok, raw, i, x, ex, lx, c, at_cell(tiles, x, c, xc), j, u, f, lu, b, at_cell(tiles, u, b, y), d, r, su,
        fix_ln(Lk.at_x(x), Lk.at_y(x), d, 4n+C.in_x(p), 4n+C.in_y(p), Lk.at_x(u), Lk.at_y(u), Equal.sym(Nat, Lk.at_x(u), 4n+C.in_x(p), hx), Equal.sym(Nat, Lk.at_y(u), 4n+C.in_y(p), hy),
          Li.before(Lk.at_x(x), Lk.at_y(x), C.in_x(p), C.in_y(p), d, C.in_side(p), inn, n, ln)))

def inn_of(+b: B.Bounds, +x: Nat, +y: Nat, +u: Nat, +v: Nat, +s: Game.Rot, +o: Yes(B.looks_out(b, u, v, s)), h: Fw.Homes(b, x, y)) -> Yes(Li.inner(x, y, 4n+u, 4n+v, s)):
  (+p, h1) = h
  (+q, h2) = h1
  (+ex, h3) = h2
  (+ey, i) = h3
  %Equal.sym(Nat, x, 4n+p, ex) : Yes(Li.inner(_, y, 4n+u, 4n+v, s))
  %Equal.sym(Nat, y, 4n+q, ey) : Yes(Li.inner(4n+p, _, 4n+u, 4n+v, s))
  Lk.inner_of(b, p, q, u, v, s, i, o)

def over_seat(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +i: Nat, +x: B.Tile, +ex: Fw.TileAt(B.shift(tiles), i, x), +c: S.Cell, +xc: Hp.Rep(tiles, x, c), +p: P.Inlet, +b0: B.Block, +j: Nat, +u: B.Tile, +b: S.Cell, +y: Hp.Rep(tiles, u, b), +su: Yes(C.is_span(B.block_of(u))), +k: Nat, +ek: Fw.TileAt(PF.ground(tiles, ins, os), k, C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), +d: Game.Rot, +e: {B.link_way(PF.ground(tiles, ins, os), x) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}, +h: Fa.Seat(tiles, p, j, u)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  +sx = {Fw.way_span(PF.ground(tiles, ins, os), x, k, d, e) : Yes(C.is_span(B.block_of(x)))}
  over_go(tiles, ins, os, nd, ok, raw, i, x, ex, Tr.other_loose(tiles, x, sx), c, xc, p, j, u, Fa.seat_in(tiles, p, j, u, h), Tr.other_loose(tiles, u, su), b, y, Fa.seat_x(tiles, p, j, u, h), Fa.seat_y(tiles, p, j, u, h), k, d, R.link_role(x, PF.ground(tiles, ins, os), k, d, sx, e), R.spans_role(u, PF.ground(tiles, ins, os), su),
    inn_of(B.bounds(tiles), Lk.at_x(x), Lk.at_y(x), C.in_x(p), C.in_y(p), C.in_side(p), Fa.seat_out(tiles, p, j, u, h), Fw.home(tiles, i, x, ex, Lk.at_x(x), Lk.at_y(x), Fa.covers_own(x))),
    fix_ln(Lk.at_x(x), Lk.at_y(x), d, Lk.at_x(C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), Lk.at_y(C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), Li.link_x(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{})), Li.link_y(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{})),
      Fa.out_x(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), b0, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}), Fa.out_y(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), b0, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}),
      Tr.one_of(Li.Lined(Lk.at_x(x), Lk.at_y(x), Lk.at_x(C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), Lk.at_y(C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), d), Yes(B.points_at(Lk.to_of(x), Lk.at_x(C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), Lk.at_y(C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))))), Lk.linked(PF.ground(tiles, ins, os), x, k, C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p)), d, ek, e))),
    Pl.decide(Nat.is_eq(Lk.at_x(x), 4n+C.in_x(p)) && Nat.is_eq(Lk.at_y(x), 4n+C.in_y(p))))

def over_1(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +al: C.All(tiles, ins, os), +raw: Bool, +i: Nat, +x: B.Tile, +ex: Fw.TileAt(B.shift(tiles), i, x), +c: S.Cell, +xc: Hp.Rep(tiles, x, c), +p: P.Inlet, +n: Nat, +ep: C.InAt(ins, n, p), +b0: B.Block, +j: Nat, +u: B.Tile, +f: Fw.TileAt(PF.ground(tiles, ins, os), j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), +k: Nat, +ek: Fw.TileAt(PF.ground(tiles, ins, os), k, C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), +d: Game.Rot, +e: {B.link_way(PF.ground(tiles, ins, os), x) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}, +d2: Game.Rot, +e2: {B.link_way(PF.ground(tiles, ins, os), C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))) == Some{B.Way{j, d2}} : Maybe<&2, B.Way>}) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  over_seat(tiles, ins, os, nd, ok, raw, i, x, ex, c, xc, p, b0, j, u, b, y, (%f : Yes(C.span_at(_)) C.link_target(PF.ground(tiles, ins, os), C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p)), j, d2, e2)), k, ek, d, e, Fa.seat_of(tiles, ins, os, nd, ok, al, p, n, ep, b0, j, u, f, (d2, e2)))

def over_2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +al: C.All(tiles, ins, os), +raw: Bool, +i: Nat, +x: B.Tile, +ex: Fw.TileAt(B.shift(tiles), i, x), +c: S.Cell, +xc: Hp.Rep(tiles, x, c), +p: P.Inlet, +n: Nat, +ep: C.InAt(ins, n, p), +b0: B.Block, +j: Nat, +u: B.Tile, +f: Fw.TileAt(PF.ground(tiles, ins, os), j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), +k: Nat, +ek: Fw.TileAt(PF.ground(tiles, ins, os), k, C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), +d: Game.Rot, +e: {B.link_way(PF.ground(tiles, ins, os), x) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}, w: Tr.Sent(C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p)), PF.ground(tiles, ins, os), j)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  (+d2, e2) = w
  over_1(tiles, ins, os, nd, ok, al, raw, i, x, ex, c, xc, p, n, ep, b0, j, u, f, b, y, k, ek, d, e, d2, e2)

# Own bridge x links to the outside bridge at k, which hands to u.
def over(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +al: C.All(tiles, ins, os), +raw: Bool, +i: Nat, +x: B.Tile, +ex: Fw.TileAt(B.shift(tiles), i, x), +c: S.Cell, +xc: Hp.Rep(tiles, x, c), +p: P.Inlet, +n: Nat, +ep: C.InAt(ins, n, p), +b0: B.Block, +j: Nat, +u: B.Tile, +f: Fw.TileAt(PF.ground(tiles, ins, os), j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), +k: Nat, +ek: Fw.TileAt(PF.ground(tiles, ins, os), k, C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p))), h: Tr.Sent(x, PF.ground(tiles, ins, os), k), w: Tr.Sent(C.far_tile(b0, C.in_x(p), C.in_y(p), C.in_side(p)), PF.ground(tiles, ins, os), j)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  (+d, e) = h
  over_2(tiles, ins, os, nd, ok, al, raw, i, x, ex, c, xc, p, n, ep, b0, j, u, f, b, y, k, ek, d, e, w)
