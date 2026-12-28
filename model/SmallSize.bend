import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as Fi
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Yield.bend as Y

# The least areas of working prints with six and seven smelters. SharedSize's
# scan of all ways to stand smelters in a box, for boxes of up to 39 tiles.

# ---- SharedSize's general laws, for up to 39 tiles instead of 27 ----

def side_small(+w: Nat, +h: Nat, +y: S.Yes(Nat.is_le(Nat.mul(w, h), 39n)), +k: S.Yes(Nat.is_le(2n, h)), d: S.Yes(Nat.is_le(w, 19n)) | S.Yes(Nat.is_lt(19n, w))) -> S.Yes(Nat.is_le(w, 19n)):
  match d:
    case Inl{z}:
      z
    case Inr{z}:
      Empty.absurd(S.Yes(Nat.is_le(w, 19n)), A.false_true(A.le_trans(40n, Nat.mul(w, h), 39n, A.mul_le_mul(20n, w, 2n, h, A.succ_le_of_lt(19n, w, z), k), y)))

def box_met(+tiles: +List<B.Tile>, +top: Nat, +tt: S.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>, c: S.Clean(top, k, flow, areas, spare),
    +wx: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +a: S.Yes(B.apart(B.shift(tiles))), +n: S.Yes(Nat.is_le(k, PF.smelter_count(tiles))),
    +m: S.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: S.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 39n))) -> S.Yes(S.leaf(S.box_w(tiles), S.box_h(tiles), flow, spare, S.drawing(tiles))):
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +b = {B.bounds(tiles) : B.Bounds}
  +us = {B.shift(tiles) : +List<B.Tile>}
  +cs = {S.cells(A.pred(w), A.pred(h)) : +List<S.Cell>}
  +w2 = {S.two_side(b, Pl.X{}, wx) : S.Yes(Nat.is_le(2n, w))}
  +h2 = {S.two_side(b, Pl.Y{}, wy) : S.Yes(Nat.is_le(2n, h))}
  +ar = {(%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {Nat.is_le(_, 39n) == True{} : Bool} z) : S.Yes(Nat.is_le(Nat.mul(w, h), 39n))}
  S.scan_sound(cs, k, flow, w, h, spare, us, S.base_x(tiles), S.base_y(tiles), Nil{}, a, {==},
    S.boxes_at(S.cells(top, top), areas, k, flow, spare, w, h,
      S.in_cells(top, top, w, h, A.lt_le_trans(0n, 2n, w, {==}, w2), A.le_trans(w, 19n, top, side_small(w, h, ar, h2, A.le_or_gt(w, 19n)), tt), A.lt_le_trans(0n, 2n, h, {==}, h2),
        A.le_trans(h, 19n, top, side_small(h, w, (%A.mul_comm(w, h) : {Nat.is_le(_, 39n) == True{} : Bool} ar), w2, A.le_or_gt(h, 19n)), tt)),
      (%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {B.has_nat(areas, _) == True{} : Bool} m), c),
    (%Equal.sym(Nat, Nat.add(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), 0n), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), A.add_zero(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)))) :
       {Nat.is_le(k, _) == True{} : Bool}
     A.le_trans(k, PF.smelter_count(us), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), (%Equal.sym(Nat, PF.smelter_count(us), PF.smelter_count(tiles), S.count_shift(tiles)) : {Nat.is_le(k, _) == True{} : Bool} n),
       S.cnt_all(us, cs, S.base_x(tiles), S.base_y(tiles), a, S.fits_all(tiles, b, S.boxed_all(tiles))))))

def met_box(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +top: Nat, +tt: S.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>, c: S.Clean(top, k, flow, areas, spare),
    +a: S.Yes(B.apart(PF.ground(tiles, ins, os))),
    +wx: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +n: S.Yes(Nat.is_le(k, PF.smelter_count(tiles))), +m: S.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: S.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 39n)),
    +t: S.Yes(Bool.not(flow) || S.touch_each(S.cells(S.box_w(tiles), S.box_h(tiles)), tiles, S.triples(S.cells(S.box_w(tiles), S.box_h(tiles)), tiles, ins, os))), v: S.NodeCell(tiles),
    so: S.Yes(B.some_outlet(os)), ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), ov: S.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    cc: S.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), cs: S.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) -> S.Yes(S.listed(spare, S.drawing(tiles))):
  S.met_node(tiles, ins, os, flow, spare, a, wx, wy, so, ok, ov, cc, cs, t,
    box_met(tiles, top, tt, areas, k, flow, spare, c, wx, wy, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), n, m, z), v)

def met_facts(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +top: Nat, +tt: S.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>, c: S.Clean(top, k, flow, areas, spare),
    +a: S.Yes(B.apart(PF.ground(tiles, ins, os))),
    +n: S.Yes(Nat.is_le(k, PF.smelter_count(tiles))), +m: S.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: S.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 39n)),
    +t: S.Yes(Bool.not(flow) || S.touch_each(S.cells(S.box_w(tiles), S.box_h(tiles)), tiles, S.triples(S.cells(S.box_w(tiles), S.box_h(tiles)), tiles, ins, os))), v: S.NodeCell(tiles),
    f: S.Facts(tiles, ins, os)) -> S.Yes(S.listed(spare, S.drawing(tiles))):
  (+sm, f1) = f
  (so, f2) = f1
  (ok, f3) = f2
  (ov, f4) = f3
  (cc, cs) = f4
  met_box(tiles, ins, os, top, tt, areas, k, flow, spare, c, a, S.wide_two(tiles, Pl.X{}, sm), S.wide_two(tiles, Pl.Y{}, sm), n, m, z, t, v, so, ok, ov, cc, cs)

def legal_met(+d: B.Design, +q: Rate.Request, +top: Nat, +tt: S.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>, c: S.Clean(top, k, flow, areas, spare),
    +y: S.Yes(B.legal(d, q)), +p: S.Yes(Nat.is_lt(0n, PF.powered(d))), +n: S.Yes(Nat.is_le(k, S.smelters_of(d))), +m: S.Yes(B.has_nat(areas, PF.area(d))),
    +z: S.Yes(Nat.is_le(PF.area(d), 39n)), +t: S.Yes(Bool.not(flow) || S.touches(d))) -> S.Yes(S.listed(spare, S.drawing_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), y)) : S.Yes(B.apart(PF.ground(tiles, ins, os)))}
      met_facts(tiles, ins, os, top, tt, areas, k, flow, spare, c, a, (%PF.smelters_are(tiles) : {Nat.is_le(k, _) == True{} : Bool} n), m, z, t,
        S.node_cell(tiles, S.node_find(tiles, S.node_some(w, h, tiles, ins, os, grid, a, p))), S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), y)))

def gap_go(+c: Rate.Request, +d: B.Design, +k: Nat, +flow: Bool, +top: Nat, +tt: S.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>,
    c1: S.Clean(top, k, flow, areas, spare), c2: S.Clean(top, 1n+k, False{}, areas, Nil{}), +y: S.Yes(B.legal(d, c)), +p: S.Yes(Nat.is_lt(0n, PF.powered(d))),
    +s: S.Yes(Nat.is_le(k, S.smelters_of(d))), +m: S.Yes(B.has_nat(areas, PF.area(d))), +z: S.Yes(Nat.is_le(PF.area(d), 39n)),
    t: S.Yes(Nat.is_eq(S.smelters_of(d), k)) -> S.Yes(Bool.not(flow) || S.touches(d)), e: S.Yes(Nat.is_le(1n+k, S.smelters_of(d))) | S.Yes(Nat.is_lt(S.smelters_of(d), 1n+k))) ->
    S.Yes(S.listed(spare, S.drawing_of(d))):
  match e:
    case Inl{g}:
      Empty.absurd(S.Yes(S.listed(spare, S.drawing_of(d))), A.false_true(legal_met(d, c, top, tt, areas, 1n+k, False{}, Nil{}, c2, y, p, g, m, z, {==})))
    case Inr{g}:
      legal_met(d, c, top, tt, areas, k, flow, spare, c1, y, p, s, m, z,
        t(A.is_eq_of_eq(S.smelters_of(d), k, A.le_antisym(S.smelters_of(d), k, PF.lt_succ_e(S.smelters_of(d), k, g), s))))

def met_area(+c: Rate.Request, +d: B.Design, +k: Nat, +flow: Bool, +top: Nat, +tt: S.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>,
    c1: S.Clean(top, k, flow, areas, spare), c2: S.Clean(top, 1n+k, False{}, areas, Nil{}), +o: S.Yes(Nat.is_le(1n, k)), +p: S.Yes(Nat.is_le(k, PF.powered(d))), +y: S.Yes(B.legal(d, c)),
    +m: S.Yes(B.has_nat(areas, PF.area(d))), +z: S.Yes(Nat.is_le(PF.area(d), 39n)), t: S.Yes(Nat.is_eq(S.smelters_of(d), k)) -> S.Yes(Bool.not(flow) || S.touches(d))) ->
    S.Yes(S.listed(spare, S.drawing_of(d))):
  gap_go(c, d, k, flow, top, tt, areas, spare, c1, c2, y, A.lt_le_trans(0n, 1n, PF.powered(d), {==}, A.le_trans(1n, k, PF.powered(d), o, p)),
    A.le_trans(k, PF.powered(d), S.smelters_of(d), p, S.powered_some(d)), m, z, t, A.le_or_gt(1n+k, S.smelters_of(d)))

def least_go(+c: Rate.Request, +d: B.Design, +k: Nat, +flow: Bool, +len: Nat, +spare: +List<S.Drawing>, +top: Nat, +tt: S.Yes(Nat.is_le(19n, top)),
    c1: S.Clean(top, k, flow, S.upto(len, Nat.add(Nat.mul(4n, k), 3n)), spare), c2: S.Clean(top, 1n+k, False{}, S.upto(len, Nat.add(Nat.mul(4n, k), 3n)), Nil{}),
    +o: S.Yes(Nat.is_le(1n, k)), +z: S.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), 40n)), +p: S.Yes(Nat.is_le(k, PF.powered(d))), +y: S.Yes(B.legal(d, c)),
    +lo: S.Yes(Nat.is_le(Nat.add(Nat.mul(4n, k), 3n), PF.area(d))),
    t: S.Asked(d, k, flow), last: S.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, k), 3n)), PF.area(d))) -> S.Yes(Nat.is_le(PF.area(d), 39n)) -> S.Yes(S.listed(spare, S.drawing_of(d))) -> Empty,
    e: S.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d))) | S.Yes(Nat.is_lt(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, k), 3n), len)))) ->
    S.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d))):
  match e:
    case Inl{r}:
      r
    case Inr{+r}:
      Empty.absurd(S.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d))),
        last(S.upto_has(len, Nat.add(Nat.mul(4n, k), 3n), PF.area(d), lo, r),
        PF.lt_succ_e(PF.area(d), 39n, A.lt_le_trans(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), 40n, r, z)),
        met_area(c, d, k, flow, top, tt, S.upto(len, Nat.add(Nat.mul(4n, k), 3n)), spare, c1, c2, o, p, y,
          S.upto_has(len, Nat.add(Nat.mul(4n, k), 3n), PF.area(d), lo, r),
          PF.lt_succ_e(PF.area(d), 39n, A.lt_le_trans(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), 40n, r, z)), t)))

