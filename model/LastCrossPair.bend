import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Crossed.bend as Cr
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastCrossBeside.bend as BE
import ./LastCrossLone.bend as CO
import ./LastCrossRim.bend as CR
import ./LastCrossSite.bend as CS
import ./LastCrossSpot.bend as CG
import ./LastCrossWalk.bend as CC
import ./LastEnds.bend as En
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastPorts.bend as Q
import ./LastRim.bend as D
import ./LastShape.bend as N
import ./LastStep.bend as E
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./SharedSize.bend as SS

# A working print of the strip with a crossed inlet has the phase conveyor of that inlet and the port for the other item on one
# of the six pairs of tiles.

# ---- Where the phase conveyor outside is ----

# The block outside p is in the site.
def There(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet) -> Type:
  &c:Nat -> (&z:B.Tile -> (C.At(C.ground(tiles, ins, outs), c, z) & {C.ext_in(B.shift(tiles), p) == Some{z} : Maybe<&2, B.Tile>}))

def there_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +b: C.Stop, f: C.Fresh(tiles, ins, outs, item, b)) -> There(tiles, ins, outs, p):
  (+m, h1) = f
  (+q, h2) = h1
  (+c, h3) = h2
  (+z, h4) = h3
  (+eq, h5) = h4
  (+sq, h6) = h5
  (+ex, h7) = h6
  (+ez, h8) = h7
  (c, (z, (ez, (%Equal.sym(P.Inlet, p, q, BE.same_in(ins, item, one, n, p, ep, si, m, q, eq, sq)) : {C.ext_in(B.shift(tiles), _) == Some{z} : Maybe<&2, B.Tile>}
    ex))))

def there(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))),
    +a: C.Stop, +l: CL.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, r)) -> There(tiles, ins, outs, p):
  match r:
    case Nil{}:
      there_of(tiles, ins, outs, item, one, n, p, ep, si, a, BE.start_fed(tiles, ins, outs, w, item, one, n, p, ep, si, cr, a, C.fed_lead(C.back_leads(tiles, ins), C.low(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, l)))
    case Con{+b, +r2}:
      there(r2, tiles, ins, outs, w, item, one, n, p, ep, si, cr, b, CL.live_rest(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, r2, l))

def inside_self(n: Nat) -> M.Yes(M.inside(n, n, 1n)):
  match n:
    case 0n:
      {==}
    case 1n++m:
      inside_self(m)

def far_over(s: Game.Rot, +x: Nat, +y: Nat) -> M.Yes(C.over_link(C.far_tile(B.Phase{}, x, y, s), C.spot_out(x, y, s, C.G2{}))):
  match s:
    case Game.East{}:
      M.joined(M.inside(6n+x, 6n+x, 1n), M.inside(4n+y, 4n+y, 1n), inside_self(6n+x), inside_self(4n+y))
    case Game.North{}:
      M.joined(M.inside(4n+x, 4n+x, 1n), M.inside(6n+y, 6n+y, 1n), inside_self(4n+x), inside_self(6n+y))
    case Game.West{}:
      M.joined(M.inside(2n+x, 2n+x, 1n), M.inside(4n+y, 4n+y, 1n), inside_self(2n+x), inside_self(4n+y))
    case Game.South{}:
      M.joined(M.inside(4n+x, 4n+x, 1n), M.inside(2n+y, 2n+y, 1n), inside_self(4n+x), inside_self(2n+y))

# ---- The two ports on the board ----

def far_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +p: P.Inlet, +c: Nat, +z: B.Tile, +ez: C.At(C.ground(tiles, ins, outs), c, z), s: Cr.Shut(C.ground(tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p), z)) -> &c:Nat -> {C.find_at(C.ground(tiles, ins, outs), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), 0n) == Some{B.Spot{c, C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p))}} : Maybe<&2, B.Spot>}:
  (+et, no) = s
  (c, C.found_at(C.ground(tiles, ins, outs), c, C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), (%Equal.sym(B.Tile, C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)), z, et) : C.At(C.ground(tiles, ins, outs), c, _)
    ez), far_over(C.in_side(p), C.in_x(p), C.in_y(p)), C.world_apart(tiles, ins, outs, w)))

