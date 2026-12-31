import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LargeScan.bend as Sc
import ./Machine.bend as M
import ./NoCross.bend as X
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Yield.bend as Y

# A legal print with one more 2x2 block that only gives power (four Node tiles in
# a square) needs 8, 12, 18, 24 and 28 tiles to do the work of one, two, three,
# four and five or more smelters: `power_room`.
#
# Which smelters have power doesn't matter: `on` is any list. So this holds for a
# large node, a surge tower and any other way to give power, with any links.
#
#   1. The machine makes at most what its makers make: smelters that have power
#      and that coal, sand and a way out reach (`ample_on`, from Chain).
#   2. If the print has no more smelters than the share needs, each is a maker,
#      so a block of the print hands it coal. That block stands beside it, is no
#      smelter and no node, and so leaves the smelter a free cell (`touches`).
#   3. No box that small has room for that (LargeScan).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The machine with any power ----

# The tiles of the site, as everything stands at the start, with power where `on` says.
def live(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, fault: Bool) -> B.Live:
  B.Live{B.Plant{C.site_parts(ts, on), fs}, B.State{B.cells(ts, 0n, ts, Nil{}, Nil{}), B.order(ts, 0n), B.zeros(fs), 0n, False{}, fault}}

def maker(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat) -> Bool:
  C.maker_at(C.site_parts(ts, on), fs, ts, i)

def count(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +n: Nat) -> Nat:
  C.count_at(C.site_parts(ts, on), fs, ts, n)

# The makers of a print with these ports.
def makers(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>) -> Nat:
  count(C.ground(tiles, ins, os), C.feeds_here(tiles, ins, os), on, List.length(&2, B.Tile, B.shift(tiles)))

def pays(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>, +fault: Bool) ->
    T.Le(H.makers_in(live(C.ground(tiles, ins, os), C.feeds_here(tiles, ins, os), on, fault), C.marks(C.ground(tiles, ins, os), C.feeds_here(tiles, ins, os))), makers(tiles, ins, os, on)):
  +us = B.shift(tiles)
  +out = PF.outer(ins, os, us)
  +ts = List.append(&2, B.Tile, us, out)
  +fs = C.feeds_here(tiles, ins, os)
  +ps = C.site_parts(ts, on)
  %C.count_whole(ps, fs, ts, List.length(&2, B.Tile, us)) : C.Dues(B.order(ts, 0n), ts, fs, on, _)
  C.own_dues(us, out, 0n, ts, fs, on, {==}, PF.outer_light(ins, os, us))

def ample_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>, +fault: Bool, +r: Rate.Rate, +n: Nat, +rw: M.Yes(C.feeds_raw(C.feeds_here(tiles, ins, os))),
    d: Service.delivers(~B.Live, ~B.step, ~B.silicon, r, live(C.ground(tiles, ins, os), C.feeds_here(tiles, ins, os), on, fault), n)) -> Yes(H.ample(r, n, makers(tiles, ins, os, on))):
  +ts = C.ground(tiles, ins, os)
  +fs = C.feeds_here(tiles, ins, os)
  +x = live(ts, fs, on, fault)
  +ms = C.marks(ts, fs)
  C.ample_up(r, n, H.makers_in(x, ms), makers(tiles, ins, os, on),
    H.delivers_ample(x, ms, r, n, C.site_ok(ts, fs, on, Nil{}, rw), Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, d)),
    pays(tiles, ins, os, on, fault))

# ---- Makers are smelters ----

def maker_sm(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +h: Yes(maker(ts, fs, on, i))) -> Yes(W.sm_at(ts, i)):
  W.lit_tile(List.get(&2, B.Tile, ts, i), ts, on, i, {==}, Pl.and_l(C.lit(List.get(&2, B.Part, C.site_parts(ts, on), i)), C.has(C.reach(False{}, fs, ts, M.Coal{}), C.body(i)) &&
    (C.has(C.reach(False{}, fs, ts, M.Sand{}), C.body(i)) && C.has(C.reach(True{}, Nil{}, ts, M.Silicon{}), C.body(i))), h))

def count_sms(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, n: Nat) -> T.Le(count(ts, fs, on, n), W.sms(ts, n)):
  match n:
    case 0n:
      {==}
    case 1n++i:
      A.add_le_add(M.ones(maker(ts, fs, on, i)), M.ones(W.sm_at(ts, i)), count(ts, fs, on, i), W.sms(ts, i),
        W.ones_le(maker(ts, fs, on, i), W.sm_at(ts, i), +h => maker_sm(ts, fs, on, i, h)), count_sms(ts, fs, on, i))

