import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastEnds.bend as EN
import ./LastFits.bend as Fi
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastRim.bend as D
import ./LastShape.bend as N
import ./LastStep.bend as E
import ./LastStripTrail.bend as Q
import ./LastView.bend as W
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P

# The second half of LastFits: every block and every port of a shaped print, and the view as a whole.

# ---- Any block ----

def kind_has(b: B.Block, +v: E.Env, +ks: +List<K.K>, +i: Nat, +j: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Z.Laid(v), +pl: M.Yes(K.sub(Fi.plain(), ks)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), Fi.here(G.Cell{i, j}), w, h)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +c: M.Yes(M.inside(Nat.add(3n+E.left(v), i), x, B.size(b)) && M.inside(Nat.add(3n+E.low(v), j), y, B.size(b)))) -> M.Yes(K.has(ks, W.kind(B.Tile{b, x, y, r, it, to, ls}, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match b:
    case B.Smelter{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})
    case B.Node{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})
    case B.Conveyor{}:
      V.sub_has(Fi.plain(), ks, K.Belt{G.tn(G.turn_of(E.frame(v)), r)}, pl, Fi.has_belt(G.tn(G.turn_of(E.frame(v)), r)))
    case B.Titanium{}:
      V.sub_has(Fi.plain(), ks, K.Belt{G.tn(G.turn_of(E.frame(v)), r)}, pl, Fi.has_belt(G.tn(G.turn_of(E.frame(v)), r)))
    case B.Armored{}:
      V.sub_has(Fi.plain(), ks, K.Arm{G.tn(G.turn_of(E.frame(v)), r)}, pl, Fi.has_arm(G.tn(G.turn_of(E.frame(v)), r)))
    case B.Plastanium{}:
      V.sub_has(Fi.plain(), ks, W.tray_if(CL.loads_xy(B.docks_of(B.docks(E.site(v), Nil{})), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)), pl, Fi.has_tray(CL.loads_xy(B.docks_of(B.docks(E.site(v), Nil{})), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)))
    case B.Junction{}:
      V.sub_has(Fi.plain(), ks, K.Cross{}, pl, {==})
    case B.Bridge{}:
      +ex = {D.one_in(x, Nat.add(3n+E.left(v), i), M.left(M.inside(Nat.add(3n+E.left(v), i), x, 1n), M.inside(Nat.add(3n+E.low(v), j), y, 1n), c)) : {Nat.add(3n+E.left(v), i) == x : Nat}}
      +ey = {D.one_in(y, Nat.add(3n+E.low(v), j), M.right(M.inside(Nat.add(3n+E.left(v), i), x, 1n), M.inside(Nat.add(3n+E.low(v), j), y, 1n), c)) : {Nat.add(3n+E.low(v), j) == y : Nat}}
      %ex : M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{B.Bridge{}, _, y, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))
      %ey : M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{B.Bridge{}, Nat.add(3n+E.left(v), i), _, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))
      Fi.bridge_kind(to, v, ks, Fi.here(G.Cell{i, j}), w, h, bx, la, pl, al, B.Bridge{}, r, it, ls)
    case B.Phase{}:
      +ex = {D.one_in(x, Nat.add(3n+E.left(v), i), M.left(M.inside(Nat.add(3n+E.left(v), i), x, 1n), M.inside(Nat.add(3n+E.low(v), j), y, 1n), c)) : {Nat.add(3n+E.left(v), i) == x : Nat}}
      +ey = {D.one_in(y, Nat.add(3n+E.low(v), j), M.right(M.inside(Nat.add(3n+E.left(v), i), x, 1n), M.inside(Nat.add(3n+E.low(v), j), y, 1n), c)) : {Nat.add(3n+E.low(v), j) == y : Nat}}
      %ex : M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{B.Phase{}, _, y, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))
      %ey : M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{B.Phase{}, Nat.add(3n+E.left(v), i), _, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))
      Fi.bridge_kind(to, v, ks, Fi.here(G.Cell{i, j}), w, h, bx, la, pl, al, B.Phase{}, r, it, ls)
    case B.Sorter{}:
      V.sub_has(Fi.plain(), ks, K.Sort{B.same_set(it, M.Coal{}), B.same_set(it, M.Sand{}), B.same_set(it, M.Silicon{})}, pl, Fi.has_sort(B.same_set(it, M.Coal{}), B.same_set(it, M.Sand{}), B.same_set(it, M.Silicon{})))
    case B.Inverted{}:
      V.sub_has(Fi.plain(), ks, K.Sort{Bool.not(B.same_set(it, M.Coal{})), Bool.not(B.same_set(it, M.Sand{})), Bool.not(B.same_set(it, M.Silicon{}))}, pl, Fi.has_sort(Bool.not(B.same_set(it, M.Coal{})), Bool.not(B.same_set(it, M.Sand{})), Bool.not(B.same_set(it, M.Silicon{}))))
    case B.Router{}:
      V.sub_has(Fi.plain(), ks, K.Hub{}, pl, {==})
    case B.Distributor{}:
      V.sub_has(Fi.plain(), ks, K.Hub{}, pl, {==})
    case B.Overflow{}:
      V.sub_has(Fi.plain(), ks, K.Gate{}, pl, {==})
    case B.Underflow{}:
      V.sub_has(Fi.plain(), ks, K.Gate{}, pl, {==})
    case B.Unloader{}:
      V.sub_has(Fi.plain(), ks, K.Unl{H.lets(it, M.Coal{}), H.lets(it, M.Sand{}), H.lets(it, M.Silicon{})}, pl, Fi.has_unl(it))
    case B.Driver{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})
    case B.Void{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})

