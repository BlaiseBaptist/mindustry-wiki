import Base
import ./Arith.bend as A
import ./Beside.bend as Be
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./NoCross.bend as N
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rooms3.bend as R3
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Top.bend as Top
import ./Yield.bend as Y

# The size limits of NoCross.bend from less than Flow.NoLeak. The small boxes these limits are about
# leave little room beside the leaking unloader: every other smelter it touches has three neighbours at
# most, itself included, but for smelters and nodes. NoLeak is asked for only for such prints (NoTight).

# ---- On the drawing ----

def or_if(a: Bool, b: Bool, f: W.Yes(Bool.not(a)) -> W.Yes(b), d: W.Yes(a) | W.Yes(Bool.not(a))) -> W.Yes(a || b):
  match d:
    case Inl{x}:
      PF.or_l(a, b, x)
    case Inr{x}:
      PF.or_r(a, b, f(x))

# Every smelter of ts beside cell c, but for the one at s, has three free cells around it at most.
def narrow(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      (S.same(t, s) || (Bool.not(S.has(S.ring(t), c)) || Nat.is_le(S.len(S.frees(S.ring(t), w, h, ss, v)), 3n))) && narrow(r, s, c, w, h, ss, v)

def narrow_at(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +t: S.Cell, +y: W.Yes(S.has(ts, t)), +n: W.Yes(Bool.not(S.same(t, s))), +r: W.Yes(S.has(S.ring(t), c)), +x: W.Yes(narrow(ts, s, c, w, h, ss, v))) ->
    W.Yes(Nat.is_le(S.len(S.frees(S.ring(t), w, h, ss, v)), 3n)):
  match ts:
    case Nil{}:
      Empty.absurd(W.Yes(Nat.is_le(S.len(S.frees(S.ring(t), w, h, ss, v)), 3n)), A.false_true(y))
    case Con{+b, +m}:
      +z = {S.same(b, s) || (Bool.not(S.has(S.ring(b), c)) || Nat.is_le(S.len(S.frees(S.ring(b), w, h, ss, v)), 3n)) : Bool}
      S.either(S.same(b, t), S.has(m, t), W.Yes(Nat.is_le(S.len(S.frees(S.ring(t), w, h, ss, v)), 3n)), y,
        +e => S.second(S.has(S.ring(t), c), Nat.is_le(S.len(S.frees(S.ring(t), w, h, ss, v)), 3n), PF.or_no(S.same(t, s), Bool.not(S.has(S.ring(t), c)) || Nat.is_le(S.len(S.frees(S.ring(t), w, h, ss, v)), 3n), n,
          (%S.same_eq(b, t, e) : W.Yes(S.same(_, s) || (Bool.not(S.has(S.ring(_), c)) || Nat.is_le(S.len(S.frees(S.ring(_), w, h, ss, v)), 3n))) Pl.and_l(z, narrow(m, s, c, w, h, ss, v), x))), r),
        +e => narrow_at(m, s, c, w, h, ss, v, t, e, n, r, Pl.and_r(z, narrow(m, s, c, w, h, ss, v), x)))

# As Flow.settled, but a leak that isn't narrow counts as settled too: there are none in the boxes.
def settled(fs: +List<S.Cell>, +s: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{+c, Nil{}}:
      S.some(S.frees(S.around(c), w, h, ss, v)) || ((Nat.is_le(2n, W.outer_sides(w, h, c)) && W.beside(ss, s, c)) || Bool.not(narrow(ss, s, c, w, h, ss, v)))
    case Con{c, Con{d, r}}:
      True{}

# ---- On the tiles ----

# Every smelter of qs, from place j on, that touches tk, but for the one at place i, has at most three
# neighbours but for smelters and nodes.
def lean(qs: +List<B.Tile>, +us: +List<B.Tile>, +j: Nat, +n: Nat, +i: Nat, +tk: B.Tile) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      (Nat.is_eq(j, i) || (Bool.not(PF.sm(q) && W.meets(tk, q)) || Nat.is_le(W.ways(us, 0n, n, q), 3n))) && lean(r, us, 1n+j, n, i, tk)

# A leaking unloader, as in Flow.Leaky, with lean smelters beside it.
def Tight(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>) -> Type:
  &i: Nat -> (&ti: B.Tile -> (&k: Nat -> (&tk: B.Tile -> (((W.TileAt(B.shift(tiles), i, ti) & W.Yes(PF.sm(ti))) & ((W.TileAt(B.shift(tiles), k, tk) & W.Yes(W.alone(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), ti, k))) & W.Leaks(tiles, ins, os, tk))) &
    (W.Yes(lean(B.shift(tiles), C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), i, tk)) & (W.Yes(W.hush(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), tk)) & W.Yes(W.touched(B.touching(tk, ti)))))))))