# So the search for its spot finds it.
def found_far(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), x: There(tiles, ins, outs, p)) -> &c:Nat -> {C.find_at(C.ground(tiles, ins, outs), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), 0n) == Some{B.Spot{c, C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p))}} : Maybe<&2, B.Spot>}:
  (+c, x1) = x
  (+z, x2) = x1
  (+ez, +ex) = x2
  far_at(tiles, ins, outs, w, p, c, z, ez, Cr.shut_at(tiles, ins, outs, w, n, p, ep, z, ex, cr))

# Tile j of the frame is the cell (i, k), the port's place is there, and the board has the port.
def Port(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet, +it: K.Item, +j: Nat) -> Type:
  &i:Nat -> (&k:Nat -> (G.Yes(D.at_no(G.cells_of(N.frame(t)), j, G.Cell{i, k})) & ({4n+C.in_x(p) == Nat.add(3n+N.left_of(tiles), i) : Nat} & ({4n+C.in_y(p) == Nat.add(3n+N.low_of(tiles), k) : Nat} & (G.Yes(D.edge(1n+N.wide(t), 1n+N.high(t), G.Cell{i, k}, C.in_side(p))) & M.Yes(V.rim(E.view(N.env(t, tiles, ins, outs)), j, G.tn(G.turn_of(N.frame(t)), C.in_side(p)), K.Of{it})))))))

def placed_in(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +it: K.Item, +rw: M.Yes(K.raw(it)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(it))), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(N.env(t, tiles, ins, outs), l, u, z, q), +ov: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(tiles), C.in_x(p), C.in_y(p), C.in_side(p)))) ->
    CR.Placed(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), G.js_of(q), C.in_x(p), C.in_y(p), C.in_side(p), K.Of{it}):
  CR.at_edge(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), CO.g_edges(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), l, u, z, q, st, C.in_x(p), C.in_y(p), C.in_side(p), K.Of{it}, ov, lo,
    En.in_port(it, ins, outs, 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p), rw, En.in_has(ins, n, p, W.item_of(it), ep, si), Q.one_port(tiles, ins, outs, CO.g_world(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))))

def port_js(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet, +it: K.Item, +js: +List<Nat>, x: CR.Placed(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), js, C.in_x(p), C.in_y(p), C.in_side(p), K.Of{it})) -> &j:Nat -> Port(t, tiles, ins, outs, p, it, j):
  (+j, x1) = x
  (+i, x2) = x1
  (+k, x3) = x2
  (hj, x4) = x3
  (j, (i, (k, x4)))

def port_of(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +it: K.Item, +rw: M.Yes(K.raw(it)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(it))), d: Z.Docked(N.env(t, tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p))) -> &j:Nat -> Port(t, tiles, ins, outs, p, it, j):
  (+l, d1) = d
  (+u, d2) = d1
  (+z, d3) = d2
  (+q, d4) = d3
  (+st, d5) = d4
  (+ov, d6) = d5
  (+lo, fi) = d6
  port_js(t, tiles, ins, outs, p, it, G.js_of(q), placed_in(t, tiles, ins, outs, g, it, rw, n, p, ep, si, l, u, z, q, st, ov, lo))

# The tile of the crossed inlet is an end.
def Ended(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet, +it: K.Item) -> Type:
  &j:Nat -> (Port(t, tiles, ins, outs, p, it, j) & M.Yes(V.tile(E.view(N.env(t, tiles, ins, outs)), j, K.Ends{})))

