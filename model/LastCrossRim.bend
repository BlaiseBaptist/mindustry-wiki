import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Crossed.bend as Cr
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastEnds.bend as En
import ./LastPlace.bend as G
import ./LastRim.bend as D
import ./LastSeat.bend as Se
import ./LastStep.bend as E
import ./LastView.bend as W
import ./Machine.bend as M
import ./Rate.bend as Rate

# A port on the board: its tile, the tile's cell in the frame, and the item it is for. As LastRim and LastEnds have it, which
# leave the cell out. The tile of a crossed inlet is an end without a link.

def Placed(+v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R) -> Type:
  &j:Nat -> (&i:Nat -> (&k:Nat -> (G.Yes(G.has_no(js, j)) & (G.Yes(D.at_no(G.cells_of(E.frame(v)), j, G.Cell{i, k})) & ({4n+x == Nat.add(3n+E.left(v), i) : Nat} & ({4n+y == Nat.add(3n+E.low(v), k) : Nat} & (G.Yes(D.edge(w, h, G.Cell{i, k}, s)) & M.Yes(V.rim(E.view(v), j, G.tn(G.turn_of(E.frame(v)), s), q)))))))))

def cell_rim(+v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, c: G.Cell, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, +ex: {4n+x == G.sx(E.left(v), c) : Nat}, +ey: {4n+y == G.sy(E.low(v), c) : Nat}, +o: M.Yes(B.looks_out(D.box(E.left(v), E.low(v), w, h), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s))),
    +r: G.Yes(D.rim_cell(js, E.frame(v), E.foot(v), w, h, c))) -> Placed(v, w, h, js, x, y, s, q):
  match c:
    case G.Cell{+i, +k}:
      +g = {E.frame(v) : G.Frame}
      +e = {G.Cell{i, k} : G.Cell}
      +j = {G.number_of(G.cells_of(g), e) : Nat}
      +m = {G.has_no(js, j) && D.at_no(G.cells_of(g), j, e) : Bool}
      +sd = {(D.open_side(g, E.foot(v), w, h, e, Game.East{}) && D.open_side(g, E.foot(v), w, h, e, Game.North{})) && (D.open_side(g, E.foot(v), w, h, e, Game.West{}) && D.open_side(g, E.foot(v), w, h, e, Game.South{})) : Bool}
      +ed = {D.edge_of(s, w, h, E.left(v), E.low(v), i, k, x, y, ex, ey, o) : G.Yes(D.edge(w, h, e, s))}
      +at = {Se.both_r(G.has_no(js, j), D.at_no(G.cells_of(g), j, e), Se.both_l(m, sd, r)) : G.Yes(D.at_no(G.cells_of(g), j, e))}
      (j, (i, (k, (Se.both_l(G.has_no(js, j), D.at_no(G.cells_of(g), j, e), Se.both_l(m, sd, r)), (at, (ex, (ey, (ed,
        D.view_rim(G.cells_of(g), j, e, s, q, g, E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v), at, (%ex : M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), _, Nat.add(3n+E.low(v), k), s)))
          (%ey : M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, _, s)))
            a)))))))))))


