import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Crossed.bend as X
import ./Final.bend as F
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rooms3.bend as R3
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Top.bend as Top
import ./Yield.bend as Y

# The size limits of Flow.bend without its argument NoCross. Flow.bend follows the lists of C.chained,
# which leave the outside belts out and need uncrossed inlets. Here the trails of C.trailed are
# followed: they go through every block of the site and hold for every maker.

# ---- Hops ----

def how_near(+p: B.Tile, +q: B.Tile, -ts: +List<B.Tile>, -item: M.Item, -m: Nat, h: W.How(p, q, ts, item, m), no: W.Yes(C.is_span(B.block_of(p))) -> W.Yes(C.is_span(B.block_of(q))) -> Empty) -> W.Yes(W.meets(p, q)):
  match h:
    case Inl{x}:
      (t, w) = x
      W.meets_l(p, q, t)
    case Inr{Inl{x}}:
      (a, b) = x
      Empty.absurd(W.Yes(W.meets(p, q)), no(a)(b))
    case Inr{Inr{x}}:
      (a, t) = x
      W.meets_l(p, q, t)

def hop_of(+ts: +List<B.Tile>, +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +m: Nat, +v: C.Stop, +ev: {C.at_of(v) == m : Nat}, +t: B.Tile, +et: C.At(ts, m, t), +h: M.Yes(C.hopped(q, t, ts, item, C.Stop{j, d, n1}, m, v))) -> W.How(q, t, ts, item, j):
  W.hop_how(q, t, ts, item, C.Stop{j, d, n1}, v, (%Equal.sym(Nat, C.at_of(v), m, ev) : C.At(ts, _, t) et),
    (%Equal.sym(Nat, C.at_of(v), m, ev) : M.Yes(C.hopped(q, t, ts, item, C.Stop{j, d, n1}, _, v)) h))

# A bridge outside touches no block of the print.
def span_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +h: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), h, t), +m: Nat, +q: B.Tile, +f: C.At(C.ground(tiles, ins, os), m, q), +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), m)), +sp: W.Yes(C.is_span(B.block_of(q))), +y: W.Yes(W.meets(t, q))) -> Empty:
  C.off(m, B.tlen(B.shift(tiles)), Empty, C.at_short(B.shift(tiles), m, q, W.inner(tiles, ins, os, ok, h, t, e, m, q, y, f, PF.or_r(Nat.is_lt(m, B.tlen(B.shift(tiles))), C.is_span(B.block_of(q)), sp))), ge)

def same_over(l: Game.Link, +us: +List<B.Tile>, +ap: W.Yes(B.apart(us)), +j: Nat, +q: B.Tile, +ej: C.At(us, j, q), +k: Nat, +t: B.Tile, +ek: C.At(us, k, t), +a: W.Yes(C.over_link(q, l)), +b: W.Yes(C.over_link(t, l))) -> {j == k : Nat}:
  match l:
    case Game.Link{+x, +y}:
      W.one_index(us, j, k, q, t, x, y, ap, ej, ek, a, b)

def own_apart(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os)) -> W.Yes(B.apart(B.shift(tiles))):
  PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), C.world_apart(tiles, ins, os, wo))

# ---- What stands outside and hands to a block ----

# The belt in front of an inlet.
def Belt(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile) -> Type:
  M.Yes(Nat.is_lt(j, C.low(tiles, ins, os))) & (&n: Nat -> (&p: P.Inlet -> (C.InAt(ins, n, p) & ({C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>} & (&b: B.Block -> (M.Yes(B.is_belt(b)) & {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}))))))

# The belt or bridge that supplies it.
def Back(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile) -> Type:
  M.Yes(Nat.is_le(C.low(tiles, ins, os), j)) & C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, os), C.low(tiles, ins, os), t)

def Post(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile) -> Type:
  W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & (Belt(tiles, ins, os, j, t) | Back(tiles, ins, os, j, t))

def belt_nook(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +b: B.Block, +t: B.Tile, +e: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> {X.nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}:
  X.nook_in(tiles, ins, os, wo, n, p, ep, C.G1{}, b, B.back(C.in_side(p)), None{}, t, e)

# Handing to a block of the print: it covers the cell the outside block belongs to.
def lands_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +item: M.Item, +j: Nat, +q: B.Tile, +m: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), m, t), h: X.Moves(tiles, ins, os, item, j, q, m, t)) -> M.Yes(C.over_link(t, X.nook(tiles, q))) & {C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)) == C.Mover{} : C.Letter}:
  match h:
    case Inl{x}:
      (a, x1) = x
      (o, x2) = x1
      (l, c) = x2
      (o, l)
    case Inr{Inl{x}}:
      (a, r) = x
      (g, b) = a
      C.off(m, B.tlen(B.shift(tiles)), M.Yes(C.over_link(t, X.nook(tiles, q))) & {C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)) == C.Mover{} : C.Letter}, C.at_short(B.shift(tiles), m, t, e), g)
    case Inr{Inr{x}}:
      (n, x1) = x
      (p, x2) = x1
      (ep, x3) = x2
      (cr, x4) = x3
      (hk, x5) = x4
      (nk, x6) = x5
      (a, r) = x6
      (g, b) = a
      C.off(m, B.tlen(B.shift(tiles)), M.Yes(C.over_link(t, X.nook(tiles, q))) & {C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)) == C.Mover{} : C.Letter}, C.at_short(B.shift(tiles), m, t, e), g)

def Into(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -q: B.Tile, -m: Nat, -t: B.Tile) -> Type:
  Post(tiles, ins, os, j, q) & (M.Yes(C.over_link(t, X.nook(tiles, q))) & {C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)) == C.Mover{} : C.Letter})

def into_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +m: Nat, +v: C.Stop, +ev: {C.at_of(v) == m : Nat}, +t: B.Tile, +et: C.At(B.shift(tiles), m, t), +ns: W.Yes(Bool.not(C.is_span(B.block_of(t)))), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, v)),
    +lt: M.Yes(Nat.is_lt(j, C.low(tiles, ins, os))), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ex: {C.ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>}, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), q)) -> Into(tiles, ins, os, j, q, m, t):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+kb, +e) = z1
      ((ge, Inl{(lt, (n, (p, (ep, (ex, (b, (kb, e)))))))}), lands_on(tiles, ins, os, item, j, q, m, t, et, X.moves(tiles, ins, os, wo, item, j, d, n1, q, eq, m, v, ev, t, C.in_site(tiles, ins, os, m, t, et), h, Inl{(lt, (n, (p, (ep, ex))))})))
    case Inr{z}:
      (+b, z1) = z
      (+kb, +e) = z1
      Empty.absurd(Into(tiles, ins, os, j, q, m, t), span_out(tiles, ins, os, ok, m, t, et, j, q, eq, ge, C.far_spans(b, kb, C.in_x(p), C.in_y(p), C.in_side(p), q, e),
        W.meets_swap(q, t, how_near(q, t, C.ground(tiles, ins, os), item, j, hop_of(C.ground(tiles, ins, os), item, j, d, n1, q, m, v, ev, t, C.in_site(tiles, ins, os, m, t, et), h), a => b => Pl.not_yes(C.is_span(B.block_of(t)), ns, b)))))

def into_back(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +m: Nat, +v: C.Stop, +ev: {C.at_of(v) == m : Nat}, +t: B.Tile, +et: C.At(B.shift(tiles), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, v)),
    +hi: M.Yes(Nat.is_le(C.low(tiles, ins, os), j)), su: C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, os), C.low(tiles, ins, os), q)) -> Into(tiles, ins, os, j, q, m, t):
  (+n, z1) = su
  (+p, z2) = z1
  (+ep, z3) = z2
  (+e, z4) = z3
  (+c, z5) = z4
  (+u, z6) = z5
  (+eu, z7) = z6
  (+o, l0) = z7
  +l = {l0 : M.Yes(Nat.is_lt(c, C.low(tiles, ins, os)))}
  ((ge, Inr{(hi, (n, (p, (ep, (e, (c, (u, (eu, (o, l)))))))))}), lands_on(tiles, ins, os, item, j, q, m, t, et, X.moves(tiles, ins, os, wo, item, j, d, n1, q, eq, m, v, ev, t, C.in_site(tiles, ins, os, m, t, et), h, Inr{(hi, (n, (p, (ep, (e, (c, (u, (eu, (o, l)))))))))})))

def into(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +m: Nat, +v: C.Stop, +ev: {C.at_of(v) == m : Nat}, +t: B.Tile, +et: C.At(B.shift(tiles), m, t), +ns: W.Yes(Bool.not(C.is_span(B.block_of(t)))), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, v)),
    x: X.Rest(tiles, ins, os, j, q)) -> Into(tiles, ins, os, j, q, m, t):
  match x:
    case Inl{z}:
      (+lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +ex) = z2
      into_ext(tiles, ins, os, wo, ok, item, j, d, n1, q, eq, ge, m, v, ev, t, et, ns, h, lt, n, p, ep, ex, C.ext_ways(p, B.shift(tiles), q, ex))
    case Inr{Inl{Inl{z}}}:
      Empty.absurd(Into(tiles, ins, os, j, q, m, t), C.own_sink(tiles, ins, os, wo, m, t, et, C.from_out_belt(tiles, ins, os, wo, q, z, item, j, d, n1, m, v, t, C.in_site(tiles, ins, os, m, t, et), h)))
    case Inr{Inl{Inr{z}}}:
      Empty.absurd(Into(tiles, ins, os, j, q, m, t), C.from_void(q, C.ground(tiles, ins, os), os, z, item, j, d, n1, m, v, t, h))
    case Inr{Inr{z}}:
      (+hi, z0) = z
      into_back(tiles, ins, os, wo, item, j, d, n1, q, eq, ge, m, v, ev, t, et, h, hi, z0)

# ---- The ends of trails ----

def inlet_more(+u: P.Inlet, +r: +List<P.Inlet>, +tiles: +List<B.Tile>, +item: M.Item, +x: Nat, +y: Nat, h: W.Yes(S.off_k(tiles, False{}, x, y)) & W.Yes(Nat.is_le(1n, S.item_at(r, item, x, y)))) ->
    W.Yes(S.off_k(tiles, False{}, x, y)) & W.Yes(Nat.is_le(1n, S.item_at(u <> r, item, x, y))):
  match u:
    case P.Inlet{+a, +b, d, +i, q}:
      (o, m) = h
      (o, PF.le_sum(PF.bit(M.same_item(i, item) && S.at_place(a, b, x, y)), S.item_at(r, item, x, y), 1n, Inr{m}))

# An inlet's own place, for its item.
def inlet_item(ps: +List<P.Inlet>, n: Nat, +tiles: +List<B.Tile>, +item: M.Item, +p: P.Inlet, +e: C.InAt(ps, n, p), +s: M.Yes(M.same_item(C.in_item(p), item)), +ok: W.Yes(B.inlets_ok(ps, tiles, B.bounds(tiles)))) ->
    W.Yes(S.off_k(tiles, False{}, C.in_x(p), C.in_y(p))) & W.Yes(Nat.is_le(1n, S.item_at(ps, item, C.in_x(p), C.in_y(p)))):
  match ps n:
    case Nil{} +n:
      Empty.absurd(W.Yes(S.off_k(tiles, False{}, C.in_x(p), C.in_y(p))) & W.Yes(Nat.is_le(1n, 0n)), C.no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r} 0n:
      +g = {B.inlet_at(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d, i, q) : Bool}
      +si = {(%Equal.sym(P.Inlet, P.Inlet{x, y, d, i, q}, p, C.inlet_eq(P.Inlet{x, y, d, i, q}, p, e)) : M.Yes(M.same_item(C.in_item(_), item)) s) : M.Yes(M.same_item(i, item))}
      %C.inlet_eq(P.Inlet{x, y, d, i, q}, p, e) : W.Yes(S.off_k(tiles, False{}, C.in_x(_), C.in_y(_))) & W.Yes(Nat.is_le(1n, S.item_at(P.Inlet{x, y, d, i, q} <> r, item, C.in_x(_), C.in_y(_))))
      (S.spot_off(tiles, 0n, False{}, x, y, S.in_spot(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d, i, q, Pl.and_l(g, B.inlets_ok(r, tiles, B.bounds(tiles)), ok))),
        PF.le_sum(PF.bit(M.same_item(i, item) && S.at_place(x, y, x, y)), S.item_at(r, item, x, y), 1n, Inl{PF.bit_i(M.same_item(i, item) && S.at_place(x, y, x, y), Pl.and_i(M.same_item(i, item), S.at_place(x, y, x, y), si, W.place_self(x, y)))}))
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r} 1n++m:
      inlet_more(P.Inlet{x, y, d, i, q}, r, tiles, item, C.in_x(p), C.in_y(p), inlet_item(r, m, tiles, item, p, e, s, Pl.and_r(B.inlet_at(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d, i, q), B.inlets_ok(r, tiles, B.bounds(tiles)), ok)))

