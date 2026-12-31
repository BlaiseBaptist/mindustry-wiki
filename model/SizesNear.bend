import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./LeakFeeds.bend as Fe
import ./LeakMouth.bend as Mo
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesReach.bend as Re
import ./Yield.bend as Y

# On a print's drawing: a smelter that makes silicon has a node on one of the free cells, with its
# corner less than 6 tiles off.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The laser between cells ----

def near(v: S.Cell, s: S.Cell) -> Bool:
  match v s:
    case S.Cell{i, j} S.Cell{g, l}:
      Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, i), 1n), g, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, j), 1n), l, 2n))), 144n)

def sub_move(b: Nat, +x: Nat, +y: Nat) -> {Nat.sub(Nat.add(b, x), Nat.add(b, y)) == Nat.sub(x, y) : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+p:
      sub_move(p, x, y)

def twice(+b: Nat, +v: Nat) -> {Nat.add(Nat.mul(2n, Nat.add(b, v)), 1n) == Nat.add(Nat.mul(2n, b), Nat.add(Nat.mul(2n, v), 1n)) : Nat}:
  %Equal.sym(Nat, Nat.mul(2n, Nat.add(b, v)), Nat.add(Nat.mul(2n, b), Nat.mul(2n, v)), A.mul_add(2n, b, v)) : {Nat.add(_, 1n) == Nat.add(Nat.mul(2n, b), Nat.add(Nat.mul(2n, v), 1n)) : Nat}
  A.add_assoc(Nat.mul(2n, b), Nat.mul(2n, v), 1n)

def edge(+b: Nat, +g: Nat) -> {Nat.mul(2n, Nat.add(Nat.add(b, g), 2n)) == Nat.add(Nat.mul(2n, b), Nat.mul(2n, Nat.add(g, 2n))) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(b, g), 2n), Nat.add(b, Nat.add(g, 2n)), A.add_assoc(b, g, 2n)) : {Nat.mul(2n, _) == Nat.add(Nat.mul(2n, b), Nat.mul(2n, Nat.add(g, 2n))) : Nat}
  A.mul_add(2n, b, Nat.add(g, 2n))

# The gap is the same wherever the drawing lies.
def gap_move(+b: Nat, +v: Nat, +g: Nat) -> {B.gap(Nat.add(Nat.mul(2n, Nat.add(b, v)), 1n), Nat.add(b, g), 2n) == B.gap(Nat.add(Nat.mul(2n, v), 1n), g, 2n) : Nat}:
  +c = {Nat.add(Nat.mul(2n, v), 1n) : Nat}
  +d = {Nat.mul(2n, b) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.mul(2n, Nat.add(b, v)), 1n), Nat.add(d, c), twice(b, v)) : {B.gap(_, Nat.add(b, g), 2n) == B.gap(c, g, 2n) : Nat}
  %Equal.sym(Nat, Nat.mul(2n, Nat.add(b, g)), Nat.add(d, Nat.mul(2n, g)), A.mul_add(2n, b, g)) :
    {Nat.add(Nat.sub(_, Nat.add(d, c)), Nat.sub(Nat.add(d, c), Nat.mul(2n, Nat.add(Nat.add(b, g), 2n)))) == B.gap(c, g, 2n) : Nat}
  %Equal.sym(Nat, Nat.mul(2n, Nat.add(Nat.add(b, g), 2n)), Nat.add(d, Nat.mul(2n, Nat.add(g, 2n))), edge(b, g)) :
    {Nat.add(Nat.sub(Nat.add(d, Nat.mul(2n, g)), Nat.add(d, c)), Nat.sub(Nat.add(d, c), _)) == B.gap(c, g, 2n) : Nat}
  %Equal.sym(Nat, Nat.sub(Nat.add(d, Nat.mul(2n, g)), Nat.add(d, c)), Nat.sub(Nat.mul(2n, g), c), sub_move(d, Nat.mul(2n, g), c)) :
    {Nat.add(_, Nat.sub(Nat.add(d, c), Nat.add(d, Nat.mul(2n, Nat.add(g, 2n))))) == B.gap(c, g, 2n) : Nat}
  %Equal.sym(Nat, Nat.sub(Nat.add(d, c), Nat.add(d, Nat.mul(2n, Nat.add(g, 2n)))), Nat.sub(c, Nat.mul(2n, Nat.add(g, 2n))), sub_move(d, c, Nat.mul(2n, Nat.add(g, 2n)))) :
    {Nat.add(Nat.sub(Nat.mul(2n, g), c), _) == B.gap(c, g, 2n) : Nat}
  {==}

