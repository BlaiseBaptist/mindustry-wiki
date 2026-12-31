import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fw
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesCells.bend as Ce
import ./SizesFlood.bend as Fl
import ./SizesGeo.bend as G
import ./SizesKind.bend as K
import ./SizesRole.bend as R
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesWay.bend as W

# From one block of a print to the next it touches there is a way on the board of its drawing.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What is known of the print: no two blocks lie on each other, its node is at v, and three facts of its drawing.
def Ok(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell) -> Data:
  M.Both(Yes(B.apart(PF.ground(tiles, ins, os))), M.Both(Yes(S.node_in(tiles, v)), M.Both(Yes(G.geo(S.box_w(tiles), S.box_h(tiles))), M.Both(Yes(G.no_three(Ce.free_of(tiles), Ce.free_of(tiles))), Yes(K.every_in(S.drawing(tiles), S.cells(S.box_w(tiles), S.box_h(tiles))))))))

def ok_apart(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v)) -> Yes(B.apart(PF.ground(tiles, ins, os))):
  (a, r) = ok
  a

def ok_node(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v)) -> Yes(S.node_in(tiles, v)):
  (a, r) = ok
  (b, s) = r
  b

def ok_geo(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v)) -> Yes(G.geo(S.box_w(tiles), S.box_h(tiles))):
  (a, r) = ok
  (b, s) = r
  (c, t) = s
  c

def ok_three(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v)) -> Yes(G.no_three(Ce.free_of(tiles), Ce.free_of(tiles))):
  (a, r) = ok
  (b, s) = r
  (c, t) = s
  (d, u) = t
  d

def ok_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v)) -> Yes(K.every_in(S.drawing(tiles), S.cells(S.box_w(tiles), S.box_h(tiles)))):
  (a, r) = ok
  (b, s) = r
  (c, t) = s
  (d, u) = t
  u

# ---- Moving both blocks by the same ----

def side(+px: Nat, +py: Nat, +n: Nat, +qx: Nat, +qy: Nat, +m: Nat) -> Maybe<&2, Game.Rot>:
  +ox = Nat.is_lt(px, Nat.add(qx, m)) && Nat.is_lt(qx, Nat.add(px, n))
  +oy = Nat.is_lt(py, Nat.add(qy, m)) && Nat.is_lt(qy, Nat.add(py, n))
  M.toward(oy && Nat.is_eq(qx, Nat.add(px, n)), ox && Nat.is_eq(qy, Nat.add(py, n)), oy && Nat.is_eq(Nat.add(qx, m), px), ox && Nat.is_eq(Nat.add(qy, m), py))

def slide_x(p: Nat, -i: Nat, -py: Nat, -n: Nat, -a: Nat, -qy: Nat, -m: Nat) -> {side(Nat.add(p, i), py, n, Nat.add(p, a), qy, m) == side(i, py, n, a, qy, m) : Maybe<&2, Game.Rot>}:
  match p:
    case 0n:
      {==}
    case 1n+r:
      slide_x(r, i, py, n, a, qy, m)

def slide_y(q: Nat, -px: Nat, -j: Nat, -n: Nat, -qx: Nat, -b: Nat, -m: Nat) -> {side(px, Nat.add(q, j), n, qx, Nat.add(q, b), m) == side(px, j, n, qx, b, m) : Maybe<&2, Game.Rot>}:
  match q:
    case 0n:
      {==}
    case 1n+r:
      slide_y(r, px, j, n, qx, b, m)

def slide_in(p: Nat, -a: Nat, -i: Nat, -n: Nat) -> {M.inside(Nat.add(p, a), Nat.add(p, i), n) == M.inside(a, i, n) : Bool}:
  match p:
    case 0n:
      {==}
    case 1n+r:
      slide_in(r, a, i, n)

# The tile has its lower left cell at c.
def sits(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell) -> Bool:
  match t c:
    case B.Tile{b, x, y, r, s, o, ls} S.Cell{i, j}:
      Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(y, Nat.add(q, j))