# ---- No crossed inlet beside the one cell ----

def up_edge(+x: Nat, +y: Nat) -> W.Yes(W.edge(x, y, 1n, x, 1n+y)):
  PF.or_r((Nat.is_eq(1n+x, x) || Nat.is_eq(x, Nat.add(x, 1n))) && M.inside(1n+y, y, 1n), (Nat.is_eq(2n+y, y) || Nat.is_eq(1n+y, Nat.add(y, 1n))) && M.inside(x, x, 1n),
    Pl.and_i(Nat.is_eq(2n+y, y) || Nat.is_eq(1n+y, Nat.add(y, 1n)), M.inside(x, x, 1n),
      PF.or_r(Nat.is_eq(2n+y, y), Nat.is_eq(1n+y, Nat.add(y, 1n)), (%Equal.sym(Nat, Nat.add(y, 1n), 1n+y, PF.add_one(y)) : W.Yes(Nat.is_eq(1n+y, _)) C.nat_same(1n+y))), W.self_in(x, 1n, {==})))

def down_edge(+x: Nat, +y: Nat) -> W.Yes(W.edge(x, 1n+y, 1n, x, y)):
  PF.or_r((Nat.is_eq(1n+x, x) || Nat.is_eq(x, Nat.add(x, 1n))) && M.inside(y, 1n+y, 1n), (Nat.is_eq(1n+y, 1n+y) || Nat.is_eq(y, Nat.add(1n+y, 1n))) && M.inside(x, x, 1n),
    Pl.and_i(Nat.is_eq(1n+y, 1n+y) || Nat.is_eq(y, Nat.add(1n+y, 1n)), M.inside(x, x, 1n), PF.or_l(Nat.is_eq(1n+y, 1n+y), Nat.is_eq(y, Nat.add(1n+y, 1n)), C.nat_same(1n+y)), W.self_in(x, 1n, {==})))

def edge_as(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +u: Nat, +w: Nat, h: {a == x : Nat} & {b == y : Nat}, +e: W.Yes(W.edge(a, b, 1n, u, w))) -> W.Yes(W.edge(x, y, 1n, u, w)):
  (+p, +q) = h
  %p : W.Yes(W.edge(_, y, 1n, u, w))
  %q : W.Yes(W.edge(a, _, 1n, u, w))
  e

def beside_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +c: Nat, +tc: B.Tile, +ec: C.At(B.shift(tiles), c, tc), +pc: W.Yes(Bool.not(W.plain(tc))), +x: Nat, +y: Nat, +o: W.Yes(B.covers(tc, 4n+x, 4n+y)), d: Game.Rot, +ot: W.Yes(C.over_link(tk, C.step_link(C.port_cell(x, y), d)))) -> Empty:
  match d:
    case Game.East{}:
      W.lone(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, c, tc, ec, pc, 4n+x, 4n+y, o, edge_as(5n+x, 4n+y, Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 4n+x, 4n+y, W.at_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 5n+x, 4n+y, ot), W.back_edge(4n+x, 4n+y)))
    case Game.North{}:
      W.lone(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, c, tc, ec, pc, 4n+x, 4n+y, o, edge_as(4n+x, 5n+y, Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 4n+x, 4n+y, W.at_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 4n+x, 5n+y, ot), down_edge(4n+x, 4n+y)))
    case Game.West{}:
      W.lone(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, c, tc, ec, pc, 4n+x, 4n+y, o, edge_as(3n+x, 4n+y, Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 4n+x, 4n+y, W.at_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 3n+x, 4n+y, ot), W.next_edge(3n+x, 4n+y)))
    case Game.South{}:
      W.lone(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, c, tc, ec, pc, 4n+x, 4n+y, o, edge_as(4n+x, 3n+y, Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 4n+x, 4n+y, W.at_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 4n+x, 3n+y, ot), up_edge(4n+x, 3n+y)))

def span_not_plain(+t: B.Tile, +h: M.Yes(C.is_span(B.block_of(t)))) -> W.Yes(Bool.not(W.plain(t))):
  Pl.not_i(W.plain(t), z => S.either(PF.sm(t), PF.nd(t), Empty, z, a => W.sm_span(t, a, h), a => W.nd_span(t, a, h)))

# r is the crossed inlet's cell, m the same or one beside it. The block on m is k: it has only
# smelters and nodes around it and is no bridge.
def leap_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +px: Nat, +py: Nat, +r: Game.Link, +m: Game.Link, +el: {r == C.port_cell(px, py) : Game.Link}, x: X.Near(r, m), +ot: W.Yes(C.over_link(tk, m)), +c: Nat, +tc: B.Tile, +ec: C.At(B.shift(tiles), c, tc), +oc: W.Yes(C.over_link(tc, C.port_cell(px, py))), +sp: M.Yes(C.is_span(B.block_of(tc)))) -> Empty:
  match x:
    case Inl{e}:
      +on = {(%el : W.Yes(C.over_link(tk, _)) %e : W.Yes(C.over_link(tk, _)) ot) : W.Yes(C.over_link(tk, C.port_cell(px, py)))}
      Pl.not_yes(C.is_span(B.block_of(tk)), nk, (%W.tile_is(B.shift(tiles), c, k, tk, tc, same_over(C.port_cell(px, py), B.shift(tiles), own_apart(tiles, ins, os, wo), c, tc, ec, k, tk, ek, oc, on), ec, ek) : W.Yes(C.is_span(B.block_of(_))) sp))
    case Inr{y}:
      (+o, e) = y
      beside_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, c, tc, ec, span_not_plain(tc, sp), px, py, oc, o, (%el : W.Yes(C.over_link(tk, C.step_link(_, o))) %e : W.Yes(C.over_link(tk, _)) ot))

def leap_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +n: Nat, +p: P.Inlet, +s: Nat, +cr: X.Cross(tiles, ins, os, n, p, s), +r: Game.Link, +m: Game.Link, +el: {r == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, x: X.Near(r, m), +ot: W.Yes(C.over_link(tk, m)), h: X.Hosted(tiles, ins, os, C.port_cell(C.in_x(p), C.in_y(p)))) -> Empty:
  (+c, h1) = h
  (+tc, hs) = h1
  (+ec, h2) = hs
  (+oc, l0) = h2
  +le = {l0 : {C.letter(c, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)) == C.Mover{} : C.Letter}}
  leap_at(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, C.in_x(p), C.in_y(p), r, m, el, x, ot, c, tc, ec, oc, X.cross_spans(tiles, ins, os, wo, n, p, s, cr, c, tc, (ec, (oc, le))))

# ---- An outside bridge hands to a bridge of the print ----

def beamed(e: B.Entry) -> Bool:
  match e:
    case B.Beamed{b}:
      True{}
    case o:
      False{}

def belt_beam(a: Bool, -b: B.Block) -> {beamed(B.belt_entry(a, b)) == False{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def block_beam(b: B.Block, +al: Bool, +bare: Bool, +fast: Bool, +n: W.Yes(Bool.not(C.is_span(b)))) -> {beamed(B.entry_of(b, al, bare, fast)) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      belt_beam(al, B.Conveyor{})
    case B.Titanium{}:
      belt_beam(al, B.Titanium{})
    case B.Armored{}:
      belt_beam(al, B.Armored{})
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      Empty.absurd({beamed(B.entry_of(B.Bridge{}, al, bare, fast)) == False{} : Bool}, M.clash(n))
    case B.Phase{}:
      Empty.absurd({beamed(B.entry_of(B.Phase{}, al, bare, fast)) == False{} : Bool}, M.clash(n))
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def tile_beam(t: B.Tile, -k: Nat, +s: Game.Rot, +q: Rate.Rate, +n: W.Yes(Bool.not(C.is_span(B.block_of(t))))) -> {beamed(B.entry_kind(Some{B.Spot{k, t}}, s, q)) == False{} : Bool}:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      block_beam(b, P.same_rot(rot, B.back(s)), B.no_link(to), B.fast(q), n)

def in_beam(p: P.Inlet, +us: +List<B.Tile>, +k: Nat, +t: B.Tile, +n: W.Yes(Bool.not(C.is_span(B.block_of(t)))), +f: {C.find_at(us, C.port_cell(C.in_x(p), C.in_y(p)), 0n) == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}) -> {beamed(C.entry_in(us, p)) == False{} : Bool}:
  match p:
    case P.Inlet{+x, +y, +s, i, +q}:
      %Equal.sym(Maybe<&2, B.Spot>, B.find(us, 0n, 4n+x, 4n+y), Some{B.Spot{k, t}}, f) : {beamed(B.entry_kind(_, s, q)) == False{} : Bool}
      tile_beam(t, k, s, q, n)

def BeltFor(-p: P.Inlet, -q: B.Tile) -> Type:
  &b: B.Block -> (M.Yes(B.is_belt(b)) & {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == q : B.Tile})

def belt_view(e: B.Entry, -f: Maybe<&2, B.Spot>, +p: P.Inlet, +q: B.Tile, +ok: M.Yes(C.entry_ok(e, f, C.in_side(p))), +nb: {beamed(e) == False{} : Bool}, +h: {C.ext(e, C.in_x(p), C.in_y(p), C.in_side(p)) == Some{q} : Maybe<&2, B.Tile>}) -> BeltFor(p, q):
  match e:
    case B.Direct{}:
      Empty.absurd(BeltFor(p, q), C.no_some(q, h))
    case B.Pushed{+b}:
      (b, (ok, C.some_eq(C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), q, h)))
    case B.Beamed{b}:
      Empty.absurd(BeltFor(p, q), M.clash(Equal.sym(Bool, True{}, False{}, nb)))

def belt_ways(+p: P.Inlet, +us: +List<B.Tile>, +q: B.Tile, +h: {C.ext_in(us, p) == Some{q} : Maybe<&2, B.Tile>}, +nb: {beamed(C.entry_in(us, p)) == False{} : Bool}) -> BeltFor(p, q):
  belt_view(C.entry_in(us, p), C.find_at(us, C.port_cell(C.in_x(p), C.in_y(p)), 0n), p, q, C.entry_in_ok(p, us), nb, (%C.ext_is(p, us) : {_ == Some{q} : Maybe<&2, B.Tile>}
    h))

# What feeds an inlet.
def Fed(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile) -> Type:
  (M.Yes(Nat.is_lt(j, C.low(tiles, ins, os))) & C.ExtraOf(ins, B.shift(tiles), t)) | Back(tiles, ins, os, j, t)

def ext_nook(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +t: B.Tile, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> {X.nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}:
  match x:
    case Inl{z}:
      (+b, z1) = z
      (kb, +e) = z1
      belt_nook(tiles, ins, os, wo, n, p, ep, b, t, e)
    case Inr{z}:
      (+b, z1) = z
      (kb, +e) = z1
      X.nook_in(tiles, ins, os, wo, n, p, ep, C.G2{}, b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, t, e)

# Outside a block of the print that is no bridge there is no bridge.
def fed_post(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +j: Nat, +t: B.Tile, +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +o: W.Yes(C.over_link(tk, X.nook(tiles, t))), x: Fed(tiles, ins, os, j, t)) -> Post(tiles, ins, os, j, t):
  match x:
    case Inl{z}:
      (+lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +ex) = z2
      +on = {(%ext_nook(tiles, ins, os, wo, n, p, ep, t, C.ext_ways(p, B.shift(tiles), t, ex)) : W.Yes(C.over_link(tk, _)) o) : W.Yes(C.over_link(tk, C.port_cell(C.in_x(p), C.in_y(p))))}
      (ge, Inl{(lt, (n, (p, (ep, (ex, belt_ways(p, B.shift(tiles), t, ex,
        in_beam(p, B.shift(tiles), k, tk, nk, C.found_at(B.shift(tiles), k, tk, C.port_cell(C.in_x(p), C.in_y(p)), ek, on, own_apart(tiles, ins, os, wo)))))))))})
    case Inr{z}:
      (ge, Inr{z})

def TwoFed(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile) -> Type:
  Fed(tiles, ins, os, j, t) & Fed(tiles, ins, os, j, t)

def two_fed(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +j: Nat, +t: B.Tile, x: Fed(tiles, ins, os, j, t)) -> TwoFed(tiles, ins, os, j, t):
  match x:
    case Inl{z}:
      (+lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +ex) = z2
      (Inl{(lt, (n, (p, (ep, ex))))}, Inl{(lt, (n, (p, (ep, ex))))})
    case Inr{z}:
      (+hi, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, z3) = z2
      (+e, z4) = z3
      (+c, z5) = z4
      (+u, z6) = z5
      (+eu, z7) = z6
      (+o, l0) = z7
      +l = {l0 : M.Yes(Nat.is_lt(c, C.low(tiles, ins, os)))}
      (Inr{(hi, (n, (p, (ep, (e, (c, (u, (eu, (o, l)))))))))}, Inr{(hi, (n, (p, (ep, (e, (c, (u, (eu, (o, l)))))))))})

def post_fed2(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile, y: Belt(tiles, ins, os, j, t) | Back(tiles, ins, os, j, t)) -> Fed(tiles, ins, os, j, t):
  match y:
    case Inl{z}:
      (lt, z0) = z
      (n, z1) = z0
      (p, z2) = z1
      (ep, z3) = z2
      (ex, z4) = z3
      Inl{(lt, (n, (p, (ep, ex))))}
    case Inr{z}:
      Inr{z}

def post_fed(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile, x: Post(tiles, ins, os, j, t)) -> Fed(tiles, ins, os, j, t):
  (ge, y) = x
  post_fed2(tiles, ins, os, j, t, y)

def post_solid2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +j: Nat, +t: B.Tile, +h: M.Yes(C.is_void(B.block_of(t))), y: Belt(tiles, ins, os, j, t) | Back(tiles, ins, os, j, t)) -> Empty:
  match y:
    case Inl{z}:
      (lt, z0) = z
      (n, z1) = z0
      (+p, z2) = z1
      (ep, z3) = z2
      (ex, z4) = z3
      (+b, z5) = z4
      (+kb, e) = z5
      C.not_void(C.is_void(B.block_of(t)), C.in_solid(b, kb, C.in_x(p), C.in_y(p), C.in_side(p), t, e), h)
    case Inr{z}:
      (hi, z0) = z
      (n, z1) = z0
      (+p, z2) = z1
      (ep, z3) = z2
      (+e, z4) = z3
      C.not_void(C.is_void(B.block_of(t)), (%e : {C.is_void(B.block_of(_)) == False{} : Bool}
        (%Equal.sym(B.Block, B.block_of(C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(B.shift(tiles), p)))), B.Conveyor{}, C.outside_block(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(B.shift(tiles), p))), B.Conveyor{}, B.back(C.in_side(p)), None{})) : {C.is_void(_) == False{} : Bool}
          {==})), h)