def near_moved(+a: Nat, +b: Nat, +i: Nat, +j: Nat, +g: Nat, +l: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +e1: {Nat.add(a, i) == px : Nat}, +e2: {Nat.add(b, j) == py : Nat}, +e3: {Nat.add(a, g) == qx : Nat}, +e4: {Nat.add(b, l) == qy : Nat},
    y: Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), qx, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, py), 1n), qy, 2n))), 144n))) -> Yes(near(S.Cell{i, j}, S.Cell{g, l})):
  %gap_move(a, i, g) : Yes(Nat.is_lt(Nat.add(B.square(_), B.square(B.gap(Nat.add(Nat.mul(2n, j), 1n), l, 2n))), 144n))
  %gap_move(b, j, l) : Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, Nat.add(a, i)), 1n), Nat.add(a, g), 2n)), B.square(_)), 144n))
  %Equal.sym(Nat, Nat.add(a, i), px, e1) : Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, _), 1n), Nat.add(a, g), 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, Nat.add(b, j)), 1n), Nat.add(b, l), 2n))), 144n))
  %Equal.sym(Nat, Nat.add(b, j), py, e2) : Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), Nat.add(a, g), 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, _), 1n), Nat.add(b, l), 2n))), 144n))
  %Equal.sym(Nat, Nat.add(a, g), qx, e3) : Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), _, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, py), 1n), Nat.add(b, l), 2n))), 144n))
  %Equal.sym(Nat, Nat.add(b, l), qy, e4) : Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), qx, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, py), 1n), _, 2n))), 144n))
  y

# ---- The node's cell ----

def Stand(-tiles: +List<B.Tile>, -x: Nat, -y: Nat) -> Type:
  &i: Nat -> (&j: Nat -> ((Yes(S.node_in(tiles, S.Cell{i, j})) & Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), S.Cell{i, j}))) & ({Nat.add(S.base_x(tiles), i) == x : Nat} & {Nat.add(S.base_y(tiles), j) == y : Nat})))

def three(+l: Nat, +i: Nat, +x: Nat, e: {Nat.add(l, i) == 1n+x : Nat}) -> {Nat.add(3n+l, i) == 4n+x : Nat}:
  Equal.cong(Nat, Nat, z => 3n+z, Nat.add(l, i), 1n+x, e)

def stand_made(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k: Yes(S.on_k(tiles, True{}, x, y)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +d: Nat, +e: Nat, +p: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat}) -> Stand(tiles, 4n+x, 4n+y):
  +b = {B.bounds(tiles) : B.Bounds}
  +l = {PF.lo(Pl.X{}, b) : Nat}
  +o = {PF.lo(Pl.Y{}, b) : Nat}
  +r = {PF.hi(Pl.X{}, b) : Nat}
  +t = {PF.hi(Pl.Y{}, b) : Nat}
  (1n+d, (1n+e, ((S.on_site(tiles, l, o, True{}, x, y, 1n+d, 1n+e, p, q, k),
    S.in_cells(S.box_w(tiles), S.box_h(tiles), 1n+d, 1n+e, {==}, S.col_le(l, r, x, d, p, S.lt_ends(l, x, r, x1, x2), x2), {==}, S.col_le(o, t, y, e, q, S.lt_ends(o, y, t, y1, y2), y2))),
    (three(l, 1n+d, x, p), three(o, 1n+e, y, q)))))