def cell_kind(m: Maybe<&2, B.Spot>, +v: E.Env, +ks: +List<K.K>, +i: Nat, +j: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Z.Laid(v), +pl: M.Yes(K.sub(Fi.plain(), ks)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), Fi.here(G.Cell{i, j}), w, h)),
    fo: PF.Found(E.site(v), m, Nat.add(3n+E.left(v), i), Nat.add(3n+E.low(v), j))) -> M.Yes(K.has(ks, W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match m:
    case None{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})
    case Some{B.Spot{+k, B.Tile{+b, +x, +y, +r, +it, +to, +ls}}}:
      (at, cv) = fo
      kind_has(b, v, ks, i, j, w, h, bx, la, pl, al, k, x, y, r, it, to, ls, cv)

# ---- Any port ----

def rot_eq(a: Game.Rot, b: Game.Rot, +h: M.Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.South{}:
      {==}

# A port at the side s of the cell looks out of the print.
def edge_here(+tiles: +List<B.Tile>, +lx: Nat, +ly: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(tiles) == D.box(lx, ly, w, h) : B.Bounds}, +i: Nat, +j: Nat, +s: Game.Rot, +u: Nat, +v: Nat, +d: Game.Rot, +y: M.Yes(W.port_here(Nat.add(3n+lx, i), Nat.add(3n+ly, j), s, u, v, d)), po: C.Port(B.shift(tiles), B.bounds(tiles), u, v, d)) -> M.Yes(D.edge(w, h, G.Cell{i, j}, s)):
  (k, p1) = po
  (t, p2) = p1
  (e, p3) = p2
  (o, p4) = p3
  (pt, lo) = p4
  +x = {Nat.add(3n+lx, i) : Nat}
  +z = {Nat.add(3n+ly, j) : Nat}
  +q = {Nat.is_eq(4n+u, x) && Nat.is_eq(4n+v, z) : Bool}
  +r = {M.right(P.same_rot(s, d), q, y) : M.Yes(q)}
  %Equal.sym(Game.Rot, s, d, rot_eq(s, d, M.left(P.same_rot(s, d), q, y))) : M.Yes(D.edge(w, h, G.Cell{i, j}, _))
  D.edge_of(d, w, h, lx, ly, i, j, u, v, C.nat_true(4n+u, x, M.left(Nat.is_eq(4n+u, x), Nat.is_eq(4n+v, z), r)), C.nat_true(4n+v, z, M.right(Nat.is_eq(4n+u, x), Nat.is_eq(4n+v, z), r)), (%bx : M.Yes(B.looks_out(_, u, v, d))
    lo))

def in_edge(ps: +List<P.Inlet>, +it: M.Item, +tiles: +List<B.Tile>, +lx: Nat, +ly: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(tiles) == D.box(lx, ly, w, h) : B.Bounds}, +i: Nat, +j: Nat, +s: Game.Rot, +ok: M.Yes(B.inlets_ok(ps, tiles, B.bounds(tiles))), +y: M.Yes(W.has_in(ps, it, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s))) -> M.Yes(D.edge(w, h, G.Cell{i, j}, s)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(D.edge(w, h, G.Cell{i, j}, s)), M.clash(y))
    case Con{P.Inlet{+u, +v, +d, +k, +q}, +r}:
      +ph = {W.port_here(Nat.add(3n+lx, i), Nat.add(3n+ly, j), s, u, v, d) : Bool}
      C.or_do(M.same_item(k, it) && ph, W.has_in(r, it, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s), M.Yes(D.edge(w, h, G.Cell{i, j}, s)), y,
        +z => edge_here(tiles, lx, ly, w, h, bx, i, j, s, u, v, d, M.right(M.same_item(k, it), ph, z), C.in_port(P.Inlet{u, v, d, k, q} <> r, 0n, tiles, B.bounds(tiles), P.Inlet{u, v, d, k, q}, {==}, ok)),
        +z => in_edge(r, it, tiles, lx, ly, w, h, bx, i, j, s, M.right(B.inlet_at(B.find(tiles, 0n, u, v), B.bounds(tiles), u, v, d, k, q), B.inlets_ok(r, tiles, B.bounds(tiles)), ok), z))