def post_solid(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +j: Nat, +t: B.Tile, x: Post(tiles, ins, os, j, t), +h: M.Yes(C.is_void(B.block_of(t)))) -> Empty:
  (ge, y) = x
  post_solid2(tiles, ins, os, j, t, h, y)

# ---- A block of the print that hands outside ----

def Pushed(+tiles: +List<B.Tile>, +q: B.Tile, +t: B.Tile) -> Data:
  M.Both(M.Yes(B.stack_block(B.block_of(q))), M.Yes(C.over_link(q, X.nook(tiles, t))))

def push_nook(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +b: B.Block, +q: B.Tile, +t: B.Tile, +e: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, x: C.Pushes(q, C.in_x(p), C.in_y(p), C.G1{})) -> Pushed(tiles, q, t):
  (g, r) = x
  (st, o) = r
  (st, (%Equal.sym(Game.Link, X.nook(tiles, t), C.port_cell(C.in_x(p), C.in_y(p)), belt_nook(tiles, ins, os, wo, n, p, ep, b, t, e)) : M.Yes(C.over_link(q, _))
    o))

def own_post2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, u)), +eo: C.At(B.shift(tiles), j, q), y: Belt(tiles, ins, os, m, t) | Back(tiles, ins, os, m, t)) -> Pushed(tiles, q, t):
  match y:
    case Inl{z}:
      (lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, z3) = z2
      (ex, z4) = z3
      (+b, z5) = z4
      (+kb, +e) = z5
      push_nook(tiles, ins, os, wo, n, p, ep, b, q, t, e, X.pushed_over(tiles, ins, os, wo, item, j, d, n1, q, eo, m, u, ev, t, et, n, p, ep, b, kb, e, h))
    case Inr{z}:
      (hi, su) = z
      Empty.absurd(Pushed(tiles, q, t), C.own_supply(tiles, ins, os, wo, j, q, eo, t, su, item, d, n1, m, u, et, ev, h))

def own_post(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, u)), +eo: C.At(B.shift(tiles), j, q), x: Post(tiles, ins, os, m, t)) -> Pushed(tiles, q, t):
  (ge, y) = x
  own_post2(tiles, ins, os, wo, item, j, d, n1, q, eq, m, u, ev, t, et, h, eo, y)

def lets_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u)), +eo: C.At(B.shift(tiles), j, q), +n0: Nat, +o: P.Outlet, +oo: C.OutAt(os, n0, o), +g: C.Gap, +b0: B.Block, +one: {B.size(b0) == 1n : Nat}, +nu: M.Yes(Bool.not(C.is_unloader(b0))), +ns: {C.is_span(b0) == False{} : Bool},
    +qe: {B.outside(b0, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) == t : B.Tile}) -> M.Yes(C.leaves(os, C.ground(tiles, ins, os), C.Stop{j, d, n1})):
  +z = {B.outside(b0, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) : B.Tile}
  X.let_leaves(tiles, ins, os, wo, j, d, n1, q, eo, n0, o, oo, C.let_go(tiles, C.ground(tiles, ins, os), j, q, eo, C.out_x(o), C.out_y(o), C.out_side(o), g, b0, C.out_side(o), one, nu, M.Silicon{}, d, C.looks(tiles, ins, os, C.out_x(o), C.out_y(o), C.out_side(o), C.stand_out(tiles, ins, os, wo, n0, o, oo)),
    C.touch_ways(q, z, C.ground(tiles, ins, os), M.Silicon{}, j, d, n1, m, u, (%Equal.sym(B.Tile, z, t, qe) : C.At(C.ground(tiles, ins, os), m, _)
      et), ev, (%Equal.sym(B.Block, B.block_of(z), b0, C.outside_block(C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), b0, C.out_side(o), None{})) : {C.is_span(_) == False{} : Bool}
        ns), (%Equal.sym(B.Tile, z, t, qe) : M.Yes(C.hopped(q, _, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u))
      h))))

def own_dead(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u)), +eo: C.At(B.shift(tiles), j, q), x: X.Dead(os, C.ground(tiles, ins, os), t)) -> M.Yes(C.leaves(os, C.ground(tiles, ins, os), C.Stop{j, d, n1})):
  match x:
    case Inl{z}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+eu, z3) = z2
      (+e, z4) = z3
      lets_out(tiles, ins, os, wo, j, d, n1, q, eq, m, u, ev, t, et, h, eo, n0, o, eu, C.G1{}, B.Conveyor{}, {==}, {==}, {==}, X.belt_is(o, t, e))
    case Inr{z}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eu, e) = z3
      lets_out(tiles, ins, os, wo, j, d, n1, q, eq, m, u, ev, t, et, h, eo, n0, o, eu, g, B.Void{}, {==}, {==}, {==}, X.void_is(o, g, t, e))

def Outward(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -j: Nat, -d: Game.Rot, -n1: Nat, +q: B.Tile, -m: Nat, +t: B.Tile) -> Type:
  M.Yes(C.leaves(os, C.ground(tiles, ins, os), C.Stop{j, d, n1})) | (Post(tiles, ins, os, m, t) & Pushed(tiles, q, t))

def own_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u)), +eo: C.At(B.shift(tiles), j, q), +nq: W.Yes(Bool.not(C.is_span(B.block_of(q)))), +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), m)),
    +lt: M.Yes(Nat.is_lt(m, C.low(tiles, ins, os))), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ex: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Outward(tiles, ins, os, j, d, n1, q, m, t):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+kb, +e) = z1
      Inr{((ge, Inl{(lt, (n, (p, (ep, (ex, (b, (kb, e)))))))}), push_nook(tiles, ins, os, wo, n, p, ep, b, q, t, e, X.pushed_over(tiles, ins, os, wo, M.Silicon{}, j, d, n1, q, eo, m, u, ev, t, et, n, p, ep, b, kb, e, h)))}
    case Inr{z}:
      (+b, z1) = z
      (+kb, +e) = z1
      Empty.absurd(Outward(tiles, ins, os, j, d, n1, q, m, t), span_out(tiles, ins, os, ok, j, q, eo, m, t, et, ge, C.far_spans(b, kb, C.in_x(p), C.in_y(p), C.in_side(p), t, e),
        how_near(q, t, C.ground(tiles, ins, os), M.Silicon{}, j, hop_of(C.ground(tiles, ins, os), M.Silicon{}, j, d, n1, q, m, u, ev, t, et, h), a => b2 => Pl.not_yes(C.is_span(B.block_of(q)), nq, a))))

def own_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u)), +eo: C.At(B.shift(tiles), j, q), +nq: W.Yes(Bool.not(C.is_span(B.block_of(q)))), +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), m)), x: X.Rest(tiles, ins, os, m, t)) -> Outward(tiles, ins, os, j, d, n1, q, m, t):
  match x:
    case Inl{z}:
      (+lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +ex) = z2
      own_ext(tiles, ins, os, wo, ok, j, d, n1, q, eq, m, u, ev, t, et, h, eo, nq, ge, lt, n, p, ep, ex, C.ext_ways(p, B.shift(tiles), t, ex))
    case Inr{Inl{z}}:
      Inl{own_dead(tiles, ins, os, wo, j, d, n1, q, eq, m, u, ev, t, et, h, eo, z)}
    case Inr{Inr{z}}:
      (hi, su) = z
      Empty.absurd(Outward(tiles, ins, os, j, d, n1, q, m, t), C.own_supply(tiles, ins, os, wo, j, q, eo, t, su, M.Silicon{}, d, n1, m, u, et, ev, h))

# ---- Where a trail stands ----

# At smelter i, at its one block k, or outside at a port that k covers.
def Here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -k: Nat, +tk: B.Tile, -j: Nat, +t: B.Tile) -> Type:
  ({j == i : Nat} | {j == k : Nat}) | (Post(tiles, ins, os, j, t) & W.Yes(C.over_link(tk, X.nook(tiles, t))))

def up_at(+tiles: +List<B.Tile>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(tiles), i, ti), +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +j: Nat, +t: B.Tile, +e: {j == i : Nat}, +et: C.At(C.ground(tiles, ins, os), j, t)) -> C.At(B.shift(tiles), j, t):
  %Equal.sym(Nat, j, i, e) : C.At(B.shift(tiles), _, t)
  %W.tile_is(C.ground(tiles, ins, os), i, j, t, ti, Equal.sym(Nat, j, i, e), W.up_tile(tiles, ins, os, i, ti, ei), et) : C.At(B.shift(tiles), i, _)
  ei

def same_at(+tiles: +List<B.Tile>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(tiles), i, ti), +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +j: Nat, +t: B.Tile, +e: {j == i : Nat}, +et: C.At(C.ground(tiles, ins, os), j, t)) -> {t == ti : B.Tile}:
  W.tile_is(C.ground(tiles, ins, os), j, i, ti, t, e, et, W.up_tile(tiles, ins, os, i, ti, ei))