def least(+c: Rate.Request, +d: B.Design, +k: Nat, +flow: Bool, +len: Nat, +spare: +List<S.Drawing>, +top: Nat, +tt: S.Yes(Nat.is_le(19n, top)),
    c1: S.Clean(top, k, flow, S.upto(len, Nat.add(Nat.mul(4n, k), 3n)), spare), c2: S.Clean(top, 1n+k, False{}, S.upto(len, Nat.add(Nat.mul(4n, k), 3n)), Nil{}),
    +o: S.Yes(Nat.is_le(1n, k)), +z: S.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), 40n)), +p: S.Yes(Nat.is_le(k, PF.powered(d))), +y: S.Yes(B.legal(d, c)),
    t: S.Asked(d, k, flow), last: S.Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, k), 3n)), PF.area(d))) -> S.Yes(Nat.is_le(PF.area(d), 39n)) -> S.Yes(S.listed(spare, S.drawing_of(d))) -> Empty) -> S.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d))):
  least_go(c, d, k, flow, len, spare, top, tt, c1, c2, o, z, p, y, S.at_least(c, d, k, o, p, y), t, last,
    A.le_or_gt(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d)))

# ---- Three ports on two cells ----

# SharedSize's scan asks for two free cells on the rim, as a corner of the box
# can hold two ports. Here: if two of the three ports, coal in, sand in and
# silicon out, lie on one cell, that cell is a corner.
def at_corner(+w: Nat, +h: Nat, c: S.Cell) -> Bool:
  match c:
    case S.Cell{+i, +j}:
      (Nat.is_eq(i, 1n) || Nat.is_eq(i, w)) && (Nat.is_eq(j, 1n) || Nat.is_eq(j, h))

def meets(+w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell) -> Bool:
  Bool.not(S.same(a, b)) || at_corner(w, h, a)

# No c of cs goes with a and b, no b and c with a, no three at all.
def no_third(cs: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      Bool.not(meets(w, h, a, c) && meets(w, h, b, c)) && no_third(r, w, h, a, b)

def no_pair(cs: +List<S.Cell>, +all: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+b, r}:
      (Bool.not(meets(w, h, a, b)) || no_third(all, w, h, a, b)) && no_pair(r, all, w, h, a)

def no_three(cs: +List<S.Cell>, +all: +List<S.Cell>, +w: Nat, +h: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+a, r}:
      no_pair(all, all, w, h, a) && no_three(r, all, w, h)

def third_at(cs: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell, +c: S.Cell, y: S.Yes(S.has(cs, c)), +n: S.Yes(no_third(cs, w, h, a, b))) ->
    S.Yes(Bool.not(meets(w, h, a, c) && meets(w, h, b, c))):
  match cs:
    case Nil{}:
      Empty.absurd(S.Yes(Bool.not(meets(w, h, a, c) && meets(w, h, b, c))), A.false_true(y))
    case Con{+u, +r}:
      +g = {Bool.not(meets(w, h, a, u) && meets(w, h, b, u)) : Bool}
      S.either(S.same(u, c), S.has(r, c), S.Yes(Bool.not(meets(w, h, a, c) && meets(w, h, b, c))), y,
        e => (%S.same_eq(u, c, e) : {Bool.not(meets(w, h, a, _) && meets(w, h, b, _)) == True{} : Bool} Pl.and_l(g, no_third(r, w, h, a, b), n)),
        e => third_at(r, w, h, a, b, c, e, Pl.and_r(g, no_third(r, w, h, a, b), n)))

def pair_at(cs: +List<S.Cell>, +all: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell, y: S.Yes(S.has(cs, b)), +n: S.Yes(no_pair(cs, all, w, h, a))) ->
    S.Yes(Bool.not(meets(w, h, a, b)) || no_third(all, w, h, a, b)):
  match cs:
    case Nil{}:
      Empty.absurd(S.Yes(Bool.not(meets(w, h, a, b)) || no_third(all, w, h, a, b)), A.false_true(y))
    case Con{+u, +r}:
      +g = {Bool.not(meets(w, h, a, u)) || no_third(all, w, h, a, u) : Bool}
      S.either(S.same(u, b), S.has(r, b), S.Yes(Bool.not(meets(w, h, a, b)) || no_third(all, w, h, a, b)), y,
        e => (%S.same_eq(u, b, e) : {(Bool.not(meets(w, h, a, _)) || no_third(all, w, h, a, _)) == True{} : Bool} Pl.and_l(g, no_pair(r, all, w, h, a), n)),
        e => pair_at(r, all, w, h, a, b, e, Pl.and_r(g, no_pair(r, all, w, h, a), n)))

def three_at(cs: +List<S.Cell>, +all: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, y: S.Yes(S.has(cs, a)), +n: S.Yes(no_three(cs, all, w, h))) ->
    S.Yes(no_pair(all, all, w, h, a)):
  match cs:
    case Nil{}:
      Empty.absurd(S.Yes(no_pair(all, all, w, h, a)), A.false_true(y))
    case Con{+u, +r}:
      S.either(S.same(u, a), S.has(r, a), S.Yes(no_pair(all, all, w, h, a)), y,
        e => (%S.same_eq(u, a, e) : {no_pair(all, all, w, h, _) == True{} : Bool} Pl.and_l(no_pair(all, all, w, h, u), no_three(r, all, w, h), n)),
        e => three_at(r, all, w, h, a, e, Pl.and_r(no_pair(all, all, w, h, u), no_three(r, all, w, h), n)))

def three_met(+all: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell, +c: S.Cell, +n: S.Yes(no_three(all, all, w, h)),
    x: S.Yes(S.has(all, a)), y: S.Yes(S.has(all, b)), z: S.Yes(S.has(all, c)), +ab: S.Yes(meets(w, h, a, b)), +ac: S.Yes(meets(w, h, a, c)), +bc: S.Yes(meets(w, h, b, c))) -> Empty:
  Pl.not_yes(meets(w, h, a, c) && meets(w, h, b, c),
    third_at(all, w, h, a, b, c, z, S.second(meets(w, h, a, b), no_third(all, w, h, a, b), pair_at(all, all, w, h, a, b, y, three_at(all, all, w, h, a, x, n)), ab)),
    Pl.and_i(meets(w, h, a, c), meets(w, h, b, c), ac, bc))

# A free cell on the rim is in the list of them.
def kept(b: Bool, +c: S.Cell, +d: S.Cell, +r: +List<S.Cell>, y: S.Yes(b), e: S.Yes(S.same(c, d))) -> S.Yes(S.has(S.keep(b, c, r), d)):
  match b:
    case True{}:
      PF.or_l(S.same(c, d), S.has(r, d), e)
    case False{}:
      Empty.absurd(S.Yes(S.has(r, d)), A.false_true(y))

def kept_more(b: Bool, +c: S.Cell, +d: S.Cell, +r: +List<S.Cell>, y: S.Yes(S.has(r, d))) -> S.Yes(S.has(S.keep(b, c, r), d)):
  match b:
    case True{}:
      PF.or_r(S.same(c, d), S.has(r, d), y)
    case False{}:
      y

def rims_has(cs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +c: S.Cell, y: S.Yes(S.has(cs, c)), +g: S.Yes(S.way(w, h, ss, v, c))) ->
    S.Yes(S.has(S.rims(cs, w, h, ss, v), c)):
  match cs:
    case Nil{}:
      y
    case Con{+b, +r}:
      +rs = {S.rims(r, w, h, ss, v) : +List<S.Cell>}
      S.either(S.same(b, c), S.has(r, c), S.Yes(S.has(S.rims(b <> r, w, h, ss, v), c)), y,
        +e => kept(S.way(w, h, ss, v, b), b, c, rs, S.move_way(w, h, ss, v, b, c, e, g), e),
        e => kept_more(S.way(w, h, ss, v, b), b, c, rs, rims_has(r, w, h, ss, v, c, e, g)))

# A tile with two open sides is a corner.
def must(a: Bool, +n: Nat, +m: Nat, two: S.Yes(Nat.is_le(2n, Nat.add(n, m))), one: S.Yes(Nat.is_le(m, 1n)), none: S.Yes(Bool.not(a)) -> S.Yes(Nat.is_le(n, 0n))) -> S.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(S.Yes(False{}), A.false_true(A.le_trans(2n, Nat.add(n, m), 1n, two, A.add_le_add(n, 0n, m, 1n, none({==}), one))))

# Along one axis, from l to r: a place that is not at an end has no open side.
def middle(+l: Nat, +r: Nat, +x: Nat, +d: Nat, +e: {Nat.add(l, 1n+d) == 1n+x : Nat}, +y: S.Yes(Nat.is_le(l, r)), +z: S.Yes(Nat.is_lt(x, r)),
    +n: S.Yes(Bool.not(Nat.is_eq(1n+d, 1n) || Nat.is_eq(1n+d, Nat.sub(r, l))))) -> S.Yes(Nat.is_le(Nat.add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(x, l))), 0n)):
  +a = {Nat.is_eq(1n+d, 1n) : Bool}
  +b = {Nat.is_eq(1n+d, Nat.sub(r, l)) : Bool}
  A.add_le_add(PF.bit(Nat.is_le(r, 1n+x)), 0n, PF.bit(Nat.is_le(x, l)), 0n,
    PF.bit_le(Nat.is_le(r, 1n+x), 0n, +k => Empty.absurd(S.Yes(Nat.is_le(1n, 0n)), Pl.not_yes(a || b, n, PF.or_r(a, b, S.col_last(l, r, x, d, e, y, z, k))))),
    PF.bit_le(Nat.is_le(x, l), 0n, +k => Empty.absurd(S.Yes(Nat.is_le(1n, 0n)), Pl.not_yes(a || b, n, PF.or_l(a, b, S.col_first(l, x, d, e, k))))))

def one_end(+l: Nat, +r: Nat, +x: Nat, +w: S.Yes(Nat.is_le(2n+l, r))) -> S.Yes(Nat.is_le(Nat.add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(x, l))), 1n)):
  S.not_both(Nat.is_le(r, 1n+x), Nat.is_le(x, l), m => n => S.two_wide(x, l, r, w, m, n))

def low_two(+l: Nat, +r: Nat, w: S.Yes(Nat.is_le(2n+l, r))) -> S.Yes(Nat.is_le(l, r)):
  A.le_trans(l, 2n+l, r, A.le_trans(l, 1n+l, 2n+l, A.le_succ(l), A.le_succ(1n+l)), w)

def corner_open(b: B.Bounds, +x: Nat, +y: Nat, +d: Nat, +e: Nat, +p: {Nat.add(PF.lo(Pl.X{}, b), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, b), 1n+e) == 1n+y : Nat},
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, b), PF.hi(Pl.X{}, b))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, b), PF.hi(Pl.Y{}, b))),
    +rx: S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, b))), +ry: S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, b))), +two: S.Yes(Nat.is_le(2n, S.open_sides(b, x, y)))) ->
    S.Yes(at_corner(PF.wide_side(Pl.X{}, b), PF.wide_side(Pl.Y{}, b), S.Cell{1n+d, 1n+e})):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      +i = {Nat.is_eq(1n+d, 1n) || Nat.is_eq(1n+d, Nat.sub(r, l)) : Bool}
      +j = {Nat.is_eq(1n+e, 1n) || Nat.is_eq(1n+e, Nat.sub(t, o)) : Bool}
      +n = {Nat.add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(x, l))) : Nat}
      +m = {Nat.add(PF.bit(Nat.is_le(t, 1n+y)), PF.bit(Nat.is_le(y, o))) : Nat}
      Pl.and_i(i, j, must(i, n, m, two, one_end(o, t, y, h), +k => middle(l, r, x, d, p, low_two(l, r, w), rx, k)),
        must(j, m, n, (%A.add_comm(n, m) : {Nat.is_le(2n, _) == True{} : Bool} two), one_end(l, r, x, w), +k => middle(o, t, y, e, q, low_two(o, t, h), ry, k)))