def each_step(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +m: Nat, +i: Nat, t: (Yes(W.sm_at(ts, m)) -> Yes(maker(ts, fs, on, m))) & T.Le(W.sms(ts, m), count(ts, fs, on, m)), +s: Yes(W.sm_at(ts, i)),
    l: {i == m : Nat} | Yes(Nat.is_lt(i, m)), more: T.Le(W.sms(ts, m), count(ts, fs, on, m)) -> Yes(Nat.is_lt(i, m)) -> Yes(maker(ts, fs, on, i))) -> Yes(maker(ts, fs, on, i)):
  match t l:
    case (f, g) Inl{+e}:
      %Equal.sym(Nat, i, m, e) : Yes(maker(ts, fs, on, _))
      f((%e : Yes(W.sm_at(ts, _)) s))
    case (f, g) Inr{y}:
      more(g, y)

# With as many makers as smelters, each smelter is one.
def each_maker(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, n: Nat, +i: Nat, +h: T.Le(W.sms(ts, n), count(ts, fs, on, n)), +l: Yes(Nat.is_lt(i, n)), +s: Yes(W.sm_at(ts, i))) -> Yes(maker(ts, fs, on, i)):
  match n:
    case 0n:
      Empty.absurd(Yes(maker(ts, fs, on, i)), A.not_lt_zero(i, l))
    case 1n++m:
      each_step(ts, fs, on, m, i, W.tight(maker(ts, fs, on, m), W.sm_at(ts, m), count(ts, fs, on, m), W.sms(ts, m), +z => maker_sm(ts, fs, on, m, z), count_sms(ts, fs, on, m), h), s, W.lt_split(i, m, l),
        +x => +y => each_maker(ts, fs, on, m, i, x, y, s))

def own_sms(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> {W.sms(C.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles))) == PF.smelter_count(tiles) : Nat}:
  %S.count_shift(tiles) : {W.sms(C.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles))) == _ : Nat}
  W.sms_all(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)))

def makers_few(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>) -> Yes(Nat.is_le(makers(tiles, ins, os, on), PF.smelter_count(tiles))):
  %own_sms(tiles, ins, os) : Yes(Nat.is_le(makers(tiles, ins, os, on), _))
  count_sms(C.ground(tiles, ins, os), C.feeds_here(tiles, ins, os), on, List.length(&2, B.Tile, B.shift(tiles)))

def is_maker(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>, +hk: Yes(Nat.is_le(PF.smelter_count(tiles), makers(tiles, ins, os, on))), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti))) ->
    Yes(maker(C.ground(tiles, ins, os), C.feeds_here(tiles, ins, os), on, i)):
  each_maker(C.ground(tiles, ins, os), C.feeds_here(tiles, ins, os), on, List.length(&2, B.Tile, B.shift(tiles)), i,
    (%Equal.sym(Nat, W.sms(C.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles))), PF.smelter_count(tiles), own_sms(tiles, ins, os)) : Yes(Nat.is_le(_, makers(tiles, ins, os, on))) hk),
    W.get_lt(B.shift(tiles), i, ti, ei),
    (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, C.ground(tiles, ins, os), i), Some{ti}, W.up_tile(tiles, ins, os, i, ti, ei)) : Yes(PF.sm_of(_)) si))

# A maker's coal comes from somewhere.
def coal_way(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +i: Nat, +h: Yes(maker(ts, fs, on, i))) -> (&r:+List<C.Stop> -> C.Lives(False{}, fs, ts, M.Coal{}, C.body(i), r)):
  +l = C.lit(List.get(&2, B.Part, C.site_parts(ts, on), i))
  +c = C.has(C.reach(False{}, fs, ts, M.Coal{}), C.body(i))
  +s = C.has(C.reach(False{}, fs, ts, M.Sand{}), C.body(i))
  +o = C.has(C.reach(True{}, Nil{}, ts, M.Silicon{}), C.body(i))
  C.reached(False{}, fs, ts, M.Coal{}, C.body(i), Pl.and_l(c, s && o, Pl.and_r(l, c && (s && o), h)))

# ---- The block's place in the box ----

# The cell c of the box and the three right of it and above are Node tiles.
def Seat(+tiles: +List<B.Tile>) -> Type:
  &c: S.Cell -> M.Both(Yes(S.node_in(tiles, c)), M.Both(Yes(S.node_in(tiles, Sc.right(c))), M.Both(Yes(S.node_in(tiles, Sc.above(c))), M.Both(Yes(S.node_in(tiles, Sc.right(Sc.above(c)))),
    Yes(S.has(S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))), c))))))