def sm_letter(b: B.Block, +s: M.Yes(PF.smelts(b))) -> {C.block_letter(b) == C.Oven{} : C.Letter}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({C.block_letter(B.Node{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Conveyor{}:
      Empty.absurd({C.block_letter(B.Conveyor{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Titanium{}:
      Empty.absurd({C.block_letter(B.Titanium{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Armored{}:
      Empty.absurd({C.block_letter(B.Armored{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Plastanium{}:
      Empty.absurd({C.block_letter(B.Plastanium{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Junction{}:
      Empty.absurd({C.block_letter(B.Junction{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Bridge{}:
      Empty.absurd({C.block_letter(B.Bridge{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Phase{}:
      Empty.absurd({C.block_letter(B.Phase{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Sorter{}:
      Empty.absurd({C.block_letter(B.Sorter{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Inverted{}:
      Empty.absurd({C.block_letter(B.Inverted{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Router{}:
      Empty.absurd({C.block_letter(B.Router{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Distributor{}:
      Empty.absurd({C.block_letter(B.Distributor{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Overflow{}:
      Empty.absurd({C.block_letter(B.Overflow{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Underflow{}:
      Empty.absurd({C.block_letter(B.Underflow{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Unloader{}:
      Empty.absurd({C.block_letter(B.Unloader{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Driver{}:
      Empty.absurd({C.block_letter(B.Driver{}) == C.Oven{} : C.Letter}, M.clash(s))
    case B.Void{}:
      Empty.absurd({C.block_letter(B.Void{}) == C.Oven{} : C.Letter}, M.clash(s))

def sm_flat(+t: B.Tile, +s: W.Yes(PF.sm(t))) -> W.Yes(Bool.not(C.is_span(B.block_of(t)))):
  Pl.not_i(C.is_span(B.block_of(t)), h => W.sm_span(t, s, h))

# A smelter takes nothing from outside.
def oven_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +m: Nat, +t: B.Tile, +eo: C.At(B.shift(tiles), m, t), +s: W.Yes(PF.sm(t)), -j: Nat, -q: B.Tile, x: Into(tiles, ins, os, j, q, m, t)) -> Empty:
  (po, r) = x
  (o, e) = r
  M.clash(Equal.trans(Bool, False{}, C.is_mover(C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os))), True{}, Equal.cong(C.Letter, Bool, z => C.is_mover(z), C.Oven{}, C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)),
    Equal.sym(C.Letter, C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)), C.Oven{}, Equal.trans(C.Letter, C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)), C.block_letter(B.block_of(t)), C.Oven{}, C.own_letter(tiles, ins, os, m, t, eo), sm_letter(B.block_of(t), s)))),
    Equal.cong(C.Letter, Bool, z => C.is_mover(z), C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)), C.Mover{}, e)))

def own_in(+tiles: +List<B.Tile>, +j: Nat, +q: B.Tile, +eo: C.At(B.shift(tiles), j, q)) -> W.Yes(W.inside(j, B.tlen(B.shift(tiles)), q)):
  PF.or_l(Nat.is_lt(j, B.tlen(B.shift(tiles))), C.is_span(B.block_of(q)), C.at_short(B.shift(tiles), j, q, eo))

# ---- The coal and the sand, backwards ----

def Tapped(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -tk: B.Tile, -item: M.Item) -> Type:
  W.Taps(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, tk, item)

def Came(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -k: Nat, +tk: B.Tile, +item: M.Item, -j: Nat, +q: B.Tile) -> Type:
  Here(tiles, ins, os, i, k, tk, j, q) | Tapped(tiles, ins, os, i, tk, item)

# What hands to smelter i is k.
def from_i(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +r: W.Yes(H.raw(item)), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, u)), +e: {m == i : Nat}, x: X.Sort(tiles, ins, os, j, q)) -> {j == k : Nat}:
  match x:
    case Inl{+eo}:
      W.raw_i(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, k, ti, tk, W.up_tile(tiles, ins, os, i, ti, ei), W.up_tile(tiles, ins, os, k, tk, ek), si, nk, W.alone_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), W.hush_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), item, r, j, q, eq, own_in(tiles, j, q, eo),
        (%same_at(tiles, i, ti, ei, ins, os, m, t, e, et) : W.How(q, _, C.ground(tiles, ins, os), item, j) hop_of(C.ground(tiles, ins, os), item, j, d, n1, q, m, u, ev, t, et, h)))
    case Inr{z}:
      (+ge, y) = z
      +eo = {up_at(tiles, i, ti, ei, ins, os, m, t, e, et) : C.At(B.shift(tiles), m, t)}
      +st = {(%Equal.sym(B.Tile, t, ti, same_at(tiles, i, ti, ei, ins, os, m, t, e, et)) : W.Yes(PF.sm(_)) si) : W.Yes(PF.sm(t))}
      Empty.absurd({j == k : Nat}, oven_no(tiles, ins, os, m, t, eo, st, j, q, into(tiles, ins, os, wo, ok, item, j, d, n1, q, eq, ge, m, u, ev, t, eo, sm_flat(t, st), h, y)))

def at_stop(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -k: Nat, +tk: B.Tile, +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, x: W.AtIn(i, k, C.Stop{j, d, n1}) | W.Taps(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, tk, item)) -> Came(tiles, ins, os, i, k, tk, item, j, q):
  match x:
    case Inl{y}:
      Inl{Inl{y}}
    case Inr{y}:
      Inr{y}

def into_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -k: Nat, +tk: B.Tile, +item: M.Item, -j: Nat, +q: B.Tile, -m: Nat, +t: B.Tile, +e: {t == tk : B.Tile}, x: Into(tiles, ins, os, j, q, m, t)) -> Came(tiles, ins, os, i, k, tk, item, j, q):
  (po, r) = x
  (o, c) = r
  Inl{Inr{(po, (%e : W.Yes(C.over_link(_, X.nook(tiles, q))) o))}}

def from_k(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +r: W.Yes(H.raw(item)), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, u)), +e: {m == k : Nat}, x: X.Sort(tiles, ins, os, j, q)) -> Came(tiles, ins, os, i, k, tk, item, j, q):
  match x:
    case Inl{+eo}:
      at_stop(tiles, ins, os, i, k, tk, item, j, d, n1, q, W.raw_k(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, k, ti, tk, W.up_tile(tiles, ins, os, i, ti, ei), W.up_tile(tiles, ins, os, k, tk, ek), si, nk, W.alone_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), W.hush_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), item, r, C.Stop{j, d, n1}, q, eq, own_in(tiles, j, q, eo),
        (%same_at(tiles, k, tk, ek, ins, os, m, t, e, et) : W.How(q, _, C.ground(tiles, ins, os), item, j) hop_of(C.ground(tiles, ins, os), item, j, d, n1, q, m, u, ev, t, et, h))))
    case Inr{z}:
      (+ge, y) = z
      +eo = {up_at(tiles, k, tk, ek, ins, os, m, t, e, et) : C.At(B.shift(tiles), m, t)}
      +s = {same_at(tiles, k, tk, ek, ins, os, m, t, e, et) : {t == tk : B.Tile}}
      into_here(tiles, ins, os, i, k, tk, item, j, q, m, t, s, into(tiles, ins, os, wo, ok, item, j, d, n1, q, eq, ge, m, u, ev, t, eo, (%Equal.sym(B.Tile, t, tk, s) : W.Yes(Bool.not(C.is_span(B.block_of(_)))) nk), h, y))

def push_k(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +j: Nat, +q: B.Tile, +eo: C.At(B.shift(tiles), j, q), +t: B.Tile, +ot: W.Yes(C.over_link(tk, X.nook(tiles, t))), x: Pushed(tiles, q, t)) -> {j == k : Nat}:
  (st, o) = x
  same_over(X.nook(tiles, t), B.shift(tiles), own_apart(tiles, ins, os, wo), j, q, eo, k, tk, ek, o, ot)

# Handed on outside: still at the same port, or the inlet beside k is crossed, which can't be.
def moved(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +j: Nat, +q: B.Tile, +m: Nat, +t: B.Tile, +gm: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), m)), +ot: W.Yes(C.over_link(tk, X.nook(tiles, t))), h: X.Moves(tiles, ins, os, item, j, q, m, t)) -> W.Yes(C.over_link(tk, X.nook(tiles, q))):
  match h:
    case Inl{x}:
      (a2, x1) = x
      C.off(m, B.tlen(B.shift(tiles)), W.Yes(C.over_link(tk, X.nook(tiles, q))), C.at_short(B.shift(tiles), m, t, a2), gm)
    case Inr{Inl{x}}:
      (a2, r) = x
      (+e, b) = r
      %e : W.Yes(C.over_link(tk, _))
      ot
    case Inr{Inr{x}}:
      (+n, x1) = x
      (+p, x2) = x1
      (+ep, x3) = x2
      (+cr, x4) = x3
      (+hk, x5) = x4
      (+np, x6) = x5
      (a2, near) = x6
      Empty.absurd(W.Yes(C.over_link(tk, X.nook(tiles, q))), leap_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, n, p, j, (ep, (cr, hk)), X.nook(tiles, q), X.nook(tiles, t), np, near, ot, X.host_in(tiles, ins, os, wo, n, p, ep, C.port_cell(C.in_x(p), C.in_y(p)), {==})))

def fed_back(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, u)), +gj: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +gm: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), m)), +ot: W.Yes(C.over_link(tk, X.nook(tiles, t))), x: TwoFed(tiles, ins, os, j, q)) -> Came(tiles, ins, os, i, k, tk, item, j, q):
  (a2, b2) = x
  +o = {moved(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, j, q, m, t, gm, ot, X.moves(tiles, ins, os, wo, item, j, d, n1, q, eq, m, u, ev, t, et, h, a2)) : W.Yes(C.over_link(tk, X.nook(tiles, q)))}
  Inl{Inr{(fed_post(tiles, ins, os, wo, k, tk, ek, nk, j, q, gj, o, b2), o)}}

def post_ge(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile, x: Post(tiles, ins, os, j, t)) -> W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)):
  (ge, y) = x
  ge

def from_post(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, u)), +gm: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), m)), po: Post(tiles, ins, os, m, t), +ot: W.Yes(C.over_link(tk, X.nook(tiles, t))), x: X.Sort(tiles, ins, os, j, q)) -> Came(tiles, ins, os, i, k, tk, item, j, q):
  match x:
    case Inl{+eo}:
      Inl{Inl{Inr{push_k(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, j, q, eo, t, ot, own_post(tiles, ins, os, wo, item, j, d, n1, q, eq, m, u, ev, t, et, h, eo, po))}}}
    case Inr{(+ge, Inl{z})}:
      fed_back(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, j, d, n1, q, eq, m, u, ev, t, et, h, ge, gm, ot, two_fed(tiles, ins, os, j, q, Inl{z}))
    case Inr{(+ge, Inr{Inl{Inl{z}}})}:
      Empty.absurd(Came(tiles, ins, os, i, k, tk, item, j, q), post_solid(tiles, ins, os, m, t, po, C.from_out_belt(tiles, ins, os, wo, q, z, item, j, d, n1, m, u, t, et, h)))
    case Inr{(+ge, Inr{Inl{Inr{z}}})}:
      Empty.absurd(Came(tiles, ins, os, i, k, tk, item, j, q), C.from_void(q, C.ground(tiles, ins, os), os, z, item, j, d, n1, m, u, t, h))
    case Inr{(+ge, Inr{Inr{z}})}:
      fed_back(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, j, d, n1, q, eq, m, u, ev, t, et, h, ge, gm, ot, two_fed(tiles, ins, os, j, q, Inr{z}))

def TwoPost(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile) -> Type:
  W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Post(tiles, ins, os, j, t)

def post_two(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -j: Nat, -t: B.Tile, x: Post(tiles, ins, os, j, t)) -> TwoPost(tiles, ins, os, j, t):
  (+ge, y) = x
  (ge, (ge, y))

def from_two(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, u)), x: TwoPost(tiles, ins, os, m, t), +ot: W.Yes(C.over_link(tk, X.nook(tiles, t))), s: X.Sort(tiles, ins, os, j, q)) -> Came(tiles, ins, os, i, k, tk, item, j, q):
  (+gm, po) = x
  from_post(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, j, d, n1, q, eq, m, u, ev, t, et, h, gm, po, ot, s)

def back_step(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +r: W.Yes(H.raw(item)), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, m, u)), x: Here(tiles, ins, os, i, k, tk, m, t), s: X.Sort(tiles, ins, os, j, q)) -> Came(tiles, ins, os, i, k, tk, item, j, q):
  match x:
    case Inl{Inl{+e}}:
      Inl{Inl{Inr{from_i(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, r, j, d, n1, q, eq, m, u, ev, t, et, h, e, s)}}}
    case Inl{Inr{+e}}:
      from_k(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, r, j, d, n1, q, eq, m, u, ev, t, et, h, e, s)
    case Inr{z}:
      (po, o0) = z
      from_two(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, j, d, n1, q, eq, m, u, ev, t, et, h, post_two(tiles, ins, os, m, t, po), o0, s)

def SourceK(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +i: Nat, +tk: B.Tile, +cx: Nat, +cy: Nat, +item: M.Item) -> Type:
  W.Source(tiles, ins, os, i, tk, cx, cy, item)

def port_two(-tiles: +List<B.Tile>, -tk: B.Tile, -many: Nat -> Nat -> Nat, +x: Nat, +y: Nat, +c: W.Yes(B.covers(tk, 4n+x, 4n+y)), h: W.Yes(S.off_k(tiles, False{}, x, y)) & W.Yes(Nat.is_le(1n, many(x)(y)))) -> W.Port(tiles, tk, many):
  (o, m) = h
  (x, (y, (c, (o, m))))

def fresh_far(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +m: Nat, +t: B.Tile, +ei: C.At(B.shift(tiles), m, t), +j: Nat, +e: {j == m : Nat}, +c: Nat, +f: {j == c : Nat}, +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), c))) -> Empty:
  C.off(c, B.tlen(B.shift(tiles)), Empty, (%f : W.Yes(Nat.is_lt(_, B.tlen(B.shift(tiles)))) %Equal.sym(Nat, j, m, e) : W.Yes(Nat.is_lt(_, B.tlen(B.shift(tiles)))) C.at_short(B.shift(tiles), m, t, ei)), ge)

def fresh_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), j, t), +n: Nat, +p: P.Inlet, +c: Nat, +q: B.Tile, +ep: C.InAt(ins, n, p), +sa: M.Yes(M.same_item(C.in_item(p), item)), +ex: {C.ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>}, +eq: C.At(C.ground(tiles, ins, os), c, q), +ge: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), c)), +f: {j == c : Nat}, x: Here(tiles, ins, os, i, k, tk, j, t)) -> SourceK(tiles, ins, os, i, tk, cx, cy, item):
  match x:
    case Inl{Inl{+e}}:
      Empty.absurd(SourceK(tiles, ins, os, i, tk, cx, cy, item), fresh_far(tiles, ins, os, i, ti, ei, j, e, c, f, ge))
    case Inl{Inr{+e}}:
      Empty.absurd(SourceK(tiles, ins, os, i, tk, cx, cy, item), fresh_far(tiles, ins, os, k, tk, ek, j, e, c, f, ge))
    case Inr{z}:
      (po, o0) = z
      Inl{W.port_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, x1 => y1 => S.item_at(ins, item, x1, y1), port_two(tiles, tk, x1 => y1 => S.item_at(ins, item, x1, y1), C.in_x(p), C.in_y(p), (%ext_nook(tiles, ins, os, wo, n, p, ep, q, C.ext_ways(p, B.shift(tiles), q, ex)) : W.Yes(C.over_link(tk, _))
        %W.tile_is(C.ground(tiles, ins, os), j, c, q, t, f, et, eq) : W.Yes(C.over_link(tk, X.nook(tiles, _))) o0), inlet_item(ins, n, tiles, item, p, ep, sa, ok)))}

def end_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, x: Here(tiles, ins, os, i, k, tk, j, t), +en: M.Yes(C.enters(ins, C.ground(tiles, ins, os), item, C.Stop{j, d, n1})), +lt: M.Yes(Nat.is_lt(j, B.tlen(B.shift(tiles))))) -> SourceK(tiles, ins, os, i, tk, cx, cy, item):
  match x:
    case Inl{o}:
      Inl{W.source_at(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, item, C.Stop{j, d, n1}, o, en)}
    case Inr{y}:
      (po, o0) = y
      C.off(j, B.tlen(B.shift(tiles)), SourceK(tiles, ins, os, i, tk, cx, cy, item), lt, post_ge(tiles, ins, os, j, t, po))

def back_end(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), j, t), b: C.Begin(tiles, ins, os, item, C.Stop{j, d, n1}), x: Here(tiles, ins, os, i, k, tk, j, t)) -> SourceK(tiles, ins, os, i, tk, cx, cy, item):
  match b:
    case Inl{z}:
      (+en, l0) = z
      end_own(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, j, d, n1, t, x, en, l0)
    case Inr{z}:
      (+n, z1) = z
      (+p, z2) = z1
      (+c, z3) = z2
      (+q, z4) = z3
      (+ep, z5) = z4
      (+sa, z6) = z5
      (+ex, z7) = z6
      (+eq, z8) = z7
      (lo, z9) = z8
      (+ge, st) = z9
      fresh_here(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, j, d, n1, t, et, n, p, c, q, ep, sa, ex, eq, ge, C.stop_at(B.block_of(q), c, B.back(C.in_side(p)), 0n, C.Stop{j, d, n1}, st), x)

def back_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +j: Nat, +q: B.Tile, x: Came(tiles, ins, os, i, k, tk, item, j, q), go: Here(tiles, ins, os, i, k, tk, j, q) -> SourceK(tiles, ins, os, i, tk, cx, cy, item)) -> SourceK(tiles, ins, os, i, tk, cx, cy, item):
  match x:
    case Inl{z}:
      go(z)
    case Inr{z}:
      Inr{z}

def back_walk(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +item: M.Item, +rw: W.Yes(H.raw(item)), +m: Nat, +d2: Game.Rot, +n2: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), x: Here(tiles, ins, os, i, k, tk, m, t), +lv: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), item, C.Stop{m, d2, n2}, r)) -> SourceK(tiles, ins, os, i, tk, cx, cy, item):
  match r:
    case Nil{}:
      back_end(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, m, d2, n2, t, et, C.begins(tiles, ins, os, wo, item, C.Stop{m, d2, n2}, lv), x)
    case Con{C.Stop{+j, +d, +n1}, +r1}:
      +u = {C.Stop{m, d2, n2} : C.Stop}
      +b = {C.Stop{j, d, n1} : C.Stop}
      +h = {C.live_step(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), item, u, b, r1, lv) : M.Yes(C.step(C.ground(tiles, ins, os), item, b, u))}
      +lb = {C.live_rest(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), item, u, b, r1, lv) : C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), item, b, r1)}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, os), j), C.ground(tiles, ins, os), j, item, {==}, C.step_from(C.ground(tiles, ins, os), item, b, u, h), SourceK(tiles, ins, os, i, tk, cx, cy, item), +q => +eq =>
        back_on(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, j, q, back_step(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, rw, j, d, n1, q, eq, m, u, {==}, t, et, C.step_hop(C.ground(tiles, ins, os), item, b, u, q, t, eq, et, h), x, X.kind(tiles, ins, os, wo, j, q, eq)),
          z => back_walk(r1, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, item, rw, j, d, n1, q, eq, z, lb)))