def touch_same(t: B.Tile, u: B.Tile, +p: Nat, +q: Nat, c: S.Cell, e: S.Cell, +h: Yes(sits(t, p, q, c)), +g: Yes(sits(u, p, q, e))) -> {B.touching(t, u) == K.touch(c, B.size(B.block_of(t)), e, B.size(B.block_of(u))) : Maybe<&2, Game.Rot>}:
  match t u c e:
    case B.Tile{+b, +x, +y, r, s, o, ls} B.Tile{+b2, +x2, +y2, r2, s2, o2, ls2} S.Cell{+i, +j} S.Cell{+i2, +j2}:
      +n = {B.size(b) : Nat}
      +m = {B.size(b2) : Nat}
      +a = {PF.same_nat(x, Nat.add(p, i), Pl.and_l(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h)) : {x == Nat.add(p, i) : Nat}}
      +c2 = {PF.same_nat(y, Nat.add(q, j), Pl.and_r(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h)) : {y == Nat.add(q, j) : Nat}}
      +d = {PF.same_nat(x2, Nat.add(p, i2), Pl.and_l(Nat.is_eq(x2, Nat.add(p, i2)), Nat.is_eq(y2, Nat.add(q, j2)), g)) : {x2 == Nat.add(p, i2) : Nat}}
      +f = {PF.same_nat(y2, Nat.add(q, j2), Pl.and_r(Nat.is_eq(x2, Nat.add(p, i2)), Nat.is_eq(y2, Nat.add(q, j2)), g)) : {y2 == Nat.add(q, j2) : Nat}}
      %Equal.sym(Nat, x, Nat.add(p, i), a) : {side(_, y, n, x2, y2, m) == side(i, j, n, i2, j2, m) : Maybe<&2, Game.Rot>}
      %Equal.sym(Nat, y, Nat.add(q, j), c2) : {side(Nat.add(p, i), _, n, x2, y2, m) == side(i, j, n, i2, j2, m) : Maybe<&2, Game.Rot>}
      %Equal.sym(Nat, x2, Nat.add(p, i2), d) : {side(Nat.add(p, i), Nat.add(q, j), n, _, y2, m) == side(i, j, n, i2, j2, m) : Maybe<&2, Game.Rot>}
      %Equal.sym(Nat, y2, Nat.add(q, j2), f) : {side(Nat.add(p, i), Nat.add(q, j), n, Nat.add(p, i2), _, m) == side(i, j, n, i2, j2, m) : Maybe<&2, Game.Rot>}
      Equal.trans(Maybe<&2, Game.Rot>, side(Nat.add(p, i), Nat.add(q, j), n, Nat.add(p, i2), Nat.add(q, j2), m), side(i, Nat.add(q, j), n, i2, Nat.add(q, j2), m), side(i, j, n, i2, j2, m), slide_x(p, i, Nat.add(q, j), n, i2, Nat.add(q, j2), m), slide_y(q, i, j, n, i2, j2, m))

# ---- The cells of a tile ----

def within(c: S.Cell, +n: Nat, u: S.Cell) -> Bool:
  match c u:
    case S.Cell{i, j} S.Cell{a, b}:
      M.inside(a, i, n) && M.inside(b, j, n)

def in0(i: Nat, +n: Nat, +h: Yes(Nat.is_lt(0n, n))) -> Yes(M.inside(i, i, n)):
  Fw.self_in(i, n, h)

def in1(i: Nat, +n: Nat, +h: Yes(Nat.is_lt(1n, n))) -> Yes(M.inside(1n+i, i, n)):
  match i:
    case 0n:
      h
    case 1n+r:
      in1(r, n, h)

def in2(i: Nat, +n: Nat, +h: Yes(Nat.is_lt(2n, n))) -> Yes(M.inside(2n+i, i, n)):
  match i:
    case 0n:
      h
    case 1n+r:
      in2(r, n, h)

def hold(+b: S.Cell, +r: +List<S.Cell>, +u: S.Cell, +c: S.Cell, +n: Nat, +y: Yes(within(c, n, b)), h: Yes(S.has(b <> r, u)), f: Yes(S.has(r, u)) -> Yes(within(c, n, u))) -> Yes(within(c, n, u)):
  S.either(S.same(b, u), S.has(r, u), Yes(within(c, n, u)), h, z => (%S.same_eq(b, u, z) : Yes(within(c, n, _)) y), f)