def inside(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k: Yes(S.on_k(tiles, True{}, x, y))) -> S.Inside(B.bounds(tiles), x, y):
  S.in_parts(B.bounds(tiles), x, y, S.und_in(tiles, B.bounds(tiles), x, y, S.boxed_all(tiles), S.on_und(tiles, True{}, x, y, k)))

def next_col(+l: Nat, +d: Nat, +x: Nat, +p: {Nat.add(l, 1n+d) == 1n+x : Nat}) -> {Nat.add(l, 2n+d) == 2n+x : Nat}:
  Equal.trans(Nat, Nat.add(l, 2n+d), 1n+Nat.add(l, 1n+d), 2n+x, A.add_succ(l, 1n+d), A.succ_cong(Nat.add(l, 1n+d), 1n+x, p))

def down_one(+n: Nat, w: Nat, h: Yes(Nat.is_le(1n+n, w))) -> Yes(Nat.is_le(n, A.pred(w))):
  match w:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(n, 0n)), A.false_true(h))
    case 1n+m:
      h

def seat_made(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k1: Yes(S.on_k(tiles, True{}, x, y)), +k2: Yes(S.on_k(tiles, True{}, 1n+x, y)), +k3: Yes(S.on_k(tiles, True{}, x, 1n+y)), +k4: Yes(S.on_k(tiles, True{}, 1n+x, 1n+y)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(1n+x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(1n+y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +d: Nat, +e: Nat, +p: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat}) -> Seat(tiles):
  +b = {B.bounds(tiles) : B.Bounds}
  +l = {PF.lo(Pl.X{}, b) : Nat}
  +o = {PF.lo(Pl.Y{}, b) : Nat}
  +r = {PF.hi(Pl.X{}, b) : Nat}
  +u = {PF.hi(Pl.Y{}, b) : Nat}
  +p2 = {next_col(l, d, x, p) : {Nat.add(l, 2n+d) == 2n+x : Nat}}
  +q2 = {next_col(o, e, y, q) : {Nat.add(o, 2n+e) == 2n+y : Nat}}
  (S.Cell{1n+d, 1n+e},
    (S.on_site(tiles, l, o, True{}, x, y, 1n+d, 1n+e, p, q, k1),
    (S.on_site(tiles, l, o, True{}, 1n+x, y, 2n+d, 1n+e, p2, q, k2),
    (S.on_site(tiles, l, o, True{}, x, 1n+y, 1n+d, 2n+e, p, q2, k3),
    (S.on_site(tiles, l, o, True{}, 1n+x, 1n+y, 2n+d, 2n+e, p2, q2, k4),
      S.in_cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles)), 1n+d, 1n+e, {==},
        down_one(1n+d, S.box_w(tiles), S.col_low(l, r, x, d, p, A.lt_le(l, r, A.le_lt_trans(l, x, r, x1, A.lt_trans(x, 1n+x, r, A.lt_succ(x), x2))), x2)), {==},
        down_one(1n+e, S.box_h(tiles), S.col_low(o, u, y, e, q, A.lt_le(o, u, A.le_lt_trans(o, y, u, y1, A.lt_trans(y, 1n+y, u, A.lt_succ(y), y2))), y2))))))))