# ---- The silicon, forwards ----

def NodeAt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -j: Nat) -> Type:
  &t: B.Tile -> (C.At(C.ground(tiles, ins, os), j, t) & W.Yes(PF.nd(t)))

def Exit(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -tk: B.Tile) -> Type:
  W.Port(tiles, tk, x => y => S.outs_at(os, x, y)) | W.Press(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, tk)

def Goes(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -k: Nat, +tk: B.Tile, -j: Nat, +t: B.Tile) -> Type:
  (Here(tiles, ins, os, i, k, tk, j, t) | NodeAt(tiles, ins, os, j)) | Exit(tiles, ins, os, i, tk)

def outlet_more(+w: P.Outlet, +r: +List<P.Outlet>, +tiles: +List<B.Tile>, +x: Nat, +y: Nat, h: W.Yes(S.off_k(tiles, False{}, x, y)) & W.Yes(Nat.is_le(1n, S.outs_at(r, x, y)))) ->
    W.Yes(S.off_k(tiles, False{}, x, y)) & W.Yes(Nat.is_le(1n, S.outs_at(w <> r, x, y))):
  match w:
    case P.Outlet{+a, +b, d}:
      (o, m) = h
      (o, PF.le_sum(PF.bit(S.at_place(a, b, x, y)), S.outs_at(r, x, y), 1n, Inr{m}))

def outlet_item(ps: +List<P.Outlet>, n: Nat, +tiles: +List<B.Tile>, +o: P.Outlet, +e: C.OutAt(ps, n, o), +ok: W.Yes(B.outlets_ok(ps, tiles, B.bounds(tiles)))) ->
    W.Yes(S.off_k(tiles, False{}, C.out_x(o), C.out_y(o))) & W.Yes(Nat.is_le(1n, S.outs_at(ps, C.out_x(o), C.out_y(o)))):
  match ps n:
    case Nil{} +n:
      Empty.absurd(W.Yes(S.off_k(tiles, False{}, C.out_x(o), C.out_y(o))) & W.Yes(Nat.is_le(1n, 0n)), C.no_out(n, o, e))
    case Con{P.Outlet{+x, +y, +d}, +r} 0n:
      +g = {B.outlet_at(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d) : Bool}
      %C.outlet_eq(P.Outlet{x, y, d}, o, e) : W.Yes(S.off_k(tiles, False{}, C.out_x(_), C.out_y(_))) & W.Yes(Nat.is_le(1n, S.outs_at(P.Outlet{x, y, d} <> r, C.out_x(_), C.out_y(_))))
      (S.spot_off(tiles, 0n, False{}, x, y, S.out_spot(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d, Pl.and_l(g, B.outlets_ok(r, tiles, B.bounds(tiles)), ok))),
        PF.le_sum(PF.bit(S.at_place(x, y, x, y)), S.outs_at(r, x, y), 1n, Inl{PF.bit_i(S.at_place(x, y, x, y), W.place_self(x, y))}))
    case Con{P.Outlet{+x, +y, +d}, +r} 1n++m:
      outlet_more(P.Outlet{x, y, d}, r, tiles, C.out_x(o), C.out_y(o), outlet_item(r, m, tiles, o, e, Pl.and_r(B.outlet_at(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d), B.outlets_ok(r, tiles, B.bounds(tiles)), ok)))

def out_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +n: Nat, +o: P.Outlet, +eo: C.OutAt(os, n, o), +tk: B.Tile, -t: B.Tile, +e: {X.nook(tiles, t) == C.port_cell(C.out_x(o), C.out_y(o)) : Game.Link}, +c: W.Yes(C.over_link(tk, X.nook(tiles, t)))) -> W.Port(tiles, tk, x => y => S.outs_at(os, x, y)):
  port_two(tiles, tk, x => y => S.outs_at(os, x, y), C.out_x(o), C.out_y(o), (%e : W.Yes(C.over_link(tk, _)) c), outlet_item(os, n, tiles, o, eo, ov))

# An outside belt or sink at a cell that k covers shows an outlet there.
def dead_port(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +tk: B.Tile, +t: B.Tile, +c: W.Yes(C.over_link(tk, X.nook(tiles, t))), x: X.Dead(os, C.ground(tiles, ins, os), t)) -> W.Port(tiles, tk, x => y => S.outs_at(os, x, y)):
  match x:
    case Inl{z}:
      (+n, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+e, z4) = z3
      out_here(tiles, ins, os, ov, n, o, eo, tk, t, X.nook_out(tiles, ins, os, wo, n, o, eo, C.G1{}, B.Conveyor{}, C.out_side(o), None{}, t, X.belt_is(o, t, e)), c)
    case Inr{z}:
      (+n, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, e) = z3
      out_here(tiles, ins, os, ov, n, o, eo, tk, t, X.nook_out(tiles, ins, os, wo, n, o, eo, g, B.Void{}, C.out_side(o), None{}, t, X.void_is(o, g, t, e)), c)

def flat_as(+q: B.Tile, +t: B.Tile, +e: {q == t : B.Tile}, +n: W.Yes(Bool.not(C.is_span(B.block_of(t))))) -> W.Yes(Bool.not(C.is_span(B.block_of(q)))):
  %Equal.sym(B.Tile, q, t, e) : W.Yes(Bool.not(C.is_span(B.block_of(_))))
  n

def how_as(-ts: +List<B.Tile>, -j: Nat, -m: Nat, -q: B.Tile, -p: B.Tile, -t: B.Tile, +e: {j == m : Nat}, +f: {q == p : B.Tile}, h: W.How(q, t, ts, M.Silicon{}, j)) -> W.How(p, t, ts, M.Silicon{}, m):
  %f : W.How(_, t, ts, M.Silicon{}, m)
  %e : W.How(q, t, ts, M.Silicon{}, _)
  h

# What takes from smelter i is k.
def out_i(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, -m: Nat, +t: B.Tile, +e: {j == i : Nat}, +s: {q == ti : B.Tile}, x: Outward(tiles, ins, os, j, d, n1, q, m, t)) -> Empty:
  match x:
    case Inl{y}:
      W.at_o(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, C.Stop{j, d, n1}, e, y)
    case Inr{y}:
      (po, z) = y
      (st, o) = z
      W.sm_stack(ti, si, (%s : W.Yes(B.stack_block(B.block_of(_))) st))

def to_i(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u)), +e: {j == i : Nat}, x: X.Sort(tiles, ins, os, m, t)) -> {m == k : Nat}:
  match x:
    case Inl{+eo}:
      W.sil_i(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, k, ti, tk, W.up_tile(tiles, ins, os, i, ti, ei), W.up_tile(tiles, ins, os, k, tk, ek), si, nk, W.alone_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), W.hush_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), m, t, et, own_in(tiles, m, t, eo),
        how_as(C.ground(tiles, ins, os), j, i, q, ti, t, e, same_at(tiles, i, ti, ei, ins, os, j, q, e, eq), hop_of(C.ground(tiles, ins, os), M.Silicon{}, j, d, n1, q, m, u, ev, t, et, h)))
    case Inr{z}:
      (+ge, y) = z
      +s = {same_at(tiles, i, ti, ei, ins, os, j, q, e, eq) : {q == ti : B.Tile}}
      Empty.absurd({m == k : Nat}, out_i(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, ov, j, d, n1, q, m, t, e, s, own_out(tiles, ins, os, wo, ok, j, d, n1, q, eq, m, u, ev, t, et, h, up_at(tiles, i, ti, ei, ins, os, j, q, e, eq), flat_as(q, ti, s, sm_flat(ti, si)), ge, y)))