def stand_cols(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k: Yes(S.on_k(tiles, True{}, x, y)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    c1: S.At(PF.lo(Pl.X{}, B.bounds(tiles)), x), c2: S.At(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) -> Stand(tiles, 4n+x, 4n+y):
  (+d, p) = c1
  (+e, q) = c2
  stand_made(tiles, x, y, k, x1, x2, y1, y2, d, e, p, q)

def stand_place(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k: Yes(S.on_k(tiles, True{}, x, y)), m: S.Inside(B.bounds(tiles), x, y)) -> Stand(tiles, 4n+x, 4n+y):
  (m1, m2) = m
  (+x1, x2) = m1
  (+y1, y2) = m2
  stand_cols(tiles, x, y, k, x1, x2, y1, y2, S.at_col(PF.lo(Pl.X{}, B.bounds(tiles)), x, x1), S.at_col(PF.lo(Pl.Y{}, B.bounds(tiles)), y, y1))

def stand_four(+tiles: +List<B.Tile>, +px: Nat, +py: Nat, +k: Yes(S.on_k(B.shift(tiles), True{}, px, py)), +x: Nat, +y: Nat, +ex: {px == 4n+x : Nat}, +ey: {py == 4n+y : Nat},
    +m: Yes(S.in_bounds(B.bounds(tiles), x, y))) -> Stand(tiles, px, py):
  %Equal.sym(Nat, px, 4n+x, ex) : Stand(tiles, _, py)
  %Equal.sym(Nat, py, 4n+y, ey) : Stand(tiles, 4n+x, _)
  stand_place(tiles, x, y, PF.to(S.on_k(B.shift(tiles), True{}, 4n+x, 4n+y), S.on_k(tiles, True{}, x, y), S.on_shift(tiles, True{}, x, y),
    (%ex : Yes(S.on_k(B.shift(tiles), True{}, _, 4n+y)) %ey : Yes(S.on_k(B.shift(tiles), True{}, px, _)) k)), S.in_parts(B.bounds(tiles), x, y, m))

def stand_home(+tiles: +List<B.Tile>, +px: Nat, +py: Nat, +k: Yes(S.on_k(B.shift(tiles), True{}, px, py)), h: W.Homes(B.bounds(tiles), px, py)) -> Stand(tiles, px, py):
  (+x, h1) = h
  (+y, h2) = h1
  (+ex, h3) = h2
  (+ey, m) = h3
  stand_four(tiles, px, py, k, x, y, ex, ey, m)

def self_in(+x: Nat) -> Yes(M.inside(x, x, 1n)):
  Pl.and_i(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, 1n)), A.le_refl(x), (%Equal.sym(Nat, Nat.add(x, 1n), 1n+x, PF.add_one(x)) : Yes(Nat.is_lt(x, _)) A.lt_succ(x)))

def node_stand(+tiles: +List<B.Tile>, +j: Nat, +px: Nat, +py: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: W.TileAt(B.shift(tiles), j, B.Tile{B.Node{}, px, py, r, i, o, ls})) -> Stand(tiles, px, py):
  +t = {B.Tile{B.Node{}, px, py, r, i, o, ls} : B.Tile}
  +c = {Pl.and_i(M.inside(px, px, 1n), M.inside(py, py, 1n), self_in(px), self_in(py)) : Yes(B.covers(t, px, py))}
  stand_home(tiles, px, py, W.on_get(B.shift(tiles), j, t, True{}, px, py, e, {==}, c), W.home(tiles, j, t, e, px, py, c))

# ---- Which node ----

def Beam(-tiles: +List<B.Tile>, -s: S.Cell) -> Type:
  &v: S.Cell -> (Yes(S.node_in(tiles, v)) & (Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), v)) & Yes(near(v, s))))

def beam_on(+tiles: +List<B.Tile>, +g: Nat, +l: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +e3: {Nat.add(S.base_x(tiles), g) == qx : Nat}, +e4: {Nat.add(S.base_y(tiles), l) == qy : Nat},
    +y: Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), qx, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, py), 1n), qy, 2n))), 144n)), h: Stand(tiles, px, py)) -> Beam(tiles, S.Cell{g, l}):
  (+i, h1) = h
  (+j, h2) = h1
  (a, b) = h2
  (n, c) = a
  (e1, e2) = b
  (S.Cell{i, j}, (n, (c, near_moved(S.base_x(tiles), S.base_y(tiles), i, j, g, l, px, py, qx, qy, e1, e2, e3, e4, y))))