def seat_at(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k1: Yes(S.on_k(tiles, True{}, x, y)), +k2: Yes(S.on_k(tiles, True{}, 1n+x, y)), +k3: Yes(S.on_k(tiles, True{}, x, 1n+y)), +k4: Yes(S.on_k(tiles, True{}, 1n+x, 1n+y)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(1n+x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(1n+y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    c1: S.At(PF.lo(Pl.X{}, B.bounds(tiles)), x), c2: S.At(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) -> Seat(tiles):
  (+d, p) = c1
  (+e, q) = c2
  seat_made(tiles, x, y, k1, k2, k3, k4, x1, x2, y1, y2, d, e, p, q)

def seat_in(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k1: Yes(S.on_k(tiles, True{}, x, y)), +k2: Yes(S.on_k(tiles, True{}, 1n+x, y)), +k3: Yes(S.on_k(tiles, True{}, x, 1n+y)), +k4: Yes(S.on_k(tiles, True{}, 1n+x, 1n+y)),
    i: S.Inside(B.bounds(tiles), x, y), j: S.Inside(B.bounds(tiles), 1n+x, 1n+y)) -> Seat(tiles):
  (i1, i2) = i
  (+x1, x0) = i1
  (+y1, y0) = i2
  (j1, j2) = j
  (x3, x2) = j1
  (y3, y2) = j2
  seat_at(tiles, x, y, k1, k2, k3, k4, x1, x2, y1, y2, S.at_col(PF.lo(Pl.X{}, B.bounds(tiles)), x, x1), S.at_col(PF.lo(Pl.Y{}, B.bounds(tiles)), y, y1))

def seat(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k1: Yes(S.on_k(tiles, True{}, x, y)), +k2: Yes(S.on_k(tiles, True{}, 1n+x, y)), +k3: Yes(S.on_k(tiles, True{}, x, 1n+y)), +k4: Yes(S.on_k(tiles, True{}, 1n+x, 1n+y))) -> Seat(tiles):
  seat_in(tiles, x, y, k1, k2, k3, k4, inside(tiles, x, y, k1), inside(tiles, 1n+x, 1n+y, k4))

# ---- The free cell a maker touches ----

# What stands on x, y is not on v.
def off_node(+tiles: +List<B.Tile>, +v: S.Cell, +x: Nat, +y: Nat, +a: Nat, +b: Nat, +ex: {x == Nat.add(S.base_x(tiles), a) : Nat}, +ey: {y == Nat.add(S.base_y(tiles), b) : Nat}, h: W.Stand(tiles, v, x, y)) -> Yes(Bool.not(S.same(v, S.Cell{a, b}))):
  (+c, h1) = h
  (+d, h2) = h1
  (+fx, h3) = h2
  (+fy, f) = h3
  +ac = {A.add_cancel_l(S.base_x(tiles), c, a, Equal.trans(Nat, Nat.add(S.base_x(tiles), c), x, Nat.add(S.base_x(tiles), a), Equal.sym(Nat, x, Nat.add(S.base_x(tiles), c), fx), ex)) : {c == a : Nat}}
  +bd = {A.add_cancel_l(S.base_y(tiles), d, b, Equal.trans(Nat, Nat.add(S.base_y(tiles), d), y, Nat.add(S.base_y(tiles), b), Equal.sym(Nat, y, Nat.add(S.base_y(tiles), d), fy), ey)) : {d == b : Nat}}
  +g = {S.Cell{c, d} : S.Cell}
  %ac : Yes(Bool.not(S.same(v, S.Cell{_, b})))
  %bd : Yes(Bool.not(S.same(v, S.Cell{c, _})))
  Pl.and_r(Bool.not(S.taken(S.drawing(tiles), g)), Bool.not(S.same(v, g)),
    Pl.and_r(S.in_box(S.box_w(tiles), S.box_h(tiles), g), Bool.not(S.taken(S.drawing(tiles), g)) && Bool.not(S.same(v, g)), f))

def open_has(xs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +c: S.Cell, +x: S.Cell, y: Yes(S.has(xs, x)), +o: Yes(Sc.open(w, h, ss, c, x))) -> Yes(Sc.some_open(xs, w, h, ss, c)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case Con{+b, +r}:
      S.either(S.same(b, x), S.has(r, x), Yes(Sc.some_open(b <> r, w, h, ss, c)), y,
        +z => PF.or_l(Sc.open(w, h, ss, c, b), Sc.some_open(r, w, h, ss, c), (%Equal.sym(S.Cell, b, x, S.same_eq(b, x, z)) : Yes(Sc.open(w, h, ss, c, _)) o)),
        z => PF.or_r(Sc.open(w, h, ss, c, b), Sc.some_open(r, w, h, ss, c), open_has(r, w, h, ss, c, x, z, o)))

# A tile of a block q that is no smelter and no node, on the edge of the smelter at g, l.
def open_tile(+tiles: +List<B.Tile>, +c: S.Cell, +g: Nat, +l: Nat, +ti: B.Tile, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +u: Nat, +v: Nat, +ed: Yes(W.edge_of(ti, u, v)),
    +a: Nat, +b: Nat, +ex: {u == Nat.add(S.base_x(tiles), a) : Nat}, +ey: {v == Nat.add(S.base_y(tiles), b) : Nat}, +f: Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c, S.Cell{a, b})),
    s2: W.Stand(tiles, Sc.right(c), u, v), s3: W.Stand(tiles, Sc.above(c), u, v), s4: W.Stand(tiles, Sc.right(Sc.above(c)), u, v)) ->
    Yes(Sc.some_open(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c)):
  +x = {S.Cell{a, b} : S.Cell}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +i = {S.in_box(S.box_w(tiles), S.box_h(tiles), x) : Bool}
  +t = {Bool.not(S.taken(ss, x)) : Bool}
  +n1 = {Bool.not(S.same(c, x)) : Bool}
  +n2 = {Bool.not(S.same(Sc.right(c), x)) : Bool}
  +n3 = {Bool.not(S.same(Sc.above(c), x)) : Bool}
  +n4 = {Bool.not(S.same(Sc.right(Sc.above(c)), x)) : Bool}
  +f2 = {Pl.and_r(i, t && n1, f) : Yes(t && n1)}
  open_has(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), ss, c, x,
    W.in_ring(S.base_x(tiles), S.base_y(tiles), g, l, a, b,
      (%ex : Yes(W.edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, _, Nat.add(S.base_y(tiles), b))) %ey : Yes(W.edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, u, _))
       W.edge_at(ti, S.base_x(tiles), S.base_y(tiles), g, l, u, v, kc, ed))),
    Pl.and_i(i, t && (n1 && (n2 && (n3 && n4))), Pl.and_l(i, t && n1, f),
      Pl.and_i(t, n1 && (n2 && (n3 && n4)), Pl.and_l(t, n1, f2), Pl.and_i(n1, n2 && (n3 && n4), Pl.and_r(t, n1, f2),
        Pl.and_i(n2, n3 && n4, off_node(tiles, Sc.right(c), u, v, a, b, ex, ey, s2), Pl.and_i(n3, n4, off_node(tiles, Sc.above(c), u, v, a, b, ex, ey, s3), off_node(tiles, Sc.right(Sc.above(c)), u, v, a, b, ex, ey, s4)))))))