# Two ports, at x, y and u, z: on two cells, or on a corner.
def two_ports(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: S.Yes(B.apart(PF.ground(tiles, ins, os))),
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: S.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +x: Nat, +y: Nat, +u: Nat, +z: Nat, +d: Nat, +e: Nat, +f: Nat, +c: Nat,
    +p: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat},
    +i: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+f) == 1n+u : Nat}, +j: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+c) == 1n+z : Nat},
    +rx: S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))), +ry: S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    twice: S.Yes(S.at_place(u, z, x, y)) -> S.Yes(Nat.is_le(2n, Nat.add(S.ins_at(ins, x, y), S.outs_at(os, x, y)))),
    s: S.Yes(S.same(S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})) | S.Yes(Bool.not(S.same(S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})))) ->
    S.Yes(meets(S.box_w(tiles), S.box_h(tiles), S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})):
  match s:
    case Inr{n}:
      +b = {B.bounds(tiles) : B.Bounds}
      +l = {Bool.not(S.same(S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})) : Bool}
      +r = {at_corner(S.box_w(tiles), S.box_h(tiles), S.Cell{1n+d, 1n+e}) : Bool}
      PF.or_l(l, r, n)
    case Inl{+m}:
      +b = {B.bounds(tiles) : B.Bounds}
      +l = {Bool.not(S.same(S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})) : Bool}
      +r = {at_corner(S.box_w(tiles), S.box_h(tiles), S.Cell{1n+d, 1n+e}) : Bool}
      PF.or_r(l, r, corner_open(b, x, y, d, e, p, q, w, h, rx, ry,
        A.le_trans(2n, Nat.add(S.ins_at(ins, x, y), S.outs_at(os, x, y)), S.open_sides(b, x, y),
          twice(S.move_place(x, y, u, z, Pl.and_i(Nat.is_eq(x, u), Nat.is_eq(y, z),
            S.same_place(PF.lo(Pl.X{}, b), x, u, d, f, p, i, PF.same_nat(d, f, Pl.and_l(Nat.is_eq(d, f), Nat.is_eq(e, c), m))),
            S.same_place(PF.lo(Pl.Y{}, b), y, z, e, c, q, j, PF.same_nat(e, c, Pl.and_r(Nat.is_eq(d, f), Nat.is_eq(e, c), m)))))),
          S.ports_sides(tiles, ins, os, a, b, ok, ov, x, y))))

def low_of(-tiles: +List<B.Tile>, -x: Nat, -y: Nat,
    m: (S.Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)) & S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles))))) &
      (S.Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) & S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))))) ->
    S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))) & S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))):
  (gx, gy) = m
  (x1, x2) = gx
  (y1, y2) = gy
  (x2, y2)

# A port's place lies left of and below the far edges.
def port_low(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +sp: S.Yes(S.spot_port(B.find(tiles, 0n, x, y)))) ->
    S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))) & S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))):
  low_of(tiles, x, y, S.in_parts(B.bounds(tiles), x, y, S.und_in(tiles, B.bounds(tiles), x, y, S.boxed_all(tiles),
    S.off_und(tiles, False{}, x, y, S.spot_off(tiles, 0n, False{}, x, y, sp)))))

# How many of the ports are at a place.
def Two(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat) -> Data:
  S.Yes(Nat.is_le(2n, Nat.add(S.ins_at(ins, x, y), S.outs_at(os, x, y))))

def in_twice(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat, c: S.Yes(Nat.is_le(1n, S.item_at(ins, M.Coal{}, x, y))), s: S.Yes(Nat.is_le(1n, S.item_at(ins, M.Sand{}, x, y)))) ->
    Two(ins, os, x, y):
  +i = {S.ins_at(ins, x, y) : Nat}
  +a = {S.item_at(ins, M.Coal{}, x, y) : Nat}
  +b = {S.item_at(ins, M.Sand{}, x, y) : Nat}
  A.le_trans(2n, i, Nat.add(i, S.outs_at(os, x, y)), A.le_trans(2n, Nat.add(a, b), i, A.add_le_add(1n, a, 1n, b, c, s), S.items_le(ins, x, y)), A.le_add_r(i, S.outs_at(os, x, y)))

def coal_in(+ins: +List<P.Inlet>, +x: Nat, +y: Nat, c: S.Yes(Nat.is_le(1n, S.item_at(ins, M.Coal{}, x, y)))) -> S.Yes(Nat.is_le(1n, S.ins_at(ins, x, y))):
  +a = {S.item_at(ins, M.Coal{}, x, y) : Nat}
  +b = {S.item_at(ins, M.Sand{}, x, y) : Nat}
  A.le_trans(1n, a, S.ins_at(ins, x, y), c, A.le_trans(a, Nat.add(a, b), S.ins_at(ins, x, y), A.le_add_r(a, b), S.items_le(ins, x, y)))

def sand_in(+ins: +List<P.Inlet>, +x: Nat, +y: Nat, s: S.Yes(Nat.is_le(1n, S.item_at(ins, M.Sand{}, x, y)))) -> S.Yes(Nat.is_le(1n, S.ins_at(ins, x, y))):
  +a = {S.item_at(ins, M.Coal{}, x, y) : Nat}
  +b = {S.item_at(ins, M.Sand{}, x, y) : Nat}
  A.le_trans(1n, b, S.ins_at(ins, x, y), s, A.le_trans(b, Nat.add(a, b), S.ins_at(ins, x, y),
    (%A.add_comm(b, a) : {Nat.is_le(b, _) == True{} : Bool} A.le_add_r(b, a)), S.items_le(ins, x, y)))

def out_twice(+ins: +List<P.Inlet>, +more: +List<P.Outlet>, +u: Nat, +z: Nat, +d: Game.Rot, +x: Nat, +y: Nat, i: S.Yes(Nat.is_le(1n, S.ins_at(ins, x, y))), e: S.Yes(S.at_place(u, z, x, y))) ->
    Two(ins, P.Outlet{u, z, d} <> more, x, y):
  +os = {P.Outlet{u, z, d} <> more : +List<P.Outlet>}
  A.add_le_add(1n, S.ins_at(ins, x, y), 1n, S.outs_at(os, x, y), i, PF.le_sum(PF.bit(S.at_place(u, z, x, y)), S.outs_at(more, x, y), 1n, Inl{PF.bit_i(S.at_place(u, z, x, y), e)}))