def lean3(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +na: W.Yes(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), +j: Nat, +t: B.Tile, +ej: W.TileAt(B.shift(tiles), j, t), +n: W.Yes(Bool.not(Nat.is_eq(j, i))), +u: Nat, +w: Nat, +e: W.Yes(W.edge_of(t, u, w)), +eu: {u == Nat.add(S.base_x(tiles), cx) : Nat}, +ew: {w == Nat.add(S.base_y(tiles), cy) : Nat},
    +d: S.Cell, +y: W.Yes(S.has(S.drawing(tiles), d)), +z: W.Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d))) -> W.Yes(Nat.is_le(W.ways(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), t), 3n)):
  A.le_trans(W.ways(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), t), S.len(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), 3n, W.ways_len(tiles, ins, os, v, a, ok, nv, j, t, ej, d, z),
    narrow_at(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, d, y, W.one_corner(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, j, t, ej, d, z, n), W.ring_two(tiles, cx, cy, t, d, z, u, w, e, eu, ew), na))

def lean2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +na: W.Yes(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), +j: Nat, +t: B.Tile, +ej: W.TileAt(B.shift(tiles), j, t), +n: W.Yes(Bool.not(Nat.is_eq(j, i))), +u: Nat, +w: Nat, +e: W.Yes(W.edge_of(t, u, w)), b: {u == Nat.add(S.base_x(tiles), cx) : Nat} & {w == Nat.add(S.base_y(tiles), cy) : Nat},
    d: W.Cornered(S.drawing(tiles), t, S.base_x(tiles), S.base_y(tiles))) -> W.Yes(Nat.is_le(W.ways(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), t), 3n)):
  (+eu, +ew) = b
  (+x, d1) = d
  (+y, +z) = d1
  lean3(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, na, j, t, ej, n, u, w, e, eu, ew, x, y, z)

def lean1(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +na: W.Yes(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), +j: Nat, +t: B.Tile, +ej: W.TileAt(B.shift(tiles), j, t), +s: W.Yes(PF.sm(t)), +n: W.Yes(Bool.not(Nat.is_eq(j, i))), h: W.Beside(tk, t)) -> W.Yes(Nat.is_le(W.ways(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), t), 3n)):
  (+u, h1) = h
  (+w, h2) = h1
  (+c, +e) = h2
  lean2(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, na, j, t, ej, n, u, w, e, W.at_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, u, w, c), W.drawn_tile(tiles, j, t, ej, s))

def lean_all(qs: +List<B.Tile>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +na: W.Yes(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), +j: Nat, +e: {H.skip(j, B.shift(tiles)) == qs : +List<B.Tile>}) -> W.Yes(lean(qs, C.ground(tiles, ins, os), j, B.tlen(B.shift(tiles)), i, tk)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +x = {Bool.not(PF.sm(q) && W.meets(tk, q)) || Nat.is_le(W.ways(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), q), 3n) : Bool}
      Pl.and_i(Nat.is_eq(j, i) || x, lean(r, C.ground(tiles, ins, os), 1n+j, B.tlen(B.shift(tiles)), i, tk),
        or_if(Nat.is_eq(j, i), x, +n => W.imp_or(PF.sm(q) && W.meets(tk, q), Nat.is_le(W.ways(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), q), 3n),
          +z => lean1(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, na, j, q, W.head_tile(j, q, r, B.shift(tiles), e), Pl.and_l(PF.sm(q), W.meets(tk, q), z), n, W.beside_of(tk, q, Pl.and_r(PF.sm(q), W.meets(tk, q), z))), Pl.decide(PF.sm(q) && W.meets(tk, q))), Pl.decide(Nat.is_eq(j, i))),
        lean_all(r, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, na, 1n+j, W.tail_tiles(j, q, r, B.shift(tiles), e)))

def unl_one(b: B.Block, +h: W.Yes(W.is_unl(b))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.size(B.Smelter{}) == 1n : Nat}, A.false_true(h))
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 1n : Nat}, A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == 1n : Nat}, A.false_true(h))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == 1n : Nat}, A.false_true(h))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == 1n : Nat}, A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 1n : Nat}, A.false_true(h))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 1n : Nat}, A.false_true(h))
    case B.Bridge{}:
      Empty.absurd({B.size(B.Bridge{}) == 1n : Nat}, A.false_true(h))
    case B.Phase{}:
      Empty.absurd({B.size(B.Phase{}) == 1n : Nat}, A.false_true(h))
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 1n : Nat}, A.false_true(h))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 1n : Nat}, A.false_true(h))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 1n : Nat}, A.false_true(h))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 1n : Nat}, A.false_true(h))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 1n : Nat}, A.false_true(h))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 1n : Nat}, A.false_true(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 1n : Nat}, A.false_true(h))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 1n : Nat}, A.false_true(h))