def beam_tiles(+tiles: +List<B.Tile>, +j: Nat, pj: B.Tile, ti: B.Tile, s: S.Cell, +e: W.TileAt(B.shift(tiles), j, pj), n: Yes(PF.nd(pj)), +y: Yes(B.laser(pj, ti)), +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), s))) -> Beam(tiles, s):
  match pj ti s:
    case B.Tile{+pb, +px, +py, +pr, +pi, +pt, +pl} B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql} S.Cell{+g, +l}:
      +f = {Re.nd_only(pb, n) : {B.Node{} == pb : B.Block}}
      +c = {Pl.and_l(PF.smelts(qb), Nat.is_eq(qx, Nat.add(S.base_x(tiles), g)) && Nat.is_eq(qy, Nat.add(S.base_y(tiles), l)), kc) : Yes(PF.smelts(qb))}
      +m = {Pl.and_r(PF.smelts(qb), Nat.is_eq(qx, Nat.add(S.base_x(tiles), g)) && Nat.is_eq(qy, Nat.add(S.base_y(tiles), l)), kc) : Yes(Nat.is_eq(qx, Nat.add(S.base_x(tiles), g)) && Nat.is_eq(qy, Nat.add(S.base_y(tiles), l)))}
      beam_on(tiles, g, l, px, py, qx, qy,
        Equal.sym(Nat, qx, Nat.add(S.base_x(tiles), g), A.eq_of_is_eq(qx, Nat.add(S.base_x(tiles), g), Pl.and_l(Nat.is_eq(qx, Nat.add(S.base_x(tiles), g)), Nat.is_eq(qy, Nat.add(S.base_y(tiles), l)), m))),
        Equal.sym(Nat, qy, Nat.add(S.base_y(tiles), l), A.eq_of_is_eq(qy, Nat.add(S.base_y(tiles), l), Pl.and_r(Nat.is_eq(qx, Nat.add(S.base_x(tiles), g)), Nat.is_eq(qy, Nat.add(S.base_y(tiles), l)), m))),
        (%Equal.sym(B.Block, B.Node{}, pb, f) : Yes(B.laser(B.Tile{_, px, py, pr, pi, pt, pl}, B.Tile{B.Smelter{}, qx, qy, qr, qi, qt, ql}))
         %Equal.sym(B.Block, B.Smelter{}, qb, Re.sm_only(qb, c)) : Yes(B.laser(B.Tile{pb, px, py, pr, pi, pt, pl}, B.Tile{_, qx, qy, qr, qi, qt, ql}))
         y),
        node_stand(tiles, j, px, py, pr, pi, pt, pl, (%Equal.sym(B.Block, B.Node{}, pb, f) : W.TileAt(B.shift(tiles), j, B.Tile{_, px, py, pr, pi, pt, pl}) e)))

def not_light(+ou: +List<B.Tile>, +j: Nat, +t: B.Tile, +a: Yes(PF.light(ou)), e: C.At(ou, j, t), +n: Yes(PF.nd(t))) -> Empty:
  Pl.not_yes(PF.heavy(t), (%e : Yes(Bool.not(PF.heavy_of(_))) PF.light_get(ou, j, a)), PF.or_r(PF.sm(t), PF.nd(t), n))

def beam_lit(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ti: B.Tile, +s: S.Cell, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), s)), h: Re.Lit(PF.ground(tiles, ins, os), ti)) -> Beam(tiles, s):
  (+j, h1) = h
  (+pj, h2) = h1
  (+e, h3) = h2
  (+n, y) = h3
  +z = {y : Yes(B.laser(pj, ti))}
  C.split_at(B.shift(tiles), j, PF.outer(ins, os, B.shift(tiles)), pj, m => Beam(tiles, s), e, u => +a => beam_tiles(tiles, j, pj, ti, s, a, n, z, kc),
    k => +a => q => Empty.absurd(Beam(tiles, s), not_light(PF.outer(ins, os, B.shift(tiles)), k, pj, PF.outer_light(ins, os, B.shift(tiles)), a, n)))

# ---- A smelter that makes silicon has power ----

def on_one(on: Bool, y: Yes(on)) -> Yes(Nat.is_le(1n, M.ones(on))):
  match on:
    case True{}:
      {==}
    case False{}:
      y