def none_in(-u: S.Cell, -r: Type, h: Yes(S.has(Nil{}, u))) -> r:
  Empty.absurd(r, A.false_true(h))

def block_in1(c: S.Cell, +u: S.Cell, h: Yes(S.has(G.block(1n, c), u))) -> Yes(within(c, 1n, u)):
  match c:
    case S.Cell{+i, +j}:
      hold(S.Cell{i, j}, [], u, S.Cell{i, j}, 1n, Pl.and_i(M.inside(i, i, 1n), M.inside(j, j, 1n), in0(i, 1n, {==}), in0(j, 1n, {==})), h, z0 => none_in(u, Yes(within(S.Cell{i, j}, 1n, u)), z0))

def block_in2(c: S.Cell, +u: S.Cell, h: Yes(S.has(G.block(2n, c), u))) -> Yes(within(c, 2n, u)):
  match c:
    case S.Cell{+i, +j}:
      hold(S.Cell{i, j}, [S.Cell{1n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}], u, S.Cell{i, j}, 2n, Pl.and_i(M.inside(i, i, 2n), M.inside(j, j, 2n), in0(i, 2n, {==}), in0(j, 2n, {==})), h, z0 => hold(S.Cell{1n+i, j}, [S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}], u, S.Cell{i, j}, 2n, Pl.and_i(M.inside(1n+i, i, 2n), M.inside(j, j, 2n), in1(i, 2n, {==}), in0(j, 2n, {==})), z0, z1 => hold(S.Cell{i, 1n+j}, [S.Cell{1n+i, 1n+j}], u, S.Cell{i, j}, 2n, Pl.and_i(M.inside(i, i, 2n), M.inside(1n+j, j, 2n), in0(i, 2n, {==}), in1(j, 2n, {==})), z1, z2 => hold(S.Cell{1n+i, 1n+j}, [], u, S.Cell{i, j}, 2n, Pl.and_i(M.inside(1n+i, i, 2n), M.inside(1n+j, j, 2n), in1(i, 2n, {==}), in1(j, 2n, {==})), z2, z3 => none_in(u, Yes(within(S.Cell{i, j}, 2n, u)), z3)))))

def block_in3(c: S.Cell, +u: S.Cell, h: Yes(S.has(G.block(3n, c), u))) -> Yes(within(c, 3n, u)):
  match c:
    case S.Cell{+i, +j}:
      hold(S.Cell{i, j}, [S.Cell{1n+i, j}, S.Cell{2n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}, S.Cell{2n+i, 1n+j}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(i, i, 3n), M.inside(j, j, 3n), in0(i, 3n, {==}), in0(j, 3n, {==})), h, z0 => hold(S.Cell{1n+i, j}, [S.Cell{2n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}, S.Cell{2n+i, 1n+j}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(1n+i, i, 3n), M.inside(j, j, 3n), in1(i, 3n, {==}), in0(j, 3n, {==})), z0, z1 => hold(S.Cell{2n+i, j}, [S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}, S.Cell{2n+i, 1n+j}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(2n+i, i, 3n), M.inside(j, j, 3n), in2(i, 3n, {==}), in0(j, 3n, {==})), z1, z2 => hold(S.Cell{i, 1n+j}, [S.Cell{1n+i, 1n+j}, S.Cell{2n+i, 1n+j}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(i, i, 3n), M.inside(1n+j, j, 3n), in0(i, 3n, {==}), in1(j, 3n, {==})), z2, z3 => hold(S.Cell{1n+i, 1n+j}, [S.Cell{2n+i, 1n+j}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(1n+i, i, 3n), M.inside(1n+j, j, 3n), in1(i, 3n, {==}), in1(j, 3n, {==})), z3, z4 => hold(S.Cell{2n+i, 1n+j}, [S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(2n+i, i, 3n), M.inside(1n+j, j, 3n), in2(i, 3n, {==}), in1(j, 3n, {==})), z4, z5 => hold(S.Cell{i, 2n+j}, [S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(i, i, 3n), M.inside(2n+j, j, 3n), in0(i, 3n, {==}), in2(j, 3n, {==})), z5, z6 => hold(S.Cell{1n+i, 2n+j}, [S.Cell{2n+i, 2n+j}], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(1n+i, i, 3n), M.inside(2n+j, j, 3n), in1(i, 3n, {==}), in2(j, 3n, {==})), z6, z7 => hold(S.Cell{2n+i, 2n+j}, [], u, S.Cell{i, j}, 3n, Pl.and_i(M.inside(2n+i, i, 3n), M.inside(2n+j, j, 3n), in2(i, 3n, {==}), in2(j, 3n, {==})), z7, z8 => none_in(u, Yes(within(S.Cell{i, j}, 3n, u)), z8))))))))))