def goes_k(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -k: Nat, +tk: B.Tile, -m: Nat, +t: B.Tile, x: W.Next(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, k, tk, C.Stop{m, Game.East{}, 0n})) -> Goes(tiles, ins, os, i, k, tk, m, t):
  match x:
    case Inl{Inl{y}}:
      Inl{Inl{Inl{y}}}
    case Inl{Inr{y}}:
      Inl{Inr{y}}
    case Inr{y}:
      Inr{Inr{y}}

def out_k(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), -m: Nat, +t: B.Tile, +s: {q == tk : B.Tile}, x: Outward(tiles, ins, os, j, d, n1, q, m, t)) -> Goes(tiles, ins, os, i, k, tk, m, t):
  match x:
    case Inl{y}:
      Inr{Inl{(%s : W.Port(tiles, _, x1 => y1 => S.outs_at(os, x1, y1)) W.out_port(os, tiles, C.ground(tiles, ins, os), C.Stop{j, d, n1}, q, eq, ov, y))}}
    case Inr{y}:
      (po, z) = y
      (st, o) = z
      Inl{Inl{Inr{(po, (%s : W.Yes(C.over_link(_, X.nook(tiles, t))) o))}}}

def to_k(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u)), +e: {j == k : Nat}, x: X.Sort(tiles, ins, os, m, t)) -> Goes(tiles, ins, os, i, k, tk, m, t):
  match x:
    case Inl{+eo}:
      goes_k(tiles, ins, os, i, k, tk, m, t, W.sil_k(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, k, ti, tk, W.up_tile(tiles, ins, os, i, ti, ei), W.up_tile(tiles, ins, os, k, tk, ek), si, nk, W.alone_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), W.hush_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), C.Stop{m, Game.East{}, 0n}, t, et, own_in(tiles, m, t, eo),
        how_as(C.ground(tiles, ins, os), j, k, q, tk, t, e, same_at(tiles, k, tk, ek, ins, os, j, q, e, eq), hop_of(C.ground(tiles, ins, os), M.Silicon{}, j, d, n1, q, m, u, ev, t, et, h))))
    case Inr{z}:
      (+ge, y) = z
      +s = {same_at(tiles, k, tk, ek, ins, os, j, q, e, eq) : {q == tk : B.Tile}}
      out_k(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, ov, j, d, n1, q, eq, m, t, s, own_out(tiles, ins, os, wo, ok, j, d, n1, q, eq, m, u, ev, t, et, h, up_at(tiles, k, tk, ek, ins, os, j, q, e, eq), flat_as(q, tk, s, nk), ge, y))

def same_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +j: Nat, +q: B.Tile, +m: Nat, +t: B.Tile, +gm: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), m)), +oq: W.Yes(C.over_link(tk, X.nook(tiles, q))), h: X.Moves(tiles, ins, os, M.Silicon{}, j, q, m, t)) -> W.Yes(C.over_link(tk, X.nook(tiles, t))):
  match h:
    case Inl{x}:
      (a2, x1) = x
      C.off(m, B.tlen(B.shift(tiles)), W.Yes(C.over_link(tk, X.nook(tiles, t))), C.at_short(B.shift(tiles), m, t, a2), gm)
    case Inr{Inl{x}}:
      (a2, r) = x
      (+e, b) = r
      %Equal.sym(Game.Link, X.nook(tiles, t), X.nook(tiles, q), e) : W.Yes(C.over_link(tk, _))
      oq
    case Inr{Inr{x}}:
      (+n, x1) = x
      (+p, x2) = x1
      (+ep, x3) = x2
      (+cr, x4) = x3
      (+hk, x5) = x4
      (+np, x6) = x5
      Empty.absurd(W.Yes(C.over_link(tk, X.nook(tiles, t))), leap_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, n, p, j, (ep, (cr, hk)), X.nook(tiles, q), X.nook(tiles, q), np, Inl{{==}}, oq, X.host_in(tiles, ins, os, wo, n, p, ep, C.port_cell(C.in_x(p), C.in_y(p)), {==})))

def fed_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +m: Nat, +t: B.Tile, +gm: W.Yes(Nat.is_le(B.tlen(B.shift(tiles)), m)), +o: W.Yes(C.over_link(tk, X.nook(tiles, t))), x: Fed(tiles, ins, os, m, t)) -> Goes(tiles, ins, os, i, k, tk, m, t):
  Inl{Inl{Inr{(fed_post(tiles, ins, os, wo, k, tk, ek, nk, m, t, gm, o, x), o)}}}

def land_k(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +j: Nat, +q: B.Tile, +m: Nat, +t: B.Tile, +eo: C.At(B.shift(tiles), m, t), +oq: W.Yes(C.over_link(tk, X.nook(tiles, q))), x: M.Yes(C.over_link(t, X.nook(tiles, q))) & {C.letter(m, B.tlen(B.shift(tiles)), C.ground(tiles, ins, os)) == C.Mover{} : C.Letter}) -> {m == k : Nat}:
  (o, le) = x
  same_over(X.nook(tiles, q), B.shift(tiles), own_apart(tiles, ins, os, wo), m, t, eo, k, tk, ek, o, oq)

def to_post(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u)), po: Post(tiles, ins, os, j, q), +oq: W.Yes(C.over_link(tk, X.nook(tiles, q))), x: X.Sort(tiles, ins, os, m, t)) -> Goes(tiles, ins, os, i, k, tk, m, t):
  match x:
    case Inl{+eo}:
      Inl{Inl{Inl{Inr{land_k(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, j, q, m, t, eo, oq, lands_on(tiles, ins, os, M.Silicon{}, j, q, m, t, eo, X.moves(tiles, ins, os, wo, M.Silicon{}, j, d, n1, q, eq, m, u, ev, t, et, h, post_fed(tiles, ins, os, j, q, po))))}}}}
    case Inr{(+ge, Inl{z})}:
      fed_here(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, m, t, ge, same_out(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, j, q, m, t, ge, oq, X.moves(tiles, ins, os, wo, M.Silicon{}, j, d, n1, q, eq, m, u, ev, t, et, h, post_fed(tiles, ins, os, j, q, po))), Inl{z})
    case Inr{(+ge, Inr{Inl{z}})}:
      Inr{Inl{dead_port(tiles, ins, os, wo, ov, tk, t, same_out(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, j, q, m, t, ge, oq, X.moves(tiles, ins, os, wo, M.Silicon{}, j, d, n1, q, eq, m, u, ev, t, et, h, post_fed(tiles, ins, os, j, q, po))), z)}}
    case Inr{(+ge, Inr{Inr{z}})}:
      fed_here(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, m, t, ge, same_out(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, j, q, m, t, ge, oq, X.moves(tiles, ins, os, wo, M.Silicon{}, j, d, n1, q, eq, m, u, ev, t, et, h, post_fed(tiles, ins, os, j, q, po))), Inr{z})

def on_step(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(q, t, C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, m, u)), x: Here(tiles, ins, os, i, k, tk, j, q) | NodeAt(tiles, ins, os, j), s: X.Sort(tiles, ins, os, m, t)) -> Goes(tiles, ins, os, i, k, tk, m, t):
  match x:
    case Inl{Inl{Inl{+e}}}:
      Inl{Inl{Inl{Inr{to_i(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, ov, j, d, n1, q, eq, m, u, ev, t, et, h, e, s)}}}}
    case Inl{Inl{Inr{+e}}}:
      to_k(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, ov, j, d, n1, q, eq, m, u, ev, t, et, h, e, s)
    case Inl{Inr{z}}:
      (po, o0) = z
      to_post(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, ov, j, d, n1, q, eq, m, u, ev, t, et, h, po, o0, s)
    case Inr{z}:
      Empty.absurd(Goes(tiles, ins, os, i, k, tk, m, t), W.stuck(C.ground(tiles, ins, os), C.Stop{j, d, n1}, q, t, eq, z, hop_of(C.ground(tiles, ins, os), M.Silicon{}, j, d, n1, q, m, u, ev, t, et, h)))

def nd_solid(b: B.Block, +h: W.Yes(B.is_node(b)), +v: M.Yes(C.is_void(b))) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(v)
    case B.Node{}:
      M.clash(v)
    case B.Conveyor{}:
      M.clash(v)
    case B.Titanium{}:
      M.clash(v)
    case B.Armored{}:
      M.clash(v)
    case B.Plastanium{}:
      M.clash(v)
    case B.Junction{}:
      M.clash(v)
    case B.Bridge{}:
      M.clash(v)
    case B.Phase{}:
      M.clash(v)
    case B.Sorter{}:
      M.clash(v)
    case B.Inverted{}:
      M.clash(v)
    case B.Router{}:
      M.clash(v)
    case B.Distributor{}:
      M.clash(v)
    case B.Overflow{}:
      M.clash(v)
    case B.Underflow{}:
      M.clash(v)
    case B.Unloader{}:
      M.clash(v)
    case B.Driver{}:
      M.clash(v)
    case B.Void{}:
      M.clash(h)

def on_end(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), x: Here(tiles, ins, os, i, k, tk, j, q) | NodeAt(tiles, ins, os, j), +v2: M.Yes(C.is_void(B.block_of(q)))) -> Empty:
  match x:
    case Inl{Inl{Inl{+e}}}:
      C.own_sink(tiles, ins, os, wo, j, q, up_at(tiles, i, ti, ei, ins, os, j, q, e, eq), v2)
    case Inl{Inl{Inr{+e}}}:
      C.own_sink(tiles, ins, os, wo, j, q, up_at(tiles, k, tk, ek, ins, os, j, q, e, eq), v2)
    case Inl{Inr{z}}:
      (po, o0) = z
      post_solid(tiles, ins, os, j, q, po, v2)
    case Inr{z}:
      (+t, z1) = z
      (+et, +n) = z1
      nd_solid(B.block_of(q), (%W.tile_is(C.ground(tiles, ins, os), j, j, q, t, {==}, et, eq) : W.Yes(PF.nd(_)) n), v2)

def goes_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, -k: Nat, +tk: B.Tile, -j: Nat, +t: B.Tile, x: Goes(tiles, ins, os, i, k, tk, j, t), go: (Here(tiles, ins, os, i, k, tk, j, t) | NodeAt(tiles, ins, os, j)) -> Exit(tiles, ins, os, i, tk)) -> Exit(tiles, ins, os, i, tk):
  match x:
    case Inl{z}:
      go(z)
    case Inr{z}:
      z

def on_walk(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk)))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), x: Here(tiles, ins, os, i, k, tk, j, q) | NodeAt(tiles, ins, os, j), +lv: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.Stop{j, d, n1}, r)) -> Exit(tiles, ins, os, i, tk):
  match r:
    case Nil{}:
      Empty.absurd(Exit(tiles, ins, os, i, tk), on_end(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, j, q, eq, x, C.ends_void(tiles, ins, os, C.Stop{j, d, n1}, q, eq, lv)))
    case Con{C.Stop{+m, +d2, +n2}, +r1}:
      +b = {C.Stop{j, d, n1} : C.Stop}
      +u = {C.Stop{m, d2, n2} : C.Stop}
      +h = {C.live_step(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, b, u, r1, lv) : M.Yes(C.step(C.ground(tiles, ins, os), M.Silicon{}, b, u))}
      +lb = {C.live_rest(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, b, u, r1, lv) : C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, u, r1)}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, os), m), C.ground(tiles, ins, os), m, M.Silicon{}, {==}, C.step_into(C.ground(tiles, ins, os), M.Silicon{}, b, u, h), Exit(tiles, ins, os, i, tk), +t => +et =>
        goes_on(tiles, ins, os, i, k, tk, m, t, on_step(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, ov, j, d, n1, q, eq, m, u, {==}, t, et, C.step_hop(C.ground(tiles, ins, os), M.Silicon{}, b, u, q, t, eq, et, h), x, X.kind(tiles, ins, os, wo, m, t, et)),
          z => on_walk(r1, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, k, tk, ek, pk, ck, nk, ov, m, d2, n2, t, et, z, lb)))

# ---- The first hops at a smelter ----

def FirstIn(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, +ti: B.Tile, +item: M.Item) -> Type:
  &j: Nat -> (&d: Game.Rot -> (&n1: Nat -> (&q: B.Tile -> (C.At(B.shift(tiles), j, q) & M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, i, C.body(i)))))))

def FirstOut(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -i: Nat, +ti: B.Tile) -> Type:
  &m: Nat -> (&d: Game.Rot -> (&n1: Nat -> (&t: B.Tile -> (C.At(B.shift(tiles), m, t) & M.Yes(C.hopped(ti, t, C.ground(tiles, ins, os), M.Silicon{}, C.body(i), m, C.Stop{m, d, n1}))))))

