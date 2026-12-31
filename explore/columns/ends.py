o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastPlace.bend as G
import ./LastPorts.bend as Q
import ./LastRim.bend as D
import ./LastSeat.bend as S
import ./LastStep.bend as E
import ./LastTake.bend as U
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# The first and the last stop of a trail: an inlet of the design is one of the strip, and so is an outlet.

# The box is w wide and h high and stands where the frame says.
def Edges(+v: E.Env, +w: Nat, +h: Nat) -> Data:
  M.Both({B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, M.Both(G.Yes(D.rims(G.seats_of(E.frame(v)), E.frame(v), E.foot(v), w, h)), C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v))))

def e_box(+v: E.Env, +w: Nat, +h: Nat, e: Edges(v, w, h)) -> {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}:
  (a, r) = e
  a

def e_rims(+v: E.Env, +w: Nat, +h: Nat, e: Edges(v, w, h)) -> G.Yes(D.rims(G.seats_of(E.frame(v)), E.frame(v), E.foot(v), w, h)):
  (a, r) = e
  (b, c) = r
  b

def e_world(+v: E.Env, +w: Nat, +h: Nat, e: Edges(v, w, h)) -> C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)):
  (a, r) = e
  (b, c) = r
  c

# ---- Which port the view shows ----

def rot_self(s: Game.Rot) -> M.Yes(P.same_rot(s, s)):
  match s:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def port_same(+u: Nat, +v: Nat, +s: Game.Rot) -> M.Yes(W.port_here(4n+u, 4n+v, s, u, v, s)):
  M.joined(P.same_rot(s, s), Nat.is_eq(4n+u, 4n+u) && Nat.is_eq(4n+v, 4n+v), rot_self(s), M.joined(Nat.is_eq(4n+u, 4n+u), Nat.is_eq(4n+v, 4n+v), V.nat_same(4n+u), V.nat_same(4n+v)))

def in_has(ins: +List<P.Inlet>, n: Nat, +p: P.Inlet, +i: M.Item, +e: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), i))) -> M.Yes(W.has_in(ins, i, 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))):
  match ins n:
    case Nil{} +n:
      Empty.absurd(M.Yes(False{}), C.no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +s, +j, +q}, +r} 0n:
      +pq = {C.inlet_eq(P.Inlet{x, y, s, j, q}, p, e) : {P.Inlet{x, y, s, j, q} == p : P.Inlet}}
      %pq : M.Yes(W.has_in(P.Inlet{x, y, s, j, q} <> r, i, 4n+C.in_x(_), 4n+C.in_y(_), C.in_side(_)))
      C.or_l(M.same_item(j, i) && W.port_here(4n+x, 4n+y, s, x, y, s), W.has_in(r, i, 4n+x, 4n+y, s), M.joined(M.same_item(j, i), W.port_here(4n+x, 4n+y, s, x, y, s),
        (%Equal.sym(P.Inlet, P.Inlet{x, y, s, j, q}, p, pq) : M.Yes(M.same_item(C.in_item(_), i))
          si), port_same(x, y, s)))
    case Con{P.Inlet{+x, +y, +s, +j, +q}, +r} 1n++m:
      C.or_r(M.same_item(j, i) && W.port_here(4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p), x, y, s), W.has_in(r, i, 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p)), in_has(r, m, p, i, e, si))

def out_eq(-a: P.Outlet, +b: P.Outlet, e: {Some{a} == Some{b} : Maybe<&2, P.Outlet>}) -> {a == b : P.Outlet}:
  Equal.cong(Maybe<&2, P.Outlet>, P.Outlet, m => C.outlet_or(m, b), Some{a}, Some{b}, e)