def lit_on(p: B.Part, y: Yes(C.lit(Some{p}))) -> Yes(Nat.is_le(1n, Y.oven_on(Some{p}))):
  match p:
    case B.Oven{+on, gain, full, near}:
      on_one(on, y)
    case B.Track{a, b, c, d, e}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Track{a, b, c, d, e}}))), M.clash(y))
    case B.Hub{a}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Hub{a}}))), M.clash(y))
    case B.Cross{a}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Cross{a}}))), M.clash(y))
    case B.Span{a, b, c, d, e}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Span{a, b, c, d, e}}))), M.clash(y))
    case B.Gate{a, b, c}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Gate{a, b, c}}))), M.clash(y))
    case B.Lifter{a, b, c}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Lifter{a, b, c}}))), M.clash(y))
    case B.Stack{a, b, c}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Stack{a, b, c}}))), M.clash(y))
    case B.Sink{}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Sink{}}))), M.clash(y))
    case B.Fixed{}:
      Empty.absurd(Yes(Nat.is_le(1n, Y.oven_on(Some{B.Fixed{}}))), M.clash(y))

def bit_on(b: Bool, y: Yes(Nat.is_le(1n, PF.bit(b)))) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      y

def power_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) -> +List<Bool>:
  PF.current(PF.ground(tiles, ins, os), B.grid_nodes(grid, B.shift(tiles)), B.grid_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles)))))

def part_on(+ts: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +ti: B.Tile, +e: C.At(ts, i, ti), +s: Yes(PF.sm(ti)), +y: Yes(C.lit(List.get(&2, B.Part, C.site_parts(ts, on), i)))) -> Yes(B.bool_at(on, i)):
  bit_on(B.bool_at(on, i), (%Equal.sym(Nat, PF.bit(B.bool_at(on, i)), Y.oven_on(Some{C.raw_part(ts, on, i, ti)}), Fe.oven_raw(ti, ts, on, i, s)) : Yes(Nat.is_le(1n, _))
    lit_on(C.raw_part(ts, on, i, ti), (%Mo.part_raw(ts, on, i, ti, e, Fe.no_stack_sm(B.block_of(ti), s)) : Yes(C.lit(_)) y))))

def lit_lit(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) -> Yes(PF.lit(PF.ground(tiles, ins, os), power_on(tiles, ins, os, grid), 0n, PF.ground(tiles, ins, os), PF.wires(PF.ground(tiles, ins, os)))):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +us = {PF.outer(ins, os, ts) : +List<B.Tile>}
  +all = {PF.ground(tiles, ins, os) : +List<B.Tile>}
  +ns = {B.grid_nodes(grid, ts) : +List<Nat>}
  +own = {B.grid_of(B.leads(ins, ts, B.tlen(ts))) : +List<Nat>}
  PF.lit_spread(B.members(all), all, B.lit_first(all, 0n, ns, own, PF.wires(all)), PF.lit_first(all, 0n, all, ns, own, {==}, PF.grid_nodes_ok(grid, ts, us),
    PF.own_light(ins, ts, B.tlen(ts), us, PF.outer_light(ins, os, ts), A.le_refl(B.tlen(ts)))))

law beam_maker:
  for +w: Nat
  for +h: Nat
  for +tiles: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +os: +List<P.Outlet>
  for +grid: +List<Game.Link>
  for +i: Nat
  for +ti: B.Tile
  for +ei: W.TileAt(B.shift(tiles), i, ti)
  for +s: S.Cell
  for +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), s))
  for +m: Yes(C.maker(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i))
  Beam(tiles, s)

def beam_maker(w, h, tiles, ins, os, grid, i, ti, ei, s, kc, m):
  +all = {PF.ground(tiles, ins, os) : +List<B.Tile>}
  +on = {power_on(tiles, ins, os, grid) : +List<Bool>}
  +si = {W.corner_sm(ti, S.base_x(tiles), S.base_y(tiles), s, kc) : Yes(PF.sm(ti))}
  +ea = {W.up_tile(tiles, ins, os, i, ti, ei) : W.TileAt(all, i, ti)}
  beam_lit(tiles, ins, os, ti, s, kc, Re.lit_feed(all, 0n, all, i, ti, {==}, ea,
    (%A.add_zero(i) : Yes(Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), _, ti)))
     Re.lit_get(all, on, i, 0n, all, PF.wires(all), ti, lit_lit(tiles, ins, os, grid), ea, si,
      part_on(all, on, i, ti, ea, si, C.maker_lit(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i, m))))))