def leaks_unl(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -tk: B.Tile, h: W.Leaks(tiles, ins, os, tk)) -> W.Leaks(tiles, ins, os, tk) & W.Yes(W.is_unl(B.block_of(tk))):
  (h1, h2) = h
  (u0, s) = h1
  +u = {u0 : W.Yes(W.is_unl(B.block_of(tk)))}
  (((u, s), h2), u)

def cell_self(+x: Nat, +y: Nat) -> W.Yes(S.has([S.Cell{x, y}], S.Cell{x, y})):
  PF.or_l(Nat.is_eq(x, x) && Nat.is_eq(y, y), False{}, Pl.and_i(Nat.is_eq(x, x), Nat.is_eq(y, y), M.nat_same(x), M.nat_same(y)))

def kept_has(yes: Bool, +c: S.Cell, +r: +List<S.Cell>, +d: S.Cell, +rest: Bool, f: W.Yes(S.has(r, d)) -> W.Yes(rest), +h: W.Yes(S.has(S.keep(yes, c, r), d))) -> W.Yes(S.same(c, d) || rest):
  match yes:
    case True{}:
      S.either(S.same(c, d), S.has(r, d), W.Yes(S.same(c, d) || rest), h, +y => PF.or_l(S.same(c, d), rest, y), +y => PF.or_r(S.same(c, d), rest, f(y)))
    case False{}:
      PF.or_r(S.same(c, d), rest, f(h))

# A free cell of a list is in the list.
def ring_has(cs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +d: S.Cell, +y: W.Yes(S.has(S.frees(cs, w, h, ss, v), d))) -> W.Yes(S.has(cs, d)):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      kept_has(S.free(w, h, ss, v, c), c, S.frees(r, w, h, ss, v), d, S.has(r, d), +z => ring_has(r, w, h, ss, v, d, z), y)

def tile_plain(+t: B.Tile, +s: W.Yes(PF.sm(t))) -> W.Yes(W.plain(t)):
  PF.or_l(PF.sm(t), PF.nd(t), s)

# k stands on the ring of i, so it touches i.
def rings(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy}))) -> W.Yes(W.hush(C.ground(tiles, ins, os), 0n, B.tlen(B.shift(tiles)), tk)):
  W.hush_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==})

def beside_i(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), +uk: W.Yes(W.is_unl(B.block_of(tk)))) -> W.Yes(W.touched(B.touching(tk, ti))):
  Be.round_tiles(S.base_x(tiles), S.base_y(tiles), g, l, cx, cy, tk, ti, ring_has(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{cx, cy}, (%Equal.sym(+List<S.Cell>, S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), [S.Cell{cx, cy}], fr) : W.Yes(S.has(_, S.Cell{cx, cy}))
    cell_self(cx, cy))), unl_one(B.block_of(tk), uk), kc, ck, Pl.refute(B.covers(ti, Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy)), +y =>
      Pl.not_yes(W.plain(tk), pk, (%W.tile_same(ti, tk, Equal.trans(Maybe<&2, B.Tile>, Some{ti}, List.get(&2, B.Tile, B.shift(tiles), i), Some{tk}, Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, B.shift(tiles), i), Some{ti}, ei), (%Equal.sym(Nat, i, k, W.one_index(B.shift(tiles), i, k, ti, tk, Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), ei, ek, y, ck)) : W.TileAt(B.shift(tiles), _, tk)
        ek))) : W.Yes(W.plain(_))
        tile_plain(ti, si)))))

def tight_with(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +na: W.Yes(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy})), f: W.Leaks(tiles, ins, os, tk) & W.Yes(W.is_unl(B.block_of(tk)))) -> Tight(tiles, ins, os):
  (lk, uk) = f
  (i, (ti, (k, (tk, (((ei, si), ((ek, W.alone_all(C.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==})), lk)), (lean_all(B.shift(tiles), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, na, 0n, {==}), (rings(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck), beside_i(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, uk))))))))

def tight_made(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +na: W.Yes(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), f: W.Found(tiles, ins, os, cx, cy)) -> Tight(tiles, ins, os):
  (+k, f1) = f
  (+tk, f2) = f1
  (+ek, f3) = f2
  (+pk, f4) = f3
  (+ck, lk) = f4
  tight_with(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, na, k, tk, ek, pk, ck, leaks_unl(tiles, ins, os, tk, lk))


def one_kept(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))), +nq: W.Yes(Bool.not((Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})))), x: W.Yes(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)) | W.Yes(Bool.not(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))) -> W.Bits(Tight(tiles, ins, os), (Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})) || Bool.not(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))):
  match x:
    case Inl{+na}:
      Inl{tight_made(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, na, N.found(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, ov, wx, wy, nq, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq))}
    case Inr{+na}:
      Inr{PF.or_r((Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})), Bool.not(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), na)}