def first_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, os), j, q), +h: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), item, C.Stop{j, d, n1}, i, C.body(i))), x: X.Sort(tiles, ins, os, j, q)) -> FirstIn(tiles, ins, os, i, ti, item):
  match x:
    case Inl{+eo}:
      (j, (d, (n1, (q, (eo, h)))))
    case Inr{z}:
      (+ge, y) = z
      Empty.absurd(FirstIn(tiles, ins, os, i, ti, item), oven_no(tiles, ins, os, i, ti, ei, si, j, q, into(tiles, ins, os, wo, ok, item, j, d, n1, q, eq, ge, i, C.body(i), {==}, ti, ei, sm_flat(ti, si), h, y)))

def starts_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +item: M.Item, b: C.Begin(tiles, ins, os, item, C.body(i))) -> Empty:
  match b:
    case Inl{z}:
      (+en, l0) = z
      W.port_sm(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), i, ti, ei, si, x => y => S.item_at(ins, item, x, y), W.in_port(ins, tiles, C.ground(tiles, ins, os), item, C.body(i), ti, W.up_tile(tiles, ins, os, i, ti, ei), ok, en))
    case Inr{z}:
      (n, z1) = z
      (+p, z2) = z1
      (+c, z3) = z2
      (+q, z4) = z3
      (ep, z5) = z4
      (sa, z6) = z5
      (ex, z7) = z6
      (eq, z8) = z7
      (lo, z9) = z8
      (+ge, st) = z9
      fresh_far(tiles, ins, os, i, ti, ei, i, {==}, c, C.stop_at(B.block_of(q), c, B.back(C.in_side(p)), 0n, C.body(i), st), ge)

def first_in(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +item: M.Item, +lv: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), item, C.body(i), r)) -> FirstIn(tiles, ins, os, i, ti, item):
  match r:
    case Nil{}:
      Empty.absurd(FirstIn(tiles, ins, os, i, ti, item), starts_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, item, C.begins(tiles, ins, os, wo, item, C.body(i), lv)))
    case Con{C.Stop{+j, +d, +n1}, +r1}:
      +b = {C.Stop{j, d, n1} : C.Stop}
      +h = {C.live_step(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), item, C.body(i), b, r1, lv) : M.Yes(C.step(C.ground(tiles, ins, os), item, b, C.body(i)))}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, os), j), C.ground(tiles, ins, os), j, item, {==}, C.step_from(C.ground(tiles, ins, os), item, b, C.body(i), h), FirstIn(tiles, ins, os, i, ti, item), +q => +eq =>
        first_from(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, item, j, d, n1, q, eq, C.step_hop(C.ground(tiles, ins, os), item, b, C.body(i), q, ti, eq, W.up_tile(tiles, ins, os, i, ti, ei), h), X.kind(tiles, ins, os, wo, j, q, eq)))

def leaves_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), -m: Nat, +t: B.Tile, x: Outward(tiles, ins, os, i, Game.East{}, 0n, ti, m, t)) -> Empty:
  match x:
    case Inl{y}:
      W.port_sm(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), i, ti, ei, si, x1 => y1 => S.outs_at(os, x1, y1), W.out_port(os, tiles, C.ground(tiles, ins, os), C.body(i), ti, W.up_tile(tiles, ins, os, i, ti, ei), ov, y))
    case Inr{y}:
      (po, z) = y
      (st, o) = z
      W.sm_stack(ti, si, st)

def first_to(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +m: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, os), m, t), +h: M.Yes(C.hopped(ti, t, C.ground(tiles, ins, os), M.Silicon{}, C.body(i), m, C.Stop{m, d, n1})), x: X.Sort(tiles, ins, os, m, t)) -> FirstOut(tiles, ins, os, i, ti):
  match x:
    case Inl{+eo}:
      (m, (d, (n1, (t, (eo, h)))))
    case Inr{z}:
      (+ge, y) = z
      Empty.absurd(FirstOut(tiles, ins, os, i, ti), leaves_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, m, t, own_out(tiles, ins, os, wo, ok, i, Game.East{}, 0n, ti, W.up_tile(tiles, ins, os, i, ti, ei), m, C.Stop{m, d, n1}, {==}, t, et, h, ei, sm_flat(ti, si), ge, y)))

def first_out(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +lv: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), r)) -> FirstOut(tiles, ins, os, i, ti):
  match r:
    case Nil{}:
      Empty.absurd(FirstOut(tiles, ins, os, i, ti), C.own_sink(tiles, ins, os, wo, i, ti, ei, C.ends_void(tiles, ins, os, C.body(i), ti, W.up_tile(tiles, ins, os, i, ti, ei), lv)))
    case Con{C.Stop{+m, +d, +n1}, +r1}:
      +u = {C.Stop{m, d, n1} : C.Stop}
      +h = {C.live_step(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), u, r1, lv) : M.Yes(C.step(C.ground(tiles, ins, os), M.Silicon{}, C.body(i), u))}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, os), m), C.ground(tiles, ins, os), m, M.Silicon{}, {==}, C.step_into(C.ground(tiles, ins, os), M.Silicon{}, C.body(i), u, h), FirstOut(tiles, ins, os, i, ti), +t => +et =>
        first_to(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, ov, m, d, n1, t, et, C.step_hop(C.ground(tiles, ins, os), M.Silicon{}, C.body(i), u, ti, t, W.up_tile(tiles, ins, os, i, ti, ei), et, h), X.kind(tiles, ins, os, wo, m, t, et)))

# ---- One smelter with one free cell ----

def coal_how(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i)))) -> W.How(q, ti, C.ground(tiles, ins, os), M.Coal{}, j):
  hop_of(C.ground(tiles, ins, os), M.Coal{}, j, d, n1, q, i, C.body(i), {==}, ti, W.up_tile(tiles, ins, os, i, ti, ei), hq)

# k is no bridge: it can't both bring the coal and take the silicon.
def span_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))), +pk: W.Yes(Bool.not(W.plain(q))), +ck: W.Yes(W.covers_cell(tiles, q, S.Cell{cx, cy})), +sk: W.Yes(C.is_span(B.block_of(q))), f: FirstOut(tiles, ins, os, i, ti)) -> Empty:
  (+m, f1) = f
  (+d2, f2) = f1
  (+n2, f3) = f2
  (+t, f4) = f3
  (+et, +ht) = f4
  +ui = {W.up_tile(tiles, ins, os, i, ti, ei) : C.At(C.ground(tiles, ins, os), i, ti)}
  +uk = {W.up_tile(tiles, ins, os, j, q, ej) : C.At(C.ground(tiles, ins, os), j, q)}
  +al = {W.alone_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, j, q, ej, pk, ck, 0n, {==}) : W.Yes(W.alone(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), ti, j))}
  W.in_i(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, j, ti, q, ui, uk, si, sk, al, W.way_i(C.ground(tiles, ins, os), B.tlen(B.shift(tiles)), i, j, ti, q, ui, uk, si, sk, al, M.Coal{}, {==}, j, q, uk, own_in(tiles, j, q, ej), coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq)),
    m, t, W.up_tile(tiles, ins, os, m, t, et), own_in(tiles, m, t, et), hop_of(C.ground(tiles, ins, os), M.Silicon{}, i, Game.East{}, 0n, ti, m, C.Stop{m, d2, n2}, {==}, t, W.up_tile(tiles, ins, os, m, t, et), ht))

def leaks_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +nq: W.Yes(Bool.not(Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))), +pk: W.Yes(Bool.not(W.plain(q))), +ck: W.Yes(W.covers_cell(tiles, q, S.Cell{cx, cy})), x: W.Yes(C.is_span(B.block_of(q))) | W.Yes(Bool.not(C.is_span(B.block_of(q))))) -> W.Leaks(tiles, ins, os, q):
  match x:
    case Inl{+sk}:
      Empty.absurd(W.Leaks(tiles, ins, os, q), span_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, j, d, n1, q, ej, hq, pk, ck, sk, first_out(zr, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, ov, lz)))
    case Inr{+nk}:
      +ui = {W.up_tile(tiles, ins, os, i, ti, ei) : C.At(C.ground(tiles, ins, os), i, ti)}
      W.verdict(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, wx, wy, nq, j, q, ej, pk, ck,
        back_walk(cr, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, j, q, ej, pk, ck, nk, M.Coal{}, {==}, i, Game.East{}, 0n, ti, ui, Inl{Inl{{==}}}, lc),
        back_walk(sr, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, j, q, ej, pk, ck, nk, M.Sand{}, {==}, i, Game.East{}, 0n, ti, ui, Inl{Inl{{==}}}, ls),
        on_walk(zr, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, j, q, ej, pk, ck, nk, ov, i, Game.East{}, 0n, ti, ui, Inl{Inl{Inl{{==}}}}, lz))

def found(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +nq: W.Yes(Bool.not(Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i)))) -> W.Found(tiles, ins, os, cx, cy):
  +pk = {W.no_plain(q, ti, si, C.ground(tiles, ins, os), j, coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq), Pl.decide(W.plain(q))) : W.Yes(Bool.not(W.plain(q)))}
  +ck = {W.on_cell(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, j, q, W.up_tile(tiles, ins, os, j, q, ej), own_in(tiles, j, q, ej), W.how_meets(q, ti, si, C.ground(tiles, ins, os), j, coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq)), pk) : W.Yes(W.covers_cell(tiles, q, S.Cell{cx, cy}))}
  (j, (q, (ej, (pk, (ck, leaks_at(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, ov, wx, wy, nq, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq, pk, ck, Pl.decide(C.is_span(B.block_of(q)))))))))

def one_left(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))),
    x: W.Yes(Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})) | W.Yes(Bool.not(Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})))) ->
    W.Bits(W.Leaky(tiles, ins, os), Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})):
  match x:
    case Inl{z}:
      Inr{z}
    case Inr{+nq}:
      Inl{W.leak_made(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, found(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, ov, wx, wy, nq, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq))}

def one_free(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))),
    c: S.Cell, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [c] : +List<S.Cell>}, x: W.Yes(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))) | W.Yes(Bool.not(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))))) ->
    W.Bits(W.Leaky(tiles, ins, os), S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)) || (Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), c)) && W.beside(S.drawing(tiles), S.Cell{g, l}, c))):
  match c x:
    case c Inl{z}:
      Inr{PF.or_l(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), c)) && W.beside(S.drawing(tiles), S.Cell{g, l}, c), z)}
    case S.Cell{+cx, +cy} Inr{+no}:
      W.bits_r(W.Leaky(tiles, ins, os), S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}),
        one_left(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq, Pl.decide(Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))))

def some_free(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))), fs: +List<S.Cell>, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == fs : +List<S.Cell>}, +hit: W.Yes(Nat.is_le(1n, W.hits(fs, tiles, q)))) ->
    W.Bits(W.Leaky(tiles, ins, os), W.settled(fs, S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match fs:
    case Nil{}:
      Inr{hit}
    case Con{+c, Nil{}}:
      one_free(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq, c, fr, Pl.decide(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))))
    case Con{c, Con{e, r}}:
      Inr{{==}}

def settle_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), f: FirstIn(tiles, ins, os, i, ti, M.Coal{})) -> W.Bits(W.Leaky(tiles, ins, os), W.settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  (+j, f1) = f
  (+d, f2) = f1
  (+n1, f3) = f2
  (+q, f4) = f3
  (+ej, +hq) = f4
  some_free(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq, S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), {==},
    W.meet_hit(tiles, ins, os, v, a, ok, nv, i, ti, ei, S.Cell{g, l}, kc, j, q, W.up_tile(tiles, ins, os, j, q, ej), own_in(tiles, j, q, ej), W.how_meets(q, ti, si, C.ground(tiles, ins, os), j, coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq)),
      W.no_plain(q, ti, si, C.ground(tiles, ins, os), j, coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq), Pl.decide(W.plain(q)))))

def settle_i(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), x: C.Trailed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i)) -> W.Bits(W.Leaky(tiles, ins, os), W.settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  (x1, r) = x
  (+cr, l1) = x1
  (x2, x3) = r
  (+sr, l2) = x2
  (+zr, l3) = x3
  +lc = {l1 : C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr)}
  +ls = {l2 : C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr)}
  +lz = {l3 : C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr)}
  settle_from(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, first_in(cr, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, M.Coal{}, lc))

# ---- Every smelter, and the size limits, as in Flow.bend ----

def trails_i(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti))) -> C.Trailed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i):
  C.trailed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i, W.all_makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, hk, i,
    (%C.shift_len(tiles) : W.Yes(Nat.is_lt(i, _)) W.get_lt(B.shift(tiles), i, ti, ei)),
    (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, C.ground(tiles, ins, os), i), Some{ti}, W.up_tile(tiles, ins, os, i, ti, ei)) : W.Yes(PF.sm_of(_)) si)))