def three_rims(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: S.Yes(B.apart(PF.ground(tiles, ins, os))),
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: S.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat, +x3: Nat, +y3: Nat, r1: S.Rim(tiles, v, x1, y1), r2: S.Rim(tiles, v, x2, y2), r3: S.Rim(tiles, v, x3, y3),
    b1: S.Yes(Nat.is_lt(x1, PF.hi(Pl.X{}, B.bounds(tiles)))) & S.Yes(Nat.is_lt(y1, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    b2: S.Yes(Nat.is_lt(x2, PF.hi(Pl.X{}, B.bounds(tiles)))) & S.Yes(Nat.is_lt(y2, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    t12: S.Yes(S.at_place(x2, y2, x1, y1)) -> Two(ins, os, x1, y1), t13: S.Yes(S.at_place(x3, y3, x1, y1)) -> Two(ins, os, x1, y1), t23: S.Yes(S.at_place(x3, y3, x2, y2)) -> Two(ins, os, x2, y2),
    +no: S.Yes(no_three(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.box_w(tiles), S.box_h(tiles)))) -> Empty:
  (+d1, s1) = r1
  (+e1, s2) = s1
  (+p1, s3) = s2
  (+q1, s4) = s3
  (+g1, m1) = s4
  (+d2, t1) = r2
  (+e2, t2) = t1
  (+p2, t3) = t2
  (+q2, t4) = t3
  (+g2, m2) = t4
  (+d3, u1) = r3
  (+e3, u2) = u1
  (+p3, u3) = u2
  (+q3, u4) = u3
  (+g3, m3) = u4
  (+rx1, sy1) = b1
  (rx2, ry2) = b2
  +ry1 = {sy1 : S.Yes(Nat.is_lt(y1, PF.hi(Pl.Y{}, B.bounds(tiles))))}
  +bw = {S.box_w(tiles) : Nat}
  +bh = {S.box_h(tiles) : Nat}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +cs = {S.cells(bw, bh) : +List<S.Cell>}
  +c1 = {S.Cell{1n+d1, 1n+e1} : S.Cell}
  +c2 = {S.Cell{1n+d2, 1n+e2} : S.Cell}
  +c3 = {S.Cell{1n+d3, 1n+e3} : S.Cell}
  three_met(S.rims(cs, bw, bh, ss, v), bw, bh, c1, c2, c3, no,
    rims_has(cs, bw, bh, ss, v, c1, m1, g1), rims_has(cs, bw, bh, ss, v, c2, m2, g2), rims_has(cs, bw, bh, ss, v, c3, m3, g3),
    two_ports(tiles, ins, os, a, w, h, ok, ov, x1, y1, x2, y2, d1, e1, d2, e2, p1, q1, p2, q2, rx1, ry1, t12, Pl.decide(S.same(c1, c2))),
    two_ports(tiles, ins, os, a, w, h, ok, ov, x1, y1, x3, y3, d1, e1, d3, e3, p1, q1, p3, q3, rx1, ry1, t13, Pl.decide(S.same(c1, c3))),
    two_ports(tiles, ins, os, a, w, h, ok, ov, x2, y2, x3, y3, d2, e2, d3, e3, p2, q2, p3, q3, rx2, ry2, t23, Pl.decide(S.same(c2, c3))))

def three_mid(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>, p1: P.Inlet, p2: P.Inlet, +x3: Nat, +y3: Nat, +d3: Game.Rot, +v: S.Cell,
    +a: S.Yes(B.apart(PF.ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))), +n: S.Yes(S.node_in(tiles, v)),
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: S.Yes(B.outlets_ok(P.Outlet{x3, y3, d3} <> more, tiles, B.bounds(tiles))),
    +c1: S.Yes(M.same_item(PF.item_in(p1), M.Coal{})), +c2: S.Yes(M.same_item(PF.item_in(p2), M.Sand{})), m1: PF.HasIn(p1, ins) & PF.HasIn(p1, ins), m2: PF.Four(p2, ins),
    +no: S.Yes(no_three(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.box_w(tiles), S.box_h(tiles)))) -> Empty:
  match p1 p2:
    case P.Inlet{+x1, +y1, +e1, +i1, +r1} P.Inlet{+x2, +y2, +e2, +i2, +r2}:
      (g1, h1) = m1
      (k1, k2) = m2
      (g2, h2) = k1
      (k3, k4) = k2
      (h3, h4) = k3
      +b = {B.bounds(tiles) : B.Bounds}
      +os = {P.Outlet{x3, y3, d3} <> more : +List<P.Outlet>}
      +f = {P.Inlet{x1, y1, e1, i1, r1} : P.Inlet}
      +g = {P.Inlet{x2, y2, e2, i2, r2} : P.Inlet}
      +o1 = {PF.in_ok(ins, tiles, b, f, g1, ok) : S.Yes(B.inlet_at(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, r1))}
      +o2 = {PF.in_ok(ins, tiles, b, g, g2, ok) : S.Yes(B.inlet_at(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, r2))}
      +o3 = {Pl.and_l(B.outlet_at(B.find(tiles, 0n, x3, y3), b, x3, y3, d3), B.outlets_ok(more, tiles, b), ov) : S.Yes(B.outlet_at(B.find(tiles, 0n, x3, y3), b, x3, y3, d3))}
      +u = {PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a) : S.Yes(B.apart(B.shift(tiles)))}
      +sp1 = {S.in_spot(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, r1, o1) : S.Yes(S.spot_port(B.find(tiles, 0n, x1, y1)))}
      +sp2 = {S.in_spot(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, r2, o2) : S.Yes(S.spot_port(B.find(tiles, 0n, x2, y2)))}
      +coal = {S.item_has(ins, M.Coal{}, x1, y1, f, h1, Pl.and_i(M.same_item(i1, M.Coal{}), S.at_place(x1, y1, x1, y1), c1, S.eq_self(x1, y1))) : S.Yes(Nat.is_le(1n, S.item_at(ins, M.Coal{}, x1, y1)))}
      +sand = {S.item_has(ins, M.Sand{}, x2, y2, g, h3, Pl.and_i(M.same_item(i2, M.Sand{}), S.at_place(x2, y2, x2, y2), c2, S.eq_self(x2, y2))) : S.Yes(Nat.is_le(1n, S.item_at(ins, M.Sand{}, x2, y2)))}
      three_rims(tiles, ins, os, v, a, w, h, ok, ov, x1, y1, x2, y2, x3, y3,
        S.port_rim(tiles, u, v, n, x1, y1, e1, sp1, S.in_looks(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, r1, o1)),
        S.port_rim(tiles, u, v, n, x2, y2, e2, sp2, S.in_looks(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, r2, o2)),
        S.port_rim(tiles, u, v, n, x3, y3, d3, S.out_spot(B.find(tiles, 0n, x3, y3), b, x3, y3, d3, o3), S.out_looks(B.find(tiles, 0n, x3, y3), b, x3, y3, d3, o3)),
        port_low(tiles, x1, y1, sp1), port_low(tiles, x2, y2, sp2),
        +e => in_twice(ins, os, x1, y1, coal, S.item_has(ins, M.Sand{}, x1, y1, g, h2, Pl.and_i(M.same_item(i2, M.Sand{}), S.at_place(x2, y2, x1, y1), c2, e))),
        e => out_twice(ins, more, x3, y3, d3, x1, y1, coal_in(ins, x1, y1, coal), e),
        e => out_twice(ins, more, x3, y3, d3, x2, y2, sand_in(ins, x2, y2, sand), e), no)

def three_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, os: +List<P.Outlet>, +v: S.Cell,
    +a: S.Yes(B.apart(PF.ground(tiles, ins, os))), +n: S.Yes(S.node_in(tiles, v)),
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +so: S.Yes(B.some_outlet(os)), +ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: S.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    c: PF.Picked(ins, M.Coal{}), s: PF.Picked(ins, M.Sand{}),
    +no: S.Yes(no_three(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.box_w(tiles), S.box_h(tiles)))) -> Empty:
  match os:
    case Nil{}:
      A.false_true(so)
    case Con{P.Outlet{+x3, +y3, +d3}, +more}:
      (+p1, r1) = c
      (m1, c1) = r1
      (+p2, r2) = s
      (m2, c2) = r2
      three_mid(tiles, ins, more, p1, p2, x3, y3, d3, v, a, n, w, h, ok, ov, c1, c2, PF.has_dup(p1, ins, m1), PF.four(p2, ins, m2), no)

# ---- Drawings on which three ports find no place ----

def shut_node(vs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      +rs = {S.rims(S.cells(w, h), w, h, ss, v) : +List<S.Cell>}
      (S.taken(ss, v) || no_three(rs, rs, w, h)) && shut_node(r, w, h, ss)

def shut_at(vs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, y: S.Yes(S.has(vs, v)), +n: S.Yes(shut_node(vs, w, h, ss))) ->
    S.Yes(S.taken(ss, v) || no_three(S.rims(S.cells(w, h), w, h, ss, v), S.rims(S.cells(w, h), w, h, ss, v), w, h)):
  match vs:
    case Nil{}:
      Empty.absurd(S.Yes(S.taken(ss, v) || no_three(S.rims(S.cells(w, h), w, h, ss, v), S.rims(S.cells(w, h), w, h, ss, v), w, h)), A.false_true(y))
    case Con{+u, +r}:
      +g = {S.taken(ss, u) || no_three(S.rims(S.cells(w, h), w, h, ss, u), S.rims(S.cells(w, h), w, h, ss, u), w, h) : Bool}
      S.either(S.same(u, v), S.has(r, v), S.Yes(S.taken(ss, v) || no_three(S.rims(S.cells(w, h), w, h, ss, v), S.rims(S.cells(w, h), w, h, ss, v), w, h)), y,
        e => (%S.same_eq(u, v, e) : {(S.taken(ss, _) || no_three(S.rims(S.cells(w, h), w, h, ss, _), S.rims(S.cells(w, h), w, h, ss, _), w, h)) == True{} : Bool}
          Pl.and_l(g, shut_node(r, w, h, ss), n)),
        e => shut_at(r, w, h, ss, v, e, Pl.and_r(g, shut_node(r, w, h, ss), n)))

# Every cell of ss is one of cs.
def within(ss: +List<S.Cell>, +cs: +List<S.Cell>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{c, r}:
      S.has(cs, c) && within(r, cs)

def within_more(ss: +List<S.Cell>, +cs: +List<S.Cell>, +c: S.Cell, +y: S.Yes(within(ss, cs))) -> S.Yes(within(ss, c <> cs)):
  match ss:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      Pl.and_i(S.has(c <> cs, u), within(r, c <> cs), PF.or_r(S.same(c, u), S.has(cs, u), Pl.and_l(S.has(cs, u), within(r, cs), y)),
        within_more(r, cs, c, Pl.and_r(S.has(cs, u), within(r, cs), y)))

def same_self(c: S.Cell) -> S.Yes(S.same(c, c)):
  match c:
    case S.Cell{+i, +j}:
      Pl.and_i(Nat.is_eq(i, i), Nat.is_eq(j, j), A.is_eq_refl(i), A.is_eq_refl(j))

def within_self(cs: +List<S.Cell>) -> S.Yes(within(cs, cs)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      Pl.and_i(S.has(c <> r, c), within(r, c <> r), PF.or_l(S.same(c, c), S.has(r, c), same_self(c)), within_more(r, r, c, within_self(r)))

def within_keep(b: Bool, +c: S.Cell, +acc: +List<S.Cell>, +cs: +List<S.Cell>, +i: S.Yes(S.has(cs, c)), +y: S.Yes(within(acc, cs))) -> S.Yes(within(S.keep(b, c, acc), cs)):
  match b:
    case True{}:
      Pl.and_i(S.has(cs, c), within(acc, cs), i, y)
    case False{}:
      y

def within_gather(ss: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>, +cs: +List<S.Cell>, +i: S.Yes(within(ss, cs)), +y: S.Yes(within(acc, cs))) ->
    S.Yes(within(S.gather(ss, us, p, q, acc), cs)):
  match ss:
    case Nil{}:
      y
    case Con{+c, +r}:
      within_gather(r, us, p, q, S.keep(S.corner_at(us, p, q, c), c, acc), cs, Pl.and_r(S.has(cs, c), within(r, cs), i),
        within_keep(S.corner_at(us, p, q, c), c, acc, cs, Pl.and_l(S.has(cs, c), within(r, cs), i), y))

# None of the drawings fits in the box and leaves room for three ports.
def shut_box(ds: +List<S.Drawing>, +w: Nat, +h: Nat) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{S.Drawing{+ss}, r}:
      (Bool.not(within(ss, S.cells(A.pred(w), A.pred(h)))) || shut_node(S.cells(w, h), w, h, ss)) && shut_box(r, w, h)

def cells_eq(a: +List<S.Cell>, b: +List<S.Cell>, +y: S.Yes(S.same_cells(a, b))) -> {a == b : +List<S.Cell>}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Con{+c, +r} Con{+d, +s}:
      %S.same_eq(c, d, Pl.and_l(S.same(c, d), S.same_cells(r, s), y)) : {c <> r == _ <> s : +List<S.Cell>}
      %cells_eq(r, s, Pl.and_r(S.same(c, d), S.same_cells(r, s), y)) : {c <> r == c <> _ : +List<S.Cell>}
      {==}
    case Nil{} Con{d, s}:
      Empty.absurd({Nil{} == d <> s : +List<S.Cell>}, A.false_true(y))
    case Con{c, r} Nil{}:
      Empty.absurd({c <> r == Nil{} : +List<S.Cell>}, A.false_true(y))

def shut_in(ds: +List<S.Drawing>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, y: S.Yes(S.listed(ds, ss)), +i: S.Yes(within(ss, S.cells(A.pred(w), A.pred(h)))), +n: S.Yes(shut_box(ds, w, h))) ->
    S.Yes(shut_node(S.cells(w, h), w, h, ss)):
  match ds:
    case Nil{}:
      Empty.absurd(S.Yes(shut_node(S.cells(w, h), w, h, ss)), A.false_true(y))
    case Con{S.Drawing{+cs}, +r}:
      +g = {Bool.not(within(cs, S.cells(A.pred(w), A.pred(h)))) || shut_node(S.cells(w, h), w, h, cs) : Bool}
      S.either(S.same_cells(cs, ss), S.listed(r, ss), S.Yes(shut_node(S.cells(w, h), w, h, ss)), y,
        e => S.second(within(ss, S.cells(A.pred(w), A.pred(h))), shut_node(S.cells(w, h), w, h, ss),
          (%cells_eq(cs, ss, e) : {(Bool.not(within(_, S.cells(A.pred(w), A.pred(h)))) || shut_node(S.cells(w, h), w, h, _)) == True{} : Bool} Pl.and_l(g, shut_box(r, w, h), n)), i),
        e => shut_in(r, w, h, ss, e, i, Pl.and_r(g, shut_box(r, w, h), n)))

def shut_all(bs: +List<S.Cell>, +areas: +List<Nat>, +ds: +List<S.Drawing>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      (Bool.not(B.has_nat(areas, Nat.mul(w, h))) || shut_box(ds, w, h)) && shut_all(r, areas, ds)

def one_box(b: S.Cell, +areas: +List<Nat>, +ds: +List<S.Drawing>) -> Bool:
  match b:
    case S.Cell{+w, +h}:
      Bool.not(B.has_nat(areas, Nat.mul(w, h))) || shut_box(ds, w, h)

def shut_find(bs: +List<S.Cell>, +areas: +List<Nat>, +ds: +List<S.Drawing>, +w: Nat, +h: Nat, y: S.Yes(S.has(bs, S.Cell{w, h})), +m: S.Yes(B.has_nat(areas, Nat.mul(w, h))),
    +n: S.Yes(shut_all(bs, areas, ds))) -> S.Yes(shut_box(ds, w, h)):
  match bs:
    case Nil{}:
      Empty.absurd(S.Yes(shut_box(ds, w, h)), A.false_true(y))
    case Con{S.Cell{+a, +b}, +r}:
      +g = {Bool.not(B.has_nat(areas, Nat.mul(a, b))) || shut_box(ds, a, b) : Bool}
      S.either(S.same(S.Cell{a, b}, S.Cell{w, h}), S.has(r, S.Cell{w, h}), S.Yes(shut_box(ds, w, h)), y,
        e => S.second(B.has_nat(areas, Nat.mul(w, h)), shut_box(ds, w, h),
          (%S.same_eq(S.Cell{a, b}, S.Cell{w, h}, e) : {one_box(_, areas, ds) == True{} : Bool} Pl.and_l(g, shut_all(r, areas, ds), n)), m),
        e => shut_find(r, areas, ds, w, h, e, m, Pl.and_r(g, shut_all(r, areas, ds), n)))

# A working print is none of them.
def shut_ports(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +areas: +List<Nat>, +ds: +List<S.Drawing>, +s: S.Yes(shut_all(S.cells(19n, 19n), areas, ds)),
    +a: S.Yes(B.apart(PF.ground(tiles, ins, os))), +m: S.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: S.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 39n)),
    +wx: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    y: S.Yes(S.listed(ds, S.drawing(tiles))), v: S.NodeCell(tiles),
    so: S.Yes(B.some_outlet(os)), ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), ov: S.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    cc: S.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), cs: S.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) -> Empty:
  (+u, r) = v
  (+n, i) = r
  +b = {B.bounds(tiles) : B.Bounds}
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +rs = {S.rims(S.cells(w, h), w, h, ss, u) : +List<S.Cell>}
  +w2 = {S.two_side(b, Pl.X{}, wx) : S.Yes(Nat.is_le(2n, w))}
  +h2 = {S.two_side(b, Pl.Y{}, wy) : S.Yes(Nat.is_le(2n, h))}
  +ar = {(%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {Nat.is_le(_, 39n) == True{} : Bool} z) : S.Yes(Nat.is_le(Nat.mul(w, h), 39n))}
  +all = {S.cells(A.pred(w), A.pred(h)) : +List<S.Cell>}
  S.either(S.taken(ss, u), no_three(rs, rs, w, h), Empty,
    shut_at(S.cells(w, h), w, h, ss, u, i,
      shut_in(ds, w, h, ss, y, within_gather(all, B.shift(tiles), S.base_x(tiles), S.base_y(tiles), Nil{}, all, within_self(all), {==}),
        shut_find(S.cells(19n, 19n), areas, ds, w, h,
          S.in_cells(19n, 19n, w, h, A.lt_le_trans(0n, 2n, w, {==}, w2), side_small(w, h, ar, h2, A.le_or_gt(w, 19n)), A.lt_le_trans(0n, 2n, h, {==}, h2),
            side_small(h, w, (%A.mul_comm(w, h) : {Nat.is_le(_, 39n) == True{} : Bool} ar), w2, A.le_or_gt(h, 19n))),
          (%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {B.has_nat(areas, _) == True{} : Bool} m), s))),
    k => S.node_free(tiles, u, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), n, k),
    k => three_from(tiles, ins, os, u, a, n, wx, wy, so, ok, ov, PF.pick(ins, M.Coal{}, cc), PF.pick(ins, M.Sand{}, cs), k))