def some_out(m: Maybe<&2, P.Outlet>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{o}:
      True{}

def no_out(+o: P.Outlet, e: {None{} == Some{o} : Maybe<&2, P.Outlet>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, P.Outlet>, Bool, some_out, None{}, Some{o}, e))

def out_has(os: +List<P.Outlet>, n: Nat, +o: P.Outlet, +e: C.OutAt(os, n, o)) -> M.Yes(W.has_out(os, 4n+C.out_x(o), 4n+C.out_y(o), C.out_side(o))):
  match os n:
    case Nil{} 0n:
      Empty.absurd(M.Yes(False{}), no_out(o, e))
    case Nil{} 1n+m:
      Empty.absurd(M.Yes(False{}), no_out(o, e))
    case Con{P.Outlet{+x, +y, +s}, +r} 0n:
      %out_eq(P.Outlet{x, y, s}, o, e) : M.Yes(W.has_out(P.Outlet{x, y, s} <> r, 4n+C.out_x(_), 4n+C.out_y(_), C.out_side(_)))
      C.or_l(W.port_here(4n+x, 4n+y, s, x, y, s), W.has_out(r, 4n+x, 4n+y, s), port_same(x, y, s))
    case Con{P.Outlet{+x, +y, +s}, +r} 1n++m:
      C.or_r(W.port_here(4n+C.out_x(o), 4n+C.out_y(o), C.out_side(o), x, y, s), W.has_out(r, 4n+C.out_x(o), 4n+C.out_y(o), C.out_side(o)), out_has(r, m, o, e))

def add_one(b: Bool, +n: Nat, +h: M.Yes(b)) -> M.Yes(Nat.is_le(1n, Nat.add(M.ones(b), n))):
  match b:
    case True{}:
      A.zero_le(n)
    case False{}:
      S.false_yes(M.Yes(Nat.is_le(1n, n)), h)

def add_more(+k: Nat, +a: Nat, +n: Nat, +h: M.Yes(Nat.is_le(k, n))) -> M.Yes(Nat.is_le(k, Nat.add(a, n))):
  A.le_trans(k, n, Nat.add(a, n), h, A.le_add_l(a, n))

def in_count(ins: +List<P.Inlet>, +i: M.Item, +x: Nat, +y: Nat, +s: Game.Rot, +h: M.Yes(W.has_in(ins, i, x, y, s))) -> M.Yes(Nat.is_le(1n, Q.ins_here(ins, x, y, s))):
  match ins:
    case Nil{}:
      S.false_yes(M.Yes(Nat.is_le(1n, 0n)), h)
    case Con{P.Inlet{+u, +v, +d, +j, +q}, +r}:
      +b = {W.port_here(x, y, s, u, v, d) : Bool}
      C.or_do(M.same_item(j, i) && b, W.has_in(r, i, x, y, s), M.Yes(Nat.is_le(1n, Nat.add(M.ones(b), Q.ins_here(r, x, y, s)))), h,
        z => add_one(b, Q.ins_here(r, x, y, s), M.right(M.same_item(j, i), b, z)), z => add_more(1n, M.ones(b), Q.ins_here(r, x, y, s), in_count(r, i, x, y, s, z)))

def out_count(os: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot, +h: M.Yes(W.has_out(os, x, y, s))) -> M.Yes(Nat.is_le(1n, Q.outs_here(os, x, y, s))):
  match os:
    case Nil{}:
      S.false_yes(M.Yes(Nat.is_le(1n, 0n)), h)
    case Con{P.Outlet{+u, +v, +d}, +r}:
      +b = {W.port_here(x, y, s, u, v, d) : Bool}
      C.or_do(b, W.has_out(r, x, y, s), M.Yes(Nat.is_le(1n, Nat.add(M.ones(b), Q.outs_here(r, x, y, s)))), h, z => add_one(b, Q.outs_here(r, x, y, s), z), z => add_more(1n, M.ones(b), Q.outs_here(r, x, y, s), out_count(r, x, y, s, z)))

def one_item(j: M.Item, +h: M.Yes(M.same_item(j, M.Coal{})), +g: M.Yes(M.same_item(j, M.Sand{}))) -> Empty:
  match j:
    case M.Coal{}:
      M.clash(g)
    case M.Sand{}:
      M.clash(h)
    case M.Silicon{}:
      M.clash(h)

def one_two(b: Bool, +n: Nat, +h: M.Yes(b), +k: M.Yes(Nat.is_le(1n, n))) -> M.Yes(Nat.is_le(2n, Nat.add(M.ones(b), n))):
  match b:
    case True{}:
      k
    case False{}:
      S.false_yes(M.Yes(Nat.is_le(2n, n)), h)

# Coal and sand at one side: two inlets.
def in_two(ins: +List<P.Inlet>, +x: Nat, +y: Nat, +s: Game.Rot, +h: M.Yes(W.has_in(ins, M.Coal{}, x, y, s)), +g: M.Yes(W.has_in(ins, M.Sand{}, x, y, s))) -> M.Yes(Nat.is_le(2n, Q.ins_here(ins, x, y, s))):
  match ins:
    case Nil{}:
      S.false_yes(M.Yes(Nat.is_le(2n, 0n)), h)
    case Con{P.Inlet{+u, +v, +d, +j, +q}, +r}:
      +b = {W.port_here(x, y, s, u, v, d) : Bool}
      +n = {Q.ins_here(r, x, y, s) : Nat}
      C.or_do(M.same_item(j, M.Coal{}) && b, W.has_in(r, M.Coal{}, x, y, s), M.Yes(Nat.is_le(2n, Nat.add(M.ones(b), n))), h,
        +z => C.or_do(M.same_item(j, M.Sand{}) && b, W.has_in(r, M.Sand{}, x, y, s), M.Yes(Nat.is_le(2n, Nat.add(M.ones(b), n))), g,
          t => Empty.absurd(M.Yes(Nat.is_le(2n, Nat.add(M.ones(b), n))), one_item(j, M.left(M.same_item(j, M.Coal{}), b, z), M.left(M.same_item(j, M.Sand{}), b, t))),
          t => one_two(b, n, M.right(M.same_item(j, M.Coal{}), b, z), in_count(r, M.Sand{}, x, y, s, t))),
        +z => C.or_do(M.same_item(j, M.Sand{}) && b, W.has_in(r, M.Sand{}, x, y, s), M.Yes(Nat.is_le(2n, Nat.add(M.ones(b), n))), g,
          t => one_two(b, n, M.right(M.same_item(j, M.Sand{}), b, t), in_count(r, M.Coal{}, x, y, s, z)),
          t => add_more(2n, M.ones(b), n, in_two(r, x, y, s, z, t))))

def too_many(+n: Nat, +a: M.Yes(Nat.is_le(2n, n)), +b: M.Yes(Nat.is_le(n, 1n))) -> Empty:
  M.clash(A.le_trans(2n, n, 1n, a, b))

def not_if(b: Bool, f: M.Yes(b) -> Empty) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, f({==}))
    case False{}:
      {==}