def open_from(+tiles: +List<B.Tile>, +c: S.Cell, +g: Nat, +l: Nat, +ti: B.Tile, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +u: Nat, +v: Nat, +ed: Yes(W.edge_of(ti, u, v)),
    s1: W.Stand(tiles, c, u, v), s2: W.Stand(tiles, Sc.right(c), u, v), s3: W.Stand(tiles, Sc.above(c), u, v), s4: W.Stand(tiles, Sc.right(Sc.above(c)), u, v)) ->
    Yes(Sc.some_open(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c)):
  (+a, h1) = s1
  (+b, h2) = h1
  (+ex, h3) = h2
  (+ey, f) = h3
  open_tile(tiles, c, g, l, ti, kc, u, v, ed, a, b, ex, ey, f, s2, s3, s4)

def open_beside(+tiles: +List<B.Tile>, +c: S.Cell, +a: Yes(B.apart(B.shift(tiles))), +v1: Yes(S.node_in(tiles, c)), +v2: Yes(S.node_in(tiles, Sc.right(c))), +v3: Yes(S.node_in(tiles, Sc.above(c))), +v4: Yes(S.node_in(tiles, Sc.right(Sc.above(c)))),
    +g: Nat, +l: Nat, +ti: B.Tile, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +j: Nat, +q: B.Tile, +ej: W.TileAt(B.shift(tiles), j, q), +pk: Yes(Bool.not(W.plain(q))), b: W.Beside(q, ti)) ->
    Yes(Sc.some_open(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c)):
  (+u, b1) = b
  (+v, b2) = b1
  (+cv, ed) = b2
  +ns = {W.not_plain_sm(q, pk) : Yes(Bool.not(PF.sm(q)))}
  +nn = {W.not_plain_nd(q, pk) : Yes(Bool.not(PF.nd(q)))}
  open_from(tiles, c, g, l, ti, kc, u, v, ed, W.stand(tiles, a, c, v1, j, q, ej, ns, nn, u, v, cv), W.stand(tiles, a, Sc.right(c), v2, j, q, ej, ns, nn, u, v, cv),
    W.stand(tiles, a, Sc.above(c), v3, j, q, ej, ns, nn, u, v, cv), W.stand(tiles, a, Sc.right(Sc.above(c)), v4, j, q, ej, ns, nn, u, v, cv))

def open_hop(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +c: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))),
    +v1: Yes(S.node_in(tiles, c)), +v2: Yes(S.node_in(tiles, Sc.right(c))), +v3: Yes(S.node_in(tiles, Sc.above(c))), +v4: Yes(S.node_in(tiles, Sc.right(Sc.above(c)))),
    +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i)))) ->
    Yes(Sc.some_open(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c)):
  open_beside(tiles, c, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), v1, v2, v3, v4, g, l, ti, kc, j, q, ej,
    W.no_plain(q, ti, si, C.ground(tiles, ins, os), j, X.coal_how(tiles, ins, os, c, a, ok, v1, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq), Pl.decide(W.plain(q))),
    W.beside_of(q, ti, W.how_meets(q, ti, si, C.ground(tiles, ins, os), j, X.coal_how(tiles, ins, os, c, a, ok, v1, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq))))