def Size(-n: Nat) -> Type:
  {n == 1n : Nat} | ({n == 2n : Nat} | {n == 3n : Nat})

def block_in(+n: Nat, +c: S.Cell, +u: S.Cell, z: Size(n), h: Yes(S.has(G.block(n, c), u))) -> Yes(within(c, n, u)):
  match z:
    case Inl{+e}:
      %Equal.sym(Nat, n, 1n, e) : Yes(within(c, _, u))
      block_in1(c, u, (%e : Yes(S.has(G.block(_, c), u)) h))
    case Inr{Inl{+e}}:
      %Equal.sym(Nat, n, 2n, e) : Yes(within(c, _, u))
      block_in2(c, u, (%e : Yes(S.has(G.block(_, c), u)) h))
    case Inr{Inr{+e}}:
      %Equal.sym(Nat, n, 3n, e) : Yes(within(c, _, u))
      block_in3(c, u, (%e : Yes(S.has(G.block(_, c), u)) h))

def cov_in(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, u: S.Cell, +h: Yes(sits(t, p, q, c)), +g: Yes(within(c, B.size(B.block_of(t)), u))) -> Yes(Ce.on_cell(t, p, q, u)):
  match t c u:
    case B.Tile{+b, +x, +y, r, s, o, ls} S.Cell{+i, +j} S.Cell{+k, +l}:
      +n = {B.size(b) : Nat}
      +a = {PF.same_nat(x, Nat.add(p, i), Pl.and_l(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h)) : {x == Nat.add(p, i) : Nat}}
      +d = {PF.same_nat(y, Nat.add(q, j), Pl.and_r(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h)) : {y == Nat.add(q, j) : Nat}}
      %Equal.sym(Nat, x, Nat.add(p, i), a) : Yes(M.inside(Nat.add(p, k), _, n) && M.inside(Nat.add(q, l), y, n))
      %Equal.sym(Nat, y, Nat.add(q, j), d) : Yes(M.inside(Nat.add(p, k), Nat.add(p, i), n) && M.inside(Nat.add(q, l), _, n))
      %Equal.sym(Bool, M.inside(Nat.add(p, k), Nat.add(p, i), n), M.inside(k, i, n), slide_in(p, k, i, n)) : Yes(_ && M.inside(Nat.add(q, l), Nat.add(q, j), n))
      %Equal.sym(Bool, M.inside(Nat.add(q, l), Nat.add(q, j), n), M.inside(l, j, n), slide_in(q, l, j, n)) : Yes(M.inside(k, i, n) && _)
      g

# ---- A tile that is no smelter and no node stands on free cells, in its role ----

def free_eq(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, -a: Nat, -b: Nat, -k: Nat, -l: Nat, x: {a == k : Nat}, y: {b == l : Nat}, f: Yes(S.free(w, h, ss, v, S.Cell{a, b}))) -> Yes(S.free(w, h, ss, v, S.Cell{k, l})):
  %x : Yes(S.free(w, h, ss, v, S.Cell{_, l}))
  %y : Yes(S.free(w, h, ss, v, S.Cell{a, _}))
  f

def free_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v), +k: Nat, +l: Nat, h: Fw.Stand(tiles, v, Nat.add(S.base_x(tiles), k), Nat.add(S.base_y(tiles), l))) -> Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{k, l})):
  (+a, h1) = h
  (+b, h2) = h1
  (x, h3) = h2
  (y, f) = h3
  free_eq(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, a, b, k, l, Equal.sym(Nat, k, a, Fw.off_base(S.base_x(tiles), k, a, A.is_eq_of_eq(Nat.add(S.base_x(tiles), k), Nat.add(S.base_x(tiles), a), x))), Equal.sym(Nat, l, b, Fw.off_base(S.base_y(tiles), l, b, A.is_eq_of_eq(Nat.add(S.base_y(tiles), l), Nat.add(S.base_y(tiles), b), y))), f)