def settle_1(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: W.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), s: S.Cell, at: W.Placed(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s)) ->
    W.Bits(W.Leaky(tiles, ins, os), W.settled(S.frees(S.ring(s), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), s, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match s:
    case S.Cell{+g, +l}:
      (+i, h1) = at
      (+ti, h2) = h1
      (+ei, +kc) = h2
      +si = {W.corner_sm(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l}, kc) : W.Yes(PF.sm(ti))}
      settle_i(w, h, tiles, ins, os, grid, v, a, ok, nv, i, ti, ei, si, g, l, kc, C.world_of(w, h, tiles, ins, os, grid, q, lg), ov, wx, wy, trails_i(w, h, tiles, ins, os, grid, hk, i, ti, ei, si))

def settle_all(qs: +List<S.Cell>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: W.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +e: W.Yes(S.every(qs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)))) ->
    W.Bits(W.Leaky(tiles, ins, os), W.all_settled(qs, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match qs:
    case Nil{}:
      Inr{{==}}
    case Con{+s, +r}:
      W.bits_and(W.Leaky(tiles, ins, os), W.settled(S.frees(S.ring(s), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), s, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), W.all_settled(r, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v),
        settle_1(w, h, tiles, ins, os, grid, q, lg, hk, v, a, ok, nv, ov, wx, wy, s, W.corner_tile(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s, Pl.and_l(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e))),
        settle_all(r, w, h, tiles, ins, os, grid, q, lg, hk, v, a, ok, nv, ov, wx, wy, Pl.and_r(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e)))

def left_in(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: W.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +top: Nat, +tt: W.Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +sh: W.Yes(W.shut_all(spare, top, areas, left)), +on: W.Yes(S.listed(spare, S.drawing(tiles))), +a: W.Yes(B.apart(PF.ground(tiles, ins, os))),
    +m: W.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: W.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n)), +v: S.Cell, +n: W.Yes(S.node_in(tiles, v)), +i: W.Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), v)), +sm: W.Yes(Nat.is_lt(0n, B.smelters(tiles))), +so: W.Yes(B.some_outlet(os)), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +cc: W.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: W.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) -> W.Bits(W.Leaky(tiles, ins, os), S.listed(left, S.drawing(tiles))):
  +wx = {S.wide_two(tiles, Pl.X{}, sm) : W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles))))}
  +wy = {S.wide_two(tiles, Pl.Y{}, sm) : W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles))))}
  W.bits_map(W.Leaky(tiles, ins, os), W.all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.listed(left, S.drawing(tiles)), settle_all(S.drawing(tiles), w, h, tiles, ins, os, grid, q, lg, hk, v, a, ok, n, ov, wx, wy, S.drawn(tiles)),
    al => W.shut_in(w, h, tiles, ins, os, grid, areas, left, v, n, i, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), S.rims_all(tiles, ins, os, v, a, n, wx, wy, so, ok, ov, cc, cs),
      W.box_shut(tiles, top, tt, areas, spare, left, sh, on, wx, wy, m, z), al))

def left_node(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: W.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +top: Nat, +tt: W.Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +sh: W.Yes(W.shut_all(spare, top, areas, left)), +on: W.Yes(S.listed(spare, S.drawing(tiles))), +a: W.Yes(B.apart(PF.ground(tiles, ins, os))),
    +m: W.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: W.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n)), c: S.NodeCell(tiles), f: S.Facts(tiles, ins, os)) -> W.Bits(W.Leaky(tiles, ins, os), S.listed(left, S.drawing(tiles))):
  (+v, r) = c
  (+n, i) = r
  (+sm, f1) = f
  (+so, f2) = f1
  (+ok, f3) = f2
  (+ov, f4) = f3
  (+cc, cs) = f4
  left_in(w, h, tiles, ins, os, grid, q, lg, hk, top, tt, areas, spare, left, sh, on, a, m, z, v, n, i, sm, so, ok, ov, cc, cs)

def left_for(+d: B.Design, +q: Rate.Request, +k: Nat, +top: Nat, +tt: W.Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +cl: S.Clean(top, k, False{}, areas, spare), +sh: W.Yes(W.shut_all(spare, top, areas, left)),
    +lg: W.Yes(B.legal(d, q)), +p: W.Yes(Nat.is_lt(0n, PF.powered(d))), +s: W.Yes(Nat.is_le(k, S.smelters_of(d))), +hk: W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))),
    +m: W.Yes(B.has_nat(areas, PF.area(d))), +z: W.Yes(Nat.is_le(PF.area(d), 27n))) -> W.Bits(W.Leaking(d), S.listed(left, S.drawing_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), lg)) : W.Yes(B.apart(PF.ground(tiles, ins, os)))}
      left_node(w, h, tiles, ins, os, grid, q, lg, hk, top, tt, areas, spare, left, sh, S.legal_met(e, q, top, tt, areas, k, False{}, spare, cl, lg, p, s, m, z, {==}), a, m, z,
        S.node_cell(tiles, S.node_find(tiles, S.node_some(w, h, tiles, ins, os, grid, a, p))), S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), lg)))

def end_with(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +left: +List<S.Drawing>, +al: W.All_needed(q, d, n), leak: W.NoLeak(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n), f: W.Bits(W.Leaking(d), S.listed(left, S.drawing_of(d)))) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match f:
    case Inl{x}:
      Empty.absurd(W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), leak(q, d, n, want, pn, al, w, x))
    case Inr{y}:
      Empty.absurd(W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), last(al, w, y))

def small_area(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(W.Leaking(d), S.listed(left, S.drawing_of(d))), +lg: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: W.Yes(Nat.is_le(1n+j, C.makers(d))), +al: W.All_needed(q, d, n), +sx: W.Yes(Nat.is_le(S.smelters_of(d), 1n+j)), leak: W.NoLeak(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n), c: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))) | W.Yes(Nat.is_lt(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len)))) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{z}:
      z
    case Inr{+z}:
      +pw = {A.le_trans(1n+j, C.makers(d), PF.powered(d), hm, W.makers_pf(d)) : W.Yes(Nat.is_le(1n+j, PF.powered(d)))}
      +p0 = {A.lt_le_trans(0n, 1n+j, PF.powered(d), {==}, pw) : W.Yes(Nat.is_lt(0n, PF.powered(d)))}
      end_with(q, d, n, want, pn, j, big, len, left, al, leak, last, w,
        met(lg, p0, A.le_trans(1n+j, PF.powered(d), S.smelters_of(d), pw, S.powered_some(d)),
          A.le_trans(S.smelters_of(d), 1n+j, C.makers(d), sx, hm), S.upto_has(len, Nat.add(Nat.mul(4n, 1n+j), 3n), PF.area(d), S.at_least(M.split(q, Nat.sub(n, 1n)), d, 1n+j, A.zero_le(j), pw, lg), z),
          PF.lt_succ_e(PF.area(d), 27n, A.lt_le_trans(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n, z, small))))

def exact_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(W.Leaking(d), S.listed(left, S.drawing_of(d))), +lg: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: W.Yes(Nat.is_le(1n+j, C.makers(d))), +sx: W.Yes(Nat.is_le(S.smelters_of(d), 1n+j)), +al: W.All_needed(q, d, n), leak: W.NoLeak(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n)) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  small_area(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, al, sx, leak, last, w, A.le_or_gt(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d)))

def exact(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(W.Leaking(d), S.listed(left, S.drawing_of(d))), +lg: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: W.Yes(Nat.is_le(1n+j, C.makers(d))), +sx: W.Yes(Nat.is_le(S.smelters_of(d), 1n+j)), leak: W.NoLeak(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n)) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  +al = {W.pred_least(S.smelters_of(d), j, F.units(M.split(q, Nat.sub(n, 1n))), big, sx) : W.All_needed(q, d, n)}
  exact_go(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, sx, al, leak, last, w)

def sized(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(W.Leaking(d), S.listed(left, S.drawing_of(d))), +lg: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: W.Yes(Nat.is_le(1n+j, C.makers(d))), more: W.Yes(Nat.is_le(1n+j, PF.powered(d))) -> W.Yes(Nat.is_le(2n+j, S.smelters_of(d))) -> L.works(q, d, n) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), leak: W.NoLeak(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n),
    c: W.Yes(Nat.is_le(2n+j, S.smelters_of(d))) | W.Yes(Nat.is_lt(S.smelters_of(d), 2n+j))) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{y}:
      more(A.le_trans(1n+j, C.makers(d), PF.powered(d), hm, W.makers_pf(d)), y, w)
    case Inr{+y}:
      exact(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, PF.lt_succ_e(S.smelters_of(d), 1n+j, y), leak, last, w)

def limit_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(W.Leaking(d), S.listed(left, S.drawing_of(d))), more: W.Yes(Nat.is_le(1n+j, PF.powered(d))) -> W.Yes(Nat.is_le(2n+j, S.smelters_of(d))) -> L.works(q, d, n) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), leak: W.NoLeak(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n),
    c: W.Yes((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))) | W.Yes(Bool.not((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{+y}:
      sized(q, d, n, want, pn, j, big, len, small, left, met, Pl.and_l(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), y), W.makers_need(q, n, C.makers(d), j, want, pn, big, Pl.and_r(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), y)), more, leak, last, w, A.le_or_gt(2n+j, S.smelters_of(d)))
    case Inr{+y}:
      Empty.absurd(W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), W.not_worked(q, d, n, y, C.worked(q, d, n, w)))

def from_three(leak: W.NoLeak()) -> W.From(61n, 18n):
  +q => +d => +n => +want => +pn => +big => w => W.area_as(18n, d, limit_go(q, d, n, want, pn, 2n, big, 3n, {==}, Nil{}, lg => p => s => hk => +m => z => left_for(d, M.split(q, Nat.sub(n, 1n)), 3n, 13n, {==}, S.upto(3n, 15n), W.spare_3(), Nil{}, W.spare_3_all(), W.spare_3_shut(), lg, p, s, hk, m, z),
    +p => +s => v => W.more_three(q, d, n, p, s, v), leak, al => v => y => A.false_true(y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))

def from_four(leak: W.NoLeak(), last: W.Last()) -> W.From(91n, 24n):
  +q => +d => +n => +want => +pn => +big => w => W.area_as(24n, d, limit_go(q, d, n, want, pn, 3n, big, 5n, {==}, S.left_22(), lg => p => s => hk => +m => z => left_for(d, M.split(q, Nat.sub(n, 1n)), 4n, 13n, {==}, S.upto(5n, 19n), W.spare_4(), S.left_22(), W.spare_4_all(), W.spare_4_shut(), lg, p, s, hk, m, z),
    +p => +s => v => W.more_four(q, d, n, p, s, v), leak, al => v => y => last(q, d, n, want, pn, al, v, y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))

def left_five(+d: B.Design, +q: Rate.Request, +lg: W.Yes(B.legal(d, q)), +p: W.Yes(Nat.is_lt(0n, PF.powered(d))), +s: W.Yes(Nat.is_le(5n, S.smelters_of(d))), +hk: W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))),
    m: W.Yes(B.has_nat(S.upto(5n, 23n), PF.area(d))), +z: W.Yes(Nat.is_le(PF.area(d), 27n)), c: W.Yes(B.has_nat([24n, 26n], PF.area(d))) | W.Yes(B.has_nat([23n, 25n, 27n], PF.area(d)))) -> W.Bits(W.Leaking(d), S.listed(Nil{}, S.drawing_of(d))):
  match c:
    case Inl{+x}:
      left_for(d, q, 5n, 13n, {==}, [24n, 26n], W.spare_5(), Nil{}, W.spare_5_all(), W.spare_5_shut(), lg, p, s, hk, x, z)
    case Inr{+x}:
      Inr{S.legal_met(d, q, 13n, {==}, [23n, 25n, 27n], 5n, False{}, Nil{}, S.seen_5_odd(), lg, p, s, x, z, {==})}

def from_five(leak: W.NoLeak()) -> W.From(121n, 28n):
  +q => +d => +n => +want => +pn => +big => w => W.area_as(28n, d, limit_go(q, d, n, want, pn, 4n, big, 5n, {==}, Nil{}, lg => p => s => hk => +m => z => left_five(d, M.split(q, Nat.sub(n, 1n)), lg, p, s, hk, m, z, W.fives_two(PF.area(d), m)),
    +p => +s => v => W.more_five(q, d, n, p, s, v), leak, al => v => y => A.false_true(y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))


# ---- Rooms, with NoLeak and Last as the only open arguments ----

law rooms_three:
  for leak: W.NoLeak()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def rooms_three(leak, a, p, c, s, need):
  R3.three_from(from_three(leak), a, p, c, s, need)

law rooms_four:
  for leak: W.NoLeak()
  for last: W.Last()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def rooms_four(leak, last, a, p, c, s, need):
  R3.four_from(from_four(leak, last), a, p, c, s, need)

law rooms_five:
  for leak: W.NoLeak()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def rooms_five(leak, a, p, c, s, need):
  R3.five_from(from_five(leak), a, p, c, s, need)