def open_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +c: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))),
    +v1: Yes(S.node_in(tiles, c)), +v2: Yes(S.node_in(tiles, Sc.right(c))), +v3: Yes(S.node_in(tiles, Sc.above(c))), +v4: Yes(S.node_in(tiles, Sc.right(Sc.above(c)))),
    +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), f: X.FirstIn(tiles, ins, os, i, ti, M.Coal{})) ->
    Yes(Sc.some_open(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c)):
  (+j, f1) = f
  (+d, f2) = f1
  (+n1, f3) = f2
  (+q, f4) = f3
  (+ej, hq) = f4
  open_hop(tiles, ins, os, c, a, ok, v1, v2, v3, v4, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq)

def open_way(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +c: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +wo: C.World(tiles, ins, os),
    +v1: Yes(S.node_in(tiles, c)), +v2: Yes(S.node_in(tiles, Sc.right(c))), +v3: Yes(S.node_in(tiles, Sc.above(c))), +v4: Yes(S.node_in(tiles, Sc.right(Sc.above(c)))),
    +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})),
    x: (&r:+List<C.Stop> -> C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), r))) ->
    Yes(Sc.some_open(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c)):
  (+r, lv) = x
  open_in(tiles, ins, os, c, a, ok, v1, v2, v3, v4, i, ti, ei, si, g, l, kc, X.first_in(r, tiles, ins, os, c, a, ok, v1, i, ti, ei, si, g, l, kc, wo, M.Coal{}, lv))

def open_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>, +hk: Yes(Nat.is_le(PF.smelter_count(tiles), makers(tiles, ins, os, on))), +c: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +wo: C.World(tiles, ins, os), +v1: Yes(S.node_in(tiles, c)), +v2: Yes(S.node_in(tiles, Sc.right(c))), +v3: Yes(S.node_in(tiles, Sc.above(c))), +v4: Yes(S.node_in(tiles, Sc.right(Sc.above(c)))),
    s: S.Cell, at: W.Placed(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s)) -> Yes(Sc.some_open(S.ring(s), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c)):
  match s:
    case S.Cell{+g, +l}:
      (+i, h1) = at
      (+ti, h2) = h1
      (+ei, +kc) = h2
      +si = {W.corner_sm(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l}, kc) : Yes(PF.sm(ti))}
      open_way(tiles, ins, os, c, a, ok, wo, v1, v2, v3, v4, i, ti, ei, si, g, l, kc,
        coal_way(C.ground(tiles, ins, os), C.feeds_here(tiles, ins, os), on, i, is_maker(tiles, ins, os, on, hk, i, ti, ei, si)))

# If every smelter is needed, each touches a cell for its coal.
def touches(qs: +List<S.Cell>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>, +hk: Yes(Nat.is_le(PF.smelter_count(tiles), makers(tiles, ins, os, on))), +c: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +wo: C.World(tiles, ins, os), +v1: Yes(S.node_in(tiles, c)), +v2: Yes(S.node_in(tiles, Sc.right(c))), +v3: Yes(S.node_in(tiles, Sc.above(c))), +v4: Yes(S.node_in(tiles, Sc.right(Sc.above(c)))),
    +e: Yes(S.every(qs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)))) -> Yes(Sc.all_open(qs, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c)):
  match qs:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      +us = {B.shift(tiles) : +List<B.Tile>}
      +e1 = {Pl.and_l(S.corner_at(us, S.base_x(tiles), S.base_y(tiles), s), S.every(r, us, S.base_x(tiles), S.base_y(tiles)), e) : Yes(S.corner_at(us, S.base_x(tiles), S.base_y(tiles), s))}
      Pl.and_i(Sc.some_open(S.ring(s), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c), Sc.all_open(r, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), c),
        open_at(tiles, ins, os, on, hk, c, a, ok, wo, v1, v2, v3, v4, s, W.corner_tile(us, S.base_x(tiles), S.base_y(tiles), s, e1)),
        touches(r, tiles, ins, os, on, hk, c, a, ok, wo, v1, v2, v3, v4, Pl.and_r(S.corner_at(us, S.base_x(tiles), S.base_y(tiles), s), S.every(r, us, S.base_x(tiles), S.base_y(tiles)), e)))