def free_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +s: Yes(Bool.not(PF.sm(t))), +o: Yes(Bool.not(PF.nd(t))), u: S.Cell, +c: Yes(Ce.on_cell(t, S.base_x(tiles), S.base_y(tiles), u))) -> Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, u)):
  match u:
    case S.Cell{+i, +j}:
      free_go(tiles, ins, os, v, ok, i, j, Fw.stand(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), ok_apart(tiles, ins, os, v, ok)), v, ok_node(tiles, ins, os, v, ok), k, t, e, s, o, Nat.add(S.base_x(tiles), i), Nat.add(S.base_y(tiles), j), c))

def free_has(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v), +u: S.Cell, +f: Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, u))) -> Yes(S.has(Ce.free_of(tiles), u)):
  Ce.free_in(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, u, f)

def find_cell(+ts: +List<B.Tile>, +p: Nat, +q: Nat, +k: Nat, +t: B.Tile, u: S.Cell, +e: Fw.TileAt(ts, k, t), +c: Yes(Ce.on_cell(t, p, q, u)), +a: Yes(B.apart(ts))) -> {Ce.spot_at(ts, p, q, u) == Some{B.Spot{Nat.add(k, 0n), t}} : Maybe<&2, B.Spot>}:
  match u:
    case S.Cell{+i, +j}:
      Ce.find_it(ts, k, 0n, t, Nat.add(p, i), Nat.add(q, j), e, c, a)

def same_turn(+a: S.Cell, +b: S.Cell, +h: Yes(S.same(a, b))) -> Yes(S.same(b, a)):
  %S.same_eq(a, b, h) : Yes(S.same(_, a))
  Fl.same_self(a)

def role_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +s: Yes(Bool.not(PF.sm(t))), +o: Yes(Bool.not(PF.nd(t))), +u: S.Cell, +c: Yes(Ce.on_cell(t, S.base_x(tiles), S.base_y(tiles), u))) -> {K.role_in(Ce.picks(Ce.free_of(tiles), v, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), u) == R.role_of(t, PF.ground(tiles, ins, os)) : K.Role}:
  +ts = {PF.ground(tiles, ins, os) : +List<B.Tile>}
  +f = {free_at(tiles, ins, os, v, ok, k, t, e, s, o, u, c) : Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, u))}
  +n = {Bool.not(S.taken(S.drawing(tiles), u)) && Bool.not(S.same(v, u)) : Bool}
  +g = {Pl.and_r(Bool.not(S.taken(S.drawing(tiles), u)), Bool.not(S.same(v, u)), Pl.and_r(S.in_box(S.box_w(tiles), S.box_h(tiles), u), n, f)) : Yes(Bool.not(S.same(v, u)))}
  +m = {Ce.spot_at(ts, S.base_x(tiles), S.base_y(tiles), u) : Maybe<&2, B.Spot>}
  Equal.trans(K.Role, K.role_in(Ce.picks(Ce.free_of(tiles), v, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles)), u), Ce.pick_at(v, ts, S.base_x(tiles), S.base_y(tiles), u), R.role_of(t, ts), Ce.role_pick(Ce.free_of(tiles), v, ts, S.base_x(tiles), S.base_y(tiles), u, free_has(tiles, ins, os, v, ok, u, f)),
    Equal.trans(K.Role, Ce.pick_at(v, ts, S.base_x(tiles), S.base_y(tiles), u), Ce.seen_role(m, ts), R.role_of(t, ts), St.pick_false(S.same(u, v), K.Idle{}, z => Ce.seen_role(m, ts), Pl.refute(S.same(u, v), y => W.not_two(S.same(v, u), same_turn(u, v, y), g))),
      Equal.trans(K.Role, Ce.seen_role(m, ts), R.free_role(R.role_of(t, ts)), R.role_of(t, ts), Equal.cong(Maybe<&2, B.Spot>, K.Role, z => Ce.seen_role(z, ts), m, Some{B.Spot{Nat.add(k, 0n), t}}, find_cell(ts, S.base_x(tiles), S.base_y(tiles), k, t, u, Fw.up_tile(tiles, ins, os, k, t, e), c, ok_apart(tiles, ins, os, v, ok))), R.free_same(t, ts, s, o))))