def ended_js(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet, +it: K.Item, +js: +List<Nat>, +kd: K.K, +ek: {kd == K.End{} : K.K}, +ar: R.Are(js, E.view(N.env(t, tiles, ins, outs)), kd), x: CR.Placed(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), js, C.in_x(p), C.in_y(p), C.in_side(p), K.Of{it})) -> Ended(t, tiles, ins, outs, p, it):
  (+j, x1) = x
  (+i, x2) = x1
  (+k, x3) = x2
  (+hj, x4) = x3
  (j, ((i, (k, x4)), R.asks(E.view(N.env(t, tiles, ins, outs)), j, kd, K.Ends{}, R.are_at(js, E.view(N.env(t, tiles, ins, outs)), kd, j, ar, hj), (%Equal.sym(K.K, kd, K.End{}, ek) : M.Yes(K.ask(K.Ends{}, _))
    {==}))))

def ended_go(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +it: K.Item, +rw: M.Yes(K.raw(it)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(it))), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +c: Nat, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(N.env(t, tiles, ins, outs), l, u, z, q), +ov: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(tiles), C.in_x(p), C.in_y(p), C.in_side(p))), +fi: {C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>},
    +ff: {C.find_at(C.ground(tiles, ins, outs), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), 0n) == Some{B.Spot{c, C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p))}} : Maybe<&2, B.Spot>}) -> Ended(t, tiles, ins, outs, p, it):
  ended_js(t, tiles, ins, outs, p, it, G.js_of(q), E.kind(N.env(t, tiles, ins, outs), u, l), CR.crossed_end(u, l, C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p), c, N.env(t, tiles, ins, outs), (%fi : M.Yes(C.crossed_at(_, C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))
    cr), ov, ff), E.are_of(N.env(t, tiles, ins, outs), CO.g_facts(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), l, u, z, q, st), placed_in(t, tiles, ins, outs, g, it, rw, n, p, ep, si, l, u, z, q, st, ov, lo))

# ---- Spots outside that meet ----


def ended(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +it: K.Item, +rw: M.Yes(K.raw(it)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(it))), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), f: &c:Nat -> {C.find_at(C.ground(tiles, ins, outs), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), 0n) == Some{B.Spot{c, C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p))}} : Maybe<&2, B.Spot>}, d: Z.Docked(N.env(t, tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p))) -> Ended(t, tiles, ins, outs, p, it):
  (+c, ff) = f
  (+l, d1) = d
  (+u, d2) = d1
  (+z, d3) = d2
  (+q, d4) = d3
  (+st, d5) = d4
  (+ov, d6) = d5
  (+lo, fi) = d6
  ended_go(t, tiles, ins, outs, g, it, rw, n, p, ep, si, cr, c, l, u, z, q, st, ov, lo, fi, ff)

def Met(+p: P.Inlet, +q: P.Inlet, +g: C.Gap, +lx: Nat, +ly: Nat, +i: Nat, +j: Nat, +i2: Nat, +j2: Nat) -> Type:
  &o:Maybe<&2, Game.Rot> -> M.Yes(CG.meets(o, C.in_side(p), i, j, g, C.in_side(q), i2, j2))