def in_port(i: K.Item, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot, +rw: M.Yes(K.raw(i)), +h: M.Yes(W.has_in(ins, W.item_of(i), x, y, s)), +one: M.Yes(Nat.is_le(Nat.add(Q.ins_here(ins, x, y, s), Q.outs_here(os, x, y, s)), 1n))) ->
    M.Yes(K.ask_port(K.Of{i}, W.port(ins, os, x, y, s))):
  match i:
    case K.Coal{}:
      %Equal.sym(Bool, W.has_in(ins, M.Coal{}, x, y, s), True{}, h) : M.Yes(K.ask_port(K.Of{K.Coal{}}, W.port_by(_, W.has_in(ins, M.Sand{}, x, y, s), W.has_out(os, x, y, s))))
      {==}
    case K.Sand{}:
      %Equal.sym(Bool, W.has_in(ins, M.Coal{}, x, y, s), False{}, not_if(W.has_in(ins, M.Coal{}, x, y, s), z => too_many(Nat.add(Q.ins_here(ins, x, y, s), Q.outs_here(os, x, y, s)), A.le_trans(2n, Q.ins_here(ins, x, y, s), Nat.add(Q.ins_here(ins, x, y, s), Q.outs_here(os, x, y, s)), in_two(ins, x, y, s, z, h), A.le_add_r(Q.ins_here(ins, x, y, s), Q.outs_here(os, x, y, s))), one))) : M.Yes(K.ask_port(K.Of{K.Sand{}}, W.port_by(_, W.has_in(ins, M.Sand{}, x, y, s), W.has_out(os, x, y, s))))
      %Equal.sym(Bool, W.has_in(ins, M.Sand{}, x, y, s), True{}, h) : M.Yes(K.ask_port(K.Of{K.Sand{}}, W.port_by(False{}, _, W.has_out(os, x, y, s))))
      {==}
    case K.Sil{}:
      S.false_yes(M.Yes(K.ask_port(K.Of{K.Sil{}}, W.port(ins, os, x, y, s))), rw)

def no_in_too(+i: M.Item, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot, +h: M.Yes(W.has_out(os, x, y, s)), +one: M.Yes(Nat.is_le(Nat.add(Q.ins_here(ins, x, y, s), Q.outs_here(os, x, y, s)), 1n))) -> {W.has_in(ins, i, x, y, s) == False{} : Bool}:
  not_if(W.has_in(ins, i, x, y, s), z => too_many(Nat.add(Q.ins_here(ins, x, y, s), Q.outs_here(os, x, y, s)), A.add_le_add(1n, Q.ins_here(ins, x, y, s), 1n, Q.outs_here(os, x, y, s), in_count(ins, i, x, y, s, z), out_count(os, x, y, s, h)), one))