def shut_facts(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +areas: +List<Nat>, +ds: +List<S.Drawing>, +s: S.Yes(shut_all(S.cells(19n, 19n), areas, ds)),
    +a: S.Yes(B.apart(PF.ground(tiles, ins, os))), +m: S.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: S.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 39n)),
    y: S.Yes(S.listed(ds, S.drawing(tiles))), v: S.NodeCell(tiles), f: S.Facts(tiles, ins, os)) -> Empty:
  (+sm, f1) = f
  (so, f2) = f1
  (ok, f3) = f2
  (ov, f4) = f3
  (cc, cs) = f4
  shut_ports(tiles, ins, os, areas, ds, s, a, m, z, S.wide_two(tiles, Pl.X{}, sm), S.wide_two(tiles, Pl.Y{}, sm), y, v, so, ok, ov, cc, cs)

def shut_print(+d: B.Design, +q: Rate.Request, +areas: +List<Nat>, +ds: +List<S.Drawing>, +s: S.Yes(shut_all(S.cells(19n, 19n), areas, ds)), +l: S.Yes(B.legal(d, q)),
    +p: S.Yes(Nat.is_lt(0n, PF.powered(d))), +m: S.Yes(B.has_nat(areas, PF.area(d))), +z: S.Yes(Nat.is_le(PF.area(d), 39n)), y: S.Yes(S.listed(ds, S.drawing_of(d)))) -> Empty:
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), l)) : S.Yes(B.apart(PF.ground(tiles, ins, os)))}
      shut_facts(tiles, ins, os, areas, ds, s, a, m, z, y,
        S.node_cell(tiles, S.node_find(tiles, S.node_some(w, h, tiles, ins, os, grid, a, p))), S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), l)))

# ---- The kernel goes through the boxes ----

# What the scan leaves of six smelters in 27 to 31 tiles: the 6x5 with the
# third row free, and the same on its side.
def left_30() -> +List<S.Drawing>:
  [S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{5n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}, S.Cell{1n, 5n}, S.Cell{4n, 5n}]}]

# ---- One box at a time ----

# Each {==} below goes through one box, or through the ways in which the first
# smelter stands on some of its cells, so that none needs much of the kernel's fuel.
def box_scan(+w: Nat, +h: Nat, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>) -> Bool:
  S.scan(S.cells(A.pred(w), A.pred(h)), k, flow, w, h, spare, Nil{})

# The first smelter stands on one of the first m cells.
def starts(m: Nat, cs: +List<S.Cell>, +k: Nat, +flow: Bool, +w: Nat, +h: Nat, +spare: +List<S.Drawing>) -> Bool:
  match m cs:
    case 0n _:
      True{}
    case 1n+p Nil{}:
      True{}
    case 1n+p Con{+c, +r}:
      S.scan(r, k, flow, w, h, spare, [c]) && starts(p, r, k, flow, w, h, spare)

def drop(m: Nat, cs: +List<S.Cell>) -> +List<S.Cell>:
  match m cs:
    case 0n cs:
      cs
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{c, r}:
      drop(p, r)

def first_join(m: Nat, cs: +List<S.Cell>, +k: Nat, +flow: Bool, +w: Nat, +h: Nat, +spare: +List<S.Drawing>, +x: S.Yes(starts(m, cs, k, flow, w, h, spare)),
    y: S.Yes(S.scan(drop(m, cs), k, flow, w, h, spare, Nil{}))) -> S.Yes(S.scan(cs, k, flow, w, h, spare, Nil{})):
  match m cs:
    case 0n cs:
      y
    case 1n+p Nil{}:
      y
    case 1n+p Con{+c, +r}:
      +a = {S.scan(r, k, flow, w, h, spare, [c]) : Bool}
      +b = {S.scan(r, k, flow, w, h, spare, Nil{}) : Bool}
      PF.or_r(Bool.not(Nat.is_le(k, Nat.add(1n+S.len(r), 0n))), b && a,
        Pl.and_i(b, a, first_join(p, r, k, flow, w, h, spare, Pl.and_r(a, starts(p, r, k, flow, w, h, spare), x), y),
          Pl.and_l(a, starts(p, r, k, flow, w, h, spare), x)))

# These laws are stated for any box, so that the kernel does not go through the
# scan again to compare two ways of writing it.
def box_first(+m: Nat, +w: Nat, +h: Nat, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>, +x: S.Yes(starts(m, S.cells(A.pred(w), A.pred(h)), k, flow, w, h, spare)),
    y: S.Yes(S.scan(drop(m, S.cells(A.pred(w), A.pred(h))), k, flow, w, h, spare, Nil{}))) -> S.Yes(box_scan(w, h, k, flow, spare)):
  first_join(m, S.cells(A.pred(w), A.pred(h)), k, flow, w, h, spare, x, y)

# All these boxes are gone through.
def each_box(ks: +List<S.Cell>, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      box_scan(w, h, k, flow, spare) && each_box(r, k, flow, spare)

def add_box(+w: Nat, +h: Nat, +r: +List<S.Cell>, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>, x: S.Yes(box_scan(w, h, k, flow, spare)), y: S.Yes(each_box(r, k, flow, spare))) ->
    S.Yes(each_box(S.Cell{w, h} <> r, k, flow, spare)):
  Pl.and_i(box_scan(w, h, k, flow, spare), each_box(r, k, flow, spare), x, y)

def box_of(b: S.Cell, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>) -> Bool:
  match b:
    case S.Cell{+w, +h}:
      box_scan(w, h, k, flow, spare)

def each_at(ks: +List<S.Cell>, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>, +w: Nat, +h: Nat, i: S.Yes(S.has(ks, S.Cell{w, h})), +y: S.Yes(each_box(ks, k, flow, spare))) ->
    S.Yes(box_scan(w, h, k, flow, spare)):
  match ks:
    case Nil{}:
      Empty.absurd(S.Yes(box_scan(w, h, k, flow, spare)), A.false_true(i))
    case Con{S.Cell{+a, +b}, +r}:
      S.either(S.same(S.Cell{a, b}, S.Cell{w, h}), S.has(r, S.Cell{w, h}), S.Yes(box_scan(w, h, k, flow, spare)), i,
        e => (%S.same_eq(S.Cell{a, b}, S.Cell{w, h}, e) : S.Yes(box_of(_, k, flow, spare)) Pl.and_l(box_scan(a, b, k, flow, spare), each_box(r, k, flow, spare), y)),
        e => each_at(r, k, flow, spare, w, h, e, Pl.and_r(box_scan(a, b, k, flow, spare), each_box(r, k, flow, spare), y)))

# Every box of one of the areas is in ks.
def covered(bs: +List<S.Cell>, +areas: +List<Nat>, +ks: +List<S.Cell>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      (Bool.not(B.has_nat(areas, Nat.mul(w, h))) || S.has(ks, S.Cell{w, h})) && covered(r, areas, ks)

def either_box(b: Bool, -c: Bool, -d: Bool, y: S.Yes(Bool.not(b) || c), f: S.Yes(c) -> S.Yes(d)) -> S.Yes(Bool.not(b) || d):
  match b:
    case True{}:
      f(y)
    case False{}:
      {==}

def boxes_from(bs: +List<S.Cell>, +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<S.Drawing>, +ks: +List<S.Cell>, +c: S.Yes(covered(bs, areas, ks)),
    +y: S.Yes(each_box(ks, k, flow, spare))) -> S.Yes(S.boxes(bs, areas, k, flow, spare)):
  match bs:
    case Nil{}:
      {==}
    case Con{S.Cell{+w, +h}, +r}:
      +n = {B.has_nat(areas, Nat.mul(w, h)) : Bool}
      +i = {S.has(ks, S.Cell{w, h}) : Bool}
      Pl.and_i(Bool.not(n) || box_scan(w, h, k, flow, spare), S.boxes(r, areas, k, flow, spare),
        either_box(n, i, box_scan(w, h, k, flow, spare), Pl.and_l(Bool.not(n) || i, covered(r, areas, ks), c), e => each_at(ks, k, flow, spare, w, h, e, y)),
        boxes_from(r, areas, k, flow, spare, ks, Pl.and_r(Bool.not(n) || i, covered(r, areas, ks), c), y))

def clean_from(+top: Nat, +k: Nat, +flow: Bool, +areas: +List<Nat>, +spare: +List<S.Drawing>, +ks: +List<S.Cell>, +c: S.Yes(covered(S.cells(top, top), areas, ks)),
    +y: S.Yes(each_box(ks, k, flow, spare))) -> S.Clean(top, k, flow, areas, spare):
  boxes_from(S.cells(top, top), areas, k, flow, spare, ks, c, y)

def cover_27() -> S.Yes(covered(S.cells(19n, 19n), S.upto(5n, 27n), [S.Cell{3n, 9n}, S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}])):
  {==}

def cover_31() -> S.Yes(covered(S.cells(19n, 19n), S.upto(5n, 31n), [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}])):
  {==}

def seen_6_3x9() -> S.Yes(box_scan(3n, 9n, 6n, True{}, left_30())):
  {==}

def seen_6_9x3() -> S.Yes(box_scan(9n, 3n, 6n, True{}, left_30())):
  {==}

def seen_6_2x14() -> S.Yes(box_scan(2n, 14n, 6n, True{}, left_30())):
  {==}

def seen_6_4x7() -> S.Yes(box_scan(4n, 7n, 6n, True{}, left_30())):
  {==}

def seen_6_7x4() -> S.Yes(box_scan(7n, 4n, 6n, True{}, left_30())):
  {==}

def seen_6_14x2() -> S.Yes(box_scan(14n, 2n, 6n, True{}, left_30())):
  {==}

def seen_6_2x15_1() -> S.Yes(starts(1n, S.cells(A.pred(2n), A.pred(15n)), 6n, True{}, 2n, 15n, left_30())):
  {==}

