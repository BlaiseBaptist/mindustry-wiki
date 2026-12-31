import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Crossed.bend as Cr
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCrossBeside.bend as BE
import ./LastCrossLone.bend as CO
import ./LastCrossSite.bend as CS
import ./LastCrossWay.bend as CW
import ./LastStep.bend as E
import ./LastStrip.bend as ST
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# In a print with a crossed inlet the item of the other inlet still comes over the board: every block of the print that gets
# it is served on the board.

# p is a crossed inlet, for the raw item that isn't i, and it is the only one for its item.
def Duo(+v: E.Env, +n: Nat, +p: P.Inlet, +i: K.Item) -> Data:
  M.Both(C.InAt(E.ins_of(v), n, p), M.Both(M.Yes(C.crossed_at(C.find_at(E.site(v), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), M.Both({M.same_item(C.in_item(p), W.item_of(i)) == False{} : Bool}, {B.inlets_of(E.ins_of(v), C.in_item(p)) == 1n : Nat})))

# ---- Inlets are for coal or sand ----

def raw_at(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +b: B.Bounds, n: Nat, +p: P.Inlet, +e: C.InAt(ins, n, p), +ok: M.Yes(B.inlets_ok(ins, tiles, b))) -> M.Yes(H.raw(C.in_item(p))):
  match ins n:
    case Nil{} +n:
      Empty.absurd(M.Yes(H.raw(C.in_item(p))), C.no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +s, +j, +r}, +rest} 0n:
      %C.inlet_eq(P.Inlet{x, y, s, j, r}, p, e) : M.Yes(H.raw(C.in_item(_)))
      C.inlet_raw(B.find(tiles, 0n, x, y), b, x, y, s, j, r, M.left(B.inlet_at(B.find(tiles, 0n, x, y), b, x, y, s, j, r), B.inlets_ok(rest, tiles, b), ok))
    case Con{P.Inlet{+x, +y, +s, +j, +r}, +rest} 1n++m:
      raw_at(rest, tiles, b, m, p, e, M.right(B.inlet_at(B.find(tiles, 0n, x, y), b, x, y, s, j, r), B.inlets_ok(rest, tiles, b), ok))

# Two raw items that aren't i are the same.
def third(i: K.Item, a: M.Item, b: M.Item, +ra: M.Yes(H.raw(a)), +rb: M.Yes(H.raw(b)), +ri: M.Yes(K.raw(i)), +na: {M.same_item(a, W.item_of(i)) == False{} : Bool}, +nb: {M.same_item(b, W.item_of(i)) == False{} : Bool}) -> M.Yes(M.same_item(a, b)):
  match i a b:
    case K.Coal{} M.Coal{} b:
      Empty.absurd(M.Yes(M.same_item(M.Coal{}, b)), M.clash(Equal.sym(Bool, True{}, False{}, na)))
    case K.Coal{} M.Sand{} M.Coal{}:
      Empty.absurd(M.Yes(M.same_item(M.Sand{}, M.Coal{})), M.clash(Equal.sym(Bool, True{}, False{}, nb)))
    case K.Coal{} M.Sand{} M.Sand{}:
      {==}
    case K.Coal{} M.Sand{} M.Silicon{}:
      rb
    case K.Coal{} M.Silicon{} b:
      Empty.absurd(M.Yes(M.same_item(M.Silicon{}, b)), M.clash(ra))
    case K.Sand{} M.Sand{} b:
      Empty.absurd(M.Yes(M.same_item(M.Sand{}, b)), M.clash(Equal.sym(Bool, True{}, False{}, na)))
    case K.Sand{} M.Coal{} M.Sand{}:
      Empty.absurd(M.Yes(M.same_item(M.Coal{}, M.Sand{})), M.clash(Equal.sym(Bool, True{}, False{}, nb)))
    case K.Sand{} M.Coal{} M.Coal{}:
      {==}
    case K.Sand{} M.Coal{} M.Silicon{}:
      rb
    case K.Sand{} M.Silicon{} b:
      Empty.absurd(M.Yes(M.same_item(M.Silicon{}, b)), M.clash(ra))
    case K.Sil{} a b:
      Empty.absurd(M.Yes(M.same_item(a, b)), M.clash(ri))

def same_self(a: M.Item, b: M.Item, +h: M.Yes(M.same_item(a, b))) -> {a == b : M.Item}:
  match a b:
    case M.Coal{} M.Coal{}:
      {==}
    case M.Sand{} M.Sand{}:
      {==}
    case M.Silicon{} M.Silicon{}:
      {==}
    case M.Coal{} M.Sand{}:
      Empty.absurd({M.Coal{} == M.Sand{} : M.Item}, M.clash(h))
    case M.Coal{} M.Silicon{}:
      Empty.absurd({M.Coal{} == M.Silicon{} : M.Item}, M.clash(h))
    case M.Sand{} M.Coal{}:
      Empty.absurd({M.Sand{} == M.Coal{} : M.Item}, M.clash(h))
    case M.Sand{} M.Silicon{}:
      Empty.absurd({M.Sand{} == M.Silicon{} : M.Item}, M.clash(h))
    case M.Silicon{} M.Coal{}:
      Empty.absurd({M.Silicon{} == M.Coal{} : M.Item}, M.clash(h))
    case M.Silicon{} M.Sand{}:
      Empty.absurd({M.Silicon{} == M.Sand{} : M.Item}, M.clash(h))

def self_same(a: M.Item) -> M.Yes(M.same_item(a, a)):
  match a:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def for_none(+v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +n0: Nat, +p0: P.Inlet, +du: Duo(v, n0, p0, i), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +un: {C.crossed_at(C.find_at(E.site(v), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}, +no: {M.same_item(C.in_item(p), W.item_of(i)) == False{} : Bool}, d2: Duo(v, n0, p0, i)) -> M.Yes(M.same_item(C.in_item(p), W.item_of(i))):
  (+e0, a) = d2
  (+cr, b) = a
  (+n2, on) = b
  +wo = {CO.g_world(v, w, h, g) : C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v))}
  +ok = {C.world_ins(E.tiles_of(v), E.ins_of(v), E.outs_of(v), wo) : M.Yes(B.inlets_ok(E.ins_of(v), E.tiles_of(v), B.bounds(E.tiles_of(v))))}
  +sa = {third(i, C.in_item(p), C.in_item(p0), raw_at(E.ins_of(v), E.tiles_of(v), B.bounds(E.tiles_of(v)), n, p, ep, ok), raw_at(E.ins_of(v), E.tiles_of(v), B.bounds(E.tiles_of(v)), n0, p0, e0, ok), rw, no, n2) : M.Yes(M.same_item(C.in_item(p), C.in_item(p0)))}
  +eq = {BE.same_in(E.ins_of(v), C.in_item(p0), on, n, p, ep, sa, n0, p0, e0, self_same(C.in_item(p0))) : {p == p0 : P.Inlet}}
  Empty.absurd(M.Yes(M.same_item(C.in_item(p), W.item_of(i))), M.clash(Equal.trans(Bool, False{}, C.crossed_at(C.find_at(E.site(v), C.port_cell(C.in_x(p0), C.in_y(p0)), 0n), C.in_x(p0), C.in_y(p0), C.in_side(p0), C.in_rate(p0)), True{}, Equal.sym(Bool, C.crossed_at(C.find_at(E.site(v), C.port_cell(C.in_x(p0), C.in_y(p0)), 0n), C.in_x(p0), C.in_y(p0), C.in_side(p0), C.in_rate(p0)), False{}, (%eq : {C.crossed_at(C.find_at(E.site(v), C.port_cell(C.in_x(_), C.in_y(_)), 0n), C.in_x(_), C.in_y(_), C.in_side(_), C.in_rate(_)) == False{} : Bool}
    un)), cr)))

# ---- The walk ----

# An inlet that isn't crossed is for i.
def for_i(+v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +n0: Nat, +p0: P.Inlet, +du: Duo(v, n0, p0, i), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +un: {C.crossed_at(C.find_at(E.site(v), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}, y0: M.Yes(M.same_item(C.in_item(p), W.item_of(i))) | {M.same_item(C.in_item(p), W.item_of(i)) == False{} : Bool}) -> M.Yes(M.same_item(C.in_item(p), W.item_of(i))):
  match y0:
    case Inl{y}:
      y
    case Inr{+no}:
      for_none(v, w, h, g, i, rw, n0, p0, du, n, p, ep, un, no, du)

def carry_at(+v: E.Env, +i: K.Item, +a: C.Stop, +u: B.Tile, +eu: C.At(E.site(v), C.at_of(a), u), +c: M.Yes(C.carries(E.site(v), W.item_of(i), a))) -> M.Yes(C.can(B.block_of(u), u, E.site(v), C.at_of(a), W.item_of(i))):
  %eu : M.Yes(C.can_at(_, E.site(v), C.at_of(a), W.item_of(i)))
  c

def landed(+v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +n0: Nat, +p0: P.Inlet, +du: Duo(v, n0, p0, i), +k: Nat, +d: Game.Rot, +m: Nat, +c: M.Yes(C.carries(E.site(v), W.item_of(i), C.Stop{k, d, m})), l: CW.Landed(E.tiles_of(v), E.ins_of(v), E.outs_of(v), W.item_of(i), C.Stop{k, d, m})) -> ST.Good(v, i, k, d, m):
  (+n, l1) = l
  (+p, l2) = l1
  (+ep, l3) = l2
  (+un, le) = l3
  CO.in_good(v, w, h, g, i, rw, k, d, m, c, (n, (p, (ep, (for_i(v, w, h, g, i, rw, n0, p0, du, n, p, ep, un, C.bool_or(M.same_item(C.in_item(p), W.item_of(i)))), le)))))

def fresh_off(+v: E.Env, +i: K.Item, +k: Nat, +d: Game.Rot, +m: Nat, +u: B.Tile, +eu: C.At(B.shift(E.tiles_of(v)), k, u), f: C.Fresh(E.tiles_of(v), E.ins_of(v), E.outs_of(v), W.item_of(i), C.Stop{k, d, m})) -> Empty:
  (+n, h1) = f
  (+q, h2) = h1
  (+c, h3) = h2
  (+z, h4) = h3
  (eq, h5) = h4
  (sq, h6) = h5
  (ex, h7) = h6
  (ez, h8) = h7
  (lt, h9) = h8
  (+ge, sa) = h9
  C.off(k, E.own(v), Empty, C.at_short(B.shift(E.tiles_of(v)), k, u, eu), (%Equal.sym(Nat, k, c, C.stop_at(B.block_of(z), c, B.back(C.in_side(q)), 0n, C.Stop{k, d, m}, sa)) : M.Yes(Nat.is_le(E.own(v), _))
    ge))

def starts(+v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +n0: Nat, +p0: P.Inlet, +du: Duo(v, n0, p0, i), +k: Nat, +d: Game.Rot, +m: Nat, +u: B.Tile, +eu: C.At(B.shift(E.tiles_of(v)), k, u), +c: M.Yes(C.carries(E.site(v), W.item_of(i), C.Stop{k, d, m})), b: CL.Begin(E.tiles_of(v), E.ins_of(v), E.outs_of(v), W.item_of(i), C.Stop{k, d, m})) -> ST.Good(v, i, k, d, m):
  match b:
    case Inl{z}:
      (en, lt) = z
      CO.in_good(v, w, h, g, i, rw, k, d, m, c, ST.entered_by(E.ins_of(v), E.site(v), W.item_of(i), C.Stop{k, d, m}, en))
    case Inr{f}:
      Empty.absurd(ST.Good(v, i, k, d, m), fresh_off(v, i, k, d, m, u, eu, f))

def from_two(+v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +n0: Nat, +p0: P.Inlet, +du: Duo(v, n0, p0, i), +k: Nat, +d: Game.Rot, +m: Nat, +u: B.Tile, +eu: C.At(B.shift(E.tiles_of(v)), k, u), +nv: {C.is_void(B.block_of(u)) == False{} : Bool}, +l: Nat, +o: Game.Rot, +j: Nat, +t: B.Tile, +et: C.At(E.site(v), l, t), +ek: C.At(E.site(v), k, u), +hp: M.Yes(CL.hopped(t, u, E.site(v), W.item_of(i), C.Stop{l, o, j}, k, C.Stop{k, d, m})),
    +ca: M.Yes(C.carries(E.site(v), W.item_of(i), C.Stop{k, d, m})), +cl: M.Yes(C.carries(E.site(v), W.item_of(i), C.Stop{l, o, j})), +nt: {C.is_void(B.block_of(t)) == False{} : Bool}, +cb: M.Yes(C.calm(t, C.Stop{l, o, j})),
    x: Cr.Sort(E.tiles_of(v), E.ins_of(v), E.outs_of(v), l, t), rec: C.At(B.shift(E.tiles_of(v)), l, t) -> {C.is_void(B.block_of(t)) == False{} : Bool} -> ST.Good(v, i, l, o, j)) -> ST.Good(v, i, k, d, m):
  match x:
    case Inl{+ow}:
      CO.raw_step(v, w, h, g, i, rw, k, d, m, l, o, j, u, t, ek, et, carry_at(v, i, C.Stop{k, d, m}, u, ek, ca), carry_at(v, i, C.Stop{l, o, j}, t, et, cl), hp,
        CS.own_found(v, CO.g_laid(v, w, h, g), k, u, ek, C.at_short(B.shift(E.tiles_of(v)), k, u, eu), nv), CS.own_found(v, CO.g_laid(v, w, h, g), l, t, et, C.at_short(B.shift(E.tiles_of(v)), l, t, ow), nt), rec(ow)(nt))
    case Inr{(ge, r)}:
      landed(v, w, h, g, i, rw, n0, p0, du, k, d, m, ca, CW.lands_in(E.tiles_of(v), E.ins_of(v), E.outs_of(v), CO.g_world(v, w, h, g), W.item_of(i), l, o, j, t, et, C.Stop{k, d, m}, u, eu, hp, cb, r))

# From stop b of block t to stop a of block u, a block of the print.
def from_one(+v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +n0: Nat, +p0: P.Inlet, +du: Duo(v, n0, p0, i), +k: Nat, +d: Game.Rot, +m: Nat, +u: B.Tile, +eu: C.At(B.shift(E.tiles_of(v)), k, u), +nv: {C.is_void(B.block_of(u)) == False{} : Bool}, +l: Nat, +o: Game.Rot, +j: Nat, +t: B.Tile, +et: C.At(E.site(v), l, t), +sp: M.Yes(CL.step(E.site(v), W.item_of(i), C.Stop{l, o, j}, C.Stop{k, d, m})), +cb: M.Yes(C.calm(t, C.Stop{l, o, j})),
    x: Cr.Sort(E.tiles_of(v), E.ins_of(v), E.outs_of(v), l, t), rec: C.At(B.shift(E.tiles_of(v)), l, t) -> {C.is_void(B.block_of(t)) == False{} : Bool} -> ST.Good(v, i, l, o, j)) -> ST.Good(v, i, k, d, m):
  +wo = {CO.g_world(v, w, h, g) : C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v))}
  +ek = {C.in_site(E.tiles_of(v), E.ins_of(v), E.outs_of(v), k, u, eu) : C.At(E.site(v), k, u)}
  +hp = {CL.step_hop(E.site(v), W.item_of(i), C.Stop{l, o, j}, C.Stop{k, d, m}, t, u, et, ek, sp) : M.Yes(CL.hopped(t, u, E.site(v), W.item_of(i), C.Stop{l, o, j}, k, C.Stop{k, d, m}))}
  +ca = {CL.step_into(E.site(v), W.item_of(i), C.Stop{l, o, j}, C.Stop{k, d, m}, sp) : M.Yes(C.carries(E.site(v), W.item_of(i), C.Stop{k, d, m}))}
  +cl = {CL.step_from(E.site(v), W.item_of(i), C.Stop{l, o, j}, C.Stop{k, d, m}, sp) : M.Yes(C.carries(E.site(v), W.item_of(i), C.Stop{l, o, j}))}
  +nt = {ST.no_void(t, u, E.site(v), W.item_of(i), l, o, j, k, d, m, hp) : {C.is_void(B.block_of(t)) == False{} : Bool}}
  from_two(v, w, h, g, i, rw, n0, p0, du, k, d, m, u, eu, nv, l, o, j, t, et, ek, hp, ca, cl, nt, cb, x, rec)

def walk(r: +List<C.Stop>, +v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +n0: Nat, +p0: P.Inlet, +du: Duo(v, n0, p0, i), +k: Nat, +d: Game.Rot, +m: Nat, +u: B.Tile, +eu: C.At(B.shift(E.tiles_of(v)), k, u), +nv: {C.is_void(B.block_of(u)) == False{} : Bool}, +c: M.Yes(C.carries(E.site(v), W.item_of(i), C.Stop{k, d, m})), +l: CL.Lives(False{}, C.feeds_here(E.tiles_of(v), E.ins_of(v), E.outs_of(v)), E.site(v), W.item_of(i), C.Stop{k, d, m}, r)) -> ST.Good(v, i, k, d, m):
  match r:
    case Nil{}:
      starts(v, w, h, g, i, rw, n0, p0, du, k, d, m, u, eu, c, CL.begins(E.tiles_of(v), E.ins_of(v), E.outs_of(v), CO.g_world(v, w, h, g), W.item_of(i), C.Stop{k, d, m}, l))
    case Con{C.Stop{+l2, +o, +j}, +r2}:
      +fs = {C.feeds_here(E.tiles_of(v), E.ins_of(v), E.outs_of(v)) : +List<B.Feed>}
      +sp = {CL.live_step(False{}, fs, E.site(v), W.item_of(i), C.Stop{k, d, m}, C.Stop{l2, o, j}, r2, l) : M.Yes(CL.step(E.site(v), W.item_of(i), C.Stop{l2, o, j}, C.Stop{k, d, m}))}
      +re = {CL.live_rest(False{}, fs, E.site(v), W.item_of(i), C.Stop{k, d, m}, C.Stop{l2, o, j}, r2, l) : CL.Lives(False{}, fs, E.site(v), W.item_of(i), C.Stop{l2, o, j}, r2)}
      +cl = {CL.step_from(E.site(v), W.item_of(i), C.Stop{l2, o, j}, C.Stop{k, d, m}, sp) : M.Yes(C.carries(E.site(v), W.item_of(i), C.Stop{l2, o, j}))}
      C.tile_do(List.get(&2, B.Tile, E.site(v), l2), E.site(v), l2, W.item_of(i), {==}, cl, ST.Good(v, i, k, d, m), +t => +et =>
        from_one(v, w, h, g, i, rw, n0, p0, du, k, d, m, u, eu, nv, l2, o, j, t, et, sp, CL.calm_back(r2, fs, E.site(v), W.item_of(i), C.Stop{l2, o, j}, t, et, re), Cr.kind(E.tiles_of(v), E.ins_of(v), E.outs_of(v), CO.g_world(v, w, h, g), l2, t, et),
          +ow => +nt => walk(r2, v, w, h, g, i, rw, n0, p0, du, l2, o, j, t, ow, nt, cl, re)))