def one_left(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: W.Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))), x: W.Yes((Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))) | W.Yes(Bool.not((Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))))) -> W.Bits(Tight(tiles, ins, os), (Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})) || Bool.not(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))):
  match x:
    case Inl{z}:
      Inr{PF.or_l((Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})), Bool.not(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), z)}
    case Inr{+nq}:
      one_kept(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq, nq, Pl.decide(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))

def one_free(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))),
    c: S.Cell, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [c] : +List<S.Cell>}, x: W.Yes(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))) | W.Yes(Bool.not(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))))) ->
    W.Bits(Tight(tiles, ins, os), S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)) || ((Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), c)) && W.beside(S.drawing(tiles), S.Cell{g, l}, c)) || Bool.not(narrow(S.drawing(tiles), S.Cell{g, l}, c, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))):
  match c x:
    case c Inl{z}:
      Inr{PF.or_l(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), ((Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), c)) && W.beside(S.drawing(tiles), S.Cell{g, l}, c)) || Bool.not(narrow(S.drawing(tiles), S.Cell{g, l}, c, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))), z)}
    case S.Cell{+cx, +cy} Inr{+no}:
      W.bits_r(Tight(tiles, ins, os), S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), ((Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})) || Bool.not(narrow(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))),
        one_left(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq, Pl.decide(Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && W.beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))))

def some_free(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), +j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i))), fs: +List<S.Cell>, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == fs : +List<S.Cell>}, +hit: W.Yes(Nat.is_le(1n, W.hits(fs, tiles, q)))) ->
    W.Bits(Tight(tiles, ins, os), settled(fs, S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match fs:
    case Nil{}:
      Inr{hit}
    case Con{+c, Nil{}}:
      one_free(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq, c, fr, Pl.decide(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))))
    case Con{c, Con{e, r}}:
      Inr{{==}}

def settle_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr), f: N.FirstIn(tiles, ins, os, i, ti, M.Coal{})) -> W.Bits(Tight(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  (+j, f1) = f
  (+d, f2) = f1
  (+n1, f3) = f2
  (+q, f4) = f3
  (+ej, +hq) = f4
  some_free(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, j, d, n1, q, ej, hq, S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), {==},
    W.meet_hit(tiles, ins, os, v, a, ok, nv, i, ti, ei, S.Cell{g, l}, kc, j, q, W.up_tile(tiles, ins, os, j, q, ej), N.own_in(tiles, j, q, ej), W.how_meets(q, ti, si, C.ground(tiles, ins, os), j, N.coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq)),
      W.no_plain(q, ti, si, C.ground(tiles, ins, os), j, N.coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq), Pl.decide(W.plain(q)))))

def settle_i(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: W.Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: W.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), x: C.Trailed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i)) -> W.Bits(Tight(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  (x1, r) = x
  (+cr, l1) = x1
  (x2, x3) = r
  (+sr, l2) = x2
  (+zr, l3) = x3
  +lc = {l1 : C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Coal{}, C.body(i), cr)}
  +ls = {l2 : C.Lives(False{}, C.feeds_here(tiles, ins, os), C.ground(tiles, ins, os), M.Sand{}, C.body(i), sr)}
  +lz = {l3 : C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, os), M.Silicon{}, C.body(i), zr)}
  settle_from(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, ov, wx, wy, cr, lc, sr, ls, zr, lz, N.first_in(cr, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, M.Coal{}, lc))

# ---- Every smelter ----

def all_settled(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+s, r}:
      settled(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v) && all_settled(r, w, h, ss, v)