def seen_6_2x15_2() -> S.Yes(S.scan(drop(1n, S.cells(A.pred(2n), A.pred(15n))), 6n, True{}, 2n, 15n, left_30(), Nil{})):
  {==}

def seen_6_2x15() -> S.Yes(box_scan(2n, 15n, 6n, True{}, left_30())):
  box_first(1n, 2n, 15n, 6n, True{}, left_30(), seen_6_2x15_1(),
    seen_6_2x15_2())

def seen_6_3x10() -> S.Yes(box_scan(3n, 10n, 6n, True{}, left_30())):
  {==}

def seen_6_5x6_1() -> S.Yes(starts(1n, S.cells(A.pred(5n), A.pred(6n)), 6n, True{}, 5n, 6n, left_30())):
  {==}

def seen_6_5x6_2() -> S.Yes(S.scan(drop(1n, S.cells(A.pred(5n), A.pred(6n))), 6n, True{}, 5n, 6n, left_30(), Nil{})):
  {==}

def seen_6_5x6() -> S.Yes(box_scan(5n, 6n, 6n, True{}, left_30())):
  box_first(1n, 5n, 6n, 6n, True{}, left_30(), seen_6_5x6_1(),
    seen_6_5x6_2())

def seen_6_6x5_1() -> S.Yes(starts(2n, S.cells(A.pred(6n), A.pred(5n)), 6n, True{}, 6n, 5n, left_30())):
  {==}

def seen_6_6x5_2() -> S.Yes(S.scan(drop(2n, S.cells(A.pred(6n), A.pred(5n))), 6n, True{}, 6n, 5n, left_30(), Nil{})):
  {==}

def seen_6_6x5() -> S.Yes(box_scan(6n, 5n, 6n, True{}, left_30())):
  box_first(2n, 6n, 5n, 6n, True{}, left_30(), seen_6_6x5_1(),
    seen_6_6x5_2())

def seen_6_10x3() -> S.Yes(box_scan(10n, 3n, 6n, True{}, left_30())):
  {==}

def seen_6_15x2_1() -> S.Yes(starts(1n, S.cells(A.pred(15n), A.pred(2n)), 6n, True{}, 15n, 2n, left_30())):
  {==}

def seen_6_15x2_2() -> S.Yes(S.scan(drop(1n, S.cells(A.pred(15n), A.pred(2n))), 6n, True{}, 15n, 2n, left_30(), Nil{})):
  {==}

def seen_6_15x2() -> S.Yes(box_scan(15n, 2n, 6n, True{}, left_30())):
  box_first(1n, 15n, 2n, 6n, True{}, left_30(), seen_6_15x2_1(),
    seen_6_15x2_2())