# ---- Its lower left cell ----

def Rep(+tiles: +List<B.Tile>, +t: B.Tile, +c: S.Cell) -> Data:
  M.Both(Yes(sits(t, S.base_x(tiles), S.base_y(tiles), c)), Yes((PF.sm(t) && S.has(S.drawing(tiles), c)) || (Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)))))

def At(+tiles: +List<B.Tile>, +t: B.Tile) -> Type:
  &c:S.Cell -> Rep(tiles, t, c)

def sit_sm(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, h: Yes(S.corner(t, p, q, c))) -> Yes(sits(t, p, q, c)):
  match t c:
    case B.Tile{+b, +x, +y, r, s, o, ls} S.Cell{+i, +j}:
      Pl.and_r(PF.smelts(b), Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(y, Nat.add(q, j)), h)

def rep_sm(+tiles: +List<B.Tile>, +t: B.Tile, +s: Yes(PF.sm(t)), h: Fw.Cornered(S.drawing(tiles), t, S.base_x(tiles), S.base_y(tiles))) -> At(tiles, t):
  (+c, a) = h
  (y, z) = a
  (c, (sit_sm(t, S.base_x(tiles), S.base_y(tiles), c, z), PF.or_l(PF.sm(t) && S.has(S.drawing(tiles), c), Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)), Pl.and_i(PF.sm(t), S.has(S.drawing(tiles), c), s, y))))

def rep_go(+tiles: +List<B.Tile>, +v: S.Cell, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +n: Yes(Bool.not(PF.smelts(b)) && Bool.not(B.is_node(b))), h: Fw.Stand(tiles, v, x, y)) -> At(tiles, B.Tile{b, x, y, r, i, to, ls}):
  (+a, h1) = h
  (+c, h2) = h1
  (p, h3) = h2
  (q, f) = h3
  (S.Cell{a, c}, (Pl.and_i(Nat.is_eq(x, Nat.add(S.base_x(tiles), a)), Nat.is_eq(y, Nat.add(S.base_y(tiles), c)), A.is_eq_of_eq(x, Nat.add(S.base_x(tiles), a), p), A.is_eq_of_eq(y, Nat.add(S.base_y(tiles), c), q)), PF.or_r(PF.smelts(b) && S.has(S.drawing(tiles), S.Cell{a, c}), Bool.not(PF.smelts(b)) && Bool.not(B.is_node(b)), n)))

def size_some(b: B.Block) -> Yes(Nat.is_lt(0n, B.size(b))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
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

def rep_other(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v), +k: Nat, t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +s: Yes(Bool.not(PF.sm(t))), +o: Yes(Bool.not(PF.nd(t)))) -> At(tiles, t):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      rep_go(tiles, v, b, x, y, r, i, to, ls, Pl.and_i(Bool.not(PF.smelts(b)), Bool.not(B.is_node(b)), s, o), Fw.stand(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), ok_apart(tiles, ins, os, v, ok)), v, ok_node(tiles, ins, os, v, ok), k, B.Tile{b, x, y, r, i, to, ls}, e, s, o, x, y,
        Pl.and_i(M.inside(x, x, B.size(b)), M.inside(y, y, B.size(b)), Fw.self_in(x, B.size(b), size_some(b)), Fw.self_in(y, B.size(b), size_some(b)))))

def rep_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v), +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +o: Yes(Bool.not(PF.nd(t)))) -> At(tiles, t):
  Ce.two_ways(Yes(PF.sm(t)), Yes(Bool.not(PF.sm(t))), At(tiles, t), Pl.decide(PF.sm(t)), +y => rep_sm(tiles, t, y, Fw.drawn_tile(tiles, k, t, e, y)), +y => rep_other(tiles, ins, os, v, ok, k, t, e, y, o))