def met_at(+o: Maybe<&2, Game.Rot>, +p: P.Inlet, +q: P.Inlet, +g: C.Gap, +lx: Nat, +ly: Nat, +i: Nat, +j: Nat, +i2: Nat, +j2: Nat, +ex: {4n+C.in_x(p) == Nat.add(3n+lx, i) : Nat}, +ey: {4n+C.in_y(p) == Nat.add(3n+ly, j) : Nat}, +fx: {4n+C.in_x(q) == Nat.add(3n+lx, i2) : Nat}, +fy: {4n+C.in_y(q) == Nat.add(3n+ly, j2) : Nat},
    +e: {Game.Link{Nat.add(CG.bx(CG.ax(C.in_side(p), C.G2{}), o), C.in_x(p)), Nat.add(CG.by(CG.ay(C.in_side(p), C.G2{}), o), C.in_y(p))} == Game.Link{Nat.add(CG.ax(C.in_side(q), g), C.in_x(q)), Nat.add(CG.ay(C.in_side(q), g), C.in_y(q))} : Game.Link}) -> Met(p, q, g, lx, ly, i, j, i2, j2):
  +a = {CG.bx(CG.ax(C.in_side(p), C.G2{}), o) : Nat}
  +b = {CG.by(CG.ay(C.in_side(p), C.G2{}), o) : Nat}
  +c = {CG.ax(C.in_side(q), g) : Nat}
  +d = {CG.ay(C.in_side(q), g) : Nat}
  +la = {Game.Link{Nat.add(a, C.in_x(p)), Nat.add(b, C.in_y(p))} : Game.Link}
  +lb = {Game.Link{Nat.add(c, C.in_x(q)), Nat.add(d, C.in_y(q))} : Game.Link}
  (o, M.joined(Nat.is_eq(Nat.add(a, i), Nat.add(c, i2)), Nat.is_eq(Nat.add(b, j), Nat.add(d, j2)),
    A.is_eq_of_eq(Nat.add(a, i), Nat.add(c, i2), CG.cells_eq(a, c, C.in_x(p), C.in_x(q), lx, i, i2, Equal.cong(Game.Link, Nat, CG.link_x, la, lb, e), D.down(C.in_x(p), Nat.add(lx, i), ex), D.down(C.in_x(q), Nat.add(lx, i2), fx))),
    A.is_eq_of_eq(Nat.add(b, j), Nat.add(d, j2), CG.cells_eq(b, d, C.in_y(p), C.in_y(q), ly, j, j2, Equal.cong(Game.Link, Nat, CG.link_y, la, lb, e), D.down(C.in_y(p), Nat.add(ly, j), ey), D.down(C.in_y(q), Nat.add(ly, j2), fy)))))

def met(+p: P.Inlet, +q: P.Inlet, +g: C.Gap, +lx: Nat, +ly: Nat, +i: Nat, +j: Nat, +i2: Nat, +j2: Nat, +ex: {4n+C.in_x(p) == Nat.add(3n+lx, i) : Nat}, +ey: {4n+C.in_y(p) == Nat.add(3n+ly, j) : Nat}, +fx: {4n+C.in_x(q) == Nat.add(3n+lx, i2) : Nat}, +fy: {4n+C.in_y(q) == Nat.add(3n+ly, j2) : Nat}, c: BE.Close(p, C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), g))) -> Met(p, q, g, lx, ly, i, j, i2, j2):
  match c:
    case Inl{e}:
      +lb = {Game.Link{Nat.add(CG.ax(C.in_side(q), g), C.in_x(q)), Nat.add(CG.ay(C.in_side(q), g), C.in_y(q))} : Game.Link}
      +la = {Game.Link{Nat.add(CG.ax(C.in_side(p), C.G2{}), C.in_x(p)), Nat.add(CG.ay(C.in_side(p), C.G2{}), C.in_y(p))} : Game.Link}
      met_at(None{}, p, q, g, lx, ly, i, j, i2, j2, ex, ey, fx, fy, Equal.trans(Game.Link, la, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), lb, Equal.sym(Game.Link, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), la, CG.spot_is(C.in_side(p), C.G2{}, C.in_x(p), C.in_y(p))), Equal.trans(Game.Link, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), g), lb, e, CG.spot_is(C.in_side(q), g, C.in_x(q), C.in_y(q)))))
    case Inr{(+o, e)}:
      +lb = {Game.Link{Nat.add(CG.ax(C.in_side(q), g), C.in_x(q)), Nat.add(CG.ay(C.in_side(q), g), C.in_y(q))} : Game.Link}
      +la = {Game.Link{Nat.add(CG.bx(CG.ax(C.in_side(p), C.G2{}), Some{o}), C.in_x(p)), Nat.add(CG.by(CG.ay(C.in_side(p), C.G2{}), Some{o}), C.in_y(p))} : Game.Link}
      +st = {C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), o) : Game.Link}
      met_at(Some{o}, p, q, g, lx, ly, i, j, i2, j2, ex, ey, fx, fy, Equal.trans(Game.Link, la, st, lb, Equal.sym(Game.Link, st, la, CG.step_is(C.in_side(p), o, C.in_x(p), C.in_y(p))), Equal.trans(Game.Link, st, C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), g), lb, e, CG.spot_is(C.in_side(q), g, C.in_x(q), C.in_y(q)))))