def out_port(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot, +h: M.Yes(W.has_out(os, x, y, s)), +one: M.Yes(Nat.is_le(Nat.add(Q.ins_here(ins, x, y, s), Q.outs_here(os, x, y, s)), 1n))) -> M.Yes(K.ask_port(K.Outs{}, W.port(ins, os, x, y, s))):
  %Equal.sym(Bool, W.has_in(ins, M.Coal{}, x, y, s), False{}, no_in_too(M.Coal{}, ins, os, x, y, s, h, one)) : M.Yes(K.ask_port(K.Outs{}, W.port_by(_, W.has_in(ins, M.Sand{}, x, y, s), W.has_out(os, x, y, s))))
  %Equal.sym(Bool, W.has_in(ins, M.Sand{}, x, y, s), False{}, no_in_too(M.Sand{}, ins, os, x, y, s, h, one)) : M.Yes(K.ask_port(K.Outs{}, W.port_by(False{}, _, W.has_out(os, x, y, s))))
  %Equal.sym(Bool, W.has_out(os, x, y, s), True{}, h) : M.Yes(K.ask_port(K.Outs{}, W.port_by(False{}, False{}, _)))
  {==}

# ---- A seated block at the edge ----

def size_pick(n: Nat, +v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, +c: G.Cell, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, +cx: M.Yes(M.inside(4n+x, G.sx(E.left(v), c), n)), +cy: M.Yes(M.inside(4n+y, G.sy(E.low(v), c), n)),
    +o: M.Yes(B.looks_out(D.box(E.left(v), E.low(v), w, h), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s))), +r: G.Yes(D.rim_seat(n, c, js, E.frame(v), E.foot(v), w, h))) -> D.Rimmed(v, js, s, q):
  match n:
    case 0n:
      S.false_yes(D.Rimmed(v, js, s, q), r)
    case 1n:
      D.cell_rim(v, w, h, js, c, x, y, s, q, D.one_in(G.sx(E.left(v), c), 4n+x, cx), D.one_in(G.sy(E.low(v), c), 4n+y, cy), o, a, r)
    case 2n:
      D.four_rim(v, w, h, js, c, x, y, s, q, D.two_in(G.sx(E.left(v), c), 4n+x, cx), D.two_in(G.sy(E.low(v), c), 4n+y, cy), o, a, r)
    case 3n+m:
      S.false_yes(D.Rimmed(v, js, s, q), r)

def covers_at(t: B.Tile, +lx: Nat, +ly: Nat, +c: G.Cell, +x: Nat, +y: Nat, h: E.T.Sits(t, lx, ly, c), +o: M.Yes(C.over_link(t, C.port_cell(x, y)))) -> M.Yes(M.inside(4n+x, G.sx(lx, c), B.size(B.block_of(t))) && M.inside(4n+y, G.sy(ly, c), B.size(B.block_of(t)))):
  match t:
    case B.Tile{+b, +u, +v, r, i, to, ls}:
      (hx, hy) = h
      %hx : M.Yes(M.inside(4n+x, _, B.size(b)) && M.inside(4n+y, G.sy(ly, c), B.size(b)))
      %hy : M.Yes(M.inside(4n+x, u, B.size(b)) && M.inside(4n+y, _, B.size(b)))
      o

def at_edge(+v: E.Env, +w: Nat, +h: Nat, +ed: Edges(v, w, h), +k: Nat, +t: B.Tile, +z: Nat, +p: G.Seat, +st: E.Seated(v, k, t, z, p), +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, +ov: M.Yes(C.over_link(t, C.port_cell(x, y))), +o: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s)))) ->
    D.Rimmed(v, G.js_of(p), s, q):
  +c = {G.at_of(p) : G.Cell}
  +n = {G.size_of(p) : Nat}
  +cv = {(%E.s_size(v, k, t, z, p, st) : M.Yes(M.inside(4n+x, G.sx(E.left(v), c), _) && M.inside(4n+y, G.sy(E.low(v), c), _))
    covers_at(t, E.left(v), E.low(v), c, x, y, E.s_sits(v, k, t, z, p, st), ov)) : M.Yes(M.inside(4n+x, G.sx(E.left(v), c), n) && M.inside(4n+y, G.sy(E.low(v), c), n))}
  size_pick(n, v, w, h, G.js_of(p), c, x, y, s, q, M.left(M.inside(4n+x, G.sx(E.left(v), c), n), M.inside(4n+y, G.sy(E.low(v), c), n), cv), M.right(M.inside(4n+x, G.sx(E.left(v), c), n), M.inside(4n+y, G.sy(E.low(v), c), n), cv),
    (%e_box(v, w, h, ed) : M.Yes(B.looks_out(_, x, y, s))
      o), a, D.rims_at(G.seats_of(E.frame(v)), p, E.frame(v), E.foot(v), w, h, E.s_in(v, k, t, z, p, st), e_rims(v, w, h, ed)))
'''
o=o.replace("E.T.Sits","T.Sits").replace("import ./LastStep.bend as E\n","import ./LastStand.bend as T\nimport ./LastStep.bend as E\n")
open('model/LastEnds.bend','w').write(o)