def settle_1(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: W.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), s: S.Cell, at: W.Placed(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s)) ->
    W.Bits(Tight(tiles, ins, os), settled(S.frees(S.ring(s), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), s, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match s:
    case S.Cell{+g, +l}:
      (+i, h1) = at
      (+ti, h2) = h1
      (+ei, +kc) = h2
      +si = {W.corner_sm(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l}, kc) : W.Yes(PF.sm(ti))}
      settle_i(w, h, tiles, ins, os, grid, v, a, ok, nv, i, ti, ei, si, g, l, kc, C.world_of(w, h, tiles, ins, os, grid, q, lg), ov, wx, wy, N.trails_i(w, h, tiles, ins, os, grid, hk, i, ti, ei, si))

def settle_all(qs: +List<S.Cell>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: W.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +v: S.Cell, +a: W.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: W.Yes(S.node_in(tiles, v)), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +e: W.Yes(S.every(qs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)))) ->
    W.Bits(Tight(tiles, ins, os), all_settled(qs, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match qs:
    case Nil{}:
      Inr{{==}}
    case Con{+s, +r}:
      W.bits_and(Tight(tiles, ins, os), settled(S.frees(S.ring(s), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), s, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), all_settled(r, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v),
        settle_1(w, h, tiles, ins, os, grid, q, lg, hk, v, a, ok, nv, ov, wx, wy, s, W.corner_tile(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s, Pl.and_l(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e))),
        settle_all(r, w, h, tiles, ins, os, grid, q, lg, hk, v, a, ok, nv, ov, wx, wy, Pl.and_r(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e)))

# ---- What is left open ----

def Tighten(d: B.Design) -> Type:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      Tight(tiles, ins, os)

# Flow.NoLeak for lean prints only.
def NoTight() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> W.Yes(Nat.is_lt(0n, n)) -> W.All_needed(q, d, n) -> L.works(q, d, n) -> Tighten(d) -> Empty

def loosen(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, x: Tight(tiles, ins, os)) -> W.Leaky(tiles, ins, os):
  (i, x1) = x
  (ti, x2) = x1
  (k, x3) = x2
  (tk, x4) = x3
  (y, z) = x4
  (i, (ti, (k, (tk, y))))

def loose(d: B.Design, x: Tighten(d)) -> W.Leaking(d):
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      loosen(tiles, ins, os, x)

# So it is the weaker one.
def no_tight(leak: W.NoLeak()) -> NoTight():
  q => +d => n => a => b => c => w => x => leak(q, d, n, a, b, c, w, loose(d, x))

# ---- The boxes ----

def good_two(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  Nat.is_le(2n, S.len(S.rims(S.cells(w, h), w, h, ss, v))) && all_settled(ss, w, h, ss, v)

def none_two(vs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      (S.taken(ss, v) || Bool.not(good_two(w, h, ss, v))) && none_two(r, w, h, ss)

def shut(+w: Nat, +h: Nat, +left: +List<S.Drawing>, +ss: +List<S.Cell>) -> Bool:
  Bool.not(W.within(ss, S.cells(A.pred(w), A.pred(h)))) || (none_two(S.cells(w, h), w, h, ss) || S.listed(left, ss))

def shut_boxes(bs: +List<S.Cell>, +areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      (Bool.not(B.has_nat(areas, Nat.mul(w, h))) || shut(w, h, left, ss)) && shut_boxes(r, areas, left, ss)

def shut_all(ds: +List<S.Drawing>, +top: Nat, +areas: +List<Nat>, +left: +List<S.Drawing>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{S.Drawing{+ss}, r}:
      shut_boxes(S.cells(top, top), areas, left, ss) && shut_all(r, top, areas, left)

def open_box(+areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>, b: S.Cell) -> Bool:
  match b:
    case S.Cell{+w, +h}:
      Bool.not(B.has_nat(areas, Nat.mul(w, h))) || shut(w, h, left, ss)

def none_two_at(vs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, y: W.Yes(S.has(vs, v)), +n: W.Yes(none_two(vs, w, h, ss))) -> W.Yes(S.taken(ss, v) || Bool.not(good_two(w, h, ss, v))):
  match vs:
    case Nil{}:
      Empty.absurd(W.Yes(S.taken(ss, v) || Bool.not(good_two(w, h, ss, v))), A.false_true(y))
    case Con{+u, +r}:
      +a = {S.taken(ss, u) || Bool.not(good_two(w, h, ss, u)) : Bool}
      S.either(S.same(u, v), S.has(r, v), W.Yes(S.taken(ss, v) || Bool.not(good_two(w, h, ss, v))), y,
        +e => (%S.same_eq(u, v, e) : W.Yes(S.taken(ss, _) || Bool.not(good_two(w, h, ss, _))) Pl.and_l(a, none_two(r, w, h, ss), n)),
        z => none_two_at(r, w, h, ss, v, z, Pl.and_r(a, none_two(r, w, h, ss), n)))

def here_box(+areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>, +a: S.Cell, +b: S.Cell, +e: W.Yes(S.same(a, b)), y: W.Yes(open_box(areas, left, ss, a))) -> W.Yes(open_box(areas, left, ss, b)):
  %S.same_eq(a, b, e) : W.Yes(open_box(areas, left, ss, _))
  y

def shut_at(bs: +List<S.Cell>, +areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>, +w: Nat, +h: Nat, y: W.Yes(S.has(bs, S.Cell{w, h})), +m: W.Yes(B.has_nat(areas, Nat.mul(w, h))), +n: W.Yes(shut_boxes(bs, areas, left, ss))) -> W.Yes(shut(w, h, left, ss)):
  match bs:
    case Nil{}:
      Empty.absurd(W.Yes(shut(w, h, left, ss)), A.false_true(y))
    case Con{S.Cell{+i, +j}, +r}:
      +a = {Bool.not(B.has_nat(areas, Nat.mul(i, j))) || shut(i, j, left, ss) : Bool}
      S.either(S.same(S.Cell{i, j}, S.Cell{w, h}), S.has(r, S.Cell{w, h}), W.Yes(shut(w, h, left, ss)), y,
        +e => S.second(B.has_nat(areas, Nat.mul(w, h)), shut(w, h, left, ss), here_box(areas, left, ss, S.Cell{i, j}, S.Cell{w, h}, e, Pl.and_l(a, shut_boxes(r, areas, left, ss), n)), m),
        z => shut_at(r, areas, left, ss, w, h, z, m, Pl.and_r(a, shut_boxes(r, areas, left, ss), n)))

def shut_for(ds: +List<S.Drawing>, +top: Nat, +areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>, y: W.Yes(S.listed(ds, ss)), +n: W.Yes(shut_all(ds, top, areas, left))) -> W.Yes(shut_boxes(S.cells(top, top), areas, left, ss)):
  match ds:
    case Nil{}:
      Empty.absurd(W.Yes(shut_boxes(S.cells(top, top), areas, left, ss)), A.false_true(y))
    case Con{S.Drawing{+cs}, +r}:
      S.either(S.same_cells(cs, ss), S.listed(r, ss), W.Yes(shut_boxes(S.cells(top, top), areas, left, ss)), y,
        +e => (%W.cells_same(cs, ss, e) : W.Yes(shut_boxes(S.cells(top, top), areas, left, _)) Pl.and_l(shut_boxes(S.cells(top, top), areas, left, cs), shut_all(r, top, areas, left), n)),
        z => shut_for(r, top, areas, left, ss, z, Pl.and_r(shut_boxes(S.cells(top, top), areas, left, cs), shut_all(r, top, areas, left), n)))

def shut_in(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +areas: +List<Nat>, +left: +List<S.Drawing>, +v: S.Cell, +n: W.Yes(S.node_in(tiles, v)), +i: W.Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), v)), +a: W.Yes(B.apart(B.shift(tiles))),
    +two: W.Yes(Nat.is_le(2n, S.len(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +y: W.Yes(shut(S.box_w(tiles), S.box_h(tiles), left, S.drawing(tiles))), al: W.Yes(all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))) -> W.Yes(S.listed(left, S.drawing(tiles))):
  +g = {none_two(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)) : Bool}
  PF.or_no(g, S.listed(left, S.drawing(tiles)), Pl.not_i(g, +z =>
    S.either(S.taken(S.drawing(tiles), v), Bool.not(good_two(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), Empty, none_two_at(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, i, z), m => S.node_free(tiles, v, a, n, m),
      m => Pl.not_yes(good_two(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), m, Pl.and_i(Nat.is_le(2n, S.len(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))), all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), two, al)))),
    S.second(W.within(S.drawing(tiles), S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles)))), g || S.listed(left, S.drawing(tiles)), y, W.within_box(tiles)))