# ---- No room ----

def not_over(+tiles: +List<B.Tile>, +c: S.Cell, +a: Yes(B.apart(B.shift(tiles))), +v1: Yes(S.node_in(tiles, c)), +v2: Yes(S.node_in(tiles, Sc.right(c))), +v3: Yes(S.node_in(tiles, Sc.above(c))), +v4: Yes(S.node_in(tiles, Sc.right(Sc.above(c)))),
    y: Yes(Sc.over(S.drawing(tiles), c))) -> Empty:
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  S.either(S.taken(ss, c) || S.taken(ss, Sc.right(c)), S.taken(ss, Sc.above(c)) || S.taken(ss, Sc.right(Sc.above(c))), Empty, y,
    z => S.either(S.taken(ss, c), S.taken(ss, Sc.right(c)), Empty, z, t => S.node_free(tiles, c, a, v1, t), t => S.node_free(tiles, Sc.right(c), a, v2, t)),
    z => S.either(S.taken(ss, Sc.above(c)), S.taken(ss, Sc.right(Sc.above(c))), Empty, z, t => S.node_free(tiles, Sc.above(c), a, v3, t), t => S.node_free(tiles, Sc.right(Sc.above(c)), a, v4, t)))

def no_room(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>, +g: Nat, +k: Nat, cl: Sc.Clean(13n, k, g), +gg: Yes(Nat.is_le(g, 28n)), +km: Yes(Nat.is_le(k, makers(tiles, ins, os, on))),
    +a: Yes(B.apart(PF.ground(tiles, ins, os))), +wo: C.World(tiles, ins, os), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +sm: Yes(Nat.is_lt(0n, B.smelters(tiles))), st: Seat(tiles), +z: Yes(Nat.is_lt(PF.area_of(B.bounds(tiles)), g))) -> Empty:
  (+c, s1) = st
  (+v1, s2) = s1
  (+v2, s3) = s2
  (+v3, s4) = s3
  (+v4, i) = s4
  +a1 = {PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a) : Yes(B.apart(B.shift(tiles)))}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +m = {makers(tiles, ins, os, on) : Nat}
  +le = {Nat.is_le(S.len(ss), k) : Bool}
  +op = {Sc.all_open(ss, w, h, ss, c) : Bool}
  +sh = {Sc.shut_at(S.cells(A.pred(w), A.pred(h)), k, w, h, ss, c, i,
    Sc.box_met(tiles, 13n, {==}, g, k, cl, gg, S.wide_two(tiles, Pl.X{}, sm), S.wide_two(tiles, Pl.Y{}, sm), a1, A.le_trans(k, m, PF.smelter_count(tiles), km, makers_few(tiles, ins, os, on)), z)) : Yes(Sc.shut(k, w, h, ss, c))}
  +no = {PF.or_no(Sc.over(ss, c), le && Bool.not(op), Pl.not_i(Sc.over(ss, c), y => not_over(tiles, c, a1, v1, v2, v3, v4, y)), sh) : Yes(le && Bool.not(op))}
  +hk = {A.le_trans(PF.smelter_count(tiles), S.len(ss), m, Sc.drawn_all(tiles, a1), A.le_trans(S.len(ss), k, m, Pl.and_l(le, Bool.not(op), no), km)) : Yes(Nat.is_le(PF.smelter_count(tiles), m))}
  Pl.not_yes(op, Pl.and_r(le, Bool.not(op), no), touches(ss, tiles, ins, os, on, hk, c, a, ok, wo, v1, v2, v3, v4, S.drawn(tiles)))

# ---- The least area ----

# The least area for the work of m smelters.
def room(m: Nat) -> Nat:
  match m:
    case 0n:
      0n
    case 1n:
      8n
    case 2n:
      12n
    case 3n:
      18n
    case 4n:
      24n
    case 5n+k:
      28n

def not_less(+g: Nat, +a: Nat, no: Yes(Nat.is_lt(a, g)) -> Empty, o: Yes(Nat.is_lt(a, g)) | Yes(Nat.is_le(g, a))) -> Yes(Nat.is_le(g, a)):
  match o:
    case Inl{z}:
      Empty.absurd(Yes(Nat.is_le(g, a)), no(z))
    case Inr{z}:
      z