# ---- One of six pairs ----

def OnPair(+t: N.Ten, +vs: +List<V.View>, +it: K.Item) -> Type:
  &k:CG.Six -> M.Both(M.Yes(CG.fits(k, t)), M.Both(M.Yes(V.tile(vs, CG.first(k), K.Ends{})), M.Yes(V.rim(vs, CG.other(k), CG.side(k), K.Of{it}))))

def two_items(c: K.Item, a: K.Item, b: K.Item, +ne: {K.item(a, b) == False{} : Bool}, +h: M.Yes(K.item(a, c)), +l: M.Yes(K.item(b, c))) -> Empty:
  match c a b:
    case K.Coal{} K.Coal{} K.Coal{}:
      M.clash(Equal.sym(Bool, True{}, False{}, ne))
    case K.Coal{} K.Coal{} K.Sand{}:
      M.clash(l)
    case K.Coal{} K.Coal{} K.Sil{}:
      M.clash(l)
    case K.Coal{} K.Sand{} K.Coal{}:
      M.clash(h)
    case K.Coal{} K.Sand{} K.Sand{}:
      M.clash(h)
    case K.Coal{} K.Sand{} K.Sil{}:
      M.clash(h)
    case K.Coal{} K.Sil{} K.Coal{}:
      M.clash(h)
    case K.Coal{} K.Sil{} K.Sand{}:
      M.clash(h)
    case K.Coal{} K.Sil{} K.Sil{}:
      M.clash(h)
    case K.Sand{} K.Coal{} K.Coal{}:
      M.clash(h)
    case K.Sand{} K.Coal{} K.Sand{}:
      M.clash(h)
    case K.Sand{} K.Coal{} K.Sil{}:
      M.clash(h)
    case K.Sand{} K.Sand{} K.Coal{}:
      M.clash(l)
    case K.Sand{} K.Sand{} K.Sand{}:
      M.clash(Equal.sym(Bool, True{}, False{}, ne))
    case K.Sand{} K.Sand{} K.Sil{}:
      M.clash(l)
    case K.Sand{} K.Sil{} K.Coal{}:
      M.clash(h)
    case K.Sand{} K.Sil{} K.Sand{}:
      M.clash(h)
    case K.Sand{} K.Sil{} K.Sil{}:
      M.clash(h)
    case K.Sil{} K.Coal{} K.Coal{}:
      M.clash(h)
    case K.Sil{} K.Coal{} K.Sand{}:
      M.clash(h)
    case K.Sil{} K.Coal{} K.Sil{}:
      M.clash(h)
    case K.Sil{} K.Sand{} K.Coal{}:
      M.clash(h)
    case K.Sil{} K.Sand{} K.Sand{}:
      M.clash(h)
    case K.Sil{} K.Sand{} K.Sil{}:
      M.clash(h)
    case K.Sil{} K.Sil{} K.Coal{}:
      M.clash(l)
    case K.Sil{} K.Sil{} K.Sand{}:
      M.clash(l)
    case K.Sil{} K.Sil{} K.Sil{}:
      M.clash(Equal.sym(Bool, True{}, False{}, ne))

def two_ports(q: K.Port, +a: K.Item, +b: K.Item, +ne: {K.item(a, b) == False{} : Bool}, +h: M.Yes(K.ask_port(K.Of{a}, q)), +l: M.Yes(K.ask_port(K.Of{b}, q))) -> Empty:
  match q:
    case K.In{+c}:
      two_items(c, a, b, ne, h, l)
    case K.Way{}:
      M.clash(h)
    case K.Shut{}:
      M.clash(h)