def box_shut(+tiles: +List<B.Tile>, +top: Nat, +tt: W.Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +sh: W.Yes(shut_all(spare, top, areas, left)), +on: W.Yes(S.listed(spare, S.drawing(tiles))),
    +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +m: W.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: W.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n))) -> W.Yes(shut(S.box_w(tiles), S.box_h(tiles), left, S.drawing(tiles))):
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +b = {B.bounds(tiles) : B.Bounds}
  +w2 = {S.two_side(b, Pl.X{}, wx) : W.Yes(Nat.is_le(2n, w))}
  +h2 = {S.two_side(b, Pl.Y{}, wy) : W.Yes(Nat.is_le(2n, h))}
  +ar = {(%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {Nat.is_le(_, 27n) == True{} : Bool} z) : W.Yes(Nat.is_le(Nat.mul(w, h), 27n))}
  shut_at(S.cells(top, top), areas, left, S.drawing(tiles), w, h,
    S.in_cells(top, top, w, h, A.lt_le_trans(0n, 2n, w, {==}, w2), A.le_trans(w, 13n, top, S.side_small(w, h, ar, h2, A.le_or_gt(w, 13n)), tt), A.lt_le_trans(0n, 2n, h, {==}, h2),
      A.le_trans(h, 13n, top, S.side_small(h, w, (%A.mul_comm(w, h) : {Nat.is_le(_, 27n) == True{} : Bool} ar), w2, A.le_or_gt(h, 13n)), tt)),
    (%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {B.has_nat(areas, _) == True{} : Bool} m), shut_for(spare, top, areas, left, S.drawing(tiles), on, sh))

def left_in(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: W.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +top: Nat, +tt: W.Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +sh: W.Yes(shut_all(spare, top, areas, left)), +on: W.Yes(S.listed(spare, S.drawing(tiles))), +a: W.Yes(B.apart(PF.ground(tiles, ins, os))),
    +m: W.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: W.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n)), +v: S.Cell, +n: W.Yes(S.node_in(tiles, v)), +i: W.Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), v)), +sm: W.Yes(Nat.is_lt(0n, B.smelters(tiles))), +so: W.Yes(B.some_outlet(os)), +ok: W.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +cc: W.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: W.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) -> W.Bits(Tight(tiles, ins, os), S.listed(left, S.drawing(tiles))):
  +wx = {S.wide_two(tiles, Pl.X{}, sm) : W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles))))}
  +wy = {S.wide_two(tiles, Pl.Y{}, sm) : W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles))))}
  W.bits_map(Tight(tiles, ins, os), all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.listed(left, S.drawing(tiles)), settle_all(S.drawing(tiles), w, h, tiles, ins, os, grid, q, lg, hk, v, a, ok, n, ov, wx, wy, S.drawn(tiles)),
    al => shut_in(w, h, tiles, ins, os, grid, areas, left, v, n, i, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), S.rims_all(tiles, ins, os, v, a, n, wx, wy, so, ok, ov, cc, cs),
      box_shut(tiles, top, tt, areas, spare, left, sh, on, wx, wy, m, z), al))