def out_edge(ps: +List<P.Outlet>, +tiles: +List<B.Tile>, +lx: Nat, +ly: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(tiles) == D.box(lx, ly, w, h) : B.Bounds}, +i: Nat, +j: Nat, +s: Game.Rot, +ok: M.Yes(B.outlets_ok(ps, tiles, B.bounds(tiles))), +y: M.Yes(W.has_out(ps, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s))) -> M.Yes(D.edge(w, h, G.Cell{i, j}, s)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(D.edge(w, h, G.Cell{i, j}, s)), M.clash(y))
    case Con{P.Outlet{+u, +v, +d}, +r}:
      +ph = {W.port_here(Nat.add(3n+lx, i), Nat.add(3n+ly, j), s, u, v, d) : Bool}
      C.or_do(ph, W.has_out(r, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s), M.Yes(D.edge(w, h, G.Cell{i, j}, s)), y,
        +z => edge_here(tiles, lx, ly, w, h, bx, i, j, s, u, v, d, z, C.out_port(P.Outlet{u, v, d} <> r, 0n, tiles, B.bounds(tiles), P.Outlet{u, v, d}, {==}, ok)),
        +z => out_edge(r, tiles, lx, ly, w, h, bx, i, j, s, M.right(B.outlet_at(B.find(tiles, 0n, u, v), B.bounds(tiles), u, v, d), B.outlets_ok(r, tiles, B.bounds(tiles)), ok), z))

def any_pick(a: Bool, b: Bool, c: Bool, -ps: +List<K.Port>, +h0: M.Yes(K.has_port(ps, K.Shut{})), +h1: M.Yes(K.has_port(ps, K.Way{})), +h2: M.Yes(K.has_port(ps, K.In{K.Coal{}})), +h3: M.Yes(K.has_port(ps, K.In{K.Sand{}}))) -> M.Yes(K.has_port(ps, W.port_by(a, b, c))):
  match a b c:
    case True{} b c:
      h2
    case False{} True{} c:
      h3
    case False{} False{} True{}:
      h1
    case False{} False{} False{}:
      h0

def any_has(+ps: +List<K.Port>, a: Bool, b: Bool, c: Bool, +h: M.Yes(Fi.any_port(ps))) -> M.Yes(K.has_port(ps, W.port_by(a, b, c))):
  +p0 = {K.has_port(ps, K.Shut{}) : Bool}
  +p1 = {K.has_port(ps, K.Way{}) : Bool}
  +p2 = {K.has_port(ps, K.In{K.Coal{}}) : Bool}
  +p3 = {K.has_port(ps, K.In{K.Sand{}}) : Bool}
  +r = {M.right(p0, p1 && (p2 && p3), h) : M.Yes(p1 && (p2 && p3))}
  +q = {M.right(p1, p2 && p3, r) : M.Yes(p2 && p3)}
  any_pick(a, b, c, ps, M.left(p0, p1 && (p2 && p3), h), M.left(p1, p2 && p3, r), M.left(p2, p3, q), M.right(p2, p3, q))