# One port isn't for two items.
def two_rims(vs: +List<V.View>, j: Nat, +x: Game.Rot, +a: K.Item, +b: K.Item, +ne: {K.item(a, b) == False{} : Bool}, +h: M.Yes(V.rim(vs, j, x, K.Of{a})), +l: M.Yes(V.rim(vs, j, x, K.Of{b}))) -> Empty:
  match vs j:
    case Nil{} j:
      M.clash(h)
    case Con{+u, +r} 0n:
      two_ports(V.port_in(u, x), a, b, ne, h, l)
    case Con{+u, +r} 1n++m:
      two_rims(r, m, x, a, b, ne, h, l)

def one_js(j: Nat, n: Nat, +h: M.Yes(CG.one_no([j], n))) -> {j == n : Nat}:
  A.eq_of_is_eq(j, n, h)

def is_there(+k: CG.Six, +t: N.Ten, +vs: +List<V.View>, +it: K.Item, +j: Nat, +j2: Nat, +s: Game.Rot, +r: Game.Rot, +en: M.Yes(V.tile(vs, j, K.Ends{})), +ri: M.Yes(V.rim(vs, j2, r, K.Of{it})), +h: M.Yes(CG.is_pair(k, t, [j], [j2], s, r))) -> OnPair(t, vs, it):
  +a = CG.fits(k, t)
  +b = CG.one_no([j], CG.first(k))
  +c = CG.one_no([j2], CG.other(k))
  +d = P.same_rot(s, CG.side(k))
  +e = P.same_rot(r, CG.side(k))
  +h1 = {M.right(a, b && (c && (d && e)), h) : M.Yes(b && (c && (d && e)))}
  +h2 = {M.right(b, c && (d && e), h1) : M.Yes(c && (d && e))}
  (k, (M.left(a, b && (c && (d && e)), h), ((%A.eq_of_is_eq(j, CG.first(k), M.left(b, c && (d && e), h1)) : M.Yes(V.tile(vs, _, K.Ends{}))
    en), (%A.eq_of_is_eq(j2, CG.other(k), M.left(c, d && e, h2)) : M.Yes(V.rim(vs, _, CG.side(k), K.Of{it}))
      (%SS.rot_eq(r, CG.side(k), M.right(d, e, M.right(c, d && e, h2))) : M.Yes(V.rim(vs, j2, _, K.Of{it}))
        ri)))))

def same_no(+vs: +List<V.View>, +a: K.Item, +b: K.Item, +ne: {K.item(a, b) == False{} : Bool}, +j: Nat, +j2: Nat, +s0: Game.Rot, +r0: Game.Rot, +tu: G.Turn, +h: M.Yes(V.rim(vs, j, G.tn(tu, s0), K.Of{a})), +l: M.Yes(V.rim(vs, j2, G.tn(tu, r0), K.Of{b})), +y: M.Yes(CG.one_both([j], [j2]) && P.same_rot(s0, r0))) -> Empty:
  +c = CG.one_both([j], [j2])
  +d = P.same_rot(s0, r0)
  two_rims(vs, j, G.tn(tu, s0), a, b, ne, h, (%A.eq_of_is_eq(j2, j, M.left(c, d, y)) : M.Yes(V.rim(vs, _, G.tn(tu, s0), K.Of{b}))
    (%Equal.sym(Game.Rot, s0, r0, SS.rot_eq(s0, r0, M.right(c, d, y))) : M.Yes(V.rim(vs, j2, G.tn(tu, _), K.Of{b}))
      l)))

def pair_six(+t: N.Ten, +vs: +List<V.View>, +it: K.Item, +j: Nat, +j2: Nat, +s: Game.Rot, +r: Game.Rot, +en: M.Yes(V.tile(vs, j, K.Ends{})), +ri: M.Yes(V.rim(vs, j2, r, K.Of{it})), x: CG.Six_at(t, [j], [j2], s, r)) -> OnPair(t, vs, it):
  (+k, h) = x
  is_there(k, t, vs, it, j, j2, s, r, en, ri, h)