def left_node(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: W.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +hk: W.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +top: Nat, +tt: W.Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +sh: W.Yes(shut_all(spare, top, areas, left)), +on: W.Yes(S.listed(spare, S.drawing(tiles))), +a: W.Yes(B.apart(PF.ground(tiles, ins, os))),
    +m: W.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: W.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n)), c: S.NodeCell(tiles), f: S.Facts(tiles, ins, os)) -> W.Bits(Tight(tiles, ins, os), S.listed(left, S.drawing(tiles))):
  (+v, r) = c
  (+n, i) = r
  (+sm, f1) = f
  (+so, f2) = f1
  (+ok, f3) = f2
  (+ov, f4) = f3
  (+cc, cs) = f4
  left_in(w, h, tiles, ins, os, grid, q, lg, hk, top, tt, areas, spare, left, sh, on, a, m, z, v, n, i, sm, so, ok, ov, cc, cs)

def left_for(+d: B.Design, +q: Rate.Request, +k: Nat, +top: Nat, +tt: W.Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +cl: S.Clean(top, k, False{}, areas, spare), +sh: W.Yes(shut_all(spare, top, areas, left)),
    +lg: W.Yes(B.legal(d, q)), +p: W.Yes(Nat.is_lt(0n, PF.powered(d))), +s: W.Yes(Nat.is_le(k, S.smelters_of(d))), +hk: W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))),
    +m: W.Yes(B.has_nat(areas, PF.area(d))), +z: W.Yes(Nat.is_le(PF.area(d), 27n))) -> W.Bits(Tighten(d), S.listed(left, S.drawing_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), lg)) : W.Yes(B.apart(PF.ground(tiles, ins, os)))}
      left_node(w, h, tiles, ins, os, grid, q, lg, hk, top, tt, areas, spare, left, sh, S.legal_met(e, q, top, tt, areas, k, False{}, spare, cl, lg, p, s, m, z, {==}), a, m, z,
        S.node_cell(tiles, S.node_find(tiles, S.node_some(w, h, tiles, ins, os, grid, a, p))), S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), lg)))

# ---- The limits ----

def end_with(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +left: +List<S.Drawing>, +al: W.All_needed(q, d, n), leak: NoTight(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n), f: W.Bits(Tighten(d), S.listed(left, S.drawing_of(d)))) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match f:
    case Inl{x}:
      Empty.absurd(W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), leak(q, d, n, want, pn, al, w, x))
    case Inr{y}:
      Empty.absurd(W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), last(al, w, y))

def small_area(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(Tighten(d), S.listed(left, S.drawing_of(d))), +lg: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: W.Yes(Nat.is_le(1n+j, C.makers(d))), +al: W.All_needed(q, d, n), +sx: W.Yes(Nat.is_le(S.smelters_of(d), 1n+j)), leak: NoTight(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n), c: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))) | W.Yes(Nat.is_lt(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len)))) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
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

def exact_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(Tighten(d), S.listed(left, S.drawing_of(d))), +lg: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: W.Yes(Nat.is_le(1n+j, C.makers(d))), +sx: W.Yes(Nat.is_le(S.smelters_of(d), 1n+j)), +al: W.All_needed(q, d, n), leak: NoTight(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n)) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  small_area(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, al, sx, leak, last, w, A.le_or_gt(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d)))

def exact(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(Tighten(d), S.listed(left, S.drawing_of(d))), +lg: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: W.Yes(Nat.is_le(1n+j, C.makers(d))), +sx: W.Yes(Nat.is_le(S.smelters_of(d), 1n+j)), leak: NoTight(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n)) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  +al = {W.pred_least(S.smelters_of(d), j, F.units(M.split(q, Nat.sub(n, 1n))), big, sx) : W.All_needed(q, d, n)}
  exact_go(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, sx, al, leak, last, w)

def sized(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(Tighten(d), S.listed(left, S.drawing_of(d))), +lg: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: W.Yes(Nat.is_le(1n+j, C.makers(d))), more: W.Yes(Nat.is_le(1n+j, PF.powered(d))) -> W.Yes(Nat.is_le(2n+j, S.smelters_of(d))) -> L.works(q, d, n) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), leak: NoTight(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n),
    c: W.Yes(Nat.is_le(2n+j, S.smelters_of(d))) | W.Yes(Nat.is_lt(S.smelters_of(d), 2n+j))) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{y}:
      more(A.le_trans(1n+j, C.makers(d), PF.powered(d), hm, W.makers_pf(d)), y, w)
    case Inr{+y}:
      exact(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, PF.lt_succ_e(S.smelters_of(d), 1n+j, y), leak, last, w)