def four_pick(+v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, +c: G.Cell, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, dx: {4n+x == G.sx(E.left(v), c) : Nat} | {4n+x == 1n+G.sx(E.left(v), c) : Nat}, dy: {4n+y == G.sy(E.low(v), c) : Nat} | {4n+y == 1n+G.sy(E.low(v), c) : Nat},
    +o: M.Yes(B.looks_out(D.box(E.left(v), E.low(v), w, h), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s))), +r1: G.Yes(D.rim_cell(js, E.frame(v), E.foot(v), w, h, c)), +r2: G.Yes(D.rim_cell(js, E.frame(v), E.foot(v), w, h, D.next_x(c))), +r3: G.Yes(D.rim_cell(js, E.frame(v), E.foot(v), w, h, D.next_y(c))), +r4: G.Yes(D.rim_cell(js, E.frame(v), E.foot(v), w, h, D.next_x(D.next_y(c))))) -> Placed(v, w, h, js, x, y, s, q):
  match dx dy:
    case Inl{+ex} Inl{+ey}:
      cell_rim(v, w, h, js, c, x, y, s, q, ex, ey, o, a, r1)
    case Inr{+ex} Inl{+ey}:
      cell_rim(v, w, h, js, D.next_x(c), x, y, s, q, Equal.trans(Nat, 4n+x, 1n+G.sx(E.left(v), c), G.sx(E.left(v), D.next_x(c)), ex, D.up_x(c, E.left(v))), Equal.trans(Nat, 4n+y, G.sy(E.low(v), c), G.sy(E.low(v), D.next_x(c)), ey, D.low_y(c, E.low(v))), o, a, r2)
    case Inl{+ex} Inr{+ey}:
      cell_rim(v, w, h, js, D.next_y(c), x, y, s, q, Equal.trans(Nat, 4n+x, G.sx(E.left(v), c), G.sx(E.left(v), D.next_y(c)), ex, D.low_x(c, E.left(v))), Equal.trans(Nat, 4n+y, 1n+G.sy(E.low(v), c), G.sy(E.low(v), D.next_y(c)), ey, D.up_y(c, E.low(v))), o, a, r3)
    case Inr{+ex} Inr{+ey}:
      cell_rim(v, w, h, js, D.next_x(D.next_y(c)), x, y, s, q, Equal.trans(Nat, 4n+x, 1n+G.sx(E.left(v), c), G.sx(E.left(v), D.next_x(D.next_y(c))), ex, Equal.trans(Nat, 1n+G.sx(E.left(v), c), 1n+G.sx(E.left(v), D.next_y(c)), G.sx(E.left(v), D.next_x(D.next_y(c))), Equal.cong(Nat, Nat, z => 1n+z, G.sx(E.left(v), c), G.sx(E.left(v), D.next_y(c)), D.low_x(c, E.left(v))), D.up_x(D.next_y(c), E.left(v)))), Equal.trans(Nat, 4n+y, 1n+G.sy(E.low(v), c), G.sy(E.low(v), D.next_x(D.next_y(c))), ey, Equal.trans(Nat, 1n+G.sy(E.low(v), c), G.sy(E.low(v), D.next_y(c)), G.sy(E.low(v), D.next_x(D.next_y(c))), D.up_y(c, E.low(v)), D.low_y(D.next_y(c), E.low(v)))), o, a, r4)

def four_rim(+v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, +c: G.Cell, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, dx: {4n+x == G.sx(E.left(v), c) : Nat} | {4n+x == 1n+G.sx(E.left(v), c) : Nat}, dy: {4n+y == G.sy(E.low(v), c) : Nat} | {4n+y == 1n+G.sy(E.low(v), c) : Nat},
    +o: M.Yes(B.looks_out(D.box(E.left(v), E.low(v), w, h), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s))), +r: G.Yes(D.rim_seat(2n, c, js, E.frame(v), E.foot(v), w, h))) -> Placed(v, w, h, js, x, y, s, q):
  +g = {E.frame(v) : G.Frame}
  +f = {E.foot(v) : +List<K.Sides>}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +r1 = {D.rim_cell(js, g, f, w, h, c) : Bool}
  +r2 = {D.rim_cell(js, g, f, w, h, D.next_x(c)) : Bool}
  +r3 = {D.rim_cell(js, g, f, w, h, D.next_y(c)) : Bool}
  +r4 = {D.rim_cell(js, g, f, w, h, D.next_x(D.next_y(c))) : Bool}
  four_pick(v, w, h, js, c, x, y, s, q, dx, dy, o, a, Se.both_l(r1, r2, Se.both_l(r1 && r2, r3 && r4, r)), Se.both_r(r1, r2, Se.both_l(r1 && r2, r3 && r4, r)), Se.both_l(r3, r4, Se.both_r(r1 && r2, r3 && r4, r)), Se.both_r(r3, r4, Se.both_r(r1 && r2, r3 && r4, r)))

def size_pick(n: Nat, +v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, +c: G.Cell, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, +cx: M.Yes(M.inside(4n+x, G.sx(E.left(v), c), n)), +cy: M.Yes(M.inside(4n+y, G.sy(E.low(v), c), n)),
    +o: M.Yes(B.looks_out(D.box(E.left(v), E.low(v), w, h), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s))), +r: G.Yes(D.rim_seat(n, c, js, E.frame(v), E.foot(v), w, h))) -> Placed(v, w, h, js, x, y, s, q):
  match n:
    case 0n:
      Se.false_yes(Placed(v, w, h, js, x, y, s, q), r)
    case 1n:
      cell_rim(v, w, h, js, c, x, y, s, q, D.one_in(G.sx(E.left(v), c), 4n+x, cx), D.one_in(G.sy(E.low(v), c), 4n+y, cy), o, a, r)
    case 2n:
      four_rim(v, w, h, js, c, x, y, s, q, D.two_in(G.sx(E.left(v), c), 4n+x, cx), D.two_in(G.sy(E.low(v), c), 4n+y, cy), o, a, r)
    case 3n+m:
      Se.false_yes(Placed(v, w, h, js, x, y, s, q), r)