def room_le(m: Nat, +a: Nat, h1: Yes(Nat.is_le(1n, m)) -> Yes(Nat.is_le(8n, a)), h2: Yes(Nat.is_le(2n, m)) -> Yes(Nat.is_le(12n, a)), h3: Yes(Nat.is_le(3n, m)) -> Yes(Nat.is_le(18n, a)),
    h4: Yes(Nat.is_le(4n, m)) -> Yes(Nat.is_le(24n, a)), h5: Yes(Nat.is_le(5n, m)) -> Yes(Nat.is_le(28n, a))) -> Yes(Nat.is_le(room(m), a)):
  match m:
    case 0n:
      A.zero_le(a)
    case 1n:
      h1({==})
    case 2n:
      h2({==})
    case 3n:
      h3({==})
    case 4n:
      h4({==})
    case 5n++k:
      h5(A.zero_le(k))

def room_facts(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +on: +List<Bool>, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +wo: C.World(tiles, ins, os),
    +x: Nat, +y: Nat, +k1: Yes(S.on_k(tiles, True{}, x, y)), +k2: Yes(S.on_k(tiles, True{}, 1n+x, y)), +k3: Yes(S.on_k(tiles, True{}, x, 1n+y)), +k4: Yes(S.on_k(tiles, True{}, 1n+x, 1n+y)),
    f: S.Facts(tiles, ins, os)) -> Yes(Nat.is_le(room(makers(tiles, ins, os, on)), PF.area_of(B.bounds(tiles)))):
  (+sm, f1) = f
  (so, f2) = f1
  (+ok, f3) = f2
  +t = {PF.area_of(B.bounds(tiles)) : Nat}
  room_le(makers(tiles, ins, os, on), t,
    +km => not_less(8n, t, +z => no_room(tiles, ins, os, on, 8n, 1n, Sc.seen_1(), {==}, km, a, wo, ok, sm, seat(tiles, x, y, k1, k2, k3, k4), z), A.lt_or_ge(t, 8n)),
    +km => not_less(12n, t, +z => no_room(tiles, ins, os, on, 12n, 2n, Sc.seen_2(), {==}, km, a, wo, ok, sm, seat(tiles, x, y, k1, k2, k3, k4), z), A.lt_or_ge(t, 12n)),
    +km => not_less(18n, t, +z => no_room(tiles, ins, os, on, 18n, 3n, Sc.seen_3(), {==}, km, a, wo, ok, sm, seat(tiles, x, y, k1, k2, k3, k4), z), A.lt_or_ge(t, 18n)),
    +km => not_less(24n, t, +z => no_room(tiles, ins, os, on, 24n, 4n, Sc.seen_4(), {==}, km, a, wo, ok, sm, seat(tiles, x, y, k1, k2, k3, k4), z), A.lt_or_ge(t, 24n)),
    +km => not_less(28n, t, +z => no_room(tiles, ins, os, on, 28n, 5n, Sc.seen_5(), {==}, km, a, wo, ok, sm, seat(tiles, x, y, k1, k2, k3, k4), z), A.lt_or_ge(t, 28n)))

def area_same(b: B.Bounds) -> {PF.area_of(b) == F.area_of(b) : Nat}:
  match b:
    case B.Bounds{l, o, r, t}:
      {==}

# A legal design with Node tiles on a 2x2 square, whatever has power in it (on):
# its area is at least room(m), with m the makers.
law power_room:
  for +w: Nat
  for +h: Nat
  for +tiles: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +os: +List<P.Outlet>
  for +grid: +List<Game.Link>
  for +q: Rate.Request
  for +on: +List<Bool>
  for +lg: Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q))
  for +x: Nat
  for +y: Nat
  for +k1: Yes(S.on_k(tiles, True{}, x, y))
  for +k2: Yes(S.on_k(tiles, True{}, 1n+x, y))
  for +k3: Yes(S.on_k(tiles, True{}, x, 1n+y))
  for +k4: Yes(S.on_k(tiles, True{}, 1n+x, 1n+y))
  Yes(Nat.is_le(room(makers(tiles, ins, os, on)), F.area(B.Design{B.Layout{w, h, tiles}, ins, os, grid})))

def power_room(w, h, tiles, ins, os, grid, q, on, lg, x, y, k1, k2, k3, k4):
  +d = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
  +pl = {B.placed(d) : Bool}
  +po = {B.ports_ok(d, q) : Bool}
  %area_same(B.bounds(tiles)) : Yes(Nat.is_le(room(makers(tiles, ins, os, on)), _))
  room_facts(tiles, ins, os, on, Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(pl, po, lg)), C.world_of(w, h, tiles, ins, os, grid, q, lg),
    x, y, k1, k2, k3, k4, S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(pl, po, lg)))