def shut_has(+ps: +List<K.Port>, a: Bool, b: Bool, c: Bool, -e: Bool, +no: {e == False{} : Bool}, +h: M.Yes(K.has_port(ps, K.Shut{})), fa: M.Yes(a) -> M.Yes(e), fb: M.Yes(b) -> M.Yes(e), fc: M.Yes(c) -> M.Yes(e)) -> M.Yes(K.has_port(ps, W.port_by(a, b, c))):
  match a b c:
    case True{} b c:
      Empty.absurd(M.Yes(K.has_port(ps, K.In{K.Coal{}})), Z.both(e, fa({==}), no))
    case False{} True{} c:
      Empty.absurd(M.Yes(K.has_port(ps, K.In{K.Sand{}})), Z.both(e, fb({==}), no))
    case False{} False{} True{}:
      Empty.absurd(M.Yes(K.has_port(ps, K.Way{})), Z.both(e, fc({==}), no))
    case False{} False{} False{}:
      h

def port_go(e: Bool, +ps: +List<K.Port>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +lx: Nat, +ly: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(tiles) == D.box(lx, ly, w, h) : B.Bounds}, +wo: C.World(tiles, ins, outs), +i: Nat, +j: Nat, +s: Game.Rot, +eq: {D.edge(w, h, G.Cell{i, j}, s) == e : Bool}, +sh: M.Yes(K.has_port(ps, K.Shut{})), +y: M.Yes(Bool.not(e) || Fi.any_port(ps))) ->
    M.Yes(K.has_port(ps, W.port(ins, outs, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s))):
  match e:
    case True{}:
      any_has(ps, W.has_in(ins, M.Coal{}, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s), W.has_in(ins, M.Sand{}, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s), W.has_out(outs, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s), y)
    case False{}:
      shut_has(ps, W.has_in(ins, M.Coal{}, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s), W.has_in(ins, M.Sand{}, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s), W.has_out(outs, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s), D.edge(w, h, G.Cell{i, j}, s), eq, sh, a => in_edge(ins, M.Coal{}, tiles, lx, ly, w, h, bx, i, j, s, C.world_ins(tiles, ins, outs, wo), a),
        a => in_edge(ins, M.Sand{}, tiles, lx, ly, w, h, bx, i, j, s, C.world_ins(tiles, ins, outs, wo), a), a => out_edge(outs, tiles, lx, ly, w, h, bx, i, j, s, C.world_outs(tiles, ins, outs, wo), a))

def port_has(+ps: +List<K.Port>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +lx: Nat, +ly: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(tiles) == D.box(lx, ly, w, h) : B.Bounds}, +wo: C.World(tiles, ins, outs), +i: Nat, +j: Nat, +s: Game.Rot, +y: M.Yes(Fi.port_fine(ps, w, h, G.Cell{i, j}, s))) ->
    M.Yes(K.has_port(ps, W.port(ins, outs, Nat.add(3n+lx, i), Nat.add(3n+ly, j), s))):
  +e = {D.edge(w, h, G.Cell{i, j}, s) : Bool}
  +p = {K.has_port(ps, K.Shut{}) : Bool}
  port_go(e, ps, tiles, ins, outs, lx, ly, w, h, bx, wo, i, j, s, {==}, M.left(p, Bool.not(e) || Fi.any_port(ps), y), M.right(p, Bool.not(e) || Fi.any_port(ps), y))

# ---- The view ----