def at_edge(+v: E.Env, +w: Nat, +h: Nat, +ed: En.Edges(v, w, h), +k: Nat, +t: B.Tile, +z: Nat, +p: G.Seat, +st: E.Seated(v, k, t, z, p), +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, +ov: M.Yes(C.over_link(t, C.port_cell(x, y))), +o: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s)))) ->
    Placed(v, w, h, G.js_of(p), x, y, s, q):
  +c = {G.at_of(p) : G.Cell}
  +n = {G.size_of(p) : Nat}
  +cv = {(%E.s_size(v, k, t, z, p, st) : M.Yes(M.inside(4n+x, G.sx(E.left(v), c), _) && M.inside(4n+y, G.sy(E.low(v), c), _))
    En.covers_at(t, E.left(v), E.low(v), c, x, y, E.s_sits(v, k, t, z, p, st), ov)) : M.Yes(M.inside(4n+x, G.sx(E.left(v), c), n) && M.inside(4n+y, G.sy(E.low(v), c), n))}
  size_pick(n, v, w, h, G.js_of(p), c, x, y, s, q, M.left(M.inside(4n+x, G.sx(E.left(v), c), n), M.inside(4n+y, G.sy(E.low(v), c), n), cv), M.right(M.inside(4n+x, G.sx(E.left(v), c), n), M.inside(4n+y, G.sy(E.low(v), c), n), cv),
    (%En.e_box(v, w, h, ed) : M.Yes(B.looks_out(_, x, y, s))
      o), a, D.rims_at(G.seats_of(E.frame(v)), p, E.frame(v), E.foot(v), w, h, E.s_in(v, k, t, z, p, st), En.e_rims(v, w, h, ed)))

# ---- A crossed phase conveyor on the board ----

def link_to(m: Maybe<&2, B.Spot>, +x: Nat, +y: Nat, l: Game.Link) -> Maybe<&2, B.Way>:
  match l:
    case Game.Link{+tx, +ty}:
      B.link_hit(m, B.Phase{}, x, y, tx, ty)

def rounded(+x: Nat, +y: Nat) -> M.Yes(Nat.is_eq(x, x) && Nat.is_eq(y, y)):
  M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y))

def points_back(s: Game.Rot, +x: Nat, +y: Nat, +j: Nat) -> {link_to(Some{B.Spot{j, C.far_tile(B.Phase{}, x, y, s)}}, 4n+x, 4n+y, C.spot_out(x, y, s, C.G2{})) == None{} : Maybe<&2, B.Way>}:
  match s:
    case Game.East{}:
      Cr.last_shut(Nat.is_eq(6n+x, 6n+x), Nat.is_eq(4n+y, 4n+y), Nat.is_eq(4n+x, 6n+x) || Nat.is_eq(4n+y, 4n+y), Nat.is_le(B.dist(4n+x, 6n+x), B.reach(B.Phase{})), Nat.is_le(B.dist(4n+y, 4n+y), B.reach(B.Phase{})), Nat.is_eq(4n+x, 4n+x) && Nat.is_eq(4n+y, 4n+y), B.Way{j, B.link_dir(4n+x, 4n+y, 6n+x, 4n+y)}, rounded(4n+x, 4n+y))
    case Game.North{}:
      Cr.last_shut(Nat.is_eq(4n+x, 4n+x), Nat.is_eq(6n+y, 6n+y), Nat.is_eq(4n+x, 4n+x) || Nat.is_eq(4n+y, 6n+y), Nat.is_le(B.dist(4n+x, 4n+x), B.reach(B.Phase{})), Nat.is_le(B.dist(4n+y, 6n+y), B.reach(B.Phase{})), Nat.is_eq(4n+x, 4n+x) && Nat.is_eq(4n+y, 4n+y), B.Way{j, B.link_dir(4n+x, 4n+y, 4n+x, 6n+y)}, rounded(4n+x, 4n+y))
    case Game.West{}:
      Cr.last_shut(Nat.is_eq(2n+x, 2n+x), Nat.is_eq(4n+y, 4n+y), Nat.is_eq(4n+x, 2n+x) || Nat.is_eq(4n+y, 4n+y), Nat.is_le(B.dist(4n+x, 2n+x), B.reach(B.Phase{})), Nat.is_le(B.dist(4n+y, 4n+y), B.reach(B.Phase{})), Nat.is_eq(4n+x, 4n+x) && Nat.is_eq(4n+y, 4n+y), B.Way{j, B.link_dir(4n+x, 4n+y, 2n+x, 4n+y)}, rounded(4n+x, 4n+y))
    case Game.South{}:
      Cr.last_shut(Nat.is_eq(4n+x, 4n+x), Nat.is_eq(2n+y, 2n+y), Nat.is_eq(4n+x, 4n+x) || Nat.is_eq(4n+y, 2n+y), Nat.is_le(B.dist(4n+x, 4n+x), B.reach(B.Phase{})), Nat.is_le(B.dist(4n+y, 2n+y), B.reach(B.Phase{})), Nat.is_eq(4n+x, 4n+x) && Nat.is_eq(4n+y, 4n+y), B.Way{j, B.link_dir(4n+x, 4n+y, 4n+x, 2n+y)}, rounded(4n+x, 4n+y))