def pair_met(+t: N.Ten, +vs: +List<V.View>, +i1: K.Item, +i2: K.Item, +ne: {K.item(i1, i2) == False{} : Bool}, +g: C.Gap, +p: P.Inlet, +q: P.Inlet, +lx: Nat, +ly: Nat, +j: Nat, +i: Nat, +k: Nat, +j2: Nat, +u: Nat, +l: Nat, +a1: G.Yes(D.at_no(G.cells_of(N.frame(t)), j, G.Cell{i, k})), +a2: G.Yes(D.at_no(G.cells_of(N.frame(t)), j2, G.Cell{u, l})),
    +e1: G.Yes(D.edge(1n+N.wide(t), 1n+N.high(t), G.Cell{i, k}, C.in_side(p))), +e2: G.Yes(D.edge(1n+N.wide(t), 1n+N.high(t), G.Cell{u, l}, C.in_side(q))), +r1: M.Yes(V.rim(vs, j, G.tn(G.turn_of(N.frame(t)), C.in_side(p)), K.Of{i1})), +r2: M.Yes(V.rim(vs, j2, G.tn(G.turn_of(N.frame(t)), C.in_side(q)), K.Of{i2})), +en: M.Yes(V.tile(vs, j, K.Ends{})), x: Met(p, q, g, lx, ly, i, k, u, l)) -> OnPair(t, vs, i2):
  (+o, y) = x
  +tu = {G.turn_of(N.frame(t)) : G.Turn}
  C.or_do(CG.one_both([j], [j2]) && P.same_rot(C.in_side(p), C.in_side(q)), CG.is_six(t, [j], [j2], G.tn(tu, C.in_side(p)), G.tn(tu, C.in_side(q))), OnPair(t, vs, i2),
    CG.meet_said(t, i, k, [j], C.in_side(p), u, l, [j2], C.in_side(q), g, o, CG.in_list(G.cells_of(N.frame(t)), 0n, j, G.Cell{i, k}, a1), CG.in_list(G.cells_of(N.frame(t)), 0n, j2, G.Cell{u, l}, a2), e1, e2, y),
    +z => Empty.absurd(OnPair(t, vs, i2), same_no(vs, i1, i2, ne, j, j2, C.in_side(p), C.in_side(q), tu, r1, r2, z)),
    +z => pair_six(t, vs, i2, j, j2, G.tn(tu, C.in_side(p)), G.tn(tu, C.in_side(q)), en, r2, CG.six_of(t, [j], [j2], G.tn(tu, C.in_side(p)), G.tn(tu, C.in_side(q)), z)))

def pair_ports(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i1: K.Item, +i2: K.Item, +ne: {K.item(i1, i2) == False{} : Bool}, +g: C.Gap, +p: P.Inlet, +q: P.Inlet, c: BE.Close(p, C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), g)), x: Ended(t, tiles, ins, outs, p, i1), y: &j:Nat -> Port(t, tiles, ins, outs, q, i2, j)) -> OnPair(t, E.view(N.env(t, tiles, ins, outs)), i2):
  (+j, x1) = x
  (x2, +en) = x1
  (+i, x3) = x2
  (+k, x4) = x3
  (+a1, x5) = x4
  (+ex, x6) = x5
  (+ey, x7) = x6
  (+e1, r1) = x7
  (+j2, y1) = y
  (+u, y2) = y1
  (+l, y3) = y2
  (+a2, y4) = y3
  (+fx, y5) = y4
  (+fy, y6) = y5
  (+e2, r2) = y6
  pair_met(t, E.view(N.env(t, tiles, ins, outs)), i1, i2, ne, g, p, q, N.left_of(tiles), N.low_of(tiles), j, i, k, j2, u, l, a1, a2, e1, e2, r1, r2, en, met(p, q, g, N.left_of(tiles), N.low_of(tiles), i, k, u, l, ex, ey, fx, fy, c))