def limit_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +j: Nat, +big: W.Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: W.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> W.Yes(Nat.is_lt(0n, PF.powered(d))) -> W.Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> W.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> W.Yes(Nat.is_le(PF.area(d), 27n)) -> W.Bits(Tighten(d), S.listed(left, S.drawing_of(d))), more: W.Yes(Nat.is_le(1n+j, PF.powered(d))) -> W.Yes(Nat.is_le(2n+j, S.smelters_of(d))) -> L.works(q, d, n) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), leak: NoTight(), last: W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n),
    c: W.Yes((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))) | W.Yes(Bool.not((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))) -> W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{+y}:
      sized(q, d, n, want, pn, j, big, len, small, left, met, Pl.and_l(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), y), W.makers_need(q, n, C.makers(d), j, want, pn, big, Pl.and_r(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), y)), more, leak, last, w, A.le_or_gt(2n+j, S.smelters_of(d)))
    case Inr{+y}:
      Empty.absurd(W.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), W.not_worked(q, d, n, y, C.worked(q, d, n, w)))

def tight_3() -> W.Yes(shut_all(W.spare_3(), 13n, S.upto(3n, 15n), Nil{})):
  {==}

def tight_4() -> W.Yes(shut_all(W.spare_4(), 13n, S.upto(5n, 19n), S.left_22())):
  {==}

def tight_5() -> W.Yes(shut_all(W.spare_5(), 13n, [24n, 26n], Nil{})):
  {==}

def from_three(leak: NoTight()) -> W.From(61n, 18n):
  +q => +d => +n => +want => +pn => +big => w => W.area_as(18n, d, limit_go(q, d, n, want, pn, 2n, big, 3n, {==}, Nil{}, lg => p => s => hk => +m => z => left_for(d, M.split(q, Nat.sub(n, 1n)), 3n, 13n, {==}, S.upto(3n, 15n), W.spare_3(), Nil{}, W.spare_3_all(), tight_3(), lg, p, s, hk, m, z),
    +p => +s => v => W.more_three(q, d, n, p, s, v), leak, al => v => y => A.false_true(y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))

def from_four(leak: NoTight(), last: W.Last()) -> W.From(91n, 24n):
  +q => +d => +n => +want => +pn => +big => w => W.area_as(24n, d, limit_go(q, d, n, want, pn, 3n, big, 5n, {==}, S.left_22(), lg => p => s => hk => +m => z => left_for(d, M.split(q, Nat.sub(n, 1n)), 4n, 13n, {==}, S.upto(5n, 19n), W.spare_4(), S.left_22(), W.spare_4_all(), tight_4(), lg, p, s, hk, m, z),
    +p => +s => v => W.more_four(q, d, n, p, s, v), leak, al => v => y => last(q, d, n, want, pn, al, v, y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))

def left_five(+d: B.Design, +q: Rate.Request, +lg: W.Yes(B.legal(d, q)), +p: W.Yes(Nat.is_lt(0n, PF.powered(d))), +s: W.Yes(Nat.is_le(5n, S.smelters_of(d))), +hk: W.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))),
    m: W.Yes(B.has_nat(S.upto(5n, 23n), PF.area(d))), +z: W.Yes(Nat.is_le(PF.area(d), 27n)), c: W.Yes(B.has_nat([24n, 26n], PF.area(d))) | W.Yes(B.has_nat([23n, 25n, 27n], PF.area(d)))) -> W.Bits(Tighten(d), S.listed(Nil{}, S.drawing_of(d))):
  match c:
    case Inl{+x}:
      left_for(d, q, 5n, 13n, {==}, [24n, 26n], W.spare_5(), Nil{}, W.spare_5_all(), tight_5(), lg, p, s, hk, x, z)
    case Inr{+x}:
      Inr{S.legal_met(d, q, 13n, {==}, [23n, 25n, 27n], 5n, False{}, Nil{}, S.seen_5_odd(), lg, p, s, x, z, {==})}

def from_five(leak: NoTight()) -> W.From(121n, 28n):
  +q => +d => +n => +want => +pn => +big => w => W.area_as(28n, d, limit_go(q, d, n, want, pn, 4n, big, 5n, {==}, Nil{}, lg => p => s => hk => +m => z => left_five(d, M.split(q, Nat.sub(n, 1n)), lg, p, s, hk, m, z, W.fives_two(PF.area(d), m)),
    +p => +s => v => W.more_five(q, d, n, p, s, v), leak, al => v => y => A.false_true(y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))