# The phase conveyor at the port points at the one outside, and that one points back.
def no_link(s: Game.Rot, +x: Nat, +y: Nat, +qx: Nat, +qy: Nat, +j: Nat, +ts: +List<B.Tile>, +ex: {qx == 4n+x : Nat}, +ey: {qy == 4n+y : Nat}, +f: {C.find_at(ts, C.spot_out(x, y, s, C.G2{}), 0n) == Some{B.Spot{j, C.far_tile(B.Phase{}, x, y, s)}} : Maybe<&2, B.Spot>}) ->
    {link_to(C.find_at(ts, C.spot_out(x, y, s, C.G2{}), 0n), qx, qy, C.spot_out(x, y, s, C.G2{})) == None{} : Maybe<&2, B.Way>}:
  %Equal.sym(Maybe<&2, B.Spot>, C.find_at(ts, C.spot_out(x, y, s, C.G2{}), 0n), Some{B.Spot{j, C.far_tile(B.Phase{}, x, y, s)}}, f) : {link_to(_, qx, qy, C.spot_out(x, y, s, C.G2{})) == None{} : Maybe<&2, B.Way>}
  %Equal.sym(Nat, qx, 4n+x, ex) : {link_to(Some{B.Spot{j, C.far_tile(B.Phase{}, x, y, s)}}, _, qy, C.spot_out(x, y, s, C.G2{})) == None{} : Maybe<&2, B.Way>}
  %Equal.sym(Nat, qy, 4n+y, ey) : {link_to(Some{B.Spot{j, C.far_tile(B.Phase{}, x, y, s)}}, 4n+x, _, C.spot_out(x, y, s, C.G2{})) == None{} : Maybe<&2, B.Way>}
  points_back(s, x, y, j)

# Its link, as stored.
def aimed(to: Maybe<&2, Game.Link>, l: Game.Link, +h: M.Yes(C.aims(to, l))) -> {to == Some{l} : Maybe<&2, Game.Link>}:
  match to l:
    case None{} Game.Link{x, y}:
      Empty.absurd({None{} == Some{Game.Link{x, y}} : Maybe<&2, Game.Link>}, M.clash(h))
    case Some{Game.Link{+u, +w}} Game.Link{+x, +y}:
      %Equal.sym(Nat, u, x, A.eq_of_is_eq(u, x, M.left(Nat.is_eq(u, x), Nat.is_eq(w, y), h))) : {Some{Game.Link{_, w}} == Some{Game.Link{x, y}} : Maybe<&2, Game.Link>}
      %Equal.sym(Nat, w, y, A.eq_of_is_eq(w, y, M.right(Nat.is_eq(u, x), Nat.is_eq(w, y), h))) : {Some{Game.Link{x, _}} == Some{Game.Link{x, y}} : Maybe<&2, Game.Link>}
      {==}