def raw_of(i: K.Item, +h: M.Yes(K.raw(i))) -> M.Yes(H.raw(W.item_of(i))):
  match i:
    case K.Coal{}:
      {==}
    case K.Sand{}:
      {==}
    case K.Sil{}:
      h

def other_of(a: K.Item, b: K.Item, +ne: {K.item(a, b) == False{} : Bool}) -> {M.same_item(W.item_of(b), W.item_of(a)) == False{} : Bool}:
  match a b:
    case K.Coal{} K.Coal{}:
      ne
    case K.Coal{} K.Sand{}:
      {==}
    case K.Coal{} K.Sil{}:
      {==}
    case K.Sand{} K.Coal{}:
      {==}
    case K.Sand{} K.Sand{}:
      ne
    case K.Sand{} K.Sil{}:
      {==}
    case K.Sil{} K.Coal{}:
      {==}
    case K.Sil{} K.Sand{}:
      {==}
    case K.Sil{} K.Sil{}:
      ne

# The item of q, another one than that of p.
def item_q(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +i1: K.Item, +i2: K.Item, +ra: M.Yes(K.raw(i1)), +rb: M.Yes(K.raw(i2)), +ne: {K.item(i1, i2) == False{} : Bool}, +m: Nat, +q: P.Inlet, +eq: C.InAt(ins, m, q), +no: {M.same_item(C.in_item(q), W.item_of(i1)) == False{} : Bool}) -> M.Yes(M.same_item(C.in_item(q), W.item_of(i2))):
  CC.third(i1, C.in_item(q), W.item_of(i2), CC.raw_at(ins, tiles, B.bounds(tiles), m, q, eq, C.world_ins(tiles, ins, outs, CO.g_world(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g))), raw_of(i2, rb), ra, no, other_of(i1, i2, ne))

def pair_by(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +i1: K.Item, +i2: K.Item, +ra: M.Yes(K.raw(i1)), +rb: M.Yes(K.raw(i2)), +ne: {K.item(i1, i2) == False{} : Bool}, +n: Nat, +p: P.Inlet, b: BE.Beside(ins, W.item_of(i1), p), x: Ended(t, tiles, ins, outs, p, i1)) -> OnPair(t, E.view(N.env(t, tiles, ins, outs)), i2):
  (+m, b1) = b
  (+q, b2) = b1
  (+eq, b3) = b2
  (+no, b4) = b3
  (+gp, c) = b4
  pair_ports(t, tiles, ins, outs, i1, i2, ne, gp, p, q, c, x, port_of(t, tiles, ins, outs, g, i2, rb, m, q, eq, item_q(t, tiles, ins, outs, g, i1, i2, ra, rb, ne, m, q, eq, no), CS.dock_in(N.env(t, tiles, ins, outs), CO.g_laid(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), m, q, eq)))

# The law: a smelter gets the item of the crossed inlet p, so the board has one of the six pairs.
def pair(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +i1: K.Item, +i2: K.Item, +ra: M.Yes(K.raw(i1)), +rb: M.Yes(K.raw(i2)), +ne: {K.item(i1, i2) == False{} : Bool}, +one: {B.inlets_of(ins, W.item_of(i1)) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(i1))), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))),
    +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +r: +List<C.Stop>, +l: CL.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), W.item_of(i1), a, r)) -> OnPair(t, E.view(N.env(t, tiles, ins, outs)), i2):
  +wo = {CO.g_world(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g) : C.World(tiles, ins, outs)}
  pair_by(t, tiles, ins, outs, g, i1, i2, ra, rb, ne, n, p, BE.beside(tiles, ins, outs, wo, W.item_of(i1), one, n, p, ep, si, cr, a, u, eu, r, l),
    ended(t, tiles, ins, outs, g, i1, ra, n, p, ep, si, cr, found_far(tiles, ins, outs, wo, n, p, ep, cr, there(r, tiles, ins, outs, wo, W.item_of(i1), one, n, p, ep, si, cr, a, l)), CS.dock_in(N.env(t, tiles, ins, outs), CO.g_laid(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), n, p, ep)))