def seen_6() -> S.Clean(19n, 6n, True{}, S.upto(5n, 27n), left_30()):
  clean_from(19n, 6n, True{}, S.upto(5n, 27n), left_30(), [S.Cell{3n, 9n}, S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], cover_27(),
    add_box(3n, 9n, [S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_3x9(),
      add_box(9n, 3n, [S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_9x3(),
      add_box(2n, 14n, [S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_2x14(),
      add_box(4n, 7n, [S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_4x7(),
      add_box(7n, 4n, [S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_7x4(),
      add_box(14n, 2n, [S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_14x2(),
      add_box(2n, 15n, [S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_2x15(),
      add_box(3n, 10n, [S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_3x10(),
      add_box(5n, 6n, [S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_5x6(),
      add_box(6n, 5n, [S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_6x5(),
      add_box(10n, 3n, [S.Cell{15n, 2n}], 6n, True{}, left_30(), seen_6_10x3(),
      add_box(15n, 2n, Nil{}, 6n, True{}, left_30(), seen_6_15x2(),
      {==})))))))))))))

def seen_6_more_3x9() -> S.Yes(box_scan(3n, 9n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_9x3() -> S.Yes(box_scan(9n, 3n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_2x14() -> S.Yes(box_scan(2n, 14n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_4x7() -> S.Yes(box_scan(4n, 7n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_7x4() -> S.Yes(box_scan(7n, 4n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_14x2() -> S.Yes(box_scan(14n, 2n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_2x15() -> S.Yes(box_scan(2n, 15n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_3x10() -> S.Yes(box_scan(3n, 10n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_5x6() -> S.Yes(box_scan(5n, 6n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_6x5() -> S.Yes(box_scan(6n, 5n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_10x3() -> S.Yes(box_scan(10n, 3n, 7n, False{}, Nil{})):
  {==}

def seen_6_more_15x2() -> S.Yes(box_scan(15n, 2n, 7n, False{}, Nil{})):
  {==}

def seen_6_more() -> S.Clean(19n, 7n, False{}, S.upto(5n, 27n), Nil{}):
  clean_from(19n, 7n, False{}, S.upto(5n, 27n), Nil{}, [S.Cell{3n, 9n}, S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], cover_27(),
    add_box(3n, 9n, [S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_3x9(),
      add_box(9n, 3n, [S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_9x3(),
      add_box(2n, 14n, [S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_2x14(),
      add_box(4n, 7n, [S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_4x7(),
      add_box(7n, 4n, [S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_7x4(),
      add_box(14n, 2n, [S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_14x2(),
      add_box(2n, 15n, [S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_2x15(),
      add_box(3n, 10n, [S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_3x10(),
      add_box(5n, 6n, [S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_5x6(),
      add_box(6n, 5n, [S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_6x5(),
      add_box(10n, 3n, [S.Cell{15n, 2n}], 7n, False{}, Nil{}, seen_6_more_10x3(),
      add_box(15n, 2n, Nil{}, 7n, False{}, Nil{}, seen_6_more_15x2(),
      {==})))))))))))))

def seen_6_left() -> S.Yes(shut_all(S.cells(19n, 19n), S.upto(5n, 27n), left_30())):
  {==}

def seen_7_2x16_1() -> S.Yes(starts(1n, S.cells(A.pred(2n), A.pred(16n)), 7n, True{}, 2n, 16n, Nil{})):
  {==}

def seen_7_2x16_2() -> S.Yes(S.scan(drop(1n, S.cells(A.pred(2n), A.pred(16n))), 7n, True{}, 2n, 16n, Nil{}, Nil{})):
  {==}

def seen_7_2x16() -> S.Yes(box_scan(2n, 16n, 7n, True{}, Nil{})):
  box_first(1n, 2n, 16n, 7n, True{}, Nil{}, seen_7_2x16_1(),
    seen_7_2x16_2())

def seen_7_4x8_1() -> S.Yes(starts(1n, S.cells(A.pred(4n), A.pred(8n)), 7n, True{}, 4n, 8n, Nil{})):
  {==}

def seen_7_4x8_2() -> S.Yes(starts(5n, drop(1n, S.cells(A.pred(4n), A.pred(8n))), 7n, True{}, 4n, 8n, Nil{})):
  {==}

def seen_7_4x8_3() -> S.Yes(S.scan(drop(5n, drop(1n, S.cells(A.pred(4n), A.pred(8n)))), 7n, True{}, 4n, 8n, Nil{}, Nil{})):
  {==}

def seen_7_4x8() -> S.Yes(box_scan(4n, 8n, 7n, True{}, Nil{})):
  box_first(1n, 4n, 8n, 7n, True{}, Nil{}, seen_7_4x8_1(),
    first_join(5n, drop(1n, S.cells(A.pred(4n), A.pred(8n))), 7n, True{}, 4n, 8n, Nil{}, seen_7_4x8_2(),
    seen_7_4x8_3()))

def seen_7_8x4_1() -> S.Yes(starts(1n, S.cells(A.pred(8n), A.pred(4n)), 7n, True{}, 8n, 4n, Nil{})):
  {==}

def seen_7_8x4_2() -> S.Yes(starts(7n, drop(1n, S.cells(A.pred(8n), A.pred(4n))), 7n, True{}, 8n, 4n, Nil{})):
  {==}

def seen_7_8x4_3() -> S.Yes(S.scan(drop(7n, drop(1n, S.cells(A.pred(8n), A.pred(4n)))), 7n, True{}, 8n, 4n, Nil{}, Nil{})):
  {==}

def seen_7_8x4() -> S.Yes(box_scan(8n, 4n, 7n, True{}, Nil{})):
  box_first(1n, 8n, 4n, 7n, True{}, Nil{}, seen_7_8x4_1(),
    first_join(7n, drop(1n, S.cells(A.pred(8n), A.pred(4n))), 7n, True{}, 8n, 4n, Nil{}, seen_7_8x4_2(),
    seen_7_8x4_3()))

def seen_7_16x2_1() -> S.Yes(starts(1n, S.cells(A.pred(16n), A.pred(2n)), 7n, True{}, 16n, 2n, Nil{})):
  {==}

def seen_7_16x2_2() -> S.Yes(S.scan(drop(1n, S.cells(A.pred(16n), A.pred(2n))), 7n, True{}, 16n, 2n, Nil{}, Nil{})):
  {==}

def seen_7_16x2() -> S.Yes(box_scan(16n, 2n, 7n, True{}, Nil{})):
  box_first(1n, 16n, 2n, 7n, True{}, Nil{}, seen_7_16x2_1(),
    seen_7_16x2_2())

def seen_7_3x11() -> S.Yes(box_scan(3n, 11n, 7n, True{}, Nil{})):
  {==}

def seen_7_11x3_1() -> S.Yes(starts(3n, S.cells(A.pred(11n), A.pred(3n)), 7n, True{}, 11n, 3n, Nil{})):
  {==}

def seen_7_11x3_2() -> S.Yes(S.scan(drop(3n, S.cells(A.pred(11n), A.pred(3n))), 7n, True{}, 11n, 3n, Nil{}, Nil{})):
  {==}

def seen_7_11x3() -> S.Yes(box_scan(11n, 3n, 7n, True{}, Nil{})):
  box_first(3n, 11n, 3n, 7n, True{}, Nil{}, seen_7_11x3_1(),
    seen_7_11x3_2())

def seen_7_2x17_1() -> S.Yes(starts(1n, S.cells(A.pred(2n), A.pred(17n)), 7n, True{}, 2n, 17n, Nil{})):
  {==}

def seen_7_2x17_2() -> S.Yes(starts(1n, drop(1n, S.cells(A.pred(2n), A.pred(17n))), 7n, True{}, 2n, 17n, Nil{})):
  {==}

def seen_7_2x17_3() -> S.Yes(S.scan(drop(1n, drop(1n, S.cells(A.pred(2n), A.pred(17n)))), 7n, True{}, 2n, 17n, Nil{}, Nil{})):
  {==}

def seen_7_2x17() -> S.Yes(box_scan(2n, 17n, 7n, True{}, Nil{})):
  box_first(1n, 2n, 17n, 7n, True{}, Nil{}, seen_7_2x17_1(),
    first_join(1n, drop(1n, S.cells(A.pred(2n), A.pred(17n))), 7n, True{}, 2n, 17n, Nil{}, seen_7_2x17_2(),
    seen_7_2x17_3()))

def seen_7_17x2_1() -> S.Yes(starts(1n, S.cells(A.pred(17n), A.pred(2n)), 7n, True{}, 17n, 2n, Nil{})):
  {==}

def seen_7_17x2_2() -> S.Yes(starts(1n, drop(1n, S.cells(A.pred(17n), A.pred(2n))), 7n, True{}, 17n, 2n, Nil{})):
  {==}

def seen_7_17x2_3() -> S.Yes(S.scan(drop(1n, drop(1n, S.cells(A.pred(17n), A.pred(2n)))), 7n, True{}, 17n, 2n, Nil{}, Nil{})):
  {==}

def seen_7_17x2() -> S.Yes(box_scan(17n, 2n, 7n, True{}, Nil{})):
  box_first(1n, 17n, 2n, 7n, True{}, Nil{}, seen_7_17x2_1(),
    first_join(1n, drop(1n, S.cells(A.pred(17n), A.pred(2n))), 7n, True{}, 17n, 2n, Nil{}, seen_7_17x2_2(),
    seen_7_17x2_3()))

def seen_7_5x7_1() -> S.Yes(starts(1n, S.cells(A.pred(5n), A.pred(7n)), 7n, True{}, 5n, 7n, Nil{})):
  {==}

def seen_7_5x7_2() -> S.Yes(starts(1n, drop(1n, S.cells(A.pred(5n), A.pred(7n))), 7n, True{}, 5n, 7n, Nil{})):
  {==}

def seen_7_5x7_3() -> S.Yes(starts(1n, drop(1n, drop(1n, S.cells(A.pred(5n), A.pred(7n)))), 7n, True{}, 5n, 7n, Nil{})):
  {==}

def seen_7_5x7_4() -> S.Yes(starts(2n, drop(1n, drop(1n, drop(1n, S.cells(A.pred(5n), A.pred(7n))))), 7n, True{}, 5n, 7n, Nil{})):
  {==}

def seen_7_5x7_5() -> S.Yes(S.scan(drop(2n, drop(1n, drop(1n, drop(1n, S.cells(A.pred(5n), A.pred(7n)))))), 7n, True{}, 5n, 7n, Nil{}, Nil{})):
  {==}

def seen_7_5x7() -> S.Yes(box_scan(5n, 7n, 7n, True{}, Nil{})):
  box_first(1n, 5n, 7n, 7n, True{}, Nil{}, seen_7_5x7_1(),
    first_join(1n, drop(1n, S.cells(A.pred(5n), A.pred(7n))), 7n, True{}, 5n, 7n, Nil{}, seen_7_5x7_2(),
    first_join(1n, drop(1n, drop(1n, S.cells(A.pred(5n), A.pred(7n)))), 7n, True{}, 5n, 7n, Nil{}, seen_7_5x7_3(),
    first_join(2n, drop(1n, drop(1n, drop(1n, S.cells(A.pred(5n), A.pred(7n))))), 7n, True{}, 5n, 7n, Nil{}, seen_7_5x7_4(),
    seen_7_5x7_5()))))

def seen_7_7x5_1() -> S.Yes(starts(1n, S.cells(A.pred(7n), A.pred(5n)), 7n, True{}, 7n, 5n, Nil{})):
  {==}

def seen_7_7x5_2() -> S.Yes(starts(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n))), 7n, True{}, 7n, 5n, Nil{})):
  {==}

def seen_7_7x5_3() -> S.Yes(starts(1n, drop(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n)))), 7n, True{}, 7n, 5n, Nil{})):
  {==}

def seen_7_7x5_4() -> S.Yes(starts(2n, drop(1n, drop(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n))))), 7n, True{}, 7n, 5n, Nil{})):
  {==}

def seen_7_7x5_5() -> S.Yes(S.scan(drop(2n, drop(1n, drop(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n)))))), 7n, True{}, 7n, 5n, Nil{}, Nil{})):
  {==}

def seen_7_7x5() -> S.Yes(box_scan(7n, 5n, 7n, True{}, Nil{})):
  box_first(1n, 7n, 5n, 7n, True{}, Nil{}, seen_7_7x5_1(),
    first_join(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n))), 7n, True{}, 7n, 5n, Nil{}, seen_7_7x5_2(),
    first_join(1n, drop(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n)))), 7n, True{}, 7n, 5n, Nil{}, seen_7_7x5_3(),
    first_join(2n, drop(1n, drop(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n))))), 7n, True{}, 7n, 5n, Nil{}, seen_7_7x5_4(),
    seen_7_7x5_5()))))

def seen_7() -> S.Clean(19n, 7n, True{}, S.upto(5n, 31n), Nil{}):
  clean_from(19n, 7n, True{}, S.upto(5n, 31n), Nil{}, [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], cover_31(),
    add_box(2n, 16n, [S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_2x16(),
      add_box(4n, 8n, [S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_4x8(),
      add_box(8n, 4n, [S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_8x4(),
      add_box(16n, 2n, [S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_16x2(),
      add_box(3n, 11n, [S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_3x11(),
      add_box(11n, 3n, [S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_11x3(),
      add_box(2n, 17n, [S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_2x17(),
      add_box(17n, 2n, [S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_17x2(),
      add_box(5n, 7n, [S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_5x7(),
      add_box(7n, 5n, Nil{}, 7n, True{}, Nil{}, seen_7_7x5(),
      {==})))))))))))

def seen_7_more_2x16() -> S.Yes(box_scan(2n, 16n, 8n, False{}, Nil{})):
  {==}

def seen_7_more_4x8_1() -> S.Yes(starts(5n, S.cells(A.pred(4n), A.pred(8n)), 8n, False{}, 4n, 8n, Nil{})):
  {==}

def seen_7_more_4x8_2() -> S.Yes(S.scan(drop(5n, S.cells(A.pred(4n), A.pred(8n))), 8n, False{}, 4n, 8n, Nil{}, Nil{})):
  {==}

def seen_7_more_4x8() -> S.Yes(box_scan(4n, 8n, 8n, False{}, Nil{})):
  box_first(5n, 4n, 8n, 8n, False{}, Nil{}, seen_7_more_4x8_1(),
    seen_7_more_4x8_2())

def seen_7_more_8x4_1() -> S.Yes(starts(7n, S.cells(A.pred(8n), A.pred(4n)), 8n, False{}, 8n, 4n, Nil{})):
  {==}

def seen_7_more_8x4_2() -> S.Yes(S.scan(drop(7n, S.cells(A.pred(8n), A.pred(4n))), 8n, False{}, 8n, 4n, Nil{}, Nil{})):
  {==}

def seen_7_more_8x4() -> S.Yes(box_scan(8n, 4n, 8n, False{}, Nil{})):
  box_first(7n, 8n, 4n, 8n, False{}, Nil{}, seen_7_more_8x4_1(),
    seen_7_more_8x4_2())

def seen_7_more_16x2() -> S.Yes(box_scan(16n, 2n, 8n, False{}, Nil{})):
  {==}

def seen_7_more_3x11() -> S.Yes(box_scan(3n, 11n, 8n, False{}, Nil{})):
  {==}

def seen_7_more_11x3_1() -> S.Yes(starts(4n, S.cells(A.pred(11n), A.pred(3n)), 8n, False{}, 11n, 3n, Nil{})):
  {==}

def seen_7_more_11x3_2() -> S.Yes(S.scan(drop(4n, S.cells(A.pred(11n), A.pred(3n))), 8n, False{}, 11n, 3n, Nil{}, Nil{})):
  {==}

def seen_7_more_11x3() -> S.Yes(box_scan(11n, 3n, 8n, False{}, Nil{})):
  box_first(4n, 11n, 3n, 8n, False{}, Nil{}, seen_7_more_11x3_1(),
    seen_7_more_11x3_2())

def seen_7_more_2x17() -> S.Yes(box_scan(2n, 17n, 8n, False{}, Nil{})):
  {==}

def seen_7_more_17x2() -> S.Yes(box_scan(17n, 2n, 8n, False{}, Nil{})):
  {==}

def seen_7_more_5x7_1() -> S.Yes(starts(1n, S.cells(A.pred(5n), A.pred(7n)), 8n, False{}, 5n, 7n, Nil{})):
  {==}

def seen_7_more_5x7_2() -> S.Yes(starts(2n, drop(1n, S.cells(A.pred(5n), A.pred(7n))), 8n, False{}, 5n, 7n, Nil{})):
  {==}

def seen_7_more_5x7_3() -> S.Yes(S.scan(drop(2n, drop(1n, S.cells(A.pred(5n), A.pred(7n)))), 8n, False{}, 5n, 7n, Nil{}, Nil{})):
  {==}

def seen_7_more_5x7() -> S.Yes(box_scan(5n, 7n, 8n, False{}, Nil{})):
  box_first(1n, 5n, 7n, 8n, False{}, Nil{}, seen_7_more_5x7_1(),
    first_join(2n, drop(1n, S.cells(A.pred(5n), A.pred(7n))), 8n, False{}, 5n, 7n, Nil{}, seen_7_more_5x7_2(),
    seen_7_more_5x7_3()))

def seen_7_more_7x5_1() -> S.Yes(starts(1n, S.cells(A.pred(7n), A.pred(5n)), 8n, False{}, 7n, 5n, Nil{})):
  {==}

def seen_7_more_7x5_2() -> S.Yes(starts(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n))), 8n, False{}, 7n, 5n, Nil{})):
  {==}

def seen_7_more_7x5_3() -> S.Yes(starts(2n, drop(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n)))), 8n, False{}, 7n, 5n, Nil{})):
  {==}

def seen_7_more_7x5_4() -> S.Yes(S.scan(drop(2n, drop(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n))))), 8n, False{}, 7n, 5n, Nil{}, Nil{})):
  {==}

def seen_7_more_7x5() -> S.Yes(box_scan(7n, 5n, 8n, False{}, Nil{})):
  box_first(1n, 7n, 5n, 8n, False{}, Nil{}, seen_7_more_7x5_1(),
    first_join(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n))), 8n, False{}, 7n, 5n, Nil{}, seen_7_more_7x5_2(),
    first_join(2n, drop(1n, drop(1n, S.cells(A.pred(7n), A.pred(5n)))), 8n, False{}, 7n, 5n, Nil{}, seen_7_more_7x5_3(),
    seen_7_more_7x5_4())))

def seen_7_more() -> S.Clean(19n, 8n, False{}, S.upto(5n, 31n), Nil{}):
  clean_from(19n, 8n, False{}, S.upto(5n, 31n), Nil{}, [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], cover_31(),
    add_box(2n, 16n, [S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_2x16(),
      add_box(4n, 8n, [S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_4x8(),
      add_box(8n, 4n, [S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_8x4(),
      add_box(16n, 2n, [S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_16x2(),
      add_box(3n, 11n, [S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_3x11(),
      add_box(11n, 3n, [S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_11x3(),
      add_box(2n, 17n, [S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_2x17(),
      add_box(17n, 2n, [S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_17x2(),
      add_box(5n, 7n, [S.Cell{7n, 5n}], 8n, False{}, Nil{}, seen_7_more_5x7(),
      add_box(7n, 5n, Nil{}, 8n, False{}, Nil{}, seen_7_more_7x5(),
      {==})))))))))))

# ---- Six smelters need 32 tiles, seven need 36 ----

# flow: S.touches(d) for a working design with exactly that many smelters.
# SharedSize asks the same of three, four and five. It is not proved.
def small_six(+q: Rate.Request, +d: B.Design, +n: Nat, +p: S.Yes(Nat.is_le(6n, PF.powered(d))), w: L.works(q, d, n), flow: S.Asked(d, 6n, True{})) -> S.Yes(Nat.is_le(32n, PF.area(d))):
  +c = {M.split(q, Nat.sub(n, 1n)) : Rate.Request}
  +l = {PF.works_legal(q, d, n, w) : S.Yes(B.legal(d, c))}
  least(c, d, 6n, True{}, 5n, left_30(), 19n, {==}, seen_6(), seen_6_more(), {==}, {==}, p, l, flow,
    m => z => y => shut_print(d, c, S.upto(5n, 27n), left_30(), seen_6_left(), l, A.lt_le_trans(0n, 6n, PF.powered(d), {==}, p), m, z, y))

def small_seven(+q: Rate.Request, +d: B.Design, +n: Nat, +p: S.Yes(Nat.is_le(7n, PF.powered(d))), w: L.works(q, d, n), flow: S.Asked(d, 7n, True{})) -> S.Yes(Nat.is_le(36n, PF.area(d))):
  least(M.split(q, Nat.sub(n, 1n)), d, 7n, True{}, 5n, Nil{}, 19n, {==}, seen_7(), seen_7_more(), {==}, {==}, p, PF.works_legal(q, d, n, w), flow,
    m => z => y => S.none_left(d, y))

# ---- By the smelters that one copy's share of the request needs ----

# `touches`, asked of a design that holds exactly k smelters while its share
# needs k or more, so all of them. A design that holds more is covered.
def Touching(+k: Nat) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> S.Yes(Nat.is_lt(0n, n)) -> S.Yes(Nat.is_le(k, Fi.share_needs(q, n))) -> {S.smelters_of(d) == k : Nat} ->
    L.works(q, d, n) -> S.Yes(S.touches(d))

def fine(+k: Nat, +d: B.Design) -> Bool:
  Bool.not(Nat.is_eq(S.smelters_of(d), k)) || S.touches(d)

def Fine(+k: Nat, q: Rate.Request, +d: B.Design, n: Nat) -> Type:
  L.works(q, d, n) & S.Yes(fine(k, d))

def fine_works(-k: Nat, -q: Rate.Request, -d: B.Design, -n: Nat, w: Fine(k, q, d, n)) -> L.works(q, d, n):
  (x, y) = w
  x

def fine_strict(+k: Nat) -> Fi.Stricter(q => d => n => Fine(k, q, d, n)):
  +q => +d => +n => w => fine_works(k, q, d, n, w)

def fine_asked(+k: Nat, +d: B.Design, +y: S.Yes(fine(k, d))) -> S.Asked(d, k, True{}):
  e => S.second(Nat.is_eq(S.smelters_of(d), k), S.touches(d), y, e)

def raise_to(b: Bool, a: Nat) -> Nat:
  match b:
    case True{}:
      a
    case False{}:
      0n

def raise_up(b: Bool, c: Bool, +a: Nat, f: S.Yes(b) -> S.Yes(c)) -> S.Yes(Nat.is_le(raise_to(b, a), raise_to(c, a))):
  match b c:
    case False{} _:
      A.zero_le(raise_to(c, a))
    case True{} True{}:
      A.le_refl(a)
    case True{} False{}:
      Empty.absurd(S.Yes(Nat.is_le(a, 0n)), A.false_true(f({==})))

def limit_six(m: Nat) -> Nat:
  raise_to(Nat.is_le(6n, m), 32n)

def limit_seven(m: Nat) -> Nat:
  raise_to(Nat.is_le(7n, m), 36n)

def six_up(+m: Nat) -> S.Yes(Nat.is_le(limit_six(m), limit_six(1n+m))):
  raise_up(Nat.is_le(6n, m), Nat.is_le(6n, 1n+m), 32n, e => A.le_trans(6n, m, 1n+m, e, A.le_succ(m)))

def seven_up(+m: Nat) -> S.Yes(Nat.is_le(limit_seven(m), limit_seven(1n+m))):
  raise_up(Nat.is_le(7n, m), Nat.is_le(7n, 1n+m), 36n, e => A.le_trans(7n, m, 1n+m, e, A.le_succ(m)))

def raised(b: Bool, +a: Nat, +c: Nat, f: S.Yes(b) -> S.Yes(Nat.is_le(a, c))) -> S.Yes(Nat.is_le(raise_to(b, a), c)):
  match b:
    case True{}:
      f({==})
    case False{}:
      A.zero_le(c)

def six_rises(m: Nat) -> S.Yes(Nat.is_le(limit_six(m), limit_six(1n+m))):
  six_up(m)

def six_of(+q: Rate.Request, +d: B.Design, +n: Nat, w: Fine(6n, q, d, n), p: S.Yes(Nat.is_le(6n, Y.powered(d)))) -> S.Yes(Nat.is_le(32n, Fi.area(d))):
  (x, y) = w
  %Fi.area_same(d) : {Nat.is_le(32n, _) == True{} : Bool}
  small_six(q, d, n, (%Equal.sym(Nat, PF.powered(d), Y.powered(d), Fi.powered_same(d)) : {Nat.is_le(6n, _) == True{} : Bool} p), x, fine_asked(6n, d, y))

def seven_rises(m: Nat) -> S.Yes(Nat.is_le(limit_seven(m), limit_seven(1n+m))):
  seven_up(m)

def seven_of(+q: Rate.Request, +d: B.Design, +n: Nat, w: Fine(7n, q, d, n), p: S.Yes(Nat.is_le(7n, Y.powered(d)))) -> S.Yes(Nat.is_le(36n, Fi.area(d))):
  (x, y) = w
  %Fi.area_same(d) : {Nat.is_le(36n, _) == True{} : Bool}
  small_seven(q, d, n, (%Equal.sym(Nat, PF.powered(d), Y.powered(d), Fi.powered_same(d)) : {Nat.is_le(7n, _) == True{} : Bool} p), x, fine_asked(7n, d, y))

def six_power() -> Fi.Power(q => d => n => Fine(6n, q, d, n), limit_six):
  +q => +d => +n => want => pn => pm => w => raised(Nat.is_le(6n, Y.powered(d)), 32n, Fi.area(d), p => six_of(q, d, n, w, p))

def seven_power() -> Fi.Power(q => d => n => Fine(7n, q, d, n), limit_seven):
  +q => +d => +n => want => pn => pm => w => raised(Nat.is_le(7n, Y.powered(d)), 36n, Fi.area(d), p => seven_of(q, d, n, w, p))

def told(b: Bool, -t: Bool, no: S.Yes(Bool.not(Bool.not(b) || t))) -> S.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(S.Yes(False{}), A.false_true(no))

def fine_of(+k: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: S.Yes(Nat.is_lt(0n, n)), +e: S.Yes(Nat.is_le(k, Fi.share_needs(q, n))),
    touch: Touching(k), w: L.works(q, d, n), b: S.Yes(fine(k, d)) | S.Yes(Bool.not(fine(k, d)))) -> Fine(k, q, d, n):
  match b:
    case Inl{y}:
      (w, y)
    case Inr{+no}:
      Empty.absurd(Fine(k, q, d, n), Pl.not_yes(fine(k, d), no, PF.or_r(Bool.not(Nat.is_eq(S.smelters_of(d), k)), S.touches(d),
        touch(q, d, n, want, pn, e, A.eq_of_is_eq(S.smelters_of(d), k, told(Nat.is_eq(S.smelters_of(d), k), S.touches(d), no)), w))))

# A share that needs k smelters or more covers at least a tiles.
def Needing(+k: Nat, +a: Nat) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> S.Yes(Nat.is_lt(0n, n)) -> S.Yes(Nat.is_le(k, Fi.share_needs(q, n))) ->
    L.works(q, d, n) -> S.Yes(Nat.is_le(a, Fi.area(d)))

def lowered(b: Bool, +a: Nat, +c: Nat, y: S.Yes(b), h: S.Yes(Nat.is_le(raise_to(b, a), c))) -> S.Yes(Nat.is_le(a, c)):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(S.Yes(Nat.is_le(a, c)), A.false_true(y))

def needing_six(touch: Touching(6n)) -> Needing(6n, 32n):
  +q => +d => +n => +want => +pn => +e => w =>
    lowered(Nat.is_le(6n, Fi.share_needs(q, n)), 32n, Fi.area(d), e,
      Fi.by_share(~limit_six, ~six_rises, q => d => n => Fine(6n, q, d, n), fine_strict(6n), six_power())(q, d, n, want, pn,
        fine_of(6n, q, d, n, want, pn, e, touch, w, Pl.decide(fine(6n, d)))))

def needing_seven(touch: Touching(7n)) -> Needing(7n, 36n):
  +q => +d => +n => +want => +pn => +e => w =>
    lowered(Nat.is_le(7n, Fi.share_needs(q, n)), 36n, Fi.area(d), e,
      Fi.by_share(~limit_seven, ~seven_rises, q => d => n => Fine(7n, q, d, n), fine_strict(7n), seven_power())(q, d, n, want, pn,
        fine_of(7n, q, d, n, want, pn, e, touch, w, Pl.decide(fine(7n, d)))))

# In units of 0.15 silicon a second, a tenth of a smelter: Top.From(u, a),
# written out so that Top.bend need not be read.
def From(+u: Nat, +a: Nat) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> S.Yes(Nat.is_lt(0n, n)) -> S.Yes(Nat.is_le(u, Fi.units(M.split(q, Nat.sub(n, 1n))))) ->
    L.works(q, d, n) -> S.Yes(Nat.is_le(a, Fi.area(d)))

# u > 10 k units need more than k smelters.
def more_than(+u: Nat, +k: Nat, +e: S.Yes(Nat.is_lt(Nat.mul(k, 10n), u)), o: S.Yes(Nat.is_le(1n+k, Fi.ceil(u, 9n))) | S.Yes(Nat.is_lt(Fi.ceil(u, 9n), 1n+k))) ->
    S.Yes(Nat.is_le(1n+k, Fi.ceil(u, 9n))):
  match o:
    case Inl{y}:
      y
    case Inr{y}:
      Empty.absurd(S.Yes(Nat.is_le(1n+k, Fi.ceil(u, 9n))), A.lt_not_le(Nat.mul(k, 10n), u, e,
        A.le_trans(u, Nat.mul(Fi.ceil(u, 9n), 10n), Nat.mul(k, 10n), Fi.ceil_enough(u, 9n), A.mul_le_mul_r(Fi.ceil(u, 9n), k, 10n, PF.lt_succ_e(Fi.ceil(u, 9n), k, y)))))

def share_more(+q: Rate.Request, +x: Nat, +k: Nat, +want: Y.Wants(q), +e: S.Yes(Nat.is_lt(Nat.mul(k, 10n), Fi.units(M.split(q, x))))) -> S.Yes(Nat.is_le(1n+k, Fi.needed(M.split(q, x)))):
  match q:
    case Rate.Request{Rate.Rate{0n, p}, c, s}:
      Empty.absurd(S.Yes(Nat.is_le(1n+k, Fi.needed(M.split(Rate.Request{Rate.Rate{0n, p}, c, s}, x)))), A.false_true(want))
    case Rate.Request{Rate.Rate{1n++a, +p}, +c, +s}:
      +r = {Nat.add(p, Nat.mul(x, 1n+p)) : Nat}
      +u = {Fi.units(Fi.ask(a, r, M.share(c, x), M.share(s, x))) : Nat}
      %Equal.sym(Nat, Fi.needed(Fi.ask(a, r, M.share(c, x), M.share(s, x))), Fi.ceil(u, 9n), Fi.needed_units(a, r, M.share(c, x), M.share(s, x))) : S.Yes(Nat.is_le(1n+k, _))
      more_than(u, k, e, A.le_or_gt(1n+k, Fi.ceil(u, 9n)))

def from_six(touch: Touching(6n)) -> From(51n, 32n):
  +q => +d => +n => +want => +pn => +e => w =>
    needing_six(touch)(q, d, n, want, pn, share_more(q, Nat.sub(n, 1n), 5n, want, A.lt_le_trans(50n, 51n, Fi.units(M.split(q, Nat.sub(n, 1n))), {==}, e)), w)

def from_seven(touch: Touching(7n)) -> From(61n, 36n):
  +q => +d => +n => +want => +pn => +e => w =>
    needing_seven(touch)(q, d, n, want, pn, share_more(q, Nat.sub(n, 1n), 6n, want, A.lt_le_trans(60n, 61n, Fi.units(M.split(q, Nat.sub(n, 1n))), {==}, e)), w)