def way_as(+ts: +List<B.Tile>, +qx: Nat, +qy: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +ls: +List<Game.Link>, l: Game.Link) -> {B.link_way(ts, B.Tile{B.Phase{}, qx, qy, rot, set, Some{l}, ls}) == link_to(C.find_at(ts, l, 0n), qx, qy, l) : Maybe<&2, B.Way>}:
  match l:
    case Game.Link{x, y}:
      {==}

def crossed_end(t: B.Tile, +i: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +j: Nat, +v: E.Env, +c: M.Yes(C.crossed_at(Some{B.Spot{i, t}}, x, y, s, rate)), +ov: M.Yes(C.over_link(t, C.port_cell(x, y))),
  +f: {C.find_at(E.site(v), C.spot_out(x, y, s, C.G2{}), 0n) == Some{B.Spot{j, C.far_tile(B.Phase{}, x, y, s)}} : Maybe<&2, B.Spot>}) -> {E.kind(v, t, i) == K.End{} : K.K}:
  match t:
    case B.Tile{b, +qx, +qy, +rot, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd({E.kind(v, B.Tile{B.Smelter{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Node{}:
          Empty.absurd({E.kind(v, B.Tile{B.Node{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Conveyor{}:
          Empty.absurd({E.kind(v, B.Tile{B.Conveyor{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Titanium{}:
          Empty.absurd({E.kind(v, B.Tile{B.Titanium{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Armored{}:
          Empty.absurd({E.kind(v, B.Tile{B.Armored{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Plastanium{}:
          Empty.absurd({E.kind(v, B.Tile{B.Plastanium{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Junction{}:
          Empty.absurd({E.kind(v, B.Tile{B.Junction{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Bridge{}:
          Empty.absurd({E.kind(v, B.Tile{B.Bridge{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Sorter{}:
          Empty.absurd({E.kind(v, B.Tile{B.Sorter{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Inverted{}:
          Empty.absurd({E.kind(v, B.Tile{B.Inverted{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Router{}:
          Empty.absurd({E.kind(v, B.Tile{B.Router{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Distributor{}:
          Empty.absurd({E.kind(v, B.Tile{B.Distributor{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Overflow{}:
          Empty.absurd({E.kind(v, B.Tile{B.Overflow{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Underflow{}:
          Empty.absurd({E.kind(v, B.Tile{B.Underflow{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Unloader{}:
          Empty.absurd({E.kind(v, B.Tile{B.Unloader{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Driver{}:
          Empty.absurd({E.kind(v, B.Tile{B.Driver{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Void{}:
          Empty.absurd({E.kind(v, B.Tile{B.Void{}, qx, qy, rot, set, to, ls}, i) == K.End{} : K.K}, M.clash(c))
        case B.Phase{}:
          +ai = {M.right(B.fast(rate), C.aims(to, C.spot_out(x, y, s, C.G2{})), c) : M.Yes(C.aims(to, C.spot_out(x, y, s, C.G2{})))}
          +l = {C.spot_out(x, y, s, C.G2{}) : Game.Link}
          +nx = {Equal.sym(Nat, 4n+x, qx, D.one_in(qx, 4n+x, M.left(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), ov))) : {qx == 4n+x : Nat}}
          +ny = {Equal.sym(Nat, 4n+y, qy, D.one_in(qy, 4n+y, M.right(M.inside(4n+x, qx, 1n), M.inside(4n+y, qy, 1n), ov))) : {qy == 4n+y : Nat}}
          %Equal.sym(Maybe<&2, Game.Link>, to, Some{l}, aimed(to, l, ai)) : {W.link_kind(B.link_way(E.site(v), B.Tile{B.Phase{}, qx, qy, rot, set, _, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)) == K.End{} : K.K}
          %Equal.sym(Maybe<&2, B.Way>, B.link_way(E.site(v), B.Tile{B.Phase{}, qx, qy, rot, set, Some{l}, ls}), None{}, Equal.trans(Maybe<&2, B.Way>, B.link_way(E.site(v), B.Tile{B.Phase{}, qx, qy, rot, set, Some{l}, ls}), link_to(C.find_at(E.site(v), l, 0n), qx, qy, l), None{}, way_as(E.site(v), qx, qy, rot, set, ls, l), no_link(s, x, y, qx, qy, j, E.site(v), nx, ny, f))) : {W.link_kind(_, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)) == K.End{} : K.K}
          {==}