def view_fits(ms: +List<K.Mask>, cs: +List<G.Cell>, +v: E.Env, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Z.Laid(v), +wo: C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)), +y: M.Yes(Fi.cells_fine(ms, cs, E.frame(v), w, h))) ->
    V.Fits(W.view(cs, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v)), ms):
  match ms cs:
    case Nil{} Nil{}:
      Unit{}
    case Con{m, r} Nil{}:
      Empty.absurd(V.Fits(Nil{}, m <> r), M.clash(y))
    case Nil{} Con{c, q}:
      Empty.absurd(V.Fits(W.view(c <> q, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v)), Nil{}), M.clash(y))
    case Con{K.Mask{+ks, +e, +n, +a, +s}, +r} Con{G.Cell{+i, +j}, +q}:
      +g = {E.frame(v) : G.Frame}
      +u = {G.turn_of(g) : G.Turn}
      +c = {G.Cell{i, j} : G.Cell}
      +lx = {E.left(v) : Nat}
      +ly = {E.low(v) : Nat}
      +ti = {E.tiles_of(v) : +List<B.Tile>}
      +ip = {E.ins_of(v) : +List<P.Inlet>}
      +os = {E.outs_of(v) : +List<P.Outlet>}
      +k1 = {K.sub(Fi.plain(), ks) : Bool}
      +k2 = {Fi.all_join(G.seats_of(g), ks, g, Fi.here(c), w, h) : Bool}
      +p1 = {Fi.port_fine(e, w, h, c, G.un(u, Game.East{})) : Bool}
      +p2 = {Fi.port_fine(n, w, h, c, G.un(u, Game.North{})) : Bool}
      +p3 = {Fi.port_fine(a, w, h, c, G.un(u, Game.West{})) : Bool}
      +p4 = {Fi.port_fine(s, w, h, c, G.un(u, Game.South{})) : Bool}
      +mo = {Fi.cells_fine(r, q, g, w, h) : Bool}
      +hd = {M.left((k1 && k2) && ((p1 && p2) && (p3 && p4)), mo, y) : M.Yes((k1 && k2) && ((p1 && p2) && (p3 && p4)))}
      +hk = {M.left(k1 && k2, (p1 && p2) && (p3 && p4), hd) : M.Yes(k1 && k2)}
      +hp = {M.right(k1 && k2, (p1 && p2) && (p3 && p4), hd) : M.Yes((p1 && p2) && (p3 && p4))}
      (cell_kind(B.find(E.site(v), 0n, G.sx(lx, c), G.sy(ly, c)), v, ks, i, j, w, h, bx, la, M.left(k1, k2, hk), M.right(k1, k2, hk), PF.found(E.site(v), 0n, E.site(v), G.sx(lx, c), G.sy(ly, c), {==})),
        (port_has(e, ti, ip, os, lx, ly, w, h, bx, wo, i, j, G.un(u, Game.East{}), M.left(p1, p2, M.left(p1 && p2, p3 && p4, hp))), (port_has(n, ti, ip, os, lx, ly, w, h, bx, wo, i, j, G.un(u, Game.North{}), M.right(p1, p2, M.left(p1 && p2, p3 && p4, hp))),
          (port_has(a, ti, ip, os, lx, ly, w, h, bx, wo, i, j, G.un(u, Game.West{}), M.left(p3, p4, M.right(p1 && p2, p3 && p4, hp))), (port_has(s, ti, ip, os, lx, ly, w, h, bx, wo, i, j, G.un(u, Game.South{}), M.right(p3, p4, M.right(p1 && p2, p3 && p4, hp))),
            view_fits(r, q, v, w, h, bx, la, wo, M.right((k1 && k2) && ((p1 && p2) && (p3 && p4)), mo, y)))))))

def edges_box(+v: E.Env, +w: Nat, +h: Nat, e: EN.Edges(v, w, h)) -> {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}:
  (a, b) = e
  a

# The view of a shaped, legal print is one of those the trees go through.
def fits(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: Q.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +wo: C.World(tiles, ins, outs)) -> V.Fits(E.view(N.env(t, tiles, ins, outs)), Fi.full(t)):
  +v = {N.env(t, tiles, ins, outs) : E.Env}
  view_fits(Fi.full(t), G.cells_of(N.frame(t)), v, 1n+N.wide(t), 1n+N.high(t), edges_box(v, 1n+N.wide(t), 1n+N.high(t), Q.g_edges(v, 1n+N.wide(t), 1n+N.high(t), g)), Q.g_laid(v, 1n+N.wide(t), 1n+N.high(t), g), wo, Fi.board_ok(t))
